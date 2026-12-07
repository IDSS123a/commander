# DECISION_LOG.md — Universal Technology Decisions
# Commander — Project Operating System
# Version 1.10.0 — December 2026

---

> This document records WHY we chose specific technologies and patterns.
> It is never deleted. Old decisions are marked [SUPERSEDED] if overridden.
> Every ACA must read this before proposing alternatives.
> To override a decision: add a new entry below the original, mark original [SUPERSEDED].

---

## DL-001 — Database ORM: Supabase Client (not Drizzle ORM)

**Date:** 2026-06-28
**Decision:** Use Supabase's native type-safe client directly. Do not introduce Drizzle ORM.
**Rationale:**
Supabase generates TypeScript types directly from the database schema (`supabase gen types`).
Adding Drizzle would create two abstraction layers over the same database that must be kept
in sync. For projects deeply integrated into the Supabase ecosystem (Auth, Storage, Realtime,
pgvector, RLS), this adds complexity without benefit.
Drizzle has merit in projects using raw PostgreSQL without Supabase. Not here.
**Upgrade path:** If we ever move off Supabase, migrate to Drizzle at that point.

---

## DL-002 — Document Processing: OCR.Space (not Docling/Unstructured)

**Date:** 2026-06-28
**Decision:** Use OCR.Space REST API for document text extraction.
**Rationale:**
Docling and Unstructured are Python libraries requiring a Python server or Docker container —
a separate deployment from the Next.js/Vercel stack. This adds operational complexity that
is not justified for a non-coder operating with free ACA tools.
OCR.Space is a REST API: send a file, receive text. Works inside Vercel serverless functions.
25,000 requests/month free tier is sufficient for IDSS Handbook document volume.
**Upgrade path:** Migrate to Docling when: (a) we have Python infrastructure, or (b) OCR.Space
quality is insufficient for specific document types.
**Known limit:** OCR.Space has a 1MB per file limit. Large PDFs must be split before processing.

---

## DL-003 — Deployment: Vercel (not Google Cloud Run)

**Date:** 2026-06-28
**Decision:** Deploy all projects on Vercel.
**Rationale:**
Google Cloud Run requires Docker, Artifact Registry, IAM configuration, Cloud Build or
GitHub Actions pipeline, and billing setup. For a non-coder team using free ACA tools,
this represents weeks of infrastructure work before any application code ships.
Vercel deploys a Next.js app with one `git push`. The operational simplicity outweighs
the theoretical flexibility of Cloud Run at this stage.
**Upgrade path:** Migrate to Cloud Run when: (a) Vercel free tier limits are exceeded,
or (b) a specific feature requires persistent server processes Vercel cannot support.

---

## DL-004 — State Management: Server-first (not Redux/MobX/Zustand)

**Date:** 2026-06-28
**Decision:** Use Server Components → Server Actions → React Context → useState.
Never use Redux, MobX, or Zustand unless a specific, documented case requires it.
**Rationale:**
Next.js App Router with React Server Components eliminates the need for global client
state managers in the vast majority of cases. Server state belongs on the server.
Client state managers add bundle size, complexity, and ACA confusion with no benefit
when Server Components are available.

---

## DL-005 — AI Provider: Gemini as Default with Provider Interface

**Date:** 2026-06-28
**Decision:** Use Gemini (`gemini-2.5-flash`) as the default AI provider.
Wrap all AI calls behind an `AIProvider` interface in `lib/ai/`.
**Rationale:**
Gemini's free tier (8 API keys × 15 RPM = ~120 RPM effective) is sufficient for
institutional use. The Provider Interface means swapping to Claude, OpenAI, or any
other provider requires only a new implementation class — zero changes to business logic.
**Current model strings (revised v1.6 — the v1.0 hard pin is DEPRECATED):**
- Generation: verify with a live call at every project start. Default:
  the Google-maintained alias `gemini-flash-latest`, plus one fallback
  model (e.g. `gemini-3.5-flash-lite`) — both recorded in the project's
  DECISION_LOG with a review date.
