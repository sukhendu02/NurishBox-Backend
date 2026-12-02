# Tests

Organize runnable tests as `test/<type>/<module>/<name>.test.js`. Unit tests
mock model methods. Integration tests make read-only checks against the
configured PostgreSQL database.

`fixtures/` holds sample data used by tests. `manual/` holds scripts that are
run directly and are excluded from the automated test command.

Run the unit suite with `npm test` or `npm run test:unit`.
Add new unit test files to the `test:unit` command in
`package.json` until a file discovery command is configured.

Run `npm run test:db` for the read-only live PostgreSQL driver and kitchen schema checks.
Run `npm run test:all` for both unit and database checks; it requires a
reachable database configured through `DATABASE_URL`.
