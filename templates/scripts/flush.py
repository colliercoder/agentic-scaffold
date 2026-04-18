"""
Memory flush worker — two-phase auto-memory pipeline.

Spawned as a background process by .claude/hooks/{session-end,pre-compact}.py.
Reads pre-extracted conversation context from a temp file and runs:

  Phase 1 (EXTRACT) — Agent SDK call with prompts/extract.md, Read-only tools.
                      Output: structured items with trust markers.

  Phase 2 (ROUTE)   — Agent SDK call with prompts/route.md, no tools.
                      Output: JSON list of operations targeting whitelisted files.

  Phase 3 (EXECUTE) — Deterministic Python. Validates each operation against
                      a strict whitelist, then writes append-only with HTML
                      comment tags showing source session and trust marker.

  Phase 4 (COMMIT)  — Auto-commits memory/ to its local git repo so every
                      auto-write is revertable.

  Phase 5 (FALLBACK) — If routing fails or produces no valid operations, the
                      raw extraction output is written to learnings/auto/ for
                      manual review.

Recursion safety: spawning Claude Code via the Agent SDK would re-fire the
SessionEnd hook on the spawned subprocess. We set CLAUDE_INVOKED_BY before
ANY imports so the hook bails out immediately when it inherits the env.

Usage:
    uv run python flush.py <context_file.md> <session_id>

Configuration:
    The MEMORY_DIR is auto-derived from the project path. To override, set
    AGENTIC_SCAFFOLD_MEMORY_DIR in the environment.

    The ALLOWED_APPEND_FILES whitelist below controls which learnings/ files
    can receive auto-promoted entries. Add files here as your project grows.
"""

from __future__ import annotations

# Recursion guard MUST come before any import that could trigger Claude.
import os

os.environ["CLAUDE_INVOKED_BY"] = "memory_flush"

import asyncio
import json
import logging
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

# === Path constants ===

SCRIPTS_DIR = Path(__file__).resolve().parent
PROMPTS_DIR = SCRIPTS_DIR / "prompts"
REPO_ROOT = SCRIPTS_DIR.parent.parent
LEARNINGS_DIR = REPO_ROOT / "learnings"
AUTO_DIR = LEARNINGS_DIR / "auto"


def _derive_memory_dir() -> Path:
    """Compute the user-level memory dir for this project.

    Claude Code stores per-project state at ~/.claude/projects/<slug>/ where
    <slug> is the absolute repo path with `/` replaced by `-`. We mirror that
    convention so memory lives next to Claude's other per-project state.

    Override via env var AGENTIC_SCAFFOLD_MEMORY_DIR.
    """
    override = os.environ.get("AGENTIC_SCAFFOLD_MEMORY_DIR")
    if override:
        return Path(override)
    slug = str(REPO_ROOT.resolve()).replace(os.sep, "-")
    return Path.home() / ".claude" / "projects" / slug / "memory"


MEMORY_DIR = _derive_memory_dir()
MEMORY_AUTO_DIR = MEMORY_DIR / "auto"
MEMORY_INDEX = MEMORY_DIR / "MEMORY.md"
STATE_FILE = SCRIPTS_DIR / ".flush-state.json"
LOG_FILE = SCRIPTS_DIR / "flush.log"

logging.basicConfig(
    filename=str(LOG_FILE),
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)

# === Whitelist of files the routing executor is allowed to write to ===
# Any operation targeting a file outside this list is rejected at validation time.
# Customize this for your project. Each entry must point to an EXISTING file.
ALLOWED_APPEND_FILES = {
    "learnings/authentication.md",
    "learnings/database.md",
    "learnings/deployment.md",
    "learnings/frontend.md",
    "learnings/backend.md",
    "learnings/integrations.md",
    "learnings/testing.md",
    "learnings/debugging/dead-ends.md",
}

ALLOWED_TRUST_MARKERS = {"stated", "observed"}

MEMORY_FILENAME_PATTERN = re.compile(r"^(feedback|project)_[a-z0-9_]+\.md$")

