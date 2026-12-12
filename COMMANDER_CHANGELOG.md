# COMMANDER_CHANGELOG.md — Version Diff Reference
# Purpose: an ACA detecting a version mismatch (.commander-version vs
# live CONSTITUTION.md header) reads ONLY this file to learn what
# changed — instead of re-reading every Commander document.
# NOT loaded at session start (M-21). Read only on version mismatch
# or when the Director asks about Commander history.

---

## v1.10.1 (2026-12-12) — hygiene, drift check, personal-web-page lessons

Director-approved (personal-web-page, "odobri oba", 2026-12-12) after a
file-by-file review of v1.10.0. Full entry: `AUDIT_LOG.md` AUDIT-013.

- FIXED (hygiene): live stamps were uneven again (AUDIT_LOG and the
  CHANGELOG footer 1.9.0, three PROMPT_LIBRARY files 1.8.1); all live stamps
  and `VERSION` now 1.10.1.
- FIXED (`automation/PROJECT_CLAUDE_MD_TEMPLATE.md`): the 🔴 rules added in
  v1.10.0 (E-30, E-31, E-33) were not inlined.
- FIXED (formatting): duplicated `## v1.8.1` heading and a missing `---`
  separator in this file; README version history out of order (v1.9.0
  before v1.10.0) and one duplicated v1.8.1 line.
- NEW (automation, E-13): `.github/workflows/version-tag.yml` now FAILS when
  a live version stamp differs from `VERSION` or a 🔴 rule is missing from
  the CLAUDE.md template — the same drift shipped in v1.6, v1.8.0 and v1.10.0.
- ADDED Learned-From (E-12): a scheduled check's failure email goes to the
  account that last edited the workflow, not to the owner — alert the owner
  directly and test the alert path.
- ADDED Learned-From (A-5): a key refused with 401/403 is skipped and the
  next key is tried; the provider's short refusal reason is logged.
- New rules: none. Severity changes: none. Deprecations: none.

---

## v1.10.0 (2026-12-07) — BGT end-of-project update, round 2

Director-approved ("odobri", 2026-12-07) after Amendment 1 of
`docs/COMMANDER_UPDATE_PROPOSAL.md`. Full entry: `AUDIT_LOG.md` AUDIT-012.

- NEW RULE E-30 (CRITICAL): canonical elements are written by the system;
  every check code sent to a model is explained; LLM gates are calibrated.
- NEW RULE E-31 (CRITICAL): A/B valid only interleaved with the instrument
  available in 90% of cases; judge calibrated first; release needs two days.
- NEW RULE E-32 (STANDARD): prompt rules must not contradict each other;
  a format fix stays in its format.
- NEW RULE E-33 (CRITICAL): the Owner never types a secret into a tracked file.
- NEW RULE E-34 (STANDARD): model output is never repaired by cutting.
- NEW RULE E-35 (STANDARD): stand-ins carry a dated removal ticket and a label.
- NEW RULE E-36 (STANDARD): source ranking is architecture.
- NEW RULE E-37 (STANDARD): marketing reach matches the product's access rules.
- NEW RULE E-38 (STANDARD): a new provider is probed before integration.
- CONSTITUTION M-4 Learned-From (BGT, v1.10.0): a free tier is proven only by
  a real answer; UI instructions to the Owner are checked first.
- DECISION_LOG DL-031 to DL-035.

---

## v1.9.0 (2026-11-28) — BGT end-of-project update

Director-approved ("odobri", 2026-11-28) after `docs/COMMANDER_UPDATE_PROPOSAL.md`
was read in full. Full entry: `AUDIT_LOG.md` AUDIT-011.

- NEW RULE E-26 (STANDARD): Deploy Identity Equals Commit Identity —
  on Vercel Hobby + private repos the commit-author email must belong to
  the deploy team; visibility changes re-arm the check; the deploy job,
  not the CI run, is the delivery gate.
- NEW RULE E-27 (STANDARD): Static Derived Artifacts Carry Provenance —
  snapshot date, source URL and known exclusions live next to the data.
- NEW RULE E-28 (STANDARD): Every Refund Path Is Paired With a Cap —
  free-on-failure refunds without caps are a quota-bypass class.
- NEW RULE E-29 (STANDARD): Security-Test Fixtures Are Forged at Runtime —
  never commit credential-shaped literals; push protection fingerprints them.
- CONSTITUTION M-4 Learned-From (BGT, v1.9.0): third-party platform facts
  verified against LIVE docs before gating deploy/decisions.
- ENGINEERING_RULES E-12 Learned-From: platform pre-flight before the first
  production deploy (4 checks a–d).
- ARCHITECTURE_PATTERNS A-1 Learned-From: source-contract tests are
  tripwires only; behaviour-level check required when a defect survives them.
- FEATURE_LIFECYCLE Step 1: owner-ordered change reopens a frozen scope for
  exactly the ordered change; reopen recorded in DECISION_LOG.
- DECISION_LOG: DL-025 to DL-030 added (deploy identity, runtime fixtures,
  refund caps, snapshot provenance, owner verification, knowledge budget).
