"Tests that the Windows launcher runs the sh toolchain's shell file from runfiles, and its path otherwise."

load("@bazel_skylib//lib:unittest.bzl", "analysistest", "asserts")
load("//lib:windows_utils.bzl", "create_windows_native_launcher_script")

def _shell_file_toolchain_impl(ctx):
    return [platform_common.ToolchainInfo(
        path = ctx.attr.path,
        shell = ctx.file.shell,
        shell_runfiles = ctx.runfiles(ctx.files.shell),
    )]

# Mirrors an sh_toolchain that names its shell as a file target instead of an absolute path.
shell_file_toolchain = rule(
    implementation = _shell_file_toolchain_impl,
    attrs = {
        "path": attr.string(),
        "shell": attr.label(allow_single_file = True),
    },
)

def _launcher_impl(ctx):
    shell_script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(shell_script, "", is_executable = True)
    return [DefaultInfo(files = depset([create_windows_native_launcher_script(ctx, shell_script)]))]

windows_launcher = rule(
    implementation = _launcher_impl,
    toolchains = ["@bazel_tools//tools/sh:toolchain_type"],
)

def _test_impl(ctx):
    env = analysistest.begin(ctx)
    launcher = analysistest.target_under_test(env).label.name + ".bat"
    content = ""
    for action in analysistest.target_actions(env):
        if [f for f in action.outputs.to_list() if f.basename == launcher]:
            content = action.content
    asserts.true(env, ctx.attr.expected in content.splitlines(), "%s does not contain %r:\n%s" % (launcher, ctx.attr.expected, content))
    asserts.false(env, '"" -c' in content, launcher + " runs an empty bash path")
    return analysistest.end(env)

def _make(toolchain):
    return analysistest.make(
        _test_impl,
        attrs = {"expected": attr.string(mandatory = True)},
        config_settings = {
            "//command_line_option:extra_toolchains": [str(Label(toolchain))],
            "//command_line_option:platforms": [str(Label("//lib/tests/windows_utils:windows"))],
        },
    )

shell_file_launcher_test = _make("//lib/tests/windows_utils:shell_file_toolchain")
shell_path_launcher_test = _make("//lib/tests/windows_utils:shell_path_toolchain")
