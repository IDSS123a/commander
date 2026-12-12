# Commander — Project Operating System

**Owner:** Davor Mulalić — P.U. Internationale Deutsche Schule Sarajevo
**Purpose:** Universal AI Coding Assistant operating system for all projects
**Version:** 1.10.1 — December 2026

---

## What This Is

Commander is a **Project Operating System (POS)** — a standardised set of documents
and rules that any AI Coding Assistant (ACA) must follow when working on any project
under the IDSS123a organisation.

It is **model-agnostic**: it works equally with Claude, Windsurf, Cursor, Bolt,
Lovable, Google Antigravity, GitHub Copilot, and any future ACA.

It is **self-improving**: every project feeds corrections and improvements back into
Commander through the sprint-level learning system (M-18), making the next project
start from a stronger baseline.

---

## How to Start an ACA Conversation (M-21 Tiered Loading)

Commander uses **tiered loading** to minimise token consumption.
The ACA reads only the documents required for the current task.

**Projects with the automation layer installed (v1.3+): nothing to
paste.** The `CLAUDE.md` installed by `automation/` carries the 🔴
CRITICAL rules inline and directs on-demand reading — session start
costs zero fetches. The URL blocks below are the fallback for ACAs
without a `CLAUDE.md` mechanism.

### Bug fixes and small changes (Tier 2)

```
Commander Constitution:
https://raw.githubusercontent.com/IDSS123a/commander/main/CONSTITUTION.md

Commander Engineering Rules:
https://raw.githubusercontent.com/IDSS123a/commander/main/ENGINEERING_RULES.md

Commander Architecture Patterns:
https://raw.githubusercontent.com/IDSS123a/commander/main/ARCHITECTURE_PATTERNS.md

Commander ACA Communication Protocol:
https://raw.githubusercontent.com/IDSS123a/commander/main/ACA_COMMUNICATION_PROTOCOL.md

Project Constitution:
https://raw.githubusercontent.com/IDSS123a/[project-repo]/main/CONSTITUTION.md

Current Sprint:
https://raw.githubusercontent.com/IDSS123a/[project-repo]/main/sprints/SPRINT_XX.md
```

### New projects (Tier 3) — two ways to bootstrap

Both end the same way: the ACA works exclusively under Commander from
the first message.

1. **Paste-in (any ACA):** copy the ENTIRE `initial_instructions.md`
   as the first message of a new session. The ACA silently reads the
   governance, asks the Director 5 questions in Bosnian, then scaffolds
   everything: repo, hooks, skills, CLAUDE.md, project Constitution,
   Sprint 01, first commit.
2. **Local installer (repo on disk):** run
   `automation\install-automation.bat C:\path\to\project` — all five
   hooks, skills, guard config, CLAUDE.md and `.commander-version` in
   one command — then start the ACA session in that folder.

(`PROMPT_LIBRARY/start-new-project.md` redirects to
`initial_instructions.md`.)

### End of project

Type: **KRAJ** (or `/kraj` in Claude Code) — the ACA executes M-22
(KRAJ Protocol) automatically. Sprint close-out: `/sprint-close`.

### Quick Mode (MVPs and Prototypes — M-20)

Full Commander governance is designed for institutional platforms. For
one-day MVPs, rapid prototypes, or validation experiments, use Quick Mode.

**Read only:**
- CONSTITUTION.md — M-1 through M-5 (the five 🔴 CRITICAL mindset rules)
- ENGINEERING_RULES.md — E-1 (TypeScript), E-4 (Security), E-5 (Error Handling)
- ACA_COMMUNICATION_PROTOCOL.md — C-1 through C-5 (core communication rules)

**Skip in Quick Mode:**
- ARCHITECTURE_PATTERNS.md, FEATURE_LIFECYCLE.md, DONE_CHECKLIST.md
- Sprint documents (no sprints — build in one pass)

**Upgrade path:** If the prototype is validated and becomes a real project,
apply Full Commander governance before sprint 2.

---

## Document Hierarchy & Precedence

```
Commander/CONSTITUTION.md              ← Universal mindset (always wins)
Commander/ENGINEERING_RULES.md        ← Universal code standards (wins on code)
Commander/ARCHITECTURE_PATTERNS.md    ← Universal structural rules (wins on structure)
Commander/ACA_COMMUNICATION_PROTOCOL.md ← ACA output standards (wins on communication)
Commander/FEATURE_LIFECYCLE.md        ← Universal build process
Commander/DONE_CHECKLIST.md           ← Universal definition of done
Commander/DECISION_LOG.md             ← Universal technology decisions
Commander/ACA_MANAGEMENT_GUIDE.md     ← ACA management practices
Commander/CLAUDE_CODE_OPERATIONS.md   ← Director's Claude Code guide
Commander/PROMPT_LIBRARY/             ← Reusable prompt templates
[Project]/CONSTITUTION.md            ← Project-specific rules (inherits Commander)
[Project]/sprints/SPRINT_XX.md       ← Current sprint scope
[Project]/corrections/               ← Sprint-level lessons learned
```

