#!/usr/bin/env python3
"""
Swarm Orchestrator - Core swarm engine for omni-agent.

Provides native support for running coordinated agent swarms with:
- Worker roster management with model pinning
- Shared message board (file-based for cross-CLI compatibility)
- Progress tracking with live terminal dashboard
- Graceful shutdown, result aggregation, failure handling
- Support for run_workflow primitives (parallel, pipeline, phase, agent)
"""

import asyncio
import json
import os
import signal
import sys
import time
import uuid
from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Set
import threading
import queue


class WorkerStatus(Enum):
    WAITING = "waiting"
    WORKING = "working"
    STOPPED = "stopped"
    KILLED = "killed"
    ERROR = "error"


class TaskStatus(Enum):
    PENDING = "pending"
    RUNNING = "running"
    COMPLETED = "completed"
    FAILED = "failed"
    CANCELLED = "cancelled"


@dataclass
class Worker:
    """Represents a worker in the swarm."""
    name: str
    model: str
    role: str
    brief: str
    status: WorkerStatus = WorkerStatus.WAITING
    task_id: Optional[str] = None
    result: Optional[Any] = None
    error: Optional[str] = None
    created_at: datetime = field(default_factory=datetime.now)
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    workspace: str = "inherit"  # inherit, share, branch
    fork_from: Optional[str] = None


@dataclass
class Task:
    """Represents a task assigned to a worker."""
    id: str
    name: str
    description: str
    worker_name: Optional[str] = None
    status: TaskStatus = TaskStatus.PENDING
    result: Optional[Any] = None
    error: Optional[str] = None
    created_at: datetime = field(default_factory=datetime.now)
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    dependencies: List[str] = field(default_factory=list)
    metadata: Dict[str, Any] = field(default_factory=dict)


@dataclass
class SwarmConfig:
    """Configuration for a swarm."""
    name: str
    workers: List[Worker] = field(default_factory=list)
    tasks: List[Task] = field(default_factory=list)
    message_board_path: str = ".swarm/board"
    results_path: str = ".swarm/results"
    max_parallel: int = 4
    timeout: int = 3600  # seconds
    auto_cleanup: bool = True


class MessageBoard:
    """File-based message board for cross-CLI swarm communication."""
    
    def __init__(self, board_path: str):
        self.board_path = Path(board_path)
        self.board_path.mkdir(parents=True, exist_ok=True)
        self._lock = threading.Lock()
    
    def post(self, from_worker: str, to_worker: str, message: Dict[str, Any]) -> str:
        """Post a message to the board."""
        msg_id = str(uuid.uuid4())[:8]
        timestamp = datetime.now().isoformat()
        message_data = {
            "id": msg_id,
            "from": from_worker,
            "to": to_worker,
            "timestamp": timestamp,
            "content": message
        }
        
        with self._lock:
            msg_file = self.board_path / f"{msg_id}.json"
            with open(msg_file, 'w') as f:
                json.dump(message_data, f, indent=2)
        
        return msg_id
    
    def read(self, worker_name: str, since_id: Optional[str] = None) -> List[Dict[str, Any]]:
        """Read messages for a worker."""
        messages = []
        with self._lock:
            for msg_file in sorted(self.board_path.glob("*.json")):
                with open(msg_file) as f:
                    msg = json.load(f)
                    if msg["to"] == worker_name or msg["to"] == "all":
                        if since_id is None or msg["id"] > since_id:
                            messages.append(msg)
        return messages
    
    def broadcast(self, from_worker: str, message: Dict[str, Any]) -> str:
        """Broadcast a message to all workers."""
        return self.post(from_worker, "all", message)


class ResultAggregator:
    """Aggregates results from swarm workers."""
    
    def __init__(self, results_path: str):
        self.results_path = Path(results_path)
        self.results_path.mkdir(parents=True, exist_ok=True)
        self._lock = threading.Lock()
        self.results: Dict[str, Any] = {}
    
    def store(self, task_id: str, worker_name: str, result: Any, error: Optional[str] = None):
        """Store a task result."""
        result_data = {
            "task_id": task_id,
            "worker": worker_name,
            "result": result,
            "error": error,
            "timestamp": datetime.now().isoformat()
        }
        
        with self._lock:
            self.results[task_id] = result_data
            result_file = self.results_path / f"{task_id}.json"
            with open(result_file, 'w') as f:
                json.dump(result_data, f, indent=2)
    
    def get(self, task_id: str) -> Optional[Dict[str, Any]]:
        """Get a task result."""
        with self._lock:
            return self.results.get(task_id)
    
    def get_all(self) -> Dict[str, Any]:
        """Get all results."""
        with self._lock:
            return dict(self.results)
    
    def aggregate(self, strategy: str = "merge") -> Any:
        """Aggregate all results using a strategy."""
        with self._lock:
            results = list(self.results.values())
        
        if strategy == "merge":
            # Merge all results into a single dict
            merged = {}
            for r in results:
                if r["result"] and isinstance(r["result"], dict):
                    merged.update(r["result"])
            return merged
        elif strategy == "list":
            return [r["result"] for r in results if r["result"] is not None]
        elif strategy == "first_success":
            for r in results:
                if r["result"] is not None and r["error"] is None:
                    return r["result"]
            return None
        return results


