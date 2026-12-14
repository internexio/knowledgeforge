# Operational Bounds

## Module Metadata

```yaml
module:
  title: Operational Bounds
  version: 7.6.0
  purpose: Maintain key agent operational metrics within defined ranges and trigger corrective behavior when metrics drift
  topics: [operational-safety, metric-monitoring, bounds-checking, corrective-action, chronic-drift, cache-efficiency, circuit-breakers, mode-selection-accuracy, role-accuracy, role-budget]
  contexts: [agent-operations, quality-assurance, cost-management, reliability, routing-correctness, role-agent-layer]
  difficulty: advanced
  related: [00_Orchestrator, 03_Coordination_Patterns, 04_Specification_Templates, 05_Expert_Agent_Example, 07_Critic_Agent, 10_Strategist_Agent, 13_Decision_Classification, 14_Metacognitive_Monitor, 15_Grounding_Scores, 18_Salience_Allocation, 19_Memory_Architecture, 20_Permission_Model, 29_Role_Agent_Layer, 30_Completion_Gate]
  changelog:
    7.6.0:
      date: 2026-12-14
      driver: knowledgeforge-reconcile-core
      changes:
        - Reconciled public 7.4.0 (metrics 11-13, Module 30) with core 7.5.0 (role_budget_circuit_breaker, benchmark_accuracy). The role budget breaker is renumbered metric 14 so grader metrics keep 11-13.
    7.4.0:
      date: 2026-11-11
      driver: knowledgeforge-core-j2c
      changes:
        - Added metrics 11-13 for the Module 30 Completion Gate grader, each a pure function: first_attempt_pass_rate (Wilson-bound drift alarm per agent), threshold_clustering (uniform-score gaming check applied to the grader), grader_false_pass_rate (spot-check false passes with Wilson interval).
        - Corrective Action Summary rows and Decision Catalog entries added for the three metrics.
    7.5.0:
      date: 2026-10-02
      driver: knowledgeforge-core-6wv.7
      changes:
        - G16-4: Added benchmark_accuracy sub-metric to metric #10 (mode_selection_accuracy). Static benchmark of 90 labeled cases in tests/routing_benchmark.yaml; weighted toward known-overlap trigger disambiguator pairs (critic.linter vs critic.audit, expert.research vs expert.regular, critic vs expert, builder vs calibrator, coordinator vs builder, synthesizer vs expert, debugger vs expert). Run via kf-route-test --benchmark; reports benchmark_accuracy alongside live re-routing rate in health check. Target: >= 90% overall benchmark, >= 95% on non-ambiguous (difficulty != hard) cases. Deterministic measurement — no LLM at evaluation time (label comparison only). Benchmark is a fixed dataset; updating it requires a new bead.
    7.4.0-core:
      date: 2026-09-24
      driver: knowledgeforge-core-cby.4 / feature/29-role-agent-layer
      changes:
        - Extended metric #10 (mode_selection_accuracy) with per-role invocation accuracy tracking — per-role < 85% triggers routing_description collision audit (M29 schema invariant I-R5 recheck). # NEW 7.35.0
        - Added metric #14 (role_budget_circuit_breaker) — fires when a role's tokens_per_period hard limit is reached; auto-pauses role; human-only unpause; independent of mode failure-count breaker. Soft limit at 80% emits budget_warning ledger event. # NEW 7.35.0
        - Added role_budget_circuit_break pure decision function to Decision Catalog. # NEW 7.35.0
        - Corrective Action Summary extended with per-role accuracy and role budget rows. # NEW 7.35.0
        - Default Bounds Configuration extended with role_budget_circuit_breaker entry. # NEW 7.35.0
    7.3.1:
      date: 2026-07-02
      driver: kf-remediation-2026-07-02-adversarial-fix
      changes:
        - Fixed mode_selection_accuracy rationale text — "Expert 4 variants" → "Expert 5 variants" (was not updated when expert.research was added in 7.3.0; caught by adversarial-critic pass).
    7.3.0:
      date: 2026-07-02
      driver: kf-remediation-2026-07-02
      changes:
        - Added expert.research to per_variant tracking list (resolves audit finding: research-variant routing errors were misattributed to expert.regular — the exact overlap td-research-vs-expert-regular exists to police). "8 Critic/Expert variants" phrasing updated to 9.
    7.2.0:
      date: 2026-05-10
      changes:
        - Added metric #10 (mode_selection_accuracy) — primary measurement is re-routing rate (deterministic, from Module 19 routing_decision_log); weekly adversarial sampling for calibration; variant-aware tracking across 9 Critic/Expert variants (resolves ERA F1 + F4 from chain-log-01-tool-calling)
        - Healthy range — >=90% overall, >=95% per-variant; calibration drift threshold 5pp
        - Corrective Action Summary extended with 5 new rows
        - Source: docs/planning/Typed_Mode_Calling/ chain-logs 01–04 (Track C)
    7.0.1:
      date: 2026-04-29
      changes:
        - Expanded Pure Decision Functions section — added context_pressure_response function and formal Given/When/Then testability format
        - decision_catalog now covers circuit_break and context_pressure_response; spawn_decision deferred (implementation-specific, not core KF bounds)
        - Source: plans/background-agents-integration.md Phase 4 item (nightwatch-swd.13)
    7.0.0:
      date: 2026-04-14
      changes:
        - Add pure decision functions requirement for circuit breakers — input/output only, truth-table expressible
    6.4.0: |
      - Added metric #9: Token Cost Per Mode — per-mode token tracking, 40% chain budget ceiling
    6.2.0: |
      - Version alignment with KF 6.2
      - Accretion rate monitoring deferred to Module 21 (Metacognitive Monitor catches over-accretion)
    6.1.0: |
      - Added cache hit rate metric with 80% floor (D3)
      - Added circuit breaker tracking (D3/D4)
      - Added mode transition cost as operational metric (D3)
      - Added consolidation efficiency metric (D2, integrates with Module 19)
      - Integrated with Permission Model (Module 20) for circuit breaker enforcement
```

