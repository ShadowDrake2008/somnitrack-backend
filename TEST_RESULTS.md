# Actual verification report
Environment: Node.js 22.16.0, npm 10.9.2. Date: December 9, 2026.

- `npm install`: FAILED (EAI_AGAIN DNS resolution for registry.npmjs.org). No lockfile generated; dependency installation/compatibility not verified.
- `npm run test:core`: PASS, 7 tests passed, 0 failed, actual Node test runner output in verification/core-test.log.
- `npm run build`: PASS, JavaScript syntax only (no dependency resolution or runtime verification).
- `npm run test`: BLOCKED, core tests pass; Vitest not installed. HTTP assertions NOT RUN. Initial attempt with native test runner also failed to import Supertest; final configuration uses Vitest for HTTP tests.
- `npm run test:live`: BLOCKED, missing dotenv/Supabase SDK and development credentials; real RLS/database tests NOT RUN.
- Deployment, SQL migration execution, actual Gemini requests, audit: NOT RUN.

| Acceptance ID | Expected | Observed | Status |
|---|---|---|---|
| T01 | 480 minutes | 480 in unit test | PASS (unit); HTTP NOT RUN |
| T02 | HTTP 400 for invalid records | validation rejected missing/reversed/future/excessive and invalid fields | PASS (unit); HTTP NOT RUN |
| T03 | persist and retrieve | no live DB | NOT RUN |
| T04 | CRUD and updated trends | HTTP suite blocked | NOT RUN |
| T05 | daily totals, missing nulls | 900 total, 450 average, missing null, same day 2 logs | PASS (unit); HTTP NOT RUN |
| T06 | persist preferences and recalculate goals | goal calculation changed from 1 to 0 when target raised | PASS (unit goal logic); persistence/HTTP NOT RUN |
| Additional | DST, timezone, normalization, mock insights | 420 minutes across spring-forward, correct IST wake day, mock labelled | PASS (unit) |
| Additional | RLS, unauthorized, duplicate, rate limit, AI fallback | suites written, blocked | NOT RUN |

This is not a production-readiness certification. Run all suites locally and apply the SQL migration on a dedicated development project before integration or deployment. Vitest integration tests use injected fake authentication and in-memory repositories; live tests separately exercise real RLS.