- Version stamps: all live stamps + `VERSION` → 1.9.0.

---

## v1.8.1 (2026-11-20) — hygiene + personal-web-page maintenance lessons

Director-approved (personal-web-page, "Ostalo imaš moju saglasnost", 2026-11-20)
after a file-by-file review of v1.8.0. Full entry: `AUDIT_LOG.md` AUDIT-010.

- FIXED (hygiene): live version stamps were uneven in v1.8.0 —
  ACA_MANAGEMENT_GUIDE, AUDIT_LOG, FEATURE_LIFECYCLE and three PROMPT_LIBRARY
  files said 1.6.2, the COMMANDER_CHANGELOG footer 1.6.1, the CLAUDE.md
  template header 1.6. Every live stamp and `VERSION` now read 1.8.1;
  history lines are unchanged.
- FIXED (`automation/PROJECT_CLAUDE_MD_TEMPLATE.md`): the template states
  that every 🔴 rule is inlined, but M-23, M-24, E-18, E-19, E-22, C-12 and
  C-13 were missing, and it still pointed to "C-1–C-5". All seven inlined
  (one line each), "C-1–C-13".
- ADDED Learned-From (`ARCHITECTURE_PATTERNS.md` A-8): Supabase free plan
  pauses projects after 7 idle days — ship a real-query keep-alive and a
  daily end-to-end health check with every free-plan project.
- ADDED Learned-From (`ENGINEERING_RULES.md` E-12): a scheduled check built
  on `curl` without `--fail` is always green — assert the status code.
- New rules: none. Severity changes: none. Deprecations: none.

---

## v1.8.0 (2026-11-14) — IBL Lesson Planner, end-of-project update

M-22 KRAJ for ibl-lesson-planner (6 sprints, roadmap P0–P6, project DL-P01 to DL-P38), approved by the Director
("odobri", 2026-11-14). Full entry: `AUDIT_LOG.md` AUDIT-009.

- NEW `ENGINEERING_RULES.md` E-22 🔴 — stored content is never regenerated by the AI; additions are appended
  (numbered amendments), replacements gated on completeness, old text kept for restore.
- NEW `ENGINEERING_RULES.md` E-23 🟡 — zero-tolerance output rules enforced after generation, measured on what the
  user sees.
- NEW `ENGINEERING_RULES.md` E-24 🟡 — lazy-loaded SPAs survive a release while open (reload once, no SPA rewrite
  for assets, preload the opened route).
- NEW `ENGINEERING_RULES.md` E-25 🟡 — code shared by two runtimes uses runtime-neutral imports; every CI step runs
  locally before a push.
- NEW `ACA_COMMUNICATION_PROTOCOL.md` C-13 🔴 — show the owner results, not stages; route × state × viewport
  inventory at the owner's screen size; success only after the visible result.
- CHANGED C-12 🟡→🔴 (two Director corrections, Sprint 04 and 05) with three additions (one action per step, the
  look-alike option to avoid, what success looks like).
- NEW `DECISION_LOG.md` DL-020 to DL-024.
- Learned-From additions: M-4, M-7, M-10, M-14, E-12, E-13, E-15, E-18, A-5.
- Version stamps: every document edited plus `VERSION`, `README.md`, `DONE_CHECKLIST.md`,
  `CLAUDE_CODE_OPERATIONS.md`, `initial_instructions.md`, the project CLAUDE.md template.

---

## v1.7.0 (2026-10-31) — Weekly Menu (IMH + IDSS), end-of-project update

M-22 KRAJ for web-app-weekly-menu (4 sprints, PDL-001 to PDL-046), approved
by the Director ("Odobri", 2026-10-31). Full entry: `AUDIT_LOG.md` AUDIT-008.

- NEW `ENGINEERING_RULES.md` E-17 🟡 — text with escapes, regexes, paths or
  non-ASCII is edited only with file tools (7 silent corruptions).
- NEW `ENGINEERING_RULES.md` E-18 🔴 — owner-run SQL scripts: one `DO` block,
  read-only preview first, tested on a migrated copy, exact `.sql` named.
- NEW `ENGINEERING_RULES.md` E-19 🔴 — owner-lockout rehearsal and rollback
  for migrations touching the owner's identity or authorization.
- NEW `ENGINEERING_RULES.md` E-20 🟡 — authorization matrix test ships with
  every role-model change.
- NEW `ENGINEERING_RULES.md` E-21 🟡 — dependent fields are refreshed, not
  only flagged.
- NEW `ACA_COMMUNICATION_PROTOCOL.md` C-12 🟡 — owner file handling
  (absolute paths, one file in an outbox, clipboard for paste tasks,
  unanswered third-party questions stay visible).
- NEW `DECISION_LOG.md` DL-015 (free-tier AI for handwriting and
  translation), DL-016 (send through the existing mailbox, count
  recipients), DL-017 (Vercel Hobby from a personal GitHub account; GitHub
  Pages is not a server host; every push to `main` is a release), DL-018
  (guarded dev-only synthetic preview), DL-019 (owner-supplied character
  as guide).
