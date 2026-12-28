"A repository that is patched with a patch tool, in a subdirectory"

load("@bazel_lib//lib:repo_utils.bzl", "patch")

def _patched_repository_impl(rctx):
    rctx.file("BUILD.bazel", 'exports_files(["package/greeting.txt"])\n')
    rctx.file("package/greeting.txt", "hello\n")
    patch(rctx, patch_directory = "package")

patched_repository = repository_rule(
    implementation = _patched_repository_impl,
    attrs = {
        "patch_args": attr.string_list(),
        "patches": attr.label_list(),
    },
)
