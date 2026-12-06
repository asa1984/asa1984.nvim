-- Command palette: a fuzzy-searchable list of actions, so that rarely used
-- actions need no keymap of their own. Open it with `;p`.
local M = {}

local function cmd(command)
    return function()
        vim.cmd(command)
    end
end

-- Runs `fn` with the base branch (e.g. "origin/main"), or warns without one.
local function with_base_branch(fn)
    return function()
        local base = require("utils").git_base_branch()
        if not base then
            vim.notify("No base branch found", vim.log.levels.WARN)
            return
        end
        fn(base)
    end
end

---@class PaletteItem
---@field group string
---@field label string
---@field action fun()
---@field key? string The keymap that does the same, as a reminder

---@type PaletteItem[]
M.items = {
    -- LSP (built-in keymaps, and snacks pickers on grr/gri/grt)
    { group = "LSP", label = "Rename symbol", key = "grn", action = vim.lsp.buf.rename },
    { group = "LSP", label = "Code action", key = "gra", action = vim.lsp.buf.code_action },
    {
        group = "LSP",
        label = "References",
        key = "grr",
        action = function()
            Snacks.picker.lsp_references()
        end,
    },
    {
        group = "LSP",
        label = "Implementations",
        key = "gri",
        action = function()
            Snacks.picker.lsp_implementations()
        end,
    },
    {
        group = "LSP",
        label = "Type definitions",
        key = "grt",
        action = function()
            Snacks.picker.lsp_type_definitions()
        end,
    },
    { group = "LSP", label = "Document symbols", key = "gO", action = vim.lsp.buf.document_symbol },
    { group = "LSP", label = "Diagnostic at cursor", key = "<C-w>d", action = vim.diagnostic.open_float },
    { group = "LSP", label = "Workspace diagnostics", action = cmd("Trouble diagnostics toggle") },
    {
        group = "LSP",
        label = "Toggle inline diagnostics",
        key = "<leader>l",
        action = function()
            require("tiny-inline-diagnostic").toggle()
        end,
    },
    -- `:Noice history` shows nothing here, while noice opens `:messages` in a split
    { group = "LSP", label = "Message history", action = cmd("messages") },

    -- Review (CodeDiff)
    { group = "Review", label = "Uncommitted changes", key = "<leader>gd", action = cmd("CodeDiff") },
    {
        group = "Review",
        label = "Branch changes (since base branch)",
        key = "<leader>gD",
        action = with_base_branch(function(base)
            vim.cmd("CodeDiff " .. base .. "...")
        end),
    },
    { group = "Review", label = "Staged changes", action = cmd("CodeDiff --staged") },
    { group = "Review", label = "History of current file", action = cmd("CodeDiff history %") },
    { group = "Review", label = "Repository history", action = cmd("CodeDiff history") },
    {
        group = "Review",
        label = "Commits of branch",
        action = with_base_branch(function(base)
            vim.cmd("CodeDiff history " .. base .. "..HEAD --reverse")
        end),
    },

    -- Hunks in the current buffer (gitsigns)
    { group = "Hunk", label = "Next hunk", key = "]h", action = cmd("Gitsigns nav_hunk next") },
    { group = "Hunk", label = "Previous hunk", key = "[h", action = cmd("Gitsigns nav_hunk prev") },
    { group = "Hunk", label = "Preview hunk inline", action = cmd("Gitsigns preview_hunk_inline") },
    { group = "Hunk", label = "Stage/unstage hunk", action = cmd("Gitsigns stage_hunk") },
    { group = "Hunk", label = "Reset hunk", action = cmd("Gitsigns reset_hunk") },
    { group = "Hunk", label = "Stage buffer", action = cmd("Gitsigns stage_buffer") },
    { group = "Hunk", label = "Reset buffer", action = cmd("Gitsigns reset_buffer") },
    { group = "Hunk", label = "Hunks of all files to quickfix", action = cmd("Gitsigns setqflist all") },
    { group = "Hunk", label = "Toggle word diff", action = cmd("Gitsigns toggle_word_diff") },
    {
        group = "Hunk",
        label = "Show signs against base branch",
        action = with_base_branch(function(base)
            require("gitsigns").change_base(base, true)
            vim.notify("Gitsigns: diffing against " .. base)
        end),
    },
    {
        group = "Hunk",
        label = "Show signs against index",
        action = function()
            require("gitsigns").reset_base(true)
            vim.notify("Gitsigns: diffing against the index")
        end,
    },

    -- Git
    {
        group = "Git",
        label = "Blame line",
        action = function()
            require("gitsigns").blame_line({ full = true })
        end,
    },
    { group = "Git", label = "Blame buffer", action = cmd("Gitsigns blame") },
    {
        group = "Git",
        label = "Lazygit",
        key = "<leader>gg",
        action = function()
            Snacks.lazygit()
        end,
    },
    {
        group = "Git",
        label = "Open file on GitHub",
        action = function()
            Snacks.gitbrowse.open()
        end,
    },

    -- GitHub (Octo)
    { group = "GitHub", label = "Review pull request of current branch", action = cmd("Octo review") },
    { group = "GitHub", label = "Pull requests", action = cmd("Octo pr list") },
    { group = "GitHub", label = "Issues", action = cmd("Octo issue list") },
    { group = "GitHub", label = "Notifications", action = cmd("Octo notification list") },
    { group = "GitHub", label = "All Octo actions", action = cmd("Octo") },
}

function M.open()
    local width = 0
    for _, item in ipairs(M.items) do
        width = math.max(width, vim.fn.strdisplaywidth(item.group))
    end

    Snacks.picker.pick({
        title = "Command Palette",
        layout = { preset = "vscode" },
        items = vim.tbl_map(function(item)
            return vim.tbl_extend("force", item, { text = item.group .. " " .. item.label })
        end, M.items),
        format = function(item)
            local group = item.group .. string.rep(" ", width - vim.fn.strdisplaywidth(item.group) + 2)
            local ret = {
                { group, "Comment" },
                { item.label },
            }
            if item.key then
                table.insert(ret, { "  " .. item.key, "SnacksPickerKeymapLhs" })
            end
            return ret
        end,
        confirm = function(picker, item)
            picker:close()
            if item then
                -- Run after the picker window has closed, in the original window
                vim.schedule(item.action)
            end
        end,
    })
end

return M