class SwarmOrchestrator:
    """Core swarm orchestration engine."""
    
    def __init__(self, config: SwarmConfig):
        self.config = config
        self.workers: Dict[str, Worker] = {w.name: w for w in config.workers}
        self.tasks: Dict[str, Task] = {t.id: t for t in config.tasks}
        self.message_board = MessageBoard(config.message_board_path)
        self.result_aggregator = ResultAggregator(config.results_path)
        self.max_parallel = config.max_parallel
        self.timeout = config.timeout
        self._running = False
        self._shutdown_event = threading.Event()
        self._task_queue: queue.Queue = queue.Queue()
        self._worker_threads: Dict[str, threading.Thread] = {}
        self._progress_callback: Optional[Callable] = None
        self._lock = threading.Lock()
    
    def set_progress_callback(self, callback: Callable[[Dict[str, Any]], None]):
        """Set a callback for progress updates."""
        self._progress_callback = callback
    
    def _emit_progress(self, event: Dict[str, Any]):
        """Emit a progress event."""
        if self._progress_callback:
            self._progress_callback(event)
    
    def add_worker(self, worker: Worker):
        """Add a worker to the swarm."""
        with self._lock:
            self.workers[worker.name] = worker
    
    def add_task(self, task: Task):
        """Add a task to the swarm."""
        with self._lock:
            self.tasks[task.id] = task
            self._task_queue.put(task.id)
    
    def get_worker(self, name: str) -> Optional[Worker]:
        """Get a worker by name."""
        return self.workers.get(name)
    
    def get_task(self, task_id: str) -> Optional[Task]:
        """Get a task by ID."""
        return self.tasks.get(task_id)
    
    def get_available_workers(self) -> List[Worker]:
        """Get workers that are waiting for work."""
        with self._lock:
            return [w for w in self.workers.values() if w.status == WorkerStatus.WAITING]
    
    def get_running_workers(self) -> List[Worker]:
        """Get workers currently working."""
        with self._lock:
            return [w for w in self.workers.values() if w.status == WorkerStatus.WORKING]
    
    def can_start_task(self, task: Task) -> bool:
        """Check if a task can be started (dependencies met)."""
        for dep_id in task.dependencies:
            dep_task = self.tasks.get(dep_id)
            if not dep_task or dep_task.status != TaskStatus.COMPLETED:
                return False
        return True
    
    def assign_task(self, worker: Worker, task: Task) -> bool:
        """Assign a task to a worker."""
        with self._lock:
            if worker.status != WorkerStatus.WAITING:
                return False
            if task.status != TaskStatus.PENDING:
                return False
            if not self.can_start_task(task):
                return False
            
            worker.status = WorkerStatus.WORKING
            worker.task_id = task.id
            worker.started_at = datetime.now()
            
            task.status = TaskStatus.RUNNING
            task.worker_name = worker.name
            task.started_at = datetime.now()
            
            self._emit_progress({
                "type": "task_started",
                "worker": worker.name,
                "task": task.id,
                "task_name": task.name
            })
            return True
    
    def complete_task(self, worker: Worker, task: Task, result: Any = None, error: Optional[str] = None):
        """Mark a task as completed."""
        with self._lock:
            worker.status = WorkerStatus.WAITING
            worker.task_id = None
            worker.completed_at = datetime.now()
            worker.result = result
            worker.error = error
            
            task.status = TaskStatus.COMPLETED if error is None else TaskStatus.FAILED
            task.completed_at = datetime.now()
            task.result = result
            task.error = error
            
            self.result_aggregator.store(task.id, worker.name, result, error)
            
            self._emit_progress({
                "type": "task_completed" if error is None else "task_failed",
                "worker": worker.name,
                "task": task.id,
                "task_name": task.name,
                "error": error
            })
    
    def run_workflow(self, workflow: Dict[str, Any]) -> Dict[str, Any]:
        """Execute a workflow definition (parallel, pipeline, phase, agent)."""
        workflow_type = workflow.get("type", "parallel")
        
        if workflow_type == "parallel":
            return self._run_parallel(workflow)
        elif workflow_type == "pipeline":
            return self._run_pipeline(workflow)
        elif workflow_type == "phase":
            return self._run_phase(workflow)
        elif workflow_type == "agent":
            return self._run_agent(workflow)
        else:
            raise ValueError(f"Unknown workflow type: {workflow_type}")
    
    def _run_parallel(self, workflow: Dict[str, Any]) -> Dict[str, Any]:
        """Run tasks in parallel."""
        tasks = workflow.get("tasks", [])
        results = {}
        
        # Create tasks
        task_objects = []
        for t in tasks:
            task = Task(
                id=t.get("id", str(uuid.uuid4())[:8]),
                name=t.get("name", "Task"),
                description=t.get("description", ""),
                dependencies=t.get("dependencies", []),
                metadata=t.get("metadata", {})
            )
            self.add_task(task)
            task_objects.append(task)
        
        # Wait for all to complete
        while True:
            completed = sum(1 for t in task_objects if t.status == TaskStatus.COMPLETED)
            failed = sum(1 for t in task_objects if t.status == TaskStatus.FAILED)
            if completed + failed == len(task_objects):
                break
            time.sleep(0.5)
        
        for t in task_objects:
            results[t.id] = {"result": t.result, "error": t.error}
        
        return results
    
    def _run_pipeline(self, workflow: Dict[str, Any]) -> Dict[str, Any]:
        """Run tasks in sequence (pipeline)."""
        stages = workflow.get("stages", [])
        results = {}
        previous_result = None
        
        for stage in stages:
            task = Task(
                id=stage.get("id", str(uuid.uuid4())[:8]),
                name=stage.get("name", "Stage"),
                description=stage.get("description", ""),
                metadata={"previous_result": previous_result, **stage.get("metadata", {})}
            )
            self.add_task(task)
            
            # Wait for completion
            while task.status not in (TaskStatus.COMPLETED, TaskStatus.FAILED):
                time.sleep(0.5)
            
            results[task.id] = {"result": task.result, "error": task.error}
            previous_result = task.result
            
            if task.status == TaskStatus.FAILED:
                break
        
        return results
    
    def _run_phase(self, workflow: Dict[str, Any]) -> Dict[str, Any]:
        """Run phases (groups of parallel tasks that run sequentially)."""
        phases = workflow.get("phases", [])
        all_results = {}
        
        for phase in phases:
            phase_results = self._run_parallel({"type": "parallel", "tasks": phase.get("tasks", [])})
            all_results.update(phase_results)
        
        return all_results
    
    def _run_agent(self, workflow: Dict[str, Any]) -> Dict[str, Any]:
        """Run a single agent task."""
        task = Task(
            id=workflow.get("id", str(uuid.uuid4())[:8]),
            name=workflow.get("name", "Agent Task"),
            description=workflow.get("description", ""),
            metadata=workflow.get("metadata", {})
        )
        self.add_task(task)
        
        while task.status not in (TaskStatus.COMPLETED, TaskStatus.FAILED):
            time.sleep(0.5)
        
        return {task.id: {"result": task.result, "error": task.error}}
    
    def _worker_loop(self, worker_name: str):
        """Main loop for a worker thread."""
        while self._running and not self._shutdown_event.is_set():
            # Get available task
            try:
                task_id = self._task_queue.get(timeout=0.5)
            except queue.Empty:
                continue

            task = self.get_task(task_id)
            if not task:
                self._task_queue.task_done()
                continue

            worker = self.get_worker(worker_name)
            if not worker:
                self._task_queue.task_done()
                continue

            # Try to assign task
            if self.assign_task(worker, task):
                # Simulate work (in real usage, this would invoke the actual CLI)
                # For testing, we just complete the task immediately with a mock result
                result = {"status": "completed", "worker": worker_name, "task": task.name}
                self.complete_task(worker, task, result=result)

            self._task_queue.task_done()

    def start(self):
        """Start the swarm orchestrator and spawn worker threads."""
        self._running = True
        self._shutdown_event.clear()

        # Add initial tasks to queue
        for task in self.tasks.values():
            if task.status == TaskStatus.PENDING:
                self._task_queue.put(task.id)

        # Spawn a worker thread for each worker
        for worker_name in self.workers:
            thread = threading.Thread(target=self._worker_loop, args=(worker_name,), daemon=True)
            thread.start()
            self._worker_threads[worker_name] = thread

        self._emit_progress({"type": "swarm_started", "name": self.config.name})
    
    def stop(self, graceful: bool = True):
        """Stop the swarm orchestrator."""
        self._running = False
        self._shutdown_event.set()
        
        if graceful:
            # Wait for running tasks to complete
            timeout = 30
            start = time.time()
            while self.get_running_workers() and (time.time() - start) < timeout:
                time.sleep(0.5)
        
        # Mark remaining workers as stopped
        with self._lock:
            for worker in self.workers.values():
                if worker.status == WorkerStatus.WORKING:
                    worker.status = WorkerStatus.STOPPED
        
        self._emit_progress({"type": "swarm_stopped", "name": self.config.name})
    
    def get_status(self) -> Dict[str, Any]:
        """Get current swarm status."""
        with self._lock:
            return {
                "name": self.config.name,
                "workers": {
                    name: {
                        "status": w.status.value,
                        "role": w.role,
                        "model": w.model,
                        "current_task": w.task_id,
                        "started_at": w.started_at.isoformat() if w.started_at else None
                    }
                    for name, w in self.workers.items()
                },
                "tasks": {
                    tid: {
                        "name": t.name,
                        "status": t.status.value,
                        "worker": t.worker_name,
                        "started_at": t.started_at.isoformat() if t.started_at else None,
                        "completed_at": t.completed_at.isoformat() if t.completed_at else None
                    }
                    for tid, t in self.tasks.items()
                },
                "running": self._running
            }
    
    def export_results(self, output_path: str, format: str = "json"):
        """Export aggregated results."""
        results = self.result_aggregator.get_all()
        
        if format == "json":
            with open(output_path, 'w') as f:
                json.dump(results, f, indent=2)
        elif format == "markdown":
            with open(output_path, 'w') as f:
                f.write(f"# Swarm Results: {self.config.name}\n\n")
                for task_id, data in results.items():
                    f.write(f"## Task: {task_id}\n")
                    f.write(f"- Worker: {data['worker']}\n")
                    f.write(f"- Time: {data['timestamp']}\n")
                    if data['error']:
                        f.write(f"- Error: {data['error']}\n")
                    else:
                        f.write(f"- Result: {json.dumps(data['result'], indent=2)}\n")
                    f.write("\n")


