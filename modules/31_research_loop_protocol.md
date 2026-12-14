# Research Loop Protocol

## Module Metadata

```yaml
module:
  title: Research Loop Protocol
  version: 1.0.1
  purpose: Structured multi-session experiment loop that coordinates optimization and research projects across sessions and agents — formalizes the two-agent topology (strategist in chat, executor in Claude Code), iteration protocol, gate/promotion criteria, and Orchestra handoff format so that research compounds across sessions rather than restarting from scratch
  topics: [multi-session-research, experiment-loop, two-agent-topology, orchestra-handoff, champion-promotion, gate-criteria, deadcheck]
  contexts: [research-projects, optimization-loops, multi-agent-coordination, cross-session-continuity]
  difficulty: advanced
  related: [19_Memory_Architecture, 21_Knowledge_Accretion, 22_Semantic_Wiki_Search, 25_Entity_Relationship_Analysis, 27_Project_Continuity_Layer]
  added_in: "7.1"
  changelog:
    1.0.1:
      date: 2026-09-07
      driver: critic-review-2026-09-07
      changes:
        - Sev 2b: Hash mismatch recovery path defined in Pre-Iteration step 3 — strategist re-issues DIRECTIVE with correct hash; old DIRECTIVE stays unclaimed; restart from step 1
        - Sev 3b: Q1/Q2/Q3 expanded inline in Post-Iteration findings artifact (mechanism, interaction, next direction)
    1.0.0:
      date: 2026-09-08
      driver: pilot-2026-09-08
      changes:
        - Initial module — formalizes the two-agent research loop topology observed and validated in the pilot project multi-session agricultural economics simulation pilot
        - Two-agent topology (strategist chat / executor Claude Code) with Orchestra handoff format
        - Iteration protocol (pre-iteration deadcheck, DIRECTIVE → VARIANT → evaluate → DECISION → rebuild → push)
        - Gate structure (promote gate, holdout gate, human submission gate, dead idea gate)
        - Known failure modes from agricultural economics pilot with concrete mitigations
        - Integration points with M19, M21, M22, M25, M27
        - CC Doc section for executor boot sequence and execution protocol
```

---

## The Problem This Patches

Optimization and research projects that span multiple sessions lose compounding: the executor re-derives falsified strategies because nothing enforces memory of what was tried; the strategist and executor diverge on what the current champion is; decisions made in session 1 vanish after context compaction in session 3. Each session restarts from a degraded starting point rather than building on prior work.

A single-agent loop inside one session avoids this but cannot scale to long-running projects — context fills, the agent compresses, key decisions evaporate. A two-agent topology without a shared state substrate produces the same compaction loss, just distributed across two agents.

The Research Loop Protocol patches this by: (1) separating strategic judgment (chat agent) from execution (Claude Code agent) with a formal handoff format, (2) making all decisions auditable via Module 27's ledger, and (3) enforcing deadcheck before every new variant so falsified strategies cannot re-enter.

---

## Core Concept

**The loop produces compounding research because every iteration appends to a shared ledger that survives session boundaries. Falsified strategies become dead ideas. Champion promotions are recorded. The executor cannot begin a new variant without a ledger entry, and the strategist cannot be misled about current state because state is always the ledger HEAD hash.**

The two-agent split reflects the natural human workflow: a human expert (chat, strategist role) holds the research intuition and approves directions; an automated executor (Claude Code) runs the implementation and evaluation. Orchestra artifacts carry the handoff between them. Module 27 is the substrate — all ledger operations go through M27 primitives.

---

## Two-Agent Topology

### Roles