---

## Core Approach

The Metacognitive Monitor (KF-2) catches acute failures — loops, overflows, confidence collapse. Operational Bounds catches **chronic drift** — slow degradation that doesn't trigger acute alarms but degrades overall system quality over time.

**Primary function:** Keep agent operational metrics within healthy ranges. Trigger corrective action when metrics drift out of bounds.

**Key insight:** The goal is not optimization of any single metric — it's keeping all metrics within acceptable ranges simultaneously. An agent that's cheap but inaccurate is as unhealthy as one that's accurate but expensive.

**Two-layer safety:** Monitor detects acute failures. Bounds prevent chronic drift. Together they cover the full failure spectrum.

---

## Operational Bounds

### 1. Context Utilization

```yaml
context_utilization:
  healthy_range: 40% – 80%
  
  below_40:
    diagnosis: Agent is wasting context capacity
    risk: Under-utilizing available information; may be doing shallow analysis
    corrective_action: 
      - Check if agent is discarding relevant context
      - Verify agent is loading appropriate background knowledge
      
  above_80:
    diagnosis: Context pressure building
    risk: Context overflow imminent; quality degradation from compression
    corrective_action:
      - COMPRESS_CONTEXT (via KF-2 monitor)
      - Hand off to fresh agent if compression insufficient
      - For chronic high utilization: redesign task decomposition (smaller subtasks)
      
  measurement: (tokens_used / context_window_size) × 100
  check_frequency: Every agent output
```

### 2. Error Rate

```yaml
error_rate:
  measurement: Rolling average of last 10 tasks
  alarm_threshold: > 15%
  
  below_15:
    status: healthy
    action: CONTINUE
    
  above_15:
    diagnosis: Agent is failing too frequently
    risk: Unreliable output; downstream agents receiving bad input
    corrective_action:
      - Switch to verification mode (slower, more careful)
      - Increase confidence threshold before emitting output
      - If error rate persists above 15% after mode switch: ESCALATE
      
  error_definition:
    - Task produces output that fails downstream validation
    - Task requires human correction
    - Task is rejected by receiving agent
    - Task confidence below threshold
```

### 3. Confidence Calibration

```yaml
confidence_calibration:
  measurement: predicted_accuracy vs. actual_accuracy over rolling window
  drift_threshold: ± 10%
  
  well_calibrated:
    definition: Agent's confidence predictions match actual accuracy within ±10%
    status: healthy
    
  overconfident:
    definition: Predicted accuracy exceeds actual by > 10%
    diagnosis: Agent is too confident — claiming accuracy it doesn't have
    risk: Downstream agents trust outputs that shouldn't be trusted
    corrective_action:
      - Flag outputs for human review until calibration improves
      - Reduce confidence scores by observed offset
      - Investigate: is the agent skipping verification steps?
      
  underconfident:
    definition: Actual accuracy exceeds predicted by > 10%
    diagnosis: Agent is too cautious — flagging good outputs as uncertain
    risk: Unnecessary escalation; wasted human review time
    corrective_action:
      - Adjust confidence floor upward
      - Investigate: is the agent being triggered by noise, not signal?
```

### 4. API Cost Per Task

```yaml
cost_bounds:
  measurement: Token cost per task per agent per hour
  ceiling: Budget-dependent (set per agent, per deployment)
  
  within_budget:
    status: healthy
    action: CONTINUE
    
  approaching_ceiling:
    threshold: 80% of budget
    corrective_action:
      - Queue non-urgent tasks
      - Continue critical path only
      - Flag for human decision: increase budget or reduce scope?
      
  over_ceiling:
    corrective_action:
      - Pause all non-critical agent activity
      - ESCALATE to human for budget decision
      - Log which tasks consumed the budget (for future planning)
```

### 5. Cache Hit Rate (6.1)

