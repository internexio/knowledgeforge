# Memory Architecture

## Module Metadata

```yaml
module:
  title: Memory Architecture
  version: 7.8.0
  purpose: Four-tier memory system -- persistent domain knowledge (Tier 0), routing index (Tier 1), mode state (Tier 2), and archived history (Tier 3) -- plus three cross-session audit logs (routing_decision_log, attempt_ledger, grader_verdict_ledger) that maintain routing accuracy, iterative loop convergence and completion-claim integrity across sessions
  topics: [memory, context-management, session-persistence, consolidation, skeptical-verification, persistent-knowledge, routing-audit-log, metric-aggregates, attempt-ledger, iterative-convergence]
  contexts: [long-sessions, mode-transitions, context-pressure, state-management, cross-session-knowledge, routing-decision-audit, kf-loop-substrate]
  difficulty: advanced
  related: [00_Orchestrator, 03_Coordination_Patterns, 04_Specification_Templates, 14_Metacognitive_Monitor, 16_Operational_Bounds, 17_Temporal_Knowledge, 20_Permission_Model, 21_Knowledge_Accretion, 26_KF_LOOP_Substrate, 30_Completion_Gate]
  added_in: "6.1"
  implements: "Directive 2 (Three-Tier Memory Architecture), extended to four tiers in 6.2"
  changelog:
    7.8.0:
      date: 2026-12-14
      driver: knowledgeforge-reconcile-core
      changes:
        - Reconciled public 7.6.0 (attempt_ledger, grader_verdict_ledger) with core 7.7.0 (routing_decision_log 1.1/1.2, registry namespaces).
    7.6.0:
      date: 2026-11-11
      driver: knowledgeforge-core-j2c
      changes:
        - Added grader_verdict_ledger schema v1.0 alongside attempt_ledger: permanent per-task_id retention of signed Completion Gate verdicts (Module 30) on the grader host, with an Orchestra copy once that integration exists.
    7.5.0:
      date: 2026-08-12
      driver: knowledgeforge-core-31l
      changes:
        - Added attempt_ledger schema alongside routing_decision_log (DECISION-1 Option a selected). Satisfies I2 (cross-iteration memory) for Module 26 KF-LOOP Substrate. Schema version 1.0.
        - attempt_ledger is partitioned by loop_id; retention is permanent per partition (rolling eviction would allow excluded hypotheses to re-enter scope). Fields include loop_id, iteration_number, timestamp, stratify_axis, stratify_stratum, root_cause_title, hypothesis_summary (exclusion target), action_taken, outcome_label, metric_delta.
        - Renamed section "Routing Decision Log" to "Cross-Session Audit Logs" to reflect both logs. Section now carries a brief framing note explaining the two-log shape and shared design principle.
        - No changes to routing_decision_log schema or retention. schema_version 1.0 unchanged. Existing readers unaffected.
        - Reference instance: kf-loop-mode-calibration adopts routing_decision_log as its de facto attempt_ledger (re_route_reason -> hypothesis_summary; re_routed=true -> attempt entry). Adoption is non-breaking (optional fields added).
    7.7.0:
      date: 2026-10-02
      driver: knowledgeforge-core-6wv.3
      changes:
        - "routing_decision_log schema → v1.2: added decision_type_structural_signals field {reckoning_candidate: bool, novel_candidate: bool}. Signal 1 (reckoning_candidate): response_length < 80 tokens AND no enumerated alternatives/trade-offs/criteria present (style-invariant check; NOT hedge-token based). Signal 2 (novel_candidate): no cited precedent AND concept label absent from wiki index (MemPalace grep fallback pre-M22-Phase-2). Both signals are structural — computed from observable session artifacts rather than LLM self-assessment. Partial hardening of decision_type classification: signals are advisory (not authoritative), but provide a deterministic floor for the accretion gate and downstream modules consuming decision_type."
    7.6.0-core:
      date: 2026-09-24
      driver: knowledgeforge-core-cby
      changes:
        - "routing_decision_log schema → v1.1: added optional selected_role field (unqualified id, e.g. 'cos', 'finance'). Present only on role invocations; omitted on bare mode invocations. Same read-time composition rule as selected_variant — consumers compose the qualified form at read time, not write time. schema_version bumped from 1.0 to 1.1. (NEW 7.35.0)"
        - "Tier 0 new namespace registry/: portfolio manifests, one per project. Write access: Chief of Staff role only (cross_project_read=true). All other roles read-only for their own project manifest. (NEW 7.35.0)"
        - "Tier 0 new namespace ledger/: append-only event log for the Role Agent Layer (M29). Event types: decision_made, artifact_shipped, blocker_raised, budget_warning, escalation, digest_published, registry_updated. Schema per event mirrors routing_decision_log conventions. Retention: permanent, monthly archive at wiki/operations/role-ledger/{YYYY-MM}.md. (NEW 7.35.0)"
    7.5.0-core:
      date: 2026-09-08
      driver: pilot-2026-09-08
      changes:
        - Added M31 (Research Loop Protocol, then numbered 26) and M27 (Project Continuity Layer) to related modules.
        - Noted that M27 PreCompact hook backs up raw transcript turns to SQLite before compaction — this is the Tier 3 write-path for M27-managed projects. Transcript backup is non-blocking (hook NEVER exits nonzero) and complements MemPalace storage; the two are additive. PreCompact SQLite backup is project-scoped (inside the pilot project repo); MemPalace is cross-project. When both are present, Tier 3 retrieval checks MemPalace first (semantic), SQLite transcript backup second (project-local verbatim).
        - Added notation that the informal `attempt_ledger.jsonl` pattern used in pre-M27 research projects is superseded by M27's typed-event schema (FACT, DECISION, DEADIDEA, DIRECTIVE, CHAMPION, VARIANT). The 4-tier retrieval model is unchanged; M27 adds an enforcement layer beneath it at the project level. Tier 0 wiki is the target for accreted FACTs and DECISIONs from M27-managed projects (via M21 accretion, 7.6.0).
    7.4.0:
      date: 2026-08-09
      driver: knowledgeforge-core-e49
      changes:
        - Added fourth canonical re_routing_trigger — downstream_step_premise_invalidation. Fires when a downstream chain step returns response.upstream_invalidation at Sev2+ (per Module 04 handoff_contract response_schema, 7.4.0). routing_decision_log entry sets re_routed = true; re_route_reason carries invalidated_step_id + evidence_ref from the upstream_invalidation signal. Cross-refs — Module 00 re-entry rule (writer), Module 04 upstream_invalidation field (source), Module 16 metric #10 (consumer).
        - No schema_version change. No changes to existing three triggers or non-triggers.
    7.3.1:
      date: 2026-07-01
      driver: knowledgeforge-core-b3g
      changes:
        - Fixed Tier 3 body: access_pattern and search_protocol search_protocol step 2 corrected — removed stale "metadata pre-filter via search_memories" claim; replaced with Phase 1 (mempalace_search wing/room scope) / Phase 2 deferred split, matching M24 6.6.0 Retrieval Protocol.
        - Fixed CC Doc Tier 3 description — removed aspirational "metadata pre-filtering" claim; added Phase 1/Phase 2 split note.
        - Note: 7.3.0 changelog entry incorrectly claimed CC Doc Tier 3 was updated in gkf — that work was deferred to b3g.
    7.3.0:
      date: 2026-07-01
      driver: knowledgeforge-core-gkf
      changes:
        - Added "cc Substrate Projections (Claude Code)" subsection — places .claude/rules/ and auto-memory in the tier model without introducing new tiers.
        - .claude/rules/ is a compiled projection of Tier 0; activation_profile.trigger governs which compilation target is used (invariant → unscoped rule, path_bound → path-gated rule, task_bound → skill). Write-time invariant stated — manual rule edits are overwritten on next compile.
        - auto-memory (~/.claude/projects/<proj>/memory/MEMORY.md) is harness-managed scratch sitting below Tier 1 — not KF-managed, not a tier. Do not accrete to it.
        - Added comparison table: four KF tiers + auto-memory with scope and managed-by columns.
        - Updated CC Doc Tier 0 description to note cc substrate projections.
        - No schema changes. schema_version unchanged.
    7.2.1:
      date: 2026-05-11
      changes:
        - Added re_routing_triggers enumeration to routing_decision_log section — canonical events that set re_routed = true (resolves F3 from kf-7.2.0 audit redo; previously this definition lived only in project agent instructions prose)
        - Three canonical triggers (at 7.2.1) — navigator_activation_after_initial_routing, user_explicit_redirect, critic_adversarial_wrong_mode_finding; fourth trigger added in 7.4.0 (downstream_step_premise_invalidation)
        - Three non-triggers documented — chain_progression, variant_selection_within_mode, critic_revision_loop
        - Cross-refs added — Module 00 (writer), Module 16 metric #10 (consumer), Module 04 trigger_disambiguator (refinement target)
        - Added variant ID composition rule to selected_variant field — `<selected_mode>.<selected_variant>` is the canonical qualified form used by Module 16 metric #10 per_variant tracking; Modules 05 and 07 variants[].id stored unqualified (resolves F7 from kf-7.2.0 audit redo; new finding surfaced on second-pass parity check)
        - No schema field changes. schema_version remains 1.0.
    7.2.0:
      date: 2026-05-10
      changes:
        - Added routing_decision_log section (schema_version 1.0) — audit trail of every routing decision, separate concern from routing_index state (resolves ERA F4 from chain-log-01-tool-calling)
        - Retention — rolling 1000 entries + permanent re-route archive at wiki/operations/routing-log/{YYYY-MM}.md
        - Added tier_2_metric_aggregates schema for weekly metric persistence beyond rolling window
        - Data source for Module 16 metric #10 (mode_selection_accuracy) — primary measurement reads live log; calibration reads aggregates after window rolls
        - Source: docs/planning/Typed_Mode_Calling/ chain-logs 01–04 (Track C)
    6.6.1: |
      - Added routing_index_schema section with field-level contract and schema version (ERA finding F6)
      - Each module's read/write fields declared in contract
      - Schema version field enables detection of cross-module misalignment
      - Drift detection rule: absent fields log to Tier 2, surface at session end
    6.5.0: |
      - Tier 3 rewritten from "grep-only" to semantic vector search via MemPalace sidecar (Module 24)
      - Tier 3 now carries recall benchmarks: 96.6% R@5 (verbatim+semantic) vs ~60% (grep)
      - Added Module 22, 23, 24 cross-references to Related Modules
    6.2.0: |
      - Added Tier 0 (persistent domain knowledge) — accretion target layer (Module 21 integration)
      - Three-tier → four-tier model
      - Updated tier overview and core approach to reflect Tier 0
```

