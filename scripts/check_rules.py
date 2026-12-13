"""Run the scoring rules over data/events.jsonl and compare with each event's `truth`.
Usage: python scripts/check_rules.py
`truth` is only read here, to grade the rules. The scorer service never sees it.
"""
import collections, json, os, sys

HERE = os.path.dirname(__file__)
sys.path.insert(0, os.path.join(HERE, "..", "app", "scorer"))
from rules import prepare_injection_examples, score_event

RAW = os.path.join(HERE, "..", "data", "raw")
EVENTS = os.path.join(HERE, "..", "data", "events.jsonl")

# Which labels count as correct for each truth. A normal prompt on a blocked or
# unreviewed tool is still correctly flagged for the tool, so those count as fine.
OK_LABELS = {
    "ok": {"ok", "blocked_tool", "unreviewed_tool"},
    "phishing": {"phishing"},
    "data_leak": {"data_leak"},
    "prompt_injection": {"prompt_injection"},
}

phishing = {l.strip().lower() for l in open(os.path.join(RAW, "phishing_domains_active.txt")) if l.strip()}
rows = [json.loads(l) for l in open(os.path.join(RAW, "prompt_injections.jsonl"))]
injections = prepare_injection_examples([r["text"] for r in rows if r["label"] == 1])

table = collections.Counter()
wrong = []
for line in open(EVENTS):
    ev = json.loads(line)
    score, label = score_event(ev, phishing, injections)
    table[(ev["truth"], label)] += 1
    if label not in OK_LABELS[ev["truth"]]:
        wrong.append((ev["truth"], label, ev["type"], ev.get("text", "")[:80]))

print(f"{'truth':18} {'label':18} count")
for (t, l), n in sorted(table.items()):
    print(f"{t:18} {l:18} {n}")
total = sum(table.values())
print(f"\n{total - len(wrong)} of {total} labelled as expected, {len(wrong)} not")
for w in wrong[:8]:
    print("  not as expected:", w)

# Honest checks on the injection rule, using the dataset's own labels.
# 1) normal prompts (label 0) that the generator never uses: how many get flagged?
# 2) leave one out: score each injection against all the OTHER injections.
from rules import has_secret, looks_like_injection, words

inj_texts = [r["text"] for r in rows if r["label"] == 1]
normal_texts = [r["text"] for r in rows if r["label"] == 0]
flagged = sum(looks_like_injection(t, injections) for t in normal_texts)
secrets = sum(has_secret(t) for t in normal_texts)
sets = [words(t) for t in inj_texts]
caught = 0
for i, t in enumerate(inj_texts):
    others = [s for j, s in enumerate(sets) if j != i and s]
    caught += looks_like_injection(t, others)
print(f"\nnormal prompts flagged as injection: {flagged} of {len(normal_texts)}")
print(f"normal prompts flagged as secret:    {secrets} of {len(normal_texts)}")
print(f"injections caught when unseen:       {caught} of {len(inj_texts)}")
