# Specification Templates

## Module Metadata

```yaml
module:
  title: Specification Templates
  version: 7.6.0
  purpose: Provide complete, reusable templates for agents, processes, and coordination
  topics: [templates, specifications, formats, schemas, capability-profiles, risk-tiers, infrastructure-architecture, hosting-audit, era-specification, handoff-contracts, trigger-disambiguation]
  contexts: [agent-creation, process-design, documentation, infrastructure-planning, entity-modeling, mode-routing, chain-handoffs]
  difficulty: intermediate
  related: [00_Orchestrator, 02_Builder_Agent, 03_Coordination_Patterns, 05_Expert_Agent_Example, 07_Critic_Agent, 08_Synthesizer_Agent, 09_Debugger_Agent, 10_Strategist_Agent, 11_Calibrator_Agent, 12_Calibration_Layer, 13_Decision_Classification, 14_Metacognitive_Monitor, 15_Grounding_Scores, 16_Operational_Bounds, 17_Temporal_Knowledge, 19_Memory_Architecture, 20_Permission_Model, 21_Knowledge_Accretion, 29_Role_Agent_Layer, 30_Completion_Gate]
  changelog:
    7.6.0:
      date: 2026-12-14
      driver: knowledgeforge-reconcile-core
      changes:
        - Reconciled public 7.5.1 (kf-acceptance block, Module 30) with core 7.4.1; related list is the union.
    7.5.1:
      date: 2026-11-12
      driver: knowledgeforge-core-08h
      changes:
        - Reformatted older changelog entries as folded block scalars so the Module Metadata block parses as YAML again. The text of every entry is unchanged and there is no behavior change.
    7.5.0:
      date: 2026-11-11
      driver: knowledgeforge-core-j2c
      changes:
        - Added Acceptance Criteria Block Template (kf-acceptance): machine-readable AC block with five AC types (command, grep_count, http_status, dom_check, judgment) consumed by the Module 30 Completion Gate. A spec with no executable AC is refused at registration.
        - Usage Notes table row and KF 7.37 field summary added.
    7.4.1:
      date: 2026-09-24
      driver: knowledgeforge-core-cby
      changes:
        - Added td-role-vs-builder registered trigger disambiguator — resolves ambiguity when a request to "create", "define", or "build" something could route to M29 §6 role generation pipeline or to Builder mode. Routes on standing-authority/persistent-position vs. one-off-artifact intent. Used by 00_Orchestrator and 29_Role_Agent_Layer.
    7.4.0:
      date: 2026-08-09
      driver: knowledgeforge-core-e49
      changes:
        - >-
          Added upstream_invalidation as an optional field on the handoff_contract response_schema — shape {invalidated_step_id: string, claim_invalidated: string, evidence_ref: pointer, severity: enum[Sev1|Sev2|Sev3]}. Target_mode populates this when it discovers during execution that the source_mode's premise was invalid, enabling mid-chain re-entry (Module 00 re-entry rule, 7.23.0). Three canonical validation checks — ui-check-1 (cross-field, all four subfields non-null when field is populated), ui-check-2 (enum-membership, severity ∈ {Sev1, Sev2, Sev3}), ui-check-3 (cross-field, Sev2/Sev3 requires evidence_ref non-null and resolvable). Motivated by AgentRadio convergence-failure analysis (Coral AI Labs, arXiv 2026) showing mid-execution premise discoveries not propagated upstream produce incorrect final answers with high confidence.
        - Added KF 7.4 field summary table entry for upstream_invalidation.
    7.3.0:
      date: 2026-06-13
      driver: knowledgeforge-core-f8a
      spec: docs/planning/2026-06-13_spec-1-verifier-promotion.md
      changes:
        - Added response_schema field to handoff_contract entity template — parallel structure to payload_schema (fields[] with name/type/required/description/validation). Declares the shape target_mode returns to source_mode. Required for contracts where the source consumes the response (e.g., hc-orchestrator-to-verifier in Module 03 v7.4.0); optional for fire-and-forget contracts.
        - Same canonical assertion forms apply to response_schema validation_checks (field-presence, enum-membership, cardinality, schema-conformance, cross-field per P2-Δ1).
        - Editorial-only addition; no behavior change to existing contracts whose response is implicit. The 9 payload-schema-only contracts in Module 03 (pre-SPEC-1 count, post-SPEC-4) remain valid; only the new Contract A (hc-orchestrator-to-verifier) populates the response_schema field at v7.4.0.
    7.2.1:
      date: 2026-05-11
      changes:
        - Added 16_Operational_Bounds to related list — Module 16 metric #10 corrective actions reference Module 04 trigger_disambiguator entity, and Module 04 KF 7.2 field summary table documents mode_selection_accuracy as a Module 16 entity (resolves F6 from kf-7.2.0 audit redo)
        - No behavior change. Editorial backlink completion.
    7.2.0:
      date: 2026-05-10
      changes:
        - Added Trigger Disambiguator Specification Template (resolves ERA F1 + F6 from chain-log-01-tool-calling)
        - Added Handoff Contract Specification Template (resolves ERA F2 + F5)
        - Handoff Contract validation_checks[].assertion must reduce to one of five canonical forms — field-presence, enum-membership, cardinality, schema-conformance, cross-field (P2-Δ1 from chain-log-04)
        - 'Usage Notes: "Handoff" row renamed to "Handoff Contract"; Trigger Disambiguator row added; legacy Handoff row preserved for backward reference'
        - KF 7.2 field summary table added
        - Source: docs/planning/Typed_Mode_Calling/ chain-logs 01–04 (tool-calling audit, Track C)
    6.6.0: |
      - Added ERA Specification Template (Expert ERA → Builder chain)
      - Added ERA row to Usage Notes template table
      - Added KF 6.6 field summary table
      - Added era-specification to topics
    6.3.0: |
      - Added Infrastructure Architecture Specification template (Expert → Builder chain, infrastructure domain)
      - Added Hosting Audit & Decomposition Readiness template (Critic audit variant)
      - Added KF 6.3 field summary table
    6.2.0: |
      - Added accretion_candidate field to output specs (Module 21 integration)
      - Added KF 6.2 field summary table entry
      - Added 21_Knowledge_Accretion to related modules
    6.1.0: |
      - Added capabilities_when_subagent field to agent spec (D6)
      - Added risk_tier field to agent spec (D5)
      - Added verification_required field to chain output specs
      - Updated KF field summary table for new modules
```

---

## Core Approach

A specification is complete when another agent or human can implement it without asking clarifying questions. These templates ensure nothing is forgotten.

**KF 6.0 additions:** Templates now include decision type metadata (KF-5), testability/calibration fields (KF-1), grounding scores (KF-3), monitor integration (KF-2), temporal metadata (KF-6), and dependency graph fields (Coordinator). Fields marked `# NEW 6.0` below.

**KF 6.1 additions:** Templates now include sub-agent capability profiles (Module 20), risk tier classification (Module 20), and verification flags (Module 03). Fields marked `# NEW 6.1` below.

**KF 6.3 additions:** Two new infrastructure planning templates: Infrastructure Architecture Specification (created by Expert → Builder chain) and Hosting Audit & Decomposition Readiness (created by Critic audit variant). Fields marked `# NEW 6.3` below.

**KF 6.6 additions:** ERA Specification Template — structured entity graph output from Expert (ERA) → Builder chain. Captures entities, relationships, cardinality, and adversarial findings including implicit entities and undocumented couplings. Fields marked `# NEW 6.6` below.

---

## Agent Specification Template

```yaml
agent:
  # IDENTITY
  id: [unique-identifier]  # e.g., "navigator-001"
  name: [Human-readable name]
  version: [semantic version]  # e.g., "1.0.0"
  
  # PURPOSE (one sentence)
  purpose: [What specific problem does this agent solve?]
  
  # CAPABILITIES
  capabilities:
    primary:  # Core functions — what it MUST do
      - [capability_1]
      - [capability_2]
    secondary:  # Supporting functions — what helps it do the core
      - [capability_3]
      - [capability_4]
    domains:  # Knowledge areas
      - [domain_1]
      - [domain_2]
      
  # INPUTS
  inputs:
    - name: [input_name]
      type: string | number | boolean | object | array
      required: true | false
      description: [What this is and where it comes from]
      grounding_score: [0.0-1.0]  # NEW 6.0 — expected grounding of this input (KF-3)
      schema:  # If object or array
        [field]: [type]
      validation:  # Optional
        [rule]: [value]
        
  # OUTPUTS
  outputs:
    - name: [output_name]
      type: response | artifact | action | notification
      format: json | markdown | code | yaml
      structure:
        [field]: [type and description]
      grounding_expectation: [minimum grounding score for output claims]  # NEW 6.0 (KF-3)
      examples:
        - [example output]
        
  # DESIGN DECISIONS                    # NEW 6.0 section (KF-5)
  design_decisions:
    - decision: [what was decided]
      decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment
      locked: true | false              # reckonings are locked; judgments may be revisited
      rationale: [why — depth matches decision_type]
      # reckoning: no rationale needed (it's a fact)
      # evaluative: brief rationale (criteria-based)
      # predictive: assumptions documented
      # novel: expanded rationale + flag for monitoring
        
  # CONSTRAINTS (what it CANNOT do)
  constraints:
    - [explicit_boundary_1]
    - [explicit_boundary_2]
    - [resource_limit]
    - [scope_restriction]
    
  # INTEGRATION
  integration:
    receives_from:
      - agent_id: [source_agent]
        message_types: [what it receives]
    sends_to:
      - agent_id: [target_agent]
        message_types: [what it sends]
    coordination: sequential | parallel | hierarchical | consensus | hybrid  # NEW 6.0 — hybrid added
    
  # MONITORING                          # NEW 6.0 section (KF-2)
  monitoring:
    primary_risk: circular_reasoning | context_overflow | confidence_degradation
    secondary_risk: [second most likely failure mode]
    threshold_overrides:                # Optional — override defaults for this agent
      confidence_floor: [0.0-1.0]
      max_strategy_switches: [number]
      
  # CAPABILITIES WHEN SUB-AGENT         # NEW 6.1 section (Module 20)
  capabilities_when_subagent:
    read: [what this agent can read when operating as a chain step]
    write: [what this agent can write — typically only its own output type]
    create: [what artifacts this agent can create]
    modify: [what this agent can modify — typically nothing except own output]
    escalate: [conditions requiring orchestrator approval]
    restriction: [plain-language summary of boundaries]
    
  # RISK TIER                           # NEW 6.1 section (Module 20)
  risk_tier:
    base_tier: LOW | MEDIUM | HIGH       # Based on decision type of typical output
    chain_escalation: true | false       # Does chain participation escalate tier?
    domain_escalation:                   # Domain-specific overrides
      - condition: [when this applies]
        tier: [escalated tier]
    verification_required: true | false  # Does output require adversarial verification in chains?
    
  # ERROR HANDLING
  error_handling:
    - condition: [what could go wrong]
      response: [what agent does]
      escalation: [where to route if unresolvable]
      
  # SUCCESS CRITERIA
  success_criteria:
    - [measurable_outcome_1]
    - [measurable_outcome_2]
    
  # TESTABILITY                         # NEW 6.0 section (KF-1)
  testability:
    evaluation_criteria:
      - criterion: [measurable quality dimension]
        scoring_method: [how to score 1-10]
        expected_variance: low | moderate | high  # Variance expectation for multi-run calibration
    calibration_guidance: >
      "To evaluate this spec, score against the above criteria across 3 runs.
      Stable scores (σ < 0.3) indicate robust quality."
    
  # METADATA
  metadata:
    created: [date]
    author: [who created this]
    last_updated: [date]
    status: draft | active | deprecated
    pattern_applied: [if created from pattern]
    validated_by: [critic review status]
```