- ADDED Learned-From: M-4 (outbound drafts, content facts, platform
  integrations), M-18 (tag gotchas E-12; lessons guard asks after every
  edit burst, by design), M-24 (a preview in a browser that held a session
  is a real session), E-4 (secrets by properties, stop after 2 failed
  logins), E-8 (Sentry unless privacy rules forbid it), E-12 (Turbopack,
  headless widths, preview panes, animations, React dev effects, MSYS,
  platform integrations), E-13 (a guard must not fail open on a broken
  config), E-16 (name the FK in ambiguous embeds).
- ADDED `DONE_CHECKLIST.md`: no dead-end deferred features; entrance
  animations never fade; auth routes dynamic in build output; owner SQL per
  E-18/E-19. `CLAUDE_CODE_OPERATIONS.md` section 11; `initial_instructions.md`
  audit-gated bootstrap variant.
- Severity changes: none. Deprecations: none (E-8 narrowed, not removed).
- Correction to the approved proposal: it described `lessons-guard.js` as
  ignoring lessons committed earlier in the session. Reading the hook shows
  it compares the newest lessons file with the latest logged edit (10-minute
  grace), so it asks for a lesson after every burst of edits by design. No
  code change; documented in M-18 instead.

---

## v1.6.3 (2026-10-25) — Vibe-Coding Journal, PDL-096 through PDL-112

Covers `DECISION_LOG.md` PDL-096 through PDL-112 (admin source and
article control, the homepage review batches, and the three homepage
follow-up fixes), the range since the previous pass (AUDIT-006/v1.6.2).
Prepared following a read-only Commander assessment the Director
approved; full `AUDIT_LOG.md` entry is AUDIT-007. Evidence base: the
project's own `DECISION_LOG.md` for this PDL range.

- ADDED (`ARCHITECTURE_PATTERNS.md` A-8): RLS with zero SELECT policies
  does not error on an anon-client read, it silently returns an empty
  result. Confirm the table's actual policies, or read with the
  service-role client for admin-only data (PDL-101).
- ADDED (`ARCHITECTURE_PATTERNS.md` A-10): an audit or snapshot table's
  reference to a user needs `ON DELETE SET NULL`, not the default
  blocking behaviour, checked at the time the table is created (PDL-100).
- NEW (`ARCHITECTURE_PATTERNS.md` A-13): Destructive Action with
  Snapshot-Based Undo -- write a verified snapshot before any destructive
  statement, support restoring it, handle pointers to rows outside the
  snapshot, and check the more specific status flag first when deriving
  what the undo panel shows (PDL-108, PDL-109, PDL-110).
- NEW (`ARCHITECTURE_PATTERNS.md` A-14): SSRF-Safe Outbound Fetch -- a
  connection-time lookup hook that honours Node's real `options.all`
  callback contract, plus HTTPS-only, no non-default port, re-validated
  redirects, a response size cap and one total deadline (PDL-103,
  PDL-104).
- ADDED (`ENGINEERING_RULES.md` E-6): the Authorise step must check
  every relevant flag already available on the user object, not only
  the one the check was originally written for (PDL-107).
- ADDED (`ENGINEERING_RULES.md` E-11): a border-removal class and its
  matching thick-border class must share the exact same breakpoint
  prefix, or the later block silently re-applies what the earlier one
  removed (PDL-097).
- ADDED (`ENGINEERING_RULES.md` E-13): a read-only script can enforce
  its own read-only-ness with a test that scans its own source for a
  write call (PDL-099).
- NEW (`ENGINEERING_RULES.md` E-16): PostgREST `.in()` Id-List Limits --
  chunk at 100 ids per request past a few hundred ids, prefer a
  server-side join, and the documented anti-join trick does not work on
  a to-many embedded relation (PDL-105, PDL-106).
- ADDED (`CONSTITUTION.md` M-4): a public claim about an algorithm's own
  behaviour is checked word for word against the named constants in the
  code before it ships (PDL-111).
- ADDED (`CONSTITUTION.md` M-10): stop and report, with a worked example,
  when a measurement shows the stated target cannot be met without a
  change outside the approved scope (PDL-112).
- NEW (`CONSTITUTION.md` M-24, critical): Real-Account Session Boundary
  -- never create, mint, borrow or reuse a session for a real user
  account, formalising a standing instruction repeated throughout this
  project's admin-feature work.
- New rules: one critical (M-24), two new patterns (A-13, A-14), one new
  engineering rule (E-16). Severity changes: none. Deprecation
  candidates: none. New DECISION_LOG entries: none (same shape as prior
  passes -- every reusable insight attaches to a rule already shipped or
  a short new one).

---

## v1.6.2 (2026-10-02) — Vibe-Coding Journal M-22 KRAJ (second pass)

The project's second KRAJ pass, covering `DECISION_LOG.md` PDL-092
through PDL-095 (everything since the first pass, AUDIT-005/v1.6.1) --
full `AUDIT_LOG.md` entry is AUDIT-006; the approved
`COMMANDER_UPDATE_PROPOSAL.md` with every citation lives in the project
repository. No new sprint-handoff or `corrections/` files existed for
this pass; the evidence base was the project's own `DECISION_LOG.md`
plus this session's own live operational experience.

