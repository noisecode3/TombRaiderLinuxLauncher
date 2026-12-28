-- Disable netrw and unused providers early
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_perl_provider = 0

-- Bootstrap vim-plug on a fresh data directory
local plug_file = vim.fn.stdpath('data') .. '/site/autoload/plug.vim'
if vim.fn.filereadable(plug_file) == 0 then
  vim.fn.system({ 'curl', '-fLo', plug_file, '--create-dirs',
    'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim' })
  if vim.v.shell_error ~= 0 then
    error('Could not download vim-plug')
  end
  vim.cmd.source(plug_file) -- autoload does not see the new directory yet
end

local Plug = vim.fn['plug#']
vim.call('plug#begin')
for _, repo in ipairs({
  'nvim-tree/nvim-tree.lua', 'nvim-tree/nvim-web-devicons',
  'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim',
  'jiaoshijie/undotree',
  'tjdevries/colorbuddy.nvim', 'svrana/neosolarized.nvim',
  'neovim/nvim-lspconfig',
  'williamboman/mason.nvim', 'williamboman/mason-lspconfig.nvim',
  'mfussenegger/nvim-dap', 'mfussenegger/nvim-dap-python',
  'nvim-neotest/nvim-nio', 'rcarriga/nvim-dap-ui',
  'mfussenegger/nvim-lint',
  'nvim-telescope/telescope.nvim', 'folke/trouble.nvim',
  'Vimjas/vim-python-pep8-indent',
  'jackMort/ChatGPT.nvim',
  'hrsh7th/nvim-cmp', 'hrsh7th/cmp-nvim-lsp', 'hrsh7th/cmp-buffer',
  'hrsh7th/cmp-path', 'L3MON4D3/LuaSnip', 'saadparwaiz1/cmp_luasnip',
}) do
  Plug(repo)
end
vim.call('plug#end')

-- Install missing plugins and keep going, no restart needed
local function missing_plugins()
  local names = {}
  for name, plugin in pairs(vim.g.plugs) do
    if vim.fn.isdirectory(plugin.dir) == 0 then table.insert(names, name) end
  end
  return names
end

if #missing_plugins() > 0 then
  vim.cmd('PlugInstall --sync')
  vim.call('plug#end') -- add the new directories to runtimepath
  local failed = missing_plugins()
  if #failed > 0 then
    vim.notify('Failed to install: ' .. table.concat(failed, ', '), vim.log.levels.ERROR)
  end
end

-- Options
vim.o.title = true
vim.o.scrolloff = 10
vim.o.history = 10000
vim.o.undofile = true -- stored under stdpath('state') by default
vim.o.clipboard = 'unnamedplus'
vim.o.showcmd = false
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = -1 -- follow shiftwidth
vim.o.termguicolors = true
vim.o.completeopt = 'menu,menuone,noselect'
vim.opt.sessionoptions:append({ 'slash', 'tabpages', 'globals' })

-- Theme
require('neosolarized').setup({ comment_italics = true, background_set = true })
vim.cmd.colorscheme('neosolarized')

-- File tree and undo tree
require('nvim-tree').setup({
  sort = { sorter = 'case_sensitive' },
  view = { width = 30 },
  renderer = { group_empty = true },
  filters = { dotfiles = true },
})

local undotree = require('undotree')
undotree.setup({ float_diff = true, window = { winblend = 30 } })

-- Completion
local cmp = require('cmp')
cmp.setup({
  snippet = {
    expand = function(args) require('luasnip').lsp_expand(args.body) end,
  },
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-d>'] = cmp.mapping.scroll_docs(4),
    ['<C-u>'] = cmp.mapping.scroll_docs(-4),
    ['<CR>'] = cmp.mapping.confirm({ select = true }),
  }),
  sources = cmp.config.sources(
    { { name = 'nvim_lsp' }, { name = 'luasnip' } },
    { { name = 'buffer' }, { name = 'path' } }
  ),
})

