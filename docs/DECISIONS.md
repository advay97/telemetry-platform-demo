# Decisions

Short records of choices that changed the plan, and why.

## 1. Pin third-party GitHub Actions to full commit hashes

Date: 2026-12-15

**First plan.** Use well-known actions by version tag (for example
`actions/checkout@v7.0.1`) and run the Trivy image scanner through its
official action, also by version tag.

**What we found.** A version tag is only a label that its owner can move.
In March 2026, attackers used stolen credentials to move most of the version
tags of Trivy's GitHub Action to malicious code that stole secrets from the
pipelines that ran it. Any workflow that referenced those tags ran the bad
code. A full commit hash cannot be moved, so workflows pinned to one were
not affected.

**What we do now.**
- Every third-party action in `.github/workflows/` is pinned to a full commit
  hash, with the human-readable version in a comment next to it.
- Trivy will run through its action pinned to a release marked immutable, not by
  downloading and running a script.
- Workflows get a read-only token by default and ask for more only in the
  job that needs it.
- To update an action, look up the new release, check its commit hash, and
  change the hash and the comment together in one reviewed pull request.

**Cost.** Hashes are harder to read and need a manual bump. We accept that
for a pipeline that will hold a registry token.

Sources:
- Aqua Security's account of the incident: https://www.aquasec.com/blog/trivy-supply-chain-attack/
- GitHub's guidance on using third-party actions: https://docs.github.com/en/actions/reference/security/secure-use#using-third-party-actions
