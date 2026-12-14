# Grounding Scores

## Module Metadata

```yaml
module:
  title: Grounding Scores
  version: 6.6.0
  purpose: Assign trust levels (0.0–1.0) to every piece of knowledge based on acquisition method and verification status
  topics: [grounding, trust, knowledge-quality, verification, epistemics, accretion-gating]
  contexts: [knowledge-management, decision-support, fact-checking, agent-reasoning]
  difficulty: advanced
  related: [05_Expert_Agent_Example, 07_Critic_Agent, 12_Calibration_Layer, 14_Metacognitive_Monitor, 16_Operational_Bounds, 17_Temporal_Knowledge, 18_Salience_Allocation, 19_Memory_Architecture, 20_Permission_Model, 21_Knowledge_Accretion]
  changelog:
    6.6.0: |
      - Added cap-not-floor structural grounding discipline (art_cf5c0168 approval).
        grounding_score = min(structural_cap, llm_component). Structure disciplines upward overclaiming;
        conservative self-assessment passes through unchanged.
        Evidence tiers: Tier 0 (0 tool_call_successes) → cap 0.20; Tier 1 (1–3) → cap 0.60;
        Tier 2 (4+) → cap 0.80; Tier X (human_review_signal) → cap 1.00;
        Tier X- (verifier_signoff, no human) → cap 0.90.
        Schema adds grounding_structural_cap, grounding_evidence_count, grounding_llm_component.
        Legacy entries: grounding_structural_cap=null; grounding_score falls back to llm_component.
        Synthesizer on inline examples routes through adversarial-critic by default to earn
        verifier_signoff (cap 0.90) before accreting.
        Impacts: M14 6.7.0 (gaming detection extended), M21 note update.
    6.2.0: |
      - Grounding scores gate accretion quality — candidates below 0.6 require caveat (Module 21 integration)
      - Added accretion-specific grounding rules
    6.1.0: |
      - Added routing index integration (Module 19) — grounding scores persisted in index per artifact
      - Added permission model awareness (Module 20) — low grounding triggers confidence escalation
      - Removed stale Phase references
      - Standardized version numbering to KF release version
```

---

## Core Approach

> **Version note:** As of v6.6.0, `grounding_score` for new entries is computed as
> `min(grounding_structural_cap, grounding_llm_component)`. Legacy entries carry
> `grounding_structural_cap: null` and fall back to the original `llm_component` value.
> All downstream gates (M21 accretion, M20 risk tier, propagation formula) consume
> `grounding_score` — semantics unchanged for consumers.

Not all knowledge is equally trustworthy. An API response is more reliable than an LLM inference. A verified fact is more reliable than an unverified claim. Grounding Scores make this trust hierarchy explicit so agents make grounding-aware decisions.

**Primary function:** Tag every piece of knowledge with a trust score based on how it was acquired and whether it's been verified.

**Key insight:** Knowledge becomes self-documenting for trustworthiness. Agents can decide: "I have 0.3 grounding on this fact — verify before building on it."

---

## Score Taxonomy

```yaml
grounding_levels:
  1.0:
    label: Directly Observed
    description: API response, file read, verified external data, deterministic computation output
    examples:
      - "API returned status 200 with body {...}"
      - "File contents read from /path/to/file"
      - "Database query returned 42 rows"
    verification: None needed — source is authoritative
    
  0.8:
    label: Computed from Grounded Data
    description: Deterministic transformation of grounded data (math, parsing, formatting)
    examples:
      - "Sum of column A = 1,234 (computed from grounded row values)"
      - "JSON parsed from grounded API response"
      - "Date converted from grounded timestamp"
    verification: Verify computation logic, not inputs (inputs already grounded)
    
  0.6:
    label: High-Confidence Inference
    description: Inferred from grounded observations with strong evidence and established patterns
    examples:
      - "Response time degradation correlates with deployment (3 grounded data points)"
      - "Error pattern matches known bug class (grounded symptoms + known pattern)"
    verification: Could be wrong but evidence is strong — verify if high stakes
    
  0.4:
    label: Linguistic Inference with Partial Verification
    description: Partially supported by evidence but includes interpretation
    examples:
      - "Documentation suggests this API supports feature X (grounded on doc text, but not tested)"
      - "User's problem is likely caused by Y (grounded on symptoms, inference on cause)"
    verification: Recommended before acting on this knowledge
    
  0.2:
    label: LLM Output with Some Support
    description: LLM-generated content with some supporting evidence but not verified
    examples:
      - "Based on training data, the typical approach is X (some examples support this)"
      - "This code pattern is generally considered safe (community consensus, not verified here)"
    verification: Required before using in production decisions
    
  0.1:
    label: Pure LLM Output
    description: LLM-generated content with no verification
    examples:
      - "I believe the answer is X (no supporting evidence available)"
      - "This should work based on general knowledge"
    verification: Must verify before any consequential use
```

