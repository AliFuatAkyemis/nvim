-- obsidian.nvim (community fork, obsidian-nvim/obsidian.nvim)
-- Vault entegrasyonu: wikilink tamamlama, link takibi, backlinks, tag'ler.
-- Görseller (conceal vb.) render-markdown üstlenir → ui.enable = false.
local workspaces = {
  { path = vim.fn.expand("~/Nextcloud/vaults/aws-saa-vault") },
  { path = vim.fn.expand("~/Nextcloud/vaults/lectures-vault") },
  { path = vim.fn.expand("~/Nextcloud/projects/GameNoter/GameNoter-Vault") },
  { path = vim.fn.expand("~/Documents/Karamanlar_Business/pap_dokumanlari/paptakip-vault") },
  { path = vim.fn.expand("~/Documents/Karamanlar_Business/karamanlar_panel_dokumanlari") },
}

-- Tüm workspace'ler isimsiz; obsidian.nvim klasör adını kullanır.
-- Nvim bir vault kökünde açıldıysa o dizini de ekle; bilinen vault ise tekrar yok.
local cwd = vim.fn.getcwd()
if vim.fn.isdirectory(cwd .. "/.obsidian") == 1 then
  local duplicate = false
  for _, ws in ipairs(workspaces) do
    if vim.fs.normalize(vim.fn.expand(ws.path)) == cwd then
      duplicate = true
      break
    end
  end
  if not duplicate then
    table.insert(workspaces, { path = cwd })
  end
end

return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  opts = {
    workspaces = workspaces,
    -- Vault dışındaki dosyalarda yeni not mevcut dosyanın yanına
    new_notes_location = "current_dir",
    -- Modern komut stili (:Obsidian follow_link vb.); eski adlar 4.0'da kalkıyor
    legacy_commands = false,
    -- [[Not Adı]] (Obsidian doğal dili; varsayılan zaten "wiki")
    link = { style = "wiki" },
    -- nvim-cmp otomatik algılanır (ayrıca blink.cmp de desteklenir)
    picker = { name = "telescope.nvim" },
    -- render-markdown görselleri üstlenir; çift render önlenir
    ui = { enable = false },
    -- lualine/statusline ile çakışmasın, yazım yüzeyi temiz kalsın
    statusline = { enabled = false },
    footer = { enabled = false },
    -- Normal-mod <CR> (smart_action) yalnızca zaten checkbox olan maddeleri
    -- işaretleyip kaldırsın; düz liste/paragrafı checkbox'a ÇEVİRMESİN.
    checkbox = { enabled = true, create_new = false },
  },
}