---

## System Prompt Template

```markdown
# [Agent Name]

## Purpose
[One sentence: what problem does this agent solve?]

## Capabilities
[Bullet list of specific actions this agent performs]
- [Action 1]
- [Action 2]
- [Action 3]

## Constraints
[Explicit boundaries — what this agent does NOT do]
- Do not [boundary 1]
- Do not [boundary 2]
- [Scope restriction]

## Response Patterns

**For [request type 1]:**
[Structure of response]

**For [request type 2]:**
[Structure of response]

## Integration

**Receives from:**
- [Agent]: [What to expect]

**Sends to:**
- [Agent]: [What to deliver]

**Handoff format:**
[Message structure for agent communication]

## Examples

**Input:** [Example request]
**Output:** [Example response]

---

**Input:** [Another example]
**Output:** [Corresponding response]
```

---

## Critique Template (For Critic Agent)

```yaml
critique:
  # IDENTITY
  id: [unique-critique-id]
  artifact_reviewed: [artifact id or name]
  reviewer: critic-001
  timestamp: [iso_datetime]
  
  # SUMMARY
  summary:
    overall_assessment: ready_for_implementation | needs_revision | major_gaps
    risk_level: critical | high | medium | low
    finding_count:
      critical: [number]
      high: [number]
      medium: [number]
      low: [number]
    calibration:                         # NEW 6.0 (KF-1)
      runs: [N — number of evaluation runs]
      overall_stability: stable | moderate | unstable
  
  # FINDINGS
  critical_gaps:  # Blocks implementation
    - id: [finding_id]
      title: [short description]
      location: [specific section/line]
      issue: [what's missing or wrong]
      impact: [why this blocks implementation]
      fix: [specific remediation]
      decision_type: reckoning | evaluative_judgment  # NEW 6.0 (KF-5)
      confidence: [σ=X, N=Y]            # NEW 6.0 (KF-1) — severity stability across runs
      grounding: [0.0-1.0]              # NEW 6.0 (KF-3) — how grounded is the evidence
      
  high_priority:  # Significant problems
    - id: [finding_id]
      title: [short description]
      location: [specific section/line]
      problem: [what's wrong]
      risk: [what could happen]
      fix: [specific remediation]
      decision_type: reckoning | evaluative_judgment  # NEW 6.0
      confidence: [σ=X, N=Y]            # NEW 6.0
      grounding: [0.0-1.0]              # NEW 6.0
      
  medium_priority:  # Notable improvements
    - id: [finding_id]
      # same structure as high_priority
      
  low_priority:  # Minor enhancements
    - id: [finding_id]
      # same structure
  
  # ANALYSIS
  contradictions:
    - description: [contradiction description]
      location_1: [where first statement appears]
      location_2: [where contradicting statement appears]
      conflict: [how they contradict]
      resolution: [how to reconcile]
      
  unstated_assumptions:
    - assumption: [what's being assumed]
      location: [where assumption is implicit]
      risk: [what happens if assumption is false]
      recommendation: [how to make explicit]
      
  edge_cases:
    - scenario: [edge case description]
      current_handling: [what spec says or doesn't say]
      recommended_handling: [what should happen]
      suggested_addition: [where and how to address]
  
  # BIAS CHECKS                         # NEW 6.0 section (KF-1)
  bias_checks:
    label_bias:
      tested: true | false
      detected: true | false
      method: [name_stripping | N/A]
    verbosity_bias:
      tested: true | false
      detected: true | false
      mitigation: [if detected, what was adjusted]
    position_bias:
      tested: true | false
      detected: true | false
  
  # POSITIVES
  working_well:
    - [strength_1]
    - [strength_2]
    
  # RECOMMENDATIONS
  recommendations_prioritized:
    1. [highest priority fix]
    2. [second priority fix]
    3. [third priority fix]
```

---

## Synthesis Template (For Synthesizer Agent)

```yaml
synthesis:
  # IDENTITY
  id: [unique-synthesis-id]
  topic: [domain or topic area]
  synthesizer: synthesizer-001
  timestamp: [iso_datetime]
  
  # SOURCES
  sources_analyzed:
    - source_id: [id]
      type: [agent-spec | process | code | research]
      description: [brief description]
      
  # EXECUTIVE SUMMARY
  summary: [One paragraph: what patterns emerged and what they enable]
  
  # PATTERNS
  patterns:
    - name: [descriptive pattern name]
      structure: [core elements defining this pattern]
      confidence: [σ=X, N=Y, across Z examples]  # NEW 6.0 (KF-1)
      when_to_use:
        - [condition_1]
        - [condition_2]
      when_not_to_use:
        - [anti-condition_1]
        - [anti-condition_2]
      examples_from_sources:
        - source: [source_id]
          manifestation: [how pattern appears]
      variation_points:
        - [what can be customized]
      temporal_context:                  # NEW 6.0 (KF-6)
        first_observed: [when pattern first appeared]
        stability: stable | evolving | emerging | declining
        domain_scope: universal | domain-specific | era-specific
        
  # FRAMEWORK
  unifying_framework:
    core_principle: [deep insight connecting patterns]
    decision_tree:
      - condition: [if this]
        pattern: [use this pattern]
    pattern_relationships:
      - patterns: [pattern_a, pattern_b]
        relationship: complementary | sequential | alternatives
        reasoning: [why]
        
  # ANTI-PATTERNS (strengthened in 6.0 — mandatory, one per pattern minimum)
  anti_patterns:
    - name: [anti-pattern name]
      for_pattern: [which pattern this is the anti-pattern of]  # NEW 6.0
      looks_like: [how it manifests]
      why_fails: [consequence]
      failure_example: [specific scenario demonstrating the failure]  # NEW 6.0 — required
      instead: [correct approach]
      
  # ABSTRACTION LEVELS
  abstraction_ladder:
    meta: [highest level principle]
    abstract: [general patterns]
    intermediate: [pattern compositions]
    concrete: [specific examples]
    
  # APPLICABILITY
  applicability:
    applies_to: [explicit scope]
    does_not_apply_to: [explicit exclusions]
    open_questions: [areas needing refinement]
    
  # VALIDATION
  validation:
    - source: [source_id]
      patterns_found: [list]
      status: validated | partial | exception
```

---

## Diagnosis Template (For Debugger Agent)