- ~~`gemini-2.5-flash` (exact string, no other version)~~ — returned
  NOT_FOUND by 2026-09 (Google restricted the 2.5 line); a hard-pinned
  model silently kills the feature while the key is still valid.
- Embeddings: `text-embedding-004` (dimension: 768) — verify at project
  start like the generation model.
**Learned from:** personal-web-page PDL-005 (2026-09).

---

## DL-006 — Monitoring: Sentry + LLM-specific tools

**Date:** 2026-06-28
**Decision:** Use Sentry for general error tracking. Use project-specific LLM monitoring
(Maxim AI, Langtrace) for AI observability. Do not use OpenTelemetry at this stage.
**Rationale:**
Sentry is practical and free for this scale. OpenTelemetry is an enterprise distributed
tracing standard — appropriate for multi-service architectures, premature here.
LLM monitoring tools (Maxim AI, Langtrace) are purpose-built for tracking token usage,
response quality, and hallucination rates — things Sentry does not cover.

---

## DL-007 — Forms: React Hook Form + Zod Resolver

**Date:** 2026-06-28
**Decision:** Use React Hook Form with Zod Resolver for all forms.
**Rationale:**
Standard, well-understood pattern. All ACAs generate it correctly. Integrates natively
with our Zod validation schema pattern. Reduces form boilerplate significantly.

---

## DL-008 — Folder Structure: Feature-based (not type-based)

**Date:** 2026-06-28
**Decision:** Organise code by feature (`features/documents/`), not by type (`components/`).
**Rationale:**
Feature-based organisation means everything related to a feature is co-located.
An ACA opening the codebase for the first time immediately knows where to find and
add code for any feature. Type-based organisation forces ACA to hunt across multiple
folders for related code, increasing the chance of inconsistencies and mistakes.

---

## DL-009 — Alternate Stack: Vite SPA + Express (not Next.js) when inheriting an existing non-Next.js codebase

**Date:** 2026-07-11
**Decision:** When a project inherits a working Vite+React SPA
(e.g. from an AI-Studio-generated scaffold), keep it and add an
Express+TypeScript backend rather than migrating to Next.js.
**Rationale:**
Proven across a full 10-sprint project (web-app-chronos) through production
deployment. Migrating a working frontend to match a default stack destroys
real work for no functional benefit. The Five Layers (A-1) and Repository
Pattern (A-3) translate directly: Express routes replace Server Actions,
`server/features/*/repository.ts` replaces the Next.js repository pattern.
**Upgrade path:** N/A — this is a first-class alternate path, not a temporary
deviation to unwind later. See CONSTITUTION.md M-16.

---

## DL-010 — Deployment for Vite+Express projects: Render.com

**Date:** 2026-07-11
**Decision:** For projects on the DL-009 alternate stack (single
Express process serving built frontend + `/api/*`), deploy on
Render.com's free tier via a `render.yaml` Blueprint rather than Vercel.
**Rationale:**
Vercel's zero-config model assumes Next.js/serverless functions. A
persistent single Node process (needed here for in-process `node-cron`
jobs — see the reminder/notification engine pattern) fits Render's
always-on web service model directly.
**Known trap:** confirm every package invoked by the production start
script is in `dependencies` — see `ENGINEERING_RULES.md` E-12. Render's
`x-render-routing: no-deploy` response header on the live URL means "no
build has ever succeeded," not "cold start, wait."

---

## DL-011 — UI Components: Shadcn/UI (not Material UI / Ant Design / Chakra)