---

## Core Approach

Long sessions degrade routing accuracy because accumulated context competes with active task state for context window space. The fix is not summarization (which loses structure) but tiered memory with a compact index that preserves routing-critical information at all times. Cross-session knowledge continuity is handled by a persistent layer (Tier 0) that survives session boundaries.

**Primary function:** Maintain accurate mode routing and decision context across 20+ turn sessions without linear context growth, and preserve valuable knowledge across sessions via persistent domain storage.

**Key insight:** An always-loaded index of ~150 characters per entry provides sufficient signal for correct routing decisions. Detailed state only needs to load when that mode is active. Persistent knowledge only needs to load when relevant to the current query.

**Design principle:** Treat accumulated context as hints, not facts. Verify before acting on any recalled state.

---

## Four Tiers

### Tier 0: Persistent Domain Knowledge (Cross-Session — 6.2)

The persistent knowledge layer survives across sessions. It is the accretion target — where compiled knowledge lives so that queries "add up" over time. Managed by Module 21 (Knowledge Accretion).

```yaml
persistent_knowledge:
  location:
    claude_code: wiki/ directory on filesystem
    claude_code_projection: ".claude/rules/*.md — compiled projection of Tier 0 entries (7.3.0). Not a separate tier — same knowledge, substrate-optimized format. See cc Substrate Projections section."
    claude_project: Project knowledge files (manually updated by user from accretion candidates)
  scope: Cross-session — persists indefinitely until archived or superseded
  
  contents:
    - Compiled knowledge articles (patterns, diagnostics, frameworks, analyses)
    - Pattern catalogs from Synthesizer
    - Reusable diagnostic libraries from Debugger
    - Decision framework templates from Strategist
    - Configuration templates from Calibrator
    
  update_mechanism: Module 21 accretion system (auto-file in Claude Code, surface to user in Claude Projects)
  
  quality_gates:
    - Grounding score ≥ 0.6 (Module 15)
    - Permission tier appropriate (MEDIUM base, HIGH for customer-facing — Module 20)
    - Temporal metadata present (Module 17)
    - Novelty confirmed (not duplicate of existing entry)
    
  access_pattern:
    - Not always loaded (unlike Tier 1)
    - Loaded when relevant to current query
    - Searched during accretion checks (is this novel?)
    - Scanned during linter health checks (Critic variant)
    
  relationship_to_tier_1:
    - Tier 1 (routing index) may reference Tier 0 entries by path
    - Tier 0 entries do not reference Tier 1 (session-scoped state is transient)

  # NEW 7.35.0 — Role Agent Layer namespaces (M29)
  # Two new subdirectories under wiki/ are reserved exclusively for M29 Role Agent
  # infrastructure. All other M19 behavior (accretion, quality gates, cc projection
  # rules) is unchanged — these namespaces extend Tier 0 without modifying existing
  # contents or access patterns.

  tier_0_namespaces_m29:                 # NEW 7.35.0

    registry:
      path: "wiki/registry/"
      purpose: |
        Portfolio manifests — one YAML file per project. Each manifest describes
        the project's active role agents, their current assignments, budget envelope,
        and last-updated timestamp. Consumed by the Chief of Staff role (M29) for
        cross-project visibility and by individual role agents for self-identification.
      write_access:
        - role: chief_of_staff
          permission: read_write
          cross_project_read: true        # CoS may read ALL project manifests
      read_access:
        - role: all_other_roles
          permission: read_only
          scope: own_project_manifest_only  # A role agent may NOT read other projects' manifests
      manifest_schema:
        project_id: string
        active_roles: array<{role_id: string, assigned_to: string, since: ISO8601}>
        budget_envelope: object           # project-specific; schema defined in M29
        last_updated: ISO8601
      location_convention: "wiki/registry/{project_id}.yaml"

    ledger:
      path: "wiki/operations/role-ledger/"
      purpose: |
        Append-only event log for Role Agent Layer operations (M29). Records every
        significant role-agent action so audit, replay, and escalation tracing are
        possible without relying on session history. Mirrors the routing_decision_log
        conventions (same schema discipline, same retention model).
      event_types:
        - decision_made
        - artifact_shipped
        - blocker_raised
        - budget_warning
        - escalation
        - digest_published
        - registry_updated
      event_schema:
        timestamp: ISO8601
        role_id: string                   # unqualified role id (e.g., "cos", "finance")
        project_id: string
        event_type: string                # one of the event_types above
        payload_ref: string               # path or id of the artifact / decision / note
      write_access:
        - role: any_role_agent
          permission: append_only         # no deletion, no in-place edits
      read_access:
        - role: all
          permission: read_only
      retention:
        active_log: "wiki/operations/role-ledger/current.jsonl"
        monthly_archive: "wiki/operations/role-ledger/{YYYY-MM}.md"
        policy: permanent                 # no rolling eviction; matches routing_decision_log archive policy
      invariant: "Events are append-only. Existing entries MUST NOT be modified or deleted."
```

