-- Highlight git changes
return {
    {
        name = "gitsigns.nvim",
        dir = "@gitsigns_nvim@",
        event = { "BufRead", "BufNewFile" },
        opts = {
            -- `setqflist()` would open Trouble with its v2 mode name
            -- ("quickfix"), which Trouble v3 rejects. Use the quickfix window.
            trouble = false,
            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")
                -- Other hunk actions: `:Gitsigns <action>`, or CodeDiff.
                vim.keymap.set("n", "]h", function()
                    gitsigns.nav_hunk("next")
                end, { buffer = bufnr, desc = "Next hunk" })
                vim.keymap.set("n", "[h", function()
                    gitsigns.nav_hunk("prev")
                end, { buffer = bufnr, desc = "Previous hunk" })
            end,
        },
    },
}
