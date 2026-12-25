return {
  "akinsho/bufferline.nvim",
  event = "VeryLazy",
  version = "*",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    -- 色数を抑え、灰色の濃淡と太字だけで選択中のタブを見分けられるようにする
    -- (既定では背景透過の Normal から色を作るため、選択中とそれ以外の区別がつきにくい)
    local c = {
      fg_selected = "#d4d4d4",
      fg = "#888888",
      bg_selected = "#2d2d2d",
      bg = "#1e1e1e",
      accent = "#84a0c6", -- iceberg のくすんだ青
    }

    -- bufferline の区切り文字には次の 2 つの癖があるため、描画関数を包んで直す
    -- - 一番右のタブには区切り文字を付けないので、選択中のタブが右端だと右の縦線が消える
    --   (区切り文字の幅は元から長さに数えられているので、付けても表示はずれない)
    -- - 別の画面に表示中のタブも選択中と同じ区切り文字になり、右の縦線だけが出る
    local ui = require("bufferline.ui")
    local render_element = ui.element
    ui.element = function(state, element)
      local rendered = render_element(state, element)
      local render = rendered.component
      rendered.component = function(next_item)
        local segments = render(next_item or { is_end = function() return false end })
        local last = segments[#segments]
        if not element:current() and last and last.text == "▏" then last.text = " " end
        return segments
      end
      return rendered
    end

    require("bufferline").setup({
      options = {
        numbers = "ordinal",
        diagnostics = "nvim_lsp",
        show_buffer_icons = true,
        color_icons = false,
        -- 選択中のタブを左右の縦線と下線で囲む (タブバーは 1 行なので上辺は描けない)
        -- 左は indicator、右は区切り文字で描く。区切り文字は選択中のタブの右だけ縦線にする
        indicator = { style = "icon", icon = "▎" },
        separator_style = { "▏", " " },
      },
      highlights = function(defaults)
        local hls = {}
        for name in pairs(defaults.highlights) do
          local selected = name:match("selected") ~= nil
          if name == "fill" then
            hls[name] = { fg = c.fg, bg = c.bg }
          elseif name:match("separator") or name:match("indicator") then
            -- 区切り線と選択中の目印は背景に溶かし、背景の濃淡だけで境目を見せる
            hls[name] = { fg = c.bg, bg = selected and c.bg_selected or c.bg }
          else
            -- 診断・変更マーク・アイコンも含めて文字色を灰色にそろえる
            hls[name] = {
              fg = selected and c.fg_selected or c.fg,
              bg = selected and c.bg_selected or c.bg,
              bold = selected,
              italic = false,
              underline = selected,
              sp = selected and c.accent or nil,
            }
          end
        end
        -- 色を入れるのは選択中のタブの枠線だけにする
        hls.indicator_selected = { fg = c.accent, bg = c.bg_selected }
        hls.separator = { fg = c.accent, bg = c.bg }
        return hls
      end,
    })
  end,
}