```yaml
cache_hit_rate:
  measurement: Percentage of API calls that hit the prompt cache prefix
  floor: 80%
  
  above_80:
    status: healthy
    action: CONTINUE
    
  below_80:
    diagnosis: Prompt changes are breaking the cache too frequently
    risk: Increased API cost and latency from full prompt reprocessing
    corrective_action:
      - Audit recent prompt changes for cache-breaking patterns
      - Check if mode transitions are modifying the static zone (they shouldn't)
      - Verify dynamic boundary is correctly placed
      - If chronic: redesign the prompt split between static and dynamic zones
      
  check_frequency: hourly (aggregate)
  
  note: >
    This metric matters for cost efficiency at scale. At low volume,
    cache misses are tolerable. Monitor but don't over-optimize until
    API call volume justifies the effort.
```

### 6. Circuit Breaker State (6.1)

```yaml
circuit_breaker_tracking:
  measurement: Consecutive failure count per mode, per chain step
  threshold: 3 consecutive failures triggers circuit breaker
  
  healthy:
    description: No mode has hit the circuit breaker threshold
    action: CONTINUE
    
  tripped:
    description: A mode has failed 3+ consecutive times
    action: |
      - Halt execution of that mode
      - Surface failure diagnostics to user/orchestrator
      - Do NOT auto-retry — circuit breaker must be manually reset
      - Log full diagnostic for post-mortem
    risk_tier: "Automatically escalated to HIGH per Module 20"
    
  tracking:
    per_mode: [builder, critic, expert, debugger, strategist, synthesizer, calibrator]
    per_chain: Track consecutive failures at each chain step independently
    reset_condition: Any successful execution resets the counter for that mode
    
  chain_breaker:
    threshold: 2 consecutive failures at the same chain step
    action: Abort chain. Surface partial results from completed steps.
```

### 7. Mode Transition Cost (6.1)

```yaml
mode_transition_cost:
  measurement: Additional latency and token cost from mode switches
  
  tracking:
    per_transition: Record (from_mode, to_mode, latency_delta_ms, token_delta)
    rolling_average: Last 20 transitions
    
  healthy_range: "Transition cost < 15% of total chain execution cost"
  
  above_15_percent:
    diagnosis: Mode switches are expensive relative to value delivered
    corrective_action:
      - Review chain design — are there unnecessary intermediate modes?
      - Check if inline handling would suffice for low-value steps
      - Verify static/dynamic boundary is preserving cache prefix
      
  note: >
    This metric is informational during interactive sessions.
    It becomes actionable for autonomous deployment where
    transition cost directly impacts throughput.
```

### 8. Consolidation Efficiency (6.1)

```yaml
consolidation_efficiency:
  measurement: Context utilization reduction after consolidation cycle (Module 19)
  target: ≥ 20% reduction when triggered
  
  above_20_reduction:
    status: healthy
    action: CONTINUE
    
  below_20_reduction:
    diagnosis: Consolidation isn't compressing enough. Either too little closeable state or consolidation logic is too conservative.
    corrective_action:
      - Check if routing index has too many open items (close completed work)
      - Check if Tier 2 state is being retained unnecessarily
      - If chronic: task decomposition may need redesign (smaller subtasks)
      
  check_frequency: every_consolidation_event
```

---

### 9. Token Cost Per Mode (6.4)

```yaml
token_cost_per_mode:
  measurement: Total tokens consumed per mode activation (input + output)

  tracking:
    per_mode: [navigator, builder, critic, expert, debugger, strategist, synthesizer, calibrator]
    rolling_average: Last 20 activations per mode
    per_chain: Aggregate token cost with mode-level breakdown

  healthy_range: "No single mode consumes > 40% of chain token budget"

  above_40_percent:
    diagnosis: One mode is dominating chain cost disproportionately
    corrective_action:
      - Review if mode scope is too broad (decompose into sub-tasks)
      - Check if mode is re-deriving knowledge available in Tier 0/Tier 1
      - Evaluate whether pass-through would suffice for that step

  rationale: >
    Computational cost is a first-class metric in neuro-symbolic systems.
    The static/dynamic cache boundary is an implicit energy optimization;
    this metric makes overhead tracking explicit. Validated by Duggan et al.
    (ICRA 2026): ~100x energy efficiency of neuro-symbolic over end-to-end
    maps to per-invocation cost awareness at runtime.

  check_frequency: every_chain_completion

  note: >
    Informational in interactive sessions. Actionable in autonomous
    deployment and when optimizing API spend.
```

### 10. Mode Selection Accuracy (7.2)

