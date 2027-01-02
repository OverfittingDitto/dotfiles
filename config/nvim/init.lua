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

vim.pack.add({
    -- Git
    "https://github.com/CoreyKaylor/diffbandit.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",

    -- LSP
    "https://github.com/neovim/nvim-lspconfig",

    -- 補完
    "https://github.com/Saghen/blink.cmp",
    "https://github.com/Saghen/blink.lib",

    -- Treesitter（main / 要 tree-sitter CLI）
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },

    -- ファイル操作
    "https://github.com/stevearc/oil.nvim",

    -- コーディング支援
    "https://github.com/altermo/ultimate-autopair.nvim",
    "https://github.com/stevearc/conform.nvim",

    -- Markdown
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",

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
    "https://github.com/rachartier/tiny-glimmer.nvim",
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
map("x", "p", "P", { desc = "Paste over selection without losing yanked text" })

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
            BlinkCmpMenu = { bg = "#292c3c" },
            BlinkCmpDoc = { bg = "#292c3c" },
            BlinkCmpDocBorder = { fg = "#8caaee", bg = "#292c3c" },
        }
    end,
})
vim.cmd.colorscheme("catppuccin-frappe")
-- vim.cmd.colorscheme("catppuccin-mocha")

-- ◆ 実験的 UI2（0.12 新コア UI）
require("vim._core.ui2").enable()

-- ◆ Snacks（検索・ターミナル・インデント・画像）
-- Mermaid の変換には mmdc が呼ばれるため、merman へ渡す bin/mmdc を優先する。
if vim.fn.executable("merman-cli") == 1 then
    vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH
end
require("snacks").setup({
    picker = { enabled = true, ui_select = false },
    image = { enabled = true },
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
    on_reposition = require("tiny-cmdline").adapters.blink,
    native_types  = {},
    menu_col_offset = 0, -- 候補を入力文字の真下に揃える
    position      = { x = "50%", y = "50%" },
    border        = "rounded",
})

-- ◆ tiny-code-action（LSP コードアクション）
require("tiny-code-action").setup({ backend = "delta", picker = "snacks" })
map("n", "<leader>ca", function() require("tiny-code-action").code_action() end, { silent = true })

-- ◆ tiny-inline-diagnostic（インラインエラー）
require("tiny-inline-diagnostic").setup()

-- ◆ tiny-glimmer（ヤンク・貼り付け・Undo のアニメーション）
require("tiny-glimmer").setup({
    transparency_color = "#303446", -- catppuccin-frappe の背景色
    overwrite = { auto_map = false, undo = { enabled = true }, redo = { enabled = true } },
})
-- 標準の割り当ては高速入力時にキーの順番が入れ替わるため、expr で元のキーをそのまま返す。
for key, action in pairs({ p = "paste", P = "Paste", u = "undo", ["<C-r>"] = "redo" }) do
    map("n", key, function()
        require("tiny-glimmer")[action]()
        return key
    end, { expr = true, desc = "Animated " .. action:lower() })
end

-- ◆ Treesitter（パーサーは :TSInstall で導入）
vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if lang and vim.treesitter.language.add(lang) then
            vim.treesitter.start(ev.buf, lang)
        end
    end,
})

-- Snacks は画像の変換結果を消さないため、30日より古いものを起動時に消す。
vim.schedule(function()
    local dir = vim.fn.stdpath("cache") .. "/snacks/image"
    for name, type in vim.fs.dir(dir) do
        local path = dir .. "/" .. name
        if type == "file" and os.time() - vim.fn.getftime(path) > 30 * 24 * 60 * 60 then
            vim.fn.delete(path)
        end
    end
end)

-- ◆ render-markdown（見出し・表・チェックボックスの整形表示）
require("render-markdown").setup({
    code = { disable = { "mermaid" } }, -- 図は Snacks が表示する
})

-- 整形や図は行数を変え、DiffBandit の行番号とずれるため、差分のタブでは原文のまま表示する。
local function in_diff() return require("diffbandit").has_session() end
local find_images = Snacks.image.doc.find_visible
Snacks.image.doc.find_visible = function(buf, cb)
    if in_diff() then return cb({}) end
    return find_images(buf, cb)
