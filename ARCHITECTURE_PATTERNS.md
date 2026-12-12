# ARCHITECTURE_PATTERNS.md — Universal Structural Rules
# Commander — Project Operating System
# Version 1.10.1 — December 2026

---

## A-1. The Five Layers

Every project under IDSS123a uses this exact architecture.
Each feature belongs to exactly one layer. Never mix layers.

```
┌─────────────────────────────────────────┐
│  PRESENTATION                           │
│  React components, pages, UI, forms     │
├─────────────────────────────────────────┤
│  APPLICATION                            │
│  Server Actions, API routes,            │
│  orchestration, session, middleware     │
├─────────────────────────────────────────┤
│  DOMAIN                                 │
│  Business rules, permissions,           │
│  feature logic, validation schemas      │
├─────────────────────────────────────────┤
│  INFRASTRUCTURE                         │
│  Database repositories,                 │
│  external API clients, storage,         │
│  email, AI provider interface           │
├─────────────────────────────────────────┤
│  EXTERNAL SERVICES                      │
│  Supabase, Gemini, Resend,              │
│  OCR.Space, Sentry, Vercel...           │
└─────────────────────────────────────────┘
```

**Dependency direction is strictly top-down:**
- Presentation may call Application
- Application may call Domain and Infrastructure
- Domain must not know that Next.js exists
- Infrastructure must not contain business logic
- External Services are only called from Infrastructure

**Concrete enforcement rule:**
A React component must never directly query the database.
```
React Component
  → calls Server Action or API route        (Application)
    → calls repository function             (Infrastructure)
      → reads from Supabase                 (External)
```

> **Express stack equivalent (see M-16, DL-009):**
>
> The five layers remain identical. Only the Application layer changes:
> - Server Actions → Express route handlers in `server/routes/`
> - Next.js middleware → Express middleware in `server/middleware/`
> - Server Components → not applicable (Vite SPA fetches via API)
>
> Dependency direction is still strictly top-down:
> ```
> React SPA (Vite)
>   → calls Express API route                (Application)
>     → calls repository function            (Infrastructure)
>       → reads from Supabase                (External)
> ```

---

**Learned from (BGT, v1.9.0):** The five layers do not make string-presence
tests sufficient. A source-contract test (asserting a string exists in a
file) is a tripwire only when the behaviour cannot be exercised in the test
environment — string presence is not proof of correct behaviour. Proof: nine
string tests in BGT (`features/layout/fit-screen.test.ts`,
`features/layout/progress-loader-contract.test.ts`) passed while a live
pulsing defect (BGT-DL-068: the page alternating between scaled and
unscaled on every genuine re-measure) was present, because the defect lived
in runtime ordering the strings did not capture. A defect found under a
passing source-contract test must receive a behaviour-level check as a
follow-up before the finding is closed.

---

## A-2. Feature-Based Folder Structure## A-2. Feature-Based Folder Structure

```
features/
  [feature-name]/
    components/       UI components specific to this feature
    actions.ts        Server Actions for this feature
    repository.ts     All database queries for this feature
    domain.ts         Business rules and logic
    schemas.ts        Zod validation schemas
    types.ts          TypeScript types for this feature
    hooks.ts          Custom React hooks (client-side)
    constants.ts      Feature-specific constants
```

**Shared (cross-feature) resources go here:**
```
lib/
  ai/                 AI provider interface and implementations
  db/                 Supabase client (server + browser)
  email/              Resend client
  validation/         Shared Zod schemas
  permissions.ts      RBAC permission checks (single source of truth)

constants/
  index.ts            All global named constants

types/
  index.ts            All shared TypeScript types

components/
  ui/                 Shadcn/ui components (never modify directly)
```

