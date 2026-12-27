-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  checker = { enabled = true },
  performance = {
    rtp = {
      -- Debian/Ubuntu packages put nvim's bundled treesitter parsers here;
      -- lazy's rtp reset drops it, breaking vimdoc/lua/etc parsers.
      paths = vim.fn.isdirectory("/usr/lib/x86_64-linux-gnu/nvim") == 1
        and { "/usr/lib/x86_64-linux-gnu/nvim" } or {},
    },
  },
})
