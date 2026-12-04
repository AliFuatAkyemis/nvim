-- Installed from upstream by lazy.nvim under the standard data directory
-- (~/.local/share/nvim/lazy), with no checkout in the home directory.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
  ft = { "markdown", "opencode_output" },
  opts = {
    render_modes = { "n", "c" },
    file_types = { "markdown", "opencode_output" },
    latex = {
      enabled = true,
      converter = "latex2text",
    },
    anti_conceal = {
      enabled = false,
    },
  },
  config = function(_, opts)
    require("render-markdown").setup(opts)
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "markdown", "opencode_output" },
      callback = function()
        vim.opt_local.conceallevel = 2
      end,
    })
  end,
}