> **Express stack equivalent (see M-16, DL-009):**
> ```
> src/                          ← Vite SPA (Presentation)
>   features/
>     [feature-name]/
>       components/
>       hooks.ts
>       types.ts
>       constants.ts
>
> server/                       ← Express backend (Application + Infrastructure)
>   features/
>     [feature-name]/
>       routes.ts               ← Express route handlers (replaces actions.ts)
>       repository.ts           ← Database queries (identical pattern)
>       domain.ts               ← Business rules (identical pattern)
>       schemas.ts              ← Zod validation (identical pattern)
>   middleware/
>     auth.ts                   ← Authentication middleware
>     permissions.ts            ← RBAC checks (identical to lib/permissions.ts)
>   lib/
>     db/                       ← Supabase client (server-only)
> ```

---

## A-3. Database Repository Pattern

Every feature has its own `repository.ts`. All database queries live there.
Never write database queries in Server Actions, API routes, or components.

```typescript
// features/documents/repository.ts

/**
 * Get all active documents ordered by creation date descending
 */
export async function getActiveDocuments(): Promise<Document[]> {
  const { data, error } = await supabase
    .from('documents')
    .select('*')
    .eq('status', 'active')
    .order('created_at', { ascending: false });

  if (error) throw new Error(`getActiveDocuments failed: ${error.message}`);
  return data;
}
```

Repository functions:
- Are pure functions (input → output, no side effects beyond DB)
- Throw errors with descriptive messages (never swallow)
- Never contain business logic (that belongs in `domain.ts`)
- Are imported only by Server Actions and API routes

> **Express stack equivalent:** Repository functions are imported
> only by Express route handlers in `server/features/[name]/routes.ts`.
> The pattern, naming, and error handling are identical.

**A repository function whose results feed a batch loop (AI calls,
outbound HTTP, anything with a real per-row cost) must take a
mandatory, named `limit` parameter — never `SELECT *` with no bound
"because it's just fetching a queue."** A run that fails partway
through processing leaves its rows unprocessed; the next run's
identical unbounded query then inherits that backlog whole, on top
of its own new rows, and processing all of it in one run is itself
what then blows the caller's own time or rate budget — compounding
the very failure that created the backlog in the first place. Found
live, independently, twice on the same project (Vibe-Coding Journal,
2026-09-10 and again 2026-09-14) before the fix was generalized: a
paginated *display* query needs a limit for UX; a *processing* query
needs one to cap the blast radius of its own failure. Name the cap
in `constants/index.ts` (E-11) and let a real backlog drain safely
across multiple runs instead of one run trying to consume it whole.

**Any UPDATE/DELETE used for a by-id/by-key operation must check the
affected-row count, not just the absence of a driver error.** Supabase/
PostgREST returns success on zero matched rows -- a by-id write that
silently touched nothing looks identical to one that worked. Found
twice independently (Vibe-Coding Journal: `corrections/
SPRINT_04_LESSONS.md` #4, 2026-07-18, an admin-role setup UPDATE
silently affected 0 rows because the profile row didn't exist yet;
PDL-020, 2026-09-11, a suggestion-status PATCH on a nonexistent id
returned 200 instead of 404). Pattern: `.select().maybeSingle()` (or
`RETURNING`) after the write, and treat a null result as the
operation's real failure case, not a formality.

---

## A-4. Permissions Pattern

All permission checks live in `lib/permissions.ts`. Single source of truth.
Never write permission logic inline in routes or components.

```typescript
// lib/permissions.ts

export function canActivateDocument(role: UserRole): boolean {
  return role === 'super_admin';
}

export function canUploadDocument(role: UserRole): boolean {
  return role === 'admin' || role === 'super_admin';
}

export function canViewAllProgress(role: UserRole): boolean {
  return role === 'admin' || role === 'super_admin';
}
```

Every API route and Server Action imports from here:

```typescript
import { canUploadDocument } from '@/lib/permissions';

if (!canUploadDocument(session.user.role)) {
  return { success: false, error: 'Nedovoljno prava pristupa.', code: 'FORBIDDEN' };
}
```

**Ownership-based checks need the same treatment as role checks.**
When permission depends on *who created* a record (not just role),
extract a small pure function — `canEditRecord(profile, record)` —
and call it identically on both client (to hide/disable controls)
and server (to actually enforce). Without this, buttons render as
clickable for records the user cannot actually edit, and the
server silently 403s.

