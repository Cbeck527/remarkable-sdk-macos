# Project Instructions

This project is `remarkable-sdk-macos`: a workable reMarkable SDK experience on
macOS. It uses a Dockerized official SDK for real device builds and a Nix dev
shell for local editor diagnostics.

Keep the workflow split clear:

- Host-side Nix tooling is for editor diagnostics only.
- The Docker SDK build is the source of truth for the device binary.

## Workflow

Start from the Nix dev shell:

```sh
nix develop
```

Use local host Qt for Emacs/LSP diagnostics:

```sh
just host-configure
just host-check
```

Use the SDK container for the real reMarkable artifact:

```sh
just build
just readelf
```

`just readelf` should report `Machine: AArch64`.

## Important Boundaries

- Do not try to install or run the official reMarkable SDK directly on macOS.
  The SDK ships x86_64 Linux host tools and belongs inside the Docker image.
- Do not treat `just host-build` as proof that the app works on the device.
  It only proves that local host Qt can compile the source for diagnostics.
- Keep the `just build` source copy into `/tmp/remarkable-sdk-macos` inside
  the container. Qt QML tooling can stall when it scans the macOS bind mount.
- Keep generated state out of commits: `build/`, `compile_commands.json`,
  `.direnv/`, `result*`, and other local runtime artifacts are ignored.

## Files To Know

- `CMakeLists.txt`: Qt Quick target and QML module definition.
- `Main.qml`: the visible QML app surface.
- `src/main.cpp`: Qt application entry point.
- `Justfile`: local diagnostics and SDK build commands.
- `flake.nix`: Nix dev shell for host diagnostics tooling.
- `Dockerfile`: official SDK container image.
- `README.md`: user-facing workflow documentation.

## Editing Guidance

- Optimize code for readability and skimmability. Prefer boring, pragmatic
  solutions over clever ones.
- If multiple approaches are reasonable, explain the trade-offs.
- Inspect the live file, command output, or generated state before making a
  claim about it. If a requirement cannot be discovered safely, ask.
- Prefer small, boring changes that keep the command split obvious.
- Update `README.md` when commands or workflow boundaries change.
- Prefer editing existing files over adding new ones unless a new file is
  explicitly required.
- If behavior seems stale or surprising, inspect ignored generated state before
  assuming the tracked source explains it.
