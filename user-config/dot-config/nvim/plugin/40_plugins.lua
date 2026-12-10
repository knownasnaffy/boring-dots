-- ┌─────────────────────────┐
-- │ Plugins outside of MINI │
-- └─────────────────────────┘
--
-- This file contains installation and configuration of plugins outside of MINI.
-- They significantly improve user experience in a way not yet possible with MINI.
-- These are mostly plugins that provide programming language specific behavior.
--
-- Use this file to install and configure other such plugins.

-- Make concise helpers for installing/adding plugins in two stages
local add = vim.pack.add
local now, now_if_args, later, on_filetype =
  Config.now, Config.now_if_args, Config.later, Config.on_filetype

-- Undo Tree ==================================================================

-- Visualization of the undo history in branch form
vim.cmd.packadd('nvim.undotree')

-- Tree-sitter ================================================================

-- Tree-sitter is a tool for fast incremental parsing. It converts text into
-- a hierarchical structure (called tree) that can be used to implement advanced
-- and/or more precise actions: syntax highlighting, textobjects, indent, etc.
--
-- Tree-sitter support is built into Neovim (see `:h treesitter`). However, it
-- requires two extra pieces that don't come with Neovim directly:
-- - Language parsers: programs that convert text into trees. Some are built-in
--   (like for Lua), 'nvim-treesitter' provides many others.
--   NOTE: It requires third party software to build and install parsers.
--   See the link for more info in "Requirements" section of the MiniMax README.
-- - Query files: definitions of how to extract information from trees in
--   a useful manner (see `:h treesitter-query`). 'nvim-treesitter' also provides
--   these, while 'nvim-treesitter-textobjects' provides the ones for Neovim
--   textobjects (see `:h text-objects`, `:h MiniAi.gen_spec.treesitter()`).
--
-- Add these plugins now if file (and not 'mini.starter') is shown after startup.
--
-- Troubleshooting:
-- - Run `:checkhealth vim.treesitter nvim-treesitter` to see potential issues.
-- - In case of errors related to queries for Neovim bundled parsers (like `lua`,
--   `vimdoc`, `markdown`, etc.), manually install them via 'nvim-treesitter'
--   with `:TSInstall <language>`. Be sure to have necessary system dependencies
--   (see MiniMax README section for software requirements).
now_if_args(function()
  -- Define hook to update tree-sitter parsers after plugin is updated
  local ts_update = function() vim.cmd('TSUpdate') end
  Config.on_packchanged('nvim-treesitter', { 'update' }, ts_update, ':TSUpdate')

  add({
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
  })

  -- Define languages which will have parsers installed and auto enabled
  -- After changing this, restart Neovim once to install necessary parsers. Wait
  -- for the installation to finish before opening a file for added language(s).
  local languages = {
    'bash',
    'comment',
    'css',
    'diff',
    'dockerfile',
    'elixir',
    'git_config',
    'gitcommit',
    'gitignore',
    'html',
    'http',
    'javascript',
    'json',
    'json5',
    'lua',
    'make',
    'markdown',
    'markdown_inline',
    'python',
    'regex',
    'rust',
    'ssh_config',
    'sql',
    'toml',
    'tsx',
    'typescript',
    'vim',
    'vimdoc',
    'yaml',
    -- Add here more languages with which you want to use tree-sitter
    -- To see available languages:
    -- - Execute `:=require('nvim-treesitter').get_available()`
    -- - Visit 'SUPPORTED_LANGUAGES.md' file at
    --   https://github.com/nvim-treesitter/nvim-treesitter/blob/main
  }
  local isnt_installed = function(lang)
    return #vim.api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) == 0
  end
  local to_install = vim.tbl_filter(isnt_installed, languages)
  if #to_install > 0 then require('nvim-treesitter').install(to_install) end

  -- Enable tree-sitter after opening a file for a target language
  local filetypes = {}
  for _, lang in ipairs(languages) do
    for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
      table.insert(filetypes, ft)
    end
  end
  local ts_start = function(ev) vim.treesitter.start(ev.buf) end
  Config.new_autocmd('FileType', filetypes, ts_start, 'Start tree-sitter')
end)

-- Language servers ===========================================================

