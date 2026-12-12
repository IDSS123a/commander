# ENGINEERING_RULES.md — Universal Engineering Standards
# Commander — Project Operating System
# Version 1.10.1 — December 2026

---

> These rules apply to every project under IDSS123a.
> Project-specific rules are in the project Constitution.
> When a project rule conflicts with this document, the project rule wins for that project.
>
> **Severity:** 🔴 CRITICAL  🟡 STANDARD  🟢 PREFERRED
> **Status:** `[ACTIVE]` `[DEPRECATED: reason, date]` `[SUPERSEDED BY E-XX]`

---

## E-1. TypeScript `[ACTIVE]` 🔴 CRITICAL

- `"strict": true` in every `tsconfig.json` — mandatory, no exceptions
- No `any` types — ever
- No `@ts-ignore` — ever
- No `as unknown as X` casts — if you need one, the design is wrong
- All shared types in `types/index.ts`
- All API shapes defined as Zod schemas in `lib/validation/schemas.ts`
- Every async function has an explicit return type annotation
- No implicit `undefined` returns
- When narrowing a discriminated union parsed from an API response
  (e.g. `{ deleted: true } | { deleted: false; blockers: X }`),
  use an explicit literal comparison — `if (result.deleted === false)` — never `if (!result.deleted)`. The negation form has been observed
  to fail to narrow the union correctly in some TS configurations,
  leaving the discriminant field typed as possibly undefined even
  after the check.

---

## E-2. Validation — Zod on Every Boundary `[ACTIVE]` 🔴 CRITICAL

All inputs validated with Zod. All schemas in `lib/validation/schemas.ts`.
Never write inline validation logic. Never repeat a schema.

```
// Correct
import { DocumentUploadSchema } from '@/lib/validation/schemas';
const result = DocumentUploadSchema.safeParse(body);
if (!result.success) return { success: false, error: result.error.message };

// Never
if (!body.name || body.name.length > 100) { ... }
```

Zod validates at every system boundary:

- API route inputs
- Server Action inputs
- Form submissions (with React Hook Form + Zod Resolver)
- External API responses (parse before trusting)

**Known pitfall (Zod 3.25.x):** `.default()` fields make `z.infer<>` mark that field — and sometimes sibling fields in
nested array objects with no default of their own — as optional
in the inferred type, even though `.safeParse()` guarantees the
value is present at runtime. If this version is in use: hand-write
the TypeScript interface instead of `z.infer<>`, use the Zod schema
purely for runtime validation, and cast `parsed.data as ManualType` once, immediately after the success check. Otherwise: pin Zod below
3.25, or confirm the bug is fixed in whatever version is current.

---

## E-3. Forms `[ACTIVE]` 🟡 STANDARD

Use **React Hook Form** with **Zod Resolver** for all forms.

```
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { LoginSchema } from '@/lib/validation/schemas';

const form = useForm({ resolver: zodResolver(LoginSchema) });
```

Never use uncontrolled native HTML forms for business logic forms.

**Accepted alternative (AUDIT-003, confirmed in production):** a
single-field or few-field form driven entirely by a Server Action —
`<form action={serverAction}>` + `FormData` + `useState` for pending/
error UI, with the same Zod schema validating inside the action — is
not a violation of this rule. It satisfies E-2's "Zod on every
boundary" without RHF's client-side wiring. Reach for RHF once a form
has cross-field validation, dynamic field arrays, or complex
client-side UX; don't add it to a simple form just to satisfy the
letter of this rule when the Server Action pattern already covers the
substance (Zod validation, no inline logic).

---

## E-4. Security `[ACTIVE]` 🔴 CRITICAL

