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