-- Language Server Protocol (LSP) is a set of conventions that power creation of
-- language specific tools. It requires two parts:
-- - Server - program that performs language specific computations.
-- - Client - program that asks server for computations and shows results.
--
-- Here Neovim itself is a client (see `:h vim.lsp`). Language servers need to
-- be installed separately based on your OS, CLI tools, and preferences.
-- See note about 'mason.nvim' at the bottom of the file.
--
-- Neovim's team collects commonly used configurations for most language servers
-- inside 'neovim/nvim-lspconfig' plugin.
--
-- Add it now if file (and not 'mini.starter') is shown after startup.
--
-- Troubleshooting:
-- - Run `:checkhealth vim.lsp` to see potential issues.
now_if_args(function()
  add({
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/mason-org/mason.nvim',
    'https://github.com/mason-org/mason-lspconfig.nvim',
    {
      src = 'https://github.com/Saghen/blink.cmp',
      version = 'v1.10.1',
    },
  })

  require('mason').setup()

  local ensure_installed = {
    'lua_ls',
    'tailwindcss',
    'vtsls',
  }

  local capabilities = require('blink.cmp').get_lsp_capabilities()

  for _, lsp in ipairs(ensure_installed) do
    vim.lsp.config(lsp, { capabilities = capabilities })
  end

  require('mason-lspconfig').setup({
    automatic_enable = true,
    ensure_installed = ensure_installed,
  })
end)

-- Completion =================================================================

now_if_args(function()
  add({
    {
      src = 'https://github.com/Saghen/blink.cmp',
      version = 'v1.10.1',
    },
  })

  local opts = {
    -- C-space: Open menu or toggle docs if already open
    -- C-n/C-p or Up/Down: Select next/previous item
    -- C-e: Hide menu
    -- C-k: Toggle signature help (if signature.enabled = true)
    -- CR: Select and apply
    -- Tab: Snippet forward
    -- S-Tab: Snippet backward
    --
    -- See :h blink-cmp-config-keymap for defining your own keymap
    keymap = { preset = 'enter' },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    -- (Default) Only show the documentation popup when manually triggered
    completion = {
      documentation = { auto_show = false },
      list = { selection = { preselect = false } },
      ghost_text = {
        enabled = true,
        show_with_menu = false,
      },
    },

    -- Default list of enabled providers defined so that you can extend it
    -- elsewhere in your config, without redefining it, due to `opts_extend`
    sources = {
      default = { 'lsp', 'path', 'snippets', 'buffer' },
      per_filetype = {
        -- optionally inherit from the `default` sources
        lua = { inherit_defaults = true, 'lazydev' },
      },
      providers = {
        lazydev = {
          name = 'LazyDev',
          module = 'lazydev.integrations.blink',
          -- make lazydev completions top priority (see `:h blink.cmp`)
          score_offset = 100,
          should_show_items = function()
            return vim.tbl_contains({ 'lua' }, vim.o.filetype)
          end,
        },
      },
    },

    snippets = { preset = 'mini_snippets' },

    -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
    -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
    -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
    --
    -- See the fuzzy documentation for more information
    fuzzy = { implementation = 'prefer_rust_with_warning' },
  }

  require('blink.cmp').setup(opts)
end)

-- Formatting =================================================================

-- Programs dedicated to text formatting (a.k.a. formatters) are very useful.
-- Neovim has built-in tools for text formatting (see `:h gq` and `:h 'formatprg'`).
-- They can be used to configure external programs, but it might become tedious.
--
-- The 'stevearc/conform.nvim' plugin is a good and maintained solution for easier
-- formatting setup.
later(function()
  add({ 'https://github.com/stevearc/conform.nvim' })

  -- See also:
  -- - `:h Conform`
  -- - `:h conform-options`
  -- - `:h conform-formatters`
  require('conform').setup({
    default_format_opts = {
      -- Allow formatting from LSP server if no dedicated formatter is available
      lsp_format = 'fallback',
    },
    -- Map of filetype to formatters
    -- Make sure that necessary CLI tool is available
    formatters_by_ft = { lua = { 'stylua' }, python = { 'ruff' }, html = { 'prettier' } },
  })
end)

-- Snippets ===================================================================

-- Although 'mini.snippets' provides functionality to manage snippet files, it
-- deliberately doesn't come with those.
--
-- The 'rafamadriz/friendly-snippets' is currently the largest collection of
-- snippet files. They are organized in 'snippets/' directory (mostly) per language.
-- 'mini.snippets' is designed to work with it as seamlessly as possible.
-- See `:h MiniSnippets.gen_loader.from_lang()`.
later(function() add({ 'https://github.com/rafamadriz/friendly-snippets' }) end)

-- Snacks =====================================================================
now(function()
  add({ 'https://github.com/folke/snacks.nvim' })
  local snacks = require('snacks')
  snacks.setup({
    bigfile = {},
    gitbrowse = {
      what = 'branch',
    },
    quickfile = { enabled = true },
    statuscolumn = {
      left = { 'mark', 'git' }, -- priority of signs on the left (high to low)
      right = { 'fold', 'sign' }, -- priority of signs on the right (high to low)
    },
  })

  vim.api.nvim_create_autocmd('User', {
    pattern = 'MiniFilesActionRename',
    callback = function(event)
      snacks.rename.on_rename_file(event.data.from, event.data.to)
    end,
  })
end)

