# Project Instructions

<!-- ============================================
     CUSTOMIZE THIS FILE FOR YOUR PROJECT
     This is the main context file that Claude Code
     reads automatically when starting.
     ============================================ -->

## Stack
Go 1.22+, PostgreSQL, sqlx, goose migrations

## Architecture
```
cmd/           → entrypoints (main.go)
internal/      → business logic
  handler/     → HTTP handlers (JSON in/out)
  service/     → use cases / business rules
  repository/  → database access (sqlx)
  model/       → structs and types
migrations/    → goose SQL migrations
```

## Quality Commands
```bash
make lint       # golangci-lint run
make test       # go test ./... -v
make build      # go build ./cmd/...
make migrate    # goose -dir migrations postgres "$DB_URL" up
```

## Conventions
- Error handling: `fmt.Errorf("operation: %w", err)` — always wrap
- Tests: table-driven, `_test.go` next to source file
- HTTP responses: use helper functions (`respondJSON`, `respondError`)
- Naming: camelCase for vars, PascalCase for exports
- Commits: conventional commits (`feat:`, `fix:`, `refactor:`, `test:`)

## IMPORTANT
- Run `make lint` and `make test` before EVERY commit
- Never commit code that doesn't compile
- Always check existing patterns before creating new ones
- Read AGENTS.md files in directories you're modifying
