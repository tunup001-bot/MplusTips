local _, ns = ...

-- 보스가 대상을 잡고 시전하면 "스킬 → 대상자" 를 상단에 표시
-- 이름은 비밀값일 수 있어 비교/가공 없이 SetFormattedText 로 넘긴다
local MAX, LIFE = 3, 4
local box = CreateFrame("Frame", "MplusTipsTarget", UIParent)
box:SetSize(180, 24)
box:SetFrameStrata("DIALOG")

-- 줄마다 틀을 글자에 붙여서 이름이 잘리지 않게 한다
local lines = {}
for i = 1, MAX do
  local r = CreateFrame("Frame", nil, box)
  r.bg = ns.Skin.Fill(r, 0, 0, 0, 0.8)
  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.text:SetJustifyH("CENTER")
  r.text:SetSpacing(3)
  r:SetPoint("LEFT", r.text, "LEFT", -8, 0)
  r:SetPoint("RIGHT", r.text, "RIGHT", 8, 0)
  r:Hide()
  lines[i] = r
end
local measure = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
measure:SetSpacing(3)
measure:Hide()

local failed, used = false, {}   -- used: 화면에 떠 있는 줄 (오래된 것부터)

local function Layout()
  local y = 0
  for _, r in ipairs(used) do
    r.text:ClearAllPoints()
    r.text:SetPoint("CENTER", box, "TOP", 0, -y - r.h / 2)
    y = y + r.h + 2
  end
end

local function Remove(r)
  for i, v in ipairs(used) do
    if v == r then table.remove(used, i) break end
  end
  r:Hide()
  Layout()
end

local function Free()
  for _, r in ipairs(lines) do
    if not r:IsShown() then return r end
  end
  local r = used[1]
  Remove(r)
  return r
end

local function TankUnit()
  for _, u in ipairs({ "player", "party1", "party2", "party3", "party4" }) do
    if UnitGroupRolesAssigned(u) == "TANK" then return u end
  end
end

local function Show(unit, channel)
  local db = ns.S()
  if not db or not db.dbm or db.targetOff or not UnitSpellTargetName then return end
  local spell
  if channel then spell = UnitChannelInfo(unit) else spell = UnitCastingInfo(unit) end
  local target = UnitSpellTargetName(unit)
  if type(spell) == "nil" or type(target) == "nil" then return end
  ns.Place("target", box)
  local max = ns.Cfg("target").width - 16
  local tip = (ns.MyTipByName and ns.MyTipByName(spell)) or (ns.TipFor and ns.TipFor(spell)) or ""
  tip = tip:gsub("<(.-)>", "|cffff66cc<%1>|r")
  local r = Free()
  ns.Font(r.text, 13)
  r.bg:SetColorTexture(0, 0, 0, ns.Alpha())
  local h, width = 24, 0
  if tip ~= "" then
    ns.Font(measure, 13)
    measure:SetWidth(0)
    measure:SetText(tip)
    if measure:GetStringWidth() > max then width = max measure:SetWidth(max) end
    h = math.ceil(measure:GetStringHeight()) + 24
  end
  r.h = h
  r:SetHeight(h)
  r.text:SetWidth(width)
  if tip == "" then
    r.text:SetFormattedText("%s → %s", spell, target)
  else
    r.text:SetFormattedText("%s → %s\n%s", spell, target, tip)
  end
  -- 대상이 탱커면 투명하게 (결과가 비밀값이라 if 로 판단하지 않고 그대로 넘긴다)
  r:SetAlpha(1)
  local tank = TankUnit()
  if not db.showTankTarget and tank and UnitIsSpellTarget and r.SetAlphaFromBoolean then
    r:SetAlphaFromBoolean(UnitIsSpellTarget(unit, tank), 0, 1)
  end
  used[#used + 1] = r
  r:Show()
  Layout()
  ns.Sound("target")
  r.token = (r.token or 0) + 1
  local mine = r.token
  C_Timer.After(LIFE, function() if r.token == mine and r:IsShown() then Remove(r) end end)
end

local f = CreateFrame("Frame")
f:RegisterUnitEvent("UNIT_SPELLCAST_START", "boss1", "boss2", "boss3", "boss4")
f:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "boss1", "boss2", "boss3", "boss4")
f:SetScript("OnEvent", function(_, ev, unit)
  -- 대상이 시전 직후에 잡히는 경우가 있어 잠깐 기다린다
  C_Timer.After(0.1, function()
    local ok, err = pcall(Show, unit, ev == "UNIT_SPELLCAST_CHANNEL_START")
    if not ok and not failed then
      failed = true
      ns.Print("대상 표시 오류: " .. tostring(err))
    end
  end)
end)
