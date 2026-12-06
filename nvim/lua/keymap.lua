vim.keymap.set("v", "p", "P")

-- Save file
vim.keymap.set("n", "<C-s>", "<Cmd>w<CR>")
vim.keymap.set("i", "<C-s>", "<Cmd>w<CR>")

-- Better move: by display lines, but by real lines with a count (e.g. `5j`),
-- so relative line numbers stay usable
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })

-- Remove highlight
vim.keymap.set("n", "<Leader><Space><Space>", "<Cmd>nohlsearch<CR>")

-- Diagnostics: jump and show the message in a float (also `]d`/`[d`, `<C-w>d`)
local function jump_diagnostic(count)
    return function()
        vim.diagnostic.jump({
            count = count,
            on_jump = function(diagnostic, bufnr)
                if diagnostic then
                    vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
                end
            end,
        })
    end
end
vim.keymap.set("n", ";e", jump_diagnostic(1), { desc = "Jump to next diagnostic" })
vim.keymap.set("n", ";E", jump_diagnostic(-1), { desc = "Jump to previous diagnostic" })

-- -- Terminal
vim.keymap.set("t", "<ESC>", "<C-\\><C-n>") -- Escape from terminal by ESC

-- Buffer
vim.keymap.set("n", "<Tab>", "<cmd>bnext<cr>")
vim.keymap.set("n", "<S-Tab>", "<cmd>bprevious<cr>")
vim.keymap.set("n", "<leader>bh", vim.cmd.split)
vim.keymap.set("n", "<leader>bv", vim.cmd.vsplit)