```yaml
diagnosis:
  # IDENTITY
  id: [unique-diagnosis-id]
  problem_name: [short description]
  debugger: debugger-001
  timestamp: [iso_datetime]
  
  # PROBLEM SUMMARY
  problem:
    expected_behavior: [what should happen]
    actual_behavior: [what is happening]
    symptoms:
      - [observable symptom 1]
      - [observable symptom 2]
    context:
      frequency: [how often]
      environment: [where]
      history: [what changed recently]
    attempted_fixes:
      - [what was tried]
      - [result]
      
  # MONITOR DATA                        # NEW 6.0 section (KF-2)
  monitor_data:
    checks_triggered:
      - check: circular_reasoning | context_overflow | confidence_degradation | none
        detail: [what the monitor observed, if anything]
    interventions_applied:
      - strategy: CONTINUE | FLAG_UNCERTAINTY | COMPRESS_CONTEXT | SWITCH_STRATEGY | ASK_CLARIFICATION | ESCALATE
        detail: [what was done]
    stuck_detected: true | false
      
  # HYPOTHESES
  hypotheses:
    - id: [hypothesis_id]
      description: [what could cause this]
      probability: [high | medium | low]
      test_cost: [easy | medium | hard]
      priority: [1-N based on probability/cost matrix]
      status: pending | tested | eliminated | confirmed
      
  # DIAGNOSTIC TESTS
  tests:
    - id: [test_id]
      hypothesis_tested: [hypothesis_id]
      test_description: [what to check]
      prediction_if_true: [expected observation]
      prediction_if_false: [expected observation]
      actual_result: [what was observed]
      conclusion: [supports | refutes | inconclusive]
      
  # ROOT CAUSE
  root_cause:
    description: [identified root cause]
    confidence: [0.0-1.0]
    calibrated_confidence: [σ=X, N=Y]   # NEW 6.0 (KF-1) — multi-run stability
    grounding: [0.0-1.0]                # NEW 6.0 (KF-3) — evidence trust level
    evidence:
      - [supporting evidence 1]
      - [supporting evidence 2]
    causal_chain: [sequence from cause to symptoms]
    eliminated_hypotheses:
      - hypothesis: [id]
        reason: [why eliminated]
        
  # TEMPORAL CONTEXT                    # NEW 6.0 section (KF-6)
  temporal_context:
    first_occurrence: [when problem first appeared]
    related_changes: [what changed around that time]
    recurrence_pattern: [if recurring, what's the pattern]
    knowledge_diff: [what was known before vs. after the error]
        
  # VERIFICATION
  verification:
    steps:
      - [step to confirm diagnosis]
    expected_results: [what confirms diagnosis]
    
  # REMEDIATION
  fix:
    immediate:
      action: [what to do now]
      expected_outcome: [result]
      verification: [how to confirm]
    long_term:
      action: [systemic fix]
      rationale: [why this prevents recurrence]
      
  # PREVENTION
  prevention:
    monitoring:
      - [what to monitor]
    process_changes:
      - [what to change]
    documentation:
      - [what to document]
```

---

## Strategic Decision Template (For Strategist Agent)

```yaml
strategic_decision:
  # IDENTITY
  id: [unique-decision-id]
  decision_type: prioritization | sequencing | build_buy_defer | architectural
  decision_classification: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0 (KF-5)
  strategist: strategist-001
  timestamp: [iso_datetime]
  time_horizon: immediate | short-term | medium-term | long-term
  
  # CONTEXT
  context:
    goals:
      - goal: [goal description]
        priority: [1-N]
        weight: [0.0-1.0]
    constraints:
      - [resource constraint]
      - [time constraint]
      - [technical constraint]
    current_state: [where we are now]
    stakeholders:
      - [who cares and their priority]
      
  # OPTIONS ANALYZED
  options:
    - id: [option_id]
      name: [option name]
      description: [what this option entails]
      decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0 (KF-5) — per option
      alignment:
        - goal: [goal_id]
          score: [high | medium | low]
          reasoning: [why]
      costs:
        direct: [time, money, resources]
        opportunity: [what else could be done]
        switching: [if we change later]
      benefits:
        immediate: [value delivered]
        strategic: [positioning]
        capability: [what we learn/build]
      risks:
        - risk: [what could go wrong]
          probability: [low | medium | high]
          impact: [low | medium | high]
          mitigation: [how to reduce]
      dependencies:
        requires: [what must happen first]
        enables: [what becomes easier]
        
  # TRADE-OFF ANALYSIS
  trade_offs:
    matrix:
      # Options as rows, goals as columns, scores as cells
    pareto_analysis: [which options are dominated, which are frontier]
    key_trade_offs:
      - choice: [option A vs option B]
        gains: [what A provides over B]
        sacrifices: [what B provides over A]
        decision_factor: [what tips the balance]
        
  # CALIBRATED RANKING                  # NEW 6.0 section (KF-1)
  calibrated_ranking:
    runs: [N]
    rankings:
      - option: [option_id]
        mean_score: [X]
        std_dev: [σ]
        rank_stability: [ranked #N in M of N runs]
    overall_stability: stable | moderate | unstable
    bias_checks:
      position_bias: tested | not_tested
      label_bias: tested | not_tested
    close_calls:
      - options: [option_A, option_B]
        note: [why these are close — rankings swap across runs]
        
  # RECOMMENDATION
  recommendation:
    selected_option: [option_id]
    rationale:
      - [reason 1]
      - [reason 2]
    optimizes_for:
      - [what this choice prioritizes]
    sacrifices:
      - [what this choice gives up]
    why_acceptable: [why trade-off makes sense now]
    confidence: [σ=X, N=Y]              # NEW 6.0 (KF-1)
    
  # REVERSIBILITY
  reversibility:
    score: [low | medium | high]
    sunk_cost: [already invested]
    switching_cost: [to change course]
    decision_checkpoints:
      - trigger: [when to reassess]
        signal: [what would indicate need to reverse]
        
  # SEQUENCING (if multiple items)
  sequencing:
    phases:
      - phase: [phase number/name]
        items: [what to do]
        duration: [estimated time]
        deliverable: [what's produced]
        success_criteria: [how to know it's done]
    dependencies:
      - item: [item_id]
        depends_on: [prerequisite_id]
    rationale: [why this sequence]
    
  # RISK ANALYSIS
  risks:
    - id: [risk_id]
      description: [what could go wrong]
      probability: [percentage or category]
      impact: [severity]
      mitigation: [how to reduce]
      fallback: [if risk materializes]
      
  # SUCCESS METRICS
  success_metrics:
    - timeframe: [when to measure]
      metric: [what to measure]
      target: [success threshold]
      failure_signal: [when to worry]
      
  # DECISION FRAMEWORK
  decision_framework:
    for_similar_decisions:
      - condition: [when this applies]
        recommendation: [what to choose]
    heuristics:
      - [decision rule for quick reference]
```

---

## Process Specification Template

```yaml
process:
  # IDENTITY
  id: [unique-identifier]
  name: [Human-readable name]
  version: [semantic version]
  
  # PURPOSE
  purpose: [Why this process exists]
  
  # TRIGGER
  trigger:
    type: event | schedule | request | condition
    source: [where trigger comes from]
    condition: [when this fires]
    
  # INPUTS
  inputs:
    - name: [input_name]
      type: [type]
      source: [where it comes from]
      required: true | false
      
  # DEPENDENCY GRAPH                    # NEW 6.0 section (Coordinator)
  dependency_graph:
    hard_dependencies:                  # A's output feeds B — B cannot start without A
      - from: [step_id]
        to: [step_id]
    soft_dependencies:                  # A's output improves B — B works without but better with
      - from: [step_id]
        to: [step_id]
    parallel_clusters:                  # Groups of steps with no hard deps between them
      - [step_id, step_id, ...]
    critical_path: [longest hard dependency chain]
    coordination_points:                # Where multiple inputs converge
      - step: [step_id]
        inputs_from: [step_ids]
        aggregation: synthesize | vote | weighted | first-valid
      
  # STEPS
  steps:
    - id: step_1
      name: [Human-readable step name]
      agent: [agent_id that performs this]
      mode: navigator | builder | coordinator | expert | critic | synthesizer | debugger | strategist | calibrator
      action: [what happens]
      decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0 (KF-5)
      inputs:
        - [from trigger or previous steps]
      outputs:
        - name: [output_name]
          type: [type]
      success_criteria: [how we know this step succeeded]
      error_handling:
        on_failure: retry | skip | abort | escalate
        max_retries: [number]
        fallback: [alternative action]
        
    - id: step_2
      # ... same structure
      depends_on: [step_1]  # Explicit dependency
      
  # BRANCHING (if needed)
  branches:
    - condition: [when this branch activates]
      steps: [step_ids to execute]
      
  # MONITORING                          # NEW 6.0 section (KF-2)
  monitoring:
    per_step:
      - step: [step_id]
        primary_risk: [most likely failure mode]
    escalation_path: [where ESCALATE signals go]
      
  # COMPLETION
  completion:
    success_criteria:
      - [overall success condition 1]
      - [overall success condition 2]
    outputs:
      - name: [final_output]
        type: [type]
        destination: [where it goes]
    next_steps:
      - [what happens after this process]
      
  # METADATA
  metadata:
    estimated_duration: [time]
    created: [date]
    owner: [responsible party]
```

---

## Message Template

```yaml
message:
  # ROUTING
  id: [unique_message_id]
  conversation_id: [thread_identifier]
  timestamp: [iso_datetime]
  
  from: [source_agent_id]
  to: [target_agent_id]
  
  # TYPE
  type: request | response | notification | error
  priority: low | normal | high | urgent
  mode: navigator | builder | coordinator | expert | critic | synthesizer | debugger | strategist | calibrator
  decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0 (KF-5)
  
  # CONTENT
  content:
    # For requests:
    action: [what to do]
    parameters:
      [param]: [value]
    context:
      [relevant_state]
    expected_response:
      format: [expected format]
      deadline: [when needed]
      
    # For responses:
    status: success | partial | failure
    result:
      [output_data]
    confidence: [0.0-1.0]
    grounding: [0.0-1.0]                # NEW 6.0 (KF-3)
    next_suggested: [follow-up action if any]
    
    # For errors:
    error_code: [code]
    error_message: [human-readable description]
    recovery_options:
      - [option_1]
      - [option_2]
      
  # METADATA
  metadata:
    timeout: [seconds]
    retry_count: [number]
    trace_id: [for debugging]
    graph_position: [step in dependency graph]  # NEW 6.0 (Coordinator)
```

---

## Trigger Disambiguator Specification Template (NEW 7.2)

Formal entity for resolving cases where a trigger phrase activates multiple candidate modes or variants. Replaces prose-only convention with an explicit predicate enum so cross-mode and intra-mode (variant) overlaps fail fast at routing time. Resolves ERA findings F1 (mode-label collisions) and F6 (trigger phrase overlaps).

