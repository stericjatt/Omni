---
name: db-schema
description: "Design database schemas (tables, columns, relations) as code, generate migrations, and keep vibecoder apps data-consistent."
---
# `db-schema`

Tables, columns, and relations as code. Define your schema once, generate migrations, and keep your vibe-coded app's data layer consistent across local and production.

## Why it exists
Vibe-coded apps often evolve their database by guesswork — broken migrations, missing indexes, inconsistent local/prod schemas. This skill makes the schema explicit.

## When to trigger
- You're adding a new feature that needs a table
- You're unsure what columns exist in production
- You want a migration you can review before running

## Minimal schema
```yaml
tables:
  users:
    columns: [id, email, created_at]
  bookmarks:
    columns: [id, user_id, url, title, created_at]
    relations: { user_id: users.id }
```

## Connected nodes
[[api-contract]] | [[db-schema]] | [[deploy-checklist]] | [[vibe-coding]]

Schema first, code second. Migrations are reviewed like code.
