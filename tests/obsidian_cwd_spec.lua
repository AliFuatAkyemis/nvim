-- tests/obsidian_cwd_spec.lua
-- nvim bir vault kokunde acilissa, hicbir path yazmadan o dizin workspace olsun.
-- Sabit 5 path korunur, hicbirine isim verilmez; bilinen vault tekrar eklenmez.
--
-- Kosum (depo kokunden):
--   nvim --headless -u NONE -l tests/obsidian_cwd_spec.lua

local this = debug.getinfo(1, "S").source:sub(2)
local root = vim.fn.fnamemodify(this, ":p:h:h")

local failures, total = 0, 0
local function check(cond, label)
  total = total + 1
  if cond then
    io.write("ok   - " .. label .. "\n")
  else
    failures = failures + 1
    io.write("FAIL - " .. label .. "\n")
  end
end

local function workspaces()
  return dofile(root .. "/lua/plugins/obsidian.lua").opts.workspaces
end

local function abs(path)
  return vim.fs.normalize(vim.fn.expand(path))
end

local original_cwd = vim.fn.getcwd()

-- 1) cwd vault ise: 5 sabit + 1 cwd workspace, isim plugin'e birakilir.
local tmp = vim.fn.resolve(vim.fn.tempname())
vim.fn.mkdir(tmp .. "/.obsidian", "p")
vim.fn.chdir(tmp)
local ws = workspaces()
check(#ws == 6, "cwd vault: 5 sabit + 1 cwd workspace")
local found = false
for _, w in ipairs(ws) do
  if abs(w.path) == tmp then
    found = true
  end
end
check(found, "cwd vault: workspace yolu cwd")
check(ws[#ws].name == nil, "cwd vault: isim plugin varsayimina birakildi")

-- 2) cwd vault degilse: ek workspace yok, 5 path korunur, isim verilmez.
local expected = {
  "~/Nextcloud/vaults/aws-saa-vault",
  "~/Nextcloud/vaults/lectures-vault",
  "~/Nextcloud/projects/GameNoter/GameNoter-Vault",
  "~/Documents/Karamanlar_Business/pap_dokumanlari/paptakip-vault",
  "~/Documents/Karamanlar_Business/karamanlar_panel_dokumanlari",
}
vim.fn.chdir("/tmp")
ws = workspaces()
check(#ws == 5, "vault disi cwd: 5 sabit workspace")
for i, w in ipairs(ws) do
  check(w.name == nil, "vault disi cwd: " .. i .. ". sabit workspace isimsiz")
  check(abs(w.path) == abs(expected[i]), "vault disi cwd: " .. i .. ". path korundu")
end
local added = false
for _, w in ipairs(ws) do
  if abs(w.path) == "/tmp" then
    added = true
  end
end
check(not added, "vault disi cwd: /tmp workspace eklenmedi")

-- 3) cwd bilinen vault ise: tekrar yok, isim plugin varsayimina birakilir.
local known = abs("~/Nextcloud/vaults/lectures-vault")
vim.fn.chdir(known)
ws = workspaces()
local count, name = 0, nil
for _, w in ipairs(ws) do
  if abs(w.path) == known then
    count = count + 1
    name = w.name
  end
end
check(count == 1, "bilinen vault cwd: duplicate yok")
check(name == nil, "bilinen vault cwd: isim plugin varsayimina birakildi")

vim.fn.chdir(original_cwd)
vim.fn.delete(tmp, "rf")
io.write(string.format("\n%d/%d gecti, %d basarisiz\n", total - failures, total, failures))
os.exit(failures == 0 and 0 or 1)
