# Project Instructions

## Stack
Go 1.22+, PostgreSQL, sqlx, goose migrations

## Architecture
```
cmd/           → entrypoints (main.go)
internal/      → business logic
  infrastructure/ → external integrations (DB, HTTP clients)
    handler/ → HTTP handlers (JSON in/out)
    repository/  → database access (sqlx)
  usecase/     → use cases / business rules
  domain/       → entities, types, models, value objects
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
- DTOs: define request/response structs in `handler` package, separate from domain models
- Logging: use structured logging (e.g. slog, zap) with context fields
- Business logic: keep it in `usecase` layer, avoid leaking into handlers or repositories
- Entities: define in `domain` package, keep them pure (no DB tags, no JSON tags) and contain only core business rules
- Interfaces: repositories and use cases expose interfaces in the consuming package (e.g. use case defines the repository interface it needs, handler defines the use case interface it needs)
- Domain errors: business errors (ErrNotFound, ErrConflict, ErrValidation, etc.) are defined in the `domain` package and used across layers; handlers map domain errors to HTTP status codes
- Naming: camelCase for vars, PascalCase for exports
- Commits: conventional commits (`feat:`, `fix:`, `refactor:`, `test:`)

## IMPORTANT
- Run `make lint` and `make test` before EVERY commit
- Never commit code that doesn't compile
- Always check existing patterns before creating new ones
- Read AGENTS.md files in directories you're modifying