- ADDED (Learned-From, `ARCHITECTURE_PATTERNS.md` A-4): a permission
  gate does not have to be all-or-nothing per page -- a feature sold
  across two tiers can split by section, filtering one endpoint's
  response per caller tier instead of a single broad 403 (PDL-094).
- ADDED (Learned-From, `ARCHITECTURE_PATTERNS.md` A-5): classify a new
  AI content-growth call as EXTRACTIVE (corroborate across sources
  before publishing) or GENERATIVE (always human-review, no
  corroboration is possible for invented content) before designing its
  safety gate -- confirmed across three independent instances
  (PDL-042, PDL-094, PDL-095).
- ADDED (Learned-From, `ARCHITECTURE_PATTERNS.md` A-12): documented
  limitation -- the in-flight request cache only merges calls that
  overlap in time; two genuinely sequential calls to the same endpoint
  are invisible to it and need their data composed into one response
  instead (PDL-092).
- ADDED (Learned-From, `ENGINEERING_RULES.md` E-12): a `git push` is
  not an instant deploy -- firing an external trigger against a
  brand-new route immediately after push can 404 against the previous
  deployment still live; confirm with a polling loop, not a guessed
  sleep or the push itself as the signal.
- FIXED (hygiene, no rule/behavior change): brought every Commander
  document plus `VERSION` to one consistent version stamp.
- New rules: none. Severity changes: none. Deprecation candidates:
  none. New DECISION_LOG entries: none (same shape as v1.6.1 -- all
  reusable insights attach to rules already shipped).

Source: Vibe-Coding Journal project, M-22 KRAJ (second pass), October 2026.

---

## v1.6.1 (2026-09-26) — Vibe-Coding Journal M-22 KRAJ (end-of-project)

The project's first-ever KRAJ pass -- full AUDIT_LOG.md entry is
AUDIT-005; the approved `COMMANDER_UPDATE_PROPOSAL.md` with every
citation lives in the project repository. Evidence base: all 8
`corrections/SPRINT_0N_LESSONS.md` files, the 3 most recent handoffs,
and all 91 entries of the project's own `DECISION_LOG.md`.

- ADDED (ENGINEERING_RULES.md E-5): a timeout inside a key/endpoint
  rotation loop is retryable, not terminal -- two live production
  outages, six weeks apart, were both this exact shape.
- ADDED (ARCHITECTURE_PATTERNS.md A-3): any UPDATE/DELETE-by-id must
  check the affected-row count; Supabase/PostgREST returns success on
  zero matched rows.
- ADDED (ARCHITECTURE_PATTERNS.md A-8): PostgREST NULL filter --
  `.is(col, null)`, never `.eq(col, null)`, which TypeScript cannot
  catch.
- ADDED (ARCHITECTURE_PATTERNS.md, new A-12): de-duplicate concurrent
  in-flight requests to a shared per-page-load endpoint (only
  overlapping calls merge; legitimate interval polling still fires
  fresh). Numbered A-12, not A-11 -- this update was prepared
  concurrently with personal-web-page's own KRAJ below (v1.6), which
  reached its own new A-11 first; reconciled by merge, see AUDIT-005.
- ADDED (DONE_CHECKLIST.md Security, two items): a real live
  adversarial pass (forged token, self-escalation, cross-tier read) is
  a mandatory gate before real payments/production data; an "X is
  exempt from Y" claim is proven only by making X fail Y.
- ADDED (Learned-From, six existing rules -- verified already covered
  in substance, so these are narrow additions, not new rules): E-4's
  RBAC pattern names the decode-only-library pitfall (`jwt-decode`);
  security-review.md's RLS checklist notes owner-scoped isn't
  automatically column-safe; E-12 adds a third occurrence of long-lived
  tokens expiring silently; M-2 adds "search for a dormant
  implementation first"; M-4 adds "surface an instruction conflict,
  don't silently resolve it"; M-12 adds the inverse library-discipline
  caution (hand-rolled parsing of a standard format).
- FIXED (hygiene, no rule/behavior change): brought every Commander
  document plus `VERSION` to one consistent version stamp -- several
  had drifted across v1.5.2/1.5.3/1.5.4/1.6 headers and footers,
  independent of this project's own lessons.
- Severity changes: none. Deprecation candidates: none. New DECISION_LOG
  entries: none (the reusable insights found were process/methodology
  lessons, filed as Learned-From additions instead).

Source: Vibe-Coding Journal project, M-22 KRAJ, September 2026.

---

## v1.6 (2026-09-26) — personal-web-page lessons (KRAJ)

Director-approved `COMMANDER_UPDATE_PROPOSAL.md` from
https://github.com/mulalicd/personal-web-page (4 sprints; evidence in its
`corrections/SPRINT_01..04_LESSONS.md`).

- ADDED (ENGINEERING_RULES.md, new **E-15**): performance claims require
  stable measurement — production HTTPS, ≥ 5 interleaved runs or
  PageSpeed Insights, acceptance metric agreed before an architecture
  change; traps: fading in the LCP element, forced vendor chunks.