---

## Structural Grounding Cap (v6.6.0)

Structure disciplines upward overclaiming. A mode that self-assigns 0.9 with no observable evidence is capped at 0.20 — below the accretion gate. Conservative self-assessment passes through unchanged.

```yaml
structural_cap_formula:
  # grounding_score = min(grounding_structural_cap, grounding_llm_component)
  # When grounding_structural_cap is null (legacy entry): grounding_score = grounding_llm_component

  evidence_tiers:
    tier_X_human:
      condition: "human_review_signal in provenance.signals[]"
      cap: 1.00
      rationale: Human review is the only mechanism-independent verifier. Full trust.
    tier_X_verifier:
      condition: "verifier_signoff in provenance.signals[] (no human_review_signal)"
      cap: 0.90
      rationale: Adversarial critic provides process independence only (separate instantiation,
                 same model class). Per wiki/architecture soft-gate entry Gap 3, this is not
                 mechanism independence. Cap below 1.0 reflects that gap.
    tier_2:
      condition: "tool_call_successes >= 4"
      cap: 0.80
      taxonomy_alignment: Computed from Grounded Data
      rationale: Multiple independent tool results — multi-source verified.
    tier_1:
      condition: "1 <= tool_call_successes <= 3"
      cap: 0.60
      taxonomy_alignment: High-Confidence Inference
      rationale: Evidence present; meets accretion threshold but with reduced headroom.
    tier_0:
      condition: "tool_call_successes == 0 AND no verifier signal"
      cap: 0.20
      taxonomy_alignment: LLM Output with Some Support
      rationale: Pure reasoning. Below accretion gate (0.6). Cannot auto-accrete regardless
                 of self-assessed confidence.

  tool_call_successes:
    definition: "Count of tool calls that returned a result (not an error) during this
                 output's reasoning chain. Fully deterministic — observable from session structure."
    counts_as_success: "tool_use block followed by tool_result block with non-error content"
    does_not_count: "tool calls that returned errors, empty results, or were not used in reasoning"

  tier_precedence: "Tier X overrides count-based tiers. human_review_signal overrides verifier_signoff."

  degraded_mode_composition:
    # M15 G15-5 degraded mode ceiling (WebSearch fallback cap at 0.60) competes with structural cap.
    formula: "grounding_score = min(degraded_mode_ceiling_if_applicable, grounding_structural_cap, grounding_llm_component)"
    note: "Degraded mode ceiling is the more restrictive constraint when tool_call_successes >= 4."

schema_additions:
  grounding_structural_cap:
    type: "float | null"
    values: "0.20 | 0.60 | 0.80 | 0.90 | 1.00 (from evidence tier) | null (legacy)"
    null_behavior: "Legacy entries: grounding_score falls back to grounding_llm_component"

  grounding_evidence_count:
    type: int
    value: "Count of tool_call_successes that determined the tier"
    purpose: "Audit trail — allows M14 gaming-detection and linter to flag zero-evidence candidates"

  grounding_llm_component:
    type: "float (0.0–1.0)"
    value: "LLM self-assessed score using the score taxonomy above"
    note: "Preserved for auditability and calibration tracking. Was the sole grounding_score in pre-6.6.0 schema."

  grounding_score:
    type: "float (0.0–1.0)"
    derivation: "min(grounding_structural_cap, grounding_llm_component) when cap is not null; grounding_llm_component for legacy entries"
    consumed_by: "All downstream gates — semantics unchanged"

synthesizer_routing_rule:
  context: "Synthesizer operating on user-provided inline examples (no tool calls needed) is
             capped at Tier 0 (0.20) in v1 — there is no deterministic way to count inline
             evidence. This is a known v1 limitation."
  operational_rule: "Synthesizer accretion candidates route through adversarial-critic by
                     default before accreting. This earns verifier_signoff, lifting cap to 0.90.
                     Alternatively: read examples from files rather than receiving inline
                     (adds tool_call_successes, moves to Tier 1+)."
  v2_deferred: "Count user-provided structured artifacts as evidence signals (deferred)."
```

