"Tests that the Windows launcher exports RUNFILES_MANIFEST_FILE to a sibling payload."

load("//lib:windows_utils.bzl", "create_windows_native_launcher_script")
load("//lib/private:paths.bzl", "paths")

_SUCCESS_MARKER = "WINDOWS_EXPORTED_MANIFEST_OK"

def _windows_exported_manifest_test_impl(ctx):
    shell_script = ctx.actions.declare_file(ctx.label.name + "_payload.sh")
    ctx.actions.write(
        output = shell_script,
        content = """#!/usr/bin/env bash
if [[ -n "${{RUNFILES_MANIFEST_FILE:-}}" && -f "${{RUNFILES_MANIFEST_FILE}}" ]]; then
  echo {}
fi
""".format(_SUCCESS_MARKER),
        is_executable = True,
    )
    launcher = create_windows_native_launcher_script(ctx, shell_script)
    launcher_rlocation = paths.to_rlocation_path(ctx, launcher)
    shell_script_rlocation = paths.to_rlocation_path(ctx, shell_script)

    test = ctx.actions.declare_file(ctx.label.name + ".bat")
    ctx.actions.write(
        output = test,
        content = "\r\n".join(r"""@echo off
SETLOCAL ENABLEEXTENSIONS
SETLOCAL ENABLEDELAYEDEXPANSION
goto :test_main

:resolve_test_runfile
set "logical_path=%~1"
set "resolved_path="
if defined RUNFILES_MANIFEST_FILE if exist "!RUNFILES_MANIFEST_FILE!" (
  set "test_manifest=!RUNFILES_MANIFEST_FILE:/=\!"
  for /F "tokens=1,* usebackq" %%i in (`%SYSTEMROOT%\system32\findstr.exe /l /c:"!logical_path! " "!test_manifest!"`) do (
    set "resolved_path=%%j"
  )
)
if not defined resolved_path if defined RUNFILES_DIR if exist "!RUNFILES_DIR!\!logical_path:/=\!" (
  set "resolved_path=!RUNFILES_DIR!\!logical_path:/=\!"
)
if not defined resolved_path exit /b 1
set "resolved_path=!resolved_path:/=\!"
set "%~2=!resolved_path!"
exit /b 0

:test_main
call :resolve_test_runfile "{launcher_rlocation}" launcher
if errorlevel 1 exit /b 1
call :resolve_test_runfile "{shell_script_rlocation}" payload
if errorlevel 1 exit /b 1

rem Stage the launcher next to its payload with only a <launcher>.runfiles_manifest
rem beside it, and clear the runfiles environment. The launcher runs the sibling
rem payload without calling :rlocation, but must still export the manifest so the
rem payload's own runfiles lookups work.
set "test_root=%TEST_TMPDIR:/=\%\windows-exported-manifest"
if exist "!test_root!" rmdir /s /q "!test_root!"
mkdir "!test_root!"
for %%f in ("!launcher!") do set "launcher_name=%%~nxf"
for %%f in ("!payload!") do set "payload_name=%%~nxf"
copy /y "!launcher!" "!test_root!\!launcher_name!" >NUL
copy /y "!payload!" "!test_root!\!payload_name!" >NUL
> "!test_root!\!launcher_name!.runfiles_manifest" echo {shell_script_rlocation} !test_root!/!payload_name!

set "RUNFILES_MANIFEST_FILE="
set "RUNFILES_DIR="
set "RUNFILES_MANIFEST_ONLY="
set "case_output=%TEST_TMPDIR:/=\%\exported-manifest-output.txt"
call "!test_root!\!launcher_name!" > "!case_output!" 2>&1
if errorlevel 1 (
  echo>&2 FAIL: launcher exited non-zero.
  type "!case_output!" 1>&2
  exit /b 1
)
%SYSTEMROOT%\system32\findstr.exe /c:"{success_marker}" "!case_output!" >NUL
if errorlevel 1 (
  echo>&2 FAIL: payload did not see RUNFILES_MANIFEST_FILE.
  type "!case_output!" 1>&2
  exit /b 1
)
exit /b 0
""".format(
            launcher_rlocation = launcher_rlocation,
            shell_script_rlocation = shell_script_rlocation,
            success_marker = _SUCCESS_MARKER,
        ).splitlines()),
        is_executable = True,
    )

    return [DefaultInfo(
        executable = test,
        runfiles = ctx.runfiles(files = [launcher, shell_script]),
    )]

windows_exported_manifest_test = rule(
    implementation = _windows_exported_manifest_test_impl,
    test = True,
    toolchains = ["@bazel_tools//tools/sh:toolchain_type"],
)
