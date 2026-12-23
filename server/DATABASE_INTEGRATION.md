# Database integration — Phase 1

The current backend stores data through Sequelize (MySQL in the existing configuration). The Flutter client still uses mock repositories; do not treat this change as an end-to-end integration.

## Runtime

- Configure database connection parameters through environment variables; use a dedicated non-root database user.
- Start using `npm start` from `server/`.
- `GET /health/live`: process is reachable.
- `GET /health/ready`: checks authentication against the configured database; returns 503 if unavailable.
- Starting the server never calls `sequelize.sync()` or alters tables.

## Disposable development/test setup

Only run this against a newly provisioned **empty** database in an isolated development/test instance (not a shared, staging or production database).

After supplying the connection settings for that instance, set `NODE_ENV=test`, an explicit `DB_NAME` ending in `_test` (such as `algo_tailor_test`), and `DB_ALLOW_SCHEMA_INIT=true`. Run `npm run db:init-empty`. The command refuses existing tables and never uses force or alter.

Do not expect an existing database to be upgraded by this command. Existing schemas require versioned, reviewed migrations and backups before application.

## Tests

Run `npm ci` and `npm test` in `server/`. The lifecycle tests exercise fail-closed behavior without a network connection. The model registration test loads Sequelize models but does not connect to a database. The Database foundation workflow also provisions an isolated MySQL 8.4 baseline, attempts the schema bootstrap, and tests health readiness plus real company/branch persistence. This tests the repository’s existing engine; it is not an engine selection for future development. The real database checks must pass before enabling client database access.

## Remaining integration

1. Confirm the target database engine and provision an isolated test database.
2. Validate complete schema creation and model compatibility; reconcile against the canonical schema, then introduce migration history.
3. Align authentication and tenant/company authorization with the actual schema.
4. Configure authenticated Flutter API connectivity and validate company/branch and master CRUD.
5. Replace each business mock only after its API contract and persistence regressions pass.
6. Integrate transactional vouchers and stock/accounting posting; keep financial behavior unverified until tested end to end.
