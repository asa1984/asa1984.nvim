local utils = require("utils")

-- Highlight git changes, and review them hunk by hunk
return {
    {
        name = "gitsigns.nvim",
        dir = "@gitsigns_nvim@",
        event = { "BufRead", "BufNewFile" },
        opts = {
            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")
                local function map(mode, lhs, rhs, desc)
                    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
                end

                -- Navigation
                map("n", "]h", function()
                    gitsigns.nav_hunk("next")
                end, "Next hunk")
                map("n", "[h", function()
                    gitsigns.nav_hunk("prev")
                end, "Previous hunk")
                map("n", "]H", function()
                    gitsigns.nav_hunk("last")
                end, "Last hunk")
                map("n", "[H", function()
                    gitsigns.nav_hunk("first")
                end, "First hunk")

                -- Hunk actions
                map("n", "<leader>hp", gitsigns.preview_hunk_inline, "Preview hunk inline")
                map("n", "<leader>hP", gitsigns.preview_hunk, "Preview hunk in float")
                map("n", "<leader>hs", gitsigns.stage_hunk, "Stage/unstage hunk")
                map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
                map("x", "<leader>hs", function()
                    gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Stage/unstage selected lines")
                map("x", "<leader>hr", function()
                    gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Reset selected lines")
                map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
                map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
                map("n", "<leader>hb", function()
                    gitsigns.blame_line({ full = true })
                end, "Blame line")
                map("n", "<leader>hB", gitsigns.blame, "Blame buffer")
                map("n", "<leader>hq", function()
                    gitsigns.setqflist("all")
                end, "Hunks of all files to quickfix")
                map("n", "<leader>hw", gitsigns.toggle_word_diff, "Toggle word diff")

                -- Compare against the base branch instead of the index, so the
                -- signs show every change of the branch (e.g. all the commits
                -- an agent made), not only the uncommitted ones.
                map("n", "<leader>hm", function()
                    local base = utils.git_base_branch()
                    if not base then
                        vim.notify("No base branch found", vim.log.levels.WARN)
                        return
                    end
                    gitsigns.change_base(base, true)
                    vim.notify("Gitsigns: diffing against " .. base)
                end, "Diff against base branch")
                map("n", "<leader>hM", function()
                    gitsigns.reset_base(true)
                    vim.notify("Gitsigns: diffing against the index")
                end, "Diff against index")

                -- Text object
                map({ "o", "x" }, "ih", gitsigns.select_hunk, "Hunk")
            end,
        },
    },
}
