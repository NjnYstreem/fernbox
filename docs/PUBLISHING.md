# Maintainer: prepare a public GitHub repository

Working title: **Fernbox**. Suggested repository slug: `fernbox`. The name is not trademark- or namespace-cleared. Proposed license: MIT; confirm rights to all included source/assets and the license choice before publishing. The first release is a beta candidate, not a security-audited cloud.

1. Review [validation](VALIDATION.md) and run the clean VM tutorial. Fix or document failures before inviting others to deploy.
2. Open the extracted project folder; never upload the installed `/opt/fernbox` or `/var/lib/fernbox-data` directories. Never commit live config, tokens, recovery codes, private screenshots, database, upload fragments or files. `.gitignore` provides a safeguard, not a guarantee.
3. Create an empty **private** repository on GitHub named `fernbox` (without auto-generated files). Review the staged files before committing. From the extracted directory with Git installed:

```bash
git init -b main
git add README.md LICENSE SECURITY.md CONTRIBUTING.md CHANGELOG.md .gitignore package.json app scripts docs tests screenshots
git status --short
git diff --cached --stat
git commit -m "Initial Fernbox DIY cloud beta"
git remote add origin https://github.com/YOUR_USERNAME/fernbox.git
git push -u origin main
```

Replace the example username. Authenticate using GitHub's normal secure credential flow; do not paste a token into the repo or command history. Review the repository contents and enable private vulnerability reporting. Change visibility to public only after the validation and privacy checks. Enable secret scanning/push protection where available.

4. Create a pre-release tagged `v0.1.0-beta.1`, attach the clean source archive (not a personal installation archive) and mention beta limitations in the release notes. Pin the repository to your profile if desired. Do not imply endorsement by Google, Microsoft, Debian or Tailscale.

Suggested GitHub description: *Build your own private cloud storage, step by step. A lightweight self-hosted drive with a complete Windows-to-Debian setup guide.*

Suggested topics: `self-hosted`, `personal-cloud`, `file-manager`, `nodejs`, `sqlite`, `hyper-v`, `debian`, `tailscale`, `homelab`, `beginner-friendly`.