- ADDED (ARCHITECTURE_PATTERNS.md, new **A-11**) + **DL-014**: content
  sites keep every fact in one content module feeding UI and chatbot;
  every number/badge sourced, no invented scores.
- CHANGED (DECISION_LOG.md **DL-005**): the hard pin
  `gemini-2.5-flash` is DEPRECATED (NOT_FOUND by 2026-09) — verify the
  model at project start, prefer `gemini-flash-latest` + one fallback.
- ADDED (A-5): AI resilience — retry before streaming, fallback model,
  key rotation, machine error codes, prompt-injection hardening + test.
- ADDED (A-8): Vite + Supabase — Edge Functions share the browser's Zod
  schemas via import map; SDK-free `config.ts` keeps supabase-js off
  public pages.
- ADDED (E-4): uniform responses on public email/identifier endpoints;
  SPA 404 `noindex`.
- ADDED (E-11): two rows — decoration utilities must not set layout
  properties; no side effects in React state updaters.
- ADDED (E-12): Supabase config push / CLI login expiry, Git Bash curl
  encoding, GCM push hang, Resend DNS leftovers, Vercel snapshot URLs,
  and "test tooling that lies" (frozen rAF, no compression on localhost).
- ADDED (CONSTITUTION.md M-4): "verify with a second method before
  reporting" — four single-observation claims in four sprints.
- ADDED (DONE_CHECKLIST.md): real-time visual verification, E-15
  measurement, deletable test data, rate-limit boundary test.
- ADDED (PROMPT_LIBRARY/pre-deploy-stress-test.md): pass 5 —
  performance, accessibility, links, responsive range, AI attacks.
- AUTOMATION: `automation/.claude/hooks/package.json` (`"type":
  "commonjs"`) shipped and installed — hooks crashed in every
  `"type": "module"` project; project-guard `--scan` reports tracked
  archives (.zip/.7z/.rar/.tar/.gz) it cannot scan;
  `.github/workflows/version-tag.yml` warns when VERSION has no tag.
- FIXED (hygiene): document headers/footers read 1.5.2, 1.5.3 and 1.5.4
  in different files — all now v1.6; DECISION_LOG footer that sat
  before DL-013 moved to the end; missing tags v1.5.3 and v1.5.4 created
  on their release commits.

---

## v1.5.4 (2026-09-26) — Vibe-Coding Journal lessons

- ADDED (ARCHITECTURE_PATTERNS.md A-3, Database Repository Pattern): a
  repository function feeding a batch loop (AI calls, outbound HTTP —
  anything with a real per-row cost) must take a mandatory, named
  `limit`, never an unbounded `SELECT *` "because it's just a queue" —
  a failed run's leftover rows otherwise compound whole into the next
  run and can blow that run's own time/rate budget. Found live,
  independently, twice on the same project before being generalized.
- ADDED (ARCHITECTURE_PATTERNS.md A-7, Environment Variables Pattern):
  three env var gotchas found live in one session — (1) a numbered
  set (`KEY_1`, `KEY_2`, ...) scanned by a loop with a hardcoded upper
  bound silently drops anything added past it, no error; (2) a local
  `.env`/`.env.local` change never reaches a deployed platform's own
  Production store on its own, always confirm it landed there before
  trusting a fix is live; (3) on Vercel, a `NEXT_PUBLIC_*` var cannot
  be saved as type Secret, and once saved as Secret cannot be
  converted to Config in place — delete and re-add instead.
- FIXED (hygiene, no rule/behavior change): the version identity stamp
  at the bottom of `CONSTITUTION.md`, `CLAUDE_CODE_OPERATIONS.md` and
  `FEATURE_LIFECYCLE.md` still read v1.5.2 — the v1.5.3 update had
  only bumped the three files it actually changed content in. All
  seven Commander documents plus `VERSION` now agree on v1.5.4.

Source: Vibe-Coding Journal project, September 2026.

---

## v1.5.3 (2026-08-07) — IDSS Timetable lessons

Director-approved proposal (`COMMANDER_UPDATE_PROPOSAL.md` / execution content
in `COMMANDER_UPDATE_CONTENT.md`), read against the actual current content of
each target file before applying — two of the six proposed items were already
covered by v1.5.2 and skipped rather than duplicated.

- ADDED (ENGINEERING_RULES.md, new **E-14**): schema/config changes used by
  more than one layer require explicit consumer enumeration in the ANALYSIS
  phase (FEATURE_LIFECYCLE Step 1) and a round-trip test (load → save →
  compare) for every new/changed field — fields were silently lost in forms
  that didn't know about them, twice, before this was formalised.
- ADDED (ENGINEERING_RULES.md E-4 table, new row): CSV/Excel export of
  user-controlled text must guard against formula injection (`=`/`+`/`-`/`@`
  prefix) — minimum protection is an apostrophe prefix before writing the cell.
- ADDED (DONE_CHECKLIST.md): matching checklist items for both of the above,
  in Architecture and Security sections respectively.