end
local function sync_markdown_view()
    local markdown, diff = require("render-markdown"), in_diff()
    if markdown.get() == diff then markdown.set(not diff) end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(win)
        -- 図の表示を更新させる。図を扱わないバッファでは何もしない。
        pcall(vim.api.nvim_exec_autocmds, "WinScrolled", { group = "snacks.image.inline." .. buf, buffer = buf })
    end
    -- 図が消えた後（Snacks の待ち時間は 100ms）に、DiffBandit の行番号を計算し直させる。
    if diff then vim.defer_fn(function() vim.api.nvim_exec_autocmds("VimResized", {}) end, 200) end
end
vim.api.nvim_create_autocmd("TabEnter", { callback = vim.schedule_wrap(sync_markdown_view) })
vim.api.nvim_create_autocmd("User", {
    pattern = { "DiffBanditSessionOpen", "DiffBanditFileChanged" },
    callback = vim.schedule_wrap(sync_markdown_view),
})

-- ◆ 補完
require("blink.cmp").setup({
    fuzzy = { implementation = "lua" },
    keymap = {
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
    },
    completion = {
        list = { selection = { preselect = false, auto_insert = false } },
        menu = {
            border = "none",
            max_height = 10,
            draw = {
                columns = { { "kind_icon" }, { "label" } },
                components = { label = { width = { max = 24 } } },
            },
        },
        documentation = { auto_show = true, auto_show_delay_ms = 0, window = { border = "rounded" } },
    },
})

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
-- <Space> は <Leader> と重なるため、ステージの切り替えは s にする。
require("diffbandit").setup({
    actions = { keys = { toggle_stage = "s" } },
    git = { panel = { keys = { toggle_stage = "s" } } },
})
map("n", "<leader>gd", "<Cmd>DiffBandit git<CR>", { desc = "Git diff" })
map("n", "<leader>gf", "<Cmd>DiffBandit current<CR>", { desc = "Git diff current file" })
map("n", "<leader>gl", "<Cmd>DiffBandit log<CR>", { desc = "Git log" })

-- ◆ Gitsigns（行ごとの Git 状態表示）
require("gitsigns").setup()

-- ◆ Oil（ファイラー）
-- `-` で開く/閉じるをトグル。親ディレクトリへは ".." を選択する。
require("oil").setup({
    default_file_explorer = true,
    delete_to_trash = true, -- 完全に削除せず、ゴミ箱へ送る
    view_options = { show_hidden = true },
    keymaps = {
        ["-"] = "actions.close", -- Oil 内では `-` で閉じる (デフォは parent)
    },
})
map("n", "-", "<CMD>Oil<CR>", { desc = "Open Oil" })

-- ◆ Ultimate Autopair（括弧補完）
require("ultimate-autopair").setup()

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
        local opts = { buffer = ev.buf, silent = true }
        map("n", "gd", vim.lsp.buf.definition, opts)
        map("n", "K", vim.lsp.buf.hover, opts)
        map("n", "<leader>rn", vim.lsp.buf.rename, opts)
    end,
})

-- 言語サーバーとフォーマッターは mise で管理する（config/mise/config.toml）。
-- TypeScript 7 は tsserver を廃止し、tsc に LSP を内蔵している。
vim.lsp.config("tsgo", { cmd = { "tsc", "--lsp", "--stdio" } })

-- ICU がない Linux でも起動できるようにする。
vim.lsp.config("marksman", { cmd_env = { DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1" } })

-- 保存時に配列まで1行ずつ展開されるのを防ぐ。
vim.lsp.config("jsonls", { init_options = { provideFormatter = false } })

vim.lsp.enable("gopls")         -- Go
vim.lsp.enable("tsgo")          -- TypeScript / JavaScript
vim.lsp.enable("rust_analyzer") -- Rust
vim.lsp.enable("lua_ls")        -- Lua
vim.lsp.enable("ty")            -- Python（型・補完・定義ジャンプ）
vim.lsp.enable("ruff")          -- Python（Lint・自動修正）
vim.lsp.enable("marksman")      -- Markdown（リンク補完・リンク切れ検出）
vim.lsp.enable("taplo")         -- TOML
vim.lsp.enable("html")          -- HTML
vim.lsp.enable("cssls")         -- CSS
vim.lsp.enable("jsonls")        -- JSON
