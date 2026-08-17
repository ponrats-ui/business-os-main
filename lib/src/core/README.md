# Core

Shared infrastructure contracts will live here, including local database abstractions, sync boundaries, routing, errors, and cross-feature services.

## Local database

`database/local_store.dart` wraps [Hive](https://pub.dev/packages/hive) and
owns every local storage box Business OS opens. Feature repositories (e.g.
`features/onboarding/data/onboarding_repository.dart`) depend on
`LocalStore`, never on Hive directly, so the underlying storage engine can
be swapped later without touching presentation code.

Data is stored as plain `Map` values, with no code generation. This keeps
Sprint 1 dependency-free and portable to Flutter Web (Business OS's primary
target); if a future phase needs relational queries across many entities
(Inventory, Purchase, Supplier, Accounting), `LocalStore` is the one place
that would move to something like `drift`.