- ADDED (ACA_MANAGEMENT_GUIDE.md §1.5, §5.9): non-coder-Director default
  communication standard (literal step-by-step, never assume terminal/git
  familiarity) and a `web_fetch`-on-GitHub caching-unreliability warning
  (prefer local git access when available). The project-specific IDSS
  Handbook content already in this file was left untouched — additions only.
- SKIPPED (already covered, not duplicated): "no secrets in frontend build"
  (E-4's existing Secret management/Service keys rows + security-review.md's
  Client-bundled secrets section already cover this) and "auth rate-limiting
  same sprint" (DONE_CHECKLIST's existing rate-limit item +
  security-review.md's Abuse resistance section already cover this).

Source: IDSS Timetable project, August 2026.

---

## v1.5.2 (2026-08-03) — Security hardening + native token/safety primitives

From a comparative study of ~20 external vibe-coding/Claude-Code repos + the
official Claude Code cheatsheet. Two evidence-based additions that pass the
"simple, fast, minimal-token" test; everything else was consciously rejected
(see DL-013). Zero cost to normal sessions — new content loads only at
security-review / DONE (M-21).

- ADDED (security-review.md + DONE_CHECKLIST.md): the top vibe-coding breach
  vectors Commander didn't cover — Supabase RLS (deny-by-default, owner-scoped),
  object-level access control / IDOR, the NEXT_PUBLIC_/VITE_ client-secret trap,
  wildcard CORS, auth-endpoint rate limiting, security headers, SSRF, webhook
  signature verification. (Taxonomy: benavlabs/vibe-check, MIT; rewritten.)
- ADDED (CLAUDE_CODE_OPERATIONS.md): `/btw` (side question without spending
  context) and `/rewind` / Esc Esc (roll back to a checkpoint; pairs with M-23).
- ADDED: DL-013 records the evidence, the source, and what was rejected
  (SuperClaude/multi-agent/subagent bloat) to protect token economy.

No rule meaning changed; no architecture change. Recommendation stands: FREEZE
and validate through real projects (DL-012).

---

## v1.5.1 (2026-08-03) — Hygiene patch (no functional change)

From an ACA system-review of v1.5. Fixes ONLY (no rule, behavior, or doc
content changed; identity stamps bumped 1.5 -> 1.5.1):
- install-automation.bat header no longer hardcodes a version (says
  "reads /VERSION") — that was the exact stamp still stuck on v1.4.
- lessons-guard.js comments corrected 4h -> 12h to match the code (the
  window was changed in v1.5 but three comments still said 4h).
- .gitignore added (*.zip, OS junk) so release archives are never tracked
  (E-4). Any archive comes from GitHub Releases, not the source tree.

Deferred to a Director-approved proposal (rule/behavior changes, not hygiene):
version-check comparing latest release TAG instead of main; C-8 scoped to
Director-facing output vs internal filesystem edits.

---

## v1.5 (2026-08-02) — Minimal maintenance on canon v1.4

Scope: bug fixes + IP protection ONLY. The v1.4 architecture (fetch/tag model,
M-14, bootstrap, version-check-vs-main, spec→plan→tasks) is UNCHANGED — no rule
meaning altered, no model rewritten. Every doc's fetch/loading prose is exactly
as in v1.4, so code and docs stay consistent.

- ADDED: /VERSION single source; install-automation.bat now seeds
  .commander-version from /VERSION (was hardcoded — the exact drift bug).
- FIXED: patterns-detect.js scans all *_LESSONS.md (was SPRINT_* only, so
  QUICK-mode PROTOTYPE lessons never fed pattern detection).
- FIXED: lessons-guard.js session window 4h → 12h (real sessions run 8h+;
  4h silently bypassed enforcement on long days).
- FIXED: log-change.js caps ACTIVITY_LOG.md (~200KB / newest ~1500 lines).
- FIXED: project-guard.js reads file_path || path (catches MultiEdit).
- ADDED: LICENSE — proprietary / all-rights-reserved (© Davor Mulalić/IDSS123a).

Note: version-check.js is intentionally UNCHANGED. It fetches live `main`; on a
private repo that fetch simply returns nothing and the hook exits cleanly (no
false warning, no crash) — graceful degradation, not a bug.

---

## v1.4 (2026-07-24)

### v1.4 patch (2026-07-27)
- FIXED: `CLAUDE_CODE_OPERATIONS.md`'s `/compact` guidance — "at phase
  boundaries" was too vague to actually produce the behavior. Evidence:
  the v1.3/v1.4 Commander maintenance work itself ran as one unbroken
  multi-day conversation with zero deliberate `/compact` calls, later
  confirmed in Claude Pro's own usage breakdown (95% of that week's
  usage at >150k context, 78% from 8+ hour sessions). Replaced with
  three concrete checkpoints: after every numbered deliverable commit,
  every ~2 hours of continuous work, before switching topics or days.
  No version bump — this is an advisory-document clarity fix (M-21:
  these stay on `main`, never tag-pinned), not a new mechanism or rule.