```yaml
strategist:
  substrate: chat session (Claude Projects or interactive Claude)
  responsibilities:
    - Approve hypotheses before executor begins work
    - Issue directives to the executor via Orchestra artifacts
    - Interpret results and decide if evidence is sufficient for verdict
    - Promote variants to champion (or reject)
    - Ask clarifying questions via the Q1/Q2/Q3 format in handoff artifacts
  does_not_do:
    - Write to variant files directly
    - Append VARIANT or DECISION events to the ledger
    - Run evaluations or fitness measurements
  state_reference: ledger head hash — always ask executor to verify hash before issuing new directive

executor:
  substrate: Claude Code (filesystem access required)
  responsibilities:
    - Receive directives from strategist via Orchestra artifacts
    - Run deadcheck against the proposed approach before beginning
    - Open DIRECTIVE and VARIANT events in the ledger
    - Implement variants, run evaluations, record result_metric
    - Append DECISION events with evidence
    - Run kf-project rebuild after every DECISION
    - Push findings artifact back to strategist via Orchestra
  does_not_do:
    - Approve hypotheses or decide champion promotion
    - Issue new research directions without strategist directive
    - Skip deadcheck, even if the idea seems obviously different from prior failures
    - Write to variant files without an open VARIANT ledger event
```

### Shared State Reference

Both agents synchronize on the same value: `state_hash = git rev-parse --short HEAD` on the ledger repository. This is not a session variable — it is a git commit hash, durable across process restarts, context compactions, and agent swaps.

```yaml
state_synchronization:
  mechanism: ledger HEAD git commit hash
  format: 8-character short SHA (e.g., "a1b2c3d4")
  at_handoff:
    executor_to_strategist: |
      Include ledger_head_hash in every findings artifact.
      Strategist reads this and includes it in the next directive.
    strategist_to_executor: |
      Include expected_ledger_hash in every directive artifact.
      Executor verifies actual hash matches before beginning.
      Mismatch = ledger has advanced since directive was issued; executor echoes
      actual hash and requests directive re-confirmation.
  collision_case: |
    If two agents have acted since the last sync, hashes diverge.
    Resolution: executor reports both hashes; strategist reviews new events;
    strategist re-issues directive with updated expected hash.
```

---

## Loop Iteration Structure

### Pre-Iteration

```yaml
pre_iteration:
  step_1_receive_directive:
    action: Pull Orchestra artifact from strategist's push
    validate:
      - artifact type is research_directive
      - expected_ledger_hash field is present
      - directive_id references a DIRECTIVE event already in ledger OR strategist is issuing new one

  step_2_verify_state_hash:
    action: Run `kf-project verify` — prints current state_hash
    check: actual hash == expected_ledger_hash in directive
    on_mismatch:
      - Echo actual hash to strategist via Orchestra findings artifact
      - Do NOT proceed to deadcheck or implementation
      - Request directive re-confirmation with updated expected hash
    on_match:
      - Continue to step 3

  step_3_open_directive_event:
    action: |
      If directive_id in artifact is a new directive (not yet in ledger):
        kf-project append DIRECTIVE {"text": "<directive text>", "status": "claimed", "claimed_by": "executor", "depends_on": []}
      If directive_id already exists in ledger:
        Update status to claimed via a new DIRECTIVE event with same id and status=claimed
    result: Ledger now has a claimed DIRECTIVE event for this iteration

  step_4_deadcheck:
    action: kf-project deadcheck "<proposed approach description>"
    on_hit:
      - Do NOT proceed to implementation
      - Report deadcheck hit to strategist: include pattern matched, tags, killing DECISION id, verdict, evidence
      - Append nothing to ledger (deadcheck is a gate, not an event)
      - Push findings artifact with deadcheck_hit: true to strategist
    on_clear:
      - Proceed to execution phase
      - Log "deadcheck: clear" in findings artifact
    mandatory: true — deadcheck is never advisory. Exit-nonzero from deadcheck blocks loop progression.
```

### Execution

