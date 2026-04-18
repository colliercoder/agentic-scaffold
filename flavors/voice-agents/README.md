# Flavor: voice-agents

Opinionated overlay for projects building **AI voice agents** with providers like ElevenLabs, OpenAI Realtime, xAI Voice, and Gemini Live.

## What this adds

- **`rules/voice-agents.md`** — Multi-provider patterns (xAI/OpenAI/ElevenLabs/Gemini), tool-call dead-air avoidance, contact intelligence context, end-call deadlock prevention, audio sample rate matching
- **`rules/phone-numbers.md`** — Phone lifecycle, A2P registration, multi-tenant filtering, source-aware provider API calls
- **`skills/elevenlabs/`** — ElevenLabs-specific reference for voice agent construction
- **`skills/xai-best-practices/`** — xAI Grok voice/realtime API patterns
- **`skills/gemini-voice/`** — Gemini Live API reference (model names, session lifecycle, function calling)

## When to install

- Building voice/phone agents with any of: ElevenLabs Conversational AI, OpenAI Realtime, xAI Voice, Gemini Live
- Project has phone number management (Twilio, Telnyx)
- Multi-provider voice fallback or comparison

## When NOT to install

- Text-only AI projects
- Projects without telephony integration

## Install

```bash
./init.sh --flavor=voice-agents
```

Often paired with `--flavor=saas-python-react,voice-agents`.
