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
  r.icon:SetSize(30, 30)
  r.icon:SetPoint("LEFT", 3, 0)
  -- 남은 초는 아이콘 위에 크게
  r.time = r:CreateFontString(nil, "OVERLAY")
  r.time:SetFont(STANDARD_TEXT_FONT, 20, "THICKOUTLINE")
  r.time:SetPoint("CENTER", r.icon, "CENTER", 0, 0)
  r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.name:SetHeight(12)
  r.name:SetJustifyH("LEFT")
  r.name:SetWordWrap(false)
  r.tip = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  r.tip:SetJustifyH("LEFT")
  r.tip:SetSpacing(2)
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
  -- 내용 길이에 맞춰 폭을 정한다 (설정의 '너비'는 최대 폭)
  local max, width = ns.Cfg("line").width, 150
  for i, r in ipairs(rows) do
    local e = list[i]
    if e then
      local info = C_EncounterTimeline.GetEventInfo(e.id)
      e.tip = ((ns.MyTip and ns.MyTip(info)) or TipFor(info.spellName)):gsub("<(.-)>", "|cffff66cc<%1>|r")
      r.icon:SetTexture(info.iconFileID)
      r.name:SetWidth(0)
      r.name:SetText(info.spellName)
      r.tip:SetWidth(0)
      r.tip:SetText(e.tip)
      -- 비밀값 이름은 길이를 잴 수 없어 고정 폭으로 잡는다
      local nameW = 140
      if not (issecretvalue and issecretvalue(info.spellName)) then nameW = r.name:GetStringWidth() end
      width = math.max(width, nameW + 46, r.tip:GetStringWidth() + 46)
    end
  end
  width = math.min(math.ceil(width), max)

  local y = 0
  for i, r in ipairs(rows) do
    local e = list[i]
    if e then
      local tip = e.tip
      r.name:ClearAllPoints()
      r.name:SetWidth(width - 46)
      r.tip:ClearAllPoints()
      r.tip:SetWidth(width - 46)
      local h = 36
      if tip == "" then
        r.name:SetPoint("LEFT", 39, 0)
      else
        r.name:SetPoint("TOPLEFT", 39, -5)
        r.tip:SetPoint("TOPLEFT", 39, -20)
        h = math.max(36, math.ceil(r.tip:GetStringHeight()) + 26)
      end
      r.time:SetFormattedText("%.0f", math.ceil(e.rem))
      if e.rem <= 2 then r.time:SetTextColor(1, 0.25, 0.25) else r.time:SetTextColor(1, 1, 1) end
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
