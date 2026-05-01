load(":patchelf_configure.bzl", "patchelf_configure_repo_rule")

def _patchelf_config_extension_impl(module_ctx):
    # Get the config from the root module
    root_config = None
    for mod in module_ctx.modules:
        for config in mod.tags.config:
            if root_config:
                fail("patchelf can only be configured once")
            root_config = config

    if not root_config:
        # Default configuration
        root_config = struct(version = "0.18.0")

    patchelf_configure_repo_rule(
        name = "com_github_rules_patchelf_config",
        version = root_config.version,
    )

_config = tag_class(
    attrs = {
        "version": attr.string(
            doc = "Patchelf version to use",
            default = "0.18.0",
        ),
    },
)

patchelf_config_extension = module_extension(
    implementation = _patchelf_config_extension_impl,
    tag_classes = {
        "config": _config,
    },
)