# Markers for the auto-promoted index section in MEMORY.md
MEMORY_INDEX_BEGIN = "<!-- BEGIN auto-promoted-index -->"
MEMORY_INDEX_END = "<!-- END auto-promoted-index -->"


# === State management ===


def load_state() -> dict:
    if STATE_FILE.exists():
        try:
            return json.loads(STATE_FILE.read_text(encoding="utf-8"))
        except (json.JSONDecodeError, OSError):
            pass
    return {}


def save_state(state: dict) -> None:
    STATE_FILE.write_text(json.dumps(state), encoding="utf-8")


# === Phase 1: extraction ===


def load_prompt(name: str) -> str:
    return (PROMPTS_DIR / name).read_text(encoding="utf-8")


async def run_extraction(context: str) -> str:
    """Phase 1: extract high-signal items from the transcript with trust markers.

    Read tool is enabled so the extractor can consult existing curated content
    in memory/ and learnings/ before extracting. This avoids duplicates and
    contradictions and gives the system primitive self-awareness without any
    feedback loop or prompt modification.
    """
    from claude_agent_sdk import (
        AssistantMessage,
        ClaudeAgentOptions,
        ResultMessage,
        TextBlock,
        query,
    )

    template = load_prompt("extract.md")
    prompt = template.replace("__CONTEXT__", context).replace(
        "__MEMORY_INDEX__", str(MEMORY_INDEX)
    )
    response = ""

    try:
        async for message in query(
            prompt=prompt,
            options=ClaudeAgentOptions(
                cwd=str(REPO_ROOT),
                # Read-only access so the extractor can consult existing curated
                # content. No Write, no Edit, no Bash — extraction never modifies
                # files. The deterministic Python executor handles all writes.
                allowed_tools=["Read"],
                max_turns=8,
            ),
        ):
            if isinstance(message, AssistantMessage):
                for block in message.content:
                    if isinstance(block, TextBlock):
                        response += block.text
            elif isinstance(message, ResultMessage):
                pass
    except Exception as e:
        import traceback

        logging.error("Phase 1 (extract) error: %s\n%s", e, traceback.format_exc())
        response = f"FLUSH_ERROR: {type(e).__name__}: {e}"

    return response


# === Phase 2: routing ===


async def run_routing(extraction_output: str, session_id: str) -> str:
    """Phase 2: ask the LLM to produce a JSON list of write operations."""
    from claude_agent_sdk import (
        AssistantMessage,
        ClaudeAgentOptions,
        ResultMessage,
        TextBlock,
        query,
    )

    template = load_prompt("route.md")
    prompt = template.replace("__SESSION_ID__", session_id).replace(
        "__EXTRACTION_OUTPUT__", extraction_output
    )
    response = ""

    try:
        async for message in query(
            prompt=prompt,
            options=ClaudeAgentOptions(
                cwd=str(REPO_ROOT),
                allowed_tools=[],
                max_turns=2,
            ),
        ):
            if isinstance(message, AssistantMessage):
                for block in message.content:
                    if isinstance(block, TextBlock):
                        response += block.text
            elif isinstance(message, ResultMessage):
                pass
    except Exception as e:
        import traceback

        logging.error("Phase 2 (route) error: %s\n%s", e, traceback.format_exc())
        response = ""

    return response


def parse_routing_response(text: str) -> list[dict]:
    """Pull the JSON object from the routing response, return its operations list."""
    if not text or not text.strip():
        return []

    cleaned = text.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned)
        cleaned = re.sub(r"\s*```$", "", cleaned)

    try:
        obj = json.loads(cleaned)
    except json.JSONDecodeError:
        match = re.search(r"\{.*\}", cleaned, re.DOTALL)
        if not match:
            logging.error("Routing response was not valid JSON: %r", text[:200])
            return []
        try:
            obj = json.loads(match.group(0))
        except json.JSONDecodeError as e:
            logging.error("Routing JSON parse failed even after extraction: %s", e)
            return []

    if not isinstance(obj, dict):
        logging.error("Routing response is not a JSON object")
        return []

    ops = obj.get("operations", [])
    if not isinstance(ops, list):
        logging.error("Routing 'operations' is not a list")
        return []

    return ops