Trigger: brutal stress-test + comparative report against GitHub Spec
Kit, BMAD, OpenSpec, and Agent OS (2026-07-23) — see AUDIT-002/AUDIT-003
in AUDIT_LOG.md for full detail.

- ADDED: `automation/.github/workflows/project-guard.yml` — runs
  `project-guard.js --scan` server-side on every push/PR, closing the
  gap where a push outside the ACA's own session (e.g. GitHub web
  upload) bypasses every local hook
- ADDED: release tagging practice — every version bump gets an
  annotated git tag immediately after push; bootstrap (`initial_
  instructions.md` Step 3, `install-automation.bat`) now fetches
  executable automation (hooks, settings, installer, CI workflow) from
  the release tag, never from `main`. Advisory documents deliberately
  stay on `main` (M-21); `version-check.js` is unchanged. Retroactively
  tagged v1.3.
- ADDED: first real M-19 audit (AUDIT-003) — E-3 and E-11 amended to
  match real, legitimate project practice found in idss-handbook
  (Server-Action forms, CSS-token styling); A-5, A-10, E-5 extended
  with 3 new rules (maxTokens sizing, AI-derived-content FK cascade,
  HTTP-200-≠-usable-output); governance/product commit ratio computed
  (54 : 77) and the computation step added to the audit skill for
  future runs
- ADDED: `specs/[feature-name]/` spec→plan→tasks layer — `/specify`
  (SPEC.md: what/why, no tech stack), `/plan-feature` (PLAN.md:
  technical approach checked against ARCHITECTURE_PATTERNS.md and
  ENGINEERING_RULES.md), `/tasks` (TASKS.md: ordered checklist).
  Closes the one structural gap every competing spec-driven framework
  treats as its core value proposition
- ADDED: DL-012 — pause further investment in untested
  model-agnosticism (graceful-degradation prose) until Commander runs
  on a real second ACA
- CHANGED: `FEATURE_LIFECYCLE.md` Steps 1–3 reference the new spec
  artifacts instead of describing freeform reasoning; Steps 4–7
  unchanged
- CHANGED: `CLAUDE_CODE_OPERATIONS.md` §5 — points to the real
  `PROJECT_CLAUDE_MD_TEMPLATE.md` instead of a stale inline example
  that had drifted out of sync (M-7)

---

## v1.3 (2026-07-23)

### v1.3 stress-test fixes (2026-07-23)
- FIXED: project-guard.js ReDoS — a pathological regex in the config
  (catastrophic backtracking) froze the hook on every edit; each rule
  now runs in a 500ms vm timebox: hook mode skips the dead rule (fail
  open), CLI `--scan` reports it as a config defect and exits 1
- FIXED: initial_instructions.md Step 3 — now installs all five hooks
  + guard config + skills; dead fallback to the removed
  commander-automation.zip replaced with a shallow `git clone` copy;
  version references brought to v1.3
- FIXED: README "New projects" — concise two-path bootstrap
  (paste initial_instructions.md / run install-automation.bat) instead
  of the stale start-new-project description

- ADDED: E-13 Mechanically Checkable Rules Ship as Automation (🟡) —
  scriptable rules (forbidden strings, secret patterns, lint gates)
  ship as hooks on hook-capable ACAs, or as the one-line
  `project-guard.js --scan` pre-commit step elsewhere. Prose
  duplicating a shipped hook is deleted. (ENGINEERING_RULES.md)
- ADDED: M-23 Destructive-Action Confirmation (🔴) — git history
  rewrites require explicit prior approval, no low-risk exception;
  external-state claims justifying destructive-adjacent actions are
  verified live before execution. (CONSTITUTION.md)
- ADDED: automation/.claude/hooks/project-guard.js — configurable
  forbidden-pattern guard: PostToolUse block mode + `--scan` CLI mode;
  per-project config (project-guard.config.json, example included)
- ADDED: automation/.claude/skills/ — /kraj, /sprint-close,
  /commander-audit: recurring rituals load instructions only on
  invocation; PROMPT_LIBRARY originals remain the fallback for ACAs
  without skill support
- ADDED: M-18 harvest from vibe-coding-journal sprint 06 — E-4
  pre-push secret audit covers tracked binaries; E-8 allowlist
  redaction of error bodies + external-trigger timeout-notification
  rule; E-11 + DONE_CHECKLIST no future-dated test fixtures in
  production tables; E-12 Vercel Sensitive env vars are write-only
- CHANGED: automation/PROJECT_CLAUDE_MD_TEMPLATE.md — all 15 🔴
  CRITICAL rules inlined as one-line compressions; full documents read
  on demand per M-21 tiers; replaces the 5-document raw-URL load every
  session (~60K tokens) with zero mandatory fetches
- CHANGED: automation/install-automation.bat — additionally installs
  project-guard.js, skills/, and seeds project-guard.config.json;
  `.commander-version` seeded as 1.3
- CHANGED: automation/.claude/settings.json — registers project-guard
  as second PostToolUse hook (five hooks total)
- CHANGED: CLAUDE_CODE_OPERATIONS.md — measured context practice:
  /context at phase boundaries, deliberate /compact with focus
  instructions
