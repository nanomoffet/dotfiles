return {
  "dawsers/file-history.nvim",
  cmd = { "FileHistoryBackup", "FileHistoryHistory", "FileHistoryFiles", "FileHistoryQuery" },
  keys = {
    { "<leader>Bb", "<cmd>FileHistoryBackup<cr>", desc = "named backup for file" },
    { "<leader>Bh", "<cmd>FileHistoryHistory<cr>", desc = "local history of file" },
    { "<leader>Bf", "<cmd>FileHistoryFiles<cr>", desc = "local history files in repo" },
    { "<leader>Bq", "<cmd>FileHistoryQuery<cr>", desc = "local history query" },
  },
  config = function()
    require("file_history").setup({
      backup_dir = "~/.file-history-git",
      git_cmd = "git",
      hostname = nil,
    })
  end,
}
