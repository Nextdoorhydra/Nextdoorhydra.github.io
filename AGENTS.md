# Codex (and other agents) — read first

1. All rules live in the private handoff repo at **`C:/NDH/Portfolio/handoff`** (main checkout only). Start with `handoff/README.md`.
   - Never clone or create `handoff` inside a worktree. If it is missing there, clone it only at that path:
     `gh repo clone Nextdoorhydra/portfolio-handoff C:/NDH/Portfolio/handoff`
2. Codex account ID is `codex`.
3. Codex has no repo slash command. When the user says "인계 저장" / "컨텍스트 저장" / "save handoff", before ending a session, and before any long or risky step:
   follow `C:/NDH/Portfolio/handoff/PROCEDURE-save-context.md`.
4. Work only in `C:/NDH/Portfolio/.worktrees/<lane>-<desc>`. Never edit or switch branches in `C:/NDH/Portfolio` itself.