**Conflict resolution:** Higher in this list wins in its domain.
See CONSTITUTION.md header for the explicit precedence order.

---

## Severity Levels

Every rule in Commander is tagged with a severity level:

| Level | Meaning | Policy |
|-------|---------|--------|
| 🔴 CRITICAL | Violation causes structural damage | Never skip. No exceptions. |
| 🟡 STANDARD | Violation creates technical debt | Follow by default. Document exceptions. |
| 🟢 PREFERRED | Best practice | Flexible in exceptional, documented situations. |

---

## Rule Lifecycle

Every rule has a status tag:

| Tag | Meaning |
|-----|---------|
| `[ACTIVE]` | Current rule, enforced on all projects |
| `[DEPRECATED: reason, date]` | No longer enforced. Kept for history. |
| `[SUPERSEDED BY X-XX]` | Replaced by a newer rule. |

Rules are never deleted — they are deprecated or superseded.
This preserves the evolution history for audits. See M-17.

---

## Self-Improvement Loop

Commander improves with every project through this cycle:

```
┌─────────────────────────────────────────┐
│  1. Start project with current Commander │
│                                         │
│  2. ACA records corrections per sprint  │
│     → corrections/SPRINT_XX_LESSONS.md  │
│                                         │
│  3. Done Checklist includes Compliance  │
│     Scoring at end of each sprint       │
│                                         │
│  4. At project end: ACA reads all       │
│     corrections/ files and updates      │
│     Commander repository                │
│                                         │
│  5. Next project starts with improved   │
│     Commander                           │
└─────────────────────────────────────────┘
```

Additionally, an annual Commander Audit (M-19) reviews all rules
for relevance, consolidates overlaps, and retires outdated rules.

---

## Repository Structure

```
commander/
├── README.md                        ← This file
├── CONSTITUTION.md                  ← Universal mindset (M-1 to M-23)
├── ENGINEERING_RULES.md             ← Universal code standards (E-1 to E-13)
├── ARCHITECTURE_PATTERNS.md         ← Universal structural rules (A-1 to A-10)
├── FEATURE_LIFECYCLE.md             ← Universal build process
├── DONE_CHECKLIST.md                ← Universal definition of done
├── DECISION_LOG.md                  ← Universal technology decisions (DL-001 to DL-011)
├── COMMANDER_CHANGELOG.md           ← Version diff reference (read on version mismatch only)
├── ACA_MANAGEMENT_GUIDE.md          ← ACA management practices
├── ACA_COMMUNICATION_PROTOCOL.md    ← ACA output and interaction standards (C-1 to C-11)
├── CLAUDE_CODE_OPERATIONS.md        ← Director's Claude Code operator guide
├── AUDIT_LOG.md                     ← Commander Audit history
├── initial_instructions.md          ← Project bootstrap (Director copy/pastes into new ACA)
├── automation/                      ← Deterministic layer (installed per project)
│   ├── install-automation.bat       ← One-command installer
│   ├── PROJECT_CLAUDE_MD_TEMPLATE.md ← CLAUDE.md with critical rules inline
│   └── .claude/
│       ├── settings.json            ← Hook wiring
│       ├── project-guard.config.example.json
│       ├── hooks/                   ← version-check, log-change,
│       │                              project-guard, lessons-guard,
│       │                              patterns-detect, package.json
│       │                              (CommonJS — v1.6)
│       └── skills/                  ← /kraj, /sprint-close, /commander-audit
└── PROMPT_LIBRARY/
    ├── start-new-project.md         ← Redirect to initial_instructions.md
    ├── create-feature.md
    ├── bug-fix.md
    ├── review-code.md
    ├── security-review.md
    ├── prepare-sprint.md
    ├── pre-deploy-stress-test.md
    ├── sprint-lessons.md            ← Template for sprint corrections
    ├── commander-audit.md           ← Prompt for annual Commander Audit
    └── kraj.md                      ← KRAJ Protocol (M-22) — fallback for non-skill ACAs
```

---

## Active Projects

