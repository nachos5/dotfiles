-- Directory that file pickers and grep search from.
--
-- Use the current buffer's git root when it differs from the git root of the
-- working directory, so a buffer in another worktree searches that worktree.
-- Otherwise keep the working directory, which may be a subdirectory of the repo.
-- `vim.fs.root` also finds worktrees, where `.git` is a file.
local function search_root()
  local cwd = vim.uv.cwd()
  local buffer_root = vim.fs.root(0, ".git")
  if not buffer_root or buffer_root == vim.fs.root(cwd, ".git") then
    return cwd
  end
  return buffer_root
end

return search_root
