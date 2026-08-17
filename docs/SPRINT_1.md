# Sprint 1

## Goal

Turn the Sprint 0 preview into persisted offline-first setup data.

## Proposed Scope

- [x] Add local database foundation — `core/database/local_store.dart` (Hive)
- [x] Persist selected business category — `OnboardingRepository.applyTemplate`
- [x] Persist generated categories and products — `OnboardingRepository.applyTemplate`
- [ ] Add Product Management CRUD screens
- [ ] Add Dashboard shell with real local totals
- [ ] Prepare POS route without checkout logic

## Local Database Foundation Notes

- Storage engine: Hive (`hive` + `hive_flutter`), chosen over `sqflite`
  (no Flutter Web support) and `drift` (needs bundled wasm assets for web).
  See `lib/src/core/README.md` for the full rationale.
- `CategoryWizardScreen` now calls `OnboardingRepository.applyTemplate` when
  "Create Store Preview" is pressed, replacing any previously generated
  categories/products rather than appending to them, and restores the last
  saved category/template on next launch.
- Verify locally with `flutter test` and `flutter analyze` once dependencies
  are fetched with `flutter pub get`.

## Out of Scope

- Payment integrations
- Cloud sync
- Multi-tenant accounts
- TimeTrack Pro migration
