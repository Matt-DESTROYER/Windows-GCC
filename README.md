[![Build](https://github.com/Matt-DESTROYER/Windows-GCC/actions/workflows/build.yaml/badge.svg)](https://github.com/Matt-DESTROYER/Windows-GCC/actions/workflows/build.yaml)

# Windows GCC

**A native Windows build of GCC and a collection of essential GNU development tools.**

Windows GCC builds a standalone, 64-bit C and C++ development toolchain for Windows, entirely from upstream source code. It combines GCC, MinGW-w64, GNU Binutils, GDB, GNU Make, CMake, Ninja and pkgconf into one distribution.

The project uses an automated, dependency-aware GitHub Actions pipeline to fetch, build, verify and package each component. MSYS2 is used as the build environment; the resulting tools are native Windows executables and do not require an installed MSYS2 environment to run.

## Features

- **Native Windows toolchain** — Builds native Windows executables targeting 64-bit Windows with MinGW-w64.
- **GCC and G++** — C and C++ compilers from the GNU Compiler Collection.
- **GNU Binutils** — Assembler, linker, archiver and object-file inspection utilities.
- **GDB** — GNU debugger.
- **GNU Make** — GNU build automation utility.
- **CMake** — Cross-platform build system, including CTest and CPack.
- **Ninja** — Fast, small build system.
- **pkgconf** — Implementation of pkg-config for discovering and configuring library dependencies.
- **UCRT support** — Uses the Universal C Runtime.
- **MinGW-w64** — Windows headers, system libraries and runtime components.
- **Built from source** — Major toolchain components are built from their upstream source code.
- **Automated and reproducible inputs** — Source versions and archive checksums are maintained in a central manifest.
- **Dependency-aware builds** — GitHub Actions builds independent components concurrently, caches successful build outputs and shares components between jobs.

## Included Components

The following tools are installed into the distribution:

| Component | Version / source | Description |
|---|---|---|
| GCC | 16.2.0 | GNU C and C++ compiler |
| MinGW-w64 | 14.0.0 | Windows headers and runtime |
| GNU Binutils | 2.47 | Assembler, linker and binary utilities |
| GDB | Binutils-GDB source tree (binutils-2_47) | GNU debugger |
| GNU Make | 4.4.1 | Build automation |
| CMake | 4.5.1 | Build-system generator, test runner and packaging tool |
| Ninja | 1.13.2 | Build system |
| pkgconf | 3.0.11 | pkg-config implementation |

GDB and Binutils are built from the same upstream Binutils-GDB source checkout, with separate configurations.

### Supporting Libraries

The build also uses the following libraries:

| Library | Version | Purpose |
|---|---:|---|
| GMP | 6.3.0 | Multiple-precision arithmetic |
| MPFR | 4.2.2 | Multiple-precision floating-point arithmetic |
| MPC | 1.3.1 | Multiple-precision complex arithmetic |
| ISL | 0.24 | Integer Set Library |
| zlib | 1.3.2 | Compression support |
| zstd | 1.5.7 | Zstandard compression support |
| ncurses | 6.6 | Terminal handling for GDB |

These libraries are built as part of the toolchain's dependency graph and are used by the components that need them. They are not all necessarily installed as standalone runtime DLLs in the final distribution.

### GNU Binutils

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

### GCC Configuration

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

Prebuilt distributions are published through the project's [GitHub Releases](https://github.com/Matt-DESTROYER/Windows-GCC/releases) page.

Each release contains:

- A ZIP archive containing the complete toolchain.
- A SHA-256 checksum file for verifying the downloaded archive.

Download the latest release and extract it to your preferred location. Add its **bin** directory to your **PATH** to use the tools from a terminal.

For example, if extracted to `C:\Tools\Windows-GCC`, add:

```text
C:\Tools\Windows-GCC\bin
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

CMake is included in the distribution and can generate build files for projects using the bundled compiler and Make.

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

CMake is currently built without OpenSSL support.

### Using pkg-config

Both `pkgconf.exe` and `pkg-config.exe` are included.

They can be used to retrieve compiler and linker flags for libraries that provide `.pc` metadata files.

For example:

```powershell
pkg-config --modversion zlib
pkg-config --cflags --libs zlib
```

## Building From Source

Windows GCC uses GitHub Actions to build its components from source and assemble the release distribution.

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

Some component builds also require additional build utilities, including:

- **Python** — Used to bootstrap Ninja.
- **Meson** — Build system used to configure pkgconf.
- **Ninja** — Used to compile pkgconf and install its outputs.

MSYS2 provides the build tools and shell used during compilation. The installed toolchain is built for the native Windows target.

### Build Pipeline

The workflow builds components according to their dependency relationships. Independent jobs execute concurrently wherever possible.

The main components and their relationships are:

1. **Foundational libraries** — zlib, zstd, ncurses, GMP, MPFR, MPC and ISL.
2. **GNU Binutils** — Builds the assembler, linker and binary utilities using zlib and zstd.
3. **MinGW-w64 headers** — Builds the Windows development headers.
4. **GNU Make** — Builds the native Windows version of Make.
5. **MinGW-w64 CRT** — Builds the Windows runtime against the headers and Binutils.
6. **GCC** — Builds the C and C++ compiler using Binutils, MinGW-w64 and its supporting libraries.
7. **GDB** — Builds the debugger using the Binutils-GDB source tree and its supporting libraries.
8. **CMake** — Builds the native Windows CMake tools.
9. **Ninja** — Bootstraps and builds the native Windows Ninja executable using Python's `configure.py`.
10. **pkgconf** — Uses Meson for configuration and Ninja for compilation and installation, producing both `pkgconf.exe` and `pkg-config.exe`.
11. **Release packaging** — Collects the installed components, verifies required executables and headers, creates a ZIP archive and generates its SHA-256 checksum.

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
- **Centralised source management:** A single TOML manifest defines the upstream sources and their revisions or integrity checksums.

### Running a Build

The main build workflow can be started manually through the GitHub Actions interface. It also runs automatically when a version tag matching `v*` is pushed.

A successful tagged build triggers the release workflow, which downloads the component artifacts, assembles and verifies the distribution, creates the ZIP archive and SHA-256 checksum, and publishes a GitHub Release.

A manual build verifies and uploads its component artifacts but does not publish a release.

## Repository Structure

The repository is organised around component build scripts, source definitions and GitHub Actions automation.

```text
Windows-GCC/
├── .github/
│   ├── actions/
│   │   └── fetch-source/
│   │       └── action.yaml
│   └── workflows/
│       ├── build.yaml
│       ├── inspect-toolchain.yaml
│       └── release.yaml
│
├── patches/
│   └── make/
│       └── 0001-fix-c23-getenv-declarations.patch
│
├── scripts/
│   ├── build-binutils.sh
│   ├── build-cmake.sh
│   ├── build-gcc.sh
│   ├── build-gdb.sh
│   ├── build-gmp.sh
│   ├── build-isl.sh
│   ├── build-make.sh
│   ├── build-mingw-w64-crt.sh
│   ├── build-mingw-w64-headers.sh
│   ├── build-mpc.sh
│   ├── build-mpfr.sh
│   ├── build-ncurses.sh
│   ├── build-ninja.sh
│   ├── build-pkgconf.sh
│   ├── build-zlib.sh
│   ├── build-zstd.sh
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

The Make compatibility patch is kept separately under `patches/make/`, rather than being embedded in the build script.

### GitHub Actions

The `.github/workflows` directory contains:

- **build.yaml** — Main component build, verification, caching and artifact pipeline.
- **release.yaml** — Assembles successful tagged builds and publishes GitHub Releases.
- **inspect-toolchain.yaml** — Manually inspects the runner's available Windows toolchain and runtime dependencies.

## Current Limitations

Windows GCC is focused on providing a native 64-bit Windows C and C++ development toolchain and a useful set of supporting build tools.

The following are not currently provided:

- 32-bit x86 compiler targets.
- Additional GCC language frontends such as Fortran, Ada and Objective-C.
- A bundled IDE or graphical development environment.
- Git or a bundled Unix-like shell and complete MSYS2 environment.
- CMake OpenSSL integration in the current build configuration.

Additional tools, targets and development capabilities may be added in the future.

## Contributing

Contributions, bug reports and suggestions are welcome!

If you encounter an issue with the build process or the resulting toolchain, please open an issue on the [GitHub issue tracker](https://github.com/Matt-DESTROYER/Windows-GCC/issues).

When contributing, please consider the following:

- Keep source versions and integrity checksums in `sources/sources.toml`.
- Keep component-specific build logic in the appropriate script under `scripts/`.
- Keep required patches in `patches/` and make them safe to apply during repeated builds.
- Preserve dependency relationships between build jobs.
- Ensure changes remain compatible with the native Windows x64 UCRT64 build environment.

## License

Windows GCC is distributed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

Individual components included in the distribution are subject to their respective upstream licenses.

---

**Windows GCC** — Building the GNU toolchain, natively for Windows.
