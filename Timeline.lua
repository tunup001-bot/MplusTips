local _, ns = ...

-- 블리자드 기본 보스 타임라인의 스킬을 시전 직전에 상단에 표시
-- 이름/아이콘은 비밀값일 수 있어 비교하지 않고 화면에 그대로 넘긴다
local LEAD, ROWS, H = 5, 3, 54

local box = CreateFrame("Frame", "MplusTipsTimeline", UIParent)
box:SetSize(360, H)
box:SetFrameStrata("DIALOG")
box:Hide()
ns.tl = box

local rows = {}
for i = 1, ROWS do
  local r = CreateFrame("Frame", nil, box, "BackdropTemplate")
  r:SetSize(360, H - 2)
  r:SetPoint("TOP", 0, -(i - 1) * H)
  r:SetBackdrop(ns.BACKDROP)
  r:SetBackdropColor(0, 0, 0, 0.85)
  r:SetBackdropBorderColor(1, 0.82, 0, 1)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(26, 26)
  r.icon:SetPoint("TOPLEFT", 4, -4)
  r.time = r:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  r.time:SetPoint("TOPRIGHT", -8, -9)
  r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  r.name:SetPoint("TOPLEFT", 38, -7)
  r.name:SetSize(270, 20)
  r.name:SetJustifyH("LEFT")
  r.tip = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.tip:SetPoint("TOPLEFT", 6, -33)
  r.tip:SetSize(348, 16)
  r.tip:SetJustifyH("LEFT")
  rows[i] = r
end

-- 스킬 이름이 읽히면 Data.lua 의 기믹 문구를 찾는다
local warned
local function TipFor(name)
  if issecretvalue and issecretvalue(name) then
    if not warned then
      warned = true
      ns.Print("이 전투에서는 스킬 이름이 비밀값이라 기믹을 연결할 수 없습니다.")
    end
    return ""
  end
  if type(name) ~= "string" then return "" end
  local n = name:gsub("%s", "")
  for _, e in ipairs(ns.skillIdx or {}) do
    if n:find((e.key:gsub("%s", "")), 1, true) then return e.t[2] end
  end
  return ""
end

ns.TipFor = TipFor

local function Collect()
  local list = {}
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
  if not db or not db.dbm then box:Hide() return end
  local list = Collect()
  if #list == 0 then box:Hide() return end
  local pos = db.toastPos
  box:SetScale(db.toastScale or 1.3)
  box:ClearAllPoints()
  box:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  box:SetHeight(math.min(#list, ROWS) * H)
  for i, r in ipairs(rows) do
    local e = list[i]
    if e then
      local info = C_EncounterTimeline.GetEventInfo(e.id)
      r.icon:SetTexture(info.iconFileID)
      r.name:SetText(info.spellName)
      r.tip:SetText(TipFor(info.spellName))
      r.time:SetFormattedText("%.0f", math.ceil(e.rem))
      r:Show()
    else
      r:Hide()
    end
  end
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
