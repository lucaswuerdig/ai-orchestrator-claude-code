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
  "branchName": "ralph/[feature-name-kebab-case]",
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

**Rule of thumb:** If you cannot describe the change in 2-3 sentences, it is too big.

---

## Story Ordering: Dependencies First

Stories execute in priority order. Earlier stories must not depend on later ones.

**Correct order:**
1. Schema/database changes (migrations)
2. Models/types
3. Repository/data access
4. Service/business logic
5. Handlers/API endpoints
6. Tests

---

## Acceptance Criteria: Must Be Verifiable

### Good criteria (verifiable):
- "Add `status` column to tasks table with default 'pending'"
- "GET /tasks returns 200 with JSON array"
- "POST /tasks with empty title returns 400"
- "Typecheck passes"
- "Tests pass"

### Bad criteria (vague):
- "Works correctly"
- "Good error handling"
- "Handles edge cases"

### Always include:
```
"Typecheck passes"
"Tests pass"
```

---

## Conversion Rules

1. Each user story becomes one JSON entry
2. IDs: Sequential (US-001, US-002, etc.)
3. Priority: Based on dependency order, then document order
4. All stories: `passes: false` and empty `notes`
5. branchName: Derive from feature name, kebab-case, prefixed with `ralph/`
6. Always add "Typecheck passes" and "Tests pass" to every story

---

## Archiving Previous Runs

Before writing a new prd.json, check if there is an existing one from a different feature:

1. Read the current `prd.json` if it exists
2. Check if `branchName` differs from the new feature
3. If different: create `archive/YYYY-MM-DD-feature-name/` and copy prd.json + progress.txt there

The ralph.sh script handles this automatically.

---

## Checklist Before Saving

- [ ] Each story is completable in one iteration
- [ ] Stories are ordered by dependency
- [ ] Every story has "Typecheck passes" as criterion
- [ ] Acceptance criteria are verifiable (not vague)
- [ ] No story depends on a later story
