---
name: gemini-voice
description: Gemini Native Audio Live API reference — patterns, gotchas, tool format, session lifecycle, and debugging. Use when working on Gemini voice agents or debugging Gemini 1008/connection/function-calling issues.
---

# Gemini Live API Reference

Patterns and gotchas for the Gemini Live API (real-time bidirectional voice).

## Model Selection

Gemini Live API model names change frequently. Always verify against the official capabilities matrix:

- https://ai.google.dev/gemini-api/docs/live-api/capabilities

As of writing, half-cascade Live API models include `gemini-3.1-flash-live-preview` and similar. **Check before assuming.**

## SDK Setup

```python
from google import genai
from google.genai import types

client = genai.Client(api_key=API_KEY)
# No http_options needed for current models
```

## Tool Declaration Format

Use `parameters_json_schema` (NOT `parameters`):

```python
function_declarations = [
    types.FunctionDeclaration(
        name="book_appointment",
        description="Book an appointment for the user",
        parameters_json_schema={  # Raw JSON Schema, not Google Schema type
            "type": "object",
            "properties": {
                "date": {"type": "string"},
                "time": {"type": "string"},
            },
            "required": ["date", "time"],
        },
    ),
]
```

The `parameters` field converts to Google's Schema type (uppercase `"STRING"`) which BREAKS function calling. Always use `parameters_json_schema`.

## Session Lifecycle

```python
async with client.aio.live.connect(
    model=MODEL_NAME,
    config=types.LiveConnectConfig(
        response_modalities=["AUDIO"],  # TEXT not supported on most Live models
        tools=[types.Tool(function_declarations=function_declarations)],
        session_resumption=types.SessionResumptionConfig(handle=None),
    ),
) as session:
    # Send audio
    await session.send_realtime_input(audio=audio_blob)

    # Receive
    async for response in session.receive():
        if response.data:
            # Audio output
            ...
        if response.tool_call:
            # Function call
            ...
        if response.session_resumption_update:
            # Save handle for reconnect
            saved_handle = response.session_resumption_update.new_handle
```

## Greeting / Turn Initiation

Use `send_realtime_input(text=...)` to kick off a turn:

```python
await session.send_realtime_input(text="Greet the user warmly.")
```

`send_client_content` is reserved for **initial context seeding only**. Using it mid-conversation closes the bidi stream after the model responds.

## Session Resumption

Always enabled. First connect: pass `handle=None`. After WS 1008 close (server-initiated), reconnect with the last saved handle to resume from where you were.

## Per-Model Config Support

Not all config fields work on all models. Common gotchas:

| Field | Supported on |
|---|---|
| `enable_affective_dialog` | Native audio models only (NOT half-cascade) |
| `proactivity` | Native audio models only |
| `response_modalities=["TEXT"]` | NOT supported on most Live models — use audio |

Forwarding unsupported fields causes WS 1007 "Unknown name" at session setup.

## Audio Format

- **Input:** 16kHz PCM, 16-bit, mono, little-endian
- **Output:** 24kHz PCM, 16-bit, mono, little-endian

Match AudioContext output sample rate to 24kHz to avoid resampling artifacts.

## Common Close Codes

| Code | Cause |
|---|---|
| 1000 | Normal closure |
| 1007 | Unknown config field — check per-model support matrix |
| 1008 | Policy violation OR model decided to close — reconnect with session resumption handle |
| 1011 | Server error |

## Debugging

If you see persistent 1008 closes:
1. Check the model name is current (capabilities matrix)
2. Check no unsupported config fields
3. Check tool declarations use `parameters_json_schema`
4. Check audio sample rate is 16kHz
5. Try reconnecting with the saved session resumption handle