```yaml
execution:
  step_5_open_variant_event:
    action: |
      kf-project append VARIANT {
        "directive_id": "<directive_id>",
        "decision_id": "<will be set at close — use placeholder>",
        "files": [],
        "result_metric": "pending",
        "ts": "<now>"
      }
    important: |
      decision_id is MANDATORY on VARIANT events. Use "pending" as placeholder
      at open; close by appending a new VARIANT event with actual decision_id
      once DECISION is written. The PreToolUse write-gate (M27) blocks ALL writes
      to variants/ directory until an open VARIANT event exists (result_metric=pending).
    result: Ledger has an open VARIANT event; write-gate is satisfied; implementation may begin

  step_6_implement_variant:
    action: |
      Write variant files to variants/ directory.
      Update VARIANT event's files[] as files are created (append new VARIANT event
      with updated files list — ledger is append-only; supersede is via new event).
    constraints:
      - Write only to variants/ scoped paths
      - Do not modify core project files without explicit strategist directive
      - If implementation is aborted partway, append VARIANT event with result_metric=aborted

  step_7_evaluate:
    action: |
      Run evaluation against the project's primary fitness metric.
      Record raw metric values, not just relative comparisons.
      Collect evidence suitable for the DECISION event: numeric results,
      sample outputs, evaluation methodology, confidence interval if applicable.
    fitness_metric_source: |
      Defined in project's STATE.md (generated projection from ledger FACTs).
      Primary metric key is set by a FACT event (key=primary_fitness_metric).
      Never self-define the fitness metric — read it from STATE.md.
```

### Post-Iteration

```yaml
post_iteration:
  step_8_record_result:
    action: |
      kf-project append DECISION {
        "hypothesis": "<what approach was tested>",
        "evidence": ["<metric value>", "<eval methodology>", "<sample results>", ...],
        "verdict": "<pass/fail/inconclusive with reason>",
        "status": "live",
        "ts": "<now>",
        "author_agent": "executor"
      }
    then: |
      Update VARIANT event with actual decision_id (append new VARIANT event superseding the placeholder)

  step_9_run_rebuild:
    action: kf-project rebuild
    purpose: Regenerate STATE.md and SQLite projections from updated ledger
    mandatory: true after every DECISION append
    verify: STATE.md header shows updated state_hash matching ledger HEAD

  step_10_champion_check:
    action: |
      Read current CHAMPION event (if any) from STATE.md or `kf-project verify`.
      Compare new variant's result_metric against champion's metric value.
    promote_gate_check:
      condition: new_metric > champion_metric * (1 + promote_threshold)
      promote_threshold: defined per project as FACT event (key=promote_threshold); default 0.02 (2%)
    holdout_gate_check:
      condition: holdout_margin >= 0.8 * train_margin
      purpose: Prevent overfit promotion — a variant that improves on train but degrades on holdout fails this gate
    on_both_gates_pass:
      - Do NOT self-promote — report to strategist via findings artifact with promote_recommended: true
      - Strategist confirms via new directive before executor appends CHAMPION event
    on_gate_fail:
      - Report in findings artifact with promote_recommended: false and which gate failed

  step_11_push_findings:
    action: Push Orchestra artifact to strategist inbox
    format: Research findings artifact (see Orchestra Handoff Format below)
    mandatory_fields: [ledger_head_hash, directive_id, variant_id, decision_id, findings, questions]
```

### Champion Promotion

```yaml
champion_promotion:
  trigger: Strategist confirms promotion via directive
  executor_action: |
    kf-project append CHAMPION {
      "champion_ref": "<decision_id of promoted variant>",
      "metric": "<primary fitness metric key>",
      "value": <numeric value>,
      "gate_state": {
        "promote_gate": "pass",
        "holdout_gate": "pass",
        "human_submission_gate": "<pending|pass|not_required>"
      },
      "ts": "<now>"
    }
  then:
    - Run kf-project rebuild
    - Append FACT superseding prior champion if key already exists
    - Push findings artifact confirming promotion with new state_hash
  note: |
    CHAMPION event does NOT automatically falsify the prior champion's DECISION.
    The prior DECISION remains live — its hypothesis held at the time. The CHAMPION
    pointer simply advances. If the prior approach is genuinely falsified by new
    evidence, the strategist issues a separate directive to append a superseding DECISION.
```

---

## Orchestra Handoff Format

Every handoff between agents uses an Orchestra artifact. State is never carried inline — only ledger IDs are referenced.

### Executor → Strategist: Findings Artifact

