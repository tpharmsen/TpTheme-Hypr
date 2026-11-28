vim.keymap.set("v", "<C-c>", '"+y', { desc = "Copy to system clipboard" })

local groups = {
  "Normal", "NormalNC", "NormalFloat", "SignColumn",
  "EndOfBuffer", "LineNr", "FoldColumn", "MsgArea",
  "StatusLine", "StatusLineNC",
}
local function clear_bg()
  for _, g in ipairs(groups) do
    vim.api.nvim_set_hl(0, g, { bg = "none", ctermbg = "none" })
  end
end

clear_bg()
vim.api.nvim_create_autocmd("ColorScheme", { callback = clear_bg })