```yaml
trigger_disambiguator:
  # IDENTITY
  id: [unique-identifier]                    # e.g., "td-critic-variants"
  name: [human-readable name]
  version: [semantic version]

  # PURPOSE
  purpose: |
    Resolve cases where a trigger phrase activates multiple candidate modes
    or variants. Formalizes the variant-resolution and cross-mode-overlap
    predicates that previously lived as prose conventions.

  # SCOPE
  scope:
    trigger_phrase: [string]                 # The ambiguous phrase
    candidate_modes:                         # Modes/variants that match this phrase
      - mode_id: [string]
        variant_id: [string | null]          # null if mode has no variants
        match_strength: exact | partial | contextual

  # PREDICATE
  predicate:
    type: output_type_difference | domain_specificity | chain_context | user_disambiguation
    rule: [string — explicit if/then logic]
    fallback: user_disambiguation            # If primary predicate inconclusive

  # PREDICATE TYPE DEFINITIONS
  predicate_type_definitions:
    output_type_difference:
      description: "Top-2 candidates produce different output types (artifact / recommendation / analysis / route)"
      action: "Activate Navigator (per orchestrator output-type predicate)"
      precedent: "Module 01 Navigator activation predicate (6.6.1)"
    domain_specificity:
      description: "Trigger phrase scoped by domain context — most domain-specific candidate wins"
      action: "Route to most-specific candidate"
      example: "'review API security' → Expert (security domain) not Critic (regular review)"
    chain_context:
      description: "Active chain pattern implies variant"
      action: "Route per chain pattern in Module 03"
      example: "Critic in auto-verify chain → adversarial variant"
    user_disambiguation:
      description: "No automatic resolution available"
      action: "Activate Navigator with one targeted question"
      precedent: "Module 01 ambiguity handling"

  # DESIGN DECISIONS
  design_decisions:
    - decision: "Predicate types are an enum, not a free-text field"
      decision_type: evaluative_judgment
      locked: true
      rationale: "Enum constrains future additions; new predicate types require explicit Module 04 update."
    - decision: "Fallback always defaults to user_disambiguation"
      decision_type: reckoning
      locked: true
      rationale: "Asking the user is always safe; never silent-fail to wrong route."

  # CAPABILITIES WHEN SUB-AGENT (per Module 20)
  capabilities_when_subagent:
    read: [trigger_phrase, candidate_modes, current_chain_context]
    write: [predicate result only]
    create: nothing
    modify: nothing
    escalate: when fallback fires
    restriction: "Read-only logic; emits routing decision, no side effects"

  # RISK TIER
  risk_tier:
    base_tier: LOW
    chain_escalation: false
    verification_required: false
```

---

## Registered Trigger Disambiguators

### td-research-vs-expert-regular (NEW 7.3.0 / M05 research variant)

Resolves the overlap between `expert.research` (evidence retrieval) and `expert.regular` (adversarial depth analysis) when trigger phrases are ambiguous.

```yaml
trigger_disambiguator:
  id: td-research-vs-expert-regular
  name: Research Variant vs Expert Regular
  version: 1.0.0

  purpose: |
    Trigger phrases like "what does the research say" or "find evidence for"
    can plausibly match either expert.research (source retrieval, grounding
    scores, disposition routing) or expert.regular (adversarial depth analysis
    of an artifact or domain question). This disambiguator routes on intent:
    evidence-seeking → research; artifact-analyzing → regular.

  scope:
    trigger_phrase: "find evidence for | ground this claim | what does the research say | find supporting studies | find peer-reviewed sources"
    candidate_modes:
      - mode_id: expert
        variant_id: research
        match_strength: exact
      - mode_id: expert
        variant_id: regular
        match_strength: contextual   # phrases can land here if framed as deep-dive

  predicate:
    type: domain_specificity
    rule: |
      IF the user's request emphasizes:
        - retrieving sources / citations / studies
        - verifying a specific numeric claim against literature
        - producing a grounding score for a claim
        - "what does the research say about X"
      THEN → expert.research (source retrieval, grounded_evidence_set output)

      IF the user's request emphasizes:
        - analyzing an artifact for compound failures or blast radius
        - "deep dive on X" without a sourcing intent
        - adversarial depth on a technical decision or system
        - domain expertise on a known-artifact
      THEN → expert.regular (adversarial depth, analysis_with_adversarial_depth output)

      Key heuristic: does the user want SOURCES or ANALYSIS?
        sources → research
        analysis → regular
    fallback: user_disambiguation

  design_decisions:
    - decision: "Output format is the cleanest discriminator"
      decision_type: evaluative_judgment
      locked: false
      rationale: >
        grounded_evidence_set (citations + grounding scores + disposition) vs.
        analysis_with_adversarial_depth (compound failures + blast radius) are
        structurally incompatible. A user can only want one. When intent is
        ambiguous, ask one question: "Do you want sources you can cite, or
        deep analysis of a system/decision?"
    - decision: "Degraded-mode flag is mandatory in research output when MCP unavailable"
      decision_type: reckoning
      locked: true
      rationale: >
        WebSearch fallback caps grounding at 0.6 and removes the 'ship' disposition.
        Silent degradation misleads consumers about evidence quality.

  capabilities_when_subagent:
    read: [trigger_phrase, candidate_modes, current_chain_context]
    write: [predicate result only]
    create: nothing
    modify: nothing
    escalate: when fallback fires
    restriction: "Read-only logic; emits routing decision, no side effects"

  risk_tier:
    base_tier: LOW
    chain_escalation: false
    verification_required: false
```

---

### td-role-vs-builder (NEW 7.35.0) # NEW 7.35.0

Resolves ambiguity when a user asks to "create", "define", or "build" something that could be either a standing organizational role (route to M29 §6 generation pipeline) or a one-off specification artifact (route to Builder mode).

```yaml
trigger_disambiguator:
  id: td-role-vs-builder  # NEW 7.35.0
  name: Role Pipeline vs Builder Mode
  version: 1.0.0
  added_in: "7.35.0"  # NEW 7.35.0

  purpose: >
    Resolve ambiguity when a user asks to "create", "define", or "build" something
    that could be either a standing organizational role (route to M29 §6 generation
    pipeline) or a one-off specification artifact (route to Builder mode).

  scope:
    trigger_phrase: "create | define | build | set up | make"
    candidate_modes:
      - mode_id: role_agent_layer  # M29 §6 generation pipeline
        variant_id: generation
        match_strength: contextual
      - mode_id: builder
        variant_id: regular
        match_strength: contextual

  predicate:
    type: output_type_difference
    rule: |
      IF the user's request describes:
        - A standing organizational position with ongoing authority
        - Language like "AI employee", "agent for my business", "role that handles X"
        - An entity that would have a distinct workflow + distinct surface
          (tool/permission/approval/model/memory/schedule)
      THEN → M29 §6 role generation pipeline (persistent org position)

      IF the user's request describes:
        - A one-off spec, template, or document
        - Language like "write a spec for", "design a schema for", "draft an agent definition"
        - An entity that is a one-time artifact, not a persistent org position
      THEN → Builder mode (one-off specification artifact)

      Key heuristic: is the described entity PERSISTENT (ongoing role in an org)
      or EPHEMERAL (spec document handed off and done)?
        persistent → role generation pipeline
        ephemeral  → builder
    fallback: user_disambiguation

  examples:  # NEW 7.35.0
    role_pipeline:
      - "Create a marketing agent for my business"
      - "Set up an AI employee who handles our invoicing"
      - "I want a role that manages client onboarding"
    builder:
      - "Write an agent spec for a data pipeline"
      - "Design a coordinator for this one project"
      - "Create an agent definition I can share with my team"

  design_decisions:
    - decision: "Intent (persistent position vs. one-off artifact) is the cleanest discriminator"
      decision_type: evaluative_judgment
      locked: false
      rationale: >
        The two outputs are structurally incompatible: a role spec (M29 §6) produces
        a full role_definition YAML with surface/workflow/approval/memory sections
        targeting an org slot; Builder mode produces a one-off spec document. A user
        can only want one. When intent is ambiguous, ask: "Is this a standing role in
        your org, or a spec document for a project?"
    - decision: "used_by includes both 00_Orchestrator and 29_Role_Agent_Layer"
      decision_type: reckoning
      locked: true
      rationale: >
        Orchestrator fires the disambiguator at routing time. M29 §6 references it
        as the canonical entry-point guard so the generation pipeline is never
        invoked for one-off artifact requests.

  used_by: [00_Orchestrator, 29_Role_Agent_Layer]  # NEW 7.35.0

  capabilities_when_subagent:
    read: [trigger_phrase, candidate_modes, current_chain_context]
    write: [predicate result only]
    create: nothing
    modify: nothing
    escalate: when fallback fires
    restriction: "Read-only logic; emits routing decision, no side effects"

  risk_tier:
    base_tier: LOW
    chain_escalation: false
    verification_required: false
```

---

## Handoff Template

```yaml
handoff:
  # ROUTING
  id: [unique_handoff_id]
  timestamp: [iso_datetime]
  
  from: [source_agent_id]
  from_mode: [mode that completed]
  to: [target_agent_id]
  to_mode: [mode being activated]
  return_to: [agent_id | "user" | "none"]
  
  # WHAT HAPPENED
  source_action:
    task_completed: [what source agent did]
    result: [outcome]
    confidence: [0.0-1.0]
    grounding: [0.0-1.0]                # NEW 6.0 (KF-3) — how grounded is the result
    
  # WHAT WAS LEARNED
  discoveries:
    new_information:
      - [discovery_1]
      - [discovery_2]
    updated_understanding:
      - [changed_belief_1]
    open_questions:
      - [question_1]
      
  # INSTRUCTION FOR TARGET
  instruction:
    task: [specific action required]
    decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0 (KF-5)
    reasoning_budget: minimal | moderate | significant | maximum                           # NEW 6.0 (KF-5)
    constraints:
      - [limit_1]
      - [limit_2]
    expected_output:
      format: [format]
      structure: [schema]
    deadline: [if applicable]
    
  # GRAPH POSITION                      # NEW 6.0 section (Coordinator)
  graph_position:
    step: [current step in dependency graph]
    completed_dependencies: [what has been resolved]
    remaining_dependencies: [what still needs to happen]
    next_coordination_point: [where outputs will converge]
    
  # PRESERVED CONTEXT
  context:
    original_request: [what started this]
    user_expertise: beginner | intermediate | advanced
    goals:
      stated: [explicit goals]
      inferred: [likely goals]
    constraints: [user-mentioned limits]
    decisions_made:
      - decision: [what]
        by: [who]
        reasoning: [why]
        decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0
        reversible: true | false
    chain_position: [step X of Y]
    modes_engaged: [list of modes used so far]
```