### Tier 1: Routing Index (Always Loaded)

The routing index stays in every prompt. It is the orchestrator's working memory — compact enough to never cause context pressure, detailed enough to route correctly.

```yaml
routing_index:
  location: Always in context (static zone of prompt)
  size_budget: ~150 characters per entry, max 30 entries (~4,500 chars total)
  
  entry_format: "[mode] [action] [outcome] [decision_type] [open/closed]"
  
  contents:
    - Modes engaged this session (with sequence)
    - Decisions made (with type classification and reversibility)
    - Active task state (objective, current step, blockers)
    - Artifacts produced (id, type, status)
    - User expertise level and stated goals
    - Open questions or deferred items
    
  example:
    ```
    SESSION INDEX (turn 14)
    user: advanced | goal: build ODS profiling pipeline
    task: ODS Module 03 spec | step: Builder active | blocker: none
    [1] Strategist: chose event-driven over polling (evaluative, reversible) ✓
    [2] Builder: Module 01 spec complete (draft, grounding 0.8) ✓
    [3] Critic: Module 01 reviewed — 2 high findings, revised ✓
    [4] Builder: Module 02 spec complete (draft, grounding 0.7) ✓
    [5] Builder: Module 03 in progress...
    open: COS bridging approach undecided (predictive, deferred to Module 07)
    ```
    
  update_rules:
    - Update after every mode completion or decision
    - Closed items compressed to single line
    - Open items retain full context
    - When entries exceed 30: consolidate oldest closed items into summary line
```

### Routing Index Schema Contract (6.6.1)

Field-level contract for all modules that read or write the routing index. Bump `schema_version` when any required field is added, renamed, or removed.

```yaml
routing_index_schema:
  schema_version: "1.0"

  required_fields:
    session_header:
      format: "SESSION INDEX (turn N)"
      fields:
        - name: user_expertise
          key: "user"
          type: string  # beginner | intermediate | advanced
          written_by: [orchestrator]
          read_by: [all modes]
        - name: primary_goal
          key: "goal"
          type: string
          written_by: [orchestrator, navigator]
          read_by: [all modes]
        - name: active_task
          key: "task"
          type: string
          written_by: [orchestrator, active mode]
          read_by: [all modes]
        - name: current_step
          key: "step"
          type: string
          written_by: [active mode]
          read_by: [orchestrator]
        - name: blocker
          key: "blocker"
          type: string | "none"
          written_by: [active mode]
          read_by: [orchestrator, navigator]

    entry_fields:
      format: "[N] [mode]: [action] ([decision_type], [reversible?]) [status]"
      fields:
        - name: sequence_number
          type: integer
          written_by: [orchestrator]
          read_by: [all modes]
        - name: mode
          type: string
          written_by: [orchestrator]
          read_by: [all modes]
        - name: action
          type: string  # free text, past tense
          written_by: [completing mode]
          read_by: [all modes]
        - name: decision_type
          type: string  # reckoning | evaluative | predictive | novel
          written_by: [completing mode]
          read_by: [orchestrator, strategist, calibrator]
        - name: reversible
          type: boolean
          written_by: [completing mode]
          read_by: [orchestrator, strategist]
        - name: status
          type: string  # ✓ | ... | ✗
          written_by: [orchestrator]
          read_by: [all modes]

    open_items:
      format: "open: [description] ([decision_type], [resolution_target])"
      written_by: [any mode that defers a decision]
      read_by: [orchestrator, navigator]

  optional_fields:
    - name: artifact_reference
      description: ID + type + grounding_score for artifacts produced this session
      written_by: [builder, expert, synthesizer, calibrator]
      read_by: [critic, strategist]

  drift_detection:
    rule: |
      If a mode reads a field that is absent from the routing index, log the gap
      to Tier 2 state and surface it at session end rather than silently defaulting.
      Field absence is a schema drift signal, not a missing data signal.
    version_check: |
      When routing index schema_version does not match a module's expected version,
      flag SCHEMA_DRIFT in Tier 2 state. Continue with best-effort field mapping
      and surface drift at session end.
```

### Cross-Session Audit Logs (7.2 / 7.5)

Three cross-session audit logs live here. All follow the same shape: schema-versioned, keyed by context, retained based on operational need, written deterministically by substrate stages (not LLM judgment). Adding a log to this section does not introduce a new tier -- all logs are cross-session operational state, conceptually adjacent to Tier 0 (knowledge) but distinct from it.