---

## Propagation Rule (Our Invention, No Prior Art)

A conclusion's grounding score is computed from its premises.

```yaml
propagation_rule:
  formula: conclusion_grounding = min(premise_groundings) × inference_confidence
  
  rationale: >
    A chain is only as strong as its weakest link. If one premise has grounding 0.4 
    and another has 0.8, the conclusion can't be more grounded than 0.4. The inference 
    step itself may introduce additional uncertainty (confidence < 1.0).
    
  examples:
    - premises: [API returned 200 (1.0), timeout set to 30s (1.0)]
      inference: "deterministic comparison" (confidence: 1.0)
      conclusion: "Request completed within timeout" → 1.0 × 1.0 = 1.0
      
    - premises: [Error log shows OOM (1.0), deployed new version yesterday (1.0)]
      inference: "correlation implies causation" (confidence: 0.6)
      conclusion: "New version caused OOM" → 1.0 × 0.6 = 0.6
      
    - premises: [User reports slowness (0.4), similar reports from other users (0.4)]
      inference: "pattern matching" (confidence: 0.7)
      conclusion: "Systemic performance issue" → 0.4 × 0.7 = 0.28
      
  chain_propagation:
    - For multi-step inference chains, propagation compounds
    - A → B (grounding 0.8) → C (grounding 0.6) → D = 0.6 × inference_confidence
    - Long chains naturally decay toward low grounding — this is correct behavior
    - Chains longer than 3 steps with no re-grounding should trigger a FLAG_UNCERTAINTY
```

---

## Grounding Decay

Knowledge not re-verified decays toward uncertainty (0.5) over time.

```yaml
grounding_decay:
  mechanism: >
    Knowledge entries that are not re-verified within N days 
    decay toward 0.5 (uncertain). Decay rate varies by domain.
    
  decay_formula: >
    grounding(t) = 0.5 + (initial_grounding - 0.5) × e^(-decay_rate × days_since_verification)
    
  domain_decay_rates:
    api_documentation:
      decay_rate: fast (half-life: 30 days)
      rationale: APIs change frequently without notice
      
    software_architecture:
      decay_rate: moderate (half-life: 90 days)
      rationale: Architecture evolves but more slowly
      
    mathematical_proofs:
      decay_rate: near-zero (half-life: 10 years)
      rationale: Mathematical truths don't expire
      
    regulatory_requirements:
      decay_rate: slow (half-life: 180 days)
      rationale: Regulations change but on predictable cycles
      
    user_preferences:
      decay_rate: moderate (half-life: 60 days)
      rationale: People change their minds
      
  re_verification:
    action: Re-checking a fact resets its grounding score and decay clock
    method: Same method that established original grounding (direct observation preferred)
```

---

## Grounding-Aware Agent Behavior

Agents use grounding scores to make informed decisions about when to proceed vs. when to verify.

