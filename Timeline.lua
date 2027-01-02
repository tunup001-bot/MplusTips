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
  -- BackdropTemplate 은 크기를 계산하므로 쓰지 않는다
  local r = CreateFrame("Frame", nil, box)
  r.bg = ns.Skin.Fill(r, 0, 0, 0, 0.8)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(30, 30)
  r.icon:SetPoint("LEFT", 3, 0)
  r.time = r:CreateFontString(nil, "OVERLAY")
  r.time:SetFont(STANDARD_TEXT_FONT, 20, "THICKOUTLINE")
  r.time:SetPoint("CENTER", r.icon, "CENTER", 0, 0)
  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.text:SetJustifyH("LEFT")
  r.text:SetSpacing(3)
  r.text:SetTextColor(1, 0.82, 0)
  -- 아이콘에 마우스를 올리면 스킬 설명
  r.hit = CreateFrame("Frame", nil, r)
  r.hit:SetSize(30, 30)
  r.hit:SetPoint("LEFT", 3, 0)
  r.hit:EnableMouse(true)
  r.hit:SetScript("OnEnter", function(self)
    if type(r.spellID) == "nil" then return end
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    if pcall(GameTooltip.SetSpellByID, GameTooltip, r.spellID) then GameTooltip:Show() else GameTooltip:Hide() end
  end)
  r.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
  rows[i] = r
end

-- 읽을 수 있는 기믹 문구의 길이만 잰다
local measure = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
measure:SetSpacing(3)
measure:Hide()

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

local function Draw(list)
  local db = ns.S()
  ns.Place("line", box)
  -- 폭은 글자 길이를 따라간다 (설정의 '너비'는 줄바꿈 기준)
  local maxText, y = ns.Cfg("line").width - 46, 0
  for i, r in ipairs(rows) do
    local e = list[i]
    if e then
      local info = e.info
      if not info then info = C_EncounterTimeline.GetEventInfo(e.id) end
      local tip = (e.tip or (ns.MyTip and ns.MyTip(info)) or TipFor(info.spellName)):gsub("<(.-)>", "|cffff66cc<%1>|r")
      ns.Font(r.text, 13)
      ns.Font(measure, 13)
      r.bg:SetColorTexture(0, 0, 0, ns.Alpha())
      local wrap, h = false, 36
      if tip ~= "" then
        measure:SetWidth(0)
        measure:SetText(tip)
        wrap = measure:GetStringWidth() > maxText
        if wrap then measure:SetWidth(maxText) end
        h = math.max(36, math.ceil(measure:GetStringHeight()) + 24)
      end
      r.icon:SetTexture(info.iconFileID)
      r.spellID = info.spellID
      r.hit:EnableMouse(not e.info)   -- 위치 옮기기 중에는 끌 수 있게 끈다
      r.text:SetWidth(wrap and maxText or 0)
      if tip == "" then
        r.text:SetFormattedText("|cffffffff%s|r", info.spellName)
      else
        r.text:SetFormattedText("|cffffffff%s|r\n%s", info.spellName, tip)
      end
      r.text:ClearAllPoints()
      r.text:SetPoint("CENTER", box, "TOP", 16, -y - h / 2)
      r:ClearAllPoints()
      r:SetPoint("LEFT", r.text, "LEFT", -39, 0)
      r:SetPoint("RIGHT", r.text, "RIGHT", 8, 0)
      r:SetHeight(h)
      r.time:SetFormattedText("%.0f", math.ceil(e.rem))
      if e.rem <= 2 then r.time:SetTextColor(1, 0.25, 0.25) else r.time:SetTextColor(1, 1, 1) end
      y = y + h + 2
      r:Show()
      if e.id and not played[e.id] then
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

-- 위치 옮기기: 가장 긴 기믹으로 실제 모양을 보여준다
local sampling = false
function ns.LineSample(on)
  sampling = on
  box:EnableMouse(on)
  if not on then box:Hide() return end
  local long = "<마나 폭탄> 바닥 외곽에 깔기"
  for _, d in pairs(ns.dungeons) do
    for _, boss in ipairs(d.bosses) do
      for _, t in ipairs(boss.tips) do
        if #t[2] > #long then long = t[2] end
      end
    end
  end
  Draw({
    { info = { iconFileID = 136048, spellName = long:match("<(.-)>") or "가장 긴 기믹" }, tip = long, rem = 2 },
    { info = { iconFileID = 135808, spellName = "끌어서 이동" }, tip = "", rem = 5 },
  })
end

box:SetMovable(true)
if box.SetDontSavePosition then box:SetDontSavePosition(true) end
box:RegisterForDrag("LeftButton")
box:SetScript("OnDragStart", box.StartMoving)
box:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local c, scale = ns.Cfg("line"), self:GetScale()
  c.x = math.floor(self:GetCenter() * scale - UIParent:GetWidth() / 2 + 0.5)
  c.y = math.floor(self:GetTop() * scale - UIParent:GetHeight() + 0.5)
  ns.Place("line", self)
end)

local function Update()
  if sampling then return end
  local db = ns.S()
  if not db or not db.dbm or db.lineOff then box:Hide() return end
  local list = Collect()
  if #list == 0 then box:Hide() wipe(played) return end
  Draw(list)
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