```yaml
orchestra_artifact:
  type: research_findings
  mandatory_fields:
    ledger_head_hash:
      type: string (8-char git SHA)
      purpose: Strategist uses this as expected_ledger_hash in next directive
    directive_id:
      type: string (DIRECTIVE event id)
      purpose: Identifies which directive this findings artifact addresses
    variant_id:
      type: string (VARIANT event id) | null
      purpose: null if iteration was blocked by deadcheck before variant was opened
    decision_id:
      type: string (DECISION event id) | null
      purpose: null if no decision was recorded (e.g., aborted or deadcheck hit)
    findings:
      type: string (human-readable)
      purpose: Result summary — what was tried, what the metric showed, what the verdict was
      max_length: 800 chars — enough for context, not a replacement for ledger detail
    questions:
      type: list<string>
      format: "Q1: ...\nQ2: ...\nQ3: ..." (numbered, max 5)
      purpose: Open questions for strategist — gaps in interpretation, requests for new direction, clarifications needed
  optional_fields:
    promote_recommended:
      type: boolean
      include_when: champion_check ran
    deadcheck_hit:
      type: boolean
      include_when: deadcheck returned nonzero
    deadcheck_detail:
      type: object {pattern, tags, killing_decision_id, verdict, evidence}
      include_when: deadcheck_hit is true
```

### Strategist → Executor: Directive Artifact

```yaml
orchestra_artifact:
  type: research_directive
  mandatory_fields:
    expected_ledger_hash:
      type: string (8-char git SHA)
      purpose: Executor verifies this matches actual ledger HEAD before proceeding
    directive_text:
      type: string
      purpose: What to try — the hypothesis to test, the variant to implement
    directive_id:
      type: string | "new"
      purpose: |
        If "new", executor creates a new DIRECTIVE ledger event.
        If an existing directive_id, executor claims that event.
    promote_confirmed:
      type: boolean | null
      purpose: If executor reported promote_recommended, strategist sets this true/false
  optional_fields:
    holdout_gate_waiver:
      type: boolean
      include_when: Strategist is waiving holdout gate for a specific reason (must include reason in directive_text)
    human_submission_gate_approval:
      type: boolean
      include_when: Approving for external submission
```

### Rule: Never Carry State Inline

```yaml
inline_state_rule:
  forbidden: |
    Do not include STATE.md content, DECISION event bodies, FACT values, or any
    ledger-derived data inside the artifact body beyond the mandatory fields above.
  reason: |
    Inline state creates two sources of truth. If the ledger and the artifact
    disagree (e.g., a rebuild changed a fact), the artifact is stale.
    Strategist reads STATE.md directly for full context; artifacts carry IDs
    and the findings summary only.
  ok_to_include:
    - Numeric metric value in findings (for quick human scan)
    - Question text in questions[] (reasoning, not ledger data)
    - deadcheck_detail when deadcheck blocked the iteration
```

---

## Gate Structure

### Promote Gate

```yaml
promote_gate:
  condition: new_variant_metric > current_champion_metric * (1 + promote_threshold)
  promote_threshold:
    default: 0.02  # 2% improvement required
    project_override: FACT event with key=promote_threshold
  evaluation_method:
    preferred: N-game paired evaluation with CI entirely positive
    N: defined per project (FACT key=eval_game_count); minimum 50 for reliable CI
    acceptable_fallback: single-run metric comparison when paired eval is infeasible
  on_pass: Report to strategist with promote_recommended=true; await confirmation
  on_fail: Report result; iteration is complete; await next directive
```

### Holdout Gate

```yaml
holdout_gate:
  condition: holdout_margin >= 0.8 * train_margin
  definition:
    train_margin: new_metric_on_train - champion_metric_on_train
    holdout_margin: new_metric_on_holdout - champion_metric_on_holdout
  purpose: Prevent overfit promotion — a variant improving train by 5% but degrading holdout by 3% fails this gate
  waiver: Strategist may waive via holdout_gate_waiver=true in directive; executor records waiver in CHAMPION gate_state
  on_fail:
    - Append DECISION with verdict "overfit — holdout gate failed"
    - Do NOT recommend promotion
    - Include holdout vs train margin in findings
```

### Human Submission Gate