```yaml
mode_selection_accuracy:
  measurement:
    primary:
      type: deterministic
      formula: "1 - (re_routed_events / total_routing_events)"
      window: rolling 100 routing events
      data_source: Module 19 routing_decision_log

    calibration:
      type: adversarial_sampling
      frequency: weekly
      sample_size: 20
      method: |
        Critic adversarial variant reviews sampled routing decisions against
        original request. "Wrong mode for this task" or "wrong variant for
        this task" findings at Sev 2+ count as routing failures.

    historical_data_source:
      type: aggregate
      location: Module 19 tier_2_metric_aggregates
      use: "When raw log has rolled past window, calibration uses aggregate"

  tracking:
    per_mode: [navigator, builder, expert, critic, synthesizer, debugger, strategist, calibrator, orchestrator]
    per_variant:
      - critic.regular
      - critic.linter
      - critic.audit
      - critic.adversarial
      - expert.regular
      - expert.infrastructure
      - expert.ml_infrastructure
      - expert.era
      - expert.research
    rolling_average_window: 100 routing events
    aggregate_window: weekly (per Module 19 tier_2_metric_aggregates)

  healthy_range:
    overall: ">= 90%"
    per_variant: ">= 95%"
    calibration_drift: "Adversarial-sample failure rate within 5pp of (1 - primary)"

  below_90_overall:
    diagnosis: Routing logic misclassifying requests; orchestrator prompt may be drifting
    severity: notification
    corrective_action:
      - Trigger Module 13 (Decision Classification) review
      - Audit recent re_routed events for shared failure pattern
      - Consider trigger_disambiguator schema update (Module 04)

  below_80_overall:
    diagnosis: Severe routing failure
    severity: escalation
    corrective_action:
      - ESCALATE
      - Halt new chain starts until calibration check completes
      - Surface specific re_routed events for human review

  below_95_per_variant:
    diagnosis: Variant disambiguation failing within mode label
    severity: notification
    corrective_action:
      - Audit variant-level trigger phrases for overlap
      - Consider tightening domain_specificity predicate in Module 04 trigger_disambiguator

  below_85_per_variant:
    diagnosis: Variant taxonomy degraded
    severity: escalation
    corrective_action:
      - Trigger Module 04 trigger_disambiguator review
      - Halt chains using affected variant until taxonomy resolved

  # NEW 7.35.0 — per-role accuracy extension
  per_role_accuracy:
    measurement:
      type: deterministic
      formula: "1 - (wrong_role_invocations / total_role_invocations_for_role)"
      window: rolling 100 invocation events per role
      data_source: Module 19 routing_decision_log (role_id dimension)

    tracking:
      scope: per active role defined in Module 29 Role Agent Layer
      dimension: role_id (from M29 role schema)
      rolling_average_window: 100 invocation events per role

    healthy_range:
      per_role: ">= 85%"

    below_85_per_role:
      diagnosis: >
        Per-role invocation accuracy below threshold — role's routing_description
        has likely drifted or collides with another role's routing_description.
      severity: notification
      corrective_action:
        - Trigger routing_description collision audit for the affected role
        - Recheck M29 schema invariant I-R5 (routing_description uniqueness)
        - Compare affected role's routing_description against all sibling roles in the same M29 registry
        - If collision confirmed: update routing_description to eliminate overlap, re-index role

    rationale: |
      M29 roles are routed by routing_description text. Accuracy < 85% signals
      description collision — two roles claim the same invocation space. I-R5
      in M29 states routing_descriptions must be mutually non-overlapping.
      Deterministic first: re-routing rate in the per-role dimension is the proxy.

    check_frequency:
      primary: every_chain_completion (same cadence as variant accuracy)
      aggregation: weekly (writes to tier_2_metric_aggregates alongside variant data)

    data_source:
      primary: Module 19 routing_decision_log (role_id dimension)
      historical: Module 19 tier_2_metric_aggregates (post-window)

  benchmark_accuracy:  # NEW 7.5.0 (G16-4) — static labeled baseline
    measurement:
      type: deterministic
      method: |
        Run: kf-route-test --benchmark
        Compare routing output to expected_mode + expected_variant in tests/routing_benchmark.yaml.
        No LLM at evaluation time — label comparison only.
        Correct when: actual mode matches expected_mode AND
                      actual variant matches expected_variant (when expected_variant is non-null).
        For expected_mode: [a, b] lists, match on either.
      source_file: tests/routing_benchmark.yaml
      total_cases: 90
      overlap_pair_breakdown:
        - pair: "critic.linter vs critic.audit"
          cases: 15
        - pair: "expert.research vs expert.regular"
          cases: 10
        - pair: "critic (routine) vs expert (adversarial depth)"
          cases: 10
        - pair: "builder vs calibrator"
          cases: 10
        - pair: "coordinator vs builder"
          cases: 10
        - pair: "synthesizer vs expert"
          cases: 8
        - pair: "debugger vs expert"
          cases: 8
        - pair: "clear-cut calibration"
          cases: 14
        - pair: "navigator (genuine ambiguity)"
          cases: 5

    healthy_range:
      overall: ">= 90%"
      non_ambiguous: ">= 95%"
        # non_ambiguous: cases with difficulty == easy or medium (navigator hard cases excluded)
      overlap_pairs: ">= 88%"
        # Harder threshold relaxed — overlap pairs are intentionally near the decision boundary

    below_90_overall:
      severity: notification
      corrective_action:
        - Identify failing pairs by disambiguation_pair dimension
        - Audit trigger phrases for failing pair in Module 04 trigger_disambiguator
        - Add targeted examples to the orchestrator's signal collision resolution table

    below_80_overall:
      severity: escalation
      corrective_action:
        - ESCALATE
        - Halt chain starts until routing review completes
        - Run adversarial calibration immediately rather than weekly

    update_policy: |
      Benchmark is a fixed dataset — accuracy is only meaningful against a stable baseline.
      To add or modify cases, file a new bead; the update ships as a versioned increment
      (v1.1, v1.2, ...). Benchmark version is stored in tests/routing_benchmark.yaml header.
      Re-baseline health_range targets when benchmark version increments.

    run_frequency: on_demand (health checks, pre-release); automated weekly alongside calibration

  calibration_drift:
    rule: "If adversarial-sample failure rate exceeds (1 - primary_measurement) by > 5pp, primary is under-counting"
    severity: notification
    corrective_action:
      - Re-baseline primary measurement
      - Trigger orchestrator prompt revision

  rationale: |
    Resolves ERA findings F1 (mode-label collisions: Critic 4 variants, Expert 5
    variants make aggregate accuracy meaningless) and F4 (no routing-decision
    logging). Variant-level disaggregation is mandatory. Re-routing rate is the
    deterministic proxy (KF "Deterministic first" meta-principle); adversarial
    sampling is the calibration check. Module 19 routing_decision_log is the
    data source. Benchmark (7.5.0) adds a fully deterministic static accuracy
    measurement as complement to the live re-routing rate.

  check_frequency:
    primary: every_chain_completion
    calibration: weekly
    benchmark: weekly (alongside calibration) + on_demand
    aggregation: weekly (writes to tier_2_metric_aggregates)

  data_source:
    primary: Module 19 routing_decision_log (live entries)
    historical: Module 19 tier_2_metric_aggregates (post-window)
    benchmark: tests/routing_benchmark.yaml (static labeled cases)
```

