-- =============================================================================
-- Neovim config (dotfiles/nvim/.config/nvim/init.lua)
-- Pensada para NixOS: plugins via lazy.nvim, LSPs/formatadores via packages.nix
-- (sem Mason, para funcionar limpo e reproduzível no NixOS e no CachyOS).
-- =============================================================================

-- Leader = Espaço
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Opções básicas
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus" -- usa wl-clipboard no Wayland
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.cursorline = true
opt.scrolloff = 8
opt.termguicolors = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.winborder = "rounded"
opt.completeopt = { "menu", "menuone", "noselect" }

-- Atalhos gerais
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpar destaque de busca" })
map("n", "<C-h>", "<C-w>h", { desc = "Janela esquerda" })
map("n", "<C-j>", "<C-w>j", { desc = "Janela abaixo" })
map("n", "<C-k>", "<C-w>k", { desc = "Janela acima" })
map("n", "<C-l>", "<C-w>l", { desc = "Janela direita" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Salvar arquivo" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Fechar janela" })

-- Bootstrap do lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Erro ao clonar lazy.nvim:\n" .. out, "ErrorMsg" } }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

-- Plugins
require("lazy").setup({
  -- Tema Catppuccin Mocha (combina com Kitty/Bash)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
        integrations = {
          gitsigns = true,
          neotree = true,
          telescope = { enabled = true },
          which_key = true,
          treesitter = true,
        },
      })
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- Barra de status
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "catppuccin-nvim",
        globalstatus = true,
      },
    },
  },

  -- Explorador de arquivos (<leader>e)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle<CR>", desc = "Abrir/fechar árvore de arquivos" },
    },
    opts = {
      filesystem = {
        filtered_items = { hide_dotfiles = false },
        follow_current_file = { enabled = true },
      },
    },
  },

  -- Busca fuzzy de arquivos e texto
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Buscar arquivos" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Buscar texto (grep)" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Buscar buffers abertos" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Buscar ajuda" },
    },
  },

  -- Syntax highlighting & indentação inteligente (Tree-sitter)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
      local ok, ts = pcall(require, "nvim-treesitter.configs")
      if not ok then return end
      ts.setup({
        ensure_installed = {
          "nix", "lua", "python", "bash",
          "json", "toml", "yaml", "markdown", "vim", "vimdoc",
        },
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- Autocomplete moderno e rápido (backend Lua — sem problemas no NixOS)
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = { border = "rounded" },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      fuzzy = { implementation = "lua" },
    },
  },

  -- Formatação automática ao salvar (nixfmt, stylua, ruff)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    keys = {
      {
        "<leader>fm",
        function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
        desc = "Formatar arquivo",
      },
    },
    opts = {
      formatters_by_ft = {
        nix = { "nixfmt" },
        lua = { "stylua" },
        python = { "ruff_format" },
      },
      format_on_save = {
        timeout_ms = 1000,
        lsp_format = "fallback",
      },
    },
  },

  -- Sinais do Git na lateral
  { "lewis6991/gitsigns.nvim", opts = {} },

  -- Popup mostrando todos os atalhos ao apertar Espaço
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- Fecha (), {}, [], "" automaticamente
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

  -- Comentar linhas com gcc / gc
  { "numToStr/Comment.nvim", opts = {} },
}, {
  checker = { enabled = false },
  ui = { border = "rounded" },
})

-- =============================================================================
-- LSP nativo do Neovim 0.11+/0.13 (sem Mason / sem warnings)
-- =============================================================================
local capabilities = nil
local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink then
  capabilities = blink.get_lsp_capabilities()
end

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Nix: autocomplete real de opções do NixOS + nixpkgs + formatação via nixfmt
vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = {
        expr = "import <nixpkgs> { }",
      },
      formatting = {
        command = { "nixfmt" },
      },
      options = {
        nixos = {
          expr = '(builtins.getFlake "/etc/nixos").nixosConfigurations.nixos.options',
        },
      },
    },
  },
})

-- Lua
vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".stylua.toml", ".git" },
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
    },
  },
})

-- Python
vim.lsp.config("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
})

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".git" },
})

-- Bash
vim.lsp.config("bashls", {
  cmd = { "bash-language-server", "start" },
  filetypes = { "sh", "bash" },
  root_markers = { ".git" },
})

-- Ativa somente os LSPs cujos binários estão instalados no sistema
local lsps = {
  { name = "nixd", bin = "nixd" },
  { name = "lua_ls", bin = "lua-language-server" },
  { name = "pyright", bin = "pyright-langserver" },
  { name = "ruff", bin = "ruff" },
  { name = "bashls", bin = "bash-language-server" },
}
for _, lsp in ipairs(lsps) do
  if vim.fn.executable(lsp.bin) == 1 then
    vim.lsp.enable(lsp.name)
  end
end

-- Atalhos de LSP (ativados quando um LSP conecta no buffer)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local opts = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Ir para definição" }))
    map("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "Listar referências" }))
    map("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Documentação (hover)" }))
    map("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Renomear símbolo" }))
    map("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Ação de código" }))
    map("n", "<leader>d", vim.diagnostic.open_float, vim.tbl_extend("force", opts, { desc = "Mostrar erro/diagnóstico" }))
    map("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, vim.tbl_extend("force", opts, { desc = "Erro anterior" }))
    map("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, vim.tbl_extend("force", opts, { desc = "Próximo erro" }))
  end,
})

-- Diagnósticos bonitos
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  severity_sort = true,
  float = { border = "rounded" },
})
