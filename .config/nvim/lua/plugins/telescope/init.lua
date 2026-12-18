return {
  "nvim-telescope/telescope.nvim",
  branch = "master",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-file-browser.nvim",
    "nvim-telescope/telescope-ui-select.nvim",
    "LinArcX/telescope-env.nvim",
  },
  keys = function()
    local search_root = require("plugins/telescope/search_root")

    local function live_grep()
      require("plugins/telescope/custom_rg")({ cwd = search_root() })
    end

    local function find_files()
      require("telescope.builtin").find_files({ cwd = search_root() })
    end

    return {
      -- pickers
      { "<leader>tep", "<cmd>Telescope<CR>", desc = "Open Telescope" },
      -- env
      { "<leader>tee", "<cmd>Telescope env<CR>", desc = "Telescope env vars" },
      -- file and buffer stuff
      { "<leader>ff", find_files, desc = "Find files" },
      {
        "<leader>gff",
        function()
          require("telescope.builtin").find_files({ cwd = search_root(), no_ignore = true })
        end,
        desc = "Find all files",
      },
      { "<leader>fg", live_grep, desc = "Live grep" },
      { "<leader>fb", "<cmd>Telescope buffers sort_mru=true<CR>", desc = "Find buffers" },
      { "<leader>fr", "<cmd>Telescope resume<CR>", desc = "Resume last picker" },
      -- pipe selection into live_grep
      {
        "<leader>fg",
        function()
          -- yank visual selection into "z
          vim.cmd('normal! "zy')

          local text = vim.fn.getreg("z")
          if text == nil or text == "" then
            return
          end

          require("plugins/telescope/custom_rg")({ cwd = search_root(), default_text = text })
        end,
        mode = "v",
        desc = "Grep selected text",
      },
      -- lsp stuff
      {
        "<leader>ci",
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0 })
          for _, client in ipairs(clients) do
            if client:supports_method("callHierarchy/incomingCalls") then
              require("telescope.builtin").lsp_incoming_calls()
              return
            end
          end
          vim.notify("No LSP client supports call hierarchy", vim.log.levels.WARN)
        end,
        desc = "LSP incoming calls",
      },
      {
        "<leader>co",
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0 })
          for _, client in ipairs(clients) do
            if client:supports_method("callHierarchy/outgoingCalls") then
              require("telescope.builtin").lsp_outgoing_calls()
              return
            end
          end
          vim.notify("No LSP client supports call hierarchy", vim.log.levels.WARN)
        end,
        desc = "LSP outgoing calls",
      },
      { "<leader>cr", "<cmd>Telescope lsp_references<CR>", desc = "LSP references" },
      -- Workspace symbols.
      {
        "<leader>wa",
        function()
          require("telescope.builtin").lsp_dynamic_workspace_symbols()
        end,
        desc = "LSP workspace symbols",
      },
      {
        "<leader>wm",
        function()
          require("telescope.builtin").lsp_dynamic_workspace_symbols({
            symbols = { "method", "function", "constructor" },
          })
        end,
        desc = "LSP workspace symbols (functions)",
      },
      {
        "<leader>wc",
        function()
          require("telescope.builtin").lsp_dynamic_workspace_symbols({
            symbols = { "class", "interface", "struct" },
          })
        end,
        desc = "LSP workspace symbols (classes and types)",
      },
      {
        "<leader>wv",
        function()
          require("telescope.builtin").lsp_dynamic_workspace_symbols({
            symbols = { "variable", "constant", "property", "field" },
          })
        end,
        desc = "LSP workspace symbols (variables)",
      },
      -- Document symbols.
      {
        "<leader>ds",
        function()
          require("telescope.builtin").lsp_document_symbols()
        end,
        desc = "LSP document symbols",
      },
    }
  end,
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")
    local custom_actions = require("plugins/telescope/custom_actions")

    telescope.setup({
      defaults = {
        path_display = { "smart" },
        file_ignore_patterns = {
          "node_modules",
        },
        mappings = {
          i = {
            ["<C-e>"] = custom_actions.yank_all_entries,
            ["<C-l>"] = custom_actions.yank_preview_lines,
          },
        },
      },
      pickers = {
        -- Telescope appends flags to these tables, so build a new one per call.
        -- `--hidden` alone would also list and search everything under `.git/`.
        find_files = {
          hidden = true,
          find_command = function()
            return { "rg", "--files", "--color=never", "--glob=!.git" }
          end,
        },
        live_grep = {
          additional_args = function()
            return { "--hidden", "--glob=!.git" }
          end,
        },
        buffers = {
          mappings = {
            i = {
              ["<C-d>"] = actions.delete_buffer + actions.move_to_top,
            },
          },
        },
      },
    })

    telescope.load_extension("env")
    telescope.load_extension("harpoon")
    telescope.load_extension("ui-select")
  end,
}
