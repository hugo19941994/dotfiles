-- Plugins, installed by Neovim's built-in plugin manager (:help vim.pack).
-- Exact versions are pinned in nvim-pack-lock.json, which is committed.
-- Update with :lua vim.pack.update()

-- Build steps, run after a plugin is installed or updated.
-- Must be registered before vim.pack.add() so it also runs on first install.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user-pack-build", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= "install" and kind ~= "update" then
      return
    end
    if name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = ev.data.path })
    elseif name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.pack.add({
  gh("folke/tokyonight.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("neovim/nvim-lspconfig"), -- only provides server configs, see lua/lsp.lua
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("folke/lazydev.nvim"),
  gh("stevearc/conform.nvim"),
  gh("mfussenegger/nvim-lint"),
  gh("lewis6991/gitsigns.nvim"),
  gh("folke/which-key.nvim"),
  gh("nvim-mini/mini.nvim"),
  gh("nvim-lua/plenary.nvim"),
  gh("nvim-telescope/telescope.nvim"),
  gh("nvim-telescope/telescope-fzf-native.nvim"),
  gh("nvim-telescope/telescope-ui-select.nvim"),
  gh("MunifTanjim/nui.nvim"),
  { src = gh("nvim-neo-tree/neo-tree.nvim"), version = vim.version.range("*") }, -- latest release
}, { confirm = false })

-- Colour scheme ---------------------------------------------------------------
require("tokyonight").setup({ styles = { comments = { italic = false } } })
vim.cmd.colorscheme("tokyonight-night")

-- mini.nvim: small modules replacing several separate plugins ----------------
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons() -- file icons for telescope and neo-tree
require("mini.ai").setup({ n_lines = 500 }) -- better text objects (va), yinq, ci')
require("mini.surround").setup() -- saiw) add, sd' delete, sr)' replace
require("mini.pairs").setup() -- auto-close brackets and quotes
local statusline = require("mini.statusline")
statusline.setup({ use_icons = true })
statusline.section_location = function()
  return "%2l:%-2v"
end

-- Highlight TODO / FIXME / HACK / NOTE in comments
local hipatterns = require("mini.hipatterns")
local word = function(w)
  return "%f[%w]()" .. w .. "()%f[%W]"
end
hipatterns.setup({
  highlighters = {
    fixme = { pattern = word("FIXME"), group = "MiniHipatternsFixme" },
    hack = { pattern = word("HACK"), group = "MiniHipatternsHack" },
    todo = { pattern = word("TODO"), group = "MiniHipatternsTodo" },
    note = { pattern = word("NOTE"), group = "MiniHipatternsNote" },
  },
})

-- File tree: \ opens the sidebar at the current file, \ again closes it.
-- Inside: a add, d delete, r rename, ? shows all keys.
require("neo-tree").setup({
  filesystem = {
    window = { mappings = { ["\\"] = "close_window" } },
  },
})
vim.keymap.set("n", "\\", "<cmd>Neotree reveal<CR>", { desc = "NeoTree reveal", silent = true })

-- Treesitter ------------------------------------------------------------------
-- Needs the tree-sitter CLI to build parsers (brew "tree-sitter-cli").
require("nvim-treesitter").install({
  "bash", "diff", "dockerfile", "gitcommit", "go", "gomod", "gosum", "html",
  "javascript", "jsdoc", "json", "lua", "luadoc", "markdown", "markdown_inline",
  "python", "query", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml",
})
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Completion ------------------------------------------------------------------
require("lazydev").setup({
  library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
})
require("blink.cmp").setup({
  keymap = {
    preset = "default", -- <C-y> accept, <C-n>/<C-p> move, <C-space> open
    -- <Tab>: accept Copilot's suggestion if there is one, else jump in snippet
    ["<Tab>"] = {
      function()
        return vim.lsp.inline_completion.get()
      end,
      "snippet_forward",
      "fallback",
    },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = { documentation = { auto_show = false } },
  sources = {
    default = { "lsp", "path", "snippets", "lazydev" },
    providers = {
      lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
    },
  },
  fuzzy = { implementation = "lua" },
  signature = { enabled = true },
})

-- Formatting --------------------------------------------------------------------
-- Anything not listed uses the language server's formatter (e.g. gopls).
require("conform").setup({
  notify_on_error = false,
  format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "ruff_organize_imports", "ruff_format" },
    javascript = { "biome" },
    javascriptreact = { "biome" },
    typescript = { "biome" },
    typescriptreact = { "biome" },
    json = { "biome" },
  },
})
vim.keymap.set("", "<leader>f", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[F]ormat buffer" })

-- Linting (only for linters without a language server) -------------------------
local lint = require("lint")
lint.linters_by_ft = { markdown = { "markdownlint" } }
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("user-lint", { clear = true }),
  callback = function()
    if vim.bo.modifiable then
      lint.try_lint()
    end
  end,
})

-- Git ---------------------------------------------------------------------------
require("gitsigns").setup({
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
  },
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local map = function(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Jump to next git [c]hange")
    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Jump to previous git [c]hange")
    map("v", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "git [s]tage hunk")
    map("v", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "git [r]eset hunk")
    map("n", "<leader>hs", gs.stage_hunk, "git [s]tage hunk")
    map("n", "<leader>hr", gs.reset_hunk, "git [r]eset hunk")
    map("n", "<leader>hS", gs.stage_buffer, "git [S]tage buffer")
    map("n", "<leader>hR", gs.reset_buffer, "git [R]eset buffer")
    map("n", "<leader>hp", gs.preview_hunk, "git [p]review hunk")
    map("n", "<leader>hb", gs.blame_line, "git [b]lame line")
    map("n", "<leader>hd", gs.diffthis, "git [d]iff against index")
    map("n", "<leader>hD", function()
      gs.diffthis("@")
    end, "git [D]iff against last commit")
    map("n", "<leader>tb", gs.toggle_current_line_blame, "[T]oggle git show [b]lame line")
    map("n", "<leader>tD", gs.preview_hunk_inline, "[T]oggle git show [D]eleted")
  end,
})

-- Key hints -----------------------------------------------------------------------
require("which-key").setup({
  delay = 0,
  spec = {
    { "<leader>s", group = "[S]earch" },
    { "<leader>t", group = "[T]oggle" },
    { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
  },
})

-- Fuzzy finder --------------------------------------------------------------------
local telescope = require("telescope")
telescope.setup({
  extensions = { ["ui-select"] = { require("telescope.themes").get_dropdown() } },
})
pcall(telescope.load_extension, "fzf")
pcall(telescope.load_extension, "ui-select")

local builtin = require("telescope.builtin")
local map = vim.keymap.set
map("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
map("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
map("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
map("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
map("n", "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
map("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
map("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
map("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
map("n", "<leader>s.", builtin.oldfiles, { desc = "[S]earch Recent Files" })
map("n", "<leader><leader>", builtin.buffers, { desc = "[ ] Find existing buffers" })
map("n", "<leader>/", function()
  builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({ winblend = 10, previewer = false }))
end, { desc = "[/] Fuzzily search in current buffer" })
map("n", "<leader>s/", function()
  builtin.live_grep({ grep_open_files = true, prompt_title = "Live Grep in Open Files" })
end, { desc = "[S]earch [/] in Open Files" })
map("n", "<leader>sn", function()
  builtin.find_files({ cwd = vim.fn.stdpath("config"), follow = true })
end, { desc = "[S]earch [N]eovim files" })
