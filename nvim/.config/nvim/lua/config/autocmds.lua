-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Open SQLite files (index.db, *.sqlite, ...) in the vim-dadbod-ui drawer (lang.sql extra)
-- instead of as binary. Files with these extensions that aren't SQLite are read as usual.
local function is_sqlite(path)
  local f = io.open(path, "rb")
  if not f then
    return false
  end
  local header = f:read(16)
  f:close()
  return header == "SQLite format 3\0"
end

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("sqlite_dbui", { clear = true }),
  pattern = { "*.db", "*.db3", "*.sqlite", "*.sqlite3" },
  callback = function(ev)
    local buf, path = ev.buf, vim.fn.fnamemodify(ev.file, ":p")

    if not is_sqlite(path) then
      local exists = vim.uv.fs_stat(path) ~= nil
      if exists then
        local undolevels = vim.bo[buf].undolevels
        vim.bo[buf].undolevels = -1
        vim.cmd("silent keepalt read ++edit " .. vim.fn.fnameescape(path))
        vim.cmd("silent 1delete _")
        vim.bo[buf].undolevels = undolevels
        vim.bo[buf].modified = false
      end
      vim.cmd("doautocmd " .. (exists and "BufReadPost " or "BufNewFile ") .. vim.fn.fnameescape(path))
      return
    end

    -- A placeholder instead of the bytes. 'nofile' makes a stray :w fail rather than
    -- overwrite the database with this text.
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "SQLite database: " .. path,
      "",
      "Browse it in the DBUI drawer on the left (? there for help).",
      "<CR> on a table's List/Columns/... runs it; <leader>S runs a query buffer.",
      "<leader>D toggles the drawer.",
    })
    vim.bo[buf].modifiable = false

    -- Register it as a connection: g:dbs is { name = url }, named after the file.
    local dbs = vim.g.dbs or {}
    if vim.islist(dbs) then -- the { { name = ..., url = ... } } form
      local dict = {}
      for _, db in ipairs(dbs) do
        dict[db.name] = db.url
      end
      dbs = dict
    end
    local url = "sqlite:" .. path
    local name = vim.fn.fnamemodify(path, ":t")
    if dbs[name] and dbs[name] ~= url then -- another dir's index.db: prefix the parent dir
      name = vim.fn.fnamemodify(path, ":h:t") .. "_" .. name
    end
    local is_new = dbs[name] ~= url
    dbs[name] = url
    vim.g.dbs = dbs

    vim.schedule(function()
      if is_new and vim.fn.exists("*db_ui#reset_state") == 1 then
        -- DBUI already ran in this session: rebuild it so it sees the new connection.
        vim.fn["db_ui#close"]()
        vim.fn["db_ui#reset_state"]()
      end
      local ok, err = pcall(vim.cmd, "DBUI")
      if not ok then
        return vim.notify("Could not open DBUI (is the lang.sql extra on?): " .. err, vim.log.levels.ERROR)
      end
      -- Cursor is in the drawer: put it on this database and, the first time, expand it and its tables.
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      if vim.fn.search("\\V " .. vim.fn.escape(name, "\\") .. "\\( \\|\\$\\)", "cW") == 0 or not is_new then
        return
      end
      local select = 'execute "normal \\<Plug>(DBUI_SelectLine)"'
      vim.cmd(select)
      if vim.fn.search("Tables (\\d\\+)$", "W") > 0 then
        vim.cmd(select)
      end
    end)
  end,
})
