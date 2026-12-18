"""Scorer service. Step 3: health check, /events and /metrics."""
import json
import os
import time
from contextlib import asynccontextmanager
from typing import Literal, Optional

from fastapi import FastAPI, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from pydantic import BaseModel

from rules import prepare_injection_examples, score_event

# Where the two list files live. Set these as environment variables to move them.
PHISHING_FILE = os.environ.get("PHISHING_FILE", "data/raw/phishing_domains_active.txt")
INJECTIONS_FILE = os.environ.get("INJECTIONS_FILE", "data/raw/prompt_injections.jsonl")


LABELS = ["ok", "phishing", "blocked_tool", "unreviewed_tool", "data_leak", "prompt_injection"]

EVENTS_SCORED = Counter("radar_events_scored_total", "Events scored, by label", ["label"])
SCORING_SECONDS = Histogram(
    "radar_scoring_seconds", "Time spent scoring one event",
    buckets=(0.0005, 0.001, 0.0025, 0.005, 0.01, 0.05, 0.1, 0.5),
)
EVENT_LAG_SECONDS = Histogram(
    "radar_event_lag_seconds", "Seconds from event creation to scored (the SLO)",
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2, 5, 10, 30, 60),
)
for _label in LABELS:
    EVENTS_SCORED.labels(_label)  # create each series at 0, so graphs start at 0 not "no data"


class Event(BaseModel):
    """The shape of one incoming event. Anything else in the JSON is ignored."""
    id: str
    ts: float
    user: str
    type: Literal["page_visit", "ai_prompt"]
    domain: str
    tool_status: Optional[Literal["approved", "unreviewed", "blocked"]] = None
    text: Optional[str] = None


@asynccontextmanager
async def lifespan(app):
    # Runs once when the server starts: read the lists into memory.
    with open(PHISHING_FILE) as f:
        app.state.phishing = {line.strip().lower() for line in f if line.strip()}
    with open(INJECTIONS_FILE) as f:
        rows = [json.loads(line) for line in f]
    app.state.injections = prepare_injection_examples([r["text"] for r in rows if r["label"] == 1])
    yield


app = FastAPI(title="radar-scorer", lifespan=lifespan)


@app.get("/healthz")
def healthz():
    return {"status": "ok"}


@app.post("/events")
def post_event(event: Event):
    started = time.perf_counter()
    score, label = score_event(
        event.model_dump(exclude_none=True), app.state.phishing, app.state.injections
    )
    SCORING_SECONDS.observe(time.perf_counter() - started)
    EVENT_LAG_SECONDS.observe(max(0.0, time.time() - event.ts))
    EVENTS_SCORED.labels(label).inc()
    return {"id": event.id, "score": score, "label": label}


@app.get("/metrics", include_in_schema=False)
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