| Project                               | Repository                                                                 | Status                             |
| ------------------------------------- | -------------------------------------------------------------------------- | ---------------------------------- |
| IDSS Handbook Web App                 | [web-app-idss-handbook](https://github.com/IDSS123a/web-app-idss-handbook) | Active                             |
| Chronos (Obligation/Deadline Tracker) | [web-app-chronos](https://github.com/IDSS123a/web-app-chronos)             | Active — v1.0, 10 sprints complete |
| Vibe-Coding Journal                   | [web-app-vibe-coding-journal](https://github.com/IDSS123a/web-app-vibe-coding-journal) | Active — 6 sprints, deployed |
| Davor Mulalić Personal Web Page       | [personal-web-page](https://github.com/mulalicd/personal-web-page)         | Live — 4 sprints (S04 rolled back) |
| VIP Travel                            | TBD                                                                        | Active                             |
| IDSS ISO QMS Web App                  | TBD                                                                        | Planned                            |
| AISBP Framework                       | TBD                                                                        | Planned                            |

---

## Version History

```
v1.0  2026-06  Initial Commander system. 6 core documents + Prompt Library.
               Proven across: IDSS Handbook (12 sprints), Chronos (10 sprints).

v1.1  2026-07  Added: severity levels (🔴/🟡/🟢), status tags ([ACTIVE]/[DEPRECATED]),
               document precedence order, deprecation protocol (M-17), sprint-level
               learning capture (M-18), annual audit protocol (M-19), Quick Mode (M-20),
               Commander Compliance scoring in Done Checklist,
               ACA Communication Protocol (C-1 to C-11),
               Claude Code Operations Guide, Audit Log,
               sprint-lessons and commander-audit prompt templates.
               Source: comprehensive system review, Claude Code research,
               viral prompt code debunking.

v1.2  2026-07  Added: 4-hook automation layer (log-change, lessons-guard,
               version-check, patterns-detect + installer, CLAUDE.md template),
               tiered loading (M-21), KRAJ protocol (M-22), kraj.md,
               initial_instructions.md rewrite, COMMANDER_CHANGELOG.md,
               .commander-version bootstrap, M-4 Emergency Brake,
               E-10 Conventional Commits. Stress-test fixes 2026-07-18.
               Source: vibe-coding-journal operation.

v1.3  2026-07  Added: E-13 (checkable rules ship as automation), M-23
               (destructive-action confirmation), project-guard.js hook, skills
               (/kraj, /sprint-close, /commander-audit), COMMANDER_CHANGELOG.md,
               sprint-06 M-18 harvest (E-4, E-8, E-11, E-12, DONE_CHECKLIST).
               Changed: CLAUDE.md template — critical rules inline, zero-fetch
               session start; measured /context + /compact practice.
               Removed: tracked commander-automation.zip (new E-4 rule).
               Source: approved efficiency strategy (official Claude Code
               cheatsheet capabilities only) + vibe-coding-journal M-18 harvest.
               Constraint: every change replaces a manual step or removes
               tokens; subagent rules and MCP expansion rejected by that test.

v1.10.1 2026-12 Hygiene + drift check + personal-web-page lessons: live
               stamps unified; template inlines E-30, E-31, E-33; CI fails
               on stamp or template drift; E-12 alert recipient, A-5 key
               rotation on 401/403.

v1.10.0 2026-12 BGT end-of-project update, round 2 (M-22 KRAJ): new E-30
               (canonical elements by the system, calibrated LLM gates),
               E-31 (measure twice with an available instrument), E-32 to
               E-38; M-4 Learned-From; DL-031 to DL-035.

v1.9.0 2026-11  BGT end-of-project update (M-22 KRAJ): new E-26 (deploy
               identity equals commit identity), E-27 (static derived
               artifacts carry provenance), E-28 (every refund path paired
               with a cap), E-29 (security-test fixtures forged at runtime);
               Learned-From additions to M-4, E-12, A-1; FEATURE_LIFECYCLE
               freeze-reopen note; DL-025 to DL-030.

v1.8.1 2026-11  Hygiene + personal-web-page maintenance lessons: every live
               version stamp unified; CLAUDE.md template now inlines all
               🔴 rules (M-23, M-24, E-18, E-19, E-22, C-12, C-13 were
               missing); A-8 free-plan pausing + E-12 always-green checks.

v1.8.0 2026-11  IBL Lesson Planner end-of-project update (M-22 KRAJ):
               new E-22 (stored content never regenerated by the AI,
               CRITICAL), E-23 (zero-tolerance output rules after
               generation), E-24 (lazy SPAs survive a release), E-25 (code
               shared by two runtimes; all CI steps locally), C-13 (show the
               owner results, not stages, CRITICAL); C-12 raised to CRITICAL;
               DL-020 to DL-024; Learned-From additions to M-4, M-7, M-10,
               M-14, E-12, E-13, E-15, E-18, A-5.

v1.7.0 2026-10  Weekly Menu (IMH + IDSS) end-of-project update (M-22 KRAJ):
               new E-17 (text with escapes via file tools), E-18 (owner-run
               SQL scripts, CRITICAL), E-19 (owner-lockout rehearsal,
               CRITICAL), E-20 (authorization matrix with role changes),
               E-21 (dependent fields refresh), C-12 (owner file handling);
               DL-015 to DL-019; Learned-From additions to M-4, M-18, M-24,
               E-4, E-8, E-12, E-13, E-16; DONE checklist, operations
               section 11 and an audit-gated bootstrap variant.

v1.6.2 2026-10  Vibe-Coding Journal lessons (M-22 KRAJ, second pass):
               A-4 split-tier-by-section permission gating, A-5
               extractive-vs-generative AI call classification (three
               confirmed instances), A-12 documented limitation
               (sequential calls are invisible to the in-flight cache),
               E-12 a push is not an instant deploy. No new rules, no
               severity changes, no deprecations -- all four are
               Learned-From additions to rules already shipped in
               v1.6.1. All document stamps unified to v1.6.2.

v1.6.1 2026-09  Vibe-Coding Journal lessons (M-22 KRAJ, its first-ever
               pass): E-5 timeout-as-retryable in rotation loops, A-3
               UPDATE/DELETE row-count check, A-8 PostgREST .is() vs
               .eq() null, new A-12 in-flight request de-duplication
               (merged concurrently with personal-web-page's own new
               A-11 below — same version, two projects, reconciled by
               hand), DONE_CHECKLIST mandatory pre-launch adversarial
               pass + exemption-testing discipline, six Learned-From
               additions to E-4/E-12/M-2/M-4/M-12/security-review.md.
               All document stamps unified to v1.6.1.

v1.6  2026-09  personal-web-page lessons (M-22 KRAJ): new E-15 (performance
               claims need stable measurement), A-11 + DL-014 (content single
               source, every fact sourced), DL-005 model hard pin deprecated
               (availability-checked alias + fallback), A-5 AI resilience and
               injection hardening, A-8 Vite + Supabase shared schemas, E-4
               uniform public responses, E-11/E-12 additions, DONE_CHECKLIST
               and stress-test pass 5. Automation: hooks/package.json
               (CommonJS), project-guard flags archives, tag-check workflow.
               All document stamps unified to v1.6; tags v1.5.3/v1.5.4 added.

v1.5.4 2026-09  Vibe-Coding Journal lessons: A-3 mandatory limit on batch
               queries, A-7 env var gotchas (numbered keys, platform env
               stores, Vercel Secret type).

v1.5.3 2026-08  IDSS Timetable lessons: E-14 schema/config consumer
               enumeration + round-trip test, E-4 CSV/Excel formula-
               injection row, ACA_MANAGEMENT_GUIDE web_fetch-caching
               and non-coder-communication additions (IDSS Handbook
               content in that file left untouched). Secrets-in-
               frontend-build and login rate-limiting proposals from
               the same source skipped — already covered by v1.5.2's
               security-review.md/DONE_CHECKLIST additions.

v1.5.2 2026-08  Security hardening (evidence-based) + native primitives.
               security-review/DONE add RLS, IDOR, NEXT_PUBLIC secret trap,
               CORS/rate-limit/headers/SSRF/webhook checks; ops guide adds
               /btw and /rewind. DL-013 records sources + what was rejected.

v1.5.1 2026-08  Hygiene patch (no functional change): installer header no
               longer hardcodes a version; lessons-guard comments 4h->12h;
               .gitignore added so release archives are never tracked (E-4).

v1.5  2026-08  Minimal maintenance on canon v1.4 (architecture unchanged).
               Added: /VERSION single source (installer seeds from it, was
               hardcoded); LICENSE (proprietary). Fixed: patterns-detect
               scans all *_LESSONS.md (QUICK mode included); lessons-guard
               4h->12h; log-change size cap; project-guard file_path||path.
               version-check left unchanged (degrades gracefully on private).

v1.4  2026-07  Added: CI enforcement (project-guard.yml runs the guard
               server-side on every push/PR — closes the gap where a
               push outside the ACA's own session bypasses local hooks),
               release tagging (executable automation pinned to a
               version tag, never main), first real M-19 audit
               (AUDIT-003: E-3/E-11 amended to match real project
               practice, A-5/A-10/E-5 extended with 3 new learned-from
               rules, governance/product commit ratio measured),
               spec→plan→tasks layer (/specify, /plan-feature, /tasks —
               specs/[name]/SPEC.md → PLAN.md → TASKS.md,
               FEATURE_LIFECYCLE Steps 1-3 rewritten to reference them),
               DL-012 (pause unproven model-agnosticism investment).
               Source: brutal stress-test + comparison against GitHub
               Spec Kit/BMAD/OpenSpec/Agent OS (2026-07-23).
```

---

*Maintained by Davor Mulalić — direktor@idss.ba*