def validate_operation(op: dict) -> tuple[bool, str]:
    """Return (ok, reason). Reject anything that doesn't match the strict schema."""
    if not isinstance(op, dict):
        return False, "operation is not an object"

    op_type = op.get("type")
    if op_type not in ("append_existing", "create_memory", "discard"):
        return False, f"unknown type: {op_type!r}"

    trust = op.get("trust")
    if op_type != "discard" and trust not in ALLOWED_TRUST_MARKERS:
        return False, f"trust marker {trust!r} not in {ALLOWED_TRUST_MARKERS}"

    if op_type == "append_existing":
        target = op.get("file", "")
        if target not in ALLOWED_APPEND_FILES:
            return False, f"file not in whitelist: {target!r}"
        if not op.get("content", "").strip():
            return False, "empty content"
        return True, ""

    if op_type == "create_memory":
        filename = op.get("file", "")
        if not MEMORY_FILENAME_PATTERN.match(filename):
            return False, f"filename does not match feedback_*.md or project_*.md: {filename!r}"
        if not op.get("title", "").strip():
            return False, "missing title"
        if not op.get("description", "").strip():
            return False, "missing description"
        body = op.get("body", "")
        if not body.strip():
            return False, "empty body"
        if filename.startswith("feedback_") and "**Why:**" not in body:
            return False, "feedback memory missing **Why:** section"
        return True, ""

    if op_type == "discard":
        return True, ""

    return False, "unreachable"


# === Phase 3: execute operations ===


def auto_tag(session_id: str, trust: str) -> str:
    """Return the HTML comment tag prepended to every auto-promoted block."""
    now = datetime.now(timezone.utc).astimezone().strftime("%Y-%m-%dT%H:%M")
    short_sid = session_id[:8] if session_id else "unknown"
    return f"<!-- auto-promoted {now} session={short_sid} trust={trust} -->"


def append_to_curated_file(rel_path: str, content: str, session_id: str, trust: str) -> None:
    """Append a tagged bullet block to a whitelisted curated file."""
    target = REPO_ROOT / rel_path
    target.parent.mkdir(parents=True, exist_ok=True)

    tag = auto_tag(session_id, trust)
    bullet = content.strip()
    if not bullet.startswith("-"):
        bullet = f"- {bullet}"

    existing = target.read_text(encoding="utf-8") if target.exists() else ""

    if "## Auto-promoted entries" in existing:
        addition = f"\n{tag}\n{bullet}\n"
        with open(target, "a", encoding="utf-8") as f:
            f.write(addition)
    else:
        sep = "\n\n---\n\n" if existing.strip() and not existing.endswith("\n\n") else ""
        addition = (
            f"{sep}## Auto-promoted entries\n\n"
            "<!-- This section is managed by .claude/scripts/flush.py. "
            "Items are auto-extracted from session transcripts. Review and curate. -->\n\n"
            f"{tag}\n{bullet}\n"
        )
        with open(target, "a", encoding="utf-8") as f:
            f.write(addition)

    logging.info("APPEND %s (%d chars)", rel_path, len(bullet))


def create_memory_file(filename: str, title: str, body: str, session_id: str, trust: str) -> None:
    """Create a new file under memory/auto/ with the auto-promotion tag."""
    MEMORY_AUTO_DIR.mkdir(parents=True, exist_ok=True)
    target = MEMORY_AUTO_DIR / filename

    if target.exists():
        tag = auto_tag(session_id, trust)
        with open(target, "a", encoding="utf-8") as f:
            f.write(f"\n\n{tag}\n\n{body.strip()}\n")
        logging.info("APPEND-MEMORY %s (existing file, appended follow-up)", filename)
        return

    memory_type = "feedback" if filename.startswith("feedback_") else "project"
    tag = auto_tag(session_id, trust)
    frontmatter = (
        "---\n"
        f"name: {title}\n"
        f"description: {title}\n"
        f"type: {memory_type}\n"
        f"source: auto-promoted\n"
        "---\n\n"
    )
    content = f"{frontmatter}{tag}\n\n{body.strip()}\n"
    target.write_text(content, encoding="utf-8")
    logging.info("CREATE-MEMORY %s", filename)


