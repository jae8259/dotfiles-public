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

      -- sqlite.lua pastes any string shaped like `name(...)` into the SQL as a raw
      -- function call instead of binding it. bookmarks.nvim stores the marked
      -- line's text, so marking a line such as `my_func(void)` fails with
      -- "no such column". Store such strings with one trailing space, and take
      -- that space off again where the text is compared against the file.
      local call_like = "^[%S]+%(.*%)$"
      local function guard(node)
        for _, field in ipairs({ "name", "description", "content" }) do
          local v = node[field]
          if type(v) == "string" and v:match(call_like) then
            node[field] = v .. " "
          end
        end
        return node
      end

      local repo = require("bookmarks.domain.repo")
      for _, fn in ipairs({ "insert_node", "update_node", "insert_node_at_position" }) do
        local orig = repo[fn]
        repo[fn] = function(node, ...)
          return orig(guard(node), ...)
        end
      end

      local calibrate = require("bookmarks.calibrate.bookmark")
      local orig_calibrate = calibrate.calibrate
      calibrate.calibrate = function(node)
        local c = node.content
        if type(c) == "string" and c:sub(-1) == " " and c:sub(1, -2):match(call_like) then
          node.content = c:sub(1, -2)
        end
        return orig_calibrate(node)
      end
    end,
  },
}
