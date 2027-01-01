"""Unit tests for resolving the names in include_external_repositories."""

load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//lib/private:copy_to_directory.bzl", "with_canonical_repo_names")

_CANONICAL_NAMES = {
    "foo": "foo+",
    "Foo-1.2_bar": "foo+1.2",
    "1foo": "foo+",
    "main": "",
    "workspace_repo": "workspace_repo",
}

def _package_relative_label(label):
    name = label[len("@"):-len("//:BUILD")]
    if name == "unknown":
        return "@@[unknown repo 'unknown' requested from @@]//:BUILD"
    if name not in _CANONICAL_NAMES:
        fail("invalid repository name", name)
    return struct(repo_name = _CANONICAL_NAMES[name])

# Stands in for a rule context on Bazel 9 and later, so that the tests run on every version.
_CTX = struct(package_relative_label = _package_relative_label)

def _resolves_names_impl(ctx):
    env = unittest.begin(ctx)
    for name in ["foo", "Foo-1.2_bar", "1foo"]:
        asserts.equals(env, [name, _CANONICAL_NAMES[name]], with_canonical_repo_names(_CTX, [name]))
    return unittest.end(env)

resolves_names_test = unittest.make(_resolves_names_impl)

def _keeps_other_patterns_impl(ctx):
    env = unittest.begin(ctx)
    for pattern in ["", "**", "foo?", "1foo*", ".", "@foo", "foo/bar", "unknown", "main", "workspace_repo"]:
        asserts.equals(env, [pattern], with_canonical_repo_names(_CTX, [pattern]))

    # Before Bazel 9
    asserts.equals(env, ["foo"], with_canonical_repo_names(struct(), ["foo"]))
    return unittest.end(env)

keeps_other_patterns_test = unittest.make(_keeps_other_patterns_impl)

def repo_names_test_suite():
    unittest.suite(
        "repo_names",
        partial.make(resolves_names_test, timeout = "short"),
        partial.make(keeps_other_patterns_test, timeout = "short"),
    )
