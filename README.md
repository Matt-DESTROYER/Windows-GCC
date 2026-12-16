[![Build](https://github.com/Matt-DESTROYER/Windows-GCC/actions/workflows/build.yaml/badge.svg)](https://github.com/Matt-DESTROYER/Windows-GCC/actions/workflows/build.yaml)

# Windows GCC

**A native Windows build of the GNU Compiler Collection and its supporting development tools.**

Windows GCC is a project dedicated to building a standalone GCC-based C and C++ development toolchain for Windows, entirely from source.

The project brings together GCC, MinGW-w64, GNU Binutils, GDB, GNU Make and their required dependencies into a single, consistently built distribution.

Rather than relying on prebuilt compiler binaries, Windows GCC builds its components from their respective upstream sources using an automated, dependency-aware build pipeline.

## Features

- **Native Windows toolchain** — Produces native Windows executables targeting 64-bit Windows using the MinGW-w64 platform.
- **GCC and G++** — Full C and C++ compiler support through the GNU Compiler Collection.
- **GNU Binutils** — Includes essential development utilities such as the assembler, linker, archiver and object-file inspection tools.
- **GDB** — Includes the GNU Project debugger for debugging compiled applications.
- **GNU Make** — Includes the GNU build automation utility.
- **UCRT support** — Uses the Universal C Runtime (UCRT) as its C runtime implementation.
- **MinGW-w64** — Includes the Windows headers, system libraries and runtime components required for native Windows development.
- **Built from source** — All major components and their dependencies are built from upstream source code.
- **Automated builds** — Uses GitHub Actions to orchestrate builds, manage dependencies, cache intermediate results and package the final distribution.
- **Version-pinned sources** — Upstream source versions and integrity checksums are maintained in a central manifest.

## Included Components

Windows GCC currently builds the following components:

| Component | Version | Description |
|---|---|---|
| GCC | 16.2.0 | GNU C and C++ compiler |
| MinGW-w64 | 14.0.0 | Windows headers and runtime |
| GNU Binutils | 2.47 | Assembler, linker and binary utilities |
| GDB | 2.47 source tree | GNU debugger |
| GNU Make | 4.4.1 | Build automation |
| GMP | 6.3.0 | Multiple precision arithmetic |
| MPFR | 4.2.2 | Multiple precision floating-point arithmetic |
| MPC | 1.3.1 | Multiple precision complex arithmetic |
| ISL | 0.24 | Integer Set Library |

GDB is built from the combined GNU Binutils/GDB source repository, using the same upstream source checkout as Binutils.

### GNU Binutils

The distribution includes the standard GNU binary utilities, including:

- `as` — GNU assembler.
- `ld` — GNU linker.
- `ar` — Archive utility.
- `objdump` — Displays information about object files.
- `objcopy` — Copies and translates object files.
- `nm` — Lists symbols from object files.
- `ranlib` — Generates archive indexes.
- `readelf` — Displays information about ELF files.
- `strip` — Removes symbols and other information from object files.
- `windres` — Windows resource compiler.

### GCC Configuration

GCC is currently configured with:

- Target: `x86_64-w64-mingw32`
- Languages: C and C++ (`c`, `c++`)
- Thread model: Win32
- C runtime: UCRT
- Multilib: Disabled
- Bootstrap: Disabled
- Native Windows target and host.

The resulting compiler is intended for building native 64-bit Windows applications.

## Downloading

Prebuilt distributions are published through the project's [GitHub Releases](https://github.com/Matt-DESTROYER/Windows-GCC/releases) page.

Each release contains:

- A ZIP archive containing the complete toolchain.
- A SHA-256 checksum file for verifying the downloaded archive.

Download the latest release, extract it to your preferred location, and add its `bin` directory to your `PATH` if you want to use the tools from a terminal.

For example, if extracted to `C:\Tools\Windows-GCC`, add:

```text
C:\Tools\Windows-GCC\bin
```

You can then access the included tools directly from PowerShell, Command Prompt or an IDE configured to use the toolchain.

### Verifying the Installation

Open a terminal and run:

```powershell
gcc --version
g++ --version
gdb --version
make --version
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

For C++, use `g++`:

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

## Building From Source

Windows GCC uses GitHub Actions to build its components from source and assemble the final distribution.

The build pipeline is designed around individual, independently buildable components, with dependencies explicitly defined between jobs.

### Build Environment

The automated builds currently use:

- Windows x64 self-hosted GitHub Actions runners.
- MSYS2 with the UCRT64 environment.
- MinGW-w64 UCRT64 development tools.
- Bash-based build scripts.
- GitHub Actions caching and artifacts.

MSYS2 provides the build environment and supporting utilities. The resulting toolchain components are built for the native Windows target.

### Build Pipeline

The build process is divided into multiple jobs, allowing independent components to build concurrently.

The general dependency structure is:

1. **GMP** — Builds the GNU Multiple Precision Arithmetic Library.
2. **MPFR** — Builds on GMP.
3. **MPC** — Builds on GMP and MPFR.
4. **ISL** — Builds with GMP support.
5. **Binutils** — Builds the assembler, linker and binary utilities.
6. **MinGW-w64 headers** — Builds the Windows development headers.
7. **GNU Make** — Builds the native Windows version of GNU Make.
8. **MinGW-w64 CRT** — Builds the Windows runtime against the previously built headers and Binutils.
9. **GCC** — Builds the C and C++ compiler using the previously built dependencies and Windows toolchain.
10. **GDB** — Builds the GNU debugger using the required supporting libraries.
11. **Packaging** — Collects the installed components into a single distribution and verifies the expected files and executables.

Independent jobs are executed concurrently where possible.

### Build Optimisations

The build system includes several mechanisms to reduce unnecessary compilation time:

- **Dependency-aware jobs:** Components are built only after their required dependencies are available.
- **Build caching:** Previously compiled components and their installed files are cached between workflow runs.
- **Parallel compilation:** Build jobs use a shared parallelism setting derived from the available processor count.
- **Artifact sharing:** Completed components are uploaded as GitHub Actions artifacts and made available to dependent jobs.
- **Version-pinned sources:** Source versions and archive checksums are centrally maintained.

### Running a Build

The build workflow can be started manually through the GitHub Actions interface.

It also runs automatically when a version tag matching `v*` is pushed.

The workflow produces a `windows-gcc-dist` artifact containing the assembled distribution.

For tagged builds, a separate release workflow automatically packages the artifact into a ZIP archive and generates its SHA-256 checksum.

## Repository Structure

The repository is organised around the individual components and the automation responsible for building them.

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
│   ├── build-gcc.sh
│   ├── build-gdb.sh
│   ├── build-gmp.sh
│   ├── build-isl.sh
│   ├── build-make.sh
│   ├── build-mingw-w64-crt.sh
│   ├── build-mingw-w64-headers.sh
│   ├── build-mpc.sh
│   ├── build-mpfr.sh
│   └── fetch.py
│
├── sources/
│   └── sources.toml
│
├── LICENSE
└── README.md
```

### Source Management

The `sources/sources.toml` file acts as the central source manifest.

It defines the upstream repositories, versions, download locations, checksums and extraction directories for the components being built.

The source-fetching implementation is responsible for obtaining the specified source code and preparing it for the build pipeline.

### Build Scripts

Each major component has its own build script under `scripts/`.

These scripts handle configuration, compilation, installation and staging of the resulting binaries and libraries.

This separation keeps individual components relatively independent and makes it easier to modify, debug and maintain the build process.

### GitHub Actions

The `.github/workflows` directory contains the automation used by the project:

- `build.yaml` — Main build pipeline.
- `release.yaml` — Packages successful tagged builds and publishes GitHub releases.
- `inspect-toolchain.yaml` — Inspects the available Windows toolchain and its runtime dependencies.

## Current Limitations

Windows GCC is currently focused on providing a native 64-bit Windows C and C++ development toolchain.

The following are not currently provided:

- 32-bit x86 compiler targets.
- Additional GCC language frontends such as Fortran, Ada and Objective-C.
- A bundled IDE or graphical development environment.
- CMake, Ninja or other alternative build systems.
- A bundled Unix-like shell or complete MSYS2 environment.

The project may expand to include additional tools, targets and development capabilities in the future.

## Contributing

Contributions, bug reports and suggestions are welcome!

If you encounter an issue with the build process or the resulting toolchain, please open an issue on the [GitHub issue tracker](https://github.com/Matt-DESTROYER/Windows-GCC/issues).

When contributing, please consider the following:

- Keep source versions and integrity checksums in `sources/sources.toml`.
- Keep component-specific build logic in the appropriate script under `scripts/`.
- Preserve dependency relationships between build jobs.
- Ensure changes remain compatible with the native Windows x64 UCRT64 build environment.

## License

Windows GCC is distributed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

Individual components included in the distribution are subject to their respective upstream licenses.

---

**Windows GCC** — Building the GNU toolchain, natively for Windows.
