"""Rules to test copy actions under path mapping."""

load("@bazel_lib//lib:copy_file.bzl", "COPY_FILE_TOOLCHAINS", "copy_file_action")

def _copy_from_directory_impl(ctx):
    copy_file_action(ctx, ctx.file.directory, ctx.outputs.out, dir_path = ctx.attr.path)
    return [DefaultInfo(files = depset([ctx.outputs.out]))]

copy_from_directory = rule(
    doc = "Copies `path` out of the TreeArtifact `directory` with `copy_file_action`.",
    implementation = _copy_from_directory_impl,
    attrs = {
        "directory": attr.label(allow_single_file = True, mandatory = True),
        "path": attr.string(mandatory = True),
        "out": attr.output(mandatory = True),
    },
    toolchains = COPY_FILE_TOOLCHAINS,
)

def _path_mapped_coreutils_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.run_shell(
        command = 'cat "$1" "$2" > "$3" && chmod +x "$3"',
        arguments = [ctx.file.header.path, ctx.file.coreutils.path, out.path],
        inputs = [ctx.file.header, ctx.file.coreutils],
        outputs = [out],
        mnemonic = "PathMappedCoreutils",
    )
    return [DefaultInfo(files = depset([out]), executable = out)]

path_mapped_coreutils = rule(
    doc = """Prepends `header` to the `coreutils` binary, giving a self-extracting executable.

    The binary is embedded, rather than a separate file, as `copy_file` actions get no runfiles for
    the toolchain's executable. See `path_mapped_coreutils.sh`.
    """,
    implementation = _path_mapped_coreutils_impl,
    attrs = {
        "header": attr.label(allow_single_file = True, mandatory = True),
        "coreutils": attr.label(allow_single_file = True, cfg = "exec", mandatory = True),
    },
    executable = True,
)
