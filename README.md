# Keepit

<p align="center">
  <img src="./docs/assets/hero-product.jpg" alt="Keepit — agent skills + CI guards for PII and secrets" width="920" />
</p>

**People data and secrets do not belong in git.**  
Safe fictional demos do.

This pack gives your coding agent (Cursor, Copilot, or any agent that reads
skills / `AGENTS.md`) the rules — then installs **path + secret guards** so the
repo enforces them even when someone forgets.

| | |
|---|---|
| **Author** | [Sultonisky](https://github.com/Sultonisky) |
| **License** | MIT |
| **Stage** | early — portable core first; tool-native packs deepen over time |

---

## 60-second demo

`npx init` → files land → dump gets blocked → path check passes.

<p align="center">
  <img src="./docs/assets/demo-init-to-pass.gif" alt="Animated demo: npx init, files land, path check fails on employees-export.xlsx, then passes after cleanup" width="920" />
</p>

<details>
<summary>Static storyboard (if the GIF does not animate)</summary>

<p align="center">
  <img src="./docs/assets/demo-init-to-pass.png" alt="Four-step static demo: init, files land, fail, pass" width="920" />
</p>

</details>

```bash
# 1) install portable core into your project
npx --yes github:Sultonisky/keepit@main init

# 2) catch a tracked dump / .env / private path
bash scripts/check-sensitive-paths.sh
# → BLOCKED tracked path: data/employees-export.xlsx  (exit 1)

# 3) move to gitignored private storage, unstage, re-run
bash scripts/check-sensitive-paths.sh
# → Sensitive-path check passed.
```

---

## What you get (the point)

Install once. Your project gains **policy for agents** + **CI that fails closed**
on bad paths and secret-shaped content — without teaching every teammate from
scratch.

<p align="center">
  <img src="./docs/assets/before-after.jpg" alt="Before: real PII, live secrets, prod dumps. After: sample fixtures, .env.example, gitignored private storage, path guard + gitleaks CI" width="920" />
</p>

| Before (risky) | After (this pack) |
|---|---|
| Real employee / customer rows in fixtures | `Sample User One` / `user.test@example.com` |
| `.env` or API keys in the tree | `.env.example` only; secrets from env |
| Ops emails hardcoded in committed source | `env()` / private storage; placeholders in `.env.example` |
| `prod_dump.sql` / CRM exports tracked | Private gitignored storage + scrubbed stubs |
| Agent happily stages a dump “for the bug” | Skills + `AGENTS.md` steer agents away |
| Hope nobody notices | Path blocklist + gitleaks CI fail the PR |

---

## After `init` — what lands in the repo

<p align="center">
  <img src="./docs/assets/what-you-get.png" alt="Files written by default init and the outcomes they deliver" width="920" />
</p>

**Default `npx … init` writes the portable core:**

| Written | You get |
|---|---|
| `.agents/skills/*` | Five skills agents can load |
| `scripts/check-sensitive-paths.sh` | Tracked-path blocklist plus PPK/PEM filename checks across the working tree and Git history |
| `AGENTS.md` block | Documented private path + guard checklist |
| `.github/copilot-instructions.md` block | Copilot-specific repository instructions and policy wiring |
| `gitleaks.toml` | Secret **content** scan config |
| `.github/workflows/sensitive-data.yml` | Additive CI job (does **not** rewrite existing `ci-cd.yml`) |
| `.agents/keep-it-out-of-git.POST_INSTALL.md` | Checklist for your coding agent to finish wiring |
| `.agents/keep-it-out-of-git.INSTALL.json` | Machine-readable written/skipped + pack version |

Optional flags also copy skills into `.cursor/skills/` and/or a PR template.

> **Bootstrap, not finished.** `init` drops files; your agent should complete
> project-specific wiring from `POST_INSTALL.md` (private path, CI merge,
> allowlists, safe seeders).

---

## How the five skills fit

<p align="center">
  <img src="./docs/assets/skill-pack-flow.png" alt="Keepit's data and secret policy skills, path guard, and secret scanner; server-credentials adds focused VPS/server-auth guidance" width="920" />
</p>

```mermaid
flowchart TB
  subgraph policy ["Policy — teach agents"]
    A["sensitive-data-git<br/>KEEP OUT: real PII / secrets / dumps"]
    B["safe-demo-data<br/>SAFE IN: fictional seeders + env guards"]
    E["server-credentials<br/>NEVER HARDCODE: VPS/server secrets"]
  end
  subgraph enforce ["Enforcement — fail closed"]
    C["sensitive-path-guard<br/>block tracked paths + PPK/PEM names"]
    D["gitleaks-guard<br/>scan secret-shaped content"]
  end
  A --> C
  A --> D
  B --> C
  B --> D
  E --> C
  E --> D
```

| Skill | Role |
|---|---|
| [`sensitive-data-git`](./sensitive-data-git/) | What stays **out**; private storage; catalog; log redaction |
| [`safe-demo-data`](./safe-demo-data/) | What may stay **in**: seeders/factories/fixtures with guards |
| [`sensitive-path-guard`](./sensitive-path-guard/) | `check-sensitive-paths.sh` tracked-path blocklist + PPK/PEM checks |
| [`gitleaks-guard`](./gitleaks-guard/) | gitleaks config, CI, allowlist hygiene, triage |
| [`server-credentials`](./server-credentials/) | Server/VPS credential handling and safe deployment references |

Predictive across domains (identity, auth, finance, health, CRM, education,
infra) — not one product shape.

---

## Result in practice

```text
# Local path check
$ bash scripts/check-sensitive-paths.sh
BLOCKED tracked path: data/employees-export.xlsx
# exit 1  →  move to gitignored private storage, unstage, re-run

# Clean tree
$ bash scripts/check-sensitive-paths.sh
Sensitive-path check passed.
```

```text
# Bad model                             # Good (safe-demo-data)
name: "Alex from staging"               name: "Sample User One"
api_key: "sk_live_...."                 api_key: from env / placeholder
ops email hardcoded in source           email: env('…') / private storage only
no production guard                     refuse when env === production
```

Path/gitleaks often miss plain emails — agents must still reject hardcoded
DB-bound identities the same way as passwords, in any committed file.

---

## Install

Preferred path first. Any method works.

### Preferred — npm (Windows / macOS / Linux, Node 18+; after first publish)

```bash
# from your project root — portable core (recommended)
npx --yes @sultonisky/keepit init
```

Until the first npm release, install directly from GitHub:

```bash
npx --yes github:Sultonisky/keepit@main init
```

Use `@main` + `--yes` when re-testing the GitHub install so npx does not reuse
a stale cache.

```bash
npx --yes @sultonisky/keepit init --cursor
npx --yes @sultonisky/keepit init --pr
npx --yes @sultonisky/keepit init --all
npx --yes @sultonisky/keepit init --minimal
npx --yes @sultonisky/keepit init --dry-run
npx --yes @sultonisky/keepit --help
```

### Update an existing install

**Do not** delete the whole project or wipe the pack by hand. Refresh managed
files:

```bash
# after the first npm release
npx --yes @sultonisky/keepit update

# until then, use the GitHub source
npx --yes github:Sultonisky/keepit@main update
```

`update` = `init --force` for pack-managed paths (skills, path script, marker
blocks, starter gitleaks/CI/POST_INSTALL). It does **not** delete your app code.

| Preserved | Overwritten / refreshed |
|---|---|
| Your app source, existing `ci-cd.yml`, filled **This repo uses** path in AGENTS | `.agents/skills/*`, `scripts/check-sensitive-paths.sh`, Keepit marker blocks, starter `gitleaks.toml` / `sensitive-data.yml` if present |

If you previously passed `--cursor` / `--pr` / `--all`, pass the same flags again
on `update`. Then re-read `POST_INSTALL.md` / `INSTALL.json` and commit the diff.

| Flag | Effect |
|---|---|
| *(default)* | Portable core (table above) |
| `--minimal` | Skills + path script only |
| `--cursor` | Also copy skills → `.cursor/skills/` |
| `--pr` | Also copy `.github/pull_request_template.md` |
| `--all` | Portable core + `--cursor` + `--pr` |
| `--force` | Overwrite existing managed files |
| `--dry-run` | Print actions only |

Files from `init` start **untracked** — `git add` + commit/PR them so CI can run.

On Windows, run the path script via **Git Bash or WSL** (`bash` is not always on
PATH in PowerShell).

### Alternate — `install.sh` (Unix / Git Bash)

```bash
git clone https://github.com/Sultonisky/keepit.git
cd your-project
bash /path/to/keepit/install.sh init --cursor
```

If Node is available, the script delegates to the same CLI as npx. Without Node,
bash falls back to a **default init only** (skills + path script).

### Manual — clone + guided copy

1. Clone this repository (or browse the skill folders online)
2. Copy skill folders:
   - Portable: `.agents/skills/<skill-name>/`
   - Cursor (optional): `.cursor/skills/<skill-name>/`
3. Copy
   [`sensitive-path-guard/scripts/check-sensitive-paths.sh`](./sensitive-path-guard/scripts/check-sensitive-paths.sh)
   → `scripts/check-sensitive-paths.sh` and adapt allow/block regexes
4. Paste policy blocks from each skill’s `templates.md` into `AGENTS.md`
5. Optional: `gitleaks.toml`, CI job, and
   [`templates/pull_request_template.md`](./templates/pull_request_template.md)

### After install (all methods)

1. Document **this repo’s** private storage path in `AGENTS.md`
2. Run `bash scripts/check-sensitive-paths.sh`
3. Point your agent at `AGENTS.md` and/or skill folders

---

## When to use which skill

| Situation | Skill |
|---|---|
| Commit review, dumps, private storage, “is this sensitive?” | `sensitive-data-git` |
| Writing/reviewing seeders, factories, fixtures | `safe-demo-data` |
| Hardcoded emails/names in source that become DB rows | `safe-demo-data` (+ `sensitive-data-git`) |
| Path blocklist CI failures | `sensitive-path-guard` |
| Gitleaks failures / allowlists | `gitleaks-guard` |
| VPS/server credentials in deploy code, containers, or CI | `server-credentials` (+ `gitleaks-guard`) |

---

## Design notes

- Portable **rules** first; stack paths and IDE wiring are additive presets
- Document *this repo’s* private storage path in `AGENTS.md` (required)
- Instructions stay concise; details live in `templates.md` / `examples.md`
- Examples use fictional identities only (`Sample…` / `Test…`)
- No real operational people data in this repo
- Path checks and gitleaks complement each other — neither replaces the other
- Installer preference: **npx first**, `install.sh` alternate, manual always available

```text
                         ┌─ Cursor / Copilot     ← nicer agent DX
  portable core ─────────┼─ Laravel path preset  ← clearer default paths
  (policy + CI + script) └─ Nest/Express/other   ← same rules, mapped paths
```

---

## Community

| Doc | Purpose |
|---|---|
| [CONTRIBUTING.md](./CONTRIBUTING.md) | How to propose changes, PR process |
| [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md) | Community standards |
| [SECURITY.md](./SECURITY.md) | Private vulnerability / leak reporting |
| [ROADMAP.md](./ROADMAP.md) | What’s next |
| [docs/pre-publish-checklist.md](./docs/pre-publish-checklist.md) | npm package rehearsal and release checklist |

Issues and PRs welcome — catalog gaps, path false positives/negatives, stack
presets, and agent/tool feedback. Keep contributions generic; never add real
people data or live credentials.

## License

MIT — Copyright (c) 2026 Sultonisky. See [LICENSE](./LICENSE).