**routing_decision_log** (7.2): Audit trail of routing decisions. Data source for Module 16 metric #10. State and audit trail are kept as separate concerns: state answers "what is the current task?"; the log answers "which mode was selected, by which predicate, was it re-routed?". Resolves ERA F4.

**attempt_ledger** (7.5): Cross-iteration hypothesis log for KF-LOOP instances. Satisfies I2 (cross-iteration memory). Written by the observe stage; read by the recall stage. Partitioned by loop_id. See Module 26 (KF-LOOP Substrate) for stage definitions.

**grader_verdict_ledger** (7.6): Signed verdicts of the Completion Gate (Module 30). Written by the kf-grade runner on the grader host, never by the worker and never by an LLM. Partitioned by task_id; retained permanently because a verdict is the completion condition for its task and is re-verified later by `kf-grade verify`.

---

#### routing_decision_log

```yaml
routing_decision_log:
  schema_version: "1.2"                 # NEW 7.7.0 — added decision_type_structural_signals

  trigger: "On every mode activation by orchestrator (including variant selection)"

  log_entry:
    fields:
      - name: timestamp
        type: ISO8601
        required: true

      - name: turn_number
        type: integer
        required: true

      - name: request_text
        type: string
        required: true
        max_length: 200                    # Truncate; operational data, not user data

      - name: candidate_modes
        type: array<{mode_id: string, variant_id: string | null, confidence: float}>
        required: true
        min_length: 1

      - name: selected_mode
        type: string
        required: true

      - name: selected_variant
        type: string | null
        required: true                     # null if mode has no variants
        # 7.2.1: Stored UNQUALIFIED to match variants[].id in Modules 05/07
        # (e.g., "regular", "era", "linter" — not "expert.era" or "critic.linter").
        # Qualified form '<selected_mode>.<selected_variant>' is the canonical join
        # key for per-variant aggregation (Module 16 metric #10 per_variant tracking).
        # Consumers MUST compose the qualified ID at read time, not at write time.

      - name: selected_role               # NEW 7.35.0
        type: string | null
        required: false                    # omitted on bare mode invocations
        # Present only when the orchestrator activated a Role Agent (M29).
        # Stored UNQUALIFIED — the role's short id (e.g., "cos", "finance"),
        # NOT the full registry id (e.g., "role-cos-001").
        # Same read-time composition rule as selected_variant: consumers that need
        # the qualified id ("role-cos-001") compose it at read time from the role
        # registry; this field stores the unqualified form only.
        # null when no role was invoked (bare mode invocation).

      - name: trigger_phrase_matched
        type: string
        required: true

      - name: predicate_used
        type: string | null                # references trigger_disambiguator.predicate.type (Module 04)
        required: false

      - name: re_routed
        type: boolean
        required: true
        default: false

      - name: re_route_reason
        type: string | null
        required: false                    # required when re_routed = true
        validation:
          rule: "If re_routed is true, re_route_reason must be non-null"

      - name: decision_type_structural_signals    # NEW 7.7.0 (v1.2) — G21-7 gate hardening
        type: object | null
        required: false                    # null when decision_type was not classified this turn
        schema:
          reckoning_candidate:
            type: boolean
            derivation: |
              true when ALL of:
                (1) response_length < 80 tokens
                (2) output contains no enumerated alternatives, trade-offs, or evaluation criteria
              Style-invariant check. NOT hedge-token based (avoids LLM self-report dependency).
          novel_candidate:
            type: boolean
            derivation: |
              true when BOTH of:
                (1) no cited precedent in the output
                (2) primary concept label absent from wiki index
                    (MemPalace semantic search; grep fallback pre-M22-Phase-2)
        advisory_note: |
          Signals are structural (observable session artifacts), NOT authoritative.
          They inform but do not override LLM decision_type classification.
          Consumer modules (M21 accretion gate, M20 risk tier) MAY use these signals
          as a structural floor check — e.g., if novel_candidate=false and
          decision_type=novel, surface a FLAG_UNCERTAINTY before auto-accreting.
        gate_hardening_class: partial  # structural floor, not deterministic cap

  retention:
    rolling_window:
      size: 1000 entries
      eviction: oldest first

    permanent_archive:
      condition: "re_routed = true"
      destination: "wiki/operations/routing-log/{YYYY-MM}.md"
      rationale: "Re-routing events are training data for trigger_disambiguator refinement"

  re_routing_triggers:
    # Canonical events that cause an orchestrator writer to set re_routed = true.
    # Added in 7.2.1 to close audit finding F3 — definition previously lived only
    # in project agent instructions prose. Module 19 is the schema owner and must
    # enumerate the set so downstream consumers (Module 16 metric #10, linter)
    # can validate re_routed entries without cross-reading the orchestrator.
    canonical_set:
      - id: navigator_activation_after_initial_routing
        description: |
          Orchestrator initially routed to mode X, then activated Navigator to
          disambiguate. The Navigator-issued routing decision is the re_routed entry;
          re_route_reason should reference the disambiguation question.
        writer: Module 00 (project agent instructions / orchestrator)
        re_route_reason_format: "navigator_disambiguated: <question>"

      - id: user_explicit_redirect
        description: |
          User message explicitly redirects from the currently-active mode
          ("no, use Debugger instead" / "actually I want a Critic review").
          Next mode activation is the re_routed entry.
        writer: Module 00 (project agent instructions / orchestrator)
        re_route_reason_format: "user_redirect: <user_quote_truncated_80_chars>"

      - id: critic_adversarial_wrong_mode_finding
        description: |
          Critic adversarial pass surfaces a finding at Sev 2+ whose category is
          "wrong mode for this task" or "wrong variant for this task". Next mode
          activation (re-execution under corrected routing) is the re_routed entry.
        writer: Module 00 (orchestrator), triggered by Module 07 (Critic adversarial)
        re_route_reason_format: "critic_adversarial_finding: <finding_id>"
        severity_threshold: 2

      - id: downstream_step_premise_invalidation                       # NEW 7.4.0
        description: |
          A downstream chain step returns response.upstream_invalidation at Sev2 or Sev3
          (per Module 04 handoff_contract response_schema upstream_invalidation signal).
          The orchestrator halts forward chain execution and re-enters at the step identified
          by upstream_invalidation.invalidated_step_id. The re-entry activation is the
          re_routed entry in the log.
        writer: Module 00 (orchestrator), triggered by Module 04 upstream_invalidation field
        re_route_reason_format: "upstream_invalidation: invalidated_step_id=<id> evidence_ref=<ref>"
        severity_threshold: 2                                          # Sev1 = log only, no re-route

    non_triggers:
      # Events that look like re-routing but are NOT re_routed = true
      - id: chain_progression
        description: "Normal mode-to-mode handoff in a planned chain (e.g., Builder → Critic auto-verify). Each activation gets its own log entry with re_routed = false."
      - id: variant_selection_within_mode
        description: "Choosing critic.linter vs critic.audit at routing time is a routing decision, not a re-route. Logged with re_routed = false."
      - id: critic_revision_loop
        description: "Critic ↔ Builder convergence loop (Module 07 loop_exit_protocol). Loop iterations are not re-routes; the final exit is."

    consumer: Module 16 metric #10 (mode_selection_accuracy) — re_routing rate is the primary measurement
    refinement_target: Module 04 trigger_disambiguator — re_routed entries are training data for predicate tightening

  aggregation_persistence:
    purpose: |
      Beyond the rolling 1000-entry log, persist aggregate metric values for
      historical calibration. Module 16 metric #10 reads aggregates here when
      raw log entries have rolled out of the window.
    location: tier_2_metric_aggregates
    schema:
      window_id: ISO8601 (week start)
      total_routing_events: integer
      re_routed_events: integer
      per_mode_accuracy: object<mode_id, float>
      per_variant_accuracy: object<{mode_id, variant_id}, float>
    retention: permanent (until manual archive)

  privacy:
    request_text:
      retention: 200 chars truncated
      pii_filtering: not applied — operational scope
      access: orchestrator + linter (Critic linter variant) only

  drift_detection:
    schema_version_check:
      rule: |
        When a module reads routing_decision_log entries with schema_version != 1.2,  # NEW 7.7.0 (was 1.1)
        flag SCHEMA_DRIFT in Tier 2 state and surface at session end. Continue with
        best-effort field mapping.

  consumed_by:
    - Module 16 metric #10 (mode_selection_accuracy) -- primary measurement
    - Critic linter variant -- re-routing pattern analysis during health checks
    - Orchestrator -- session-end metric calculation
```

