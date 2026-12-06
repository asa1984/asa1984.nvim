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
        keys = {
            { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Review uncommitted changes" },
            { "<leader>gD", codediff_branch, desc = "Review branch changes" },
            { "<leader>gh", "<cmd>CodeDiff history %<cr>", desc = "History of current file" },
            { "<leader>gh", ":CodeDiff history<cr>", mode = "x", desc = "History of selected lines" },
            { "<leader>gH", "<cmd>CodeDiff history<cr>", desc = "Repository history" },
        },
    },

    -- GitHub pull requests and issues: review comments, approval and replies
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
        keys = {
            { "<leader>go", "<cmd>Octo<cr>", desc = "GitHub actions (Octo)" },
            { "<leader>gp", "<cmd>Octo pr list<cr>", desc = "List pull requests" },
            { "<leader>gr", "<cmd>Octo review<cr>", desc = "Review pull request of current branch" },
            { "<leader>gi", "<cmd>Octo issue list<cr>", desc = "List issues" },
        },
    },
}
