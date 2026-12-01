---@module "lazy"
---@type LazySpec
return {
  'esmuellert/codediff.nvim',
  cmd = 'CodeDiff',
  opts = {
    explorer = {
      auto_open_on_cursor = true,
      focus_on_select = true,
      line_stats = {
        enabled = true, -- Fetch and show Git line statistics
        count_untracked = true, -- Count untracked file lines as insertions
        max_untracked_bytes = 1024 * 1024, -- Skip larger untracked files
      },
    },
  },
}
