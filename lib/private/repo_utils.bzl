"""Utility functions for repository rules"""

def _is_darwin(rctx):
    """Returns true if the host operating system is Darwin"""
    return rctx.os.name.lower().startswith("mac os")

def _is_linux(rctx):
    """Returns true if the host operating system is Linux"""
    return rctx.os.name.lower().startswith("linux")

def _is_freebsd(rctx):
    """Returns true if the host operating system is FreeBSD"""
    return rctx.os.name.lower().startswith("freebsd")

def _is_netbsd(rctx):
    """Returns true if the host operating system is NetBSD"""
    return rctx.os.name.lower().startswith("netbsd")

def _is_openbsd(rctx):
    """Returns true if the host operating system is OpenBSD"""
    return rctx.os.name.lower().startswith("openbsd")

def _is_dragonfly(rctx):
    """Returns true if the host operating system is DragonFly BSD"""
    return rctx.os.name.lower().startswith("dragonfly")

def _is_windows(rctx):
    """Returns true if the host operating system is Windows"""
    return rctx.os.name.lower().find("windows") != -1

def _os(rctx):
    """Returns the name of the host operating system

    Args:
        rctx: rctx

    Returns:
        The string "windows", "linux", "freebsd", "netbsd", "openbsd", "dragonfly" or "darwin" that describes the host os
    """
    if _is_darwin(rctx):
        return "darwin"
    if _is_linux(rctx):
        return "linux"
    if _is_freebsd(rctx):
        return "freebsd"
    if _is_netbsd(rctx):
        return "netbsd"
    if _is_openbsd(rctx):
        return "openbsd"
    if _is_dragonfly(rctx):
        return "dragonfly"
    if _is_windows(rctx):
        return "windows"
    fail("unrecognized os")

def _get_env_var(rctx, name, default):
    """Find an environment variable in system. Doesn't %-escape the value!

    Args:
        rctx: rctx
        name: environment variable name
        default: default value to return if env var is not set in system

    Returns:
        The environment variable value or the default if it is not set
    """

    # On Windows, the HOME environment variable is named differently.
    # See https://en.wikipedia.org/wiki/Home_directory#Default_home_directory_per_operating_system
    if name == "HOME" and _is_windows(rctx):
        name = "USERPROFILE"
    if name in rctx.os.environ:
        return rctx.os.environ[name]
    return default

def _get_home_directory(rctx):
    return _get_env_var(rctx, "HOME", None)

def _arch(rctx):
    """Returns a normalized name of the host CPU architecture.

    Alias architectures names are normalized:

    x86_64 => amd64
    aarch64 => arm64

    The result can be used to generate repository names for host toolchain
    repositories for toolchains that use these normalized names.

    Common architecture names are:

    - amd64
    - arm64
    - s390x
    - ppc64le

    Args:
        rctx: rctx

    Returns:
        The normalized host CPU architecture string.
    """
    if hasattr(rctx.os, "arch"):
        arch = rctx.os.arch
    elif _os(rctx) == "windows":
        proc_arch = (_get_env_var(rctx, "PROCESSOR_ARCHITECTURE", "") or
                     _get_env_var(rctx, "PROCESSOR_ARCHITEW6432", ""))
        if proc_arch == "ARM64":
            arch = "arm64"
        else:
            arch = "amd64"
    else:
        arch = _execute_checked(rctx, ["uname", "-m"], failure_message = "uname execution failed: {{STDERR}}").stdout.strip()

    aliases = {
        "x86_64": "amd64",
        "aarch64": "arm64",
    }

    return aliases.get(arch, arch)

def _platform(rctx):
    """Returns a normalized name of the host os and CPU architecture.

    Alias architectures names are normalized:

    x86_64 => amd64
    aarch64 => arm64

    The result can be used to generate repository names for host toolchain
    repositories for toolchains that use these normalized names.

    Common os & architecture pairs that are returned are,

    - darwin_amd64
    - darwin_arm64
    - linux_amd64
    - linux_arm64
    - linux_s390x
    - linux_ppc64le
    - windows_amd64

    Args:
        rctx: rctx

    Returns:
        The normalized `<os>_<arch>` string of the host os and CPU architecture.
    """
    os = _os(rctx)
    arch = _arch(rctx)
    return "%s_%s" % (os, arch)

def _execute_checked(rctx, arguments, failure_message = "{{ARGUMENTS}} failed with exit code {{RETURN_CODE}}: {{STDERR}}", **kwargs):
    """Executes a command, failing if it exits with a non-zero code

    Args:
        rctx: rctx
        arguments: the command and its arguments, as for `rctx.execute`
        failure_message: text to fail with when the command exits with a non-zero code.

            Substitutions are performed on the failure message, with the following substitutions being available:

            `{{ARGUMENTS}}`: The command and its arguments, separated by spaces.

            `{{RETURN_CODE}}`: The exit code of the command.

            `{{STDOUT}}`: The standard output of the command, stripped.

            `{{STDERR}}`: The standard error of the command, stripped.
        **kwargs: forwarded to `rctx.execute`, e.g. `environment`, `timeout` or `working_directory`

    Returns:
        The result of `rctx.execute`, whose `return_code` is 0
    """
    result = rctx.execute(arguments, **kwargs)
    if result.return_code != 0:
        fail(failure_message
            .replace("{{RETURN_CODE}}", str(result.return_code))
            .replace("{{STDOUT}}", result.stdout.strip())
            .replace("{{STDERR}}", result.stderr.strip())
            .replace("{{ARGUMENTS}}", " ".join([str(argument) for argument in arguments])))
    return result

repo_utils = struct(
    is_darwin = _is_darwin,
    is_linux = _is_linux,
    is_windows = _is_windows,
    get_env_var = _get_env_var,
    get_home_directory = _get_home_directory,
    os = _os,
    arch = _arch,
    platform = _platform,
    execute_checked = _execute_checked,
)
