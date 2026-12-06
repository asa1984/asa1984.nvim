-- Neovim Lua API and plugin types for lua_ls (successor of neodev.nvim)
return {
    name = "lazydev.nvim",
    dir = "@lazydev_nvim@",
    ft = "lua",
    opts = {
        library = {
            -- Load luvit types when the `vim.uv` word is found
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
    },
}
