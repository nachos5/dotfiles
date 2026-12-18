return {
  "nvim-lualine/lualine.nvim",
  config = function()
    local function scstatus()
      if vim.bo.filetype == "supercollider" then
        local stat = vim.fn["scnvim#statusline#server_status"]()
        stat = stat:gsub("%%", "♪")
        return stat
      else
        return ""
      end
    end

    require("lualine").setup({
      sections = {
        lualine_b = { "branch", "diff", "diagnostics", "FugitiveHead" },
        lualine_c = { "filename", scstatus },
      },
      extensions = { "nvim-tree", "toggleterm" },
    })
  end,
}
