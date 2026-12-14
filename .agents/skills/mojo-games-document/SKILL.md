---
name: mojo-games-document
description: Reconstruct or maintain engineering lab notebooks for Mojo games and experiments. Use for development retrospectives, asset provenance, post-review records and collecting lessons across games.
---

# Keep a development notebook

Use [the notebook template](assets/PROCESS.md) for `games/<game>/PROCESS.md`.
For a standalone experiment, use its numbered `journals/NNN-title.md`
entry and link it from the affected game's notebook. Keep play instructions
in the game README and measurements and model history in `RESULTS.md`.
Link to those records from the notebook.

For asset work and retrospective audits, follow
[mojo-games-art](../mojo-games-art/SKILL.md) within the allowed scope.
Link `REFERENCES.md` and `CREDITS.md` from the asset section. Record when
an influence or asset changed and which evidence drove that change.
For a blind review, defer these steps until after unblinding.

## Capture the work

- **Building.** Look up relevant [engineering lessons](../../../journals/index.md#engineering-lessons)
  before choosing an approach. Note the starting revision, local changes,
  brief, constraints and intended check. At meaningful changes or handoffs,
  save a short entry with the attempt, observation, decision and evidence.
  Include failures and discarded versions. Record which earlier lesson was
  tried and whether it held here.
- **Reviewing.** Freeze the independent verdict and supporting observations
  first, including any unverified gates. In a blind trial, defer access to
  history, lessons, identities and costs until unblinding. Then compare
  the account with the evidence, flag discrepancies and append the review
  method, findings and smallest retest. Preserve the original verdict.
  For restricted or read-only reviews, return the permitted observations
  to the coordinator to integrate after unblinding.
- **Reconstructing.** For an existing game, identify the period and materials
  available. Use the same evidence checks below. Date the reconstruction
  separately from the original work. Label any later retest as a new entry.

## Reconcile before delivery

1. Look back through the available task conversation, including the original
   request, clarifications, feedback, public updates and handoffs. Compare
   them with scoped Git history, current diffs, source, saved commands,
   failures, captures, timing logs and [model records](../../../journals/003-model-provenance.md).
   Identify missing or conflicting evidence. A plan establishes intent.
   A source file establishes how the current build works. Use run evidence
   for execution claims.
2. Write a chronological engineering record. Attribute user reports, label
   inferences and mark unknowns. Preserve identifiable attempts across
   retries and context loss. Update an existing entry when revisiting the
   same run. Tie assets and behavior changes to implementation files and
   matched captures when available. Summarize only task-relevant public
   facts and documented reasons. Exclude raw conversations, private reasoning,
   credentials and unrelated personal details.
3. Collect reusable experience under a descriptive lesson heading. Give
   the conditions, observed failure or success, action, evidence, limits
   and a way to retest. Add or update a short topic link in the journal's
   engineering lessons table. Link corroborating or contrary results to the
   same topic. Keep hypotheses explicit until another trial tests them.
4. Link the notebook, references and credits from the game's README.
   Check links, reported values and open questions against the evidence. In the
   final reply, link the notebook or journal and summarize the main change,
   transferable lesson and remaining uncertainty. For a read-only task,
   present the record in the reply within the requested format.