later(function()
  add({ 'https://github.com/akinsho/toggleterm.nvim' })
  require('toggleterm').setup({--[[ things you want to change go here]]
    size = function(term)
      if term.direction == 'horizontal' then
        return 15
      elseif term.direction == 'vertical' then
        return vim.o.columns * 0.4
      end
    end,
    terminal_mappings = true, -- whether or not the open mapping applies in the opened terminals
    auto_scroll = false, -- automatically scroll to the bottom on terminal output
    persist_mode = true, -- if set to true (default) the previous terminal mode will be remembered
    -- on_open = function()
    --   vim.cmd 'startinsert'
    -- end, -- function to run when the terminal opens
  })
end)

on_filetype('lua', function()
  add({ 'https://github.com/folke/lazydev.nvim' })

  local opts = {
    library = {
      -- See the configuration section for more details
      -- Load luvit types when the `vim.uv` word is found
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    },
  }

  require('lazydev').setup(opts)
end)

on_filetype('markdown', function()
  local build = function()
    vim.cmd.packadd('markdown-preview.nvim')
    vim.fn['mkdp#util#install']()
  end
  Config.on_packchanged('markdown-preview.nvim', { 'install', 'update' }, build, 'Build markdown-preview')
  add({ 'https://github.com/iamcco/markdown-preview.nvim', 'https://github.com/TobinPalmer/pastify.nvim' })

  require('pastify').setup {
    opts = {
      absolute_path = false, -- use absolute or relative path to the working directory
      apikey = '', -- Api key, required for online saving
      local_path = '/assets/imgs/', -- The path to put local files in, ex <cwd>/assets/images/<filename>.png
      save = 'local', -- Either 'local' or 'online' or 'local_file'
      filename = function() return vim.fn.expand("%:t:r") .. '_' .. os.date("%Y-%m-%d_%H-%M-%S") end, -- The file name to save the image as, if empty pastify will ask for a name
      -- Example function for the file name that I like to use:
      -- filename = function() return vim.fn.expand("%:t:r") .. '_' .. os.date("%Y-%m-%d_%H-%M-%S") end,
      -- Example result: 'file_2021-08-01_12-00-00'
      default_ft = 'markdown', -- Default filetype to use
    },
    ft = { -- Custom snippets for different filetypes, will replace $IMG$ with the image url
      html = '<img src="$IMG$" alt="">',
      markdown = '![]($IMG$)',
      tex = [[\includegraphics[width=\linewidth]{$IMG$}]],
      css = 'background-image: url("$IMG$");',
      js = 'const img = new Image(); img.src = "$IMG$";',
      xml = '<image src="$IMG$" />',
      php = '<?php echo "<img src=\"$IMG$\" alt=\"\">"; ?>',
      python = '# $IMG$',
      java = '// $IMG$',
      c = '// $IMG$',
      cpp = '// $IMG$',
      swift = '// $IMG$',
      kotlin = '// $IMG$',
      go = '// $IMG$',
      typescript = '// $IMG$',
      ruby = '# $IMG$',
      vhdl = '-- $IMG$',
      verilog = '// $IMG$',
      systemverilog = '// $IMG$',
      lua = '-- $IMG$',
    },
  }

  -- Do not close the preview tab when switching to other buffers
  vim.g.mkdp_auto_close = 0
end)


now_if_args(function()
  add({ 'https://github.com/MunifTanjim/nui.nvim', {src = '/home/barinr/code/vibe/himalaya.nvim', version = 'main'} })

  require('himalaya').setup({
    icons_enabled = false, -- set to true to use nerd font icons
    wrap_folder_navigation = true,
    -- Optional custom picker (e.g. telescope or fzf-lua override):
    -- custom_select = function(items, opts, on_choice) ... end,
  })
end)

now_if_args(function()
  add({ 'https://github.com/hat0uma/csvview.nvim' })

  require('csvview').setup({
    view = {
      display_mode = 'border',
      spacing = { left = 2, right = 2 }
    },
    keymaps = {
      -- Text objects for selecting fields
      textobject_field_inner = { "if", mode = { "o", "x" } },
      textobject_field_outer = { "af", mode = { "o", "x" } },
      -- Excel-like navigation:
      -- Use <Tab> and <S-Tab> to move horizontally between fields.
      -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
      -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
      jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
      jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
      jump_next_row = { "<Enter>", mode = { "n", "v" } },
      jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
    },
  })
end)

now_if_args(function()
  local run_file_cmds = {
    cpp = 'makecpp',
    python = '.venv/bin/python',
  }

  vim.keymap.set('n', '<leader>oc', function()
    local cmd = run_file_cmds[vim.bo.filetype]
    if not cmd then return end

    vim.cmd('TermExec cmd="' .. cmd .. ' %" go_back=0')
  end, { desc = 'Open/Run current file' })
end)
