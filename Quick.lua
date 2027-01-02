local _, ns = ...
local Print = ns.Print

-- 바로 전송 버튼: 누르면 그 한 줄(영어)이 파티 채팅에 바로 올라간다.
-- 보안 버튼이라 내용은 전투 밖에서만 바뀐다. 누르는 것은 전투 중에도 된다.
local MAX = 5
local LBL_EN = { T = "Tank", D = "DPS", H = "Healer", I = "Kick" }
local bar, btns, cur, pending = nil, {}, nil, false
local closed = false   -- X 로 닫음 (다음 던전 이동까지)

local function Prefix()
  local others = false
  for i = 1, 4 do
    local u = "party" .. i
    if UnitExists(u) and UnitIsPlayer(u) then others = true end
  end
  if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and others then return "/i " end
  if others then return "/p " end
  return "/s "   -- 혼자/NPC 동행
end

local Refresh

local function Step(d)
  if InCombatLockdown() or not cur then return end
  local n = #ns.brief[cur.key].bosses + 1   -- 0 = 잡몹
  cur.page = (cur.page + d) % n
  Refresh()
end

local function Build()
  bar = CreateFrame("Frame", "MplusTipsQuick", UIParent, "BackdropTemplate")
  bar:SetWidth(330)
  bar:SetFrameStrata("HIGH")
  bar:SetBackdrop(ns.BACKDROP)
  bar:SetBackdropColor(0, 0, 0, 0.85)
  bar:SetMovable(true)
  if bar.SetDontSavePosition then bar:SetDontSavePosition(true) end
  bar:SetClampedToScreen(true)
  bar:EnableMouse(true)
  bar:RegisterForDrag("LeftButton")
  bar:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
  bar:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    ns.S().quickPos = { p, rp, x, y }
  end)
  local pos = ns.S().quickPos
  if pos then bar:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else bar:SetPoint("LEFT", UIParent, "LEFT", 30, 0) end

  bar.title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  bar.title:SetPoint("TOP", 0, -10)
  for _, v in ipairs({ { "<", -1, "TOPLEFT", 6 }, { ">", 1, "TOPRIGHT", -28 } }) do
    local b = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    b:SetSize(26, 20)
    b:SetPoint(v[3], v[4], -6)
    b:SetText(v[1])
    b:SetScript("OnClick", function() Step(v[2]) end)
  end

  local x = CreateFrame("Button", nil, bar, "UIPanelCloseButton")
  x:SetSize(24, 24)
  x:SetPoint("TOPRIGHT", -2, -4)
  x:SetScript("OnClick", function()
    closed = true
    if InCombatLockdown() then bar:SetAlpha(0) pending = true else bar:Hide() end
  end)

  for i = 1, MAX do
    local b = CreateFrame("Button", "MplusTipsLine" .. i, bar, "SecureActionButtonTemplate,UIPanelButtonTemplate")
    b:SetSize(318, 28)
    b:SetPoint("TOPLEFT", 6, -30 - (i - 1) * 30)
    b:SetAttribute("type", "macro")
    b:RegisterForClicks("AnyUp", "AnyDown")
    btns[i] = b
  end
end

Refresh = function()
  if not cur then return end
  if InCombatLockdown() then pending = true return end
  pending = false
  local db = ns.S()
  local _, itype = IsInInstance()
  if bar then bar:SetAlpha(closed and 0 or 1) end
  if db.quickOff or closed or (itype ~= "party" and not cur.test) then
    if bar then bar:Hide() end
    return
  end
  if not bar then Build() end
  local bd, d = ns.brief[cur.key], ns.dungeons[cur.key]
  local list, boss = bd.entry, { name = "잡몹 / 구간" }
  if cur.page > 0 then list, boss = bd.bosses[cur.page], d.bosses[cur.page] end
  if not list or not boss then return end
  bar:SetScale(db.quickScale or 1)
  local pos = db.quickPos
  bar:ClearAllPoints()
  if pos then bar:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else bar:SetPoint("LEFT", UIParent, "LEFT", 30, 0) end
  bar.title:SetText(boss.name)
  local prefix = Prefix()
  for i = 1, MAX do
    local b, t = btns[i], list[i]
    if t then
      local label = (t[1] == "A") and "-" or ("[" .. LBL_EN[t[1]] .. "]")
      b:SetText(i .. ". " .. t[2])
      b:SetAttribute("macrotext", prefix .. label .. " " .. t[3])
      b:Show()
    else
      b:Hide()
    end
  end
  bar:SetHeight(36 + math.min(#list, MAX) * 30)
  bar:Show()
end

-- 공략 팝업이 바뀔 때 Core.lua 가 호출
function ns.QuickLoad(key, page, test)
  local bd = ns.brief and ns.brief[key]
  if not bd or not bd.bosses then return end
  if page == 0 then
    if cur and cur.key == key then Refresh() return end
    page = 1
  end
  cur = { key = key, page = page, test = test }
  Refresh()
end

ns.QuickRefresh = function() Refresh() end
ns.QuickShown = function() return not ns.S().quickOff and not closed end
ns.QuickPreview = function()
  closed = false
  if not cur then ns.QuickLoad("aa", 4, true)
  else
    if not IsInInstance() then cur.test = true end
    Refresh()
  end
end

ns.QuickPreviewOff = function()
  if cur then cur.test = false Refresh() end
end

ns.cmds.bar = function()
  local db = ns.S()
  if closed then closed, db.quickOff = false, false else db.quickOff = not db.quickOff end
  if not db.quickOff and not cur then ns.QuickLoad("aa", 1, true) else Refresh() end
  Print("바로 전송 버튼: " .. (db.quickOff and "꺼짐" or "켜짐") .. (InCombatLockdown() and " (전투 후 적용)" or ""))
end

for i = 1, MAX do
  _G["BINDING_NAME_CLICK MplusTipsLine" .. i .. ":LeftButton"] = "공략 " .. i .. "번 줄 파티 전송"
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(_, ev)
  if ev == "PLAYER_ENTERING_WORLD" then closed = false end
  if ev ~= "PLAYER_REGEN_ENABLED" or pending then Refresh() end
end)
