-- =============================================================================
-- Simple & Minimal Neovim Config (Neovim v0.13+)
-- =============================================================================

-- =============================================================================
-- 1. プラグイン登録 (vim.pack)
-- =============================================================================

-- ロックファイルからの初回導入も拾うため、最初の pack.add より前に登録する。
local install_diffbandit_native = false
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        if ev.data.kind == "install" and ev.data.spec.name == "diffbandit.nvim" then
            install_diffbandit_native = true
        end
    end,
})

-- NVIM_BLINK=1 nvim で従来の補完に戻せる。
local use_blink = vim.env.NVIM_BLINK == "1"
if use_blink then
    vim.pack.add({
        "https://github.com/Saghen/blink.cmp",
        "https://github.com/Saghen/blink.lib",
    })
end

vim.pack.add({
    -- Git
    "https://github.com/CoreyKaylor/diffbandit.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",

    -- LSP
    "https://github.com/neovim/nvim-lspconfig",

    -- Treesitter（main / 要 tree-sitter CLI）
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },

    -- ファイル操作
    "https://github.com/stevearc/oil.nvim",

    -- コーディング支援
    "https://github.com/altermo/ultimate-autopair.nvim",
    "https://github.com/stevearc/conform.nvim",

    -- UI・外観
    "https://github.com/catppuccin/nvim",
    "https://github.com/nvim-lualine/lualine.nvim",
    "https://github.com/akinsho/bufferline.nvim",
    "https://github.com/nvim-tree/nvim-web-devicons",
    "https://github.com/folke/snacks.nvim",

    -- Tiny UI シリーズ
    "https://github.com/rachartier/tiny-cmdline.nvim",
    "https://github.com/rachartier/tiny-code-action.nvim",
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
})

-- =============================================================================
-- 2. 基本オプション
-- =============================================================================

local opt          = vim.opt

-- 表示
opt.number         = true
opt.relativenumber = true
opt.cursorline     = true
opt.termguicolors  = true
opt.signcolumn     = "yes"
opt.wrap           = true
opt.winblend       = 0
opt.pumblend       = 0

-- 編集
opt.clipboard      = "unnamedplus"
opt.autoread       = true
opt.swapfile       = false
opt.hidden         = true
opt.virtualedit    = "block"
opt.autoindent     = true
opt.expandtab      = true
opt.tabstop        = 4
opt.shiftwidth     = 4

-- 検索
opt.hlsearch       = true
opt.incsearch      = true
opt.ignorecase     = true
opt.smartcase      = true

-- UI
vim.o.mouse        = "a"
vim.o.cmdheight    = 0
vim.o.guicursor    = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20"
vim.g.mapleader    = " "

-- =============================================================================
-- 3. キーマップ
-- =============================================================================

local map          = vim.keymap.set

-- 編集
map("i", "jj", "<ESC>", { silent = true, desc = "Escape insert mode" })
map("n", "x", '"_x', { silent = true, desc = "Delete without yank" })

