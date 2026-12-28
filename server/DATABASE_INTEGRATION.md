# Database integration — Phase 1

MySQL is the approved database engine; the Node.js backend uses Sequelize and mysql2. The Flutter client still uses mock repositories; do not treat this change as an end-to-end integration.

## Runtime

- Configure DB_HOST, DB_PORT (default 3306), DB_NAME, DB_USER and DB_PASSWORD via environment variables; there are no default credentials, and root is rejected. Never commit real credentials.
- Remote production connections require DB_TLS=true with certificate verification; DB_TLS_CA optionally supplies the trusted CA PEM.
- Run `npm run db:check` to compare registered models against existing table and column names. It is read-only, exits nonzero on missing tables/columns, and does not validate types, indexes, or constraints.
- Start using `npm start` from `server/`.
- `GET /health/live`: process is reachable.
- `GET /health/ready`: checks authentication against the configured database; returns 503 if unavailable.
- Starting the server never calls `sequelize.sync()` or alters tables.

## Disposable development/test setup

Only run this against a newly provisioned **empty** database in an isolated development/test instance (not a shared, staging or production database).

After supplying the connection settings for that instance, set `NODE_ENV=test`, an explicit `DB_NAME` ending in `_test` (such as `algo_tailor_test`), and `DB_ALLOW_SCHEMA_INIT=true`. Run `npm run db:init-empty`. The command refuses existing tables and never uses force or alter.

Do not expect an existing database to be upgraded by this command. Existing schemas require versioned, reviewed migrations and backups before application.

## Tests

Run `npm ci` and `npm test` in `server/`. The lifecycle tests exercise fail-closed behavior without a network connection. The model registration test loads Sequelize models but does not connect to a database. The Database foundation workflow also provisions an isolated MySQL 8.4 baseline, attempts the schema bootstrap, and tests health readiness plus real company/branch persistence. It also runs the read-only schema compatibility check after initialization. The real database checks must pass before enabling client database access.

## Integration against the local development database

The selected server is local `127.0.0.1` database `algo_tailor_dev`. It already contained the 102 business tables, so `db:init-empty` must not be run against it. `npm run db:check` compares model tables case-insensitively with those stored names. `npm run db:migrate` records baseline `001_existing_schema` and does not alter business tables.

Authentication uses `users.username`, `users.password_hash`, and `users.email`. There is no user-to-company table, so an authenticated user can see every active company. Registration stays open only while `users` is empty. `JWT_SECRET` is required. Login is limited to 10 attempts a minute for each client address.

Sales, purchase, and receipt voucher creates copy balanced ledger lines into `transaction_ledgers`. Sales and purchase creates also write `stock_ledger.qty_in` or `qty_out`. The app does not invent a sales or tax ledger when the voucher does not supply one. `server/scripts/verify-integration.js` is the local persistence check.
