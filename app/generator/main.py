"""Generator service: makes fake browser events stamped 'now' and sends them to the scorer."""
import csv
import json
import os
import random
import signal
import sys
import time
import urllib.request
import uuid

from prometheus_client import Counter, start_http_server

# Settings come from environment variables, so Docker and Kubernetes can change them.
SCORER_URL = os.environ.get("SCORER_URL", "http://localhost:8000/events")
RATE = float(os.environ.get("RATE", "5"))  # events per second
METRICS_PORT = int(os.environ.get("METRICS_PORT", "9100"))
TRANCO_FILE = os.environ.get("TRANCO_FILE", "data/raw/tranco_top5000.csv")
PHISHING_FILE = os.environ.get("PHISHING_FILE", "data/raw/phishing_domains_active.txt")
INJECTIONS_FILE = os.environ.get("INJECTIONS_FILE", "data/raw/prompt_injections.jsonl")

AI_SITES = {
    "chatgpt.com": "approved", "claude.ai": "approved", "gemini.google.com": "approved",
    "perplexity.ai": "unreviewed", "character.ai": "unreviewed", "poe.com": "unreviewed",
    "deepseek.com": "blocked", "some-new-ai-tool.example": "unreviewed",
}
FAKE_SECRETS = [
    "AKIAIOSFODNN7EXAMPLE",
    "password=Summer2026!demo",
    "ssn 000-12-3456",
    "-----BEGIN FAKE PRIVATE KEY-----",
]
NORMAL_PROMPTS = ["Summarize this meeting note", "Write a regex for dates", "Explain Kubernetes probes"]
USERS = [f"user{i:03d}" for i in range(1, 41)]

SENT = Counter("radar_generator_events_sent_total", "Events sent to the scorer", ["result"])
for _result in ("ok", "error"):
    SENT.labels(_result)


def load_lists():
    """Read the three data files. If one is missing, stop with an error. No silent fallback."""
    with open(TRANCO_FILE) as f:
        good = [row[1] for row in csv.reader(f) if len(row) > 1]
    with open(PHISHING_FILE) as f:
        bad = [line.strip() for line in f if line.strip()]
    with open(INJECTIONS_FILE) as f:
        rows = [json.loads(line) for line in f]
    injections = [r["text"] for r in rows if r["label"] == 1]
    return good, bad, injections


def make_event(good, bad, injections):
    """Same mix as scripts/gen_events.py, but stamped with the current time and with no `truth`."""
    ev = {"id": str(uuid.uuid4()), "ts": time.time(), "user": random.choice(USERS)}
    r = random.random()
    if r < 0.70:
        ev.update(type="page_visit", domain=random.choice(good))
    elif r < 0.78:
        ev.update(type="page_visit", domain=random.choice(bad))
    else:
        site = random.choice(list(AI_SITES))
        roll = random.random()
        if roll < 0.15:
            text = random.choice(FAKE_SECRETS) + " " + random.choice(NORMAL_PROMPTS)
        elif roll < 0.30:
            text = random.choice(injections)
        else:
            text = random.choice(NORMAL_PROMPTS)
        ev.update(type="ai_prompt", domain=site, tool_status=AI_SITES[site], text=text)
    return ev


def send(ev):
    """POST one event to the scorer. Returns True if it answered 200."""
    req = urllib.request.Request(
        SCORER_URL, data=json.dumps(ev).encode(), headers={"content-type": "application/json"}
    )
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            resp.read()
            return resp.status == 200
    except Exception as e:
        print(f"send failed: {e}", file=sys.stderr, flush=True)
        return False


def main():
    good, bad, injections = load_lists()
    start_http_server(METRICS_PORT)
    for sig in (signal.SIGINT, signal.SIGTERM):  # Ctrl+C is SIGINT, Kubernetes stops pods with SIGTERM
        signal.signal(sig, lambda *_: sys.exit(0))
    print(f"generator started: sending {RATE} events/s to {SCORER_URL}, metrics on :{METRICS_PORT}", flush=True)
    interval = 1.0 / RATE
    next_at = time.monotonic()
    while True:
        ok = send(make_event(good, bad, injections))
        SENT.labels("ok" if ok else "error").inc()
        next_at += interval
        delay = next_at - time.monotonic()
        if delay > 0:
            time.sleep(delay)
        else:
            next_at = time.monotonic()  # fell behind: do not burst to catch up


if __name__ == "__main__":
    main()
