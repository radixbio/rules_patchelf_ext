load("@rules_patchelf//:rule.bzl", "patchelf")

# Regression tests: build main ELF that needs libpatchelf_lib_a.so, run patchelf
# to rewrite DT_NEEDED and DT_RUNPATH, and use ldd to confirm the patching took
# effect. Explicit -Wl,-soname makes the DT_NEEDED entry in the consumer a stable
# "libpatchelf_lib_a.so" string (rather than a bazel-mangled solib path).
cc_binary(
    name = "libpatchelf_lib_a.so",
    srcs = [
        "patchelf_lib.h",
        "patchelf_lib_a.c",
    ],
    linkopts = ["-Wl,-soname,libpatchelf_lib_a.so"],
    linkshared = True,
    target_compatible_with = ["@platforms//os:linux"],
)

cc_binary(
    name = "libpatchelf_lib_b.so",
    srcs = [
        "patchelf_lib.h",
        "patchelf_lib_b.c",
    ],
    linkopts = ["-Wl,-soname,libpatchelf_lib_b.so"],
    linkshared = True,
    target_compatible_with = ["@platforms//os:linux"],
)

cc_import(
    name = "patchelf_lib_a",
    hdrs = ["patchelf_lib.h"],
    shared_library = ":libpatchelf_lib_a.so",
    target_compatible_with = ["@platforms//os:linux"],
)

cc_binary(
    name = "patchelf_main",
    srcs = ["patchelf_main.c"],
    target_compatible_with = ["@platforms//os:linux"],
    deps = [":patchelf_lib_a"],
)

patchelf(
    name = "patchelf_main_replaced",
    command = "--replace-needed libpatchelf_lib_a.so libpatchelf_lib_b.so",
    obj = ":patchelf_main",
    output = "patchelf_main_replaced",
    target_compatible_with = ["@platforms//os:linux"],
)

patchelf(
    name = "patchelf_main_rpath",
    command = "--set-rpath $ORIGIN",  # note: no quotes around $ORIGIN
    obj = ":patchelf_main_replaced",
    output = "patchelf_main_rpath",
    target_compatible_with = ["@platforms//os:linux"],
)

sh_test(
    name = "patchelf_main_ldd_test",
    srcs = ["assert_ldd.sh"],
    args = [
        "$(location :patchelf_main)",
        "libpatchelf_lib_a.so",
    ],
    data = [":patchelf_main"],
    target_compatible_with = ["@platforms//os:linux"],
)

sh_test(
    name = "patchelf_main_replaced_ldd_test",
    srcs = ["assert_ldd.sh"],
    args = [
        "$(location :patchelf_main_replaced)",
        "libpatchelf_lib_b.so",
        "'not found'",
    ],
    data = [":patchelf_main_replaced"],
    target_compatible_with = ["@platforms//os:linux"],
)

# With RPATH=$ORIGIN the loader looks in the binary's own directory. sh_test
# stages libpatchelf_lib_b.so in the runfiles tree next to patchelf_main_rpath,
# so ldd should resolve it instead of reporting "not found".
# Patterns prefixed with "!" are negative assertions.
sh_test(
    name = "patchelf_main_rpath_ldd_test",
    srcs = ["assert_ldd.sh"],
    args = [
        "$(location :patchelf_main_rpath)",
        "libpatchelf_lib_b.so",
        "'!not found'",
    ],
    data = [
        ":libpatchelf_lib_b.so",
        ":patchelf_main_rpath",
    ],
    target_compatible_with = ["@platforms//os:linux"],
)

# Target @com_github_rules_patchelf//examples:link_with_me_first up-to-date:
#   bazel-bin/external/com_github_rules_patchelf/examples/liblink_with_me_first.a
#   bazel-bin/external/com_github_rules_patchelf/examples/liblink_with_me_first.so
cc_library(
    name = "link_with_me_first",
    srcs = ["foo.cc"],
    hdrs = ["foo.h"],
    linkstatic = False,
)

# Target @com_github_rules_patchelf//examples:patchelf_link_with_me up-to-date:
#   bazel-bin/external/com_github_rules_patchelf/examples/libpatchelf_link_with_me.a
#   bazel-bin/external/com_github_rules_patchelf/examples/libpatchelf_link_with_me.so
cc_library(
    name = "patchelf_link_with_me",
    srcs = ["bar.cc"],
    hdrs = ["foo.h"],
    linkstatic = False,
)

# $ ldd bazel-bin/external/com_github_rules_patchelf/examples/main
#         linux-vdso.so.1 (0x000076bf06a81000)
#         libexternal_Scom_Ugithub_Urules_Upatchelf_Sexamples_Sliblink_Uwith_Ume_Ufirst.so
cc_binary(
    name = "main",
    srcs = ["main.cc"],
    linkstatic = False,
    deps = [":link_with_me_first"],
)

# $ ldd bazel-bin/external/com_github_rules_patchelf/examples/main_patched
#         linux-vdso.so.1 (0x0000711160159000)
#         libpatchelf_link_with_me.so => not found
patchelf(
    name = "main_patched",
    command = "--replace-needed libexternal_Scom_Ugithub_Urules_Upatchelf_Sexamples_Sliblink_Uwith_Ume_Ufirst.so libpatchelf_link_with_me.so",
    obj = ":main",
    output = "main_patched",
    target_compatible_with = [
        "@platforms//os:linux",
    ],
)

# $ ldd bazel-bin/external/com_github_rules_patchelf/examples/main_rpath
#         linux-vdso.so.1 (0x000071d176802000)
#         libpatchelf_link_with_me.so => /home/dhash/radix/code/monorepo/bazel-bin/external/com_github_rules_patchelf/examples/libpatchelf_link_with_me.so (0x000071d1767f3000)
patchelf(
    name = "main_rpath",
    command = "--set-rpath $ORIGIN",  # note: the lack of quotes around $ORIGIN
    obj = ":main_patched",
    output = "main_rpath",
    target_compatible_with = [
        "@platforms//os:linux",
    ],
)
