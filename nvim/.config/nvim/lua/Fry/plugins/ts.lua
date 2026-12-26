return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        ts.setup()
        ts.install({ "vimdoc", "c", "cpp", "lua", "rust", "bash" })

        local installing = {}
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
            callback = function(ev)
                if pcall(vim.treesitter.start, ev.buf) then
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    return
                end

                if vim.bo[ev.buf].buftype ~= "" then
                    return
                end

                local lang = vim.treesitter.language.get_lang(ev.match)
                if lang and not installing[lang] and vim.tbl_contains(ts.get_available(), lang) then
                    installing[lang] = true
                    ts.install({ lang })
                end
            end,
        })
    end,
}
