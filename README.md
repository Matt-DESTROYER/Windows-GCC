# Windows DevKit

**A collection of native Windows development tools, built from source.**

Windows DevKit provides a standalone collection of native Windows development tools and libraries. It brings together the GNU Compiler Collection, MinGW-w64, debugging and binary utilities, build systems, and supporting development libraries in one convenient distribution.

The project builds its components from upstream source code using an automated, dependency-aware GitHub Actions pipeline. The resulting tools are native Windows executables and do not require an installed MSYS2 environment to run.

## Features

- **Native Windows toolchain** — Builds native 64-bit Windows development tools targeting `x86_64-w64-mingw32`.
- **GCC and G++** — C and C++ compilers from the GNU Compiler Collection.
- **MinGW-w64** — Windows headers, system libraries and runtime components.
- **GNU Binutils** — Assembler, linker, archiver and binary inspection utilities.
- **GDB** — GNU debugger.
- **GNU Make** — GNU build automation utility.
- **CMake** — Cross-platform build system, including CTest and CPack.
- **Ninja** — Fast, lightweight build system.
- **pkgconf** — Implementation of pkg-config for discovering and configuring library dependencies.
- **Supporting libraries** — Libraries used by the bundled tools, built from upstream source where applicable.
- **Built from source** — Components are compiled from their upstream source code rather than bundled from an existing toolchain distribution.
- **Pinned sources** — Source versions and integrity checksums are maintained in a central manifest.
- **Automated builds** — Dependency-aware GitHub Actions workflows build, verify and package components.

## Included Components

### Development Tools

| Component | Description |
|---|---|
| GCC / G++ | GNU C and C++ compilers |
| MinGW-w64 | Windows headers and runtime |
| GNU Binutils | Assembler, linker and binary utilities |
| GDB | GNU debugger |
| GNU Make | Build automation |
| CMake | Build-system generator, test runner and packaging tool |
| Ninja | Build system |
| pkgconf | pkg-config implementation |

### Supporting Libraries

The build also includes supporting libraries used by the toolchain and its components.

| Library | Purpose |
|---|---|
| GMP | Multiple-precision arithmetic |
| MPFR | Multiple-precision floating-point arithmetic |
| MPC | Multiple-precision complex arithmetic |
| ISL | Integer Set Library |
| zlib | Compression support |
| zstd | Zstandard compression support |
| ncurses | Terminal handling |
| OpenSSL | Cryptographic and TLS functionality |
| xxHash | Fast non-cryptographic hashing |

These libraries are built as part of the dependency graph. Depending on how each component uses them, they may be linked statically or used during the build without being installed as standalone runtime DLLs.

## GNU Binutils

The distribution includes the standard GNU binary utilities, including:

- **as** — GNU assembler.
- **ld** — GNU linker.
- **ar** — Archive utility.
- **objdump** — Displays information about object files.
- **objcopy** — Copies and translates object files.
- **nm** — Lists symbols from object files.
- **ranlib** — Generates archive indexes.
- **readelf** — Displays information about ELF files.
- **strip** — Removes symbols and other information from object files.
- **windres** — Windows resource compiler.

## GCC Configuration

GCC is configured with:

- Target: `x86_64-w64-mingw32`
- Languages: C and C++ (`c`, `c++`)
- Thread model: Win32
- C runtime: UCRT
- Multilib: Disabled
- Bootstrap: Disabled
- Native Windows host and target.

The resulting compiler is intended for building native 64-bit Windows applications.

## Downloading

Prebuilt distributions are published through the project's [GitHub Releases](https://github.com/Matt-DESTROYER/windows-devkit/releases) page.

Each release contains:

- A ZIP archive containing the complete distribution.
- A SHA-256 checksum file for verifying the downloaded archive.

Download the latest release and extract it to your preferred location. Add its **bin** directory to your **PATH** to use the tools from a terminal.

For example, if extracted to `C:\Tools\Windows-DevKit`, add:

```text
C:\Tools\Windows-DevKit\bin
```

The tools can then be used from PowerShell, Command Prompt or an IDE configured to use the toolchain.

### Verifying the Installation

Open a terminal and run:

```powershell
gcc --version
g++ --version
gdb --version
make --version
cmake --version
ctest --version
cpack --version
ninja --version
pkgconf --version
pkg-config --version
```

To inspect the compiler configuration and target:

```powershell
gcc -v
gcc -dumpmachine
```

The expected target is:

```text
x86_64-w64-mingw32
```

### Compiling a Program

Create a simple C program:

```c
#include <stdio.h>

int main(void) {
    printf("Hello, world!\n");
    return 0;
}
```

Compile it using:

```powershell
gcc hello.c -o hello.exe
```

Run the resulting executable:

```powershell
.\hello.exe
```

For C++, use **g++**:

```cpp
#include <iostream>

int main() {
    std::cout << "Hello, world!" << std::endl;
    return 0;
}
```

```powershell
g++ hello.cpp -o hello.exe
```

### Using CMake

CMake is included in the distribution and can generate build files for projects using the bundled compiler and build tools.

For a project with a `CMakeLists.txt`, a basic build can be configured and compiled with:

```powershell
cmake -S . -B build -G "Unix Makefiles"
cmake --build build
```

Alternatively, Ninja can be used as the generator:

```powershell
cmake -S . -B build -G Ninja
cmake --build build
```

CTest and CPack are also included for running configured tests and creating packages.

### Using pkg-config

Both `pkgconf.exe` and `pkg-config.exe` are included.

They can be used to retrieve compiler and linker flags for libraries that provide `.pc` metadata files.

For example:

