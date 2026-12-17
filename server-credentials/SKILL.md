---
name: server-credentials
description: >-
  Prevent hardcoded VPS/server credentials in source, deployment config,
  scripts, CI, containers, and documentation. Use when setting up server access,
  reviewing deploy changes, handling SSH keys/passwords/tokens, or choosing
  where server secrets belong. Complements sensitive-data-git and gitleaks-guard.
---

# Server Credentials

Keep server access secrets out of source control, build artifacts, command
history, logs, screenshots, and chat. This skill covers deployment and server
authentication; it complements the broader data policy in
[`sensitive-data-git`](../sensitive-data-git/SKILL.md) and secret scanning in
[`gitleaks-guard`](../gitleaks-guard/SKILL.md).

## Non-negotiables

1. **Never hardcode a live credential** in source, config, Dockerfiles,
   Compose files, IaC, Ansible, shell commands, CI YAML, tests, docs, or commit
   messages. Credentials include passwords, private keys, access tokens,
   database credentials, recovery codes, and cloud/service-account secrets.
2. **Do not put a real secret in a default, fallback, example, or test value.**
   `.env.example` documents variable names with obvious placeholders only.
3. **Keep PPK/PEM files entirely outside the repository**, including ignored
   folders. `.gitignore` patterns are only a backstop, not permission to store
   keys in the repo.
4. **Never ask the user to paste a credential** and never search for, open,
   read, quote, copy, or print private-key files or live secret files. The
   filename-only path guard and redacted secret scanner may be used without
   exposing their contents.
5. **Use an approved secret store at runtime**: a managed secret manager,
   GitHub Actions Secrets, a deployment platform's secret store, or a local
   SSH agent. Keep secret values out of the repository.
6. **Never log or echo credentials.** Avoid passing passwords as command-line
   arguments, where shell history or process listings may expose them.
7. **On exposure:** stop using the credential, revoke or rotate it, remove it
   from the working tree and index, then follow the incident process. Do not
   rewrite Git history unless the user explicitly authorizes it.

## What counts as hardcoding

Hardcoding means embedding the secret value itself in any committed or
packaged file or command, even when the file is called “config,” is temporary,
or is later deleted. Examples include:

- A password, token, or SSH private key literal in application code
- `ENV`, `ARG`, or default values containing credentials in Docker files
- A password passed inline to `sshpass`, a deploy script, or an IaC command
- A real credential in CI YAML, `.env.example`, a README, a fixture, or a log
- A credential committed in an earlier revision and deleted from the latest one

Server hostnames, IP addresses, and usernames are not automatically
credentials. Follow the organization’s policy for whether infrastructure
metadata itself is confidential; always protect the credential used to access
it.

## Safe handling patterns

- Reference a secret by **name**, never by value, in code and workflow files.
- Load secrets at runtime from an approved secret store. Fail clearly if a
  required variable is missing; do not add a real-looking default.
- For SSH, prefer the SSH agent or the platform's protected key integration.
  Keep key files outside the repository and never print them in CI.
- Do not use `echo`, debug output, shell tracing, screenshots, or verbose
  command options that can reveal credential values.
- Keep `.env.example` fictional:

  ```dotenv
  VPS_PASSWORD=replace-me
  VPS_SSH_PRIVATE_KEY=provided-by-secret-store
  ```

- In GitHub Actions, reference secret names:

  ```yaml
  env:
    VPS_SSH_PRIVATE_KEY: ${{ secrets.VPS_SSH_PRIVATE_KEY }}
  ```

  The value belongs in the repository's protected Actions secret settings, not
  in YAML. Do not echo it or write it into a tracked file.
- For application code, read the configured value without a committed default:

  ```js
  const password = process.env.VPS_PASSWORD;
  if (!password) {
    throw new Error("VPS_PASSWORD must be provided by the runtime secret store");
  }
  ```

These are references to secret names only. Never replace the placeholders with
real values in committed examples.

## Agent workflow

When asked to deploy, configure, or debug server access:

1. Use secret **names** and the existing secret-store integration; ask which
   approved secret name to reference if that is unclear, not for its value.
2. Review changed source/config/scripts/CI for literal credential values and
   unsafe echo/command-line usage. Do not search the disk for private key files.
3. Run the existing path guard and redacted secret scanner when available.
   Treat a clean scan as useful evidence, not proof: review the diff for
   hardcoded credentials scanners may miss.
4. If a credential is found, do not quote or print it. Tell the user to rotate
   or revoke it if it may have been exposed, and keep it out of the commit.
5. If it has entered Git history, explain that deleting the current file does
   not remove prior revisions. Follow incident policy; do not rewrite history
   without explicit authorization.

## Review checklist

- [ ] No server password, private key, token, or database credential is hardcoded
- [ ] No secret is present in Docker/Compose, IaC, Ansible, shell, CI, docs, or fixtures
- [ ] PPK/PEM files remain outside the repository, including ignored directories
- [ ] `.env.example` contains names and obvious placeholders only
- [ ] Runtime references use approved secret-store names with no real fallback
- [ ] No credentials are echoed, logged, screenshot, or passed as CLI arguments
- [ ] Secret scanner is redacted and path guard passes when available
- [ ] Any exposed credential is rotated/revoked; history cleanup follows incident policy

## Related skills

- [`sensitive-data-git`](../sensitive-data-git/SKILL.md) — general sensitive-data rules
- [`sensitive-path-guard`](../sensitive-path-guard/SKILL.md) — path checks, including PPK/PEM
- [`gitleaks-guard`](../gitleaks-guard/SKILL.md) — redacted secret scanning
