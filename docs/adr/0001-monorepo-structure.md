# Architecture Decision Record: Monorepo Structure

## Status
Accepted

## Context
Shubra Express consists of 5 applications: Customer App, Driver App, Store Dashboard, Admin Dashboard, Backend API. We need to decide whether to use a monorepo or separate repositories.

## Decision
Use a single monorepo for all applications.

## Rationale
1. **Shared Code**: Models, validators, and business logic can be shared between apps
2. **Dependency Management**: Single source of truth for dependency versions
3. **CI/CD Simplification**: One pipeline for all applications
4. **Atomic Changes**: Database migrations and API changes can be coordinated
5. **Developer Experience**: Easier to navigate, search, and understand the full system

## Consequences
- **Positive**: Faster development, easier refactoring, consistent tooling
- **Negative**: Larger repository, requires discipline to keep clean, all teams affected by any change

## Alternatives Considered
- **Separate repos per app**: More isolation but harder coordination
- **Hybrid (backend + mobile monorepo, dashboards separate)**: Middle ground but adds complexity

## Implementation
```
Shoubra-Express/
├── backend/           # Django API
├── customer_app/      # Flutter customer app
├── driver_app/        # Flutter driver app
├── store_dashboard/   # HTML/CSS (existing prototypes)
├── admin_dashboard/   # HTML/CSS (existing prototypes)
├── docker/            # Docker configs
├── docs/              # Documentation
└── scripts/           # Utility scripts
```
