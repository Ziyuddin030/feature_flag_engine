# Feature Flag Engine

A small feature flag system with a REST API: define flags with a global default, override by user/group/region, and evaluate at runtime. Built with Rails 8 (API-only), PostgreSQL, and clear separation between HTTP layer and core evaluation logic.

---

## Run it

**Prerequisites:** Ruby 3.2+, PostgreSQL, Bundler.

```bash
git clone <repo-url>
cd feature_flag_engine
bundle install
# Edit config/database.yml if needed (username, password, port for PostgreSQL)
bin/rails db:create db:migrate
bin/rails server
```

Server runs at `http://localhost:3000`. Example calls:

```bash
# List features
curl -s http://localhost:3000/api/v1/features

# Create a feature
curl -s -X POST http://localhost:3000/api/v1/features \
  -H "Content-Type: application/json" \
  -d '{"feature":{"key":"dark_mode","enabled":false,"description":"Dark theme"}}'

# Update global state
curl -s -X PATCH http://localhost:3000/api/v1/features/<feature-id> \
  -H "Content-Type: application/json" \
  -d '{"feature":{"key":"dark_mode","enabled":true}}'

# Add user override (use feature_id from list/create)
curl -s -X POST http://localhost:3000/api/v1/feature_overrides \
  -H "Content-Type: application/json" \
  -d '{"feature_id":"<feature-id>","feature_override":{"level":"user","subject_id":"user-123","enabled":true}}'

# Evaluate (global / user / group / region)
curl -s -X POST http://localhost:3000/api/v1/feature_flags/evaluate \
  -H "Content-Type: application/json" \
  -d '{"key":"dark_mode","user_id":"user-123"}'
# => {"enabled":true}
```

**Tests:**

```bash
bundle exec rspec
```

Coverage is enforced at 80% (SimpleCov); current suite reaches 100% line coverage for app code (excluding boilerplate).

---

## Challenge requirements (validation)

| Requirement | Status |
|-------------|--------|
| **Phase 1 – Feature definition** | ✅ Unique key, global default (enabled/disabled), optional description |
| **Phase 1 – Feature lookup** | ✅ List all flags (`GET /api/v1/features`), get state via evaluate |
| **Phase 1 – Runtime evaluation** | ✅ Context: global → user override → group override → global default (user before group before default) |
| **Phase 1 – Level overrides** | ✅ User and group overrides; evaluation order as above |
| **Phase 1 – Feature mutation** | ✅ Create/update features; add overrides (POST), remove overrides (DELETE). Override *update* is “delete + create” (see tradeoffs) |
| **Phase 1 – Validation & errors** | ✅ Duplicate keys (422), missing feature (404), invalid params (400/422), rescue in `ApplicationController` |
| **Phase 2 – Region overrides** | ✅ Same precedence: user → group → region → global |
| **Phase 2 – Performance** | ✅ Evaluation uses repositories (DB today); design allows swapping to in-memory/cache without changing API or evaluator |
| **Design** | ✅ API layer (controllers) thin; domain (`EvaluationContext`, `FeatureFlagEvaluator`), repositories, models separated |
| **Tests** | ✅ Request specs (API), model specs, service spec for evaluator; precedence and edge cases covered; 80%+ coverage |

---

## Assumptions

- **Context identity:** User/group/region are opaque IDs (strings). No auth in this app; the caller passes `user_id`, `group_id`, `region` as trusted input.
- **Single region per request:** Evaluation context has one `region`; no multi-region resolution.
- **Override levels:** Exactly `user`, `group`, `region`. Stored and compared as strings; no hierarchy beyond the fixed precedence (user > group > region > default).
- **API only:** No UI; no authentication/authorization. Suitable for use as an internal or backend service.

---

## Tradeoffs

- **Override “update” = delete + create.** The spec asks for “adding, updating, or removing” overrides. Implemented: add (POST) and remove (DELETE). To “update” an override, delete and create again. A dedicated `PATCH /feature_overrides/:id` was skipped to keep the time box small and avoid extra branching in specs; adding it later is straightforward.
- **Evaluation hits the DB every time.** No in-memory or cache layer. Keeps the first version simple and correct; repositories are injectable so a cached or in-memory implementation can be plugged in for high QPS without changing the evaluator or API contract.
- **REST only.** No CLI or other interface. The core (`FeatureFlagEvaluator`, `EvaluationContext`, repositories) is interface-agnostic; only the controllers are HTTP-specific.
- **Errors as JSON with generic messages.** Validation and not-found errors return structure (e.g. `{ "error": "..." }` or `{ "error": [...] }`) but no machine-readable error codes. Good enough for a small API; a second iteration could add `code` or `type` for clients.

---

## What I’d do next

- **Another hour:** Add `PATCH /api/v1/feature_overrides/:id` to update level/subject_id/enabled without delete+create; one or two request specs.
- **Another day:** (1) Caching: in-memory or Redis cache for features and overrides, with TTL or invalidation on write. (2) Optional auth: API key or JWT and scoping of “who can create/update what”. (3) Audit log: table or event stream for feature/override changes. (4) Docs: OpenAPI/Swagger for the v1 API.

---

## Known limitations / rough edges

- **Database config:** `config/database.yml` may use a fixed user/port (e.g. `ror`/`password`/`5433`). Use a local copy or ENV if your setup differs; README assumes a default PostgreSQL install where `db:create` works.
- **No rate limiting or request validation** beyond Rails strong params; a production deploy would add throttling and possibly schema validation for JSON bodies.
- **Health check:** Rails’ default `GET /up` is present; no dedicated “readiness” check that verifies DB or dependencies.

---

## License

Private / challenge submission as required.
