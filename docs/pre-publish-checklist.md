# Keepit npm Pre-publish Checklist

Target package: `@sultonisky/keepit`

Use this checklist before each public npm release. The rehearsal below installs
the packed tarball locally; it does not publish to npm.

## Reproduce the end-to-end install

Prerequisites: Node.js 18+, npm, Git, and Bash (Git Bash on Windows).

From the repository root, create a unique temporary workspace and pack the
current package:

```powershell
$work = Join-Path $env:TEMP ('keepit-e2e-' + [guid]::NewGuid().ToString('N'))
$packDir = Join-Path $work 'pack'
$consumer = Join-Path $work 'consumer'
$target = Join-Path $work 'target'
New-Item -ItemType Directory -Path $packDir, $consumer, $target | Out-Null

npm pack --pack-destination $packDir
$tarball = Get-ChildItem $packDir -Filter '*.tgz' |
  Select-Object -First 1 -ExpandProperty FullName
npm install --prefix $consumer --offline --no-audit --no-fund $tarball

$cli = Join-Path $consumer 'node_modules\.bin\keepit.cmd'
& $cli init --target $target
```

Confirm installation created the skills, `AGENTS.md`,
`.github/copilot-instructions.md`, `gitleaks.toml`, CI workflow, path-check
script, and post-install files.

## Reproduce update and guard behavior

After the initial install, verify that `update` preserves a configured private
storage path:

```powershell
$agents = Join-Path $target 'AGENTS.md'
$content = Get-Content $agents -Raw
$placeholder = '- **This repo uses:** `<FILL: e.g. storage/app/private/ or storage/private/>`'
$custom = '- **This repo uses:** `storage/app/private/` (gitignored)'
$content = $content.Replace($placeholder, $custom)
Set-Content $agents -Value $content -NoNewline -Encoding utf8

& $cli update --target $target
if (-not (Get-Content $agents -Raw).Contains($custom)) {
  throw 'update did not preserve the configured private path'
}
```

Then confirm the path guard blocks a tracked export and passes after it is
unstaged. The fixture data below is fictional and contains no real credentials.

```powershell
git -C $target init
New-Item -ItemType Directory (Join-Path $target 'data') -Force | Out-Null
Set-Content (Join-Path $target '.env.example') 'API_KEY=replace-me'
Set-Content (Join-Path $target 'data\employees-export.csv') "name,email`nSample User One,user.test@example.com"
git -C $target add -- .env.example data/employees-export.csv

Push-Location $target
$blocked = & bash scripts/check-sensitive-paths.sh 2>&1
$blockedExit = $LASTEXITCODE
Pop-Location
if ($blockedExit -ne 1 -or ($blocked -join "`n") -notmatch 'BLOCKED tracked path: data/employees-export\.csv') {
  throw 'expected the tracked export to be blocked'
}

git -C $target rm --cached -- data/employees-export.csv
Push-Location $target
$clean = & bash scripts/check-sensitive-paths.sh 2>&1
$cleanExit = $LASTEXITCODE
Pop-Location
if ($cleanExit -ne 0 -or ($clean -join "`n") -notmatch 'Sensitive-path check passed') {
  throw 'expected the clean tree to pass'
}
```

## Release checklist

- [ ] Confirm `package.json` name, version, `bin`, public `publishConfig`, and
      packed file list.
- [ ] Run `npm run test:installer`.
- [ ] Run `npm pack --dry-run` and inspect the files included; confirm no
      credentials, dumps, or unintended local files are packaged.
- [ ] Run the local tarball install/update/guard rehearsal above.
- [ ] Confirm `npm whoami` is the account authorized to publish `@sultonisky`.
- [ ] Run `npm publish --dry-run --access public`; resolve all warnings.
- [ ] Review the final README and release notes.
- [ ] Get explicit maintainer approval before the real public publish.
- [ ] Publish with `npm publish --access public`.
- [ ] Verify with `npm view @sultonisky/keepit version` and
      `npx --yes @sultonisky/keepit@latest --help`.

Public npm releases should be treated as lasting: npm limits when a version can
be unpublished, and an unpublished version number cannot be reused.

## Rehearsal record

Last run: 2026-12-16 against `@sultonisky/keepit@0.1.7`, installed from a local
tarball in an isolated Windows temporary project.

- [x] `npm run test:installer`
- [x] `npm pack --dry-run` and `npm publish --dry-run --access public`
- [x] Local tarball install created the expected portable-core files.
- [x] `update` preserved a customized `AGENTS.md` private-storage line.
- [x] Tracked `data/employees-export.csv` was blocked with exit code 1.
- [x] Guard passed after the fixture export was unstaged; `.env.example` was allowed.
- [ ] Public npm publish (not performed).
