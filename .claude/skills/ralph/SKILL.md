---
name: ralph
description: "Convert PRDs to prd.json format for the Ralph autonomous agent system. Use when you have an existing PRD and need to convert it to Ralph's JSON format. Triggers on: convert this prd, turn this into ralph format, create prd.json from this, ralph json."
user-invocable: true
---

# Ralph PRD Converter

Converts existing PRDs to the prd.json format that Ralph uses for autonomous execution.

---

## The Job

Take a PRD (markdown file or text) and convert it to `prd.json` in the project root.

---

## Output Format

```json
{
  "project": "[Project Name]",
  "branchName": "feature/[feature-name-kebab-case]",
  "description": "[Feature description from PRD title/intro]",
  "userStories": [
    {
      "id": "US-001",
      "title": "[Story title]",
      "description": "As a [user], I want [feature] so that [benefit]",
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2",
        "Typecheck passes",
        "Tests pass"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

---

## Story Size: The Number One Rule

**Each story must be completable in ONE Ralph iteration (one context window).**

### Right-sized stories:
- Add a database column and migration
- Add a handler/endpoint to an existing API
- Update a service with new business logic
- Add unit tests for a module

### Too big (split these):
- "Build the entire dashboard"
- "Add authentication"
- "Refactor the API"

---

## Story Ordering: Dependencies First

1. Schema/database changes (migrations)
2. Models/types
3. Repository/data access
4. Service/business logic
5. Handlers/API endpoints
6. Tests

---

## Acceptance Criteria: Must Be Verifiable

### Good: "GET /tasks returns 200 with JSON array"
### Bad: "Works correctly"

### Always include:
```
"Typecheck passes"
"Tests pass"
```

---

## Conversion Rules

1. Each user story becomes one JSON entry
2. IDs: Sequential (US-001, US-002, etc.)
3. Priority: Based on dependency order
4. All stories: `passes: false` and empty `notes`
5. branchName: kebab-case, prefixed with `feature/`
