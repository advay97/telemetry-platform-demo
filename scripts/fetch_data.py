"""Download the free public datasets into data/raw. Run on your own machine.
Nothing here is scraped from HTML pages. Every source publishes a file or an API on purpose.
Usage: python scripts/fetch_data.py   (optional: export URLHAUS_AUTH_KEY=...)
"""
import io, os, random, sys, urllib.request, zipfile

RAW = os.path.join(os.path.dirname(__file__), "..", "data", "raw")
os.makedirs(RAW, exist_ok=True)
UA = {"User-Agent": "telemetry-platform-demo/0.1 (personal learning project)"}

def get(url):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()

def save(name, data):
    path = os.path.join(RAW, name)
    with open(path, "wb") as f:
        f.write(data)
    print(f"saved {name}: {len(data):,} bytes")

def tranco():
    # popular sites = the "normal" traffic
    z = zipfile.ZipFile(io.BytesIO(get("https://tranco-list.eu/top-1m.csv.zip")))
    rows = z.read("top-1m.csv").decode().splitlines()[:5000]  # top 5000 is plenty
    save("tranco_top5000.csv", "\n".join(rows).encode())

def phishing_db():
    # MIT licensed, hosted on GitHub, one domain per line
    base = "https://raw.githubusercontent.com/Phishing-Database/Phishing.Database/{}/phishing-domains-ACTIVE.txt"
    for branch in ("master", "main"):
        try:
            lines = get(base.format(branch)).decode().splitlines()
            random.Random(42).shuffle(lines)  # source is sorted, so shuffle (fixed seed) before taking 5000
            lines = lines[:5000]
            save("phishing_domains_active.txt", "\n".join(lines).encode())
            return
        except Exception as e:
            print(f"phishing db ({branch}) failed: {e}")

def urlhaus():
    key = os.environ.get("URLHAUS_AUTH_KEY")
    if not key:
        print("skip urlhaus: set URLHAUS_AUTH_KEY (free key from auth.abuse.ch)")
        return
    save("urlhaus_recent.csv", get(f"https://urlhaus-api.abuse.ch/v2/files/exports/{key}/recent.csv"))

def prompts():
    # labelled prompt injection examples, Apache 2.0
    try:
        from datasets import load_dataset  # pip install datasets
    except ImportError:
        print("skip prompts: pip install datasets")
        return
    ds = load_dataset("deepset/prompt-injections")
    with open(os.path.join(RAW, "prompt_injections.jsonl"), "w") as f:
        import json
        for split in ds:
            for row in ds[split]:
                f.write(json.dumps({"text": row["text"], "label": row["label"]}) + "\n")
    print("saved prompt_injections.jsonl")

if __name__ == "__main__":
    for fn in (tranco, phishing_db, urlhaus, prompts):
        try:
            fn()
        except Exception as e:
            print(f"{fn.__name__} failed: {e}", file=sys.stderr)