def update_memory_index(filename: str, description: str) -> None:
    """Add an entry to the auto-promoted-index section of MEMORY.md."""
    if not MEMORY_INDEX.exists():
        logging.warning("MEMORY.md not found at %s, skipping index update", MEMORY_INDEX)
        return

    content = MEMORY_INDEX.read_text(encoding="utf-8")
    entry = f"- [Auto: {filename[:-3]}](auto/{filename}) — {description.strip()}"

    if MEMORY_INDEX_BEGIN in content and MEMORY_INDEX_END in content:
        before_end, _, rest = content.partition(MEMORY_INDEX_END)
        new_content = f"{before_end}{entry}\n{MEMORY_INDEX_END}{rest}"
    else:
        section = (
            f"\n{MEMORY_INDEX_BEGIN}\n"
            "## Auto-promoted memories\n\n"
            "<!-- Managed by .claude/scripts/flush.py. Review and curate. -->\n\n"
            f"{entry}\n"
            f"{MEMORY_INDEX_END}\n"
        )
        new_content = content.rstrip() + "\n" + section

    MEMORY_INDEX.write_text(new_content, encoding="utf-8")
    logging.info("INDEX-UPDATE %s", filename)


def execute_operations(operations: list[dict], session_id: str) -> tuple[int, int, list[str]]:
    """Validate and execute each operation. Returns (applied, rejected, errors).

    Set FLUSH_DRY_RUN=1 in the env to validate operations without writing.
    """
    dry_run = os.environ.get("FLUSH_DRY_RUN") == "1"
    if dry_run:
        logging.info("DRY RUN — no files will be written")

    applied = 0
    rejected = 0
    errors: list[str] = []
    memory_touched = False

    for i, op in enumerate(operations):
        ok, reason = validate_operation(op)
        if not ok:
            rejected += 1
            errors.append(f"op[{i}] rejected: {reason}")
            logging.warning("op[%d] REJECT: %s — %r", i, reason, op)
            continue

        op_type = op["type"]

        try:
            if op_type == "append_existing":
                if dry_run:
                    logging.info(
                        "op[%d] DRY-APPEND %s: %s",
                        i,
                        op["file"],
                        op["content"][:120],
                    )
                else:
                    append_to_curated_file(
                        op["file"], op["content"], session_id, op["trust"]
                    )
                applied += 1
            elif op_type == "create_memory":
                if dry_run:
                    logging.info(
                        "op[%d] DRY-CREATE %s: %s",
                        i,
                        op["file"],
                        op.get("title", ""),
                    )
                else:
                    create_memory_file(
                        op["file"], op["title"], op["body"], session_id, op["trust"]
                    )
                    update_memory_index(op["file"], op["description"])
                memory_touched = True
                applied += 1
            elif op_type == "discard":
                logging.info("op[%d] DISCARD: %s", i, op.get("reason", ""))
        except Exception as e:
            rejected += 1
            errors.append(f"op[{i}] write failed: {e}")
            logging.error("op[%d] WRITE FAILED: %s", i, e)

    if memory_touched and not dry_run:
        commit_memory_changes(session_id)

    return applied, rejected, errors


# === Phase 4: commit memory ===


def commit_memory_changes(session_id: str) -> None:
    """Auto-commit memory/ changes so every auto-write is revertable via git."""
    if not (MEMORY_DIR / ".git").exists():
        logging.warning("memory/.git missing — skipping auto-commit")
        return

    try:
        subprocess.run(
            ["git", "add", "-A"],
            cwd=str(MEMORY_DIR),
            check=True,
            capture_output=True,
        )
        status = subprocess.run(
            ["git", "diff", "--cached", "--quiet"],
            cwd=str(MEMORY_DIR),
            capture_output=True,
        )
        if status.returncode == 0:
            return
        msg = f"auto-promoted from session {session_id[:8]}"
        subprocess.run(
            ["git", "commit", "-q", "-m", msg],
            cwd=str(MEMORY_DIR),
            check=True,
            capture_output=True,
        )
        logging.info("COMMIT memory/ — %s", msg)
    except subprocess.CalledProcessError as e:
        logging.error("memory commit failed: %s\n%s", e, e.stderr.decode() if e.stderr else "")


