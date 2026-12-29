load("@bazel_tools//tools/build_defs/repo:git.bzl", "git_repository")
load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")
load("@bazel_tools//tools/build_defs/repo:utils.bzl", "maybe")
load("@com_github_rules_patchelf_config//:config.bzl", "PATCHELF_DARWIN", "PATCHELF_URL", "PATCHELF_VERSION", "PATCHELF_WIN")

def _patchelf_dependencies_extension_impl(module_ctx):
    patchelf_build = None
    if PATCHELF_WIN:
        patchelf_build = 'exports_files(["' + "patchelf.exe" + '"], visibility = ["//visibility:public"])'
        maybe(
            http_archive,
            name = "com_github_rules_patchelf_binary",
            strip_prefix = "bin",
            url = PATCHELF_URL,
            build_file_content = patchelf_build,
        )
    elif PATCHELF_DARWIN:
        patchelf_build = """
package(default_visibility = ["//visibility:public"])
cc_binary(
    name = "patchelf",
    srcs = ["src/patchelf.cc", "src/elf.h", "src/patchelf.h"],
    copts = ["-Wall", "-Wextra", "-Wcast-qual", "-std=c++17"],
    local_defines = ["_FILE_OFFSET_BITS=64"],
    visibility = ["//visibility:public"],
)
        """
        maybe(
            git_repository,
            name = "com_github_rules_patchelf_binary",
            tag = PATCHELF_VERSION,
            remote = "https://github.com/NixOS/patchelf.git",
            build_file_content = patchelf_build,
        )
    else:
        patchelf_build = 'exports_files(["patchelf"], visibility = ["//visibility:public"])'
        maybe(
            http_archive,
            name = "com_github_rules_patchelf_binary",
            strip_prefix = "bin",
            url = PATCHELF_URL,
            build_file_content = patchelf_build,
        )

patchelf_dependencies_extension = module_extension(
    implementation = _patchelf_dependencies_extension_impl,
    os_dependent = True,
    arch_dependent = True,
)