```powershell
pkg-config --modversion zlib
pkg-config --cflags --libs zlib
```

## Building From Source

Windows DevKit uses GitHub Actions to build its components from source and assemble the release distribution.

The build pipeline is divided into independent component jobs. Each job fetches its pinned source, restores a build cache when available, builds and verifies its component, then uploads the installed files as workflow artifacts.

Dependent jobs download the artifacts they require, allowing components to be built independently without repeatedly compiling shared dependencies.

### Build Environment

Automated builds currently use:

- GitHub-hosted `windows-latest` runners.
- MSYS2 with the UCRT64 environment.
- MinGW-w64 UCRT64 development tools.
- Bash-based component build scripts.
- PowerShell for verification and release packaging.
- GitHub Actions caches for retaining successful build outputs.
- GitHub Actions workflow artifacts for transferring components between jobs.

Some component builds also require additional build utilities, including Python, Meson and Ninja.

MSYS2 provides the build tools and shell used during compilation. The installed distribution is built for the native Windows target and does not depend on the MSYS2 runtime.

### Build Pipeline

The workflow builds components according to their dependency relationships. Independent jobs execute concurrently wherever possible.

The build process broadly consists of:

1. **Foundational libraries** — Builds libraries required by the toolchain and its components.
2. **GNU Binutils** — Builds the assembler, linker and binary utilities.
3. **MinGW-w64 headers** — Builds the Windows development headers.
4. **GNU Make** — Builds the native Windows version of Make.
5. **MinGW-w64 CRT** — Builds the Windows runtime against the headers and required tools.
6. **GCC** — Builds the C and C++ compiler using Binutils, MinGW-w64 and its supporting libraries.
7. **GDB** — Builds the debugger and its supporting libraries.
8. **Additional development tools** — Builds CMake, Ninja, pkgconf and other included utilities.
9. **Release packaging** — Collects the installed components, verifies required files, creates a ZIP archive and generates its SHA-256 checksum.

The build pipeline is not strictly sequential. Independent components can build simultaneously, while jobs that require previously built components wait for their dependencies.

### Build Optimisations and Verification

The build system uses several mechanisms to improve build efficiency and reliability:

- **Dependency-aware jobs:** Jobs declare their prerequisites so independent components can build concurrently.
- **Build caching:** Previously built and installed outputs are restored from GitHub Actions caches.
- **Conditional compilation:** Source fetching, environment setup and compilation are skipped on a cache hit; cached outputs are still verified and uploaded for dependent jobs.
- **Parallel compilation:** Build scripts derive their parallel job count from the available processor count.
- **Artifact sharing:** Completed components are uploaded as workflow artifacts and downloaded by dependent jobs.
- **Verification steps:** Jobs check expected files and run key executables before publishing their artifacts.
- **Pinned sources:** Source versions and archive checksums are maintained centrally.
- **Centralised source management:** A single TOML manifest defines upstream sources and their revisions or integrity checksums.

### Running a Build

The main build workflow can be started manually through the GitHub Actions interface. It also runs automatically when a version tag matching `v*` is pushed.

A successful tagged build triggers the release workflow, which downloads the component artifacts, assembles and verifies the distribution, creates the ZIP archive and SHA-256 checksum, and publishes a GitHub Release.

A manual build verifies and uploads its component artifacts but does not publish a release.

## Repository Structure

The repository is organised around component build scripts, source definitions and GitHub Actions automation.

```text
windows-devkit/
├── .github/
│   ├── actions/
│   └── workflows/
│
├── patches/
│
├── scripts/
│   ├── build-*.sh
│   └── fetch.py
│
├── sources/
│   └── sources.toml
│
├── LICENSE
└── README.md
```

### Source Management

The `sources/sources.toml` file is the central source manifest. It defines each upstream source, its version or revision, download location, integrity checksum where applicable, and extraction directory.

The source-fetching action and `scripts/fetch.py` use this manifest to obtain and prepare source code for the build pipeline.

### Build Scripts

Each major component has its own build script under `scripts/`. These scripts handle configuration, compilation, installation and staging of the resulting binaries and libraries.

Required patches are kept separately under `patches/`, rather than being embedded in build scripts.

### GitHub Actions

The `.github/workflows` directory contains the automation for:

- Building and verifying individual components.
- Managing build caches and workflow artifacts.
- Inspecting the runner's available Windows toolchain.
- Assembling and publishing releases.

## Current Scope

Windows DevKit is focused on providing a native 64-bit Windows development environment centred around C and C++, together with useful supporting tools and libraries.

The current distribution does not aim to provide:

- 32-bit x86 compiler targets.
- Additional GCC language frontends such as Fortran, Ada and Objective-C.
- A bundled IDE or graphical development environment.
- A complete Unix-like shell environment or MSYS2 installation.

Additional tools, libraries and development capabilities may be added in the future.

## Contributing

Contributions, bug reports and suggestions are welcome!

If you encounter an issue with the build process or the resulting distribution, please open an issue on the [GitHub issue tracker](https://github.com/Matt-DESTROYER/windows-devkit/issues).

When contributing, please consider the following:

- Keep source versions and integrity checksums in `sources/sources.toml`.
- Keep component-specific build logic in the appropriate script under `scripts/`.
- Keep required patches in `patches/` and make them safe to apply during repeated builds.
- Preserve dependency relationships between build jobs.
- Ensure changes remain compatible with the native Windows x64 UCRT64 build environment.

## License

Windows DevKit is distributed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

Individual components included in the distribution are subject to their respective upstream licenses.

---

**Windows DevKit** — A native Windows development toolkit, built from source.