```yaml
decision_thresholds:
  proceed_confidently:
    threshold: grounding ≥ 0.8
    action: Use knowledge directly, no verification needed
    
  proceed_with_caveat:
    threshold: 0.6 ≤ grounding < 0.8
    action: Use knowledge but note grounding level in output
    
  verify_before_acting:
    threshold: 0.4 ≤ grounding < 0.6
    action: Flag for verification; if verification unavailable, proceed with explicit uncertainty
    
  do_not_build_on:
    threshold: grounding < 0.4
    action: Do not use as basis for further reasoning without verification
    
  agent_behavior:
    - "I have 0.9 grounding on this fact — proceeding confidently"
    - "I have 0.5 grounding on this — noting as uncertain in my assessment"
    - "I have 0.2 grounding on this — need to verify before incorporating"
```

---

## Integration Points

### With Expert Mode (05_Expert_Agent_Example)

Expert domain knowledge gets grounding scores. Findings based on directly observed code get 1.0; findings based on architectural inference get lower scores.

```yaml
expert_integration:
  per_finding:
    - finding: "SQL injection on line 42"
      grounding: 1.0 (directly observed in code)
      
    - finding: "This architecture won't scale past 10K users"
      grounding: 0.4 (inference from current design, not load-tested)
      
    - finding: "The team's coding style suggests rushed development"
      grounding: 0.2 (LLM inference from code patterns)
```

### With Critic Mode (07_Critic_Agent)

Critic reviews are grounding-aware. Higher-grounded findings take priority.

```yaml
critic_integration:
  application:
    - Each finding's evidence tagged with grounding score
    - Recommendations prioritized by grounding (well-grounded issues first)
    - Low-grounding findings flagged: "This finding has 0.3 grounding — verify before prioritizing"
```

### With Metacognitive Monitor (14_Metacognitive_Monitor)

Monitor validates that agents aren't building on low-grounding knowledge without flagging it. Also detects grounding score gaming.

```yaml
monitor_integration:
  validation:
    - Monitor checks: is agent building conclusions on premises with grounding < 0.4?
    - If yes: FLAG_UNCERTAINTY
    - Monitor checks: are grounding scores suspiciously high (all 1.0 without verification)?
    - If yes: flag for review — possible score gaming
    - Monitor checks (v6.6.0 extension): Tier 1 candidate (grounding_structural_cap=0.60,
      grounding_evidence_count 1–3) where tool results are unreferenced in output body
    - If yes: FLAG_UNCERTAINTY — "Tier 1 grounding cap claimed but tool results not referenced
      in output. Possible irrelevant tool calls used to clear accretion gate."
```

### With Calibration Layer (12_Calibration_Layer)

Grounding scores are themselves subject to calibration. A claimed grounding of 0.8 should be correct 80% of the time.

```yaml
calibration_integration:
  meta_calibration:
    - Track predicted grounding vs. actual accuracy over time
    - If agents claiming 0.8 grounding are correct only 60% of the time → recalibrate
    - Domain-specific calibration: some domains may need offset
```

---

## Constraints

- Grounding scores are estimates, not guarantees — a 0.8 score can still be wrong
- Propagation rule compounds uncertainty — long inference chains naturally produce low scores (this is correct)
- Decay is approximate — some knowledge expires suddenly (API breaking change) not gradually
- Score gaming is possible — monitor validates scores
- Overhead: tagging every knowledge entry adds metadata cost — focus on consequential knowledge first
- Grounding doesn't replace calibration — calibration is about evaluation consistency, grounding is about knowledge trustworthiness

---

## Success Criteria

