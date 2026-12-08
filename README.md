# Install Scripts

Curl install scripts for inference.sh, served via Cloudflare Pages.

- `cli.inference.sh` → `cli/index.html` (bash; also handles Git Bash on Windows)
- `cli.inference.sh/install.ps1` → `cli/install.ps1` (PowerShell)
- `engine.inference.sh` → `engine/index.html`
- `cli.maku.ai` → `maku/index.html`, and `cli.maku.ai/install.ps1` → `maku/install.ps1`: the cli installers under the maku name, downloading from `dist.maku.ai`

## Updating

Edit the scripts here and push — Cloudflare Pages auto-deploys from this repo.

Three Pages projects point to this repo:
- **cli** — root directory `cli/`, custom domain `cli.inference.sh`
- **engine** — root directory `engine/`, custom domain `engine.inference.sh`
- **cli-maku** — root directory `maku/`, custom domain `cli.maku.ai`

`maku/` is generated. After changing a script in `cli/`, run `scripts/gen-maku.sh` and commit what it writes.

## Checking

`cli/index.html` and `engine/index.html` share blocks marked `# >>> shared <name>` … `# <<< shared <name>`. Change a shared block in both files, then run:

```sh
scripts/check.sh
```

It fails when a shared block differs (apart from the binary name), a script does not parse, or `maku/` is not what `scripts/gen-maku.sh` writes.
