-- Bootstrap lazy.nvim.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

local config = {
  lockfile = "~/github/dotfiles/lazy-lock.json",
  dev = {
    path = "~/github",
    patterns = {},
    fallback = false,
  },
}

require("lazy").setup({
  -- core
  "nvim-lua/plenary.nvim",
  require("plugins/nvim-treesitter"),
  require("plugins/lualine"),
  { "willothy/wezterm.nvim", config = true },

  -- theme
  "gruvbox-community/gruvbox",
  require("plugins/tokyonight"),

  -- env, project management etc.
  require("plugins/neoscopes/neoscopes"),

  -- various / utils / uncategorized
  require("plugins/tabout"),

  require("plugins/live_command"),
  require("plugins/help_vsplit"),
  require("plugins/mini"),
  {
    -- Handle large files.
    "LunarVim/bigfile.nvim",
  },
  require("plugins/orphans"),
  require("plugins/translate"),

  -- refactoring
  require("plugins/refactoring"),
  require("plugins/replacer"),

  -- navigation
  require("plugins/nvim-tree"),
  require("plugins/oil"),
  "christoomey/vim-tmux-navigator",
  require("plugins/harpoon"),

  -- terminal
  require("plugins/toggleterm"),
  require("plugins/term_edit"),

  -- telescope
  require("plugins/telescope"),

  -- tests/debug
  require("plugins/nvim-dap"),

  -- Local worktree picker and Diffview review integration.
  vim.fn.isdirectory(vim.fn.expand("~/.local/share/work/plugin")) == 1
      and {
        dir = vim.fn.expand("~/.local/share/work"),
        name = "local-work",
        lazy = false,
        keys = { { "<leader>vm", "<cmd>WorkToggle<cr>", desc = "Toggle Work review" } },
      }
    or {},

  -- git
  require("plugins/vim-fugitive"),
  require("plugins/gitsigns"),
  require("plugins/diffview"),

  -- snippets
  require("plugins/luasnip"),

  -- lsp
  require("plugins/lsp"),
  require("plugins/cmp"),
  require("plugins/fidget"),
  require("plugins/trouble"),
  {
    "folke/neodev.nvim",
  },
  require("plugins/null-ls/init"),
  -- lsp addons
  "simrat39/rust-tools.nvim",
  "lvimuser/lsp-inlayhints.nvim",

  -- supercollider
  require("plugins/scnvim"),

  -- python
  {
    "Vimjas/vim-python-pep8-indent",
    ft = "python",
  },

  -- database
  require("plugins/vim-dadbod"),

  -- random / various / third party
  -- require("plugins/godot"),
}, config)
