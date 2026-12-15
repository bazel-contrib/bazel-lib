"""Unit tests for the platform tables of the registered toolchains."""

load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//lib/private:expand_template_toolchain.bzl", "EXPAND_TEMPLATE_PLATFORMS")
load("//lib/private:jq_toolchain.bzl", "JQ_PLATFORMS")
load("//lib/private:yq_toolchain.bzl", "YQ_PLATFORMS")

# Constraint values that are aliases. A toolchain() that names an alias is
# analyzed once per configuration instead of once.
_ALIASES = {
    "@platforms//cpu:arm": "@platforms//cpu:aarch32",
    "@platforms//cpu:arm64": "@platforms//cpu:aarch64",
    "@platforms//os:macos": "@platforms//os:osx",
}

def _aliases_in(platforms):
    found = []
    for platform, meta in platforms.items():
        for label in meta.compatible_with:
            if label in _ALIASES:
                found.append("{}: use {} instead of {}".format(platform, _ALIASES[label], label))
    return found

def _expand_template_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(EXPAND_TEMPLATE_PLATFORMS))
    return unittest.end(env)

expand_template_platforms_test = unittest.make(_expand_template_test_impl)

def _jq_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(JQ_PLATFORMS))
    return unittest.end(env)

jq_platforms_test = unittest.make(_jq_test_impl)

def _yq_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(YQ_PLATFORMS))
    return unittest.end(env)

yq_platforms_test = unittest.make(_yq_test_impl)

def toolchain_platforms_test_suite():
    unittest.suite(
        "toolchain_platforms_tests",
        partial.make(expand_template_platforms_test, timeout = "short"),
        partial.make(jq_platforms_test, timeout = "short"),
        partial.make(yq_platforms_test, timeout = "short"),
    )
