------------------------------------------------------------------------
-- 1. Grundeinstellungen
------------------------------------------------------------------------
vim.g.mapleader = ' '

local o = vim.o
o.number = true          -- Zeilennummern
o.relativenumber = true
o.signcolumn = 'yes'     -- Spalte für Diagnosen/Git-Zeichen immer anzeigen (kein Springen)
o.ignorecase = true      -- Suche ohne Groß-/Kleinschreibung ...
o.smartcase = true       -- ... außer man tippt einen Großbuchstaben
o.expandtab = true       -- Leerzeichen statt Tabs im Text
o.shiftwidth = 4
o.tabstop = 4
o.undofile = true        -- Undo-Verlauf bleibt nach dem Schließen erhalten
o.splitright = true
o.splitbelow = true
o.showtabline = 0        -- Tab-Leiste nie anzeigen (und es ist keine Bufferline installiert)
o.cursorline = true

-- <leader>cd öffnet den netrw-Explorer im Ordner der aktuellen Datei
vim.keymap.set('n', '<leader>cd', '<cmd>Ex<CR>', { desc = 'Netrw-Explorer öffnen' })

-- Compile und exekutiere einen c file automatisch mit gcc
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'c',
  callback = function()
    vim.keymap.set('n', '<leader>r', function()
      vim.cmd('write')
      local src = vim.fn.shellescape(vim.fn.expand('%:p'))
      local bin = vim.fn.shellescape(vim.fn.expand('%:p:r'))
      vim.cmd('split')
      vim.cmd('terminal gcc -Wall -Wextra -g ' .. src .. ' -o ' .. bin .. ' && ' .. bin)
      vim.cmd('startinsert')  -- direkt tippen können
    end, { buffer = true, desc = 'C kompilieren & ausführen' })
  end,
})
------------------------------------------------------------------------
-- 2. Plugins (vim.pack)
------------------------------------------------------------------------
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local d = ev.data
    if d.spec.name == 'nvim-treesitter' and d.kind ~= 'delete' then
      if not d.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  'https://github.com/ellisonleao/gruvbox.nvim',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
  'https://github.com/ibhagwan/fzf-lua',
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/neovim/nvim-lspconfig',
})
------------------------------------------------------------------------
-- 3. Farben: Gruvbox
------------------------------------------------------------------------
require('gruvbox').setup({
  contrast = '',           -- '' (normal) | 'hard' | 'soft'
  transparent_mode = true,
})
vim.o.background = 'dark'  -- 'light' für den hellen Gruvbox
vim.cmd.colorscheme('gruvbox')  -- setup() muss vorher aufgerufen werden

------------------------------------------------------------------------
-- 4. Sprachen + Syntax-Highlighting: Treesitter
------------------------------------------------------------------------
-- Zentrale Liste: Treesitter-Parser = Language Server (false = es gibt keinen).
-- Neue Sprache hier eintragen, dann bekommt sie Highlighting UND Completion.
local languages = {
  c      = 'clangd',
  lua    = 'lua_ls',
  vim    = 'vimls',
  vimdoc = false,          -- Hilfedateien: nur Buffer-/Pfad-Completion
  bash   = 'bashls',
  python = 'pyright',
--  toml   = 'taplo',
  rust   = 'rust_analyzer',
--  qmljs  = 'qmlls',
}

-- Parser installieren (läuft asynchron; bereits installierte werden übersprungen).
require('nvim-treesitter').install(vim.tbl_keys(languages))

-- Highlighting pro Dateityp starten (nvim-treesitter 'main' macht das nicht selbst).
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(ev.buf, lang)
    end
  end,
})

------------------------------------------------------------------------
-- 5. Autocompletion: blink.cmp + Language Server
------------------------------------------------------------------------
require('blink.cmp').setup({
  keymap = {
    preset = 'enter',
    ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
    ['<CR>'] = { 'fallback' },  -- Tab übernimmt, Enter ist nur Zeilenumbruch
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },
})

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(),
})

-- vim.lsp.config('qmlls', {
 -- cmd = { 'qmlls6', '-E' },
-- })

vim.lsp.config('lua_ls', {
  settings = { Lua = {
    runtime = { version = 'LuaJIT' },
    workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
  } },
})

-- Alle Server aus der Liste oben aktivieren
for _, server in pairs(languages) do
  if server then vim.lsp.enable(server) end
end

------------------------------------------------------------------------
-- 6. Fuzzyfinder: fzf-lua
------------------------------------------------------------------------
local fzf = require('fzf-lua')
fzf.setup({})

vim.keymap.set('n', '<leader>f', fzf.files,     { desc = 'Dateien suchen' })
vim.keymap.set('n', '<leader>g', fzf.live_grep, { desc = 'Text im Projekt suchen' })
vim.keymap.set('n', '<leader>b', fzf.buffers,   { desc = 'Offene Buffer' })
vim.keymap.set('n', '<leader>o', fzf.oldfiles,  { desc = 'Zuletzt geöffnete Dateien' })
vim.keymap.set('n', '<leader>h', fzf.helptags,  { desc = 'Hilfe durchsuchen' })

------------------------------------------------------------------------
-- 7. Statusleiste: lualine
------------------------------------------------------------------------
require('lualine').setup({
  options = {
    theme = 'gruvbox',
    icons_enabled = true,
    component_separators = '|',
    section_separators = '',
  },
})