---

#### attempt_ledger (NEW 7.5)

Cross-iteration hypothesis log for KF-LOOP instances (Module 26). Satisfies I2: every loop iteration records what was tried and what outcome resulted, so future iterations can exclude specific hypotheses already shown to fail. Partitioned by `loop_id` -- each distinct loop instance writes to its own partition and reads only its own partition.

```yaml
attempt_ledger:
  schema_version: "1.0"
  driver: "knowledgeforge-core-31l / Module 26 KF-LOOP Substrate"

  write_trigger: "observe stage of any KF-LOOP instance, on completion of act stage"
  read_trigger: "recall stage of any KF-LOOP instance, before reason stage fires"

  partitioning:
    key: loop_id
    note: "Each loop instance reads and writes only its own partition. No cross-loop reads."

  log_entry:
    fields:
      - name: loop_id
        type: string
        required: true
        description: "Identifies the KF-LOOP instance. Partitions the ledger."
        example: "kf-loop-mode-calibration"

      - name: iteration_number
        type: integer
        required: true
        description: "Monotonically increasing within loop_id partition. Assigned by observe stage."

      - name: timestamp
        type: ISO8601
        required: true

      - name: stratify_axis
        type: string
        required: true
        description: "The failure_axis_key used in the stratify stage for this iteration."

      - name: stratify_stratum
        type: string
        required: true
        description: "The dominant stratum value selected. The one axis value the reason stage received evidence for."

      - name: root_cause_title
        type: string
        required: true
        description: >
          High-level root cause class identified by the reason stage.
          NOT the exclusion target -- loops may return to the same class.
        example: "routing-variant-confusion"

      - name: hypothesis_summary
        type: string
        required: true
        description: >
          Specific implementation hypothesis tried. This IS the exclusion target.
          Future iterations in the same loop_id partition MUST NOT repeat this
          exact hypothesis_summary. Recommend short predicate-form description
          (< 20 words, verb-object structure) to reduce phrasing collisions.
        example: "Tighten adversarial predicate to require chain_position >= 2"

      - name: action_taken
        type: string
        required: true
        description: "The one-variable change applied in the act stage."

      - name: outcome_label
        type: string
        required: true
        enum: [succeeded, failed, partial, inconclusive]
        description: "Gate result for this iteration, as emitted by the gate stage."

      - name: metric_delta
        type: float
        required: false
        description: "Change in the loop primary metric vs. prior iteration. Positive = improvement."

      - name: stratify_note
        type: string
        required: false
        description: "Populated on degenerate stratification (all rows share same axis value) or anomalies."

  exclusion_injection:
    description: >
      During the recall stage, the substrate reads all attempt_ledger entries
      for the current loop_id WHERE outcome_label IN (failed, partial) and injects
      them into the reason stage context as an exclusion constraint.
    constraint_text: >
      Exclusion targets hypothesis_summary (specific implementation tried),
      NOT root_cause_title (general class). A loop MAY return to the same
      root cause class; it MUST NOT try the same specific hypothesis twice.

  retention:
    policy: permanent per loop_id partition
    rationale: >
      The exclusion constraint requires all-time history within a loop_id.
      Rolling eviction would allow excluded hypotheses to re-enter scope.
      Permanent retention is the minimal correct policy.
    archive_path: "wiki/operations/loop-ledger/{loop_id}/{YYYY}.md"
    archive_trigger: "Loop exits via PROMOTE or is manually paused for > 90 days"

  drift_detection:
    schema_version_check:
      rule: >
        When a module reads attempt_ledger entries with schema_version != 1.0,
        flag SCHEMA_DRIFT in Tier 2 state and surface at session end.
        Continue with best-effort field mapping.

  consumed_by:
    - Module 26 recall stage -- injects exclusion constraint before reason stage
    - Module 26 monitor stage -- reads last plateau_window entries for plateau detection
    - Module 26 observe stage -- writes entry after act stage completes

  reference_instance:
    loop_id: "kf-loop-mode-calibration"
    adoption: >
      The existing routing_decision_log serves as the de facto attempt_ledger for
      this loop. re_route_reason maps to hypothesis_summary; re_routed=true entries
      map to attempt_ledger entries. To formally adopt: add loop_id and outcome_label
      as optional fields to routing_decision_log entries written during calibration
      iterations (non-breaking; optional fields).
```

#### grader_verdict_ledger (NEW 7.6)

