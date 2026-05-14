set positional-arguments

sdk_image := "remarkable-sdk:5.6.75"
container_workdir := "/workspace/remarkable-sdk-macos"
app_binary := "hello_remarkable"
host_build_dir := "build/host-diagnostics"

# List available development commands.
default:
    @just --list

# List available development commands.
help:
    @just --list

# Build the Docker image that contains the reMarkable SDK.
image:
    @docker build --platform linux/amd64 -t {{ sdk_image }} .

# Configure a local host build for editor diagnostics.
host-configure:
    @cmake -S . -B {{ host_build_dir }} -G Ninja -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_BUILD_TYPE=Debug
    @cmake --build {{ host_build_dir }} --target generate_qmlls_build_ini_file
    @ln -sf {{ host_build_dir }}/compile_commands.json compile_commands.json

# Build the app with local host Qt for diagnostics only.
host-build: host-configure
    @cmake --build {{ host_build_dir }}

# Lint QML with local host Qt import metadata.
host-qmllint: host-configure
    @qmllint -I "$QML_IMPORT_PATH" -I {{ host_build_dir }} -I {{ host_build_dir }}/remarkable_example Main.qml

# Check the local editor diagnostics toolchain.
host-check: host-build host-qmllint
    @command -v clangd >/dev/null
    @command -v qmlls >/dev/null
    @command -v qmllint >/dev/null
    @command -v qmlformat >/dev/null
    @test -f compile_commands.json
    @test -f {{ host_build_dir }}/.qt/.qmlls.build.ini

# Build the sample program inside the SDK container.
build: check-source image
    @docker run --rm --platform linux/amd64 \
        --volume '{{ justfile_directory() }}:{{ container_workdir }}' \
        --workdir {{ container_workdir }} \
        {{ sdk_image }} \
        bash -lc 'set -euo pipefail; \
            rm -rf /tmp/remarkable-sdk-macos /tmp/remarkable-build; \
            mkdir -p /tmp/remarkable-sdk-macos build/remarkable; \
            rsync -a --delete --exclude build --exclude .git ./ /tmp/remarkable-sdk-macos/; \
            cmake -S /tmp/remarkable-sdk-macos -B /tmp/remarkable-build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo; \
            cmake --build /tmp/remarkable-build; \
            install -m 0755 /tmp/remarkable-build/{{ app_binary }} build/remarkable/{{ app_binary }}'

# Check that the sample source matches the hello_remarkable Qt Quick shape.
check-source:
    @test -f Main.qml
    @grep -Fq 'find_package(Qt6 REQUIRED COMPONENTS Quick)' CMakeLists.txt
    @grep -Fq 'qt_add_qml_module(hello_remarkable' CMakeLists.txt
    @grep -Fq 'engine.loadFromModule("remarkable_example", "Main")' src/main.cpp
    @grep -Fq 'Hello reMarkable!' Main.qml

# Open an interactive shell inside the SDK container.
shell: image
    @docker run --rm --interactive --tty --platform linux/amd64 \
        --volume '{{ justfile_directory() }}:{{ container_workdir }}' \
        --workdir {{ container_workdir }} \
        {{ sdk_image }}

# Run a command inside the SDK container.
exec +command:
    @docker run --rm --platform linux/amd64 \
        --volume '{{ justfile_directory() }}:{{ container_workdir }}' \
        --workdir {{ container_workdir }} \
        {{ sdk_image }} \
        "$@"

# Inspect the built sample binary.
readelf: build
    @docker run --rm --platform linux/amd64 \
        --volume '{{ justfile_directory() }}:{{ container_workdir }}' \
        --workdir {{ container_workdir }} \
        {{ sdk_image }} \
        aarch64-remarkable-linux-readelf -h build/remarkable/{{ app_binary }}

# Remove local build output.
clean:
    @rm -rf build/remarkable
