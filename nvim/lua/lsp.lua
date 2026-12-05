-- Language servers, using Neovim's built-in LSP client (:help lsp).
-- nvim-lspconfig only supplies each server's default settings; servers
-- themselves are installed with Homebrew (see macos/Brewfile), not Mason.

local servers = {
  "ty", -- Python: types, go-to-definition, hover (Astral, same makers as ruff)
  "ruff", -- Python: linting (formatting runs through conform)
  "gopls", -- Go
  "ts_ls", -- TypeScript and JavaScript
  "biome", -- JS/TS linting, only in projects with a biome.json
  "lua_ls", -- Lua
  "copilot", -- GitHub Copilot suggestions (shown as grey inline text)
}

-- Copilot only speaks UTF-16; ask every server for the same so positions
-- agree when several are attached to one buffer (e.g. ruff + copilot).
vim.lsp.config("*", {
  capabilities = { general = { positionEncodings = { "utf-16" } } },
})

vim.lsp.config("lua_ls", {
  settings = { Lua = { completion = { callSnippet = "Replace" } } },
})

-- Only start servers that are installed, so a missing one doesn't error.
for _, name in ipairs(servers) do
  local cmd = (vim.lsp.config[name] or {}).cmd
  if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

-- Copilot (brew cask "copilot-language-server"): ghost text while typing. <Tab> accepts (set in plugins.lua),
-- <M-]> / <M-[> cycle through alternatives.
vim.lsp.inline_completion.enable()
vim.keymap.set("i", "<M-]>", function()
  vim.lsp.inline_completion.select({ count = 1 })
end, { desc = "Next Copilot suggestion" })
vim.keymap.set("i", "<M-[>", function()
  vim.lsp.inline_completion.select({ count = -1 })
end, { desc = "Previous Copilot suggestion" })

-- Built-in defaults you get for free (no config needed):
--   K hover · grn rename · gra code action · <C-s> signature help (insert)
--   [d / ]d previous / next diagnostic · <C-w>d diagnostic float
-- The ones below replace the built-in lists with Telescope pickers.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
  callback = function(event)
    local builtin = require("telescope.builtin")
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end
    map("grr", builtin.lsp_references, "[G]oto [R]eferences")
    map("gri", builtin.lsp_implementations, "[G]oto [I]mplementation")
    map("grd", builtin.lsp_definitions, "[G]oto [D]efinition")
    map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
    map("grt", builtin.lsp_type_definitions, "[G]oto [T]ype Definition")
    map("gO", builtin.lsp_document_symbols, "Open Document Symbols")
    map("gW", builtin.lsp_dynamic_workspace_symbols, "Open Workspace Symbols")

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    -- Let ty answer hover in Python, not ruff.
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    -- Highlight other uses of the word under the cursor.
    if client:supports_method("textDocument/documentHighlight", event.buf) then
      local group = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = false })
      vim.api.nvim_clear_autocmds({ group = group, buffer = event.buf })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.clear_references,
      })
    end

    if client:supports_method("textDocument/inlayHint", event.buf) then
      map("<leader>th", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
      end, "[T]oggle Inlay [H]ints")
    end
  end,
})