```yaml
grader_verdict_ledger:
  schema_version: "1.0"
  location:
    authoritative: "Grader host: $KF_GRADER_HOME/verdicts/<task_id>/attempt-<n>.json (ed25519-signed)"
    copy: "Orchestra artifact once that integration exists; informational only. Verification always uses the signature, never the copy."
  partition_key: task_id
  retention: "Permanent per task_id. Eviction would let a completed task lose its proof, and the attempt cap counts graded attempts from this ledger."
  fields: "By reference: tools/kf-grader/schemas/verdict.schema.json (task id, attempt, UTC timestamp, repo, base/head SHA, spec sha256, grader version and lock hash, mode, every Stage 1 check with its literal output capped at 4 KB, tamper result, probe results, Stage 2 scores and evidence, verdict, reason codes, content_sha256, signature)"
  written_by: "kf-grade runner (deterministic). The worker has no write path to the grader host."
  integrity: "ed25519 over the canonical JSON of every field except content_sha256 and signature; private key only on the grader host; files that fail verification are ignored by attempt counting and by verify."
  consumed_by:
    - "kf-grade verify (hard completion gate)"
    - "Module 16 metrics 11-13 via ledger/metrics.jsonl on the grader host"
    - "Weekly digest and spot-check selection (grader host selects, never the worker)"
  separation: "Not part of any worker's Tier 2 state and not readable as evidence by the worker. The worker-facing view is a redacted projection (no scores, probe catalog or Stage 2 prompt)."
  schema_evolution: "A reader that meets schema_version != 1.0 treats the verdict as unverifiable (fail closed), never as PASS."
```

### Tier 2: Mode-Specific State (Loaded On Demand)

Detailed working state for the currently active mode. Only one mode's state is loaded at a time. Swapped on mode transitions.

```yaml
mode_state:
  location: Dynamic zone of prompt — loaded when mode activates, unloaded when mode completes
  size_budget: No hard limit, but subject to context utilization monitoring (Module 14)
  
  contents_by_mode:
    builder:
      - In-progress specification sections
      - Design decisions pending
      - Integration points identified
      - Pattern being applied (if any)
      
    critic:
      - Artifact under review
      - Findings accumulated so far
      - Severity assessments with confidence
      - Adversarial hypotheses being tested
      
    debugger:
      - Hypothesis tree (active, eliminated, untested)
      - Evidence collected
      - Diagnostic path so far
      - Elimination reasoning
      
    strategist:
      - Options under evaluation
      - Trade-off matrix in progress
      - Criteria and weights
      - Stakeholder considerations
      
    synthesizer:
      - Examples being analyzed
      - Patterns extracted so far
      - Anti-patterns identified
      - Applicability boundaries
      
    expert:
      - First-order findings
      - Adversarial depth state (which checks completed)
      - Compound failure combinations tested
      - Assumption inversions documented
      
    calibrator:
      - Complexity assessment result
      - Interview responses collected
      - Stack decisions made
      - Compliance requirements identified

  # Metric aggregates persistence — NEW 7.2 (extends Tier 2)
  # Survives rolling-window eviction of routing_decision_log entries.
  # Source data for Module 16 metric #10 calibration over weekly windows.
  tier_2_metric_aggregates:
    purpose: |
      Per-week aggregate of routing-decision metrics, persisted beyond the
      1000-entry rolling window of routing_decision_log. Module 16 metric #10
      reads from here when raw log entries have rolled out.
    schema:
      window_id: ISO8601                   # Week start, UTC Monday
      total_routing_events: integer
      re_routed_events: integer
      per_mode_accuracy: object<mode_id, float>
      per_variant_accuracy: object<{mode_id, variant_id}, float>
      adversarial_sample_failure_rate: float | null   # Filled weekly per Module 16
      calibration_drift_flag: boolean
    retention: permanent (until manual archive)
    write_trigger: weekly aggregation pass at end of each UTC week
    writer: orchestrator (Module 00)
    consumed_by: [Module 16 metric #10 calibration, Critic linter variant]
      
  swap_protocol:
    on_mode_entry:
      1. Save current mode state to Tier 2 storage
      2. Load new mode's state (if resuming) or initialize fresh
      3. Update routing index with mode transition
    on_mode_exit:
      1. Capture mode output and key decisions
      2. Update routing index with results
      3. Mode state persists in Tier 2 for potential re-entry
```

### Tier 3: Verbatim History (Semantic Retrieval via MemPalace)

Full verbatim conversation turns stored with importance metadata. Accessed via semantic vector search; Phase 1 applies wing/room scope filter via `mempalace_search(query, wing?, room?, limit?)`; domain/topic/date_range/importance_min post-filter is Phase 2 (deferred). Not grep. Importance-weighted exponential decay governs effective availability over time. See Module 24 for full implementation spec.

```yaml
conversation_history:
  location: MemPalace sidecar (github.com/Drlordbasil/MemPalace) — persists across sessions
  access_pattern: "Semantic vector search; Phase 1 — wing/room scope via mempalace_search(query, wing?, room?, limit?); Phase 2 (deferred) — domain/topic/date_range/importance_min client-side post-filter"
  fallback: Grep-searchable when MemPalace is unavailable — log fallback; expect reduced recall
  
  recall_benchmarks:
    verbatim_semantic: "96.6% R@5 — target operating mode"
    presummarized_semantic: "84.2% R@5 — 12.4-point permanent loss from pre-compression"
    verbatim_grep: "~55–65% R@5 — phrasing-dependent fallback"
    
  when_to_search:
    - Routing index references a decision but detail is needed
    - User asks "why did we decide X" and index entry is insufficient
    - Mode state references prior output that was compressed
    - Cross-session pattern detection requires prior examples
    
  search_protocol:
    1. Extract domain/topic/tag signals and date range from current query
    2. Scope filter: mempalace_search(query, wing=<project_wing>, room=<topic_room>, limit=20) — Phase 1 only; no domain/topic/date_range/importance_min params exist at Phase 1
    3. Semantic re-rank filtered candidates
    4. Apply importance-weighted decay adjustment
    5. Return top-K verbatim turns; verify before using
    
  storage_principle: "Store verbatim. Compress at delivery if requested. Never compress before storage."
    
  never_do:
    - Re-read full conversation history wholesale
    - Summarize before storing (permanent 12.4-point recall loss)
    - Use history fragments without verification against current state
```

---

### cc Substrate Projections (Claude Code — 7.3.0)

The four-tier model is substrate-agnostic. When running as Claude Code with filesystem access, two additional on-disk artifacts participate in session memory without introducing new tiers.

#### .claude/rules/ — Tier 0 Compiled Projection

`.claude/rules/*.md` files are compiled outputs of Tier 0 wiki entries — **not a fifth tier**. A wiki entry that has been compiled to a rules file exists in both places simultaneously: the wiki entry is the authoritative Tier 0 record; the rules file is a substrate-optimized projection of the same knowledge, auto-loaded by the Claude Code harness.

The projection pathway is governed by `activation_profile.trigger` (Module 21 § Accretion Candidate Metadata):