```yaml
human_submission_gate:
  applies_when: Project involves external submission (competition, paper, deployment)
  condition: human_submission_gate_approval=true in strategist directive
  executor_behavior: |
    CHAMPION event's gate_state.human_submission_gate = "pending" until approved.
    Executor never self-approve external submissions.
  on_approval: Update gate_state.human_submission_gate = "pass" via new CHAMPION event
```

### Dead Idea Gate

```yaml
dead_idea_gate:
  mechanism: kf-project deadcheck (M27)
  timing: Before step_5_open_variant_event — before any implementation begins
  threshold: Module 27 deadcheck protocol (keyword overlap ≥30% OR tag match)
  on_hit:
    - Block iteration completely
    - Push findings artifact with deadcheck_hit=true and deadcheck_detail
    - Do not append any VARIANT or DECISION event
    - Strategist must either abandon the direction or explicitly override with a modified hypothesis that clears deadcheck
  mandatory: true — not advisory
```

---

## Known Failure Modes

From the agricultural economics pilot (multi-session agricultural economics simulation, 2026-09-08):

### Constant Re-Derivation

```yaml
failure_mode: constant_re_derivation
description: |
  Without a dead idea registry, falsified strategies re-enter consideration every session.
  Executor proposes "increase fertilizer dosage" in session 4 because it sounds reasonable,
  not knowing session 2 proved it degrades yield under the evaluation function's soil model.
symptom: |
  Executor logs DECISION events for hypotheses that are already falsified.
  Session-over-session win rate drops — falsified strategies consume iteration budget.
root_cause: |
  No enforcement of deadcheck before implementation.
  Deadcheck advisory rather than blocking.
mitigation:
  deadcheck_mandatory: true — exit-nonzero blocks loop progression (enforced by M27 PreToolUse gate)
  dead_idea_registry: DEADIDEA events auto-derived from falsified DECISION events by kf-project rebuild
  executor_rule: Run deadcheck against the proposed approach text, not just the hypothesis id
```

### State Drift

```yaml
failure_mode: state_drift
description: |
  STATE.md is hand-edited between sessions, or rebuild is skipped after DECISION appends.
  Strategist reads a STATE.md that shows the wrong champion, wrong facts, or stale dead ideas.
  Directives are issued against wrong state.
symptom: |
  Strategist issues directive referencing champion metric value that doesn't match ledger.
  Executor reports state_hash mismatch.
root_cause: |
  STATE.md treated as authoritative rather than as generated projection.
  Rebuild skipped to save time.
mitigation:
  state_md_demotion: STATE.md is generated-only (M27 pre-commit rejects hand-edits)
  rebuild_mandatory: step_9 rebuild is non-negotiable after every DECISION
  state_hash_sync: both agents always verify ledger_head_hash before acting
```

### Context Wall Compaction Loss

```yaml
failure_mode: compaction_loss
description: |
  Claude's context window fills and compaction fires. The compacted summary omits
  the specific hypothesis, evidence, and verdict of key DECISION events.
  Next session, the executor proceeds without knowledge of prior falsified directions.
symptom: |
  Post-compaction, executor re-proposes strategies already in DEADIDEA registry.
  Strategist asks about a decision that executor has no context for.
root_cause: |
  Compaction summaries are narrative — they preserve high-level outcomes but lose
  the structured evidence that DEADIDEA matching needs.
mitigation:
  precompact_hook: M27 PreCompact hook backs up raw transcript turns to SQLite before compaction
  session_start_injection: M27 SessionStart hook injects top-N live DECISIONs with full hypothesis+evidence+verdict (not just IDs); DEADIDEA list; current CHAMPION pointer
  injection_source: on_source=compact, inject decision rationale (hypothesis+evidence+verdict) not file lists
```

### Two-Agent Collision

