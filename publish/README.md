# Universal package publishing

```bash
# 1. Build universal static installers for amd64, arm64, and riscv64
make -C ../penguins-eggs release

# 2. Preview or publish to penguins-eggs.net and SourceForge
./publish/basket.sh --dry-run
./publish/basket.sh

./publish/sourceforge.sh --dry-run
./publish/sourceforge.sh
```

Dependencies: Bash, `rsync`, `ssh`, and standard system utilities.

Both scripts source `common.sh`, which stages the latest `eggs-setup-<version>-{amd64,arm64,riscv64}` binaries from `../penguins-eggs/dist/` (override with `EGGS_REPO_DIR=/path/to/penguins-eggs`) and verifies that all three architectures are present and share the exact same release version before touching the remote mirror:

- `basket.sh` stages `DOCS/README.html` alongside the binaries and mirrors them via `rsync -avzP --delete` to `artisan@penguins-eggs.net:/home/artisan/basket/packages/` (configurable via `BASKET_USER`, `BASKET_HOST`, `BASKET_DEST_DIR`).
- `sourceforge.sh` stages `DOCS/README.md` alongside the binaries and mirrors them via `rsync -avzP --delete` to `pproietti@frs.sourceforge.net:/home/frs/project/penguins-eggs/Packages/` (configurable via `SF_USER`, `SF_HOST`, `SF_BASE_DIR`).
