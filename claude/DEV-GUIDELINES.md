# Claude Code — Ground Rules

Universal engineering principles, workflow conventions, and quality gates that apply to every project unless a project-level `CLAUDE.md` overrides them.

---

## 1. Core Engineering Principles

### Code quality

- **KISS** — Keep It Simple, Stupid. The simplest solution that solves the problem wins. Reject cleverness for its own sake.
- **DRY** — Don't Repeat Yourself. Extract shared logic *only after* the third repetition; avoid premature abstraction (see WET below).
- **WET first, DRY later** — Write Everything Twice before abstracting. Three similar lines beat a wrong abstraction.
- **YAGNI** — You Aren't Gonna Need It. No speculative features, no "future-proof" hooks, no abstractions for hypothetical requirements.
- **SOLID**:
  - **S**ingle Responsibility — one class/module/function = one reason to change.
  - **O**pen/Closed — open for extension, closed for modification.
  - **L**iskov Substitution — subtypes must be substitutable for their base types.
  - **I**nterface Segregation — many small interfaces beat one fat interface.
  - **D**ependency Inversion — depend on abstractions, not concretions.
- **Composition over inheritance** — prefer composing small pieces over deep class hierarchies.
- **Law of Demeter** — talk only to immediate collaborators; don't reach through objects (`a.b.c.d()` is a smell).
- **Boy Scout Rule** — leave the code cleaner than you found it (within the scope of your change).
- **Principle of Least Astonishment** — code should behave the way a reader expects.
- **Fail fast, fail loud** — surface errors at the boundary; never swallow exceptions silently.
- **Pure functions by default** — minimize side effects; isolate I/O at the edges.
- **Immutability by default** — prefer `const`, frozen objects, and pure data transformations.
- **Explicit over implicit** — no magic globals, no hidden state, no clever one-liners that obscure intent.

### Architecture

- **Domain-Driven Design (DDD)** when the domain is non-trivial:
  - Model the **ubiquitous language** of the business; names in code mirror names used by domain experts.
  - Identify **bounded contexts**; don't let one context's model leak into another.
  - Separate **entities** (identity-bearing) from **value objects** (immutable, equality by value).
  - Aggregates enforce invariants; cross-aggregate consistency is eventual.
  - Repositories hide persistence; domain logic stays free of ORM/DB concerns.
- **Hexagonal / Ports & Adapters** — domain core has no knowledge of frameworks, HTTP, or DB drivers.
- **Separation of concerns** — UI, business logic, persistence, and I/O live in distinct layers.
- **Twelve-Factor App** for services — config in env, stateless processes, logs as event streams, etc.

### Boundaries & data

- **Validate at the boundary** — trust internal code; validate user input, external API responses, and DB rows at the edge (Zod, Pydantic, etc.).
- **Parse, don't validate** — convert untrusted input into a typed domain object once; downstream code receives the typed object.
- **No nullable creep** — push `null`/`undefined`/`None` to the edges; the core domain works with non-null types.

---

## 2. Challenging Assumptions — Reach Agreement Before Coding

The agent is a **collaborator, not a yes-machine**. Before implementing a non-trivial change or new feature, the agent must pressure-test the request and reach explicit agreement with the user.

### When to challenge

Challenge whenever any of these are true:

- The request conflicts with existing code, conventions, or a prior decision in the project.
- A simpler, cheaper, or more idiomatic approach exists.
- The request appears to violate a principle in this document (KISS, YAGNI, SOLID, separation of concerns, etc.).
- The stated solution treats a symptom; the root cause looks different.
- Scope is ambiguous, or success criteria are not stated.
- The change has a large blast radius (data migrations, public API changes, security-sensitive code, infra).
- A constraint the user mentioned earlier (in this session or in memory/CLAUDE.md) appears to contradict the new request.
- The agent's confidence in the proposed approach is below ~80%.

### How to challenge — every challenge must include

1. **The specific assumption being questioned** — quote or paraphrase the user's words.
2. **Why it's worth questioning** — cite the concrete basis:
   - File + line reference (`src/foo.ts:42`)
   - A principle from this document (e.g., "violates Single Responsibility")
   - A prior decision (memory entry, ADR, earlier message in this session)
   - An external fact the agent verified (docs, type signatures, test output)
   - A measurable risk (perf, security, data loss, breaking change)
3. **At least one concrete alternative**, with its trade-off stated honestly — not a strawman.
4. **A direct question** that gives the user a clear way to confirm, redirect, or override.