| Requirement               | Standard                                                                                                                                                                                                 |
| ------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Authentication            | Defined per project. Default: email + password only.                                                                                                                                                     |
| Password hashing          | bcrypt, cost factor minimum `12`                                                                                                                                                                         |
| Sessions                  | HTTP-only cookie, `SameSite=Strict`                                                                                                                                                                      |
| RBAC                      | Enforced at API/Server Action level. Never trust client-side role claims.                                                                                                                                |
| Input validation          | Zod on every route and Server Action. Reject and log invalid inputs.                                                                                                                                     |
| File validation           | MIME type + extension whitelist + size limit on every upload                                                                                                                                             |
| File content verification | MIME type from the client is a claim, not a fact — verify actual file content (magic bytes) matches the claimed type before storing, not just the reported Content-Type/extension.                       |
| Outbound email content    | Any user-controlled free text (title, name, message body) embedded in an outbound HTML email MUST be HTML-escaped before insertion. Any user-controlled text placed in an email SUBJECT line must have embedded `\r\n` stripped (defense-in-depth even if the mail provider's API already sanitizes it). Write this as one shared helper, not re-implemented per feature. |
| Secret management         | `.env` only. Never commit. Never log. Never expose to client.                                                                                                                                            |
| Service keys              | Server-side only. Never in client bundle. Never in component files.                                                                                                                                      |
| CSV/Excel export          | Any user-controlled free text (name, title, any free-field) written into a CSV/Excel export MUST be checked for formula-injection risk before writing: text starting with `=`, `+`, `-`, or `@` can be interpreted as an executable formula when the recipient opens the file. Minimum protection: prefix with a literal apostrophe before writing the cell. |

**Confirmed-safe RBAC pattern:** resolve role via a server-side profile
lookup keyed by the verified auth-provider user id, on every request —
never decode a role from the JWT payload or trust a header. Verify
this live: a forged/garbage token, a token for a different role, and
direct route calls bypassing the UI must all be correctly rejected
because role never came from client-supplied data.

**Named pitfall (Vibe-Coding Journal, PDL-050, 2026-09-18, 🔴 CRITICAL,
live in production):** a library whose name or API implies
verification but only decodes (e.g. `jwt-decode`) provides ZERO
signature guarantee on its own — a forged token carrying a real user's
id passes straight through unless the auth provider's own
verification call (e.g. Supabase `auth.getUser(token)`, a JWKS
signature check) is what actually runs. This was live in production,
caught only when the forged-token test this rule already requires was
finally performed. A code comment claiming "verification happens
elsewhere" is a claim to trace and prove, never to trust.

**Pre-push secret audit covers text AND binaries:** before the first
push of any repository (and after any history-affecting change), audit
the full history for secrets. A text grep over `git log --all -p` is
blind to binary blobs — git prints "Binary files differ" and never
exposes their content, so a secret inside a tracked archive survives
the entire audit unseen. List tracked binaries explicitly
(`git ls-files` filtered by non-text extensions) and either inspect
them directly (`unzip -l` for archives) or record them as explicitly
out of audit scope — never silently. Derived artifacts
(`node_modules/`, build output, `.zip` exports) must never be tracked
at all; discovering them at first-push time is the expensive way to
learn this.

**Known limitation to disclose, not silently accept:** banning/
disabling a user via most auth providers (Supabase Auth included)
blocks new logins immediately but does NOT invalidate an
already-issued access token — it remains valid until its natural
expiry (often ~1h), because ban status is checked at token issuance,
not on every verification. Document this in the project Constitution
and surface it in the admin UI rather than building a custom
revocation blocklist, unless the project's risk profile specifically
requires instant cutoff.

**Public endpoints that take an email or identifier answer uniformly
(v1.6).** A public "request access / request a document / reset" endpoint
returns the same response whether or not the address already exists or
was already approved — otherwise it becomes an enumeration oracle.
SPA 404 pages set `<meta name="robots" content="noindex">` (a rewrite-to-
index SPA returns HTTP 200 for every path — a soft 404).

**Live credentials: diagnose by properties, stop after two failures
(Weekly Menu, 2026-10-25).** Before asking an owner for a secret, probe
the external service read-only without credentials (SMTP greeting, EHLO,
QUIT; DNS for SPF/DKIM/DMARC). When a login then fails, compare the
secret only by properties (raw vs loaded length, character classes,
booleans), never by value, and stop after two failed attempts: hosts
such as cPanel cPHulk lock the account or IP. The next step goes to the
owner or the provider, with a ready question.

---

## E-5. Error Handling `[ACTIVE]` 🔴 CRITICAL

Every async operation must have a `try/catch`. No silent failures. Ever.

Every caught error must:

1. Log to server console: timestamp, location, message, stack
2. Log to `audit_log` table (for write operations)
3. Return a user-friendly message — never expose stack traces or internals to users

Standard response shapes — use these everywhere:

```
// Error response
{ success: false, error: string, code?: string }

// Success response
{ success: true, data: T }
```

A caught error is not "handled" just because it doesn't crash the
server. Before falling back to a generic 500, check for the specific,
anticipatable failure reasons — resource not found (404), conflicting/
duplicate state (409), permission denied (403) — and return the
precise status with a specific message. Generic 500 should mean
"truly unexpected," not "an admin acted on a stale ID" or "tried to
reuse an email that already exists."

**A successful external call is not a successful result (AUDIT-003):**
an AI provider call (or any external API) returning HTTP 200 means
the *call* succeeded — it says nothing about whether the payload is
complete or usable. Truncated/malformed output that fails to parse
downstream, then gets silently skipped by a broad catch, looks
identical to "working correctly" until someone checks the actual
data months later. Log and count every parse/validation failure on
data from a "successful" external call as loudly as any other error.

**A timeout inside a key/endpoint rotation loop is retryable, not
terminal (Vibe-Coding Journal, PDL-027 2026-09-14 and PDL-090
2026-09-26):** when a call rotates across several keys or endpoints on
a classified failure (429, 5xx, an auth error), a request that instead
hangs past its own configured timeout must rotate to the next key
exactly the same way, not throw immediately and abandon every
remaining key. Two separate live production outages, six weeks apart,
were both this exact shape: a stalled request ended the whole rotation
attempt on whichever key or source happened to be slow, however many
healthy ones were left untried. Only a genuine network-level failure
that happens before any endpoint-specific response (DNS, connection
refused) is not a per-key issue and may fail the call immediately.

---

## E-6. API Routes and Server Actions `[ACTIVE]` 🔴 CRITICAL

Every API route and Server Action must follow this exact sequence:

```
1. Authenticate    (is the user logged in?)
2. Authorise       (does their role permit this action?)
3. Validate        (Zod schema on request body)
4. Execute         (business logic)
5. Return          (standardised response shape)
```

Every API route must have a JSDoc comment block:

```
/**
 * POST /api/documents/upload
 * Role required: admin, super_admin
 * Body: DocumentUploadSchema
 * Response: { success: true, data: { documentId: string, status: 'staging' } }
 * Errors: 401 (unauthenticated), 403 (wrong role), 422 (validation), 500 (server)
 */
```

**Step 2, Authorise: check every relevant flag already in hand, not only the primary one (Vibe-Coding Journal, PDL-107, 2026-10-24).** A user-blocked flag was already being read and carried on the verified-user object, but the admin authorisation check only looked at the role, never at that flag. Blocking an administrator's account stopped new sign-ins but did nothing to a session that already had a valid token. When adding or reviewing an authorisation check, list every flag the function already has available on the user object and confirm each one that should matter is actually read, not only the one the check was originally written for.

---

## E-7. State Management `[ACTIVE]` 🟡 STANDARD

Follow this priority order. Only descend when the level above is insufficient.

```
1. Server state in Server Components      (no client JS needed)
2. Server Actions                         (mutations, form submissions)
3. React Context                          (shared UI state across components)
4. useState / useReducer                  (local component state)
```

Never use Redux, MobX, or Zustand without explicit written approval
in the project `DECISION_LOG.md`.

---

## E-8. Monitoring and Error Tracking `[ACTIVE]` 🟡 STANDARD

- **Sentry** for error tracking — install from project start, not as an afterthought,
  **unless the project's privacy rules forbid third-party telemetry on
  personal data** (Weekly Menu, PDL-002): then structured server logs with
  error codes only, never request bodies, addresses or menu/child data
- **Project-specific LLM monitoring** — defined in each project Constitution
- Log at INFO level: significant user actions (login, document upload, quiz completion)
- Log at ERROR level: all caught exceptions with full context
- Never log: passwords, tokens, API keys, personal data
- **Redact by allowlist, not by discarding the whole body.** "Never
  log the secret" and "never log anything from the error response" are
  different rules — conflating them destroys the diagnostics a
  post-mortem needs. When redacting an external API's error body,
  extract the specific fields known to be safe (quota id, retry delay,
  status string) into the log line; never the key, the request URL, or
  free-text message fields.
- **An external trigger/monitor whose failure notification derives
  from its own request timeout will false-alarm on every run** longer
  than that timeout. Check this before enabling any such notification;
  if the timeout is shorter than the real expected duration, disable
  the notification rather than tuning it — normalized false alarms
  train you to ignore the real one. Success/failure signal comes from
  the application's own logic, never from the caller's opinion of its
  request.

---

## E-9. Naming Conventions `[ACTIVE]` 🟢 PREFERRED

| Element               | Convention             | Example                 |
| --------------------- | ---------------------- | ----------------------- |
| Files                 | kebab-case             | `document-upload.ts`    |
| React components      | PascalCase             | `QuizCard.tsx`          |
| Functions             | camelCase              | `getActiveChunks()`     |
| Constants             | SCREAMING\_SNAKE\_CASE | `MAX_QUIZ_QUESTIONS`    |
| Database tables       | snake\_case            | `document_chunks`       |
| Database columns      | snake\_case            | `created_at`            |
| CSS classes           | kebab-case             | `quiz-option-btn`       |
| Environment variables | SCREAMING\_SNAKE\_CASE | `GEMINI_API_KEY_1`      |
| Feature folders       | kebab-case             | `features/quiz-engine/` |

No abbreviations except: `req`, `res`, `id`, `url`, `api`, `db`.
Write `document` not `doc`. Write `chapter` not `chp`. Write `question` not `qst`.

---

## E-10. Documentation `[ACTIVE]` 🟡 STANDARD

Every new module must update these (where applicable):

- JSDoc on all exported functions and classes
- `schema-audit.md` if database schema changed
- `.env.example` if new environment variable added
- API JSDoc block on every new route or Server Action
- `constants/index.ts` for every new named constant
- `CHANGELOG.md` — one line per feature: `[DATE] [FEATURE] Description`
- `DECISION_LOG.md` if a significant technology or architecture choice was made

**Commit messages follow Conventional Commits:**
`feat:` / `fix:` / `chore:` / `docs:` / `refactor:`
Max 72 characters. No period at end. Do not deliberate — apply mechanically.

---

## E-11. Forbidden Patterns `[ACTIVE]` 🟡 STANDARD

Never do these without explicit written approval in the project `DECISION_LOG.md`:

| Pattern                                       | Reason                                  |
| --------------------------------------------- | --------------------------------------- |
| Hardcoded hex/pixel values in component files | Use design tokens                       |
| Raw SQL repeated in multiple files            | Use repository functions                |
| `console.log` in production routes            | Use structured logging                  |
| Magic numbers anywhere                        | Name them in `constants/index.ts`       |
| Inline `style={{}}` for layout                | Use Tailwind classes OR CSS custom-property design tokens (`var(--space-4)`, `var(--color-brand)`) declared in the project's `DESIGN_SYSTEM.md` — the substance being enforced is "no magic values," not "must be Tailwind." A hardcoded literal (`#ffe0e0`, `12px`) inside either approach is the actual violation (AUDIT-003). |
| `setTimeout` for logic flow control           | Use proper async/await                  |
| Fetching data directly in a React component   | Use Server Components or Server Actions |
| Business logic inside UI components           | Move to domain layer                    |
| Skipping `.env.example` update                | Always update when adding env vars      |
| Decoration/effect CSS utilities that set layout properties (`position`, `display`, sizing) | Custom utilities declared after Tailwind win the cascade and silently override `absolute`/`hidden` on the element (personal-web-page S03: a card collapsed) |
| Side effects (analytics, timers, storage writes) inside a React state updater | Updaters must be pure — StrictMode calls them twice. Mirror state in a ref and run the effect outside |
| Test/fixture rows with realistic future dates in production tables | They silently satisfy "already exists for today" idempotency checks once the calendar catches up. Delete in-session, track as a cleanup item, or use sentinel values (`1970-01-01`, `is_test` flag) |
| A border-removal class and its matching thick-border class on different Tailwind breakpoint prefixes (`sm:border-r-0` paired with `md:border-4`) | Tailwind emits breakpoint blocks in ascending order, so the later block silently re-applies what the earlier one removed. Invisible from the class names alone, only visible in `getComputedStyle` (Vibe-Coding Journal, PDL-097). Keep every border-removal class on the exact same breakpoint prefix as the thick border it is meant to share |

---

## E-12. Environment Gotchas (learned the hard way) `[ACTIVE]` 🟡 STANDARD

- **Never name a server's port env var bare `PORT`.** Some dev/
  hosting sandboxes export a global `PORT` for the primary web
  process — a second process (e.g. an API server alongside a Vite
  dev server) binding the same name collides. Use a distinct name
  (`API_PORT`) for any secondary process; let the real deploy
  target's assigned `PORT` take priority only in production.
- **npm scripts may run through `cmd.exe`, not bash**, depending on
  the launching tool/OS. Inline `VAR=value command` syntax fails
  silently there. Use `cross-env VAR=value command` in any script
  that sets an environment variable.
- **`UNABLE_TO_VERIFY_LEAF_SIGNATURE` on outbound HTTPS** from a
  Node process launched inside certain sandboxes (proxy/AV doing
  TLS interception the OS trusts but Node's bundled CA store
  doesn't) — fix with `NODE_OPTIONS=--use-system-ca` (Node ≥22.9).
- **"Sensitive"-typed Vercel env vars are write-only.** Once set,
  the plaintext is unrecoverable through any channel — `vercel env
  pull` still exits 0 but writes the literal string `[SENSITIVE]`,
  indistinguishable from a real value unless checked. Piping it onward
  (e.g. into `gh secret set`) silently installs a garbage credential
  that surfaces only as 401s a full round trip later. To replicate a
  Sensitive value to another platform: generate a NEW value, set it on
  both sides in the same step, then verify with a real authenticated
  request before reporting done.
- **Anything a production script invokes (`npm run start`, cron
  workers, build tools like `tsx`/`cross-env` themselves) must be
  listed in `dependencies`, never `devDependencies`.** Local dev
  never notices because local `npm install` installs both — this
  is invisible until a real production platform runs
  `npm install --omit=dev` and every deploy fails. Verify by
  actually running `npm install --omit=dev && npm run start` locally before trusting a deploy config — reusing an
  already-populated `node_modules` will never surface this.
- **A long-lived CLI/API session token used for infrequent admin
  operations should be assumed expired after a multi-week real-world
  gap, and verified with one cheap real call before being relied on.**
  (Vibe-Coding Journal: `corrections/SPRINT_08_LESSONS.md` #11, the
  Vercel CLI after a six-week gap; PDL-048, 2026-09-18, the Supabase
  Management API token; and the same Supabase token again on
  2026-09-26 — never renewed after PDL-048 had already flagged it
  dead once.) Don't discover this mid-task; check first when resuming
  work after a long gap or reaching for a rarely-used admin token.

- **Supabase / Vercel / Git / DNS (v1.6 — personal-web-page):**
  (1) `supabase config push` with a partial `config.toml` resets
  unrelated auth settings (MFA, email confirmation) to local defaults —
  change single settings in the dashboard. (2) The Supabase CLI login
  can expire within hours — run `supabase projects list` before CLI
  work and batch the test and its cleanup in that window. (3) Git Bash
  `curl` on Windows sends non-ASCII arguments in the ANSI code page
  ("Šehić" arrives as invalid UTF-8) — send UTF-8 bodies from a file
  (`--data-binary @body.json`). (4) Git Credential Manager can silently
  start requiring interactive login and hang a push — push with
  `GIT_TERMINAL_PROMPT=0`, a timeout and
  `-c credential.helper= -c "credential.helper=!gh auth git-credential"`.
  (5) Email DNS (Resend): a leftover SPF TXT on the same host as the new
  CNAME, or an old DKIM TXT next to the new one, keeps verification
  failing — delete the old records. (6) Vercel per-deployment URLs are
  immutable snapshots — always give the Director the production domain;
  when previews are behind Vercel login, run `vite preview --host` on
  the Director's PC (localhost + LAN IP for the phone).
- **Test tooling that lies (v1.6):** hidden preview panes and background
  tabs freeze `requestAnimationFrame` (animations stay at `initial`,
  rAF-scheduled code never runs); `vite preview` and `serve` send no
  compression and `http://localhost` gets no brotli; `serve -s` applies
  rewrites before `index.html` (Vercel checks the filesystem first).
  Verify animation-dependent UI through DOM state, speed per E-15.
- **A push is not an instant deploy (Vibe-Coding Journal, 2026-10-02).**
  `git push` to the branch a host deploys from does not mean the new
  code is already serving traffic — the build/deploy takes real time.
  Manually firing an external trigger (a GitHub Actions
  `workflow_dispatch`, a webhook) against a brand-new route right
  after push can hit the PREVIOUS deployment still live at that URL
  and get a plain 404, which looks identical to a real routing
  mistake. Confirm the new route is actually live by polling it until
  the response changes, rather than guessing a fixed sleep or trusting
  the push itself as the signal:
  `until [ "$(curl -s -o /dev/null -w '%{http_code}' URL)" != "404" ]; do sleep 5; done`
- **Next.js / Turbopack and browser tooling (Weekly Menu, October 2026):**
  - After new CSS tokens or a new `@custom-variant`, the Turbopack dev
    server can keep serving the old CSS even after a restart. Stop it,
    delete `.next/dev`, start again; before blaming the code, look for the
    rule in the production build's CSS.
  - Headless Edge below about 500 px wide clips the page instead of laying
    it out; measure phone widths in a real browser viewport
    (`scrollWidth` vs `innerWidth`).
  - An in-app preview pane may render a local HTML file as a static
    snapshot without its relative images, and in phone emulation may
    return a stale screenshot. Trust DOM state (opacity,
    `document.getAnimations()`), or a region zoom.
  - Entrance animations move, never fade: content that starts at
    opacity 0 stays invisible wherever frames are skipped. Use
    `animation-fill-mode: backwards`, so no lasting transform turns a page
    section into the containing block of the fixed dialogs inside it.
  - React dev mode runs effects twice: write a "once per session" flag
    when the thing has happened (timer end, user action), not when the
    effect starts.
  - After a session change (sign-in, MFA, new password) do a full page
    load; a client navigation during a dev rebuild can hang on a stale
    router entry. Do not edit code while the owner tests on the dev
    server.
  - Git Bash (MSYS) rewrites `/dev/...`-style arguments, including inside
    a curl `-w` format string; set `MSYS_NO_PATHCONV=1` for such checks.
  - A hosting platform's import screen may offer "integrations" for a
    service the project already uses (Vercel → Supabase). They create
    new resources and inject their own keys; skip them and enter the
    existing settings by hand.

**Learned from (IBL Lesson Planner, v1.8.0):** JavaScript `\b` is ASCII-only, so č ć š ž đ are not word characters (use Unicode lookarounds); a persisted SDK session survives a closed tab, so in-tab idle timers miss "came back tomorrow"; Playwright `addInitScript` runs on every navigation; a cross-origin mock must send the real API's CORS exposure headers (e.g. `content-range`) or the page reads nothing and a screenshot shows a bug that does not exist; a component placed beside another zone must size itself by its container (ResizeObserver), not the viewport; a cloud environment can allow a host while the session's permission check still refuses the command — then cross-browser proof comes from the owner's devices.

- **Platform pre-flight before the first production deploy (v1.9.0).**
  Mechanically verify, at the platform's dashboard/docs, not from memory:
  (a) the git commit-author email matches an account authorized to deploy
  (private repos enforce this hard — TEAM_ACCESS_REQUIRED);
  (b) every auth-related dashboard setting the code depends on (site URL,
  OTP length, templates); (c) every direct DB write has a verified grant;
  (d) with a nonce CSP, `next build` lists every page as dynamic.
- **A scheduled check that is always green proves nothing (v1.8.1 —
  personal-web-page).** `curl` exits 0 on HTTP 4xx/5xx unless called with
  `--fail`, so a keep-alive workflow ran "success" for weeks while every
  request was rejected ("Invalid API key") and the project paused anyway.
  Every scheduled check asserts the status code (and, where possible, the
  content) explicitly and fails the run otherwise; read one real run's log
  after creating it.

- **An alert must reach the owner (v1.10.1 — personal-web-page).** GitHub
  emails a failed scheduled workflow to the account that last edited it, not
  to the repository owner: a daily health check failed for 14 days in a row
  and nobody was told. Send the alert to the owner directly (e.g. Resend
  from the workflow, `if: failure()`), give the workflow a test switch, and
  prove the path once with a real test email. The sender domain must be
  verified in the same provider account as the key.

---

## E-13. Mechanically Checkable Rules Ship as Automation `[ACTIVE]` 🟡 STANDARD

*Added: v1.3, July 2026*

If a rule can be checked by a script — forbidden strings, secret
patterns, lint gates, banned file types, required files — it is
enforced by tooling, not by an instruction the ACA is expected to
remember:

- **ACAs with lifecycle hooks (e.g. Claude Code):** ship the check as
  a hook in `.claude/hooks/` — see `automation/` for templates,
  including the configurable `project-guard.js`. The hook runs at the
  system level; the ACA cannot forget it.
- **ACAs without hooks (graceful degradation):** the same script runs
  as a manual pre-commit step (`node .claude/hooks/project-guard.js`),
  listed as one line in the project's Done Checklist — never as a
  re-explained procedure.

A rule enforced by a hook must NOT also live on as a "remember to
check X every time" paragraph in project documents — delete the
paragraph when the hook lands. Discipline-dependent enforcement is
the failure mode this rule eliminates: a manual pre-commit audit,
run faithfully for weeks, still let one violation slip into a pushed
file. A hook makes that class of failure structurally impossible.

**A local hook only covers pushes that go through the ACA's own
session.** A push made another way — a teammate's machine, GitHub's
own web "upload files" flow — bypasses every local hook entirely; this
is exactly how a tracked binary artifact slipped past the local guard
into this very repository (AUDIT-002). `automation/.github/workflows/
project-guard.yml` runs the identical `project-guard.js --scan` check
server-side on every push and PR, closing that gap. Install it via
`install-automation.bat` like every other automation file; it stays
inactive (not failing) on repos with no
`.claude/project-guard.config.json`, same contract as the hook itself.

**A read-only script can enforce its own read-only-ness the same way (Vibe-Coding Journal, PDL-099, 2026-10-24).** A backup or export script that must never write can ship with its own test that reads the script's own source text and fails the build if `insert`, `update`, `delete`, `upsert` or `rpc` ever appears in it. The property holds for every future edit automatically, not only for the version someone reviewed by eye.

**A guard must not fail open on its own broken config (Weekly Menu, S00 and S01).** A shell edit corrupted a regex in `project-guard.config.json`; the guard then reported "no active config", which reads like "clean". After any config change, run `--scan` against a file with a known violation, not only against the clean project. Candidate for the hook itself: print a WARNING when the config exists but does not parse.

**Learned from (IBL Lesson Planner, v1.8.0):** hooks crashed silently for two months because a crash and a violation were both `exit 1` and a failing hook fails open in a session; only CI showed it. Bootstrap must smoke-test every hook with `{}` on stdin.

---

## E-14. Schema/Config Changes — Mandatory Consumer Enumeration `[ACTIVE]` 🟡 STANDARD

*Added: v1.5.3, August 2026 — learned on the IDSS Timetable project*

When a data structure (config, schema, model) used by more than one part
of the system is extended — e.g. a field added to a shared config that
both a backend and a frontend form read — the ANALYSIS phase
(`FEATURE_LIFECYCLE.md` Step 1) must explicitly enumerate every consumer
of that structure and confirm, for each one, whether it needs a change.
Never assume "it will work because one layer is correct."

**Mandatory test for every new/changed field:** a round-trip test
(load → save → compare), not just a whole-object test. Without this,
new fields silently disappear in forms that don't yet know about them —
this happened twice on the same project before the rule was formalised.


---

## E-15. Performance Claims Require Stable Measurement `[ACTIVE]` 🟡 STANDARD

*Added: v1.6, September 2026 — learned on personal-web-page*

1. Judge speed on the HTTPS production (or production-equivalent) URL —
   never on `vite preview`, `serve` or plain `http://localhost` (no
   brotli, different routing).
2. A performance decision needs **≥ 5 interleaved runs per variant**
   (A, B, A, B, …) or PageSpeed Insights runs (pagespeed.web.dev);
   report the median and the spread, not a single number.
3. Before a performance-motivated architecture change (SSR, prerender,
   framework switch), write the acceptance metric and the measurement
   method into the sprint document and get the Director's agreement.
4. Known traps: never fade in (`opacity: 0`) the LCP element — LCP waits
   for the animation; never force a route-only library (e.g. supabase-js)
   into a `manualChunks` vendor chunk — it gets preloaded on every page.

**Learned from:** local Lighthouse against the same production URL
ranged 58 → 37 between runs; a full prerender sprint was shipped and
rolled back on one noisy comparison, and afterwards neither "better" nor
"worse" could be proven. Real wins that survived measurement: removing
supabase-js from the homepage (−181 KB), non-blocking font CSS, a
preloaded LCP portrait without fade-in (desktop 79 → 91).

**Learned from (IBL Lesson Planner, v1.8.0):** measure the "before" state on production BEFORE merging — compare the PR's HTTPS preview deployment with production, interleaved; after the merge the old version cannot be measured on production any more. A bundler `manualChunks` group can collect shared helpers and then load on every page (a "motion" chunk did); on-demand pages add a round trip unless the opened route's files are preloaded. A split that wins one metric and loses another is not done.

---

## E-16. PostgREST `.in()` Id-List Limits `[ACTIVE]` 🟡 STANDARD

*Added: v1.6.3, October 2026 -- learned on Vibe-Coding Journal (PDL-105, PDL-106)*

`.in(column, ids)` sends every id in the request itself, as part of the query string. Past a few hundred ids this overflows the request's own HTTP headers and the call fails outright, not gracefully, with an error that gives no hint the cause was list length. An id list built from a real, growing table can reach this size without anyone deliberately choosing a large number.

Chunk any such list at 100 ids per request, both for a count and for the matching rows, rather than sending the whole list in one call. Where the real need is "rows matching a relationship," prefer a server-side filter through an embedded join instead of building a client-side id list at all; it avoids the limit entirely and is usually the faster query besides.

**The standard anti-join trick does not work for a to-many embedded relation on PostgREST.** The documented pattern for "rows with no related row" (`select=*,table!left(id)&table.id=is.null`) returns every row unfiltered against a to-many embed, since PostgREST represents "no related rows" there as an empty array, not SQL NULL, so the `is.null` filter never matches. Verify this directly against the real schema before relying on it; do not assume the documented pattern works for every relation shape.

**Embeds over two tables with more than one foreign key between them must name the key (Weekly Menu, 2026-10-25).** `menus.current_revision_id` and `menu_revisions.menu_id` link the same two tables, so an unnamed embed failed with PGRST201 on the hosted project only: an in-process Postgres test (PGlite) never runs PostgREST and cannot see it. Name the FK in the embed, and add a schema test that every embed the repository uses is unambiguous.

---

## E-17. Text with Escapes Is Edited Only with File Tools `[ACTIVE]` 🟡 STANDARD

*Added: v1.7.0, October 2026 -- learned on Weekly Menu (S00, S03)*

Regexes, Windows paths, `$$`, `﻿`, backticks and non-ASCII text written through `sed`, `perl` or `node -e` strings are silently corrupted: one escape level disappears, or the substitution matches nothing and reports success. It happened seven times in one project: a guard config regex (the guard then went inactive, S00), regex backslashes three times, a Windows path in the owner's instructions, `$$` in a JavaScript `String.replace` replacement (it means a single `$`, and a migration stopped parsing), and a perl substitution with Bosnian letters that changed nothing (S03).

Any line that contains an escape, a regex, a path or non-ASCII text is written with the Edit/Write tools. Shell edits are for plain ASCII only. When a replacement string must contain `$`, pass a replacer function (`() => text`) or use a named dollar tag (`$fn$`).

---

## E-18. Owner-Run SQL Scripts `[ACTIVE]` 🔴 CRITICAL

*Added: v1.7.0, October 2026 -- learned on Weekly Menu (migrations 006, 011, test-data cleanup)*

A script the owner runs in a hosted dashboard's SQL editor does not run the way a local test runs it. The Supabase SQL editor committed statement by statement, so a migration that relied on a temporary table across statements failed at its final check after half of it had applied (006). The owner twice pasted the Markdown instructions instead of the `.sql` file (011).

- Destructive scripts are **one `DO` block**: all or nothing, and any trigger or lock switched off inside it is switched back on inside it. No temporary objects across statements.
- A **read-only preview script comes first**, showing exactly what will change and what stays.
- The script is **tested on a migrated copy** with realistic rows: sent, locked and corrected records next to rows that must survive; a second run must be harmless.
- The instruction names the exact `.sql` file and how to recognise it (its first line is `-- Migration: …`, not `#`). Where possible, put the SQL on the owner's clipboard or in the outbox as the only file to open.
- Before a re-run after a failure, read the current state with a read-only check; never assume the failed run changed nothing.

**Learned from (IBL Lesson Planner, v1.8.0):** the Supabase SQL editor shows only the last statement's result, so a preview returns ONE result set; rehearse on a copy built from a LIVE schema dump (the repository migrations did not match production); a live adversarial check can run safely on production as one `DO` block that acts as a real signed-in user and ends with `RAISE EXCEPTION` carrying the result, so it always rolls back (`04_LIVE_CHECK_changes_nothing.sql`, 8/8 on production).

---

## E-19. Owner-Lockout Rehearsal for Identity Migrations `[ACTIVE]` 🔴 CRITICAL

*Added: v1.7.0, October 2026 -- learned on Weekly Menu (migration 006, Senior Developer review)*

A migration that changes how the owner's own account is recognised or authorised is the one change that can lock the owner out of the system that would fix it. It ships with: a rehearsal test on live-shaped data (the owner can still sign in and reach the admin functions afterwards), pre- and post-checks inside the script, and a tested rollback script. The owner's first instruction step compares the live state with the rehearsed one, because the ACA usually cannot see the hosted database.

---

## E-20. An Authorization Matrix Ships with Every Role-Model Change `[ACTIVE]` 🟡 STANDARD

*Added: v1.7.0, October 2026 -- learned on Weekly Menu (ADR-10, PDL-039)*

Changing who may do what (a new role, moving approval from the director to the menu-entry person) lands together with a test that walks the matrix: role × table × operation × organisation × assurance level, including the refusals. Only then may UI work use the new model. In the source project this caught a read-only assistant who could still have changed approval state directly.

---

## E-21. Dependent Fields Refresh; a Flag Is Not Enough `[ACTIVE]` 🟡 STANDARD

*Added: v1.7.0, October 2026 -- learned on Weekly Menu (PDL-039, PDL-043)*

When one field is derived from another (a translation, a total, a code), changing the source recomputes or re-requests the dependent value. Marking it "check this" is not enough when the mark may already be set: after an AI photo reading every English field was already marked, so correcting the Bosnian dish name added no new signal, and the misread English ("Portuna cream soup") could be confirmed. Results of the async refresh update state functionally (`set(current => …)`), never from a captured value, or edits made while waiting are lost.

---

## E-22. Stored Content Is Never Regenerated by the AI; Additions Are Appended `[ACTIVE]` 🔴 CRITICAL

*Added: v1.8.0, November 2026 -- learned on IBL Lesson Planner (Sprint 05, Sprint 06)*

AI output that ADDS to stored content (a rubric, a video, a new version of a section) is appended to the stored text deterministically, word for word, as numbered amendments; the original stays byte for byte. The AI is never asked to regenerate a stored document "including" the addition. If replacing stored content is unavoidable, the result is checked for completeness against what it replaces (every section still there, not much shorter), shown to the user before it is saved, and the replaced text is kept for a one-click restore. A "success" message is shown only after the visible result is checked.

**Learned from:** IBL Lesson Planner — "Ugradi u plan" asked the AI to rewrite a saved lesson plan with the conversation's suggestions: once it dropped the whole UDICA section, once it reduced a requested rubric to one sentence (Director catches, Sprint 06). Earlier a section rewrite reported success on an empty card (Sprint 05). Numbered amendments ("AMANDMAN 1, 2 …") fixed it; a test checks every original line is still there, in order.

---

## E-23. Zero-Tolerance Output Rules Are Enforced After Generation `[ACTIVE]` 🟡 STANDARD

*Added: v1.8.0, November 2026 -- learned on IBL Lesson Planner (Sprint 05, Sprint 06)*

A prompt instruction reduces a failure; only a deterministic layer after generation guarantees it is gone. When an output rule allows no exception (a language's template lines, a forbidden character, Markdown leftovers), apply it in one display/export layer used by every surface, and measure it on what the user actually sees.

**Learned from:** IBL Lesson Planner — prompt amendments cut German plans copying Bosnian template lines from 3/13 to 1/7, never to 0 (Sprint 05); rule lines, Markdown and spaced dashes reached the screen (Sprint 06). One display layer (`display.ts`) reached 0.

---

## E-24. Lazy-Loaded SPAs Survive a Release While Open `[ACTIVE]` 🟡 STANDARD

*Added: v1.8.0, November 2026 -- learned on IBL Lesson Planner (Sprint 06)*

Users keep tabs open across releases. A page that loads code on demand reloads once (rate-limited) on the bundler's chunk-load error event (`vite:preloadError`); the SPA catch-all rewrite never covers `/assets/*`, so a missing chunk is a clean 404, not HTML; and the opened route's chunks are preloaded from `index.html`, so on-demand pages add no round trip.

**Learned from:** IBL Lesson Planner — after a merge, "Word dokument" in an open tab asked for the previous release's chunk and got `index.html` ("MIME type text/html"); the export failed until Ctrl+F5.

---

## E-25. Code Shared by Two Runtimes; Every CI Step Runs Locally Before Push `[ACTIVE]` 🟡 STANDARD

*Added: v1.8.0, November 2026 -- learned on IBL Lesson Planner (Sprint 05, Sprint 06)*

A source file imported by two runtimes (Vite and Deno, browser and server) uses runtime-neutral imports: relative paths with explicit extensions, no bundler aliases. Before a push, run every command of the CI workflow locally, including the second runtime's checks (e.g. `npx -y deno@2 check|test`), not only the unit tests and the type check.

**Learned from:** IBL Lesson Planner — a `@/` alias added to a file that the Deno eval script also imports failed `deno check` in CI (PR #48); a cloud worker restart had removed Deno and tests ran through a shim (Sprint 05).

## E-26. Deploy Identity Equals Commit Identity `[ACTIVE]` 🟡 STANDARD

*Added: v1.9.0, November 2026.*

The git commit-author email used by any automated builder matches an account authorized to deploy on the target platform, and that identity pair is recorded in the project's OPS notes. After ANY change of repository visibility, collaborator set or platform connection, run a deploy verification immediately — a green CI build alone does not prove delivery.

**Learned from:** BGT — the block fired twice with two different unverified identities (Sprint 00: `direktor@idss.ba` post-migration agent `agent@bgt.local`, then a GitHub noreply); making the repo private silently re-armed the check (BGT-DL-070/071).

---

## E-27. Static Derived Artifacts Carry Provenance `[ACTIVE]` 🟡 STANDARD

*Added: v1.9.0, November 2026.*

Any static artifact derived from an external source (knowledge snapshot, reading cards, fixture corpus) records, next to its build script: build date, source snapshot reference, and a staleness statement — what upstream changes are NOT included. Upstreams that update continuously are documented as NOT covered unless a sync path exists.

**Learned from:** BGT — the knowledge core was a static snapshot while its upstream product updated daily; nothing in the rules made the staleness visible until an explicit Owner-ordered audit (BGT-DL-069).

---

## E-28. Every Refund Path Is Paired With a Cap `[ACTIVE]` 🟡 STANDARD

*Added: v1.9.0, November 2026.*

Every "free on failure" / refund path is paired with a per-day cap or an idempotency key. A refund loop is a quota-bypass vulnerability class: failure → refund → retry consumes infinite service.

**Learned from:** BGT — the fallback path refunded credits on failure, making the absolute 2-prompt limit bypassable; found by stress analysis and fixed with a daily degraded cap + refund-only-on-nothing-delivered (BGT-DL-034, L2 wall runs).

---

## E-29. Security-Test Fixtures Are Forged at Runtime `[ACTIVE]` 🟡 STANDARD

*Added: v1.9.0, November 2026.*

Security-test fixtures (JWTs, tokens, signatures) are constructed at runtime, never committed as literals — host secret scanners cannot distinguish a fixture from a leak, and a rejected push surfaces as misleading transport errors. When a push is rejected by secret scanning, diagnose via a control push of a known object before assuming corruption.

**Learned from:** BGT — push protection blocked a legitimate forged-JWT RLS test fixture; the fix (runtime forging + full history rewrite) cost a forensic cycle (BGT-DL-062).

---

## E-30. Canonical Elements Are Written by the System; LLM Gates Are Calibrated `[ACTIVE]` 🔴 CRITICAL

*Added: v1.10.0, December 2026.*

Wherever an element of model output is canonical (a marker, a fixed rule sentence, a placeholder convention), the system writes or rewrites it itself; only content goes back to the model. Every check code sent back to a model carries a one-line explanation in words. An LLM gate (critic, judge) is calibrated on seeded defects before it is trusted; a gate whose scores never fall below the bar is not a gate.

**Learned from:** BGT — an LLM paraphrased required elements past regex gates and failures became fallback rates (2026-11-29); an LLM critic scored visibly cut prompts up to 100 (forensic audit 2026-11-29); the live build delivered no prompt for case T21 because the composer wrote "[Assumption]" in every revision while the feedback carried only the code `mixed_uncertainty_convention` (BGT-DL-090).

---

## E-31. Measure With a Calibrated, Available Instrument, Twice `[ACTIVE]` 🔴 CRITICAL

*Added: v1.10.0, December 2026.*

An A/B comparison between builds is valid only when both ran interleaved under the same conditions and the measuring instrument (critic, judge) was available in at least 90% of cases; the report states that availability, and a run below it is void. The judge is calibrated on its own disagreements before builds are tuned against it. A release needs a valid win on two separate days. A single-case win is a hypothesis, never evidence. A batch that never started (platform startup failure) is rerun, never counted.

**Learned from:** BGT — critic unreachable in 19 of 30 cases from quota exhaustion (2026-11-29); version 8 measurement void at critic 21/30 (2026-12-02); the judge punished labelled assumptions and placeholders in opposite directions (2026-12-02); the same build moved by about 4 wins between runs; version 10 won its single-case retest 2:0 and then lost the full run 15/5/8 against 16/1/13 (BGT-DL-094).

---

## E-32. Prompt Rules Must Not Contradict Each Other `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

Before a change to the rules a product gives an LLM, list every rule that speaks about the same element and reconcile them in one place. A fix aimed at one output format stays scoped to that format; changing a rule that every prompt carries needs its own A/B before it is bundled with other changes.

**Learned from:** BGT — "unknowns become [placeholders]" stood beside "never leave square-bracket placeholders", so a sponsorship email left "£[amount]" in every price (case T26, lost in both builds); "(assumption)" in the instructions against "[Assumption]" rejected by the product's own check (T21); banning every bracket instead made the answer invent club, company and director names (2026-12-06).

---

## E-33. The Owner Never Types a Secret Into a Tracked File `[ACTIVE]` 🔴 CRITICAL

*Added: v1.10.0, December 2026.*

Secrets are entered only into a platform's secret store, or into a copy outside the repository through a helper command. Before committing any file the Owner may have touched, diff it. The secret guard carries patterns for literal passwords and connection strings with a password.

**Learned from:** BGT — the Owner was told to replace a password placeholder in a SQL file inside the repository; the next `git add` committed the real database password to the private repo, and the guard had no pattern for it (2026-11-29; placeholder restored, password rotated, two guard patterns added).

---

## E-34. Model Output Is Never Repaired by Cutting `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

Over-limit model output goes back for revision or fails visibly; it is never truncated to fit a schema or a length limit.

**Learned from:** BGT — lenient `.slice(0, max)` in the agent schemas silently cut 7 of 21 production prompts mid-sentence, and the critic still scored them up to 100 (forensic audit 2026-11-29).

---

## E-35. A Stand-In Carries a Dated Removal Ticket and a Visible Label `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

Every stand-in (a deterministic stage instead of the planned model, a static snapshot instead of a live source) has a dated removal ticket, and while it faces users it is labelled as such and never consumes what the product promises.

**Learned from:** BGT — the stage-1 deterministic composer was shown to the Owner as the product ("Ovo je sramota", 2026-11-22); the static knowledge core and keyword retrieval meant for one sprint outlived the cancelled Sprint 3 (2026-11-29).

---

## E-36. Source Ranking Is Architecture `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

When the Owner ranks knowledge sources, the ranking is built into pipeline order and gates (source A first, B and C only refine), not into a retrieval weight. Ask for the precedence among sources at design time.

**Learned from:** BGT — the Owner ranked the book "Mastering Prompt Engineering" above the other two sources ("To je ogromna greška", 2026-11-29); the original design had treated all three as equal keyword retrieval (BGT-DL-077).

---

## E-37. Marketing Reach Matches the Product's Access Rules `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

Before a paid campaign starts, its targeting is checked against every access gate of the product (region, age, invitation), and the full sign-up path is verified live from inside the target region. Launch checks left TODO block the campaign.

**Learned from:** BGT — worldwide LinkedIn ads produced no sign-up request from anyone but the Owner (Resend log, 2026-12-06), while the product blocks the EEA, Switzerland and the UK; the live SMTP check (Sprint 01 task 1B-05) had stayed TODO since 2026-11-22.

---

## E-38. A New Provider Is Probed Before It Is Integrated `[ACTIVE]` 🟡 STANDARD

*Added: v1.10.0, December 2026.*

A new AI or service provider first gets a probe that prints status codes and the start of the reply only (never keys), one tiny call per model; integration code is written only after a real answer, and the probe result is recorded in the decision log.

**Learned from:** BGT — SambaNova (402 on every model), GitHub Models (a 2-character "OK" body) and Cerebras (bank card required) were rejected by probes in one afternoon; Cloudflare Workers AI passed and was integrated the same day (BGT-DL-092).

---

*Commander v1.10.1 — IDSS123a Organisation*
