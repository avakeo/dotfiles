-- iceberg に切り替えたため現在未使用
return {
  "uloco/bluloco.nvim",
  enabled = false,
  lazy = false,
  priority = 1000,
  dependencies = { "rktjmp/lush.nvim" },
  config = function()
    -- WezTerm の背景透過 (window_background_opacity) に合わせる
    require("bluloco").setup({
      transparent = true,
    })
  end,
}