-- LSP
require('mason').setup()
require('mason-lspconfig').setup()

vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})
vim.lsp.config('clangd', { cmd = { 'clangd', '--clang-tidy' } })

for server, binary in pairs({ clangd = 'clangd', csharp_ls = 'csharp-ls' }) do
  if vim.fn.executable(binary) == 1 then
    vim.lsp.enable(server)
  end
end

vim.diagnostic.config({ virtual_text = true, update_in_insert = false })

-- Linting: only run linters that are actually installed
local lint = require('lint')
lint.linters_by_ft = {
  sh = { 'shellcheck' },
  python = { 'pylint', 'bandit', 'ruff', 'pydocstyle', 'mypy', 'flake8' },
  cmake = { 'cmakelint' },
  cpp = { 'cppcheck', 'cpplint', 'flawfinder' },
}

local function available(name)
  local linter = lint.linters[name]
  if type(linter) == 'function' then linter = linter() end
  local cmd = linter and linter.cmd
  if type(cmd) == 'function' then cmd = cmd() end
  return cmd ~= nil and vim.fn.executable(cmd) == 1
end

vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
  callback = function()
    local names = lint.linters_by_ft[vim.bo.filetype] or {}
    lint.try_lint(vim.tbl_filter(available, names))
  end,
})

-- Debugging
local dap = require('dap')
local dapui = require('dapui')
require('dap-python').setup('python3')

dap.adapters.gdb = {
  type = 'executable',
  command = 'gdb',
  args = { '-i', 'dap' },
}

dap.configurations.cpp = {
  {
    name = 'Launch executable (GDB)',
    type = 'gdb',
    request = 'launch',
    program = function()
      return vim.fn.input('Executable: ', vim.fn.getcwd() .. '/', 'file')
    end,
    cwd = '${workspaceFolder}',
  },
}
dap.configurations.c = dap.configurations.cpp

dapui.setup({
  layouts = {
    { elements = { 'scopes', 'breakpoints', 'stacks', 'watches' },
      size = 10, position = 'bottom' },
    { elements = { 'repl', 'console' }, size = 40, position = 'right' },
  },
})

-- ChatGPT, only when a key is set
if vim.env.OPENAI_API_KEY then
  require('chatgpt').setup({})
end

-- Keymaps
local function map(lhs, rhs)
  vim.keymap.set('n', lhs, rhs, { silent = true })
end

map('<F2>', '<cmd>NvimTreeToggle<CR>')
map('<F3>', '<cmd>NvimTreeFocus<CR>')
map('<F5>', '<cmd>nohlsearch<CR>')
map('<F6>', '<C-]>')
map('<F11>', '<cmd>write<CR>')
map('<F12>', function()
  vim.bo.shiftwidth = vim.bo.shiftwidth == 2 and 4 or 2
  print('Shiftwidth set to ' .. vim.bo.shiftwidth)
end)
map('<leader>u', undotree.toggle)
map('W', '<cmd>write<CR>')
map('å', dap.toggle_breakpoint)
map('ä', dap.step_into)
map('ö', dap.step_over)
map('æ', dap.continue)
map('ø', dapui.toggle)

-- Project settings, sourced after init.lua
local root = vim.fn.getcwd()

vim.keymap.set('n', '<F8>', '<cmd>terminal just build-linux<CR>')
vim.keymap.set('n', '<F9>', '<cmd>wall | !mkdir -p build<CR>')
vim.keymap.set('n', '<F10>', '<cmd>wall | !./build.sh<CR>')

local dap = require('dap')
dap.configurations.cpp = {
  {
    name = 'TombRaiderLinuxLauncher (GDB)',
    type = 'gdb',
    request = 'launch',
    program = root .. '/TombRaiderLinuxLauncher', -- adjust to your build output
    cwd = root,
  },
}
dap.configurations.c = dap.configurations.cpp
