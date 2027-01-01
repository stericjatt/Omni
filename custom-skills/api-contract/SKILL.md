---
name: api-contract
description: "Define API contracts (OpenAPI-lite) as the source of truth between frontend and backend, so vibecoders stop mismatching request/response shapes."
---
# `api-contract`

The contract between frontend and backend, written once and shared. Request/response shapes, status codes, and error formats — in plain YAML or JSON, no OpenAPI tooling required.

## Why it exists
Vibe-coded full-stack apps break when the frontend sends `{id}` and the backend expects `{userId}`. A shared contract ends the mismatch.

## When to trigger
- You're building a frontend and a backend separately
- You keep changing field names and breaking the other side
- You want frontend and backend devs (or agents) to agree before coding

## Minimal contract
```yaml
endpoints:
  /bookmarks:
    get:
      response: [{ id, title, url, created_at }]
    post:
      body: { title, url }
      response: { id, title, url }
errors:
  404: { error: string }
```

## Connected nodes
[[prompt-to-app]] | [[db-schema]] | [[api-contract]] | [[vibe-coding]]

Write the contract first. Both sides implement to it.
