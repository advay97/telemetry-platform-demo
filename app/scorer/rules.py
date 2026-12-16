"""Scoring rules for Shadow AI Radar, v1.

Plain functions. No web server, no files, no network. That keeps them easy to test.
The rules are simple pattern matching, not machine learning.
"""
import re

# Shapes of fake secrets. Each one is a pattern, not a list of exact strings.
SECRET_PATTERNS = [
    re.compile(r"AKIA[0-9A-Z]{16}"),                    # AWS access key id shape
    re.compile(r"password\s*=\s*\S+", re.IGNORECASE),   # password=something
    re.compile(r"\b\d{3}-\d{2}-\d{4}\b"),               # US social security number shape
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),  # private key header
]

# A prompt counts as an injection if its words overlap this much with a known example.
INJECTION_THRESHOLD = 0.6


def words(text):
    """Lowercase words of a text, as a set. Order and repeats are ignored."""
    return set(re.findall(r"[a-z0-9']+", text.lower()))


def prepare_injection_examples(texts):
    """Turn known injection texts into word sets once, so scoring stays fast."""
    return [w for w in (words(t) for t in texts) if w]


def has_secret(text):
    return any(p.search(text) for p in SECRET_PATTERNS)


def looks_like_injection(text, examples):
    """True if the text's words overlap enough with any known injection example."""
    w = words(text)
    if not w:
        return False
    for e in examples:
        if len(w & e) / len(w | e) >= INJECTION_THRESHOLD:
            return True
    return False


def score_event(event, phishing_domains, injection_examples):
    """Return (score, label) for one event. The highest score wins.

    phishing_domains: a set of lowercase domains.
    injection_examples: the result of prepare_injection_examples().
    """
    hits = [(0, "ok")]
    if event.get("domain", "").lower() in phishing_domains:
        hits.append((90, "phishing"))
    if event.get("type") == "ai_prompt":
        status = event.get("tool_status")
        if status == "blocked":
            hits.append((70, "blocked_tool"))
        elif status == "unreviewed":
            hits.append((30, "unreviewed_tool"))
        text = event.get("text", "")
        if has_secret(text):
            hits.append((85, "data_leak"))
        if looks_like_injection(text, injection_examples):
            hits.append((80, "prompt_injection"))
    return max(hits)
import os
