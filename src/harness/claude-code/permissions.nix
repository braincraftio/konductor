# src/harness/claude-code/permissions.nix
# settings.json `permissions` object — the security surface, isolated for review.
#
# Evaluation order (Claude Code): deny → ask → allow; first match wins.
#   allow → auto-approved, no prompt
#   deny  → hard blocked
#   ask   → always prompt
#
# Shipped to the public, so the allow list is deliberately conservative
# (read-only inspection + safe git/gh queries) and the deny list blocks
# destructive git, recursive removal, and reads of secret material.

{
  # default mode: reads run without prompting, but every file edit and Bash
  # command surfaces an interactive CLI yes/no approval prompt. NOT acceptEdits
  # (auto-approves edits), plan (read-only), auto (classifier-gated), dontAsk
  # (auto-denies), or bypassPermissions (skips all checks).
  defaultMode = "default";

  allow = [
    # Read-only inspection
    "Read"
    "Glob"
    "Grep"
    "SendMessage"
    # Safe git queries
    "Bash(git status:*)"
    "Bash(git log:*)"
    "Bash(git diff:*)"
    "Bash(git show:*)"
    "Bash(git branch:*)"
    "Bash(git remote:*)"
    # Safe filesystem inspection
    "Bash(tree:*)"
    "Bash(wc:*)"
    "Bash(find:*)"
    # Safe CI inspection
    "Bash(gh run list:*)"
    "Bash(gh run view:*)"
    # No-auth MCP query from the konductor plugin's deepwiki server
    # (plugin-scoped tool name: mcp__plugin_<plugin>_<server>__<tool>)
    "mcp__plugin_konductor_deepwiki__ask_wiki_question"
    # Read-only kubernetes MCP query
    "mcp__kubernetes__list-k8s-resources"
  ];

  deny = [
    # Destructive git / filesystem
    "Bash(git push:*)"
    "Bash(git reset --hard:*)"
    "Bash(rm -rf:*)"
    # Secret material
    "Read(./.env)"
    "Read(./.env.*)"
    "Read(./secrets/**)"
    "Read(./**/vault.bin)"
    "Read(./**/id_ed25519)"
    "Read(./**/id_rsa)"
  ];

  # git -C runs any subcommand in any repository, so no `git <subcommand>`
  # rule matches it. An ask rule also overrides Claude Code's built-in
  # read-only git approvals.
  ask = [
    "Bash(git -C:*)"
  ];
}
