return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            {
                "mason-org/mason.nvim",
                opts = {
                    ui = {
                        icons = {
                            package_installed = "✓",
                            package_pending = "➜",
                            package_uninstalled = "✗"
                        },
                        border = "rounded",
                    }
                }
            },
            {
                "mason-org/mason-lspconfig.nvim",
                opts = {
                    ensure_installed = { "lua_ls", "clangd" },
                },
                dependencies = { "mason-org/mason.nvim" },
            },
            { "saghen/blink.cmp" }
        }
    }
}
