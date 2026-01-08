# Repository Guidelines

## Project Structure & Module Organization
- Core kernel sources live under `arch/`, `drivers/`, `fs/`, `net/`, `mm/`, and `kernel/`.
- Common headers and uapi interfaces are in `include/`.
- Documentation is in `Documentation/` (start with `Documentation/admin-guide/README.rst`).
- Build and tooling helpers live in `scripts/` and `tools/` (testing under `tools/testing/`).
- Rockchip/board-specific DTS files are under `arch/arm/boot/dts/`.

## Build, Test, and Development Commands
- `./build.sh`: runs `make simagotchi_defconfig`, builds the kernel, copies `zImage`/DTB to `/out`, installs modules, and creates a FIT image.
- `make simagotchi_defconfig`: set the baseline config for this board.
- `make -j$(nproc)`: build the kernel with parallel jobs.
- `make modules_install INSTALL_MOD_PATH=/out/modules`: install modules to a staging dir.
- `./menuconfig.sh` or `make menuconfig`: update the config interactively.
- `make htmldocs` / `make pdfdocs`: build kernel docs (see `README`).

## Coding Style & Naming Conventions
- Follow Linux kernel style from `Documentation/process/coding-style.rst`: tabs for indentation, 8-column alignment, braces on the same line for control blocks.
- C identifiers are lowercase `snake_case`; macros and Kconfig symbols are uppercase.
- Keep DTS filenames and node labels descriptive and board-specific (e.g., `rv1106-simagotchi-maxsim.dtb`).

## Testing Guidelines
- KUnit tests: `./tools/testing/kunit/kunit.py run` (use `--kunitconfig` for focused suites).
- Kselftest: `make -C tools/testing/selftests run_tests` for subsystem-level coverage.
- There is no repo-specific coverage gate; add or update tests when touching subsystems that already have them.

## Commit & Pull Request Guidelines
- Git history is not available here; follow `Documentation/process/submitting-patches.rst`.
- Use the kernel subject format: `subsystem: short summary` (e.g., `arm64: fix foo`).
- Include a clear problem statement, test notes, and `Signed-off-by` lines.
- Check `MAINTAINERS` to CC the right subsystem owners.

## Security & Configuration Tips
- Prefer board configs in `build.config.*` or `simagotchi_defconfig` and avoid editing generated artifacts.
- Use `O=out` for out-of-tree builds if you want to keep the source tree clean.
