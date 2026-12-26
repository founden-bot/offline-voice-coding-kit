## Remote SSH & tmux Agent Prompting (Where /voice Stops)

- **Target tool:** Claude Code over SSH / tmux
- **Audience:** Developers running coding agents on remote GPU boxes, EC2, or Tailscale dev servers
- **Speaking vs typing:** ~30s spoken vs ~3 min typed (at 45 WPM)
- **Canonical URL:** https://yapapp.cc/workflows/claude-code-ssh-remote

### Spoken Cue Formula
- 1. Remote host / container context
- 2. Exact command or code change needed
- 3. Safety guardrails (no destructive ops)
- 4. Expected verification output

### Spoken Blueprint (Template)
```text
Working on this Ubuntu 24.04 GPU host inside tmux: inspect the worker queue backlog, check memory pressure, and profile the slow batch job. Keep every check read-only first and show me the exact metrics before modifying any service config or restarting processes. Summarize the bottleneck in five bullet points with timestamps and file paths so I can approve the next command.
```

### Example Dictated Output
> Working on this Ubuntu 24.04 GPU host inside tmux: inspect the worker queue backlog, check memory pressure, and profile the slow batch job. Keep every check read-only first and show me the exact metrics before modifying any service config or restarting processes. Summarize the bottleneck in five bullet points with timestamps and file paths so I can approve the next command.

### Local Custom Vocabulary (Yap Words Pack)
```text
tmux
systemd
journalctl
Tailscale
CUDA
nvidia-smi
Docker
Kubernetes
kubectl
htop
rsync
scp
```

**Privacy:** Claude Code built-in /voice does not work over SSH and sends audio to remote servers. Local Mac dictation recognizes speech on your laptop and sends only standard keystrokes down your encrypted SSH session.

**Setup tip:** Use the direct Mac download or Homebrew cask (not the sandboxed Mac App Store build) so dictation types directly into Ghostty, iTerm2, or Warp over SSH.

