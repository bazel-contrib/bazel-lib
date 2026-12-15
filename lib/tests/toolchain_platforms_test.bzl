"""Unit tests for the platform tables of the registered toolchains."""

load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//lib/private:copy_directory_toolchain.bzl", "COPY_DIRECTORY_PLATFORMS")
load("//lib/private:copy_to_directory_toolchain.bzl", "COPY_TO_DIRECTORY_PLATFORMS")
load("//lib/private:coreutils_toolchain.bzl", "COREUTILS_PLATFORMS")
load("//lib/private:expand_template_toolchain.bzl", "EXPAND_TEMPLATE_PLATFORMS")
load("//lib/private:spawn_binary_toolchain.bzl", "SPAWN_BINARY_PLATFORMS")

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

def _copy_directory_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(COPY_DIRECTORY_PLATFORMS))
    return unittest.end(env)

copy_directory_platforms_test = unittest.make(_copy_directory_test_impl)

def _copy_to_directory_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(COPY_TO_DIRECTORY_PLATFORMS))
    return unittest.end(env)

copy_to_directory_platforms_test = unittest.make(_copy_to_directory_test_impl)

def _coreutils_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(COREUTILS_PLATFORMS))
    return unittest.end(env)

coreutils_platforms_test = unittest.make(_coreutils_test_impl)

def _expand_template_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(EXPAND_TEMPLATE_PLATFORMS))
    return unittest.end(env)

expand_template_platforms_test = unittest.make(_expand_template_test_impl)

def _spawn_binary_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, [], _aliases_in(SPAWN_BINARY_PLATFORMS))
    return unittest.end(env)

spawn_binary_platforms_test = unittest.make(_spawn_binary_test_impl)

def toolchain_platforms_test_suite():
    unittest.suite(
        "toolchain_platforms_tests",
        partial.make(copy_directory_platforms_test, timeout = "short"),
        partial.make(copy_to_directory_platforms_test, timeout = "short"),
        partial.make(coreutils_platforms_test, timeout = "short"),
        partial.make(expand_template_platforms_test, timeout = "short"),
        partial.make(spawn_binary_platforms_test, timeout = "short"),
    )
