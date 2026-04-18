---
description: Voice agent patterns across providers (xAI, OpenAI, ElevenLabs, Gemini)
globs: ["**/voice/**/*.py", "**/voice_*/**/*.py"]
---

# Voice Agent Rules

## Don't Over-Engineer AI Integration

If string manipulation works, use it instead of AI. If plain text works, don't require JSON. Simple beats clever.

## ElevenLabs Tool Call Dead-Air

Use `expects_response: false` for fire-and-forget tools. Use `force_pre_tool_speech` + `tool_call_sound` for slow tools. Prevents user hearing silence during function calls.

## xAI Tool Results Formatting

Tool results with ISO dates/times read as "alien language" to xAI models. Format dates naturally: "Tuesday, March 18" instead of "2026-03-18".

## End-Call Deadlock Prevention

Don't wait for tool result after `end_call`. Use `asyncio.create_task()` for deferred end_call. Prevents WebSocket closure before tool result is sent.

## Audio Sample Rate Matching

AudioContext must match voice provider sample rate. ElevenLabs sends 16kHz PCM; if AudioContext is 24kHz, resampling artifacts cause crackling. Match both to same rate.

## Multi-Provider Pattern Propagation

When you change code in ONE voice provider path, **proactively check all other providers for the same pattern.**

After changing any provider-specific code, search for the same pattern across other providers:

```bash
rg "function_name_you_changed" path/to/voice/ --type py
```

Common propagation patterns:

| Change Type | Check |
|---|---|
| Greeting logic | Each provider handles greeting differently — verify each |
| Tool call execution | xAI/OpenAI use `function_call`, ElevenLabs uses `client_tool_result`, Gemini uses `tool_response` |
| Transcript handling | Each provider formats transcripts differently |
| Error/disconnect handling | Each provider has different error codes and reconnection patterns |
| Session cleanup | Ensure all providers release resources on disconnect |

Report format when propagation needed:

```
Changed: xAI greeting in test_session.py
Checked: OpenAI (same pattern, OK), ElevenLabs (different mechanism, OK), Gemini (needs same fix → applied)
```

When propagation is NOT needed: provider-specific quirks that are intentionally different (Gemini's `v1alpha` requirement, ElevenLabs' PCM sample rate).

## Gemini Live API — Critical Patterns

### Model Names

Gemini Live API model names change frequently. Always verify against the official capabilities doc before assuming any model name. Check:
- https://ai.google.dev/gemini-api/docs/live-api/capabilities
- The actual `gemini_client.py` file in your project

Older models like `gemini-2.5-flash-native-audio-latest` get retired when newer ones ship. Don't assume your codebase reflects the current state.

### Tool Declaration Format

Use SDK types with `parameters_json_schema` (NOT `parameters`):

```python
types.FunctionDeclaration(
    name="book_appointment",
    description="...",
    parameters_json_schema={"type": "object", "properties": {...}},
)
```

The `parameters` field converts to Google's Schema type (uppercase `"STRING"`) which breaks function calling in the Live API. Always sanitize the schema first.

### Greeting / Turn Initiation

Use `session.send_realtime_input(text=...)` to kick off a turn (e.g. greeting). `send_client_content` is reserved for **initial context seeding only** — using it mid-conversation closes the bidi stream after the model responds.

If you must use `send_client_content` (initial seed), wrap `session.receive()` in `while True` to restart the iterator after the close.

### Session Resumption

Always enabled. First connect: `types.SessionResumptionConfig(handle=None)`. Reconnect after 1008: pass the saved handle. Capture handles from `response.session_resumption_update` events.

### Per-Model Config Support

Some Gemini config fields are model-specific. `enable_affective_dialog` and `proactivity` are NOT supported on `gemini-3.1-flash-live-preview` — forwarding either causes WS 1007 "Unknown name" at session setup. Verify per-model support before adding new config fields.

### Audio + Modalities

- Most Live API models do NOT support `response_modalities=["TEXT"]` — audio only
- Audio: typically 16kHz PCM input, 24kHz PCM output

## ElevenLabs — Critical Patterns

### Variable Substitution Required

ElevenLabs greeting text with unresolved `{{variable}}` template patterns causes WS 1008 close. Always resolve all variables before sending.

### Sample Rate

ElevenLabs sends 16kHz PCM. AudioContext must match (16kHz, NOT 24kHz). Mismatch causes audible crackling.

## xAI — Critical Patterns

### Built-in Tools

`web_search` and `x_search` are built-in tools — don't redefine them as functions. Just enable them in the session config.

### Temperature Floor

Some xAI models reject temperature < 0.6. Use 0.7-1.0 for natural-sounding speech.

### `response.cancel` Not Supported

Don't try to cancel an in-flight response on xAI. Wait for the response to complete or close the session.

## OpenAI Realtime — Critical Patterns

### Initialization Order

Wait for `session.created` event before sending `session.update`. Sending update before created causes the session to drop the update silently.

### Audio Sample Rate

OpenAI Realtime uses 24kHz PCM. Match AudioContext to 24kHz.

### Function Call Format

OpenAI Realtime uses `function_call` events with `call_id` — same shape as text Chat Completions but delivered as streaming events. Handle `function_call_arguments_delta` if you want to start work before the call completes.

## Outbound Call Pre-Flight Checks

Block outbound calls if conditions are wrong:
- Recent inbound text reply (don't call them mid-text-conversation)
- Human takeover active
- Appointment already booked
- DNC list match

Use specific exception codes for each veto type so the caller can react appropriately.

## Contact Intelligence Context

If your project enriches caller context (CRM lookups, prior conversation), make the lookup path explicit and consistent across providers. Caller context should land in `dynamic_variables` (or your provider's equivalent) before the greeting.