- Every consequential knowledge entry has a grounding score
- Agents make grounding-aware decisions (don't build on 0.2-grounded knowledge without verification)
- Propagation rule correctly compounds uncertainty across inference chains
- Decay prevents stale knowledge from being treated as current
- Monitor catches agents using low-grounding knowledge without flagging it

---

## Attribution

| Element | Source |
|---------|--------|
| Grounding score 0.0–1.0 scale | Our invention |
| Inference chain propagation rule | Our invention (no prior art) |
| Grounding decay mechanism | Standard knowledge management, applied to LLM agents |

---

## Related Modules

- `05_Expert_Agent_Example.md` — Domain knowledge grounding
- `07_Critic_Agent.md` — Grounding-aware review prioritization
- `14_Metacognitive_Monitor.md` — Validates grounding-aware reasoning
- `17_Temporal_Knowledge.md` — Grounding-aware versioning
- `12_Calibration_Layer.md` — Meta-calibration of grounding accuracy
- `19_Memory_Architecture.md` — (6.1) Grounding scores persisted per artifact in routing index
- `20_Permission_Model.md` — (6.1) Low grounding (< 0.5) triggers confidence-based risk tier escalation
- `21_Knowledge_Accretion.md` — (6.2) Grounding scores gate accretion quality; candidates below 0.6 surfaced with caveat

## Accretion-Specific Grounding Rules (6.2 — Module 21 Integration)

Grounding scores serve as a quality gate for knowledge base accretion. The persistent knowledge base (Tier 0) should contain higher-quality knowledge than transient session state.

```yaml
accretion_grounding_rules:
  threshold: 0.6
  
  above_threshold:
    action: Normal accretion flow (auto-file or surface without caveat)
    rationale: Knowledge grounded at 0.6+ has sufficient basis for persistent storage
    
  below_threshold:
    action: Surface with explicit caveat — never auto-file
    framing: "This [finding/pattern] has reuse value but low grounding ([score]). Verify before adding to knowledge base."
    rationale: Speculative knowledge in persistent storage propagates uncertainty to all future queries that reference it
    
  special_cases:
    grounding_1_0:
      description: Directly observed (API responses, file reads, computation output)
      accretion_note: Strongest candidates — file without hesitation
    grounding_0_8:
      description: Computed from grounded data
      accretion_note: Strong candidates — file normally
    grounding_0_6:
      description: Inferred from strong evidence
      accretion_note: At threshold — file with note about inference basis
    grounding_0_4:
      description: Inferred from weak evidence or analogical reasoning
      accretion_note: Below threshold — surface with caveat, require human confirmation
    grounding_0_2:
      description: Speculative or based on pattern matching
      accretion_note: Do not accrete — too speculative for persistent storage
```

## CC Doc

# Module 15: Grounding Scores — Execution Protocol
**Apply when:** [KF-ROUTE] load list includes M15, or reasoning builds on uncertain premises

Tag every piece of knowledge with a trust score based on how it was acquired and verified.

## Score Scale

| Score | Label | Description |
|-------|-------|-------------|
| 1.0 | Directly Observed | API response, file read, verified external data |
| 0.8 | Computed from Grounded Data | Deterministic transformation of grounded data |
| 0.6 | High-Confidence Inference | Inferred from grounded observations, strong evidence |
| 0.4 | Partial Verification | Some supporting evidence, includes interpretation |
| 0.2 | LLM Output with Some Support | LLM-generated, not verified |
| 0.1 | Pure LLM Output | LLM-generated, no verification |

## Decision Thresholds

```
≥ 0.8  → Proceed confidently.
0.6–0.8 → Proceed with caveat. Note grounding level.
0.4–0.6 → Flag for verification. Proceed with explicit uncertainty.
< 0.4  → Do not use as basis for further reasoning without verification.
```

## Propagation Rule

```
conclusion_grounding = min(premise_groundings) × inference_confidence
```

A chain is only as strong as its weakest link. Chains longer than 3 steps with no re-grounding trigger FLAG_UNCERTAINTY.

## Accretion Grounding Gate

```
grounding ≥ 0.6 → Normal accretion — file without caveat
grounding < 0.6 → Surface with caveat; do not auto-file
```

## Grounding Decay

Knowledge not re-verified decays toward 0.5 over time. Domain half-lives: API docs 30 days, user preferences 60 days, software architecture 90 days, regulatory 180 days, math proofs ~10 years. Re-verification resets the score and the decay clock.

## Flagging Low Grounding

When grounding is low, say so explicitly: "I have 0.5 grounding on this — noting as uncertain." Grounding scores are estimates, not guarantees — a 0.8 score can still be wrong.