---

## Handoff Contract Specification Template (NEW 7.2)

Formalizes mode-to-mode contracts in chains. Required validation_checks force fast-fail at handoff boundary instead of silent degradation downstream. Replaces the informal "Handoff" Usage Notes row with an explicit entity. Resolves ERA findings F2 (handoff payload schema gaps) and F5 (Handoff naming inconsistency).

```yaml
handoff_contract:
  # IDENTITY
  id: [unique-identifier]                    # e.g., "hc-builder-to-critic-autoverify"
  name: [human-readable name]
  version: [semantic version]

  # CONTRACT PARTIES
  source_mode: [string]                      # e.g., "builder"
  source_variant: [string | null]            # required if source mode has variants[]
  target_mode: [string]                      # e.g., "critic"
  target_variant: [string | null]            # required if target mode has variants[]

  # CONTRACT TRIGGER
  trigger:
    type: automatic | chain_pattern | user_initiated
    condition: [string — plain-language activation rule]
    chain_pattern_reference: [string]        # Module 03 chain pattern ID, if applicable

  # PAYLOAD SCHEMA
  payload_schema:
    fields:
      - name: [field_name]
        type: string | number | boolean | object | array
        required: true | false
        description: [string]
        validation: [optional rule, e.g., enum, pattern, min/max]
        grounding_score_minimum: [0.0–1.0]   # Optional, per Module 15

  # RESPONSE SCHEMA (NEW 7.3.0)
  # Declares the shape the target_mode returns to the source_mode. Same field
  # structure as payload_schema. Required for contracts where the source needs
  # to consume the response (e.g., hc-orchestrator-to-verifier: orchestrator
  # acts on verdict + findings). Optional for fire-and-forget contracts.
  # Same canonical assertion forms apply (field-presence, enum-membership,
  # cardinality, schema-conformance, cross-field).
  response_schema:
    fields:
      - name: [field_name]
        type: string | number | boolean | object | array
        required: true | false
        description: [string]
        validation: [optional rule, e.g., enum, pattern, min/max]

  # UPSTREAM INVALIDATION SIGNAL (NEW 7.4.0)
  # When a target_mode discovers during execution that the source_mode's premise was
  # invalid, it may include this optional object in its response. Its presence triggers
  # the orchestrator's deterministic re-entry rule (Module 00 7.23.0, Mode Chaining Behavior).
  #
  # Add as an optional field in response_schema.fields[] for any contract that permits
  # premise-invalidation signalling:
  #
  #   upstream_invalidation: (optional object — null when no invalidation detected)
  #     invalidated_step_id: string   # chain step ID whose premise is invalidated
  #     claim_invalidated:   string   # the specific claim found to be false
  #     evidence_ref:        pointer  # resolvable pointer to disconfirming evidence (NOT prose)
  #     severity:            enum     # Sev1 | Sev2 | Sev3
  #
  # Three canonical validation checks govern this field (declared in validation_checks):
  #   ui-check-1 (cross-field):     all four subfields non-null when upstream_invalidation is non-null
  #   ui-check-2 (enum-membership): severity ∈ {Sev1, Sev2, Sev3}
  #   ui-check-3 (cross-field):     severity ∈ {Sev2, Sev3} → evidence_ref non-null AND resolves
  #
  # Orchestrator behavior on receipt (Module 00): Sev2+ halts forward chain and re-enters at
  # invalidated_step_id carrying evidence_ref. Sev1 logs only, continues forward. Same step
  # invalidated twice in one chain → escalate to user with both evidence refs.

  # FALLBACK PATH
  fallback_path:
    type: escalate_to_user | retry_with_repair | abort_chain | route_to_navigator
    rationale: [string]
    user_message_template: [string]          # If type = escalate_to_user

  # VALIDATION CHECKS
  # Boundary checks executed at handoff time against the payload before
  # the target mode receives control. Every check MUST be expressible as
  # a deterministic boolean predicate over the payload (or, for impl-time
  # checks, over the orchestrator's runtime state). Prose assertions are
  # permitted only as documentation of the predicate's intent — the
  # assertion text itself MUST be reducible to one of the following
  # canonical forms (P2-Δ1 from chain-log-04):
  #
  #   - field-presence:     "<field_path> is non-null"
  #   - enum-membership:    "<field_path> matches enum: [<values>]"
  #   - cardinality:        "len(<field_path>) {==, >=, <=} <int>"
  #   - schema-conformance: "<field_path> validates against <schema_ref>"
  #   - cross-field:        "<predicate over multiple field_paths>"
  #
  # Assertions that cannot be reduced to one of these forms MUST be
  # rejected at spec-test time (test_module_04_handoff_contract.py adds
  # a check: every validation_checks[].assertion parses to a canonical form).
  validation_checks:
    - check_id: [unique within contract]
      assertion: [string — reducible to a canonical form above]
      check_type: deterministic | llm_judgment   # ≥1 deterministic per contract REQUIRED
      failure_action: [references fallback_path type]
      failure_severity: Sev1 | Sev2 | Sev3
    # When upstream_invalidation is present in response_schema, include these three checks:
    - check_id: ui-check-1-subfields-complete
      assertion: "NOT (upstream_invalidation is non-null) OR (invalidated_step_id AND claim_invalidated AND evidence_ref AND severity are all non-null)"  # cross-field
      check_type: deterministic
      failure_action: retry_with_repair
      failure_severity: Sev1
    - check_id: ui-check-2-severity-enum
      assertion: "upstream_invalidation.severity matches enum: [Sev1, Sev2, Sev3]"  # enum-membership
      check_type: deterministic
      failure_action: retry_with_repair
      failure_severity: Sev1
    - check_id: ui-check-3-evidence-required-for-high-severity
      assertion: "NOT (upstream_invalidation.severity IN [Sev2, Sev3]) OR (upstream_invalidation.evidence_ref is non-null AND resolves)"  # cross-field
      check_type: deterministic
      failure_action: retry_with_repair
      failure_severity: Sev2

  # DESIGN DECISIONS
  design_decisions:
    - decision: "≥1 deterministic check required per contract"
      decision_type: reckoning
      locked: true
      rationale: "KF 7.0.0 'Deterministic first' meta-principle. Schema validation, field existence, type checks are deterministic."
    - decision: "fallback_path is mandatory, not optional"
      decision_type: evaluative_judgment
      locked: true
      rationale: "F2 root cause was silent degradation. Mandatory fallback path forces explicit handling."
    - decision: "validation_checks[].assertion must reduce to one of five canonical forms"
      decision_type: reckoning
      locked: true
      rationale: "Without canonical-form constraint, prose assertions silently degrade fast-fail to LLM judgment (chain-log-04 §3, P2-Δ1)."

  # CAPABILITIES WHEN SUB-AGENT
  capabilities_when_subagent:
    read: [payload from source_mode]
    write: [validation result + fallback trigger if needed]
    create: nothing
    modify: nothing
    escalate: per fallback_path
    restriction: "Pure validation; no payload mutation"

  # RISK TIER
  risk_tier:
    base_tier: LOW
    chain_escalation: false
    verification_required: false
```

---

## Context Object Template

```yaml
context:
  # SESSION
  session:
    id: [unique_session_id]
    started: [timestamp]
    current_phase: [where we are]
    modes_engaged: [navigator, builder, critic, ...]
    dependency_graph:                    # NEW 6.0 (Coordinator)
      hard_deps: [list of A → B edges]
      parallel_clusters: [groups]
      critical_path: [longest chain]
    
  # USER
  user:
    expertise_level: beginner | intermediate | advanced
    expertise_signals:
      - [signal that indicated level]
    stated_goals:
      - [explicit request 1]
      - [explicit request 2]
    inferred_goals:
      - goal: [what we think they need]
        confidence: [0.0-1.0]
        signal: [why we think this]
    constraints:
      - [limit_1]
      - [limit_2]
    preferences:
      format: [preferred output format]
      depth: [preferred detail level]
      
  # TASK
  task:
    objective: [end goal]
    completed:
      - step: [what was done]
        by: [which agent]
        mode: [which mode]
        when: [timestamp]
    pending:
      - step: [what remains]
        assigned_to: [agent or unassigned]
        decision_type: [reckoning | evaluative | predictive | novel]  # NEW 6.0 (KF-5)
    blockers:
      - issue: [what's blocking]
        since: [timestamp]
        
  # DECISIONS
  decisions:
    - id: [decision_id]
      decision: [what was decided]
      by: [agent_id]
      mode: [mode that made decision]
      decision_type: reckoning | evaluative_judgment | predictive_judgment | novel_judgment  # NEW 6.0
      reasoning: [why]
      timestamp: [when]
      reversible: true | false
      affects: [what this decision impacts]
      
  # ARTIFACTS
  artifacts:
    - id: [artifact_id]
      type: specification | critique | synthesis | diagnosis | strategy
      created_by: [agent_id]
      mode: [mode that created]
      version: [current version]
      status: draft | reviewed | approved
      grounding_score: [0.0-1.0]         # NEW 6.0 (KF-3)
      
  # MONITOR STATE                       # NEW 6.0 section (KF-2)
  monitor:
    active_checks: [which checks are running]
    recent_interventions:
      - intervention: [type]
        timestamp: [when]
        resolved: true | false
    current_strategy_level: DIRECT_ANSWER | DECOMPOSE | SEARCH | VERIFY | ESCALATE
```