```yaml
failure_mode: two_agent_collision
description: |
  Strategist and executor disagree on current champion or ledger state.
  Strategist issues directive based on ledger state from before executor's last append.
  Executor receives directive with expected_hash that no longer matches.
symptom: |
  state_hash mismatch reported by executor at step_2.
  Strategist references decision_id that executor's ledger shows differently.
root_cause: |
  Handoff artifact was prepared while ledger was mid-update, or
  strategist cached ledger state and issued directive without re-reading HEAD.
mitigation:
  hash_check_mandatory: executor always verifies expected_ledger_hash before proceeding
  on_mismatch: executor reports actual hash and blocks; no silent override
  strategist_rule: always use ledger_head_hash from most recent executor findings artifact when preparing next directive
  resolution: strategist reviews new events between cached and current HEAD; re-issues directive with updated hash
```

---

## Integration Points

### Module 19 (Memory Architecture)
Tier 0 wiki receives accreted findings — validated patterns from champion DECISION events that meet M21 grounding threshold. Tier 3 transcript backup is the raw preservation layer (before compaction via M27 PreCompact hook).

### Module 21 (Knowledge Accretion)
Falsified DECISION events with strong evidence are ACCRETION_CANDIDATEs for anti-knowledge — they represent genuinely novel negative results worth persisting. Champion-producing DECISION events with holdout gate pass and ≥3 replication runs are accretion candidates for methodology entries.

### Module 22 (Semantic Wiki Search)
Phase 2: deadcheck uses semantic near-duplicate matching against the DEADIDEA registry via M22 embedding search, not just keyword/tag overlap. Prevents semantically equivalent re-proposals that use different surface phrasing.

### Module 25 (Entity Relationship Analysis)
ERA runs on VARIANT file lists at each iteration to build an entity-scoped metadata filter for M22 retrieval. Entities in variants (e.g., crop type, dosage schedule, soil model) become first-class retrieval signals across sessions.

### Module 27 (Project Continuity Layer)
M27 is the substrate for the entire loop. All DIRECTIVE, VARIANT, DECISION, CHAMPION, FACT, and DEADIDEA events go through `kf-project append`. The write-gate (PreToolUse hook) enforces the variant-path invariant. The boot handshake enforces state_hash synchronization. The deadcheck CLI enforces the dead idea gate. The rebuild CLI enforces STATE.md consistency. M26 describes the loop protocol; M27 provides the primitives that make it enforceable.

---

## Anti-Patterns

| Anti-Pattern | Consequence | Correct Approach |
|---|---|---|
| Executor skips deadcheck when idea "seems different" | Re-derives falsified strategies; wastes iteration budget | Deadcheck is mandatory and non-advisory — run it without exception |
| Strategist carries state in directive artifact | Two sources of truth; artifacts go stale vs. ledger | Reference ledger IDs only; strategist reads STATE.md directly for context |
| Executor self-promotes to champion | Bypasses strategic judgment; holdout gate may not be checked | Report promote_recommended; await strategist confirmation |
| Both agents act concurrently on same ledger | Hash collision; appended events out of order | Handoff-based, not concurrent — one agent at a time per ledger |
| Skip kf-project rebuild after DECISION | STATE.md shows stale state; DEADIDEA registry not updated; next deadcheck is against wrong data | Step 9 rebuild is non-negotiable |
| Strategist issues directive without reading latest ledger_head_hash | expected_ledger_hash mismatch; executor blocks; round-trip delay | Use ledger_head_hash from most recent executor findings artifact |
| Treating STATE.md as authoritative | Hand-edits get overwritten on next rebuild; strategist and ledger diverge | STATE.md is generated-only; ledger is authoritative |

---

## Related Modules

- `19_Memory_Architecture.md` — four-tier memory; Tier 0 wiki receives accreted findings; Tier 3 preserves transcripts
- `21_Knowledge_Accretion.md` — falsified DECISIONs as anti-knowledge accretion candidates
- `22_Semantic_Wiki_Search.md` — Phase 2 semantic deadcheck against DEADIDEA registry
- `25_Entity_Relationship_Analysis.md` — entity-scoped metadata filter from VARIANT file entities
- `27_Project_Continuity_Layer.md` — the substrate; all loop operations go through M27 primitives

---

## CC Doc

# Module 31: Research Loop Protocol — Execution Protocol
**Apply when:** Running as executor in a multi-session research or optimization project using the M27 continuity layer. Executor role = Claude Code with filesystem access.