| trigger value | Compiled to | Loading behavior |
|---|---|---|
| `invariant` | `.claude/rules/*.md` (unscoped) | Loaded every session |
| `path_bound` | `.claude/rules/kf-runtime/*.md` with `paths:` frontmatter | Auto-loaded when matching files are in context |
| `task_bound` | `.claude/skills/*.md` | Loaded on demand when mode or skill is invoked |

**Write-time invariant:** A wiki entry and its compiled rules file must stay in sync. If the wiki entry is updated without recompiling, the rules file is a stale projection. Manual edits to compiled rules files are overwritten on the next `kf-compile.py` run. The compiler is the canonical source; the rules file is the artifact.

#### auto-memory — Below-Tier-1 Scratch

`~/.claude/projects/<proj>/memory/MEMORY.md` is Claude Code's native auto-memory. It is **not a KF-managed tier** — it is a flat scratch file that the Claude Code harness maintains independently. Its lifecycle is:
- Written by: Claude Code harness (not KF modes or Module 21)
- Scope: Session-scoped scratch, may persist across sessions but is not content-addressed or decay-managed
- Position in stack: sits conceptually below Tier 1, orthogonal to the KF tier model

```yaml
# Full stack for Claude Code sessions
tier_stack:
  tier_0:
    location: "wiki/"
    scope: cross-session persistent
    managed_by: Module 21 accretion system
  tier_1:
    location: always in context
    scope: session routing index
    managed_by: orchestrator
  tier_2:
    location: mode state files, on demand
    scope: active mode working state
    managed_by: active mode
  tier_3:
    location: MemPalace sidecar
    scope: verbatim history, semantic retrieval
    managed_by: Module 24 / MemPalace
  auto_memory:
    location: "~/.claude/projects/<proj>/memory/MEMORY.md"
    scope: session scratch (flat, harness-managed)
    managed_by: Claude Code harness — NOT KF
    note: |
      Do not accrete to auto-memory — accretion targets Tier 0 (wiki/).
      Do not treat auto-memory as a source of truth — verify against
      routing index and current tool state.
```

---

## Skeptical Verification Rule

Before acting on any information from the routing index or recalled state, verify it still holds.

```yaml
skeptical_verification:
  principle: "Accumulated context is a hint, not a fact."
  
  verification_triggers:
    - About to make a decision based on a prior turn's conclusion
    - About to reference an artifact that may have been revised
    - Index entry is more than 10 turns old
    - Mode state was loaded from a previous session segment
    
  verification_actions:
    - Check: Does the current request contradict the stored state?
    - Check: Has the user corrected or updated this information?
    - Check: Is the stored decision still relevant to the current task?
    - If any check fails: flag the discrepancy and resolve before proceeding
    
  example:
    index_says: "Strategist: chose PostgreSQL (reckoning, locked)"
    user_now_says: "Actually, we're going with SQLite for the prototype"
    action: Update index, flag downstream decisions that assumed PostgreSQL, surface affected artifacts
```

---

## Consolidation Cycle

When context pressure builds or a natural breakpoint occurs, consolidate rather than summarize.

```yaml
consolidation:
  triggers:
    - Context utilization exceeds 75% (Module 14 alert threshold)
    - Mode chain completes (natural breakpoint)
    - 10+ turns since last consolidation
    - User explicitly requests session checkpoint
    
  phases:
    orient:
      action: Scan routing index for staleness markers
      output: List of entries that need attention (old, potentially outdated, superseded)
      
    gather:
      action: Identify completed items, closed decisions, and finalized artifacts
      output: Set of items eligible for compression
      
    consolidate:
      action: |
        - Merge related closed items into single summary entries
        - Convert verbose decision records into index-format entries
        - Flag contradictions between historical entries and current state
        - Promote key learnings to index (things that affect future routing)
      output: Updated routing index with reduced entry count
      
    prune:
      action: |
        - Remove entries for completed subtasks with no forward reference
        - Archive mode-specific state for completed modes
        - Cap total index at 30 entries
      output: Pruned index within size budget
      
  output_format: diff
  rule: Show what changed and why. Never silently rewrite the index.
  
  example_diff:
    ```
    CONSOLIDATION (turn 22 → turn 22)
    MERGED: [2,3,4] → "Modules 01-02 built and reviewed (approved, grounding 0.8+)"
    PRUNED: [1] Strategic context assessment (complete, no forward refs)
    KEPT: [5] Builder Module 03 in progress
    KEPT: open item — COS bridging undecided
    NET: 6 entries → 3 entries
    ```
```

---

## Context Pressure Response

When the Metacognitive Monitor (Module 14) signals context pressure, use the consolidation cycle rather than generic summarization.

```yaml
context_pressure_response:
  at_75_percent:
    action: Run consolidation cycle (orient + gather + consolidate + prune)
    target: Reduce index to essential entries, archive completed mode state
    
  at_80_percent:
    action: Aggressive consolidation — compress all closed items to single-line entries
    additionally: Unload inactive mode state from Tier 2
    
  at_85_percent:
    action: Emergency compression — retain only current mode state + routing index
    warning: "Context compressed. Decisions from turns 1-N are in index form only. Ask me to verify any specific detail before relying on it."
    
  never_do:
    - Summarize conversation as a narrative paragraph (loses structure)
    - Discard the routing index (loses routing accuracy)
    - Silently compress without flagging what was lost
```

---

## Integration Points

### With Orchestrator (Agent Instructions)

The routing index lives in the orchestrator's static prompt zone. Every routing decision reads the index first.

```yaml
orchestrator_integration:
  - Routing index is part of the static prompt zone
  - Mode selection reads index to understand session history
  - Decision classification checks index for prior decisions on same topic
  - Mode chaining reads index to determine what has already been done
```

### With Metacognitive Monitor (14_Metacognitive_Monitor)

Monitor triggers consolidation and provides context utilization data.

```yaml
monitor_integration:
  - Monitor's context_overflow thresholds trigger consolidation phases
  - Monitor tracks whether consolidation actually reduced context pressure
  - If consolidation fails to reduce pressure → ESCALATE (hand off to fresh agent)
  - Skeptical verification integrates with monitor's confidence tracking
```

### With Coordination Patterns (03_Coordination_Patterns)

Mode chains use the routing index to maintain handoff context across transitions.

```yaml
coordination_integration:
  - Handoff protocol reads from routing index for session state
  - Mode transitions update the index before swapping Tier 2 state
  - Dependency graph state persists in index, not in individual mode state
```

### With Temporal Knowledge (17_Temporal_Knowledge)

The routing index acts as a lightweight temporal record of the session.

