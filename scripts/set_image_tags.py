"""Point the Helm chart at the images the pipeline just published.

Usage:  python3 scripts/set_image_tags.py <github-owner> <image-tag> [values-file]

It changes two lines for each service in charts/radar/values.yaml:
  repository: radar-scorer   ->   repository: ghcr.io/<owner>/radar-scorer
  tag: "0.1.0"               ->   tag: "<image-tag>"
Standard library only. It stops with an error if anything looks unexpected,
so the pipeline never commits a half-changed file.
"""
import re
import sys
from pathlib import Path

SERVICES = ("scorer", "generator")


def main():
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    owner, tag = sys.argv[1], sys.argv[2]
    default = Path(__file__).resolve().parent.parent / "charts/radar/values.yaml"
    path = Path(sys.argv[3]) if len(sys.argv) == 4 else default

    # Registry names must be lowercase. A tag here is a short or full commit hash.
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", owner):
        sys.exit(f"bad owner: {owner!r}")
    if not re.fullmatch(r"[0-9a-f]{7,40}", tag):
        sys.exit(f"bad tag: {tag!r}")

    text = path.read_text()
    for svc in SERVICES:
        # The repository line, then the tag line right under it.
        pattern = re.compile(
            rf'^([ ]+repository: )(?:ghcr\.io/[a-z0-9-]+/)?radar-{svc}\n([ ]+tag: )"[^"]*"',
            re.MULTILINE,
        )
        text, count = pattern.subn(
            rf'\g<1>ghcr.io/{owner}/radar-{svc}\n\g<2>"{tag}"', text
        )
        if count != 1:
            sys.exit(f"expected exactly 1 match for {svc}, found {count}")
    path.write_text(text)
    print(f"updated {path}: {len(SERVICES)} images -> {tag}")


if __name__ == "__main__":
    main()
