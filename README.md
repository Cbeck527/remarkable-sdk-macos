# remarkable-sdk-macos

This project provides a workable reMarkable SDK experience on macOS. It uses
Docker for the official Linux SDK/toolchain and Nix for local editor tooling,
so you can develop from macOS while still producing a real reMarkable device
binary.

The official SDK installer ships x86_64 Linux host tools, so the Docker image
is built and run as `linux/amd64`. Local Nix tooling exists for editor
diagnostics only; the Docker SDK build remains the source of truth for the
reMarkable artifact.

The included app is a tiny Qt Quick `hello_remarkable`-style sample that proves
the workflow end to end.

## Quick Start

Clone or rename the checkout as `remarkable-sdk-macos`, start an x86_64 Docker
environment, then enter the Nix dev shell:

```sh
cd ~/src/remarkable-sdk-macos
nix develop
```

Prime local Emacs/LSP diagnostics:

```sh
just host-configure
```

Build the device binary with the SDK container:

```sh
just build
```

Inspect the built binary:

```sh
just readelf
```

The first image build is intentionally slow. It installs Ubuntu packages,
downloads the reMarkable SDK installer, and unpacks the SDK into the Docker
image. Later builds should reuse Docker's layer cache.

## Command Reference

```sh
just --list
```

Local diagnostics commands:

```sh
just host-configure  # Generate compile_commands.json and QML language metadata.
just host-build      # Build with host Qt for fast local C++/QML checks.
just host-qmllint    # Lint Main.qml with host Qt imports.
just host-check      # Run the full local diagnostics lane.
```

Device SDK commands:

```sh
just image    # Build remarkable-sdk:5.6.75.
just build    # Build hello_remarkable for reMarkable AArch64.
just readelf  # Confirm the device binary header.
just shell    # Open a shell in the SDK container.
just exec aarch64-remarkable-linux-g++ --version
just exec cmake --version
```

Maintenance commands:

```sh
just check-source
just clean
nix fmt
```

## Where State Lives

Docker stores the SDK image as `remarkable-sdk:5.6.75`.

The source tree is bind-mounted into the container at
`/workspace/remarkable-sdk-macos`. The build command copies the source to
`/tmp/remarkable-sdk-macos` inside the container before running CMake so Qt's
QML tools work against a normal Linux filesystem.

Build output is written on the host under `build/remarkable/`. The sample app
binary is `build/remarkable/hello_remarkable`.

Local diagnostics output is written under `build/host-diagnostics/`.
`just host-configure` also creates a root `compile_commands.json` symlink for
`clangd` and Qt's `.qmlls.build.ini` file for QML tooling.

The local diagnostics build uses host Qt from Nix. It is intentionally not the
device build. Use `just build` or `just readelf` when you need the real
reMarkable AArch64 artifact. `qmllint` may print duplicate Qt plugin notices
from the Nix Qt environment; the important signal is the command exit status
and any app-specific QML diagnostics.

For QML language-server diagnostics, point `qmlls` at the host diagnostics
build directory:

```sh
qmlls --build-dir build/host-diagnostics
```

## What This Provides

- A Dockerized official reMarkable SDK image for macOS hosts.
- A `just build` path that produces an AArch64 reMarkable binary.
- A `just readelf` check that confirms the binary target.
- A Nix dev shell with CMake, Ninja, clangd, Qt, `qmlls`, `qmllint`, and
  `qmlformat` for local Emacs/LSP diagnostics.
- A working Qt Quick sample patterned after the official `hello_remarkable`
  developer example.