def create_swarm_from_config(config_path: str) -> SwarmOrchestrator:
    """Create a swarm orchestrator from a YAML/JSON config file."""
    import yaml
    
    with open(config_path) as f:
        if config_path.endswith('.yaml') or config_path.endswith('.yml'):
            data = yaml.safe_load(f)
        else:
            data = json.load(f)
    
    workers = []
    for w in data.get("workers", []):
        workers.append(Worker(
            name=w["name"],
            model=w.get("model", "default"),
            role=w.get("role", "worker"),
            brief=w.get("brief", ""),
            workspace=w.get("workspace", "inherit"),
            fork_from=w.get("fork_from")
        ))
    
    tasks = []
    for t in data.get("tasks", []):
        tasks.append(Task(
            id=t.get("id", str(uuid.uuid4())[:8]),
            name=t.get("name", "Task"),
            description=t.get("description", ""),
            dependencies=t.get("dependencies", []),
            metadata=t.get("metadata", {})
        ))
    
    config = SwarmConfig(
        name=data.get("name", "swarm"),
        workers=workers,
        tasks=tasks,
        message_board_path=data.get("message_board_path", ".swarm/board"),
        results_path=data.get("results_path", ".swarm/results"),
        max_parallel=data.get("max_parallel", 4),
        timeout=data.get("timeout", 3600),
        auto_cleanup=data.get("auto_cleanup", True)
    )
    
    return SwarmOrchestrator(config)


if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="Swarm Orchestrator")
    parser.add_argument("config", help="Path to swarm config file (YAML/JSON)")
    parser.add_argument("--output", help="Output results file")
    parser.add_argument("--format", choices=["json", "markdown"], default="json")
    
    args = parser.parse_args()
    
    orchestrator = create_swarm_from_config(args.config)
    orchestrator.start()
    
    try:
        # Run workflow if defined
        if hasattr(orchestrator.config, 'workflow'):
            results = orchestrator.run_workflow(orchestrator.config.workflow)
        else:
            # Just wait for tasks
            while any(t.status == TaskStatus.PENDING or t.status == TaskStatus.RUNNING 
                      for t in orchestrator.tasks.values()):
                time.sleep(1)
        
        if args.output:
            orchestrator.export_results(args.output, args.format)
        else:
            print(json.dumps(orchestrator.result_aggregator.get_all(), indent=2))
    finally:
        orchestrator.stop()