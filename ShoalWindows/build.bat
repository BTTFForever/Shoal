@echo off
rem Builds build\Shoal.scr (and the same binary as build\Shoal.exe) on Windows. build.sh is the Linux cross-build.
rem Needs Visual Studio 2022 with the C++ x64 tools and a Windows SDK, and Python 3 on PATH.
rem The C runtime is linked statically (/MT), so the .scr runs without the Visual C++ redistributable.
setlocal
cd /d "%~dp0"
set "PATH=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer;%PATH%"
set "VS="
for /f "usebackq delims=" %%i in (`vswhere.exe -version "[17.0,18.0)" -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS=%%i"
if not defined VS echo Visual Studio 2022 with the C++ x64 tools was not found.& exit /b 1
call "%VS%\VC\Auxiliary\Build\vcvars64.bat" >nul || goto fail

set "CORE=..\ShoalCore"
if not exist build mkdir build
set PYTHONUTF8=1
python "%CORE%\embed_shaders.py" "%CORE%\shaders" build\shaders_gen.cpp || goto fail
rc /nologo /fo build\Shoal.res Shoal.rc || goto fail
cl /nologo /O2 /MT /EHsc /std:c++17 /utf-8 /DUNICODE /D_UNICODE /DNDEBUG /W3 /I"%CORE%" /I"%CORE%\include" /Fobuild\ /Febuild\Shoal.scr ^
    shoal_win.cpp "%CORE%\shoal_engine.cpp" "%CORE%\shoal_fishshape.cpp" "%CORE%\shoal_gl_win.cpp" build\shaders_gen.cpp build\Shoal.res ^
    /link /subsystem:windows /entry:wWinMainCRTStartup user32.lib gdi32.lib kernel32.lib advapi32.lib comctl32.lib comdlg32.lib winmm.lib opengl32.lib || goto fail
copy /y build\Shoal.scr build\Shoal.exe >nul || goto fail
echo Build succeeded: %~dp0build\Shoal.scr
exit /b 0

:fail
echo Build failed.
exit /b 1