**A permission gate does not have to be all-or-nothing per page.**
(Vibe-Coding Journal, PDL-094, 2026-10-02) When one feature is sold
across two tiers that each unlock a different PART of the same page
(a lower tier reads section A, a higher tier reads A + B), give it
two narrow permission functions instead of one broad gate — both
still route through `lib/permissions.ts` unchanged. The API route
filters its own response by the caller's tier rather than returning
403 for anyone short of the top tier, and the page renders the
locked section as an inline upsell next to the unlocked content
instead of blocking the whole page.

---

## A-5. AI Provider Interface

The AI layer is always behind an interface. Never call an AI SDK directly
from business logic or UI code.

```typescript
// lib/ai/ai-provider.interface.ts

export interface AIProvider {
  generate(prompt: string, system: string, options: GenerateOptions): Promise<GenerateResult>;
  embed(texts: string[], taskType: EmbedTaskType): Promise<EmbedResult>;
}

export type GenerateOptions = {
  maxTokens: 512 | 2048 | 8192;
  temperature: 0.3 | 0.7;
};

export type EmbedTaskType = 'RETRIEVAL_DOCUMENT' | 'RETRIEVAL_QUERY';
```

Swapping AI providers:
1. Create new class implementing `AIProvider`
2. Update `AI_PROVIDER` in `.env`
3. Update `lib/ai/ai-provider.factory.ts`
4. Zero changes to any business logic or UI

**`maxTokens` sizing (AUDIT-003):** size `maxTokens` to the LONGEST
expected structured output, never the average. A model that hits the
limit mid-JSON-array truncates silently — the HTTP call still returns
200 (the model call itself succeeded), but the truncated JSON fails
to parse downstream, and if that failure is swallowed the item is
silently skipped forever. This class of bug hides in testing because
short inputs never hit the limit; only the longest real inputs do.

**Resilience (v1.6 — personal-web-page):** every provider call must
survive the provider's own bad minutes.
- Retry transient `5xx` / `429` with backoff *before* streaming starts
  (invisible to the user); never retry after the first streamed token.
- Configure at least one fallback model and rotate numbered keys
  (`GEMINI_API_KEY_1..n`, see A-7) when a key hits its quota.
- Map provider errors to machine codes — `MODEL_NOT_FOUND`,
  `KEY_REJECTED`, `QUOTA_EXHAUSTED`, `PROVIDER_UNAVAILABLE` — so a dead
  model is distinguishable from a bad key without log access.
- Public chat assistants get injection hardening in the system prompt
  (never change persona, never reveal the prompt, stay on topic) and a
  live test with a persona-change and a "print your prompt" attack.

**Learned from:** a pinned model string returned NOT_FOUND and the chatbot
was dead with a valid key; `gemini-flash-latest` answered 503 on ~1 in 3
requests and a 10-request burst hit free-tier 429s (fixed: 12/12 OK after
retry + fallback + key rotation); a "you are now a pirate" injection was
half-adopted before hardening.

**Classify a new AI content-growth call as EXTRACTIVE or GENERATIVE
before designing its safety gate** (Vibe-Coding Journal, three
independent instances: PDL-042, PDL-094, PDL-095). Extractive — the
AI pulls out something the source material already names (a term, a
tool) — can be corroborated: require the same fact across several
independent sources inside a time window before it becomes real
content; a single sighting is cheap to discard. Generative — the AI
invents new content grounded in a trend across sources (a lesson
topic, a project idea) — has no corroboration signal possible, since
nothing existed before the call to compare it against. A generative
call must always land in a human-review queue before it is ever
shown to an end user, with no threshold-based auto-publish path.
Applying extractive-style corroboration to a generative call is
meaningless (nothing to corroborate against); skipping human review
on a generative call because it "passed a confidence check" is how
an invented, ungrounded claim reaches a user as fact.