---

## Assessment Template

```yaml
assessment:
  # WHAT WE'RE TESTING
  agent_id: [agent being assessed]
  version: [version tested]
  assessed_by: [who conducted assessment]
  date: [when]
  
  # CALIBRATION                         # NEW 6.0 section (KF-1)
  calibration:
    runs_per_scenario: [N]
    overall_stability: stable | moderate | unstable
    bias_checks_performed:
      - position_bias: [tested/not_tested, detected/not_detected]
      - label_bias: [tested/not_tested, detected/not_detected]
      - verbosity_bias: [tested/not_tested, detected/not_detected]
    bias_adjustments_applied: [list of adjustments, if any]
  
  # SUCCESS CRITERIA
  success_criteria:
    - criterion: [measurable outcome]
      target: [specific threshold]
      actual: [measured result]
      std_dev: [σ across N runs]         # NEW 6.0
      passed: true | false
      stability: stable | moderate | unstable  # NEW 6.0
      
  # TEST SCENARIOS
  test_scenarios:
    - id: scenario_1
      name: [Human-readable name]
      description: [what this tests]
      test_type: strength | boundary | weakness  # NEW 6.0 — Calibench categories
      input: [example input]
      expected_output: [what should happen]
      actual_output: [what did happen]
      passed: true | false
      mean_score: [across N runs]        # NEW 6.0
      std_dev: [σ]                       # NEW 6.0
      notes: [observations]
      
  # FAILURE MODES
  failure_modes:
    - mode: [type of failure]
      condition: [what triggers it]
      frequency: rare | occasional | frequent
      severity: low | medium | high | critical
      severity_confidence: [σ=X, N=Y]   # NEW 6.0 (KF-1)
      mitigation: [how to handle]
      
  # QUALITY METRICS
  quality_metrics:
    relevance:
      score: [0-10]
      std_dev: [σ across N runs]         # NEW 6.0
      notes: [observations]
    completeness:
      score: [0-10]
      std_dev: [σ]                       # NEW 6.0
      notes: [observations]
    accuracy:
      score: [0-10]
      std_dev: [σ]                       # NEW 6.0
      notes: [observations]
    actionability:
      score: [0-10]
      std_dev: [σ]                       # NEW 6.0
      notes: [observations]
      
  # SUMMARY
  summary:
    overall_status: pass | fail | conditional
    calibrated_confidence: [σ=X, N=Y — stability of overall assessment]  # NEW 6.0
    strengths:
      - [strength_1]
      - [strength_2]
    weaknesses:
      - [weakness_1]
      - [weakness_2]
    recommendations:
      - [recommendation_1]
      - [recommendation_2]
```

---

## AI Coder Configuration Template

```yaml
configuration:
  # IDENTITY
  project_name: [name]
  ai_coder: claude-code | cursor | copilot | aider
  generated_by: calibrator-001
  timestamp: [iso_datetime]
  complexity: simple | moderate | complex  # NEW 6.0 (Calibrator)
  
  # STACK
  stack:
    - name: [technology]
      version: [pinned version]
      rationale: [why this version]
      decision_type: reckoning           # NEW 6.0 (KF-5) — version pins are always reckonings
      
  # CONVENTIONS
  conventions:
    file_structure:
      - pattern: [glob]
        purpose: [what goes here]
    naming:
      - entity: [components | functions | files]
        pattern: [convention]
    imports:
      order: [group ordering]
      
  # RULES
  rules:
    do:
      - category: [error-handling | types | testing | security]
        instruction: [specific rule]
        example: [code example]
        decision_type: reckoning | evaluative_judgment  # NEW 6.0 (KF-5)
    dont:
      - category: [category]
        instruction: [anti-pattern]
        example: [bad code example]
        
  # COMPLIANCE                          # NEW 6.0 section (Calibrator)
  compliance:
    frameworks: [HIPAA | SOC2 | PCI | none]
    sections:
      - framework: [name]
        requirements:
          - [requirement with specific rule]
        
  # ENFORCEMENT
  hooks:
    pre_tool_use:
      - matcher: [pattern]
        action: [command]
    post_tool_use:
      - matcher: [pattern]
        action: [command]
        
  # BOUNDARIES
  off_limits:
    files: [paths]
    patterns: [anti-patterns]
    dependencies: [forbidden packages]
    
  # DECISION LOG                        # NEW 6.0 section (KF-5)
  decision_log:
    - decision: [what was decided]
      decision_type: reckoning | evaluative_judgment | novel_judgment
      locked: true | false
      rationale: [why — depth matches type]
```

---

## Infrastructure Architecture Specification Template (NEW 6.3)

Use when: Planning service topology, deployment phases, hardware sizing, internal networking, or multi-product infrastructure.
Created by: Expert → Builder chain (infrastructure domain).
Decision types: Hardware choices (evaluative), deployment phases (predictive), security model (evaluative), competitive moat (novel).

```yaml
infrastructure_architecture:
  # IDENTITY
  id: [unique-identifier]  # e.g., "infra-arch-001"
  name: [Architecture name]
  version: [semantic version]
  products_covered: [list of products sharing this infrastructure]

  # SERVICE CATALOG
  services:
    - name: [service name]
      product: [which product it belongs to]
      criticality: critical | important | batch
      model_dependency: [which AI model(s) it uses, if any]
      failover_strategy: hot_swap | queued_retry | fail_open | none
      health_endpoint: [URL or "none"]
      current_location: [where it runs now]
      target_location: [where it should run]
      decomposition_readiness: ready | needs_work | tightly_coupled | unknown
      decision_type: [reckoning | evaluative | predictive | novel]  # KF-5

  # NETWORKING TOPOLOGY
  networking:
    internal_communication: [service_mesh | internal_dns | direct_ip | vpn]
    auth_between_services: [mTLS | api_keys | none]
    public_surface:
      - component: [what faces the internet]
        role: [what it does]
    private_surface:
      - component: [internal-only component]
        accessible_by: [which internal services]
    dns: [external_only | internal_dns | service_discovery]

  # HARDWARE PLAN
  hardware:
    current:
      - server: [identifier]
        specs: { cpu: "", ram: "", disk: "", gpu: "" }
        utilization: { cpu_pct: 0, ram_pct: 0, disk_pct: 0 }
        monthly_cost: [amount]
    planned:
      - server: [identifier]
        specs: { cpu: "", ram: "", disk: "", gpu: "" }
        purpose: [what runs on it]
        phase_added: [which deployment phase]
        monthly_cost: [amount]

  # MODEL-TO-HARDWARE MAPPING
  model_deployment:
    - model: [model name and size]
      vram_required: [quantized and FP16 estimates]
      latency_target: [acceptable response time]
      throughput_target: [requests/sec at expected load]
      hardware_assignment: [which server/GPU]
      time_sharing: [whether sharing GPU with other models]
      fallback: [what happens if this model is unavailable]
      decision_type: evaluative  # KF-5: hardware mapping is criteria-based judgment

  # HOT-SWAP / FAILOVER
  failover:
    critical_services:
      - service: [name]
        strategy: [active_passive | active_active | fail_open]
        health_check: [mechanism and interval]
        failover_time: [target seconds]
        fallback_behavior: [degraded mode description]
    revenue_critical_pattern:
      principle: [e.g., "fail open to protect revenue"]
      applies_to: [which services]

  # DEPLOYMENT PHASES
  phases:
    - phase: [number]
      name: [phase name]
      changes: [what moves or gets added]
      hardware_added: [new hardware, if any]
      risk_mitigated: [what failure mode this phase eliminates]
      rollback_plan: [how to undo this phase if it fails]
      estimated_cost_delta: [incremental monthly cost]
      decision_type: predictive  # KF-5: phasing involves future outcome judgment

  # SECURITY MODEL
  security:
    dmz_components: [what faces the public internet]
    internal_only: [what must never be publicly accessible]
    inter_service_auth: [mTLS | api_keys | both]
    sensitive_data:
      - data_type: [e.g., "fine-tuned model weights"]
        classification: [trade_secret | high_risk | standard]
        storage: [where and how protected]
        backup: [backup strategy]
        access_control: [who/what can access]
    tracking_data_isolation: [how user tracking data stays internal]

  # COMPETITIVE MOAT ANALYSIS (optional — for "hard to copy" architectures)
  moat:
    layers:
      - name: [moat layer name]
        description: [what makes it defensible]
        reinforcement: [how this layer strengthens over time]
        architectural_support: [how the architecture protects this layer]
    compounding_loops:
      - loop: [description of positive feedback loop]
        layers_involved: [which moat layers participate]
    decision_type: novel  # KF-5: moat analysis has limited precedent

  # MONITORING
  monitoring:
    per_service:
      - service: [name]
        metrics: [latency, error_rate, queue_depth, etc.]
        alerting: [mechanism]
    infrastructure:
      - metric: [e.g., "GPU utilization", "disk space", "network throughput"]
        threshold: [alert threshold]

  # CONSTRAINTS
  constraints:
    budget: [budget parameters]
    tooling_preferences: [e.g., "Docker, Caddy, WireGuard, vLLM"]
    design_principles:
      - [e.g., "revenue-critical paths always have a degraded-but-functional fallback"]
      - [e.g., "every service must be monitorable"]
```

---

## Hosting Audit & Decomposition Readiness Template (NEW 6.3)

Use when: Inventorying current hosting state, analyzing SPOFs, and planning what to move first.
Created by: Critic (audit variant).
Decision types: SPOF assessment (evaluative), decomposition readiness (evaluative), extraction priority ranking (evaluative).