```yaml
temporal_integration:
  - Index entries carry implicit temporal ordering (entry number = sequence)
  - Consolidation preserves temporal relationships (supersedes, extends)
  - History search (Tier 3) uses temporal knowledge query patterns
```

### With Operational Bounds (16_Operational_Bounds)

Consolidation efficiency is an operational metric.

```yaml
bounds_integration:
  - Track consolidation frequency (too frequent = tasks too large or context too small)
  - Track post-consolidation context utilization (should drop meaningfully)
  - Track routing accuracy pre/post consolidation (should not degrade)
```

---

## Constraints

- Routing index must never exceed the size budget (~4,500 chars). If it does, consolidation is mandatory.
- Only one mode's Tier 2 state is loaded at a time. Loading a second mode's state requires saving the first.
- Tier 3 (history) is never loaded in bulk. Only targeted search for specific identifiers.
- Skeptical verification adds minimal overhead during normal operation but is mandatory before acting on stale data.
- Consolidation produces a diff, not a rewrite. Silent changes to the index are forbidden.
- The index format is terse by design. Readability matters less than density and routing accuracy.

---

## Success Criteria

- After 20+ turns, the orchestrator routes correctly using only the routing index (no re-reading early turns)
- Context utilization plateaus rather than growing linearly with conversation length
- Consolidation reduces context pressure by at least 20% when triggered
- Skeptical verification catches at least one stale-state error per 50-turn session
- Mode transitions complete without losing decision history
- Emergency compression (85%) preserves enough state to continue or hand off gracefully

---

## Attribution

| Element | Source |
|---------|--------|
| Three-tier memory pattern | Claude Code source architecture (MEMORY.md + topic files + transcripts) |
| Skeptical verification rule | Claude Code "treat memory as hint, not fact" pattern |
| Consolidation cycle (Orient → Gather → Consolidate → Prune) | Claude Code autoDream system, adapted for session-scoped use |
| Size budgets (~150 chars/entry, 30 entry cap) | Claude Code MEMORY.md constraints, adapted |
| Diff-based consolidation output | Our design |
| Context pressure integration | Our design (bridges to Module 14) |

---

## Related Modules

- `Agent Instructions (orchestrator)` — Routing index lives in static prompt zone
- `03_Coordination_Patterns.md` — Mode chains use index for handoff context
- `04_Specification_Templates.md` — Context object template extended with memory tier references
- `14_Metacognitive_Monitor.md` — Context pressure triggers consolidation
- `16_Operational_Bounds.md` — Consolidation efficiency as operational metric
- `17_Temporal_Knowledge.md` — Index provides session-scoped temporal record
- `20_Permission_Model.md` — (6.1) Index updates are LOW-risk; consolidation is MEDIUM-risk (modifies session state, requires logging)
- `21_Knowledge_Accretion.md` — (6.2) Tier 0 persistent domain knowledge; accretion system writes to this layer; (7.5.0) falsified DECISIONs from M27 accrete to Tier 0 as anti-knowledge entries
- `31_Research_Loop_Protocol.md` — (7.5.0) Multi-session loop uses Tier 0 for accreted findings and Tier 3 for session history
- `27_Project_Continuity_Layer.md` — (7.5.0) PreCompact hook writes raw transcript turns to SQLite (project-local Tier 3 complement); SessionStart injects top-N decisions with full rationale after compaction
- `22_Semantic_Wiki_Search.md` — (6.5) Tier 0 retrieval implementation; metadata-gated semantic search over wiki/
- `23_Taxonomy_Enforcement.md` — (6.5) Controlled vocabulary shared across Tier 0 and Tier 3 entries
- `24_Verbatim_History_Mining.md` — (6.5) Tier 3 retrieval implementation; MemPalace sidecar + semantic search

## CC Doc

# Module 19: Memory Architecture — Execution Protocol
**Apply when:** [KF-ROUTE] load list includes M19, or session has extended beyond 10 turns or context pressure builds

Maintain routing accuracy across long sessions using a four-tier memory model. Treat accumulated context as hints, not facts.

## Four-Tier Model

**Tier 0 — Persistent Domain Knowledge (Cross-Session)**
Location: `wiki/` directory. Contents: compiled knowledge articles, pattern catalogs, diagnostic libraries, decision frameworks. Not always loaded — loaded when relevant. Searched during accretion checks and linter runs.

**cc substrate projection:** `.claude/rules/` files are compiled projections of Tier 0 entries — not a separate tier. `trigger: invariant` → unscoped rule (every session); `trigger: path_bound` → path-gated rule (matching files only); `trigger: task_bound` → skill (on demand). Auto-memory (`~/.claude/projects/<proj>/memory/`) is harness-managed scratch below Tier 1 — do not accrete to it.

**Tier 1 — Routing Index (Always Loaded)**
Orchestrator's working memory. Budget: ~150 chars per entry, max 30 entries (~4,500 chars total).

Format:
```
SESSION INDEX (turn N)
user: [expertise_level] | goal: [primary_goal]
task: [current_task] | step: [current_step] | blocker: [if_any]
[1] [mode]: [action] ([decision_type], [reversible?]) [status]
open: [unresolved items]
```

Update after every mode completion or decision. Closed items compressed to single line. When entries exceed 30: consolidate oldest closed items into summary.

**Tier 2 — Mode-Specific State (Loaded On Demand)**
Detailed working state for currently active mode only. One mode's state at a time. On mode exit: capture output and key decisions, update routing index.

**Tier 3 — Verbatim History (Semantic Retrieval via MemPalace)**
Full verbatim conversation turns with importance metadata. Phase 1: wing/room scope filter via `mempalace_search(query, wing?, room?, limit?)`; no domain/topic/date_range/importance_min params at Phase 1. Phase 2 (deferred): client-side post-filter on those fields. Store verbatim, retrieve semantically. 96.6% R@5 with verbatim + semantic; 84.2% with pre-summarized (12.4-point permanent loss). Never compress before storage.

## Skeptical Verification Rule

Before acting on recalled state: (1) Does current request contradict stored state? (2) Has user corrected this? (3) Is the stored decision still relevant? If any check fails → flag and resolve before proceeding.

## Consolidation Cycle

Trigger when: context > 75%, mode chain completes, or 10+ turns since last consolidation.

Four phases: Orient (scan for stale entries) → Gather (identify closed decisions) → Consolidate (merge closed items, flag contradictions) → Prune (cap at 30 entries).

Rule: Output a diff showing what changed and why. Silent index rewrites are forbidden.

## Context Pressure Response

```
75%: Run consolidation cycle
80%: Aggressive consolidation — compress all closed items to single-line
85%: Emergency compression — retain only current mode state + routing index
     Warn: "Context compressed. Decisions from turns 1-N are in index form only."
```
