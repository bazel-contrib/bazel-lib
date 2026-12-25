"""run_binary variant that passes its sources as argv entries."""

load("//lib:run_binary.bzl", "run_binary_lib")

def _add_srcs(ctx, args):
    args.add_all(ctx.files.srcs)

def _impl(ctx):
    return run_binary_lib.implementation(ctx, add_tool_args = _add_srcs)

run_binary_with_src_args = rule(
    implementation = _impl,
    attrs = run_binary_lib.attrs,
    toolchains = run_binary_lib.toolchains,
)
