-- vim (.vimrc) と同じテーマにそろえる
return {
  "cocopon/iceberg.vim",
  lazy = false,
  priority = 1000,
  config = function()
    vim.opt.background = "dark"
    vim.api.nvim_create_autocmd("ColorScheme", {
      pattern = "iceberg",
      callback = function()
        -- 背景透過 (WezTerm の window_background_opacity に合わせる。.vimrc の s:TransparentBg と同じ)
        for _, group in ipairs({ "Normal", "NormalNC", "NonText", "EndOfBuffer", "LineNr", "SignColumn", "Folded" }) do
          vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = group, link = false }), { bg = "NONE", ctermbg = "NONE" }))
        end
        -- .vimrc の `hi Comment ctermfg=3` に合わせ、WezTerm (BlulocoDark) の ANSI 3 番の色にする
        vim.api.nvim_set_hl(0, "Comment", { fg = "#ff936a", ctermfg = 3 })
        -- iceberg の TabLineFill は reverse 付きで、タブバー全体が文字色と背景色を入れ替えて描かれる。
        -- bufferline の色がすべて反転し、余白がオレンジになるため reverse を外す。
        -- 色は bufferline の非選択タブにそろえる (アイコンの色もここから決まる)
        vim.api.nvim_set_hl(0, "TabLineFill", { fg = "#888888", bg = "#1e1e1e", ctermfg = 102, ctermbg = 234 })
      end,
    })
  end,
}