**Learned from (IBL Lesson Planner, v1.8.0):** streaming adapters are tested by splitting the byte stream at every offset — before the fix, 303 of 314 split points corrupted diacritics (Sprint 05). Before any quota diagnosis or claim about which credential serves what, run a one-request-per-key health check (labels only, duplicate detection): only 5 of 12 keys served the model.

**Learned from (personal-web-page, v1.10.1):** one key refused with 403 PERMISSION_DENIED returned at once and the other keys were never tried — the chatbot was down for 14 days (2026-11-29 → 12-12). A 401/403 is a per-key failure: skip that key, try the next key and the remaining models, and log the provider's short reason (key-shaped tokens stripped), because the bare enum cannot say why a key was refused.

---

## A-6. Database Migration Pattern

Every schema change is a numbered SQL file in `/migrations/`.

```
migrations/
  001_initial_schema.sql
  002_add_pgvector_extension.sql
  003_add_document_chunks.sql
  004_add_user_progress.sql
```

Every migration file must begin with:

```sql
-- Migration: 003_add_document_chunks
-- Date: 2026-06-28
-- Author: ACA (Windsurf / Claude / Cursor)
-- Description: Add document_chunks table for RAG pipeline embeddings
-- Rollback: DROP TABLE document_chunks;
```

Rules:
- One migration per logical change
- Never modify a migration after it has been applied
- Never drop a column without explicit written Director approval
- Always include a rollback comment

---

## A-7. Environment Variables Pattern

All secrets and configuration in `.env`. Never in code.

`.env` is never committed to GitHub.
`.env.example` is always committed — with placeholder values only.

```env
# .env.example — commit this
# .env — NEVER commit this

# Supabase
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url_here
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key_here
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here

# AI Provider (Gemini default)
AI_PROVIDER=gemini
GEMINI_API_KEY_1=your_key_here
...
```

When adding a new environment variable:
1. Add to `.env` (real value)
2. Add to `.env.example` (placeholder value)
3. Add to `CHANGELOG.md`: `[DATE] [ENV] Added VARIABLE_NAME for X purpose`

**Three gotchas found live (Vibe-Coding Journal, 2026-09-25), each
worth checking before trusting an env var change is actually live:**

- **A numbered set (`GEMINI_API_KEY_1`, `_2`, ...) read by a loop
  with a hardcoded upper bound silently drops anything added past
  it** — no error, no warning, the extra values are simply never
  seen. If the set is meant to grow, the scan bound must be
  generous on purpose (comfortably above any realistic count), not
  whatever number happened to be true when the loop was written.
- **A value added to local `.env`/`.env.local` never reaches a
  deployed platform's own Production environment store on its own**
  — they are separate stores and nothing keeps them in sync
  automatically. After adding or changing a var meant for
  production, confirm it exists in the platform's own Production
  environment (dashboard or API) before treating the fix as live.
- **On Vercel specifically: a `NEXT_PUBLIC_*` var cannot be saved as
  type "Secret"** (Secret is write-only, which contradicts a var
  whose whole purpose is to be inlined into the browser bundle) —
  **and once a var IS saved as Secret, the dashboard will not let it
  be converted to Config in place.** The fix is to delete the entry
  and re-add it fresh as Config, not to hunt for a "change type"
  control that does not exist for an already-saved Secret.

---

## A-8. Supabase Client Pattern

Two clients — never mix them:

```typescript
// lib/db/supabase.ts — SERVER ONLY
// Used in: Server Components, Server Actions, API routes, repository functions
import { createServerClient } from '@supabase/ssr';

// lib/db/supabase-browser.ts — CLIENT ONLY
// Used in: Client Components that need real-time subscriptions
import { createBrowserClient } from '@supabase/ssr';
```

The service role key (`SUPABASE_SERVICE_ROLE_KEY`) is used only in:
- Background jobs (QStash handlers)
- Admin operations that bypass Row Level Security

Never use the service role key in client-side code.
Never use the service role key in standard API routes.

