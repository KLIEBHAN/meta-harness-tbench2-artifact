# Meta-Harness

Agent scaffold for [Terminal-Bench 2.0](https://tbench.ai), built on top of [Terminus-KIRA](https://github.com/krafton-ai/KIRA) by KRAFTON AI and [Harbor](https://github.com/laude-institute/harbor)'s Terminus-2 framework.

## Results

76.4% on Terminal-Bench 2.0 (89 tasks × 5 trials, Claude Opus 4.6).

| Split  | N  | Score |
|--------|---:|------:|
| Easy   |  4 | 100.0 |
| Medium | 55 |  81.1 |
| Hard   | 30 |  64.7 |
| **All**| 89 |**76.4**|

## Usage

```bash
pip install harbor

export ANTHROPIC_API_KEY=<your-key>

harbor run \
  --agent-import-path agent:AgentHarness \
  -d terminal-bench@2.0 \
  -m anthropic/claude-opus-4-6 \
  -e runloop \
  -n 20 \
  --n-attempts 5
```

### OpenAI-Compatible Wrappers

The harness can also run against OpenAI-compatible wrapper endpoints instead of
Anthropic directly. Preferred env vars:

- `OPENAI_COMPAT_API_BASE`
- `OPENAI_COMPAT_API_KEY`
- `OPENAI_COMPAT_SSL_VERIFY`
- `OPENAI_COMPAT_SKIP_SSL_VERIFY`

Backward-compatible aliases are also supported for existing setups:

- `CODEX_*`
- `CLAUDE_CODE_WRAPPER_*`

#### CODEX wrapper

```bash
pip install harbor

export OPENAI_COMPAT_API_BASE=https://codex-openai-wrapper/v1
export OPENAI_COMPAT_API_KEY=${OPENAI_COMPAT_API_KEY:-x}

harbor run \
  --agent-import-path agent:AgentHarness \
  -d terminal-bench@2.0 \
  -m openai/gpt-5.4 \
  -e runloop \
  -n 20 \
  --n-attempts 5
```

#### Claude Code OpenAI Wrapper

This wrapper already exposes `/v1/chat/completions` and OpenAI-style tool calling.
The harness supports a local `claude-code/<model>` alias for convenience:

```bash
pip install harbor

export OPENAI_COMPAT_API_BASE=http://localhost:8000/v1
export OPENAI_COMPAT_API_KEY=${OPENAI_COMPAT_API_KEY:-x}

harbor run \
  --agent-import-path agent:AgentHarness \
  -d terminal-bench@2.0 \
  -m claude-code/claude-sonnet-4-5-20250929 \
  -n 8 \
  --n-attempts 1
```

If you use the Claude Code wrapper, make sure the wrapper itself is configured for
tool passthrough. The wrapper's README notes that OpenAI `tools` requests require
`ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` on the wrapper side.

`OPENAI_COMPAT_API_BASE` may point either to the API base (for example `/v1`) or
directly to `/chat/completions`; the harness normalizes both forms. The endpoint must
support OpenAI-style chat completions with tool calling, and `image_read` works only
if the endpoint also accepts OpenAI-style multimodal `image_url` inputs. Both
`codex/<model>` and `claude-code/<model>` aliases resolve onto the OpenAI transport
path internally.

If your wrapper uses a self-signed or locally issued certificate, prefer pointing
the harness at the issuing CA bundle:

```bash
export OPENAI_COMPAT_SSL_VERIFY=/path/to/ca-bundle.pem
```

For local-only testing, you can also disable verification entirely:

```bash
export OPENAI_COMPAT_SKIP_SSL_VERIFY=true
```

For repeated local runs, the repo also includes small wrapper scripts plus env templates:

```bash
cp .env.codex.example .env.codex
./scripts/run-codex.sh
```

```bash
cp .env.claude-code-wrapper.example .env.claude-code-wrapper
./scripts/run-claude-code-wrapper.sh
```

Both scripts auto-load their matching env file if present and otherwise fall back to
sane defaults. By default they run the dataset-level `hello-world@1.0` smoke test
without forcing a task. You can override the task ad hoc:

```bash
./scripts/run-codex.sh -d terminal-bench@2.0 -t <task-name> -n 1
./scripts/run-claude-code-wrapper.sh -d terminal-bench@2.0 -t <task-name> -n 1
```

## Method

Meta-Harness extends the [Terminus-KIRA](https://github.com/krafton-ai/KIRA) agent with environment bootstrapping: before the agent loop starts, it gathers a snapshot of the sandbox environment (working directory, file listing, available languages/tools, package managers, memory) and injects it into the initial prompt. This saves 2-5 early exploration turns that the agent normally spends on `ls`, `which python3`, etc.

The agent was discovered through automated harness evolution. More details coming soon.

## Acknowledgements

We thank KRAFTON AI for compute support.
