return {
  "OXY2DEV/markview.nvim",
  lazy = false, -- markview 自体が遅延読み込みするので lazy.nvim では遅らせない
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    preview = {
      enable = false, -- 普段は素の markdown で編集し、見たいときだけオンにする
      icon_provider = "devicons",
      modes = { "n", "no", "c" },
      hybrid_modes = { "n" }, -- カーソルがある部分だけ素の markdown に戻す
      linewise_hybrid_mode = true, -- 戻す範囲をカーソル行だけにする
    },
  },
  init = function()
    -- markview は wrap が有効だと表をうまく描けない (横幅が足りないと素の表に戻る) ので、
    -- プレビュー中だけ wrap を切り、オフにしたら元の値に戻す
    vim.api.nvim_create_autocmd("User", {
      pattern = "MarkviewEnable",
      callback = function(event)
        for _, win in ipairs(event.data.windows) do
          vim.w[win].markview_saved_wrap = vim.wo[win].wrap
          vim.wo[win].wrap = false
        end
        require("markview").render(event.data.buffer)
      end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "MarkviewDisable",
      callback = function(event)
        for _, win in ipairs(event.data.windows) do
          if vim.w[win].markview_saved_wrap ~= nil then
            vim.wo[win].wrap = vim.w[win].markview_saved_wrap
            vim.w[win].markview_saved_wrap = nil
          end
        end
      end,
    })
  end,
  keys = {
    -- markdown プレビューのトグル (:Markview toggle と同じ)
    { "<Leader>md", "<Cmd>Markview toggle<CR>", desc = "Toggle Markdown Preview" },
  },
}
