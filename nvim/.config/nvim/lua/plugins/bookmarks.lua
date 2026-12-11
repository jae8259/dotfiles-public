return {
  {
    "LintaoAmons/bookmarks.nvim",
    -- No tag: the newest tag (v4.0.0) still hard-requires telescope; the snacks
    -- picker backend only exists on main. lazy-lock.json pins the commit.
    dependencies = {
      "kkharji/sqlite.lua",
      "folke/snacks.nvim", -- picker backend
    },
    keys = {
      { "mm", "<cmd>BookmarksMark<cr>", mode = { "n", "v" }, desc = "Bookmark: mark line" },
      { "mo", "<cmd>BookmarksGoto<cr>", mode = { "n", "v" }, desc = "Bookmark: go to" },
      { "ma", "<cmd>BookmarksCommands<cr>", mode = { "n", "v" }, desc = "Bookmark: commands" },
      { "md", "<cmd>BookmarksDesc<cr>", mode = { "n", "v" }, desc = "Bookmark: describe" },
    },
    lazy = false,
    config = function()
      -- setup() must run: it creates the sqlite db.
      require("bookmarks").setup({})
    end,
  },
}
