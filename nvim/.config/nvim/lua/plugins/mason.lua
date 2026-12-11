-- Keep Mason from provisioning tools this setup does not use or gets elsewhere.
-- tree-sitter-cli: provided by conda (`tree-sitter` on PATH), so LazyVim skips Mason.
local excluded = { ["tree-sitter-cli"] = true }

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(name)
        return not excluded[name]
      end, opts.ensure_installed or {})
    end,
  },
}
