@echo off
:: Configure + build the Ninja debug preset.
:: Prerequisites (one-time, per machine): Vulkan SDK, vcpkg cloned + VCPKG_ROOT set.
where cmake >nul 2>nul || (echo CMake not found in PATH & exit /b 1)
if "%VCPKG_ROOT%"=="" (echo VCPKG_ROOT not set & exit /b 1)

cd ../
cmake --preset x64-vs
cmake --build out/build/x64-vs