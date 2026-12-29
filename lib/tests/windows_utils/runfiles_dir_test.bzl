"Tests that the Windows launcher prefers an existing manifest and otherwise resolves its payload in RUNFILES_DIR."

load("//lib:windows_utils.bzl", "create_windows_native_launcher_script")
load("//lib/private:paths.bzl", "paths")

_SUCCESS_MARKER = "WINDOWS_RUNFILES_DIR_OK"

def _windows_runfiles_dir_test_impl(ctx):
    shell_script = ctx.actions.declare_file(ctx.label.name + "_payload.sh")
    ctx.actions.write(
        output = shell_script,
        content = "#!/usr/bin/env bash\necho {}\n".format(_SUCCESS_MARKER),
        is_executable = True,
    )
    launcher = create_windows_native_launcher_script(ctx, shell_script)
    launcher_rlocation = paths.to_rlocation_path(ctx, launcher)
    shell_script_rlocation = paths.to_rlocation_path(ctx, shell_script)
    payload_dir = shell_script_rlocation.rpartition("/")[0].replace("/", "\\")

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

set "test_root=%TEST_TMPDIR:/=\%\windows-runfiles-dir"
if exist "!test_root!" rmdir /s /q "!test_root!"
mkdir "!test_root!\runfiles\{payload_dir}"
mkdir "!test_root!\empty"
set "case_launcher=!test_root!\launcher.bat"
copy /y "!launcher!" "!case_launcher!" >NUL
copy /y "!payload!" "!test_root!\runfiles\{shell_script_path}" >NUL
set "case_manifest=!test_root!\MANIFEST"
set "payload_manifest=!payload:\=/!"
> "!case_manifest!" echo {shell_script_rlocation} !payload_manifest!
set "RUNFILES_MANIFEST_ONLY=1"

rem No manifest: the payload is found in RUNFILES_DIR.
set "RUNFILES_MANIFEST_FILE="
set "RUNFILES_DIR=!test_root!\runfiles"
call :run_case no-manifest
if errorlevel 1 exit /b 1

rem A manifest that does not exist, as inherited into a sandbox.
set "RUNFILES_MANIFEST_FILE=!test_root!\missing\MANIFEST"
call :run_case missing-manifest
if errorlevel 1 exit /b 1

rem An existing manifest wins over RUNFILES_DIR, which lacks the payload.
set "RUNFILES_MANIFEST_FILE=!case_manifest!"
set "RUNFILES_DIR=!test_root!\empty"
call :run_case manifest-first
if errorlevel 1 exit /b 1

rem The path of an earlier lookup is not the result for a payload that the
rem manifest lacks.
> "!case_manifest!" echo other/payload.sh !payload_manifest!
set "abs_path=!payload_manifest!"
cmd /d /c ""!case_launcher!"" > "!test_root!\missing-payload.txt" 2>&1
if not errorlevel 1 (
  echo>&2 FAIL: missing-payload
  type "!test_root!\missing-payload.txt" 1>&2
  exit /b 1
)
exit /b 0

:run_case
set "case_output=%TEST_TMPDIR:/=\%\runfiles-dir-%~1.txt"
rem A child cmd, because rlocation fails with "exit 1", which would end this
rem script before it reports the case.
cmd /d /c ""!case_launcher!"" > "!case_output!" 2>&1
if errorlevel 1 (
  echo>&2 FAIL: %~1
  type "!case_output!" 1>&2
  exit /b 1
)
%SYSTEMROOT%\system32\findstr.exe /c:"{success_marker}" "!case_output!" >NUL
if errorlevel 1 (
  echo>&2 FAIL: %~1
  type "!case_output!" 1>&2
  exit /b 1
)
exit /b 0
""".format(
            launcher_rlocation = launcher_rlocation,
            payload_dir = payload_dir,
            shell_script_path = shell_script_rlocation.replace("/", "\\"),
            shell_script_rlocation = shell_script_rlocation,
            success_marker = _SUCCESS_MARKER,
        ).splitlines()),
        is_executable = True,
    )

    return [DefaultInfo(
        executable = test,
        runfiles = ctx.runfiles(files = [launcher, shell_script]),
    )]

windows_runfiles_dir_test = rule(
    implementation = _windows_runfiles_dir_test_impl,
    test = True,
    toolchains = ["@bazel_tools//tools/sh:toolchain_type"],
)