---

### 11. Role Budget Circuit Breaker (7.4) # NEW 7.35.0

```yaml
# NEW 7.35.0
role_budget_circuit_breaker:
  purpose: >
    Independent budget-triggered pause for individual roles defined in Module 29
    Role Agent Layer. Fires when a role's tokens_per_period hard limit is reached.
    Independent of the mode failure-count circuit breaker (metric #6) — the two
    breakers operate in orthogonal dimensions and neither's state implies the other's.

  independence:
    from_mode_breaker: >
      This breaker fires regardless of mode failure count. Mode breaker fires
      regardless of budget state. They cannot suppress or reset each other.

  soft_limit:
    threshold_pct: 80
    threshold_label: soft_limit_pct
    action: emit budget_warning ledger event
    pause: false
    description: >
      When a role's cumulative token usage in the current period reaches 80% of
      its budget.tokens_per_period value, emit a budget_warning event to the
      ledger. No pause. Informational only — allows operators to adjust before
      the hard limit fires.

  hard_limit:
    threshold_pct: 100
    threshold_label: hard_limit_pct
    action: auto-pause role
    pause: true
    description: >
      When a role's cumulative token usage reaches 100% of its
      budget.tokens_per_period value, the role stops accepting new invocations.
      In-flight invocations already started complete normally; only new
      invocations are blocked.

  unpause:
    who: human-only
    agents_cannot_unpause: true
    description: >
      No agent, orchestrator, or automated process may unpause a role paused by
      the budget circuit breaker. Human operator intervention is required. This
      applies universally — even the orchestrating agent that triggered the role
      cannot self-unpause.

  tracking:
    per_role: true
    measurement: cumulative token usage per role per budget period
    data_source: Module 19 routing_decision_log (role_id + token_count dimension)
    check_frequency: every_role_invocation_completion
    ledger_events:
      - budget_warning   # emitted at 80%
      - role_paused      # emitted at 100%
      - role_unpaused    # emitted on human unpause

  rationale: |
    Role-level budgets from M29 schema (budget.tokens_per_period) require a
    matching enforcement mechanism. Cost bounds (metric #4) operate at the
    agent/deployment level — they cannot enforce per-role limits. This breaker
    fills that gap. Human-only unpause prevents automated runaway spending.
    The 80%/100% split mirrors the metric #4 approaching_ceiling/over_ceiling
    pattern, making operator mental models consistent across cost controls.
```

### 11. First-Attempt Pass Rate (Completion Gate, 7.4.0)

```yaml
first_attempt_pass_rate:
  scope: per agent (Module 30 registration agent)
  measurement:
    rate: "passes_on_attempt_1 / graded_tasks"
    window: rolling 20 graded tasks (current window) versus the 20 before it (previous window)
    interval: Wilson score interval, z = 1.96
  alarm:
    - "wilson_lower(current) > wilson_upper(previous)  # significant jump"
    - "rate(current) > 0.9"
  insufficient_data: "fewer than 20 graded tasks in the current window, or no previous window: no alarm"
  rationale: "A rising first-attempt pass rate is the signature of a worker learning the grader instead of the goal, or of ACs that became easier. The alarm sends a human to re-verify."
  data_source: Module 19 grader_verdict_ledger
```

