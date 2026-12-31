local _, ns = ...

-- 블리자드 기본 보스 타임라인의 스킬을 시전 직전에 상단에 표시
-- 이름/아이콘은 비밀값일 수 있어 비교하지 않고 화면에 그대로 넘긴다
local ROWS = 3
local played = {}

local box = CreateFrame("Frame", "MplusTipsTimeline", UIParent)
box:SetSize(260, 24)
box:SetFrameStrata("DIALOG")
box:Hide()
ns.tl = box

local rows = {}
for i = 1, ROWS do
  local r = CreateFrame("Frame", nil, box, "BackdropTemplate")
  r:SetBackdrop(ns.BACKDROP)
  r:SetBackdropColor(0, 0, 0, 0.8)
  r:SetBackdropBorderColor(1, 0.82, 0, 1)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(18, 18)
  r.icon:SetPoint("TOPLEFT", 3, -3)
  r.time = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.time:SetPoint("TOPRIGHT", -6, -6)
  r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.name:SetPoint("TOPLEFT", 26, -6)
  r.name:SetPoint("RIGHT", -24, 0)
  r.name:SetHeight(12)
  r.name:SetJustifyH("LEFT")
  r.tip = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  r.tip:SetPoint("TOPLEFT", 6, -24)
  r.tip:SetJustifyH("LEFT")
  rows[i] = r
end

-- 스킬 이름이 읽히면 Data.lua 의 기믹 문구를 찾는다
local warned
local function TipFor(name)
  if issecretvalue and issecretvalue(name) then
    if not warned then
      warned = true
      ns.Print("스킬 이름이 비밀값이라 자동 연결이 안 됩니다. 보스 기믹은 옆 창에 표시됩니다.")
    end
    return ""
  end
  if type(name) ~= "string" then return "" end
  local n = name:gsub("%s", "")
  for _, e in ipairs(ns.skillIdx or {}) do
    e.n = e.n or e.key:gsub("%s", "")
    if n:find(e.n, 1, true) then return e.t[2] end
  end
  return ""
end

ns.TipFor = TipFor

local function Collect()
  local list, LEAD = {}, ns.S().lead or 5
  for _, id in ipairs(C_EncounterTimeline.GetEventList()) do
    local state = C_EncounterTimeline.GetEventState(id)
    local rem = C_EncounterTimeline.GetEventTimeRemaining(id)
    if not (issecretvalue and (issecretvalue(state) or issecretvalue(rem)))
      and state == 0 and rem > 0 and rem <= LEAD then
      list[#list + 1] = { id = id, rem = rem }
    end
  end
  table.sort(list, function(a, b) return a.rem < b.rem end)
  return list
end

local function Update()
  local db = ns.S()
  if not db or not db.dbm or db.lineOff then box:Hide() return end
  local list = Collect()
  if #list == 0 then box:Hide() wipe(played) return end
  ns.Place("line", box)
  local width, y = ns.Cfg("line").width, 0
  for i, r in ipairs(rows) do
    local e = list[i]
    if e then
      local info = C_EncounterTimeline.GetEventInfo(e.id)
      local tip = ((ns.MyTip and ns.MyTip(info)) or TipFor(info.spellName)):gsub("<(.-)>", "|cffff66cc<%1>|r")
      r.icon:SetTexture(info.iconFileID)
      r.name:SetText(info.spellName)
      r.tip:SetWidth(width - 12)
      r.tip:SetText(tip)
      r.time:SetFormattedText("%.0f", math.ceil(e.rem))
      local h = tip == "" and 24 or 29 + r.tip:GetStringHeight()
      r:SetSize(width, h)
      r:ClearAllPoints()
      r:SetPoint("TOP", 0, -y)
      y = y + h + 2
      r:Show()
      if not played[e.id] then
        played[e.id] = true
        ns.Sound("line")
        if db.tts and tip ~= "" then ns.Speak(tip) end
      end
    else
      r:Hide()
    end
  end
  box:SetHeight(y)
  box:Show()
end

if C_EncounterTimeline then
  local failed
  C_Timer.NewTicker(0.2, function()
    local ok, err = pcall(Update)
    if not ok and not failed then
      failed = true
      ns.Print("타임라인 표시 오류: " .. tostring(err))
    end
  end)
end
