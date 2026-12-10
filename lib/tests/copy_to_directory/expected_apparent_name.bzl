"""Expected output of the apparent repository name cases."""

load("//lib:copy_to_directory.bzl", "copy_to_directory_bin_action")

_TOOLCHAIN = "@bazel_lib//lib:copy_to_directory_toolchain_type"

def _expected_apparent_name_impl(ctx):
    # Bazel 9 and later resolve an apparent repository name in
    # include_external_repositories, so the case copies the external files.
    # Earlier versions match canonical names only and copy nothing.
    resolves = hasattr(ctx, "package_relative_label")
    dst = ctx.actions.declare_directory(ctx.label.name)
    copy_to_directory_bin_action(
        ctx,
        name = ctx.label.name,
        dst = dst,
        copy_to_directory_bin = ctx.toolchains[_TOOLCHAIN].copy_to_directory_info.bin,
        files = ctx.files.srcs if resolves and ctx.attr.resolvable else [],
        include_external_repositories = ["**"],
    )
    return [DefaultInfo(files = depset([dst]))]

expected_apparent_name = rule(
    implementation = _expected_apparent_name_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = True),
        "resolvable": attr.bool(default = True),
    },
    toolchains = [_TOOLCHAIN],
)
