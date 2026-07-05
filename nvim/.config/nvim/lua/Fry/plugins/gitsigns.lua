return {
    "lewis6991/gitsigns.nvim",
    config = function ()
        local gitsigns = require("gitsigns")
        gitsigns.setup({
            signs = {
                        add          = { text = '▐' },
                        change       = { text = '▐' },
                        delete       = { text = '▐' },
                        topdelete    = { text = '▐' },
                        changedelete = { text = '▐' },
                        untracked    = { text = '▐' },
                    },
			signcolumn     = true,
			linehl         = false,
			numhl          = false,
            word_diff      = false,
			sign_priority  = 9,
			watch_gitdir   = {
				interval     = 1000,
			},
			attach_to_untracked = false,
		})
	end,
	event = { "BufReadPre", "BufNewFile" },
}
