# Architecture Decision Record: Clean Architecture per App

## Status
Accepted

## Context
Django apps can become monolithic with business logic mixed into views, models, and serializers. We need a pattern that enforces separation of concerns and makes code testable.

## Decision
Each Django app follows Clean Architecture layering:
```
apps/orders/
├── models.py           # Domain entities (Django ORM)
├── serializers.py      # I/O contracts (DRF)
├── selectors.py        # Read-side queries (CQRS-lite)
├── services.py         # Write-side business logic
├── permissions.py      # App-specific permissions
├── signals.py          # Domain events
├── tasks.py            # Celery async jobs
├── constants.py        # Enums, status choices
├── exceptions.py       # App-specific errors
├── api/
│   ├── urls.py         # URL routing
│   └── views.py        # Thin controllers
└── tests/
```

## Rationale
1. **Separation of Concerns**: Views only handle HTTP, services handle business logic
2. **Testability**: Services and selectors are plain Python, easy to unit test
3. **Reusability**: Services can be called from management commands, Celery tasks, or API views
4. **Maintainability**: Clear boundaries, easy to find where logic lives
5. **Scalability**: Complex logic doesn't bloat views

## Rules
- Views **never** contain business logic
- Views validate input → call service/selector → return response
- Services are the **only** place that mutates state
- Selectors return querysets or plain objects, never raise validation errors
- Cross-app calls go through target app's selectors/services, not directly to models

## Consequences
- **Positive**: Testable, maintainable, scalable
- **Negative**: More files per app, requires discipline

## Enforcement
- Code review checklist
- Import-linter contracts in CI (Phase 4)
