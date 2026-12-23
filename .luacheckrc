-- luacheck configuration. Written once by repo-skeleton's sync, where a repo
-- has Lua and no config of its own; the repo's from then on.
--
-- `vim` is Neovim's API table, a global the editor injects and luacheck cannot
-- see: without it a plugin reports every line that touches the editor. Plugins
-- also assign into it (vim.g.*, vim.b.*), hence `globals`, not `read_globals`.
-- An OpenResty repo declares `ngx` here instead.
std = "luajit"
globals = { "vim" }

-- Callbacks spell out the signature Neovim calls them with, used or not.
unused_args = false

-- busted's describe/it/before_each in the plugin's spec files.
-- 431: a describe block may redefine a helper for its own cases.
files["**/tests/**"] = { std = "+busted", ignore = { "431" } }
files["**/spec/**"] = { std = "+busted" }