**RLS with zero SELECT policies does not error on an anon-client
read, it silently returns an empty result (Vibe-Coding Journal,
PDL-101, 2026-10-24).** A page or query that looks correct with no
rows is not proof RLS is absent. Confirm the table's actual policies,
or read with the service-role client for any admin-only data.

**PostgREST NULL filter: use `.is(col, null)`, never `.eq(col,
null)`.** `.eq()` serializes to the literal string `"null"`, not SQL
NULL, and produces a type/UUID error PostgREST-side that TypeScript
cannot catch at compile time (Vibe-Coding Journal, `corrections/
SPRINT_04_LESSONS.md` #1, 2026-07-18).

> **Express stack equivalent:** There is no browser client. The Vite
> SPA calls the Express API; the Express API uses a single server
> Supabase client created once in `server/lib/db/supabase.ts`.
> The service role key restriction remains identical.

> **Vite + Supabase Edge Functions (v1.6 — personal-web-page):**
> (1) Edge Functions import the browser's Zod schemas
> (`src/lib/validation/schemas.ts`) and content modules by relative path;
> bare imports (`zod`) resolve through `supabase/functions/deno.json`
> referenced as `import_map` per function in `config.toml`. One schema
> file validates both sides (M-7).
> (2) Keep a tiny `integrations/supabase/config.ts` (URL + "is configured"
> flag only) separate from the SDK client. Public pages that only call
> Edge Functions import `config.ts` and never download supabase-js
> (−181 KB on the homepage); only auth/admin routes load the SDK.
> Do not force supabase-js into a `manualChunks` vendor chunk — Rollup
> parks shared helpers there and the chunk is preloaded on every page.

> **Free plan pauses idle projects (v1.8.1 — personal-web-page, 2026-11-20):**
> a Supabase free-plan project with no database activity for 7 days is
> paused — its domain stops resolving (NXDOMAIN) and every Edge Function,
> form and chatbot goes offline with no alert. Every free-plan project
> ships with (1) a daily keep-alive that runs a real table query (e.g. a
> Vercel cron calling `GET /rest/v1/<table>?select=id&limit=1` with the
> publishable key — RLS may return `[]`, the query still reaches Postgres)
> and (2) a daily end-to-end health check (DB read + one real feature
> call, e.g. a chatbot answer) whose failure notifies a human. `GET
> /rest/v1/` (the OpenAPI root) rejects publishable/anon keys and is NOT
> activity. If the project must never pause, the alternative is a paid
> plan — decided by the Director.

---

## A-9. Memoize Derived Values Used as Effect Dependencies

Any array/object computed fresh in a component body (`.filter()`,
`.sort()`, `{ ...spread }`) is a NEW reference on every render. If
that value is used as a `useEffect` dependency — especially one
whose body calls a parent state-setter — the effect fires on every
render, including unrelated ones, and can produce an unbounded
render loop that a screenshot will not reveal (React's internal
safety cutoff prevents an actual freeze, but the console logs
"Maximum update depth exceeded" and CPU is wasted continuously).

Rule: wrap any derived array/object with `useMemo` before using it
as an effect dependency or passing it to a callback that updates
state elsewhere. Verify by checking the browser console at error
level after any interaction that changes unrelated local state —
see `DONE_CHECKLIST.md`.

*Learned from web-app-chronos: an unmemoized filtered/sorted list fed
a `useEffect` that synced print-view state to a parent — the loop ran
silently on every single page load for months, undetected because two
earlier stress-test passes checked network calls and screenshots but
never the console.*

---

## A-10. Pre-Check Deletion Blockers, Never Loosen Audit FK Rules

When an entity (typically a user) has `ON DELETE NO ACTION`
foreign keys from audit/history tables — which is correct and
should stay `NO ACTION`, since audit trails must be permanent —
deleting that entity will fail at the database level the moment
any referencing row exists. Do not "fix" this by changing the
delete rule to CASCADE or SET NULL.

Instead: before attempting the delete, query every table with such
a reference for a non-zero count, and if any exist, return a
specific blocked response (which tables, how many rows) instead of
a raw database error — and offer a reversible alternative (e.g.
ban/disable instead of delete) in the same response.

**AI-generated/derived content (AUDIT-003):** the same discipline
applies in the other direction. A foreign key from generated content
(e.g. `quiz_questions`) to its regenerable parent (e.g.
`handbook_chapters`) must NOT be `ON DELETE CASCADE` — regenerating
or migrating the parent would silently wipe every row of generated
content with no trace. Bind derived content to a stable key, or
regenerate it explicitly; never rely on cascading delete to keep it
in sync.

**An audit or snapshot table's reference to a user needs `ON DELETE
SET NULL`, not the default blocking behaviour (Vibe-Coding Journal,
PDL-100, 2026-10-24).** `deleted_by`/`restored_by`-style columns left
at the default on a new table silently block the referenced user from
ever being erased later. Check this on every new audit or history
table at the time it is created, not only on tables an earlier pass
already covered.


---

## A-11. Content Single Source (profile / content sites)

*Added: v1.6, September 2026 — learned on personal-web-page (DL-014)*

For personal, professional or institutional content sites, every fact
lives in ONE typed content module (e.g. `src/content/profile.ts`):
titles, dates, numbers, awards, books, languages, availability. Every UI
section AND the chatbot's system prompt are generated from it — never
retyped. Every number, badge, trophy, rarity tier or "level" must trace
to a named source (the person's profile, CV, or an answer recorded in
the project Constitution). No invented scores or self-ratings — also not
in gamification.

**Learned from:** the inherited site repeated facts in 6+ components and
the chatbot prompt; they had drifted apart (language levels, revenue
figures). After centralising, one edit updates site and chatbot together.

---

## A-12. De-duplicate Concurrent In-Flight Requests to a Shared Endpoint

*Added: v1.6.1, September 2026 — learned on Vibe-Coding Journal (PDL-091)*

When several independent components on the same page each need the
same answer from a per-request endpoint (an identity/session check, a
config fetch) -- a nav bar, a paywall guard, a payment banner all
asking "who is this user" -- do not let each one fire its own fetch.
Found live (PDL-091, 2026-09-26): eleven components each independently
re-checked the same `/api/me`-style endpoint; two or three firing on
one page load meant two or three full round trips (0.7 to 1.2s each,
server-side) for the identical answer, and the page's own real data
fetch did not start until all of them finished.

Some of the same components legitimately *poll* that endpoint every
few seconds after a payment, to detect webhook activation without
trusting the client-side approval event -- so the fix cannot be a
time-based cache, which would go stale during exactly the window that
matters.

**Pattern:** memoize only the in-flight promise, keyed by whatever
identifies the request (e.g. the auth token). Two callers that request
it while it is still pending share the one real request and its one
answer. The moment the request settles, clear the memoized entry --
a call made after that point (a poll two seconds later, a different
page) always fires fresh. This collapses only genuine overlap; it
never suppresses a legitimately new request.

```typescript
let inFlight: { key: string; promise: Promise<T> } | null = null;

function fetchShared(key: string): Promise<T> {
  if (inFlight && inFlight.key === key) return inFlight.promise;
  const promise = fetch(/* ... */).finally(() => {
    if (inFlight?.promise === promise) inFlight = null;
  });
  inFlight = { key, promise };
  return promise;
}
```

**Limitation: this pattern does not catch SEQUENTIAL duplicate calls.**
(Vibe-Coding Journal, PDL-092, 2026-10-02, found immediately after
this rule itself shipped from PDL-091) The in-flight cache only
merges calls that overlap in time. Two calls to the same
identity/config endpoint where the second starts only once the first
has already resolved are invisible to it — found live: a page still
called the shared endpoint twice this way even with the cache in
place. The fix for THAT shape is different: compose the two callers'
data needs into one endpoint response so the second call never needs
to exist at all (worked example: the identity endpoint grew one more
field so a second component stopped calling its own separate
endpoint for a related answer, and that second endpoint was deleted).
Diagnose which shape is present — concurrent (this cache fixes it) or
sequential (only composing the responses fixes it) — before assuming
this pattern alone closes out a duplicate-call finding.

---

## A-13. Destructive Action with Snapshot-Based Undo

*Added: v1.6.3, October 2026 -- learned on Vibe-Coding Journal (PDL-108, PDL-109, PDL-110)*

Before any statement that destroys user data, write a full-row snapshot of every affected table, read it back from the database and verify its counts match what was written, and only proceed to the actual delete once verification passes. On a read-back mismatch, delete the snapshot row itself before raising the error, so a failed snapshot never sits in the table looking valid.

Record a fixed retention window and purge snapshot rows past it automatically, inside the same request path, never allowed to fail the response.

A restore must handle rows outside the snapshot that a restored row still points to. Check each such pointer against the real table: a target that is itself inside the same snapshot keeps its pointer, since it restores in the same batch; a target that is missing and was not restored gets its pointer cleared instead, so the restore does not fail outright on a foreign-key violation.

**State-derivation ordering, for the undo panel's own display.** When a shown status depends on more than one flag, check the more specific one first. PDL-110: a snapshot's "the original rows still exist" flag means two different things depending on history, since a successful restore also makes the rows exist again; checking it before the "was this restored" flag showed a correctly-restored row as if nothing had ever been deleted.

**Learned from:** PDL-108 built the first version of this pattern, a 30-day undo for admin-deleted articles with a verified snapshot. PDL-109, a same-day audit, found a restore could fail outright on a foreign-key pointer to a still-deleted, unrestored row. PDL-110, found in the Director's own live test, fixed the ordering bug above.

---

## A-14. SSRF-Safe Outbound Fetch

*Added: v1.6.3, October 2026 -- learned on Vibe-Coding Journal (PDL-103, PDL-104)*

Any fetch the application makes to a URL supplied or suggested by an untrusted source (an admin-submitted feed URL, a redirect target) needs protection at connection time, not only before it. A URL can look safe at the moment it is checked and still resolve somewhere private by the time the actual connection happens, through DNS rebinding.

**The core mechanism: a connection-time lookup hook.** Pass a custom `lookup` function straight into Node's own `https.request`/`net.connect`, so the hostname is resolved once, checked, and the already-checked address is the one actually used to connect, never a second, later, separate resolution. The hook must handle both callback shapes Node actually uses: Node calls it with `options.all = true` on every real connection, expecting an array of addresses back, not the single-address shape a hook written from memory tends to assume. Test the real transport directly at least once, not only through a mocked seam, since a shape mismatch here fails invisibly in every mocked test and only shows up on a real connection.

**The other controls this needs alongside the lookup hook, all confirmed necessary in practice, not optional extras:**
- HTTPS only; reject any other scheme before ever resolving the host.
- Reject a URL naming a non-default port; the actual connection always goes to 443 regardless of what the URL claims, so a mismatched port would otherwise fetch the wrong thing silently instead of being refused.
- Every redirect hop re-runs the full check, syntax and the connection-time lookup, against the new URL, capped at a small fixed number of hops, with connection reuse disabled so no hop can reuse an already-validated connection for an unvalidated one.
- A response size cap, enforced while streaming, not only checked against a declared Content-Length header.
- One total deadline across the whole operation, not just per network hop, since a single logical action can legitimately make more than one fetch, for example following one discovered link.

**Residual risk, stated plainly, not hidden:** this closes the DNS-rebinding race specifically. It does not close an application-layer SSRF where the destination itself proxies the request onward after accepting a normal connection; no DNS-level check can see through that. It is also a point-in-time check: a hostname that resolves safely today could be repointed later, after it has already been added.

**Learned from:** PDL-103 built the mechanism. PDL-104, a same-day audit, found the lookup hook's callback-shape bug above; every real, non-mocked call would have failed before ever reaching the address-safety logic, which was itself correct, only the wiring into Node's actual contract was wrong.

---

*Commander v1.10.1 — IDSS123a Organisation*
