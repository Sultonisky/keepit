# Examples

All values below are deliberately fake placeholders. Never paste a real
credential into a source file, example, or chat.

## Hardcoded password in application code

Bad:

```js
const password = "FAKE-EXAMPLE-ONLY";
```

Better:

```js
const password = process.env.VPS_PASSWORD;
if (!password) {
  throw new Error("VPS_PASSWORD must be provided by the runtime secret store");
}
```

Supply `VPS_PASSWORD` through an approved runtime secret store. Do not add a
real credential or a real-looking fallback to committed code.

## Private key in a repository or container image

Bad:

```dockerfile
ENV VPS_PASSWORD="FAKE-EXAMPLE-ONLY"
COPY deploy-key.pem /root/.ssh/id_rsa
```

Do not put private keys in the build context, Docker layers, or repository,
even if the file is ignored. Keep PPK/PEM files entirely outside the repo and
use a protected secret integration or SSH agent at deployment time.

## CI configuration

Bad:

```yaml
env:
  VPS_PASSWORD: "FAKE-EXAMPLE-ONLY"
```

Better:

```yaml
env:
  VPS_PASSWORD: ${{ secrets.VPS_PASSWORD }}
```

Configure the value in GitHub Actions Secrets. Never echo it or write it to a
tracked file during the job.

## User asks to inspect a key

If asked to “open the PPK and verify it,” do not search for or read the file.
Explain that private keys are user-private material, keep them outside the
repository, and use the path guard's filename-only check without displaying
paths. If a credential might have been exposed, recommend revocation/rotation.

## Host metadata is not automatically a credential

A server hostname, IP address, or login name is not itself a password or key.
Do not mislabel it as a credential automatically; follow the user's
infrastructure confidentiality policy while still keeping all access secrets
out of the repository.
