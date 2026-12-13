# First OMP run with GLM-5.3 on the Mac

December 12, 2026 · [Experiment plan](002-model-orchestration.md)

**Pass.** GLM read the brief once through OMP and returned a Mojo function
that passed all 728 transitions and two identical replays on Apple silicon.
The pilot tested tool use, code generation and the handoff to a local
compiler. The playable scene, independent visual review and physical UNO Q
run are later phases.

## Model history

| Role | Provider and model | Effort | Source | Contribution |
| --- | --- | --- | --- | --- |
| Coordinator | OpenAI · GPT-6.3 Astra | unknown | Codex session | Brief, OMP setup, test driver and verification |
| Builder | Modular · `zai-org/glm-5.3` | low requested, effective level unknown | OMP launch flags and both assistant events | First answer, zero repairs |

The starting revision was `fc23da97e31d`. The scratch workspace contained
only the brief. It used no game sources or local changes to the build script.
The coordinator checked the implementation directly. A blind judge was
outside this pilot.

## Repeating the handoff

Use OMP 19.1.0. From the repository root, create an isolated configuration
and a working directory. The pilot used the following provider settings.

```bash
pilot_dir=$(mktemp -d)
mkdir "$pilot_dir/agent" "$pilot_dir/work"
cat > "$pilot_dir/agent/models.yml" <<'YAML'
providers:
  modular:
    baseUrl: https://api.modular.com/v1
    api: openai-completions
    apiKey: MODULAR_API_KEY
    authHeader: true
    disableStrictTools: true
    models:
      - id: zai-org/glm-5.3
        name: GLM-5.3 on Modular
        input: [text]
        contextWindow: 128000
        maxTokens: 2048
        cost:
          input: 1.4
          output: 4.4
          cacheRead: 0.26
          cacheWrite: 1.4
        compat:
          supportsStore: false
          supportsDeveloperRole: false
          supportsReasoningEffort: false
          maxTokensField: max_tokens
YAML
```

Save this as `$pilot_dir/work/brief.md`.

```text
Implement this pure function for Mojo 1.2.0:
def advance_hover(ticks: Int, inside: Bool, slow: Bool, paused: Bool) -> Int:

The input ticks is an integer from 0 through 90. A rescue requires 90
consecutive active ticks inside the pad at low speed. Each qualifying tick
adds one. Leaving or going too fast resets unfinished progress to zero.
Pausing freezes all progress. A completed pickup stays at 90 under any
input until the caller starts a new attempt at zero. The function only
returns the new counter. No imports, I/O, tests, main or external state.
```

Supply `MODULAR_API_KEY` securely in the local environment before running
the pilot. The cost flag uses the configured rates. An in-flight request can
finish above the stop threshold.

```bash
(
  set +x
  : "${MODULAR_API_KEY:?Missing Modular credential}"
  export MODULAR_API_KEY
  export PI_CODING_AGENT_DIR="$pilot_dir/agent"
  cd "$pilot_dir/work" || exit 1
  omp --model modular/zai-org/glm-5.3 --thinking low --mode json \
    --no-session --no-extensions --no-context-files --no-skills \
    --no-title --no-rules --no-prewalk --no-lsp --offline \
    --max-time 90s --max-cost 0.10 --tools read \
    --system-prompt 'You are implementing one pure function. Your only allowed tool call is read on brief.md in the current directory. Return only the requested Mojo code as plain text.' \
    -p 'Read brief.md once with the read tool, then return exactly the requested function. Omit Markdown and commentary.'
)
```

Check for a successful `read` of `brief.md`. Count usage once per assistant
`message_end`. Take the text from the final answer, inspect it, and save it
as `hover.mojo`. This was the first answer.

```mojo
def advance_hover(ticks: Int, inside: Bool, slow: Bool, paused: Bool) -> Int:
    if ticks >= 90:
        return 90
    if paused:
        return ticks
    if not (inside and slow):
        return 0
    return ticks + 1
```

## What passed

Mojo 1.2.0 (`2016d0cd`) compiled the answer byte for byte with a separate
test driver. The compiler crashed at startup inside the sandbox. The same
build succeeded outside it with warnings about Crashpad and the macOS
deployment target. The native arm64 executable ran inside the sandbox.

- All counters from 0 to 90 passed all eight flag combinations.
- Two fresh 160-tick replays left the pad at tick 11, went too fast at 28,
  paused at 45 through 54, and completed the pickup at 128. The counter
  stayed at 90 even after leaving the pad at 155.

The OMP invocation took 9.38 seconds including credential loading. Across
two model responses, OMP reported 791 uncached input tokens, 1,152 cached
input tokens and 122 output tokens. The estimated inference cost was
**$0.00194** at $1.40, $0.26 and $4.40 per million tokens respectively.
Actual account charges and coordinator costs are unknown.
[Modular rates](https://www.modular.com/models/glm-5-3)

## Next agent brief

> Use OMP and GLM-5.3 to build an isolated Mac scene with a movable craft,
> a pickup pad, visible hover progress and one-button retry. Give the player
> enough feedback to tell whether position or speed interrupted a pickup.
> Record the first playable build before review. Save a successful replay
> and one interrupted approach with frames and timings. Use that same build
> for both branches of the [review experiment](002-model-orchestration.md#from-a-function-to-a-game).
