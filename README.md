[![Build](https://github.com/Matt-DESTROYER/windows-devkit/actions/workflows/build.yaml/badge.svg)](https://github.com/Matt-DESTROYER/windows-devkit/actions/workflows/build.yaml)

# Windows DevKit

**A native Windows development toolchain and library collection, built from source.**

Windows DevKit is a collection of native Windows development tools, compilers and libraries built from their upstream source code.

The project aims to provide a self-contained development environment for building native Windows applications without requiring an installed MSYS2 environment.

At its core, Windows DevKit provides GCC, MinGW-w64, GNU Binutils, GDB and common build tools. It also provides an extensive collection of development libraries covering graphics, audio, image processing, compression, cryptography, data formats, text processing and more.

Components are built through an automated GitHub Actions pipeline, with pinned source versions, reproducible build scripts and dependency-aware build jobs.

## Features

- **Native Windows toolchain** — Native 64-bit Windows development targeting `x86_64-w64-mingw32`.
- **GCC** — C, C++ and Fortran compiler support.
- **MinGW-w64** — Windows headers, system libraries and UCRT runtime.
- **GNU Binutils** — Assembler, linker, archiver and binary inspection utilities.
- **GDB** — GNU debugger.
- **GNU Make** — Build automation.
- **CMake** — Cross-platform build system, including CTest and CPack.
- **Ninja** — Fast, lightweight build system.
- **pkgconf** — pkg-config implementation for dependency discovery.
- **Development libraries** — A broad collection of libraries for application development.
- **Static and shared linking** — Independently compiled static and shared libraries where supported.
- **Header-only libraries** — Useful header-only libraries included alongside compiled libraries.
- **Built from source** — Components are compiled from upstream source code.
- **Pinned sources** — Source versions, revisions and integrity checksums maintained in TOML manifests.
- **Automated builds** — Dependency-aware GitHub Actions workflows with caching and component verification.

## Included Components

### Development Toolchain

| Component | Description |
|---|---|
| GCC | GNU Compiler Collection |
| MinGW-w64 | Windows headers and runtime |
| GNU Binutils | Assembler, linker, archiver and binary utilities |
| GDB | GNU debugger |
| GNU Make | Build automation |

#### GCC Configuration

GCC is built with the following language frontends:

- C
- C++
- Fortran

| Setting | Value |
|---|---|
| Target | `x86_64-w64-mingw32` |
| Host | Native Windows x64 |
| Languages | C, C++, Fortran |
| Thread model | Win32 |
| C runtime | UCRT |
| Multilib | Disabled |
| Bootstrap | Disabled |
| Native host and target | Yes |

The resulting compiler targets native 64-bit Windows applications.

### Build Tools

| Component | Description |
|---|---|
| CMake | Build-system generation, testing and packaging |
| Ninja | Fast build system |
| pkgconf | pkg-config implementation |

### Toolchain Dependencies

The following libraries provide functionality required by the compiler and supporting development tools.

| Library | Description |
|---|---|
| GMP | Multiple-precision arithmetic |
| MPFR | Multiple-precision floating-point arithmetic |
| MPC | Multiple-precision complex arithmetic |
| ISL | Integer Set Library |
| zlib | General-purpose compression |
| zstd | Zstandard compression |
| ncurses | Terminal handling |
| libiconv | Character-set conversion |
| OpenSSL | Cryptographic and TLS functionality |

## Development Libraries

Windows DevKit includes a collection of independently built libraries that developers can use in their own applications.

### Compression

| Library | Description |
|---|---|
| zlib | General-purpose compression |
| zstd | Zstandard compression |
| bzip2 | Block-sorting compression |
| xz | LZMA compression |
| lz4 | Fast compression |
| libdeflate | High-performance DEFLATE compression |

### Utility Libraries

| Library | Description |
|---|---|
| xxHash | Fast non-cryptographic hashing |
| uthash | Hash tables for C |

### Data and Serialization

| Library | Description |
|---|---|
| SQLite | Embedded SQL database |
| cJSON | JSON parsing and generation in C |
| Jansson | JSON parsing and generation in C |
| simdjson | High-performance JSON parsing |
| RapidJSON | JSON parsing and generation in C++ |
| pugixml | Lightweight XML processing in C++ |
| TinyXML-2 | Lightweight XML processing |
| libxml2 | Comprehensive XML processing |
| libyaml | YAML processing |
| yaml-cpp | YAML processing in C++ |
| toml++ | TOML parsing and generation in C++ |
| libcsv | CSV parsing |

### Text Processing and Internationalisation

| Library | Description |
|---|---|
| Expat | XML parser |
| libiconv | Character-set conversion |
| utf8proc | UTF-8 processing and normalisation |
| ICU | Unicode and internationalisation support |

### Graphics and Multimedia

| Library | Description |
|---|---|
| SDL3 | Cross-platform multimedia and application development |
| GLFW | Window and OpenGL/Vulkan context management |
| FreeType | Font rendering |

### Image Processing

| Library | Description |
|---|---|
| libpng | PNG image processing |
| libjpeg-turbo | JPEG image processing |
| libwebp | WebP image processing |
| giflib | GIF image processing |
| libtiff | TIFF image processing |

### Audio

| Library | Description |
|---|---|
| OpenAL Soft | 3D audio processing and playback |
| miniaudio | Lightweight audio playback and capture |
| libogg | Ogg container format |
| libvorbis | Vorbis audio codec |
| libopus | Opus audio codec |

## Static and Shared Libraries

One of the primary goals of Windows DevKit is to provide developers with both static and shared versions of commonly used development libraries.

Where supported, libraries are independently compiled in both configurations rather than relying on a single shared build or an import library alone.

### Libraries with Static and Shared Builds

The following libraries have build configurations for both static and shared binaries:

| Library | Static | Shared |
|---|:---:|:---:|
| zlib | Yes | Yes |
| zstd | Yes | Yes |
| bzip2 | Yes | Yes |
| xz | Yes | Yes |
| lz4 | Yes | Yes |
| libdeflate | Yes | Yes |
| xxHash | Yes | Yes |
| SQLite | Yes | Yes |
| cJSON | Yes | Yes |
| Jansson | Yes | Yes |
| simdjson | Yes | Yes |
| pugixml | Yes | Yes |
| TinyXML-2 | Yes | Yes |
| libyaml | Yes | Yes |
| yaml-cpp | Yes | Yes |
| Expat | Yes | Yes |
| libxml2 | Yes | Yes |
| utf8proc | Yes | Yes |
| libcsv | Yes | Yes |
| GLFW | Yes | Yes |
| SDL3 | Yes | Yes |
| FreeType | Yes | Yes |
| libpng | Yes | Yes |
| libjpeg-turbo | Yes | Yes |
| libwebp | Yes | Yes |
| giflib | Yes | Yes |
| libtiff | Yes | Yes |
| OpenAL Soft | Yes | Yes |
| libogg | Yes | Yes |
| libvorbis | Yes | Yes |
| libopus | Yes | Yes |

Static and shared builds are installed into the same component prefix, preserving the headers and other development files.

### Other Library Formats

Not every library requires or supports independently compiled static and shared binaries.

| Library | Distribution |
|---|---|
| OpenSSL | Shared library build |
| ncurses | Static library build |
| ICU | Static library build |
| RapidJSON | Header-only |
| toml++ | Header-only |
| miniaudio | Header-only |
| uthash | Header-only |

### Library Files

Depending on the individual component, installations can include:

| File | Purpose |
|---|---|
| `.h` | Development headers |
| `.a` | Static library archive |
| `.dll` | Windows shared library |
| `.dll.a` | MinGW import library |

Static libraries can be linked directly into executables, while shared libraries can be linked through their import libraries and loaded at runtime.

This allows developers to choose the linking approach appropriate for their applications.

## Using Windows DevKit

Once a Windows DevKit distribution is available, extract it to a convenient location.

For example:

```text
C:\Tools\Windows-DevKit\
```

Add the distribution's `bin` directory to your `PATH`:

```text
C:\Tools\Windows-DevKit\bin
```

This makes the included development tools accessible from PowerShell, Command Prompt and IDEs.

### Verifying the Toolchain

Open a terminal and run:

```powershell
gcc --version
g++ --version
gfortran --version

gdb --version
make --version

cmake --version
ctest --version
cpack --version

ninja --version

pkgconf --version
pkg-config --version
```

To inspect the compiler configuration:

```powershell
gcc -v
gcc -dumpmachine
gcc -print-search-dirs
```

The expected compiler target is:

```text
x86_64-w64-mingw32
```

### Compiling C

Create `hello.c`:

```c
#include <stdio.h>

int main(void) {
    printf("Hello, world!\n");
    return 0;
}
```

Compile and execute:

```powershell
gcc hello.c -o hello.exe
.\hello.exe
```

### Compiling C++

Create `hello.cpp`:

```cpp
#include <iostream>

int main() {
    std::cout << "Hello, world!" << std::endl;
    return 0;
}
```

Compile and execute:

```powershell
g++ hello.cpp -o hello.exe
.\hello.exe
```

### Compiling Fortran

Create `hello.f90`:

```fortran
program hello
    print *, "Hello, world!"
end program hello
```

Compile and execute:

```powershell
gfortran hello.f90 -o hello.exe
.\hello.exe
```

### Using CMake

Windows DevKit includes CMake and Ninja.

For projects containing a `CMakeLists.txt`, configure and build using:

```powershell
cmake -S . -B build -G Ninja
cmake --build build
```

Alternatively, GNU Make can be used:

```powershell
cmake -S . -B build -G "Unix Makefiles"
cmake --build build
```

CTest and CPack are also included.

### Using pkg-config

Windows DevKit includes `pkgconf.exe` and `pkg-config.exe`.

These tools allow applications and build systems to discover compiler and linker flags required by libraries that provide `.pc` metadata files.

For example:

```powershell
pkg-config --modversion zlib
pkg-config --cflags --libs zlib
```

## Building From Source

Windows DevKit uses GitHub Actions to build its components from upstream source code.

The build system is organised around individual component jobs, each responsible for fetching, configuring, compiling, installing and verifying a particular component.

### Build Environment

Automated builds currently use:

- GitHub-hosted `windows-latest` runners.
- MSYS2 with the UCRT64 environment.
- MinGW-w64 UCRT64 development tools.
- Bash-based component build scripts.
- PowerShell for Windows-side verification.
- Python for source fetching and manifest processing.
- CMake and Ninja where required.
- GitHub Actions caches for retaining successful build outputs.
- GitHub Actions artifacts for transferring components between jobs.

MSYS2 is used as the build environment, not as a runtime dependency of the resulting native Windows toolchain.

### Build Pipeline

The build pipeline contains independent jobs for the toolchain, build utilities and supporting libraries.

Components with no dependency relationships can build concurrently, while components requiring other libraries wait for their prerequisites.

The main toolchain follows this dependency structure:

1. Foundational libraries and build dependencies.
2. GNU Binutils.
3. MinGW-w64 headers.
4. MinGW-w64 CRT.
5. GCC dependencies, including GMP, MPFR, MPC and ISL.
6. GCC.
7. GDB.
8. Build utilities.
9. Additional development libraries.

Individual library jobs declare their dependencies explicitly.

For example, FreeType depends on zlib and libpng, while libvorbis depends on libogg.

### Source Management

Upstream sources are defined through individual TOML manifests under:

```text
sources/
```

The manifests describe the source repository or download location, selected version or revision, integrity checksum where applicable, and extraction directory.

Two source types are supported:

- **Git sources** — Retrieved from a specified repository and ref.
- **Archive sources** — Retrieved from HTTPS URLs and verified using SHA-256 or SHA-512 checksums.

The source-fetching utility is implemented in:

```text
scripts/fetch.py
```

The GitHub Actions composite action responsible for fetching sources is:

```text
.github/actions/fetch-source/
```

Source checkouts are cached between builds to reduce unnecessary downloads.

### Build Scripts

Each component has its own build script under `scripts/`.

The scripts are organised into the following categories:

| Directory | Contents |
|---|---|
| `scripts/toolchain/` | GCC, Binutils, GDB and MinGW-w64 |
| `scripts/build-tools/` | Make, CMake, Ninja and pkgconf |
| `scripts/libraries/audio/` | Audio libraries |
| `scripts/libraries/compression/` | Compression libraries |
| `scripts/libraries/crypto/` | Cryptographic libraries |
| `scripts/libraries/data/` | Data and serialization libraries |
| `scripts/libraries/graphics/` | Graphics and multimedia libraries |
| `scripts/libraries/image/` | Image processing libraries |
| `scripts/libraries/terminal/` | Terminal libraries |
| `scripts/libraries/text/` | Text processing libraries |
| `scripts/libraries/utility/` | General-purpose utility libraries |

Common build functionality is provided through shared helper scripts where appropriate.

For example:

```text
scripts/build-cmake-both.sh
```

This helper builds supported CMake-based projects twice:

1. A shared library configuration.
2. A static library configuration.

Both configurations are installed into the same component prefix.

Another helper:

```text
scripts/install-license.sh
```

Collects and installs upstream license information alongside built components.

### Patches

Upstream compatibility fixes are maintained separately under:

```text
patches/
```

This keeps modifications to upstream projects separate from their build scripts.

Patches are applied by the relevant component build scripts and are intended to remain reproducible across repeated builds.

### Caching and Verification

The build pipeline uses several mechanisms to improve build efficiency and reliability:

- **Source caching** — Previously fetched source checkouts are restored where possible.
- **Build caching** — Previously installed component outputs are restored when their cache keys match.
- **Dependency-aware builds** — Jobs explicitly declare the components they require.
- **Artifact sharing** — Completed components are uploaded as workflow artifacts for dependent jobs.
- **Parallel compilation** — Build scripts derive their parallel job counts from available processors.
- **Verification** — Jobs check expected installation files and execute relevant utilities.
- **Pinned sources** — Source revisions and integrity checks are maintained centrally.
- **Cache invalidation** — Cache keys incorporate relevant manifests, scripts and patches.

A successful cache restoration does not eliminate component verification or artifact publication.

### Running a Build

The main build workflow is located at:

```text
.github/workflows/build.yaml
```

It supports:

- Manual execution through the GitHub Actions interface.
- Automatic execution when a version tag matching `v*` is pushed.

Each component is built independently where possible.

Completed components are uploaded as GitHub Actions workflow artifacts and can be downloaded by dependent jobs.

### Inspecting the Toolchain

An additional workflow is available at:

```text
.github/workflows/inspect-toolchain.yaml
```

It can be triggered manually to inspect compiler configuration and runtime dependencies on a Windows runner.

This is useful for investigating compiler behaviour, Windows runtime requirements and the differences between the host environment and the resulting toolchain.

## Repository Structure

The repository is organised around source definitions, component build scripts, patches and GitHub Actions automation.

```text
windows-devkit/
│
├── .github/
│   ├── actions/
│   │   └── fetch-source/
│   │
│   └── workflows/
│       ├── build.yaml
│       └── inspect-toolchain.yaml
│
├── patches/
│   ├── icu/
│   ├── libvorbis/
│   ├── make/
│   ├── ncurses/
│   └── yaml-cpp/
│
├── scripts/
│   ├── toolchain/
│   ├── build-tools/
│   ├── libraries/
│   │   ├── audio/
│   │   ├── compression/
│   │   ├── crypto/
│   │   ├── data/
│   │   ├── graphics/
│   │   ├── image/
│   │   ├── terminal/
│   │   ├── text/
│   │   └── utility/
│   │
│   ├── build-cmake-both.sh
│   ├── fetch.py
│   └── install-license.sh
│
├── sources/
│   ├── build-tools/
│   ├── libraries/
│   │   ├── audio/
│   │   ├── compression/
│   │   ├── crypto/
│   │   ├── data/
│   │   ├── graphics/
│   │   ├── image/
│   │   ├── terminal/
│   │   ├── text/
│   │   └── utility/
│   │
│   └── toolchain/
│
├── LICENSE
└── README.md
```

Build outputs, downloaded sources, intermediate files and installed components are generated during the build process and are not maintained as source files in the repository.

## Project Scope

Windows DevKit currently focuses on native 64-bit Windows development using GCC, MinGW-w64 and UCRT.

The project aims to provide a useful general-purpose development environment without requiring developers to install and maintain an entire MSYS2 distribution.

Current scope includes:

- Native x86-64 Windows development.
- C, C++ and Fortran compilation.
- GNU development and debugging tools.
- Common build systems.
- Static and shared development libraries.
- Header-only development libraries.
- Native Windows application development.

The project does not aim to provide a complete Unix-like environment or a graphical IDE.

Additional development tools and libraries may be introduced as the project evolves.

## Contributing

Contributions, bug reports and suggestions are welcome.

If you encounter an issue with a component build, source download or resulting executable, please open an issue in the [GitHub issue tracker](https://github.com/Matt-DESTROYER/windows-devkit/issues).

When contributing, please consider the following:

- Keep source versions, revisions and integrity checks in the appropriate TOML manifest under `sources/`.
- Keep component-specific build logic in the appropriate script under `scripts/`.
- Use shared build helpers where they provide a suitable abstraction.
- Keep upstream compatibility patches under `patches/`.
- Ensure patches and build scripts are safe to execute repeatedly.
- Preserve dependency relationships between GitHub Actions jobs.
- Ensure cache keys account for relevant source definitions, build scripts and patches.
- Verify that installed components contain their expected headers, libraries and executables.
- Preserve compatibility with the native Windows x64 UCRT build environment.
- Provide static and shared configurations where supported and appropriate.
- Include upstream license information when introducing new components.

## License

Windows DevKit's repository is distributed under the GNU General Public License v3.0.

See [LICENSE](LICENSE) for details.

Individual components are subject to their respective upstream licenses. Their license information is maintained alongside the installed component outputs where available.

---

**Windows DevKit** — A native Windows development environment, built from source.
