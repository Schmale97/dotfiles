-- Neovim config. Plugins are managed by lazy.nvim, with versions pinned in
-- lazy-lock.json (commit it). Language servers and formatters are installed
-- by Nix (modules/home/neovim.nix), not by Mason.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Options ---------------------------------------------------------------------
local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.mouse = "a"
o.clipboard = "unnamedplus" -- share the macOS clipboard
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.termguicolors = true
o.winborder = "rounded"

-- Keymaps -----------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })
map("n", "<leader>gg", "<cmd>terminal lazygit<cr>i", { desc = "Lazygit" })

-- Bootstrap lazy.nvim ---------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Plugins -------------------------------------------------------------------------
require("lazy").setup({
  -- Catppuccin Frappé, matching the rest of the setup (modules/home/theme.nix).
  -- auto_integrations themes the other plugins below as well.
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = { flavour = "frappe", auto_integrations = true },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },

  -- Fuzzy finding (also used by xcodebuild.nvim's pickers)
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
      { "<leader>fd", "<cmd>FzfLua diagnostics_document<cr>", desc = "Diagnostics" },
      { "<leader>fs", "<cmd>FzfLua lsp_document_symbols<cr>", desc = "Symbols" },
    },
    opts = {},
  },

  -- Edit the file system like a buffer
  { "stevearc/oil.nvim", lazy = false, opts = {} },

  { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {} },

  -- Syntax highlighting. The `main` branch needs the tree-sitter CLI (from Nix)
  -- and a C compiler (from Xcode's command line tools).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "swift", "kotlin", "java", "dart", -- mobile
        "rust", "python", "sql", -- backends
        "javascript", "typescript", "tsx", "astro", "html", "css", -- web
        "hcl", "terraform", "dockerfile", -- infra
        "lua", "nix", "bash", "json", "yaml", "toml", "markdown", "markdown_inline",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Completion
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "default" }, -- <C-y> accepts, <C-n>/<C-p> move
      completion = { documentation = { auto_show = true } },
      signature = { enabled = true },
    },
  },

  -- Language servers: nvim-lspconfig provides the defaults, Neovim's built-in
  -- vim.lsp.enable() turns them on. Built-in maps: grn rename, gra code action,
  -- grr references, K hover.
  {
    "neovim/nvim-lspconfig",
    dependencies = { "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })
      -- Swift: sourcekit-lsp ships with Xcode. For .xcodeproj projects, run
      -- `xcode-build-server config -project App.xcodeproj -scheme App` once
      -- (or :XcodebuildSetup) so it understands the project.
      vim.lsp.config("sourcekit", {
        cmd = { "xcrun", "sourcekit-lsp" },
      })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim", "rex" } } } },
      })
      vim.lsp.config("rust_analyzer", {
        settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
      })

      -- Language servers come from Nix (modules/home/neovim.nix) and some are
      -- server only, so only start the ones installed on this Mac.
      local servers = {
        "sourcekit", "rust_analyzer", "basedpyright", "ruff",
        "ts_ls", "astro", "tailwindcss", "html", "cssls", "jsonls",
        "terraformls", "tflint", "dockerls", "docker_compose_language_service",
        "yamlls", "lua_ls", "nixd",
      }
      for _, name in ipairs(servers) do
        local cmd = (vim.lsp.config[name] or {}).cmd
        if type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1) then
          vim.lsp.enable(name)
        end
      end

      map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
      map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })
      vim.diagnostic.config({ virtual_text = true })
    end,
  },

  -- Formatting on save
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
      formatters_by_ft = {
        swift = { "swiftformat" },
        rust = { "rustfmt" },
        python = { "ruff_organize_imports", "ruff_format" },
        dart = { "dart_format" },
        terraform = { "terraform_fmt" },
        lua = { "stylua" },
        nix = { "nixfmt" },
        -- prettierd uses each project's own Prettier config and plugins
        -- (e.g. prettier-plugin-astro)
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        typescriptreact = { "prettierd" },
        astro = { "prettierd" },
        html = { "prettierd" },
        css = { "prettierd" },
        json = { "prettierd" },
        yaml = { "prettierd" },
      },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },

  -- Obsidian notes in ~/Notes (NOTES_DIR is set by modules/home/notes.nix).
  -- Only loads once the vault exists; run `notes-init` to create it.
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    cond = function()
      return vim.env.NOTES_DIR ~= nil and vim.fn.isdirectory(vim.env.NOTES_DIR) == 1
    end,
    cmd = "Obsidian",
    ft = "markdown",
    keys = {
      { "<leader>nt", "<cmd>Obsidian today<cr>", desc = "Today's note" },
      { "<leader>nn", "<cmd>Obsidian new<cr>", desc = "New note" },
      { "<leader>nf", "<cmd>Obsidian quick_switch<cr>", desc = "Find note" },
      { "<leader>ns", "<cmd>Obsidian search<cr>", desc = "Search notes" },
      { "<leader>nb", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
    },
    opts = {
      legacy_commands = false,
      workspaces = { { name = "notes", path = vim.env.NOTES_DIR or "~/Notes" } },
      daily_notes = { folder = "Daily" },
      picker = { name = "fzf-lua" },
    },
  },

  -- Flutter: run with hot reload, pick devices/emulators, and Dart's language
  -- server. Uses the project's FVM-pinned SDK when there is one.
  {
    "nvim-flutter/flutter-tools.nvim",
    ft = "dart",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>Fr", "<cmd>FlutterRun<cr>", desc = "Flutter run" },
      { "<leader>Fd", "<cmd>FlutterDevices<cr>", desc = "Flutter devices" },
      { "<leader>Fe", "<cmd>FlutterEmulators<cr>", desc = "Flutter emulators" },
      { "<leader>FR", "<cmd>FlutterRestart<cr>", desc = "Hot restart" },
      { "<leader>Fq", "<cmd>FlutterQuit<cr>", desc = "Quit app" },
    },
    opts = {
      fvm = true,
      lsp = {
        capabilities = function(config)
          return vim.tbl_deep_extend("force", config, require("blink.cmp").get_lsp_capabilities())
        end,
      },
    },
  },

  -- iOS: build, run, test and debug on simulators/devices from Neovim.
  -- Run :checkhealth xcodebuild after the first install.
  {
    "wojciech-kulik/xcodebuild.nvim",
    dependencies = { "ibhagwan/fzf-lua", "MunifTanjim/nui.nvim" },
    config = function()
      require("xcodebuild").setup({})
      map("n", "<leader>X", "<cmd>XcodebuildPicker<cr>", { desc = "Xcodebuild actions" })
      map("n", "<leader>xs", "<cmd>XcodebuildSetup<cr>", { desc = "Set up project" })
      map("n", "<leader>xb", "<cmd>XcodebuildBuild<cr>", { desc = "Build" })
      map("n", "<leader>xr", "<cmd>XcodebuildBuildRun<cr>", { desc = "Build & run" })
      map("n", "<leader>xt", "<cmd>XcodebuildTest<cr>", { desc = "Run tests" })
      map("n", "<leader>xd", "<cmd>XcodebuildSelectDevice<cr>", { desc = "Select device" })
      map("n", "<leader>xl", "<cmd>XcodebuildToggleLogs<cr>", { desc = "Toggle logs" })
      map("n", "<leader>xo", "<cmd>XcodebuildOpenInXcode<cr>", { desc = "Open in Xcode" })
    end,
  },
}, {
  install = { colorscheme = { "catppuccin" } },
  checker = { enabled = false }, -- update deliberately with :Lazy update
})
