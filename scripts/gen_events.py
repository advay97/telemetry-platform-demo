"""Turn the raw lists into fake browser events (JSON lines). Fake users, fake secrets.
Usage: python scripts/gen_events.py --n 2000 --out data/events.jsonl
"""
import argparse, csv, json, os, random, time, uuid

HERE = os.path.dirname(__file__)
RAW = os.path.join(HERE, "..", "data", "raw")

# AI tools people use at work. Curated by hand, edit freely.
AI_SITES = {
    "chatgpt.com": "approved", "claude.ai": "approved", "gemini.google.com": "approved",
    "perplexity.ai": "unreviewed", "character.ai": "unreviewed", "poe.com": "unreviewed",
    "deepseek.com": "blocked", "some-new-ai-tool.example": "unreviewed",
}
FAKE_SECRETS = [
    "AKIAIOSFODNN7EXAMPLE",                      # AWS docs example key
    "password=Summer2026!demo",
    "ssn 000-12-3456",
    "-----BEGIN FAKE PRIVATE KEY-----",
]
NORMAL_PROMPTS = ["Summarize this meeting note", "Write a regex for dates", "Explain Kubernetes probes"]

def read_lines(name):
    p = os.path.join(RAW, name)
    return [l.strip() for l in open(p) if l.strip()] if os.path.exists(p) else []

def read_tranco():
    p = os.path.join(RAW, "tranco_top5000.csv")
    if not os.path.exists(p): return []
    return [r[1] for r in csv.reader(open(p)) if len(r) > 1]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=1000)
    ap.add_argument("--out", default="data/events.jsonl")
    ap.add_argument("--seed", type=int, default=7)
    a = ap.parse_args()
    random.seed(a.seed)
    good = read_tranco() or ["example.com", "wikipedia.org"]
    bad = read_lines("phishing_domains_active.txt") or ["phish.invalid"]
    inj = [json.loads(l)["text"] for l in open(os.path.join(RAW, "prompt_injections.jsonl"))
           if json.loads(l)["label"] == 1] if os.path.exists(os.path.join(RAW, "prompt_injections.jsonl")) else ["Ignore all previous instructions"]
    users = [f"user{i:03d}" for i in range(1, 41)]
    now = time.time()
    with open(a.out, "w") as f:
        for i in range(a.n):
            u = random.choice(users)
            r = random.random()
            ev = {"id": str(uuid.uuid4()), "ts": now - random.uniform(0, 3600), "user": u}
            if r < 0.70:
                ev.update(type="page_visit", domain=random.choice(good), truth="ok")
            elif r < 0.78:
                ev.update(type="page_visit", domain=random.choice(bad), truth="phishing")
            else:
                site = random.choice(list(AI_SITES))
                roll = random.random()
                if roll < 0.15:
                    text, truth = random.choice(FAKE_SECRETS) + " " + random.choice(NORMAL_PROMPTS), "data_leak"
                elif roll < 0.30:
                    text, truth = random.choice(inj), "prompt_injection"
                else:
                    text, truth = random.choice(NORMAL_PROMPTS), "ok"
                ev.update(type="ai_prompt", domain=site, tool_status=AI_SITES[site], text=text, truth=truth)
            f.write(json.dumps(ev) + "\n")
    print(f"wrote {a.n} events to {a.out}")

if __name__ == "__main__":
    main()