**Date:** 2026-07-17
**Decision:** Use Shadcn/UI as the component library for all projects.
Components live in `components/ui/` and are never modified directly.
**Rationale:**
Shadcn/UI copies components into the project rather than installing an
opaque npm package — the ACA can read, understand, and debug every
component without navigating `node_modules`. This aligns with M-9
(AI Collaboration Protocol): the next ACA has everything it needs in
the codebase. Material UI, Ant Design, and Chakra are npm dependencies
with internal abstractions that ACAs frequently hallucinate or
misconfigure.
Shadcn/UI also integrates natively with Tailwind CSS (our styling
standard) and React Hook Form + Zod (DL-007).
**Rule:** Never edit files in `components/ui/` directly. If a Shadcn
component needs customisation, create a wrapper in the feature folder
that composes the original. This preserves the ability to regenerate
Shadcn components without losing changes.
**Upgrade path:** N/A — Shadcn/UI is the permanent standard unless a
project Constitution explicitly overrides it.

---

## DL-012 — Pause Further Investment in Untested Model-Agnosticism

**Date:** 2026-07-23
**Decision:** Stop adding new graceful-degradation prose ("ACAs
without hook/skill support do X instead") to Commander documents until
Commander has actually run a real project on a second ACA (Cursor,
Windsurf, Lovable, or equivalent). Existing graceful-degradation text
(E-13's hook/CLI split, CLAUDE_CODE_OPERATIONS.md's framing) stays as
documentation of intent — it is not deleted, just not grown further.
**Rationale:** Every enforcement mechanism shipped in v1.2–v1.4 — the
five hooks, the three (now six) skills, CI enforcement — is Claude
Code-specific in practice. "Model-agnostic" has been an aspiration
since v1.0 but has never been exercised: no Commander project has ever
actually run on a non-Claude ACA. Continuing to write fallback
language for untested environments is speculative cost with no
verification behind it, the same failure mode the brutal stress test
(2026-07-23) flagged across the system generally: build for evidence,
not for hypothetical coverage.
**Upgrade path:** the moment a real project runs Commander on a second
ACA, that experience becomes the evidence base for resuming
model-agnostic investment — informed by what actually broke, not by
speculation about what might.

---

## DL-013 — Security checklist expanded from documented vibe-coding breaches; framework bloat rejected

**Decision:** Commander's security review + DONE checklist now cover the highest-severity vulnerabilities specific to vibe-coded web apps — Supabase RLS (deny-by-default, owner-scoped), object-level access control (IDOR), the `NEXT_PUBLIC_`/`VITE_` client-bundle secret trap, wildcard CORS, auth-endpoint rate limiting, security headers, SSRF, and webhook signature verification.

**Rationale:** Independent testing (Carnegie Mellon) found ~61% of AI-generated code is functionally correct but only ~10.5% is secure. The added categories map directly to documented breaches of vibe-coded apps and to Commander's own stack (Next.js + Supabase). Consistent with DL-012 — build for evidence, not hypothetical coverage. Vulnerability taxonomy sourced from benavlabs/vibe-check (MIT), rewritten in Commander's format. Loaded only at security-review / DONE (M-21), so zero cost to normal sessions.

**Rejected (would violate token economy / simplicity):** heavy meta-frameworks (SuperClaude: 30 commands / 20 agents / 8 MCP servers), multi-agent orchestration engines (ContractCoding), plugin marketplaces, and subagent double-review loops. They add tokens and ceremony without evidence of need in IDSS projects; revisit only if a real project proves the gap (DL-012).

---

## DL-014 — Content sites: one content module, every fact sourced

**Date:** 2026-09-26
**Decision:** Personal, professional and institutional content sites keep
every fact in one typed content module that feeds all UI sections and the
chatbot system prompt (ARCHITECTURE_PATTERNS.md A-11). Every number,
badge, trophy or level traces to a named source; no invented scores or
self-ratings, gamification included.
**Rationale:** The inherited personal-web-page repeated facts in 6+
components and the chatbot prompt, and they had drifted. The site is a
C-level candidate's credibility surface — one wrong number costs more
than any feature adds.

---

## DL-015 — Free-tier AI for reading handwriting and translating, in zero-budget projects

**Date:** 2026-10-31
**Decision:** When the owner rules out paid services, handwriting reading (photo → form) and short translations use the Google Gemini free tier over plain REST with a JSON schema for the answer: the best model and two fast "lite" models run in parallel (wait up to 20 s for the best, 40 s each for the fast ones), with `thinkingLevel: low`. Every AI-filled field stays marked until a person confirms it, and the earlier human translation of the same dish wins over an AI suggestion. The key is server-only; logs carry reason codes, never menu text.
**Rationale:** Weekly Menu (PDL-038, 039, 043): the owner said "Samo besplatne opcije". Deep thinking on the free tier took minutes and returned 503 errors; low thinking on lite models answered in about 4 s, and the full chain read 26/26 dishes of a synthetic handwritten photo in 20 s. The human check is what makes a free, sometimes wrong reader safe.

---

## DL-016 — Send through the organisation's existing mailbox, counting recipients

**Date:** 2026-10-31
**Decision:** When pasting formatted mail into webmail needs editor steps the users will not do, the app sends itself over SMTP of the organisation's existing mailbox (password entered by the owner only), counts every recipient against the host's hourly limit (parts of at most 90 per hour on a 100/h host), and embeds the logo as an inline `cid:` attachment. Probe the server read-only before asking for the password; cap live login retries at two (E-4).
**Rationale:** Weekly Menu (PDL-034, PDL-035): three webmail rounds failed for non-technical staff (clipboard formats, editor modes, `cpsess` tokens); the server-side send worked first time once the right password was entered, with SPF/DKIM/DMARC already in place.

---

## DL-017 — Hosting a small Next.js staff tool for free: Vercel Hobby from a personal GitHub account

**Date:** 2026-10-31
**Decision:** A small staff tool with Server Actions, sessions and SMTP runs on Vercel Hobby, imported from a repository of a personal GitHub account, in the region next to its database. GitHub Pages is not a host for such apps: it serves static files only (no sessions, Server Actions, SMTP or secrets) and needs a paid plan for private repositories. Skip platform "integrations" for services that already exist. Once hosting deploys from `main`, every push is a release: the full check set (types, lint, tests, guard; build when config or routes change) runs before each push. The owner accepts in writing the risk that Hobby is meant for non-commercial personal use; the fallback is the organisation's own Node-capable hosting.
**Rationale:** Weekly Menu (PDL-046): the owner declined to ask Vercel Support or the host first and proposed GitHub hosting; the trade-offs were stated and recorded before deploying.

---

## DL-018 — UI checks without real sessions: a dev-only synthetic preview, guarded in the proxy

**Date:** 2026-10-31
**Decision:** Signed-in screens are verified on a dev-only route with synthetic data: the page file uses a `*.dev.tsx` extension compiled only in development, the proxy answers 403 to every non-GET request on the preview path and strips cookies before any database client exists, and the path is 404 in production. Server Actions are never tried there; they are covered by unit and database tests.
**Rationale:** Weekly Menu (PDL-016, S03): a preview opened in a browser that still held the owner's session sent a write as the owner. "Do not click again" depends on discipline (Senior Developer); the proxy guard makes the mistake impossible (M-24).

---

## DL-019 — An owner-supplied character as an in-app guide

**Date:** 2026-10-31
**Decision:** When the owner supplies their own character pictures for a guide, the files are copied byte-identical (hash-checked) and never redrawn, cropped or replaced; movement is done only by moving and fading whole pictures; the guide sits in the page flow (it never covers a button or a sticky bar), can be folded away per page, and turns off for "reduce motion". Its texts use the owner's own voice, taken from the owner's example sentence, and are written per role, not per page.
**Rationale:** Weekly Menu (PDL-042): the owner's mandate forbade any substitute or AI-made version; the first texts used the app's formal address and were corrected ("Nikoga ne persiram").

---

## DL-020 — Vite SPA + Supabase Edge Functions as the whole backend

**Date:** 2026-11-14
**Decision:** For a small institutional tool, Supabase Edge Functions carry the Application layer (authenticate → authorise → Zod → execute) and Row Level Security carries authorisation; no separate Express server. The stack deviation is documented as a path (M-16), not debt.
**Rationale:** IBL Lesson Planner (project DL-P01): the P1 authorization matrix (51 checks) and the P6 live adversarial check (8/8 on production) held without an extra server to run or pay for.

---

## DL-021 — Free-tier Gemini with a per-key model fallback and a key-health check

**Date:** 2026-11-14
**Decision:** Rotate several free-tier keys; on 503/404 fall back to the next model on the same key; keep a one-request-per-key health check (labels only, duplicate detection) and run it before any quota diagnosis.
**Rationale:** IBL Lesson Planner (project DL-P14, DL-P18): "12 keys" turned out to be 5 working ones (4 projects without the model, 1 invalid key, 1 without a free tier, 1 duplicate); key rotation alone does not help against a model-wide overload.

---

## DL-022 — Official letterhead Word export from the institution's own template

**Date:** 2026-11-14
**Decision:** Convert the institution's `.dotx` letterhead once into a `.docx` template (metadata stripped) and fill its body with the `docx` library's `patchDocument`; headers, footers and images stay byte for byte. Every Word export of the app (document, conversation) uses the same builder, with real headings and tables.
**Rationale:** IBL Lesson Planner: the Director required the official memorandum on every exported plan; a second, older export builder was missed until the Director found it (M-7).

---

## DL-023 — Institution colour system enforced on the BUILT CSS

**Date:** 2026-11-14
**Decision:** Restrict the Tailwind palette to the brand colours plus neutral greys, alias Tailwind's own `gray` and default ring colour to them, fail CI on any other colour found in the built CSS, measure WCAG AA contrast on the rendered screens, and self-host OFL fonts.
**Rationale:** IBL Lesson Planner (project DL-P33): Tailwind's base styles brought `#9CA3AF` and a blue ring that a search of the source could not find; contrast measured on 20 screens found 3 texts below AA that a palette review had passed.

---

## DL-024 — Owner-approved user guide as an in-app page with real screenshots

**Date:** 2026-11-14
**Decision:** The user guide is a page of the app, open before sign-in, written in the order of the work, each step with a real screenshot produced by the same Playwright script as the checks (so the screenshots are renewed with the UI); its texts are approved by the owner before release.
**Rationale:** IBL Lesson Planner (project DL-P38): the Director asked for a guide that "follows the user through the app"; complements DL-019 (an owner-supplied guide character).

---

## DL-025 — Deploy identity equals commit identity on Vercel Hobby + private repos

**Date:** 2026-11-28
**Decision:** When a project deploys from a private GitHub repository on the Vercel Hobby plan, the git commit-author email must be the identity that belongs to the Vercel team owner; a change of repository visibility re-arms the check, so the deploy job — not the CI run — is the delivery gate.
**Rationale:** BGT (BGT-DL-070/071): after the repository went private, every push failed the Vercel deploy with `TEAM_ACCESS_REQUIRED` ("commit author doesn't have permission") even though the full CI run was green; a green build is not proof of delivery.

---

## DL-026 — Push-protected secrets are forged at runtime, not committed

**Date:** 2026-11-28
**Decision:** Test fixtures that must look like real credentials (JWTs, API keys) are constructed at runtime from primitives (Buffer, base64url, concatenation) so GitHub push protection cannot fingerprint them; never commit a syntactically real credential literal, even a fake one.
**Rationale:** BGT (BGT-DL-062): push protection blocked the migration push over a JWT-shaped test constant in `scripts/probe-rls.mjs`; the fix required a runtime-forged byte-identical token plus a full `git filter-repo` history rewrite, and the transport error messages along the way were misleading.

---

## DL-027 — Every free-on-failure refund path is paired with a cap

**Date:** 2026-11-28
**Decision:** Any flow that refunds or re-grants a free credit on failure must be paired with a daily cap on how many such refunds a single account can consume; refund paths without caps are a quota-bypass class.
**Rationale:** BGT (BGT-DL-034, L2 wall runs): the degraded-fallback path refunds the credit when nothing was delivered, and only the `FALLBACK_FREE_MAX_PER_DAY = 3` cap stopped repeated failures from becoming unlimited free generations (503 evidence captured live in wall run P09).

---

## DL-028 — Static knowledge snapshots record provenance and staleness

**Date:** 2026-11-28
**Decision:** Knowledge derived from a static snapshot of a continuously-updated upstream source is, by default, an exclusion from that upstream — record the snapshot date, the source URL, and what the snapshot does not cover next to the data itself.
**Rationale:** BGT (BGT-DL-069): the forensic audit found the knowledge core (236 units) is a static snapshot of three sources and has no connection to the live `vbj.ai-studio.wiki/university` feed, which updates daily; the Director chose to keep the snapshot, so the provenance and staleness must be documented, not discovered.

---

## DL-029 — Owner verification on production closes UI findings

**Date:** 2026-11-28
**Decision:** An agent-authored UI repair is not closed when CI is green — it is closed when the Owner verifies it on production; the Owner's "nije ispravljeno" is a valid test result that reopens the finding.
**Rationale:** BGT (BGT-DL-066 → 067 → 068): three consecutive UI findings were each re-reported by the Owner after a green-deploy fix ("nije ispravljeno", "ekrani pulsiraju stalno"); only explicit Owner confirmation on production closed them.

---

## DL-030 — Per-source knowledge budget prevents source crowding

**Date:** 2026-11-28
**Decision:** When a composer draws on multiple knowledge sources, give each source an explicit budget (candidate slots and final-pack slots) plus quality thresholds and domain gating, so no single dominant source crowds out the others; keep the budgets in one audited place.
**Rationale:** BGT (BGT-DL-069): the audited budget is book 4 / aisbs 3 / vbj 2 of max 9 units in the final pack (candidates 8/6/3), retrieval thresholds 2 / 3.5 / 5.5, aisbs +4 domain boost, and a VBJ technical gate — measured in the forensic audit and accepted as-is by the Director.

---

## DL-031 — Outcome evaluation of an LLM product

**Date:** 2026-12-07
**Decision:** An LLM product is measured with three prompts per case (the user's plain request, a template, the product), a judge from another model family in both orders, interleaved runs, the instrument's availability reported, a 90% validity floor and a two-day release rule.
**Rationale:** BGT (BGT-DL-080, 089, 091, 094): the rule caught two false winners (version 8, version 10) and released version 9, which won 48, lost 10 and tied 31 over 89 judged cases against the plain request.

---

## DL-032 — A product's learning loop is dated and reversible

**Date:** 2026-12-07
**Decision:** Every evaluation loss becomes a dated lesson tied to its run ids, every clear win a gold example; a lesson that swings a case between two failure modes is removed.
**Rationale:** BGT (BGT-DL-088, 089): lessons L07 and L12 pushed invented example figures and were removed; L20 was rejected with version 10.

---

## DL-033 — Provider chain for zero-cost products

**Date:** 2026-12-07
**Decision:** Provider pools run in a fixed order; a failing link ends at once on 401, 402, 403 or 429; a reserve provider is last, never first.
**Rationale:** BGT (BGT-DL-056, 092, 093): Gemini, Groq, Mistral, then Cloudflare Workers AI with two accounts as the reserve.

---

## DL-034 — Several accounts of one service to add up free allowances

**Date:** 2026-12-07
**Decision:** Using several accounts of one service to add up free allowances breaks most providers' terms; the Owner is told, decides, and the decision is logged.
**Rationale:** BGT (BGT-DL-093): the Owner chose a second Cloudflare account after being told.

---

## DL-035 — A platform startup failure is not a measurement

**Date:** 2026-12-07
**Decision:** A CI or evaluation batch that never started is rerun and never counted.
**Rationale:** BGT (BGT-DL-094): GitHub Actions failed at startup twice in a row on an unchanged workflow; the third start ran normally.

---

*Commander v1.10.0 — IDSS123a Organisation**Commander v1.10.0 — IDSS123a Organisation*