This protocol governs the executor side of the two-agent research loop. The strategist (chat agent) approves hypotheses and issues directives. The executor implements, evaluates, and records results. Both synchronize via the ledger HEAD hash. All state operations go through `kf-project` CLI (M27).

## Boot Sequence

On session start, the SessionStart hook injects: `state_hash`, live FACTs, live DECISIONs (hypothesis+evidence+verdict), DEADIDEA list, current CHAMPION pointer.

1. Locate `state_hash` in injected context
2. Echo it: "Boot confirmed. state_hash: `<hash>`"
3. Run `rm .kf_boot_pending` — clears the write-gate
4. Until `.kf_boot_pending` is removed, all Write/Edit tool calls to variant paths are blocked

## Pre-Iteration Checklist

Before implementing any variant:

```
1. Pull strategist directive from Orchestra
2. kf-project verify                    # prints current state_hash
3. Verify: actual hash == expected_ledger_hash in directive
   → On mismatch: echo actual hash to strategist; STOP.
     Recovery: do NOT claim the directive. Strategist re-issues a new DIRECTIVE
     with the correct ledger_head_hash. Restart checklist from step 1.
     No ledger cleanup needed — old DIRECTIVE remains unclaimed in Orchestra.
4. Open DIRECTIVE event (status=claimed) in ledger
5. kf-project deadcheck "<proposed approach>"
   → On hit: push findings artifact with deadcheck_hit=true; STOP
   → On clear: proceed
```

## Iteration Commands

```bash
# Open a variant (required before any file writes to variants/)
kf-project append VARIANT '{"directive_id":"<id>","decision_id":"pending","files":[],"result_metric":"pending"}'

# After evaluation — record the decision
kf-project append DECISION '{"hypothesis":"<what was tested>","evidence":["<metric>","<method>"],"verdict":"<result>","status":"live","author_agent":"executor"}'

# Update VARIANT with actual decision_id (supersedes the pending placeholder)
kf-project append VARIANT '{"directive_id":"<id>","decision_id":"<decision_id>","files":["variants/<file>"],"result_metric":<value>}'

# Rebuild projections (mandatory after every DECISION)
kf-project rebuild

# Check current state_hash
kf-project verify

# Deadcheck (mandatory before every new variant)
kf-project deadcheck "<proposed approach description>"
```

## Post-Iteration Checklist

```
1. kf-project rebuild                   # regenerate STATE.md + SQLite
2. Read updated STATE.md — confirm state_hash updated
3. Compare new metric against CHAMPION metric
4. Push findings artifact to strategist:
   - ledger_head_hash: <current hash>
   - directive_id: <id>
   - variant_id: <id>
   - decision_id: <id>
   - findings: <human-readable result summary>
   - questions: [                       # include Q1 always; Q2/Q3 when relevant
       "Q1: What mechanism drove this result?",
       "Q2: Any interaction with previously tested factors?",
       "Q3: What direction to explore next?"
     ]
   - promote_recommended: true/false (if gate check ran)
```

## Champion Promotion (only after strategist confirmation)

```bash
kf-project append CHAMPION '{"champion_ref":"<decision_id>","metric":"<metric_key>","value":<value>,"gate_state":{"promote_gate":"pass","holdout_gate":"pass","human_submission_gate":"not_required"}}'
kf-project rebuild
# Push findings confirming promotion with new state_hash
```

## Write-Gate Error Messages

If you see either of these errors, do not proceed until resolved:

- `"Boot handshake pending. Echo state_hash <hash> then rm .kf_boot_pending."` — Boot sequence incomplete. Echo the hash and remove the file.
- `"No open VARIANT event. Create a ledger entry first."` — Attempted write to variants/ without an open VARIANT event. Run the VARIANT append command first.

## Never

- Skip deadcheck — even when the idea "seems different" from prior failures
- Self-promote to champion — always await strategist confirmation
- Write STATE.md directly — it is generated by rebuild only
- Carry state inline in Orchestra artifacts — reference ledger IDs only
- Issue new research directions — directives come from the strategist only
