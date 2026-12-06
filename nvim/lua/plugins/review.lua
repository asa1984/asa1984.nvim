local utils = require("utils")

-- Opens CodeDiff against the merge base of the base branch, which shows every
-- change of the current branch: its commits and the uncommitted work on top.
local function codediff_branch()
    local base = utils.git_base_branch()
    if not base then
        vim.notify("No base branch found", vim.log.levels.WARN)
        return
    end
    vim.cmd("CodeDiff " .. base .. "...")
end

return {
    -- VSCode style diff viewer for reviewing changes, e.g. by a coding agent.
    -- It follows the working tree live, so it can stay open while the agent
    -- works.
    {
        name = "codediff.nvim",
        dir = "@codediff_nvim@",
        cmd = "CodeDiff",
        opts = {
            explorer = {
                view_mode = "tree",
                line_stats = { enabled = true },
            },
        },
        -- Inside the view, `g?` lists its keymaps (hunk stage/discard, ...).
        keys = {
            { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Review uncommitted changes" },
            { "<leader>gD", codediff_branch, desc = "Review branch changes" },
        },
    },

    -- GitHub pull requests and issues: review comments, approval and replies.
    -- `:Octo` alone opens a picker of its actions.
    {
        name = "octo.nvim",
        dir = "@octo_nvim@",
        cmd = "Octo",
        dependencies = {
            { name = "plenary.nvim", dir = "@plenary_nvim@" },
            { name = "snacks.nvim", dir = "@snacks_nvim@" },
            { name = "nvim-web-devicons", dir = "@nvim_web_devicons@" },
        },
        opts = {
            picker = "snacks",
            enable_builtin = true,
            default_merge_method = "merge",
        },
    },
}
