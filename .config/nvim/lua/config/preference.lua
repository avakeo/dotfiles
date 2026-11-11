local opt = vim.opt

opt.number = true
opt.title = true
opt.cmdheight = 1
opt.updatetime = 100
opt.textwidth = 0
opt.signcolumn = "auto"
opt.background = "dark"

-- クリップボード
-- SSH 接続中(リモート: Ubuntu 等)は OSC 52 経由でローカル端末
-- (WezTerm)のクリップボードに同期する。ローカル実行時は OS の
-- クリップボードを直接使う (pbcopy 等)。
if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  local osc52 = require("vim.ui.clipboard.osc52")
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = osc52.paste("+"), ["*"] = osc52.paste("*") },
  }
end
opt.clipboard = { "unnamed", "unnamedplus" }

-- タブ
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

-- 検索
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.wrapscan = true
opt.hlsearch = true
opt.inccommand = "split"

-- 表示
opt.showmatch = true
opt.matchtime = 1
opt.list = true
opt.listchars = { tab = "▸ ", trail = "·" }
opt.linebreak = true
opt.virtualedit = "onemore"
opt.display = "lastline"
opt.wrap = true
opt.visualbell = true
opt.laststatus = 2

-- ファイル
opt.fileencoding = "utf-8"
opt.fileformats = { "unix", "dos", "mac" }
opt.modifiable = true

-- その他
opt.mouse = "a"
opt.spelllang = "en_us"
opt.completeopt = { "menu", "menuone", "noselect" }
opt.timeout = true
opt.timeoutlen = 300
opt.ttimeoutlen = 1
opt.whichwrap = "b,s,h,l,[,],<,>,~"
opt.wildignore =
  ".git,.hg,.svn,*.pyc,*.o,*.out,*.jpg,*.jpeg,*.png,*.gif,*.zip,**/tmp/**,*.DS_Store,**/node_modules/**,**/bower_modules/**"
opt.helplang = { "ja", "en" }
opt.shadafile = "NONE"

-- undo の永続化
opt.undodir = vim.fn.stdpath("state")
opt.undofile = true

-- fillchars (eob: ファイル末尾の ~ を非表示, fold: fold行の埋め文字)
opt.fillchars = { fold = " ", eob = " " }

-- fold
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = false
opt.foldlevel = 99

-- Windows: 起動元に応じてターミナルを切り替え
if vim.fn.has("win32") == 1 then
  if vim.fn.getenv("WSL_DISTRO_NAME") ~= vim.NIL then
    -- WSL から起動: zsh or bash
    vim.opt.shell = vim.fn.executable("zsh") == 1 and "zsh" or "bash"
  else
    -- shell は cmd.exe のまま (lazy.nvim 等プラグインの互換性のため)
    -- :terminal は :terminal pwsh -NoLogo で PowerShell を起動
    vim.opt.shell = "cmd.exe"
    vim.opt.shellcmdflag = "/s /c"
    vim.opt.shellxquote  = "\""
    vim.opt.shellquote   = ""
    vim.opt.shellpipe    = ">%s 2>&1"
    vim.opt.shellredir   = ">%s 2>&1"
  end
end

-- termguicolors / colorscheme
opt.termguicolors = true
-- bluloco はカーソルを黄色 (#FFCC00) にするため、WezTerm (Pop Candy) の青にそろえる
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    for _, group in ipairs({ "Cursor", "lCursor", "CursorIM", "TermCursor" }) do
      vim.api.nvim_set_hl(0, group, { fg = "#FFFFFF", bg = "#4D96FF" })
    end
  end,
})
-- bluloco の markdown 見出しは H1・H2 がどちらも青で太字もないため、
-- 階層ごとに色を分けて太字にする。
-- markview の見出しも同じ色にリンクし、<Leader>md で切り替えても色を変えない
-- (markview は定義済みのグループを上書きしない)
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    local heading_colors = { "#f9c859", "#3fc56b", "#10b3fe", "#ff78f8", "#ce9888", "#abb2bf" }
    for level, color in ipairs(heading_colors) do
      local heading = "@markup.heading." .. level .. ".markdown"
      vim.api.nvim_set_hl(0, heading, { fg = color, bold = true })
      vim.api.nvim_set_hl(0, "@markup.heading." .. level, { link = heading })
      vim.api.nvim_set_hl(0, "MarkviewHeading" .. level, { link = heading })
      vim.api.nvim_set_hl(0, "MarkviewHeading" .. level .. "Sign", { link = heading })
    end
  end,
})
vim.cmd("colorscheme bluloco")

-- ポップアップメニューの不要な項目を削除
vim.cmd.aunmenu({ "PopUp.How-to\\ disable\\ mouse" })
vim.cmd.aunmenu({ "PopUp.-1-" })

-- ヤンク時に範囲をハイライト
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})
