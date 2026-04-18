---
name: xai-best-practices
description: xAI Grok API best practices for chat completions, voice/realtime API, function calling, and integrations. Use when building with xAI APIs, implementing voice agents, or troubleshooting xAI integrations.
---

# xAI Best Practices

Patterns and gotchas for xAI Grok APIs.

## Built-in Tools

`web_search` and `x_search` are built-in. **Don't redefine them as function declarations** — just enable them in the session/request config:

```python
{
  "tools": [
    {"type": "web_search"},
    {"type": "x_search"},
  ]
}
```

If you redefine these as custom functions, the model gets confused about which version to call.

## Temperature Floor

Some xAI models (especially voice/realtime variants) reject `temperature < 0.6`. Use 0.7-1.0 for natural-sounding speech.

If you must use lower temperature for deterministic text output, use the standard chat completions endpoint with text-only models.

## Tool Result Date Formatting

Tool results with ISO dates/times read as "alien language" to xAI models. Format dates naturally:

```python
# WRONG — model reads this as gibberish
result = {"appointment_time": "2026-03-18T14:00:00Z"}

# CORRECT — natural language
result = {"appointment_time": "Tuesday, March 18 at 2pm"}
```

This applies to ALL tool results, not just dates. Convert raw API responses to natural prose before returning.

## `response.cancel` Not Supported

Voice/realtime sessions don't support cancelling an in-flight response. Wait for the response to complete or close the session entirely.

## System Prompt Length

xAI models perform best with **focused system prompts**. Long, multi-section prompts (>2000 tokens) cause the model to ignore middle content. Keep system prompts under 1500 tokens for voice agents.

For complex behaviors, use:
- Function calls (let the model offload logic)
- Tool result instructions (steer behavior reactively)
- Few-shot examples in the prompt (better than rules)

## Streaming

xAI streaming uses Server-Sent Events. Handle `data: [DONE]` as the terminator. Don't assume the connection closes cleanly — the SSE marker is the contract.

## Function Call Format

Standard OpenAI-compatible format:

```python
{
  "tool_calls": [
    {
      "id": "call_abc123",
      "type": "function",
      "function": {
        "name": "...",
        "arguments": "..."  # JSON string
      }
    }
  ]
}
```

When responding with the tool result:

```python
{
  "role": "tool",
  "tool_call_id": "call_abc123",
  "content": "..."  # String result
}
```

## Voice/Realtime API

xAI's realtime API mirrors OpenAI's structure. Key differences:

- Some events are renamed (check the docs for current event names)
- Audio sample rate may differ per model — verify before assuming
- `web_search` and `x_search` are real-time enabled (can search during the conversation)

## Reference

- API docs: https://docs.x.ai/
- Models: https://docs.x.ai/docs/models
