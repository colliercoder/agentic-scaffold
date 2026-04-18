---
name: elevenlabs
description: Build voice AI agents with ElevenLabs. Use when creating voice assistants, customer service bots, interactive voice characters, or any real-time voice conversation experience using ElevenLabs Conversational AI.
---

# ElevenLabs Voice Agent Reference

Patterns and gotchas for building voice agents with ElevenLabs Conversational AI WebSocket API.

## Critical Patterns

### Variable Substitution

Greeting text with unresolved `{{variable}}` template patterns causes WS 1008 close. Always resolve variables BEFORE sending the greeting.

```python
# WRONG — will close session with 1008
greeting = "Hi {{first_name}}, this is your assistant"
session.send_initial_message(greeting)

# CORRECT — resolve first
greeting = "Hi {{first_name}}, this is your assistant".format(first_name=name)
session.send_initial_message(greeting)
```

### Audio Sample Rate

ElevenLabs sends **16kHz PCM**. AudioContext must match.

```javascript
// CORRECT
const audioContext = new AudioContext({ sampleRate: 16000 })

// WRONG — causes audible crackling from resampling
const audioContext = new AudioContext({ sampleRate: 24000 })
```

### Tool Call Dead Air

When the agent calls a tool, the user hears silence until the tool returns. For slow tools, use:

```python
{
    "name": "lookup_customer",
    "expects_response": True,
    "force_pre_tool_speech": "Let me look that up...",
    "tool_call_sound": True,  # Plays a short audio cue
}
```

For fire-and-forget tools (logging, webhooks), use `expects_response: False` to avoid blocking the conversation.

### Tool Result Format

ElevenLabs uses `client_tool_result` events. The `tool_call_id` format differs from OpenAI/xAI — match exactly what came in the `client_tool_call` event.

```python
{
    "type": "client_tool_result",
    "tool_call_id": "<from client_tool_call event>",
    "result": "...",  # String, not JSON
}
```

### End Call Pattern

Use the agent's `end_call` tool, not WebSocket close from the client side. Closing the WebSocket abruptly truncates the agent's final words.

## Session Lifecycle

1. Open WebSocket to `wss://api.elevenlabs.io/v1/convai/conversation?agent_id=<id>`
2. Send `conversation_initiation_client_data` with dynamic variables
3. Optionally send a custom greeting
4. Stream user audio in 16kHz PCM
5. Receive agent audio in 16kHz PCM
6. Handle `client_tool_call` events
7. Send `client_tool_result` for each tool call
8. Wait for agent's end_call tool OR close from server side

## Common Errors

| WebSocket Close Code | Cause |
|---|---|
| 1000 | Normal closure |
| 1008 | Policy violation (unresolved template variables, invalid agent_id) |
| 1011 | Server error (rate limit, internal) |
| 1006 | Abnormal close (network issue) |

## Reference

- Official docs: https://elevenlabs.io/docs/conversational-ai
- WebSocket API: https://elevenlabs.io/docs/api-reference/websockets
