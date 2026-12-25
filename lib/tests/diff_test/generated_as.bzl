"""A helper for testing diff_test on two files with one runfiles path."""

def _generated_as_impl(ctx):
    # Declared rather than predeclared, so Bazel does not refuse its clash with the source file.
    out = ctx.actions.declare_file(ctx.attr.file_name)
    ctx.actions.write(out, ctx.attr.content)
    return [DefaultInfo(files = depset([out]))]

generated_as = rule(
    doc = "Generates a file with the given name in this package, beside any source file of that name.",
    implementation = _generated_as_impl,
    attrs = {
        "content": attr.string(mandatory = True),
        "file_name": attr.string(mandatory = True),
    },
)