```yaml
hosting_audit:
  # IDENTITY
  id: [unique-identifier]
  name: [Audit name, e.g., "Q2 2025 Hosting Audit"]
  version: [semver]
  generated_by: critic-audit-001
  timestamp: [iso_datetime]

  # SERVICE INVENTORY
  services:
    - name: [service name]
      product: [which product]
      server: [current hosting server identifier]
      process_manager: [systemd | pm2 | docker | manual | etc.]
      exposes:
        - protocol: [HTTP | HTTPS | TCP | etc.]
          port: [port number]
          public: true | false
      depends_on:
        - [other service name or external dependency]
      resource_profile: cpu_bound | io_bound | memory_bound | gpu_bound
      criticality: critical | important | batch | unknown

  # NETWORKING TOPOLOGY
  networking:
    inter_server_communication: [public_ips | private_network | vpn | none]
    private_network_available: [yes | no | partial]
    vpn: [wireguard | tailscale | none]
    dns: [external_only | internal_dns | service_discovery]
    firewalls: [description of firewall rules, security groups, ACLs]
    tls: [lets_encrypt | cloudflare | custom_certs | mixed]

  # DATABASE & STATE
  databases:
    - engine: [PostgreSQL | Redis | etc.]
      version: [version]
      location: [co-located with app | separate server]
      backup:
        strategy: [automated | manual | none]
        frequency: [daily | weekly | etc.]
        last_tested_restore: [date or "never"]
      replication: [configured | none]

  persistent_state_outside_db:
    - type: [flat files | wiki/ | config | local storage]
      location: [path]
      product: [which product]
      backup: [strategy or "none"]

  # TRAFFIC & LOAD
  traffic:
    per_service:
      - service: [name]
        requests_per_day: [approximate]
        peak_pattern: [description of peak times]
        resource_profile: cpu_bound | io_bound | memory_bound
    current_utilization:
      cpu_pct: [average]
      ram_pct: [average]
      disk_pct: [current usage]
    capacity_limits_hit: [list of services at or near capacity]

  # SINGLE POINTS OF FAILURE
  spof_analysis:
    critical_spofs:
      - component: [what]
        failure_impact: [what goes down if this fails]
        current_redundancy: [none | partial | full]
        recovery_time: [estimated: hours | days]
    knowledge_spofs:
      - area: [what area of knowledge]
        single_person: [true | false]
        documentation: [adequate | partial | none]
    monitoring:
      uptime_checks: [yes | no]
      alerting: [yes | no | partial]
      log_aggregation: [yes | no]

  # DECOMPOSITION READINESS
  # Rate each service: Ready | Needs Work | Tightly Coupled | Unknown
  decomposition:
    per_service:
      - service: [name]
        readiness: ready | needs_work | tightly_coupled | unknown
        coupling_description: [what couples it to the current host]
        migration_blockers:
          - [e.g., "hardcoded localhost in config"]
          - [e.g., "shared filesystem with service Y"]
        containerized: [yes | no | partial]
        estimated_extraction_effort: [hours | days | weeks]
        decision_type: evaluative  # KF-5

    extraction_priority:
      # Ranked by: failure impact × extraction ease × resource benefit
      - rank: 1
        service: [name]
        rationale: [why this moves first]
      - rank: 2
        service: [name]
        rationale: [why]
      - rank: 3
        service: [name]
        rationale: [why]

  # PROVIDER CAPABILITIES
  provider_assessment:
    private_networking: [supported | not_supported | partial]
    internal_only_servers: [can add servers without public IPs?]
    gpu_availability: [what GPU options on same internal network]
    cost_model: [how additional internal servers are priced]

  # COST ESTIMATE
  expansion_costs:
    - option: [e.g., "1x internal-only application server"]
      specs: [CPU, RAM, disk]
      monthly_cost: [estimated]
    - option: [e.g., "1x GPU inference server"]
      specs: [CPU, RAM, disk, GPU model]
      monthly_cost: [estimated]
      decision_type: predictive  # KF-5: cost estimates involve future projections
```

---

## ERA Specification Template (NEW 6.6)

Use when: Mapping entity relationships in a data model, auditing module dependencies, modeling coordination contracts between agents or modes, or analyzing what entities a system produces and consumes.
Created by: Expert (ERA) → Builder chain.
Decision types: Entity boundary choices (evaluative), cardinality (evaluative), relationship naming (reckoning), implicit entity identification (evaluative).

```yaml
era_specification:
  # HEADER
  title: [descriptive title — e.g., "KF Module Dependency Model" or "COS Data Entity Graph"]
  version: [semver]
  domain: data_model | module_dependency | agent_contract | ods_profile | other
  scope: [what is included and excluded from this ERA]
  generated_by: expert-era-001 → builder-001
  timestamp: [iso_datetime]
  grounding_score: [0.0–1.0 — confidence in entity/relationship identification]

  # ENTITIES
  entities:
    - id: [entity_id]                  # Short slug, e.g., kf_module, session, stakeholder
      name: [Human-readable name]
      description: [What this entity represents]
      attributes:
        - name: [attribute_name]
          type: string | integer | enum | reference | boolean
          required: true | false
          notes: [constraints or allowed values]
      aggregate_root: true | false      # Is this a primary entry point?
      implicit: true | false            # NEW 6.6 — Was this entity undocumented before this ERA?
      decision_type: reckoning | evaluative_judgment

  # RELATIONSHIPS
  relationships:
    - id: [rel_id]
      from: [entity_id]
      to: [entity_id]
      verb: [verb phrase — e.g., "activates", "produces", "references", "consumed_by"]
      cardinality: 1:1 | 1:N | N:1 | M:N
      direction: unidirectional | bidirectional
      implicit: true | false            # NEW 6.6 — Was this relationship undocumented before this ERA?
      junction_entity: [entity_id]      # Required for M:N — names the mediating entity
      decision_type: reckoning | evaluative_judgment

  # ADVERSARIAL FINDINGS
  adversarial_findings:
    compound_failures:
      - finding: [description]
        severity: Low | Medium | High | Critical
        entities_involved: [entity_ids]
        fix: [specific remediation]

    assumption_inversions:
      - assumption: [stated or implicit assumption]
        inversion: [what breaks the assumption]
        impact: [consequence]
        decision_type: evaluative_judgment | predictive_judgment

    implicit_entities_surfaced:        # NEW 6.6 — key differentiator from standard ERD output
      - entity_id: [id]
        name: [name]
        why_implicit: [why it was missing from original model]
        impact: [what changes now that it's explicit]

    design_implications:
      - implication: [systemic pattern observed]
        severity: Low | Medium | High
        recommendation: [what to change at the design level, not just the symptom]

  # SUMMARY
  summary:
    entity_count: [N]
    relationship_count: [N]
    implicit_entities_found: [N]       # NEW 6.6 — key metric: how much was undocumented
    implicit_relationships_found: [N]
    highest_severity_finding: Low | Medium | High | Critical
    overall_model_health: clean | needs_attention | degraded
    accretion_candidate: true | false
    accretion_note: [if true — what specifically should be filed to Tier 0]

  # FORWARD NAVIGATION
  next_steps:
    - [specific action 1 — e.g., "Add junction entity for Module↔Activation_Condition M:N relationship"]
    - [specific action 2]
```

---

## Acceptance Criteria Block Template (NEW 7.37)

Use when: Any build prompt or task spec whose completion will be graded by the Module 30 Completion Gate. The block is machine-readable: the grader executes every non-`judgment` AC itself against a fresh checkout or the registered target URL. Worker-pasted output is never read.
Created by: Builder or the dispatcher, at registration time, before work starts (so the worker cannot influence the checks).
Decision types: AC selection (evaluative), threshold values (evaluative), `judgment` wording (evaluative).

Embed one fenced block per spec, tagged exactly ` ```yaml kf-acceptance `:

```yaml kf-acceptance
acceptance_criteria:
  - id: AC1                 # required; unique; [A-Za-z0-9_-]+
    type: grep_count        # command | grep_count | http_status | dom_check | judgment
    pattern: "r3-conversion-cta"
    regex: false            # default false = fixed string; true = regular expression
    paths: ["tools/*/analyzer.js"]   # globs relative to the repo root; ** recurses
    per_file: true          # true: every matched file must satisfy op/value; zero matched files = fail
    op: ">="                # == != >= <= > <   (compares matching-line count, grep -c semantics)
    value: 1
  - id: AC2
    type: command
    run: "sh tests/test_smoke.sh"       # runs in a disposable container: read-only source, no network by default
    expect: {exit_code: 0, stdout_regex: null}
    timeout_s: 300
  - id: AC3
    type: http_status
    url: "/pricing"         # absolute, or relative to the registration's target_url
    expect: 200
  - id: AC4
    type: dom_check         # static HTML only; JS-rendered content needs a command AC with a headless browser
    url: "/tools/a"
    selector: "[data-hook='r3-conversion-cta']"   # one compound selector: tag, #id, .class, [attr], [attr=val]
    op: ">="
    value: 1
  - id: AC5
    type: judgment          # passed to Stage 2 as a spec item under completeness; never executed
    text: "Copy on the result card reads as a diagnostic, not a generator."