# === Phase 5: fallback to raw layer ===


def write_to_raw_layer(extraction_output: str, session_id: str) -> Path:
    """Write the raw extraction to learnings/auto/YYYY-MM-DD.md when routing fails."""
    today = datetime.now(timezone.utc).astimezone()
    date_str = today.strftime("%Y-%m-%d")
    log_path = AUTO_DIR / f"{date_str}.md"

    AUTO_DIR.mkdir(parents=True, exist_ok=True)

    if not log_path.exists():
        header = (
            f"# Auto-Captured Session Log: {date_str}\n\n"
            "> Auto-extracted items that the routing step could not place in a "
            "curated file. Review manually and either promote or delete.\n\n"
            "---\n\n"
        )
        log_path.write_text(header, encoding="utf-8")

    time_str = today.strftime("%H:%M")
    short_sid = session_id[:8] if session_id else "unknown"
    entry = (
        f"## Session {time_str} (`{short_sid}`)\n\n"
        f"{extraction_output.strip()}\n\n---\n\n"
    )

    with open(log_path, "a", encoding="utf-8") as f:
        f.write(entry)

    return log_path


# === Main ===


def main() -> None:
    if len(sys.argv) < 3:
        logging.error("Usage: %s <context_file.md> <session_id>", sys.argv[0])
        sys.exit(1)

    context_file = Path(sys.argv[1])
    session_id = sys.argv[2]

    logging.info(
        "flush.py started for session %s, context: %s", session_id, context_file
    )

    if not context_file.exists():
        logging.error("Context file not found: %s", context_file)
        return

    state = load_state()
    if (
        state.get("session_id") == session_id
        and time.time() - state.get("timestamp", 0) < 60
    ):
        logging.info("Skipping duplicate flush for session %s", session_id)
        context_file.unlink(missing_ok=True)
        return

    context = context_file.read_text(encoding="utf-8").strip()
    if not context:
        logging.info("Empty context, skipping")
        context_file.unlink(missing_ok=True)
        return

    logging.info("Phase 1 EXTRACT: session %s, %d chars", session_id, len(context))
    extraction = asyncio.run(run_extraction(context))

    if not extraction.strip():
        logging.info("Phase 1: empty result")
    elif "FLUSH_OK" in extraction and len(extraction.strip()) < 50:
        logging.info("Phase 1: FLUSH_OK (nothing worth saving)")
    elif extraction.startswith("FLUSH_ERROR"):
        logging.error("Phase 1: %s", extraction)
        write_to_raw_layer(extraction, session_id)
    else:
        logging.info("Phase 2 ROUTE: %d chars of extraction", len(extraction))
        routing_text = asyncio.run(run_routing(extraction, session_id))

        if not routing_text.strip():
            logging.warning("Phase 2: empty routing response, falling back to raw layer")
            write_to_raw_layer(extraction, session_id)
        else:
            operations = parse_routing_response(routing_text)
            logging.info("Phase 2: %d operations parsed", len(operations))

            if not operations:
                logging.info("Phase 2: no operations, falling back to raw layer")
                write_to_raw_layer(extraction, session_id)
            else:
                applied, rejected, errors = execute_operations(operations, session_id)
                logging.info(
                    "Phase 3 EXECUTE: %d applied, %d rejected", applied, rejected
                )
                for err in errors:
                    logging.warning("  %s", err)

                if applied == 0:
                    logging.warning(
                        "Phase 3: nothing applied, falling back to raw layer"
                    )
                    write_to_raw_layer(extraction, session_id)

    save_state({"session_id": session_id, "timestamp": time.time()})
    context_file.unlink(missing_ok=True)
    logging.info("Flush complete for session %s", session_id)


if __name__ == "__main__":
    main()
