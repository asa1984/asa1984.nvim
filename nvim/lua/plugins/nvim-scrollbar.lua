-- Scrollbar
return {
    name = "nvim-scrollbar",
    dir = "@nvim_scrollbar@",
    event = "BufReadPost",
    dependencies = { name = "nvim-hlslens", dir = "@nvim_hlslens@" },
    config = function()
        local colors = require("tokyonight.colors").setup()
        require("scrollbar").setup({
            -- Keyed tables add to the defaults (`terminal` buffers, `noice`,
            -- `TelescopePrompt`, ... filetypes) instead of replacing them.
            exclude = {
                buftypes = { nofile = true, prompt = true },
                filetypes = { ["neo-tree"] = true, notify = true },
            },
            marks = {
                Search = { highlight = { fg = colors.orange } },
                Error = { highlight = { fg = colors.error } },
                Warn = { highlight = { fg = colors.warning } },
                Info = { highlight = { fg = colors.info } },
                Hint = { highlight = { fg = colors.hint } },
                Misc = { highlight = { fg = colors.purple } },
            },
            scrollbar = {
                hide_if_all_visible = true,
                thumb = { highlight = { bg = colors.bg_highlight } },
            },
        })

        -- Search lens. The scrollbar reads the native search for its marks, so
        -- hlslens only shows the match count next to each match.
        require("hlslens").setup({
            calm_down = true,
        })
    end,
}
