# How to start with Claude Code in VS Code

1. Create an empty public repo on GitHub named `telemetry-platform-demo` (no template, no fork).
2. In this folder, make the first commit and push it:
   ```
   git add .
   git commit -m "Initial project setup"
   git remote add origin https://github.com/<your-github-username>/telemetry-platform-demo.git
   git push -u origin main
   ```
3. Open the folder in VS Code and choose **Dev Containers: Reopen in Container**. It uses the `ghcr.io/advay97/devbox` image, so the tools are already inside. The first build takes a few minutes.
4. Check the tools: `kubectl version --client`, `terraform version`, `gh --version`, `.venv/bin/pytest --version`.
5. Start Claude Code in VS Code (the extension, or `claude` in the terminal). If it is not installed inside the container yet, install it there first.
6. Paste this as your first message:

   Read CLAUDE.md, docs/PROJECT_BRIEF.md and docs/PLAN.md. Then run Phase 0, one step at a time. After each step tell me how to check it and wait for my OK.

7. Later use `/phase 1`, `/checkpoint`, `/explain <file>`, `/wrapup`.

The dev container is tested: it builds, runs as the `vscode` user, and has kubectl, terraform, gh, Docker and pytest. Not yet tried inside it: `kind create cluster`, which is the first check in Phase 0.
