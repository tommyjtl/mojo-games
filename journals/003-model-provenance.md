# Recording which models built and reviewed a game

December 12, 2026 · Run record for agents

Start a model history in the game's `RESULTS.md` when bringing up a game.
For a standalone experiment, use its journal entry. Add a row for each
handoff or model switch, including human fixes. Keep earlier attempts.

| Run and role | Provider and model | Effort | Source | Contribution |
| --- | --- | --- | --- | --- |
| [004](004-omp-hover-pilot.md) · builder | Modular · zai-org/glm-5.3 | low requested, effective level unknown | OMP events and launch flags | First hover implementation |

Prefer the runtime's reported provider, model ID and effort. Record a
requested alias separately if it differs. When the runtime is silent,
ask the user once which model and effort they selected. Label their answer
as user-reported. Leave missing fields unknown. Never infer effort from a
model name or reuse a previous run's settings by default.

Capture the starting revision and any local changes that affect the run,
the brief, harness and compiler versions, device, time limit and repair
budget. Record elapsed time, input and output tokens, cache usage and
provider charges when available. Label cost estimates and their basis.
An unavailable cost is unknown. Link the test evidence and name any failed
or unverified checks. Reveal the history to a blind reviewer after scoring.

## Reporting comparisons

Put each build's outcome, matched frame, blind rank, FPS, p95 frame time
and added inference cost together at the top of `RESULTS.md`. Link a
sanitized usage record from the repo so the estimate survives cleanup
of local builds. Count the shared starting build once. Include retries,
discarded runs and post-review assistance as distinct entries. Keep
unknown charges visible when reporting a provider subtotal.
[Example](../games/harbor-light/RESULTS.md#what-changed-for-the-player) ·
[Paired experiment plan](006-review-cost-and-quality.md)

## OMP on Modular

Use a dedicated agent directory and a provider-qualified model ID. Disable
automatic model switching and check the session events. Extract only the
fields needed for the run record.

Supply the provider credential to the inference process through its environment.
Keep credentials out of session logs, evidence bundles and board transfers.

[OMP providers](https://github.com/can1357/oh-my-pi/blob/main/docs/providers.md) ·
[Modular GLM-5.3](https://www.modular.com/models/glm-5-3)