- REMOVED: automation/commander-automation.zip — tracked derived
  binary, prohibited by the new E-4 binary-audit rule (the folder it
  mirrors is the source of truth)

Constraint honoured: every v1.3 change replaces a manual step or
removes tokens (approved efficiency strategy, 2026-07-23); nothing
additive-only. Rejected by the same test: standing subagent rules,
blanket MCP server expansion.

## v1.2 (July 2026)

### v1.2 stress-test fixes (2026-07-18)
- FIXED: install-automation.bat now installs all 4 hooks and creates `.commander-version`
- FIXED: README.md Repository Structure updated (M-22, CHANGELOG, initial_instructions, kraj.md, automation/)
- FIXED: ENGINEERING_RULES.md version bumped to 1.2 (contains v1.2 Conventional Commits addition)
- FIXED: ACA_MANAGEMENT_GUIDE.md dead reference (recover-env.md → CLAUDE_CODE_OPERATIONS.md)
- FIXED: version-check.js sanitizes corrupt `.commander-version` content


- ADDED: M-21 Tiered Loading — read only what the task requires (CONSTITUTION.md)
- ADDED: M-22 KRAJ Protocol — end-of-project Commander update, 5 steps with mandatory Director approval (CONSTITUTION.md)
- ADDED: PROMPT_LIBRARY/kraj.md — KRAJ execution template
- ADDED: COMMANDER_CHANGELOG.md (this file)
- ADDED: automation/.claude/hooks/version-check.js — SessionStart hook, detects project vs Commander version drift
- ADDED: automation/.claude/hooks/patterns-detect.js — Stop hook, auto-detects rules recurring in 3+ sprint lessons files → corrections/PATTERNS.md
- ADDED: `.commander-version` file created at project bootstrap (initial_instructions.md Step 3)
- ADDED: Emergency Brake clause in M-4 — destructive actions always require explicit human confirmation
- ADDED: Conventional Commits format in E-10 (ENGINEERING_RULES.md)
- CHANGED: initial_instructions.md — complete rewrite (M-21/M-22 alignment, M-16 stack question in Step 2, corrected automation paths, KRAJ delegates to M-22 instead of defining its own protocol)
- CHANGED: PROMPT_LIBRARY/start-new-project.md — now a redirect to initial_instructions.md (single source of truth, M-7)
- CHANGED: automation/PROJECT_CLAUDE_MD_TEMPLATE.md — v1.2, M-21 tier references, KRAJ section references M-22
- CHANGED: README.md — workflow section rewritten around tiered loading
- CHANGED: automation/.claude/settings.json — registers SessionStart and second Stop hook

## v1.1 (July 2026)

- ADDED: Severity levels on all rules (🔴 CRITICAL / 🟡 STANDARD / 🟢 PREFERRED)
- ADDED: Status tags ([ACTIVE] / [DEPRECATED] / [SUPERSEDED])
- ADDED: Document precedence resolution order (CONSTITUTION.md preamble)
- ADDED: M-15 Confidentiality Rules Propagate to Every Surface (learned from web-app-chronos audit-log leak)
- ADDED: M-16 Stack Deviation Is a Path, Not an Exception
- ADDED: M-17 Deprecation Protocol
- ADDED: M-18 Sprint-Level Learning Capture (corrections/ folder)
- ADDED: M-19 Annual Commander Audit
- ADDED: M-20 Quick Mode for MVPs and Prototypes
- ADDED: ACA_COMMUNICATION_PROTOCOL.md (C-1 through C-11)
- ADDED: CLAUDE_CODE_OPERATIONS.md
- ADDED: AUDIT_LOG.md
- ADDED: automation/ — log-change.js + lessons-guard.js hooks, PROJECT_CLAUDE_MD_TEMPLATE.md, installer
- ADDED: PROMPT_LIBRARY/commander-audit.md, sprint-lessons.md
- ADDED: Express translation blocks in ARCHITECTURE_PATTERNS.md (A-1, A-2, A-3, A-8)
- ADDED: Post-Deploy Verification section in DONE_CHECKLIST.md
- ADDED: DL-011 Shadcn/UI (DECISION_LOG.md)
- ADDED: DL-009 Vite+Express alternate stack, DL-010 Render.com deployment
- CHANGED: DONE_CHECKLIST.md — Sprint-Level Learning and Commander Compliance Scoring sections
- CHANGED: PROMPT_LIBRARY/start-new-project.md, security-review.md, pre-deploy-stress-test.md — lessons from web-app-chronos (10 sprints, 2 stress tests)

## v1.0 (June 2026)

- Initial release: CONSTITUTION.md (M-1 through M-14), ENGINEERING_RULES.md (E-1 through E-12), ARCHITECTURE_PATTERNS.md (A-1 through A-10), FEATURE_LIFECYCLE.md, DONE_CHECKLIST.md, DECISION_LOG.md (DL-001 through DL-008), ACA_MANAGEMENT_GUIDE.md, PROMPT_LIBRARY (7 prompts), README.md

---

*Commander v1.10.1 — IDSS123a Organisation — Davor Mulalić — direktor@idss.ba*