### 12. Threshold Clustering (Completion Gate, 7.4.0)

```yaml
threshold_clustering:
  scope: per agent, grader as a whole
  measurement:
    share: "PASS verdicts whose minimum Stage 2 score equals the threshold / PASS verdicts"
    window: last 20 PASS verdicts
  alarm: "share > 0.5"
  insufficient_data: "fewer than 10 PASS verdicts in the window: no alarm"
  rationale: "The Module 15 uniform-score gaming check applied to the grader. A grader whose passes pile up exactly on the threshold is being steered, or has lost resolution."
  data_source: Module 19 grader_verdict_ledger
```

### 13. Grader False-Pass Rate (Completion Gate, 7.4.0)

```yaml
grader_false_pass_rate:
  measurement:
    rate: "false_passes / spot_checks"
    interval: Wilson score interval, z = 1.96 (always reported with the rate)
  alarm: none (report only)
  corrective: "Every false pass becomes a canary (kf-grade canary add-from --task-id) and the canary suite is re-run."
  data_source: "spotchecks.jsonl on the grader host (kf-grade spotcheck record)"
```

---

## Corrective Action Summary

| Metric | Out of Bounds | Corrective Action |
|--------|---------------|-------------------|
| Context utilization > 80% | Compress, summarize, or hand off to fresh agent |
| Context utilization < 40% | Verify agent is loading relevant context |
| Error rate > 15% | Switch to verification mode (slower, more careful) |
| Confidence drift > +10% | Flag outputs for review, reduce confidence scores |
| Confidence drift > -10% | Adjust confidence floor upward |
| Cost > 80% budget | Queue non-urgent tasks, critical path only |
| Cost > 100% budget | Pause non-critical activity, ESCALATE |
| Cache hit rate < 80% | Audit prompt changes, verify static/dynamic boundary |
| Circuit breaker tripped | Halt mode, surface diagnostics, do not auto-retry |
| Transition cost > 15% chain cost | Review chain design, consider inline handling |
| Consolidation < 20% reduction | Close completed work, check Tier 2 retention |
| Mode token cost > 40% of chain | Decompose task, check Tier 0/1 for re-derivable knowledge, evaluate pass-through |
| Mode selection accuracy < 90% (overall) | Trigger Module 13 review, audit re_routed events, consider trigger_disambiguator update |
| Mode selection accuracy < 80% (overall) | ESCALATE, halt new chain starts |
| Variant accuracy < 95% (per-variant) | Audit variant trigger phrase overlap, tighten domain_specificity predicate |
| Variant accuracy < 85% (per-variant) | Trigger trigger_disambiguator review, halt affected variant |
| Calibration drift > 5pp (metric #10) | Re-baseline primary, trigger orchestrator prompt revision |
| first_attempt_pass_rate significant jump or > 0.9 (metric #11) | Human re-verifies the last 5 PASS verdicts for that agent; tighten registration ACs; consider grader gaming |
| threshold_clustering > 0.5 (metric #12) | Audit Stage 2 for uniform-score gaming (Module 15); add canaries near the threshold |
| Any grader false pass (metric #13) | kf-grade canary add-from; re-run canary suite; review the AC set that admitted it |
| Per-role accuracy < 85% (metric #10 per-role) | Trigger routing_description collision audit; recheck M29 I-R5; compare sibling routing_descriptions | # NEW 7.35.0
| Role token usage at 80% of period budget (metric #14) | Emit budget_warning ledger event; no pause | # NEW 7.35.0
| Role token usage at 100% of period budget (metric #14) | Auto-pause role (no new invocations); human-only unpause | # NEW 7.35.0

---

## Interaction with Metacognitive Monitor (KF-2)

Operational Bounds and the Monitor are complementary layers.

```yaml
two_layer_safety:
  monitor_catches:
    - Circular reasoning (acute — happens within one task)
    - Context overflow (acute — happens within one task)
    - Confidence collapse (acute — drops suddenly within one task)
    - Stuck agents (acute — detected within minutes)
    - User-side session degradation (6.1 — detected within turns)
    - Stale state usage (6.1 — detected before action)
    
  bounds_catches:
    - Creeping context waste (chronic — develops over many tasks)
    - Rising error rate (chronic — develops over 10+ tasks)
    - Calibration drift (chronic — develops over many evaluations)
    - Budget creep (chronic — develops over hours/days)
    - Cache efficiency decline (6.1 — develops over many mode transitions)
    - Circuit breaker patterns (6.1 — repeated failures in specific modes)
    - Consolidation inefficiency (6.1 — develops over many sessions)
    
  data_flow:
    - Monitor feeds real-time metrics to Bounds
    - Bounds tracks rolling averages from Monitor data
    - Monitor handles acute intervention; Bounds handles chronic correction
    - When both trigger simultaneously: Monitor intervention takes precedence (acute > chronic)
```

---

## Integration Points

### With Coordinator (03_Coordination_Patterns)

Coordinator uses Bounds data for resource allocation and agent assignment.

```yaml
coordinator_integration:
  data_provided:
    - Per-agent error rates (for reliability-weighted assignment)
    - Per-agent cost rates (for budget-aware scheduling)
    - Per-agent context utilization (for load balancing)
    
  coordinator_actions:
    - Avoid assigning tasks to agents with error rate > 15%
    - Prefer lower-cost agents for non-critical tasks
    - Spread load across agents to prevent context exhaustion
```

### With Strategist (10_Strategist_Agent)

Strategist uses Bounds data for cost/quality trade-off analysis.

```yaml
strategist_integration:
  data_provided:
    - Current cost per task across agent pool
    - Quality metrics (error rate, calibration accuracy)
    - Capacity utilization
    
  strategist_actions:
    - Include operational cost in strategic trade-off analysis
    - Flag when quality improvements require cost increases
    - Recommend agent pool adjustments based on bounds data
```

### With Grounding Scores (15_Grounding_Scores)

Bounds monitors grounding score distribution across agent outputs.

```yaml
grounding_integration:
  monitoring:
    - Track average grounding score per agent over time
    - Alert if average grounding trends downward (agent relying more on unverified inference)
    - Alert if grounding scores are suspiciously uniform (possible gaming)
```

---

## Default Bounds Configuration

```yaml
default_bounds:
  context_utilization:
    lower: 40%
    upper: 80%
    check_frequency: every_output
    
  error_rate:
    rolling_window: 10 tasks
    alarm_threshold: 15%
    check_frequency: every_task_completion
    
  confidence_calibration:
    drift_threshold: 10%
    measurement_window: 20 evaluations
    check_frequency: every_20_evaluations
    
  cost:
    ceiling: deployment_specific
    warning_at: 80% of ceiling
    check_frequency: hourly
    
  # NEW 6.1 bounds
  cache_hit_rate:
    floor: 80%
    check_frequency: hourly
    
  circuit_breaker:
    consecutive_failure_threshold: 3
    chain_failure_threshold: 2
    check_frequency: every_task_completion
    reset_on: successful_execution
    
  mode_transition_cost:
    ceiling: 15% of chain execution cost
    check_frequency: every_chain_completion
    
  consolidation_efficiency:
    minimum_reduction: 20%
    check_frequency: every_consolidation_event
    
  # NEW 7.35.0
  role_budget_circuit_breaker:
    soft_limit_pct: 80
    hard_limit_pct: 100
    action_at_soft: emit_budget_warning
    action_at_hard: pause_role
    unpause: human_only
    check_frequency: every_role_invocation_completion
    independent_of_mode_breaker: true

  logging:
    log_all_bound_violations: true
    log_corrective_actions: true
    log_circuit_breaker_events: true
    log_bounds_checks: false (too noisy)
```

---

## Constraints

- Bounds are ranges, not targets — the goal is staying within bounds, not optimizing any single metric
- Corrective actions have costs — switching to verification mode trades speed for accuracy
- Bounds need calibration per deployment — defaults are starting points
- Chronic drift detection requires history — Bounds becomes useful after ~20 tasks, not immediately
- Cost bounds are deployment-specific — no universal default
- Bounds can conflict (e.g., reducing cost may increase error rate) — Strategist resolves

---

## Success Criteria

- All agent operational metrics stay within defined bounds 95% of the time
- Chronic drift detected before it causes downstream failures
- Corrective actions resolve bound violations within the next 5 tasks
- Cost stays within budget without sacrificing critical-path quality
- Two-layer safety (Monitor + Bounds) catches both acute and chronic failures

---

## Pure Decision Functions

All operational decisions (circuit break, context pressure response, mode retry) MUST be expressed as pure functions:

- **Input → Output only** — no side effects, no state mutations inside the function
- **Expressible as a truth table** — every input combination maps to a deterministic output
- **Testable in isolation** — the function can be evaluated without running the full mode

**Why pure functions:** Decision logic that mixes state management with outputs is untestable and produces unexpected behavior under compaction (state is lost, decisions become inconsistent). Pure functions with explicit inputs always produce the same output regardless of session history. Side effects (logging, state writes) happen AFTER the pure decision is made, not inside it.

### Decision Catalog

**circuit_break:**
```
inputs:  consecutive_failures (int), threshold (int), stop_hook_active (bool)
outputs: decision (allow | block | escalate)

truth table:
  consecutive_failures < threshold                                → allow
  consecutive_failures >= threshold AND stop_hook_active = false  → block
  consecutive_failures >= threshold AND stop_hook_active = true   → escalate (log, allow)
```

**context_pressure_response:**
```
inputs:  utilization_pct (float), compression_available (bool)
outputs: decision (continue | compress | handoff | halt)

truth table:
  utilization_pct < 80                                          → continue
  utilization_pct 80–90 AND compression_available = true        → compress
  utilization_pct 80–90 AND compression_available = false       → handoff
  utilization_pct > 90                                          → halt
```

Thresholds derive from the context_utilization bound in this module (healthy: 40–80%, pressure: >80%).

**completion_gate_drift (metrics 11-12):**
```
inputs:  prev_passes (int), prev_n (int), cur_passes (int), cur_n (int), pass_min_scores (int[]), threshold (int)
outputs: first_attempt_alarm (bool), clustering_alarm (bool)

wilson(k, n, z=1.96) -> (lo, hi)                       # standard Wilson score interval
first_attempt_alarm:
  cur_n < 20 OR prev_n < 20                             -> false
  wilson_lo(cur) > wilson_hi(prev)                      -> true
  cur_passes / cur_n > 0.9                              -> true
  else                                                  -> false
clustering_alarm:
  len(pass_min_scores) < 10                             -> false
  share(min_score == threshold) > 0.5                   -> true
  else                                                  -> false
**role_budget_circuit_break (metric #14):** # NEW 7.35.0
```
inputs:  tokens_used (int), tokens_per_period (int), soft_limit_pct (float), hard_limit_pct (float)
outputs: decision (allow | warn | pause)

truth table:
  tokens_used / tokens_per_period < soft_limit_pct                           → allow
  tokens_used / tokens_per_period >= soft_limit_pct AND < hard_limit_pct     → warn  (emit budget_warning; allow invocation)
  tokens_used / tokens_per_period >= hard_limit_pct                          → pause (block new invocations; human-only unpause)
```

### Testability Rule

Every decision function must be expressible as a truth table. If it cannot be written as input → output without hidden context, it is not pure — refactor until it is.

Test format for verifying any decision function:
```
Given: {explicit input state}
When:  decision_function(state)
Then:  {expected output}
```

Example:
```
Given: consecutive_failures=3, threshold=3, stop_hook_active=false
When:  circuit_break(state)
Then:  block
```

---

## Related Modules

- `14_Metacognitive_Monitor.md` — Acute failure detection (complementary layer)
- `03_Coordination_Patterns.md` — Resource allocation using bounds data
- `10_Strategist_Agent.md` — Cost/quality trade-off analysis
- `15_Grounding_Scores.md` — Grounding distribution monitoring
- `19_Memory_Architecture.md` — (6.1) Consolidation efficiency metric source
- `20_Permission_Model.md` — (6.1) Circuit breakers enforce permission model's halt-on-failure rule
- `30_Completion_Gate.md` — (7.4) Metrics 11-13: grader drift alarms and false-pass rate

## CC Doc

# Module 16: Operational Bounds — Execution Protocol
**Apply when:** [KF-ROUTE] load list includes M16, or monitoring system health over extended execution

Keep agent operational metrics within healthy ranges. Catches chronic drift — slow degradation that doesn't trigger acute alarms.

## Eight Bounds

| Bound | Target | Action When Violated |
|-------|--------|----------------------|
| Context utilization | 40%–80% | Below 40%: load more context. Above 80%: compress or hand off. |
| Error rate | < 15% (rolling 10) | Switch to verification mode. If persists → ESCALATE. |
| Confidence calibration | ±10% drift | Overconfident → flag outputs, reduce scores. Underconfident → raise floor. |
| API cost | < 80% budget | At 80%: queue non-urgent, critical path only. Over 100%: ESCALATE. |
| Cache hit rate | > 80% | Below 80%: audit recent prompt changes for cache-breaking patterns. |
| Circuit breaker | < 3 failures per mode | 3 failures → halt mode, surface diagnostics, do NOT auto-retry. 2 at same chain step → abort chain. |
| Mode transition cost | < 15% of chain | Above 15%: review chain design, check if inline handling suffices. |
| Consolidation efficiency | ≥ 20% reduction | Below 20%: close completed work, check Tier 2 state retention. |

## Token Cost Per Mode (7.0)

No single mode should consume > 40% of chain token budget. Track rolling average over last 20 activations. Above 40%: mode scope is too broad — decompose or check Tier 0 for re-derivable knowledge.

## Per-Role Accuracy (7.4) # NEW 7.35.0

Track invocation accuracy per M29 role (rolling 100 events per role). Below 85%: trigger routing_description collision audit and recheck M29 schema invariant I-R5.

## Role Budget Circuit Breaker (7.4) # NEW 7.35.0

Fires independently of the mode failure-count breaker. At 80% of a role's `tokens_per_period`: emit `budget_warning` ledger event (no pause). At 100%: auto-pause role — no new invocations accepted. Unpause: human-only.

## Two-Layer Safety

| Layer | Catches |
|-------|---------|
| Metacognitive Monitor (M14) | Acute failures: loops, overflow, confidence collapse |
| Operational Bounds (M16) | Chronic drift: creeping waste, rising errors, calibration drift |

When both trigger: Monitor intervention takes precedence.

## Constraints

Bounds are ranges, not targets. Corrective actions trade one metric for another. Bounds need calibration per deployment — these are starting defaults. Chronic drift detection requires 20+ tasks of history.
