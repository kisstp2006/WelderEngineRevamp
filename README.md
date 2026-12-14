# Welder Engine

The Welder Engine is a cross platform game engine that can be used to make simulations of any kind. Projects range from simple prototypes to professional 2D and 3D games, simple physics or graphics demonstrations to robust, realistic simulations.

![Editor](https://github.com/WelderFoundation/Media/blob/main/Editor/Editor-MineCartLevel2_2.png?raw=true)

## Licensing

**Original code — MIT License.** The original Welder Engine code through and including commit [`0ec92e7`](https://github.com/WelderFoundation/WelderEngineRevamp/commit/0ec92e79678bbcd7591ad67dcb10ac0bf5e3905f) remains available under the [MIT License](LICENSE.md). Later changes do not affect the rights granted under that license for the original code.

**New contributions — Proprietary. All rights reserved.** All original additions and modifications introduced in every subsequent commit to this project are proprietary. No permission to use, copy, modify, or distribute those contributions is granted without express authorization from the respective copyright holders.

Third-party components remain subject to their own licenses.

# Features

## Editor
- A discrete launcher that provides access to all project and engine builds
- Editor modes customized for 2D and 3D projects
- Full-featured text editor with dozens of hotkeys and configuration options 

## Architecture
Component-based architecture applied across the engine in the form of :
- ZilchComponents for game object behaviors 
- ZilchFragment for fragment, vertex, and geometry shaders
- ContentComponents for Resources meta data 

## Graphics
- Fully modifiable, scripted rendering pipeline
- With a physically-based renderer provided as the default renderer
- Dedicated render thread

## Physics
- Custom-built, three-dimensional, constraint-based physics engine
- Regions that can apply both pre-defined and user-defined PhysicsEffects
- Robust, customizable joint system

## Audio
- Scripted, node-based DST system
- 3D sound positioning and attenuation

## Zilch
- High-level scripting and shader language

# Building

## Windows x64

Install Visual Studio 2022 or 2026 (Build Tools is enough) with **Desktop development with C++**, the Windows SDK and CMake tools for Windows. The batch file looks for the CMake bundled with Visual Studio, then a standalone CMake installation (3.25.1+ for VS 2022, 4.2+ for VS 2026).

Clone the repository with its dependencies once in Command Prompt.

```bat
git clone --recurse-submodules https://github.com/kisstp2006/WelderEngineRevamp.git
cd WelderEngineRevamp
build.bat
```

For an existing checkout missing dependencies, run `git submodule update --init --recursive` once. With the sources present, double-click `build.bat` or run it from Command Prompt. Git is optional for build metadata. Without it, the revision defaults to zero.

| Command | Result |
| --- | --- |
| `build.bat` | Configure and build the editor and launcher in Release mode |
| `build.bat Debug` | Build with debugging enabled |
| `build.bat Release configure` | Generate the Visual Studio solution only |
| `build.bat Release pack` | Build and create editor and launcher ZIPs, including any existing prebuilt content |
| `build.bat Release prebuilt` | Build and run both applications to generate prebuilt content |
| `build.bat Release docs` | Generate API documentation with Doxygen installed on PATH |
| `build.bat Release all` | Build, generate prebuilt content, package both applications and generate documentation if Doxygen is available |

The optional third argument selects the Visual Studio installation. Use `vs2026` for the stable 2026 tools, `insiders` for the 2026 Insiders tools, or `vs2022` for Visual Studio 2022. The default `auto` prefers stable 2026, then Insiders, then 2022.

```bat
build.bat Release build vs2026
build.bat Release build insiders
build.bat Release open insiders
```

The `open` action generates the solution and opens it in the chosen IDE. If Insiders is installed without its C++ tools, Insiders mode uses stable 2026 Build Tools for compilation and can still open the solution in the Insiders IDE. Install the C++ workload in Insiders to use its own compiler. Separate build directories are used when different compiler installations are selected.

The first argument also accepts `RelWithDebInfo` and `MinSizeRel`. Each configuration has its own output directory. The first configuration can take several minutes while CMake checks external libraries.

Release outputs are in `Build\Win64-Release` under the following paths.

- `Code\Libraries\Projects\WelderEditor\Release\WelderEditor.exe`
- `Code\Libraries\Projects\WelderLauncher\Release\WelderLauncher.exe`
- `Packages\` for ZIP archives
