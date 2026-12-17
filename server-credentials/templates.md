# Templates

## AGENTS.md section

```markdown
## Server credentials

- Never hardcode VPS/server passwords, SSH private keys, tokens, database
  credentials, or cloud secrets in code, config, Docker/Compose, IaC, Ansible,
  shell, CI, tests, docs, or commit messages.
- Reference approved secret-store names at runtime; do not commit real defaults
  or put values in `.env.example`.
- Keep PPK/PEM files entirely outside the repository, including ignored folders.
  `.gitignore` is a backstop, not permission to store keys in the repo.
- Never ask for, search for, open, quote, copy, or print private keys or live
  secret files. Use the filename-only path guard and redacted scanner.
- Never echo/log credentials or pass passwords as command-line arguments.
- If exposed, rotate/revoke first and follow incident policy. Do not rewrite
  Git history without explicit authorization.
```

## `.env.example`

Document names with unmistakable placeholders only:

```dotenv
VPS_HOST=example.invalid
VPS_USER=deploy-user
VPS_PASSWORD=replace-me
VPS_SSH_PRIVATE_KEY=provided-by-secret-store
```

Never put live credentials in `.env.example`. Keep local secret files out of
Git; PPK/PEM files must stay outside the repository entirely.

## GitHub Actions

Reference secrets by name; configure values in repository or environment secret
settings:

```yaml
env:
  VPS_PASSWORD: ${{ secrets.VPS_PASSWORD }}
  VPS_SSH_PRIVATE_KEY: ${{ secrets.VPS_SSH_PRIVATE_KEY }}
```

Do not echo values or write them into tracked files. Prefer an existing
protected SSH-agent/deploy integration when available.

## Pull request checklist

```markdown
- [ ] No server/VPS passwords, private keys, tokens, or DB credentials hardcoded
- [ ] No credentials in Docker/Compose, IaC, Ansible, shell, CI, docs, or fixtures
- [ ] PPK/PEM files remain outside the repository, including ignored folders
- [ ] `.env.example` contains placeholders only; runtime uses approved secret names
- [ ] No secret is echoed/logged or passed as a command-line argument
- [ ] Path guard and redacted secret scan pass, if configured
- [ ] Any exposed credential was rotated/revoked; history handled per incident policy
```
