@echo off
echo Preparing EyeLeo for build...

:: Check if CMake is in PATH
cmake --version >nul 2>&1
if %errorlevel% neq 0 (
    echo CMake not found. Please install CMake and add it to your PATH.
    pause
    exit /b 1
)

:: Create build directory
if not exist build mkdir build

:: Configure
echo Configuring with CMake...
cmake -B build
if %errorlevel% neq 0 (
    echo CMake configuration failed.
    pause
    exit /b 1
)

:: Build
echo Building (Release)...
cmake --build build --config Release
if %errorlevel% neq 0 (
    echo Build failed.
    pause
    exit /b 1
)

echo Build success! Executable should be in build\Release or bin\
pause
