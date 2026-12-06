local M = {}

-- Refer to AstroNvim
local icons = {
    ActiveLSP = "",
    ActiveTS = "",
    ArrowLeft = "",
    ArrowRight = "",
    Bookmarks = "",
    BufferClose = "󰅖",
    DapBreakpoint = "",
    DapBreakpointCondition = "",
    DapBreakpointRejected = "",
    DapLogPoint = ".>",
    DapStopped = "󰁕",
    Debugger = "",
    DefaultFile = "󰈙",
    Diagnostic = "󰒡",
    DiagnosticError = "",
    DiagnosticHint = "󰌵",
    DiagnosticInfo = "󰋼",
    DiagnosticWarn = "",
    Ellipsis = "…",
    FileNew = "",
    FileModified = "",
    FileReadOnly = "",
    FoldClosed = "",
    FoldOpened = "",
    FoldSeparator = " ",
    FolderClosed = "",
    FolderEmpty = "",
    FolderOpen = "",
    Git = "󰊢",
    GitAdd = "",
    GitBranch = "",
    GitChange = "",
    GitConflict = "",
    GitDelete = "",
    GitIgnored = "◌",
    GitRenamed = "➜",
    GitSign = "▎",
    GitStaged = "✓",
    GitUnstaged = "✗",
    GitUntracked = "★",
    History = "",
    LSPLoaded = "",
    LSPLoading1 = "",
    LSPLoading2 = "󰀚",
    LSPLoading3 = "",
    MacroRecording = "",
    Package = "󰏖",
    Paste = "󰅌",
    Refresh = "",
    Search = "",
    SearchText = "󰺯",
    Selected = "❯",
    Session = "󱂬",
    Sort = "󰒺",
    Spellcheck = "󰓆",
    Tab = "󰓩",
    TabClose = "󰅙",
    Terminal = "",
    Window = "",
    WordFile = "󰈭",

    Lazy = "󰒲 ",
}

--- @param icon_name string
--- @return string
function M.get_icon(icon_name)
    return icons[icon_name] or ""
end

--- Search for a binary in node_modules/.bin/ directories upwards from the start_path.
--- If not found, return the binary name as a fallback.
---@param binary_name string e.g. "biome", "oxc_language_server"
---@param start_path? string (optional) Path to start searching from. Defaults to the directory of the current file.
---@return string binary_path Full path to the binary if found, otherwise the binary name.
function M.find_node_modules_bin(binary_name, start_path)
    local search_path = start_path or vim.fn.expand("%:p:h")

    local results = vim.fs.find("node_modules", {
        upward = true,
        path = search_path,
        type = "directory",
        limit = math.huge,
    })

    for _, node_modules_dir in ipairs(results) do
        local binary_path = node_modules_dir .. "/.bin/" .. binary_name
        if vim.fn.executable(binary_path) == 1 then
            return binary_path
        end
    end

    -- Fallback to the binary name if not found
    return binary_name
end

--- The branch that the current repository merges into, for reviewing all the
--- changes of a branch: `origin/HEAD` (e.g. "origin/main") when the remote
--- has one, otherwise the first of `main` and `master` that exists.
---@return string|nil branch
function M.git_base_branch()
    local function git(args)
        local result = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
        return result.code == 0 and vim.trim(result.stdout) or nil
    end
    local origin_head = git({ "rev-parse", "--abbrev-ref", "origin/HEAD" })
    if origin_head and origin_head ~= "origin/HEAD" then
        return origin_head
    end
    for _, branch in ipairs({ "main", "master" }) do
        if git({ "rev-parse", "--verify", "--quiet", branch }) then
            return branch
        end
    end
end

return M