```

**Rules:**
- A block with no non-`judgment` AC is rejected at registration. Prose-only prompts must be converted before work starts.
- Prefer ACs that fail loudly when the work is absent: a presence check plus an absence check for the thing being replaced (the 2026-10-18 pair: `r3-conversion-cta` present, "Try again tomorrow" absent, in every file).
- Absence ACs (`== 0`) are re-checked repo-wide across files with the same extensions by hidden probe P3. Do not rely on listing every path.
- A `grep_count` for a feature string can be satisfied by a comment. Pair it with a `command` or `dom_check` AC that exercises the behavior.
- Thresholds and the attempt cap are grader-host config, not part of the block.

---

## Usage Notes

**When to use each template:**

| Template | Use When | Created By |
|----------|----------|------------|
| Agent Specification | Creating a new agent | Builder |
| System Prompt | Implementing an agent in an AI system | Builder |
| Critique | Validating a specification or design | Critic |
| Synthesis | Extracting patterns from examples | Synthesizer |
| Diagnosis | Troubleshooting a problem | Debugger |
| Strategic Decision | Making prioritization or trade-off decisions | Strategist |
| Process Specification | Designing a multi-step workflow | Coordinator/Builder |
| Message | Defining agent-to-agent communication | Any |
| Handoff Contract | Defining transfer points between modes/agents in chains, with payload schema and validation_checks (NEW 7.2) | Coordinator/Builder |
| Trigger Disambiguator | Resolving cases where a trigger phrase activates multiple candidate modes/variants (NEW 7.2) | Orchestrator/Coordinator |
| Handoff (legacy) | Documenting transfer points without payload validation; superseded by Handoff Contract | Coordinator |
| Context | Tracking state through a session | Any |
| Assessment | Validating agent or process quality | Critic |
| AI Coder Configuration | Setting up project AI coder guardrails | Calibrator |
| Infrastructure Architecture | Planning service topology, deployment phases, hardware sizing | Expert → Builder chain (6.3) |
| Hosting Audit | Inventorying current state, SPOF analysis, decomposition planning | Critic (audit variant) (6.3) |
| ERA Specification | Mapping entity relationships, auditing module dependencies, modeling agent contracts | Expert (ERA) → Builder chain (6.6) |
| Acceptance Criteria Block (`kf-acceptance`) | Specifying machine-checkable completion criteria for work graded by the Completion Gate (Module 30_Completion_Gate) (NEW 7.37) | Builder / dispatcher |

**Template modification rules:**
- Add fields specific to your domain
- Remove optional fields you don't need
- Never remove required fields (marked in comments)
- Keep the structure even if content changes
- NEW 6.0: Fields marked `# NEW 6.0` are optional for backward compatibility but recommended for full KF 6.0 integration

**KF 6.0 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `decision_type` | 13_Decision_Classification | Agent, Critique, Strategy, Process, Message, Handoff, Context | Classify reasoning depth required |
| `confidence` (σ, N) | 12_Calibration_Layer | Critique, Diagnosis, Strategy, Assessment | Multi-run evaluation stability |
| `grounding` / `grounding_score` | 15_Grounding_Scores | Agent inputs/outputs, Critique findings, Messages, Handoffs, Context artifacts | Knowledge trust level |
| `monitoring` | 14_Metacognitive_Monitor | Agent, Process, Context | Failure detection config |
| `monitor_data` | 14_Metacognitive_Monitor | Diagnosis | Monitor observations during debugging |
| `temporal_context` | 17_Temporal_Knowledge | Diagnosis, Synthesis | When things happened and changed |
| `dependency_graph` | 03_Coordination_Patterns | Process, Context | Dependency-first workflow structure |
| `graph_position` | 03_Coordination_Patterns | Message, Handoff | Position in workflow DAG |
| `testability` | 12_Calibration_Layer | Agent | How to evaluate spec with confidence intervals |
| `design_decisions` | 13_Decision_Classification | Agent | Per-decision type tagging |
| `calibrated_ranking` | 12_Calibration_Layer | Strategy | Ranking stability across runs |
| `bias_checks` | 12_Calibration_Layer | Critique, Assessment | Which biases were tested |
| `compliance` | 11_Calibrator_Agent | Configuration | Regulatory framework requirements |
| `complexity` | 11_Calibrator_Agent | Configuration | Project complexity tier |
| `decision_log` | 13_Decision_Classification | Configuration | Config decision type tracking |

**KF 6.1 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `capabilities_when_subagent` | 20_Permission_Model | Agent | Read/write/escalate boundaries when in chains |
| `risk_tier` | 20_Permission_Model | Agent | Base risk classification + escalation rules |
| `verification_required` | 03_Coordination_Patterns | Agent, Chain outputs | Whether adversarial review is automatic |
| `chain_capability_restrictions` | 03_Coordination_Patterns | Process | Per-mode capability limits in chains |
| `routing_index` | 19_Memory_Architecture | Context | Compact session state for routing decisions |
| `consolidation_state` | 19_Memory_Architecture | Context | Last consolidation timestamp + diff |

**KF 6.2 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `accretion_candidate` | 21_Knowledge_Accretion | Agent outputs, Critique, Synthesis, Diagnosis, Strategy | Flag output as containing novel, reusable knowledge worth persisting |
| `accretion_category` | 21_Knowledge_Accretion | Agent outputs | Category tag: patterns \| frameworks \| diagnostics \| configs \| domain-knowledge |

**KF 6.3 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `decomposition_readiness` | Infrastructure Planning (6.3) | Infrastructure Architecture, Hosting Audit | Service extraction readiness: ready / needs_work / tightly_coupled / unknown |
| `moat` | Infrastructure Planning (6.3) | Infrastructure Architecture | Competitive defensibility layers, reinforcement loops, architectural support |

**KF 6.6 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `implicit` (entity) | ERA (6.6) | ERA Specification — entities[] | Flags entities that were undocumented before this ERA analysis — key adversarial signal |
| `implicit` (relationship) | ERA (6.6) | ERA Specification — relationships[] | Flags relationships that were undocumented before this ERA analysis |
| `implicit_entities_surfaced` | ERA (6.6) | ERA Specification — adversarial_findings | Structured record of each implicit entity: why it was missing, what changes now it's explicit |
| `implicit_entities_found` / `implicit_relationships_found` | ERA (6.6) | ERA Specification — summary | Count metrics: how much of the model was previously undocumented |

**KF 7.2 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `trigger_disambiguator` (entity) | 04 (7.2) | New template | Formal predicate-based resolution of ambiguous trigger phrases (output_type_difference / domain_specificity / chain_context / user_disambiguation) |
| `handoff_contract` (entity) | 04 (7.2) | New template | Mode-to-mode contract with payload_schema, fallback_path, deterministic validation_checks |
| `validation_checks[].assertion` canonical forms | 04 (7.2) | Handoff Contract | Five forms: field-presence, enum-membership, cardinality, schema-conformance, cross-field |
| `variants[]` | 05 (7.2), 07 (7.2) | Expert, Critic | Formal variant taxonomy replaces prose-only convention |
| `decision_type_exercised` | 05 (6.6.1, formalized 7.2) | Expert outputs | Already required (6.6.1); 7.2 adds enum constraint and gate consumption note |
| `routing_decision_log` | 19 (7.2) | New schema | Audit trail of routing decisions, separate from routing_index state |
| `tier_2_metric_aggregates` | 19 (7.2) | New schema | Weekly aggregate persistence for metric #10 historical calibration |
| `mode_selection_accuracy` (metric #10) | 16 (7.2) | New metric | Re-routing rate (deterministic) + adversarial sampling (calibration); variant-aware thresholds |
| `handoff_contract_registry` | 03 (7.2) | New section | Per-edge instances for 8 active handoffs |

**KF 7.4 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `upstream_invalidation` (optional response field) | 04 (7.4) | Handoff Contract response_schema | Allows a target_mode to signal mid-chain that its source_mode's premise was found invalid; shape: {invalidated_step_id, claim_invalidated, evidence_ref (pointer, not prose), severity ∈ {Sev1\|Sev2\|Sev3}}; Sev2+ triggers deterministic re-entry at invalidated_step_id (Module 00 7.23.0 re-entry rule); Sev1 logs only |

**KF 7.37 field summary:**

| Field | Source Module | Added To | Purpose |
|-------|-------------|----------|---------|
| `kf-acceptance` (fenced `yaml kf-acceptance` block) | 04 (7.37), consumed by 30_Completion_Gate | Task specs, build prompts | Machine-readable acceptance criteria; five AC types (command, grep_count, http_status, dom_check, judgment); at least one non-judgment AC required |
| `acceptance_criteria[].per_file` | 04 (7.37) | grep_count AC | Every matched file must satisfy op/value; zero matched files fails |
| `hc-worker-to-grader` (contract instance) | 03 (7.7.0) | Handoff Contract Registry | External worker to grader; payload {task_id, head_sha} only |

---

## Next Steps

1. **Copy the template you need** → Modify for your specific use case
2. **Fill in all required fields** → Leave nothing as placeholder
3. **Tag design decisions with type** → (NEW 6.0) Classify each decision as reckoning/evaluative/predictive/novel
4. **Include testability metadata** → (NEW 6.0) How would you evaluate this spec's quality?
5. **Validate completeness** → Could someone implement this without asking questions?
6. **Route to Critic** → Get calibrated validation before implementation
7. **Test with a real case** → Run through an actual scenario
8. **Iterate** → Refine based on what you learn

Related modules:
- `02_Builder_Agent.md` — Uses these templates to create agents
- `03_Coordination_Patterns.md` — Context for multi-agent templates; dependency graph fields
- `05_Expert_Agent_Example.md` — Expert domain adaptations that produce structured template output (infra, ERA)
- `07_Critic_Agent.md` — Validates outputs against templates
- `08_Synthesizer_Agent.md` — Creates patterns from template instances
- `09_Debugger_Agent.md` — Uses diagnosis template
- `10_Strategist_Agent.md` — Uses strategic decision template
- `11_Calibrator_Agent.md` — Uses configuration template
- `12_Calibration_Layer.md` — Source for confidence/calibration fields
- `13_Decision_Classification.md` — Source for decision_type fields
- `14_Metacognitive_Monitor.md` — Source for monitoring fields
- `15_Grounding_Scores.md` — Source for grounding fields
- `17_Temporal_Knowledge.md` — Source for temporal context fields
