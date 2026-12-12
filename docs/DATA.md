# Data sources

| Data | Source | Terms | Used for |
| --- | --- | --- | --- |
| Popular sites | Tranco top list, tranco-list.eu | Free, no account | Normal traffic |
| Phishing domains | Phishing.Database on GitHub | MIT license | Bad traffic |
| Malware URLs (optional) | URLhaus, abuse.ch | Free Auth-Key from auth.abuse.ch, fair use, non-commercial | Extra bad traffic |
| Prompt injections | deepset/prompt-injections on Hugging Face | Apache 2.0, 662 labelled prompts | Risky AI prompts |
| AI tool list, fake secrets | Written by hand in `scripts/gen_events.py` | Mine | AI sites and test leaks |

Skipped on purpose: OpenPhish (site blocks automated fetching), PhishTank (needs registration).

## How the data gets in
1. `python scripts/fetch_data.py` downloads each publisher's official file or API link. No HTML scraping.
2. It keeps the top 5,000 popular domains and up to 5,000 active phishing domains (picked at random with a fixed seed, because the source list is sorted) in `data/raw/`.
3. `python scripts/gen_events.py --n 2000 --out data/events.jsonl` builds fake events.

Notes
- `fetch_data.py` was written but not yet run against the real hosts. Run it one source at a time and check each file.
- `data/raw/` is in `.gitignore`. Commit scripts, not raw data.
- Phishing entries are real bad domains. Text only. Never open them.
- Credit the sources in the README.