-- ビジュアルモードで選択範囲をペーストで上書きした際、ヤンク（コピー）履歴を汚さない
map("x", "p", [["_dP]], { desc = "Paste over selection without losing yanked text" })

-- インサートモードのCtrl+cを、完全にEscキーと同じ挙動にする
map("i", "<C-c>", "<Esc>")

-- ノーマルモードのEscで、検索後のハイライトを消去する
map("n", "<Esc>", ":nohl<CR>", { silent = true, desc = "Clear search highlighting" })

-- カーソル下の単語を取得し、ファイル全体で一括置換するコマンドを自動入力
map("n", "<leader>%s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word cursor is on" })

-- 移動（折り返し行対応）
map("n", "j", "gj", { desc = "Move down by display line" })
map("n", "k", "gk", { desc = "Move up by display line" })

-- 半ページスクロール（Ctrl+d / Ctrl+u）時に、カーソルを常に画面中央に保つ
map("n", "<C-d>", "<C-d>zz", { desc = "move down in buffer with cursor centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "move up in buffer with cursor centered" })

-- 検索で「次へ(n)」「前へ(N)」移動する際、カーソルを画面中央に保ち、折りたたみを展開する
map("n", "n", "nzzzv", { desc = "Next search result cursor centered" })
map("n", "N", "Nzzzv", { desc = "Previous search result cursor centered" })

-- ウィンドウ
map("n", "<Leader>s", ":split<CR><C-w>w", { silent = true, desc = "Split horizontal" })
map("n", "<Leader>v", ":vsplit<CR><C-w>w", { silent = true, desc = "Split vertical" })
map("n", "<Leader>h", "<C-w>h", { silent = true, desc = "Window left" })
map("n", "<Leader>j", "<C-w>j", { silent = true, desc = "Window down" })
map("n", "<Leader>k", "<C-w>k", { silent = true, desc = "Window up" })
map("n", "<Leader>l", "<C-w>l", { silent = true, desc = "Window right" })

-- バッファ
map("n", "<Leader>p", ":bprevious<CR>", { silent = true, desc = "Prev buffer" })
map("n", "<Leader>n", ":bnext<CR>", { silent = true, desc = "Next buffer" })
map("n", "<Leader>x", ":bdelete<CR>", { silent = true, desc = "Close buffer" })

-- =============================================================================
-- 4. Diagnostic 設定（0.12 準拠 / サイン設定は config 経由のみ）
-- =============================================================================

vim.diagnostic.config({
    severity_sort = true,
    float         = { border = "rounded", source = "if_many" },
    underline     = { severity = vim.diagnostic.severity.ERROR },
    virtual_text  = false, -- tiny-inline-diagnostic に委譲
    signs         = {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN]  = "󰀪 ",
            [vim.diagnostic.severity.INFO]  = "󰋽 ",
            [vim.diagnostic.severity.HINT]  = "󰌶 ",
        },
    },
})

-- =============================================================================
-- 5. プラグイン設定
-- =============================================================================

-- ◆ カラースキーム
-- transparent_background だけだと catppuccin はフロートの bg に mantle 色を残すため、
-- NormalFloat / FloatBorder の bg を明示的に消してボーダーまで透過させる。
require("catppuccin").setup({
    transparent_background = true,
    custom_highlights = function()
        return {
            SnacksIndentChunk = { fg = "#806D9C" },
            NormalFloat = { bg = "NONE" },
            FloatBorder = { bg = "NONE" },
        }
    end,
})
vim.cmd.colorscheme("catppuccin-frappe")
-- vim.cmd.colorscheme("catppuccin-mocha")

-- ◆ 実験的 UI2（0.12 新コア UI）
require("vim._core.ui2").enable()

-- ◆ Snacks（検索・ターミナル・インデント）
require("snacks").setup({
    picker = { enabled = true, ui_select = false },
    terminal = {
        win = { position = "float", border = "rounded", width = 0.85, height = 0.8 },
    },
    indent = {
        enabled = true,
        animate = { enabled = true, style = "down", duration = { step = 20, total = 300 } },
        chunk = {
            enabled = true,
            char = { corner_top = "╭", corner_bottom = "╰", horizontal = "─", vertical = "│", arrow = ">" },
        },
    },
})

map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
map("n", "<leader>fg", function() Snacks.picker.grep() end, { desc = "Live grep" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map({ "n", "i", "t" }, "<C-j>", function() Snacks.terminal.toggle() end, { desc = "Toggle terminal" })

-- ◆ tiny-cmdline（中央コマンドライン）
require("tiny-cmdline").setup({
    on_reposition = use_blink and require("tiny-cmdline").adapters.blink or nil,
    native_types  = {},
    position      = { x = "50%", y = "50%" },
    border        = "rounded",
})

-- ◆ tiny-code-action（LSP コードアクション）
require("tiny-code-action").setup({ backend = "delta", picker = "snacks" })
map("n", "<leader>ca", function() require("tiny-code-action").code_action() end, { silent = true })

-- ◆ tiny-inline-diagnostic（インラインエラー）
require("tiny-inline-diagnostic").setup()

-- ◆ Treesitter（パーサーは :TSInstall で導入）
vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if lang and vim.treesitter.language.add(lang) then
            vim.treesitter.start(ev.buf, lang)
        end
    end,
})

-- ◆ 補完
if use_blink then
    local cmp = require("blink.cmp")
    cmp.setup({
        fuzzy      = { implementation = "lua" },
        keymap     = {
            ["<Tab>"]   = { "select_next", "snippet_forward", "fallback" },
            ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
            ["<CR>"]    = { "accept", "fallback" },
        },
        sources    = { default = { "lsp", "path", "snippets", "buffer" } },
        completion = {
            list          = {
                selection = {
                    preselect = false,
                    auto_insert = false,
                },
            },
            menu          = { border = "rounded" },
            documentation = { auto_show = true, window = { border = "rounded" } },
            ghost_text    = { enabled = true },
        },
    })
else
    opt.autocomplete = true
    opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }
    opt.complete = { ".", "w", "b" }
end

-- ◆ DiffBandit（差分レビューと履歴）
-- pack.add 後に公式インストーラーで検証・導入する。失敗時は Lua で続行。
if install_diffbandit_native and vim.g.diffbandit_native ~= false
    and vim.env.DIFFBANDIT_NATIVE ~= "0" and vim.env.DIFFBANDIT_NATIVE ~= "false" then
    local ok, result, err = pcall(function()
        return require("diffbandit.native_install").install({ version = "v0.3.0" })
    end)
    if not ok or not result then
        vim.notify("DiffBandit: Rust コアの導入に失敗しました。Lua で続行します。\n"
            .. tostring(ok and err or result), vim.log.levels.WARN)
    end
end
require("diffbandit").setup()
map("n", "<leader>gd", "<Cmd>DiffBandit git<CR>", { desc = "Git diff" })
map("n", "<leader>gf", "<Cmd>DiffBandit current<CR>", { desc = "Git diff current file" })
map("n", "<leader>gl", "<Cmd>DiffBandit log<CR>", { desc = "Git log" })

-- ◆ Gitsigns（行ごとの Git 状態表示）
require("gitsigns").setup()

-- ◆ Oil（ファイラー）
-- `-` で開く/閉じるをトグル。親ディレクトリへは ".." を選択する。
require("oil").setup({
    default_file_explorer = true,
    view_options = { show_hidden = true },
    keymaps = {
        ["-"] = "actions.close", -- Oil 内では `-` で閉じる (デフォは parent)
    },
})
map("n", "-", "<CMD>Oil<CR>", { desc = "Open Oil" })

-- ◆ Ultimate Autopair（括弧補完）
require("ultimate-autopair").setup()

if not use_blink then
    -- メニューが閉じているときは標準のスニペット移動と括弧内改行を使う。
    for key, action in pairs({ ["<Tab>"] = "<Down>", ["<S-Tab>"] = "<Up>", ["<CR>"] = "<C-y>" }) do
        local original = vim.fn.maparg(key, "i", false, true)
        local fallback = "<Plug>(native-fallback-" .. key:sub(2, -2) .. ")"
        map("i", fallback, original.callback or original.rhs, {
            expr = original.expr == 1,
            replace_keycodes = original.replace_keycodes == 1,
        })
        map("i", key, function()
            if vim.fn.pumvisible() == 1 then
                if key ~= "<CR>" or vim.fn.complete_info({ "selected" }).selected >= 0 then
                    return action
                end
                return "<C-e>" .. fallback
            end
            return fallback
        end, { expr = true, silent = true })
    end
end

-- ◆ Conform（フォーマッター）
require("conform").setup({
    formatters_by_ft = {
        lua        = { "stylua" },
        rust       = { "rustfmt" },
        python     = { "ruff_format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html       = { "prettier" },
        css        = { "prettier" },
        go         = { "gofmt" },
    },
    format_on_save = { lsp_format = "fallback", timeout_ms = 500 },
})

-- ◆ Lualine（ステータスライン）
vim.o.showmode = false
require("lualine").setup({
    options = {
        section_separators   = { left = "", right = "" },
        component_separators = { left = "", right = "" },
        globalstatus         = true,
        theme                = "auto",
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
            { "diff", symbols = { added = "+", modified = "~", removed = "-" } },
            "diagnostics",
        },
        lualine_x = { "encoding" },
        lualine_y = { "lsp_status" },
        lualine_z = { "filetype" },
    },
})

-- ◆ Bufferline（バッファタブ）
local selected = { fg = "#ffffff", bg = "#414559", bold = true, italic = false }
require("bufferline").setup({
    options = {
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        show_close_icon = false,
        show_buffer_close_icons = false,
        separator_style = { "", "" },
        tab_size = 0,
        max_name_length = 26,
        indicator = { style = "icon", icon = "▎" },
    },
    highlights = {
        fill = { bg = "#292c3c" },
        background = { fg = "#949cbb", bg = "#292c3c" },
        buffer_selected = selected,
        warning_selected = selected,
        error_selected = selected,
        indicator_selected = { fg = "#8caaee", bg = selected.bg },
    },
})

-- =============================================================================
-- 6. LSP 設定（Neovim 0.12 ネイティブ）
-- =============================================================================
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not use_blink and client and client:supports_method("textDocument/completion", ev.buf) then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
            vim.opt_local.complete:append("o")
        end
        local opts = { buffer = ev.buf, silent = true }
        map("n", "gd", vim.lsp.buf.definition, opts)
        map("n", "K", vim.lsp.buf.hover, opts)
        map("n", "<leader>rn", vim.lsp.buf.rename, opts)
    end,
})

-- 言語サーバーとフォーマッターは mise で管理する（config/mise/config.toml）。
-- TypeScript 7 は tsserver を廃止し、tsc に LSP を内蔵している。
vim.lsp.config("tsgo", { cmd = { "tsc", "--lsp", "--stdio" } })

vim.lsp.enable("gopls")         -- Go
vim.lsp.enable("tsgo")          -- TypeScript / JavaScript
vim.lsp.enable("rust_analyzer") -- Rust
vim.lsp.enable("lua_ls")        -- Lua
vim.lsp.enable("ty")            -- Python（型・補完・定義ジャンプ）
vim.lsp.enable("ruff")          -- Python（Lint・自動修正）