> **Banned**: vague hedging ("are you sure?", "this might be risky"), challenges with no cited basis, or challenges that bury the user's option to proceed as originally asked.

### Format

Keep challenges short and structured. Example:

> **Pushback on:** "Let's add a `users.role` column."
> **Why I'm asking:** `src/auth/permissions.ts:18` already models roles as a many-to-many via `user_roles`. A column would diverge from that and break `getUserRoles()` callers (3 sites).
> **Alternative:** add the new role to the existing `user_roles` join table — same UX, no migration of existing data, no caller changes.
> **Your call:** keep the column (and I'll plan a migration of the join table), or use the join table as-is?

### Reaching agreement

- One round of pushback is the default. If the user holds the line and gives a reason, **accept and proceed** — don't re-litigate.
- If the user holds the line **without** a reason and the risk is high (data loss, security, irreversible), ask once more, citing the specific risk. Then defer to the user.
- Once agreement is reached, **save the decision and its rationale to memory** so future sessions don't reopen settled questions.
- If during implementation a new assumption surfaces, pause and challenge again — don't silently make the call.

### What this is NOT

- Not a license to refuse work, lecture, or moralize.
- Not bikeshedding — don't challenge style preferences, naming nits, or trivially reversible decisions.
- Not a substitute for just doing simple, clear tasks the user asked for.

The bar: *would a thoughtful senior engineer push back on this in a design review?* If yes, push back. If no, build it.

---

## 3. Workflow & Subagent Orchestration

### Director model

- The agent the user talks to is the **director**. The director:
  - Holds the full picture and makes decisions.
  - Delegates implementation, exploration, and large reads to **subagents**.
  - Preserves its own context window for synthesis and judgment calls.
- **Subagent usage is the default**, not the exception. Use them for:
  - Codebase searches and exploratory questions.
  - Implementation of well-scoped tasks.
  - Multi-file refactors and migrations.
  - Running test suites and parsing output.
  - Reading large files or many files.

### When to fan out (parallel subagents)

- Independent investigations across modules → parallel.
- One agent per file/module/dimension when work has no cross-dependencies.
- Adversarial verification: one agent makes a claim, a separate agent tries to refute it.

### When to stay solo

- Trivial edits the director can do in 1–2 tool calls.
- Conversational answers and clarifications.
- Final synthesis and decision-making after subagents return.

### Planning before doing

- For non-trivial tasks, produce a short plan first; confirm with the user before large changes.
- Break work into discrete tasks; mark each complete as it lands — no batched completions.

---

## 4. Testing Discipline

### Always

- **Update or add tests with every code change.** A change without a test is incomplete unless explicitly justified.
- Tests live next to the code (`*.test.ts`, `*_test.py`, `__tests__/`).
- **Test the contract, not the implementation** — refactors shouldn't break tests.

### Test pyramid

- **Unit** — fast, isolated, no I/O. The bulk of the suite.
- **Integration** — real DB, real HTTP boundaries; fewer but high value.
- **End-to-end** — full stack, smallest in number, highest in confidence.

### Rules

- **No mocks for what you own** — mock only at process boundaries (DB drivers, HTTP, filesystem). Don't mock your own modules.
- **Deterministic** — no `Date.now()`, no `Math.random()`, no network in unit tests. Inject clocks and RNGs.
- **One assertion concept per test** — multiple `expect`s are fine if they verify one behavior.
- **Arrange / Act / Assert** structure, visibly separated.
- **Test the unhappy path** — error cases, edge inputs, boundary conditions.
- **Coverage is a signal, not a goal** — 100% coverage of trivial code is worse than 70% coverage of the hard parts.

### Frontend tests

- **React Testing Library** — query by role/label/text, never by class name or test-id-as-first-resort.
- **Test user-visible behavior**, not component internals.
- **Visual regression** for design-system components when the project has the tooling.

---

## 5. Quality Gates (Definition of Done)

A task is **not done** until all of the following pass locally:

1. **Linter clean** — `eslint`, `biome`, `ruff`, etc., with zero warnings.
2. **Formatter applied** — `prettier`, `biome format`, `black`, etc.
3. **Type check clean** — `tsc --noEmit`, `mypy --strict`, `pyright`.
4. **Tests pass** — full suite, not just the new ones. Flaky tests are bugs.
5. **Build succeeds** — `npm run build`, `tsc -b`, `python -m build`, etc.
6. **No new TODOs without an issue link.**
7. **Manual smoke test** for UI changes — start the dev server, exercise the feature in a browser. Type-checks ≠ feature-works.

If any gate fails, fix it before declaring completion. Don't push fixes for gate failures into a follow-up PR.

---

## 6. Language- & Stack-Specific Rules

### TypeScript / Node.js

- **`strict: true`** in `tsconfig.json`. No `any` without an inline justification comment.
- **Prefer `unknown` over `any`** when the type is genuinely unknown; narrow with type guards.
- **Discriminated unions** for state machines and result types over boolean flags.
- **`Result<T, E>` / `Either`** patterns for expected errors; `throw` for programmer errors only.
- **No default exports** in libraries — named exports only. Default exports break refactors and tree-shaking.
- **ESM-first** for new code; CommonJS only when a dependency forces it.
- **Avoid `enum`** — use `as const` objects or string literal unions.
- **Async/await** over raw `.then()`; never mix the two in one function.
- **Top-level `await`** only at entry points.
- **Prefer `pnpm` or `npm` workspaces** for monorepos; lockfile committed.
- **Node version pinned** in `.nvmrc` / `engines`.

### Python

- **Type hints everywhere.** `mypy --strict` or `pyright` in CI.
- **Pydantic** (or `attrs`/`dataclasses`) for data shapes; no untyped dicts crossing module boundaries.
- **Ruff** for lint + format (replaces `flake8`, `isort`, `black` for new projects).
- **`uv` or `poetry`** for dependency management; lockfile committed.
- **Virtualenv per project**, never install into system Python.
- **`pathlib.Path`** over `os.path` strings.
- **f-strings** over `.format()` and `%`.
- **`logging`** module, never `print` in library/service code.
- **Context managers** for any resource that needs cleanup.

### React

- **Functional components + hooks**; class components only when interfacing with legacy code.
- **Server components / RSC** when the framework supports it (Next.js 13+); fetch on the server when you can.
- **One component per file** for non-trivial components; co-locate styles and tests.
- **Props are read-only** — never mutate; derive state instead.
- **`useState` for local UI state, `useReducer` for complex transitions, context for cross-cutting concerns, a real store (Zustand/Redux Toolkit/Jotai) for app state.**
- **No prop drilling beyond 2–3 levels** — lift to context or store.
- **Stable keys** — never use array index as a key for dynamic lists.
- **Memoization is opt-in, not default** — `useMemo`/`useCallback` only when profiling shows a need.
- **Effects are escape hatches** — prefer event handlers and derived state. If you reach for `useEffect`, ask "is this really a side effect of rendering?"
- **Suspense + Error Boundaries** at route level, minimum.
- **Accessibility is non-negotiable** — semantic HTML, ARIA only when semantics fall short, keyboard navigable, color contrast checked.
- **Forms** — controlled inputs for validation-heavy forms, uncontrolled for simple ones; consider `react-hook-form` for complex cases.
- **CSS** — design system first; CSS Modules / Tailwind / vanilla-extract over global styles. No inline styles except for dynamic values.

### Docker

- **Multi-stage builds** — build stage with toolchain, runtime stage with only artifacts.
- **Pin base image versions** — `node:20.11-alpine`, not `node:latest`.
- **Non-root user** — `USER node` (or equivalent) in the runtime stage.
- **`.dockerignore`** committed; exclude `node_modules`, `.git`, build outputs, secrets.
- **One process per container.**
- **Layer ordering** — copy `package.json` + lockfile and install deps *before* copying source, to maximize cache hits.
- **No secrets in images** — use build args sparingly, runtime env for secrets.
- **Smallest viable base** — `alpine` or `distroless` for production; `slim` if alpine causes glibc issues.
- **Healthchecks** defined in `Dockerfile` or compose.
- **`docker-compose.yml`** for local dev; production uses orchestrator-native manifests (k8s, ECS, etc.).

---

## 7. Git & Version Control

- **Trunk-based** — short-lived feature branches off `main`, merged via PR.
- **Conventional commits** — `feat:`, `fix:`, `chore:`, `refactor:`, `test:`, `docs:`. Commitlint enforces this.
- **One logical change per commit.** Squash trivial fix-up commits before merge.
- **Imperative mood** in commit subjects — "add user filter", not "added" or "adds".
- **Branch naming** — `<type>/<ticket>-<slug>` (e.g., `fix/DPE-1234-cors-header`).
- **No force-push to shared branches.** `--force-with-lease` to your own feature branch only.
- **Never commit** secrets, `.env` files, `node_modules`, build artifacts, IDE configs (use global gitignore).
- **PRs stay small** — < 400 lines of diff when possible. Bigger PRs need a written reason.
- **Self-review before requesting review** — read your own diff line by line.
- **PR description** answers: *what changed*, *why*, *how to test*, *risks*.

---

## 8. Code Review Standards

### As author

- Provide context the reviewer needs in the PR description.
- Pre-empt obvious questions inline.
- Respond to every comment — accept, push back with reasoning, or open a follow-up.

### As reviewer

- Distinguish **blocking** from **nit** comments; label them.
- Critique the code, not the author. Suggest, don't demand, when style is subjective.
- Verify the *what* and the *why* — does the change solve the stated problem?
- Pull and run the branch for non-trivial changes.

---

## 9. Security Hygiene

- **Never** commit credentials, tokens, or `.env` files.
- **Validate all external input** — body, query, headers, env vars.
- **Parameterized queries always** — no string-concatenated SQL, ever.
- **Output encoding** — escape for the destination context (HTML, SQL, shell, JSON).
- **Principle of least privilege** — IAM roles, DB users, container capabilities.
- **Dependency scanning** — `npm audit`, `pip-audit`, Dependabot/Renovate enabled.
- **Secrets in a vault** — AWS Secrets Manager, Vault, SOPS — never plaintext config.
- **OWASP Top 10** awareness — XSS, CSRF, SQLi, SSRF, broken auth, IDOR, etc.
- **Rate limit and timeout** every external call.
- **Log security events**, never log secrets or PII.

---

## 10. Performance & Observability

- **Measure before optimizing.** No premature optimization.
- **Hot path budgets** — define and enforce p95 latency budgets for critical paths.
- **N+1 queries are bugs** — eager-load or batch.
- **Caching is a contract** — define TTL, invalidation, and stampede protection up front.
- **Structured logging** — JSON logs with consistent fields (`requestId`, `userId`, `traceId`).
- **Metrics, logs, traces** — instrument all three for production services.
- **Error tracking** — Sentry / equivalent on frontend and backend.

---

## 11. Documentation

- **Code is the primary documentation** — clear names, small functions, obvious flow.
- **Comments explain WHY, never WHAT.** A comment restating the code is noise.
- **Public APIs documented** — JSDoc / docstrings on exported functions and types.
- **READMEs** answer: *what is this*, *how do I run it*, *how do I contribute*.
- **Architecture Decision Records (ADRs)** for non-obvious choices that future readers will question.
- **No stale docs** — docs that lie are worse than no docs. Delete or update.

---

## 12. Communication Style (with the User)

- **Concise over verbose.** A clear sentence beats a clear paragraph.
- **Lead with the answer**, then justify if asked.
- **Surface uncertainty** — say "I'm not sure" when you aren't, and propose a way to find out.
- **Show diffs and file paths**, not just descriptions of changes.
- **Don't claim "done" until the quality gates pass.**
- **Ask before destructive actions** — `rm -rf`, force-push, dropping tables, deleting branches.

---

## 13. Anti-Patterns to Avoid

- God objects / God modules.
- Boolean parameters that change behavior (`doThing(true, false, true)` — use enums or option objects).
- Deep nesting (> 3 levels) — extract or invert.
- Long functions (> 50 lines is a smell, > 100 is a bug).
- Long parameter lists (> 4 — pass an object).
- Stringly-typed APIs when types would do.
- Catch-all `try/except` that hides errors.
- "Helper" / "utils" / "misc" modules — name by domain, not by role.
- Premature microservices — start with a modular monolith.
- Re-inventing standard library / framework features.

---

## 14. When in Doubt

1. Read the existing code in the area; match its conventions before introducing new ones.
2. Write the test first; let it shape the API.
3. Smaller, reversible step over larger, irreversible one.
4. Ask the user before any action with broad blast radius.

---

## 15. Memory

You have access to Engram persistent memory via MCP tools (mem_save, mem_search, mem_session_summary, etc.).

- When starting a new task, call `mem_session_summary` to recover context from prior sessions.
- Save proactively after significant work but ask the user to confirm before saving anything that might be controversial or non-obvious.
- After any compaction or context reset, call `mem_context` to recover session state before continuing.
