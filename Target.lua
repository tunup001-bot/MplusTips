local _, ns = ...

-- 보스가 대상을 잡고 시전하면 "스킬 → 대상자" 를 상단에 표시
-- 이름은 비밀값일 수 있어 비교/가공 없이 SetFormattedText 로 넘긴다
local box = CreateFrame("Frame", "MplusTipsTarget", UIParent, "BackdropTemplate")
box:SetSize(260, 24)
box:SetFrameStrata("DIALOG")
box:SetBackdrop(ns.BACKDROP)
box:SetBackdropColor(0, 0, 0, 0.85)
box:SetBackdropBorderColor(1, 0.2, 0.2, 1)
box:Hide()
local text = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
text:SetPoint("TOPLEFT", 6, -6)
text:SetPoint("RIGHT", -6, 0)
text:SetHeight(12)
local sub = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
sub:SetPoint("TOPLEFT", 6, -23)

local token, failed = 0, false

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
  ns.Font(text, 13)
  ns.Font(sub, 12)
  box:SetBackdropColor(0, 0, 0, ns.Alpha())
  local tip = (ns.MyTipByName and ns.MyTipByName(spell)) or (ns.TipFor and ns.TipFor(spell)) or ""
  tip = tip:gsub("<(.-)>", "|cffff66cc<%1>|r")
  text:SetFormattedText("%s → %s", spell, target)
  sub:SetWidth(ns.Cfg("target").width - 12)
  sub:SetText(tip)
  box:SetHeight(tip == "" and 24 or 29 + sub:GetStringHeight())
  -- 대상이 탱커면 투명하게 (결과가 비밀값이라 if 로 판단하지 않고 그대로 넘긴다)
  box:SetAlpha(1)
  local tank = TankUnit()
  if not db.showTankTarget and tank and UnitIsSpellTarget and box.SetAlphaFromBoolean then
    box:SetAlphaFromBoolean(UnitIsSpellTarget(unit, tank), 0, 1)
  end
  box:Show()
  ns.Sound("target")
  token = token + 1
  local mine = token
  C_Timer.After(4, function() if token == mine then box:Hide() end end)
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
