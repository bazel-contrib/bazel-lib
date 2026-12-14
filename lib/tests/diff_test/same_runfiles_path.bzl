"""Helpers for the test that diff_test refuses two files with one runfiles path."""

load("@bazel_skylib//lib:unittest.bzl", "analysistest", "asserts")

def _generated_as_impl(ctx):
    # Declared rather than predeclared, so Bazel does not refuse its clash with the source file.
    out = ctx.actions.declare_file(ctx.attr.file_name)
    ctx.actions.write(out, "generated\n")
    return [DefaultInfo(files = depset([out]))]

generated_as = rule(
    doc = "Generates a file with the given name in this package, beside any source file of that name.",
    implementation = _generated_as_impl,
    attrs = {"file_name": attr.string(mandatory = True)},
)

def _same_runfiles_path_test_impl(ctx):
    env = analysistest.begin(ctx)
    asserts.expect_failure(env, "have the same runfiles path")
    return analysistest.end(env)

same_runfiles_path_test = analysistest.make(
    _same_runfiles_path_test_impl,
    expect_failure = True,
)
