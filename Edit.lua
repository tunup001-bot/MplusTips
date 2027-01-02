local _, ns = ...

-- 타임라인 스킬 기믹 편집 (/mptedit) + 기본 타임라인 숨김
-- 이름이 읽히면 이름으로, 비밀값이면 "보스 + 타이머 길이" 로 구분한다
local seen, order = {}, {}
local encID, encName = 0, "보스전 밖"
local PER, page = 8, 1
local win, rows, pageText
local dun, boss = 0, 0 -- 0 = 전체

local function Secret(v) return issecretvalue and issecretvalue(v) end

local function Store()
  local db = ns.S()
  db.myTips = db.myTips or {}
  return db.myTips
end

-- "발아 (2)" 처럼 붙는 횟수는 떼고 같은 스킬로 본다
local function NameKey(name)
  return "n:" .. name:gsub("%(%d+%)", ""):gsub("%s", "")
end

-- 우선순위: 이름 > 아이콘 > 타이머 길이 (비밀값은 건너뜀)
local function KeyOf(info)
  if not Secret(info.spellName) and type(info.spellName) == "string" then
    return NameKey(info.spellName)
  end
  if not Secret(info.iconFileID) and info.iconFileID then
    return string.format("i:%d:%s", encID, tostring(info.iconFileID))
  end
  if Secret(info.duration) or type(info.duration) ~= "number" then return end
  return string.format("d:%d:%.1f", encID, info.duration)
end

-- Timeline.lua 가 호출: 내가 적은 문구가 있으면 그것을 쓴다
function ns.MyTip(info)
  local store, key = Store(), KeyOf(info)
  local t = key and store[key]
  if t then return t.tip end
  if Secret(info.duration) or type(info.duration) ~= "number" then return end
  local dkey = string.format("d:%d:%.1f", encID, info.duration)
  if store[dkey] then return store[dkey].tip end
  if ns.DEFAULT_TIPS[dkey] then return ns.DEFAULT_TIPS[dkey] end
  -- 6.0 에서는 첫 시전이 보스 번호 0 으로 저장돼 있었음
  t = store[string.format("d:0:%.1f", info.duration)]
  return t and t.tip
end

function ns.MyTipByName(name)
  if Secret(name) or type(name) ~= "string" then return end
  local t = Store()[NameKey(name)]
  return t and t.tip
end

local Refresh

local function Record(info)
  local key = KeyOf(info)
  if not key or seen[key] then return end
  local dur = (not Secret(info.duration)) and info.duration or 0
  -- 비밀값도 이번 접속 동안 메모리에 두고 화면에 보여주는 것은 가능하다
  seen[key] = { name = info.spellName, icon = info.iconFileID, label = string.format("%s · %.0f초", encName, dur) }
  order[#order + 1] = key
  seen[key].boss = ns.curBoss
  if win and win:IsShown() then Refresh() end
end

local function Keys()
  local list, has = {}, {}
  for _, k in ipairs(order) do list[#list + 1] = k has[k] = true end
  local saved = {}
  for k in pairs(Store()) do if not has[k] then saved[#saved + 1] = k end end
  table.sort(saved)
  for _, k in ipairs(saved) do list[#list + 1] = k end
  return list
end

-- 저장 항목의 라벨 "보스이름 · 12초" 에서 보스 이름을 꺼낸다
local function BossName(key)
  local e = seen[key] or Store()[key]
  local label = e and e.label or ""
  return (label:match("^(.-) · ") or ""):gsub("%s", "")
end

local function BossList()
  local d = ns.dungeons[ns.order[dun]]
  return d and d.bosses or {}
end

local function Filtered()
  local all = Keys()
  if dun == 0 then return all end
  local want = {}
  local bosses = BossList()
  for i, b in ipairs(bosses) do
    if boss == 0 or boss == i then want[b.name:gsub("%s", "")] = true end
  end
  local list = {}
  for _, k in ipairs(all) do
    if want[BossName(k)] then list[#list + 1] = k end
  end
  return list
end

function Refresh()
  local d, b = ns.dungeons[ns.order[dun]], BossList()[boss]
  win.dun:SetText("던전: " .. (d and d.name or "전체"))
  win.boss:SetText("보스: " .. (b and b.name or "전체"))
  local list = Filtered()
  local max = math.max(1, math.ceil(#list / PER))
  page = math.min(math.max(page, 1), max)
  pageText:SetText(#list == 0 and (dun == 0 and "보스를 한 번 잡으면 스킬이 여기에 쌓입니다" or "저장된 스킬이 없습니다") or (page .. " / " .. max))
  for i, r in ipairs(rows) do
    local key = list[(page - 1) * PER + i]
    r.key = key
    r.pick:SetShown(key ~= nil and seen[key] ~= nil and seen[key].boss ~= nil)
    r.box:ClearFocus()
    if key then
      local s, t = seen[key], Store()[key]
      if s then
        r.icon:SetTexture(s.icon)
        r.name:SetText(s.name)
        r.label:SetText(s.label)
      else
        r.icon:SetTexture(134400)
        r.name:SetText(t.name or "저장된 스킬")
        r.label:SetText(t.label or "")
      end
      r.box:SetText(t and t.tip or ns.DEFAULT_TIPS[key] or "")
      r.box:SetCursorPosition(0)
      r:Show()
    else
      r:Hide()
    end
  end
end

local function Save(r)
  if not r.key then return end
  local text = strtrim(r.box:GetText() or "")
  if text == "" then
    Store()[r.key] = nil
  else
    local s, old = seen[r.key], Store()[r.key]
    local name = old and old.name
    if s and not Secret(s.name) then name = s.name end
    Store()[r.key] = { tip = text, name = name, label = s and s.label or (old and old.label) }
  end
end

local function Button(text, w, point, x, y, fn)
  local b = ns.Skin.Button(win, w)
  b:SetSize(w, 22)
  b:SetPoint(point, x, y)
  b:SetText(text)
  b:SetScript("OnClick", fn)
  return b
end

local function Build()
  win = CreateFrame("Frame", "MplusTipsEdit", UIParent)
  ns.Skin.Fill(win, 0.075, 0.08, 0.09, 0.97)
  ns.Skin.Edge(win, 0.55)
  local close = ns.Skin.Button(win, 24)
  close:SetPoint("TOPRIGHT", -6, -4)
  close:SetText("X")
  close:SetScript("OnClick", function() win:Hide() end)
  win:SetSize(560, 450)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  tinsert(UISpecialFrames, "MplusTipsEdit")
  local title = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -5)
  title:SetText("타임라인 스킬 기믹 편집 (입력하면 바로 저장)")
  rows = {}
  for i = 1, PER do
    local r = CreateFrame("Frame", nil, win)
    r:SetSize(536, 40)
    r:SetPoint("TOPLEFT", 12, -58 - (i - 1) * 43)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(30, 30)
    r.icon:SetPoint("LEFT", 2, 0)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("TOPLEFT", 38, -6)
    r.name:SetSize(150, 14)
    r.name:SetJustifyH("LEFT")
    r.label = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    r.label:SetPoint("TOPLEFT", 38, -23)
    r.label:SetSize(150, 12)
    r.label:SetJustifyH("LEFT")
    r.box = CreateFrame("EditBox", nil, r, "InputBoxTemplate")
    r.box:SetSize(270, 22)
    r.box:SetPoint("LEFT", 198, 0)
    r.box:SetAutoFocus(false)
    r.box:SetScript("OnTextChanged", function(_, user) if user then Save(r) end end)
    r.box:SetScript("OnEnterPressed", r.box.ClearFocus)
    r.pick = ns.Skin.Button(r, 100)
    r.pick:SetSize(54, 22)
    r.pick:SetPoint("LEFT", 474, 0)
    r.pick:SetText("선택")
    r.pick:SetScript("OnClick", function()
      local key = r.key
      local s = key and seen[key]
      if not s or not s.boss then return end
      local items = {}
      for _, t in ipairs(s.boss.tips) do
        items[#items + 1] = { text = t[2], pick = function()
          if r.key ~= key then return end
          r.box:SetText(t[2])
          r.box:SetCursorPosition(0)
          Save(r)
        end }
      end
      ns.Menu(r.pick, 460, items)
    end)
    rows[i] = r
  end
  win.dun = Button("", 260, "TOPLEFT", 14, -28, function()
    local items = {}
    for i = 0, #ns.order do
      local d = ns.dungeons[ns.order[i]]
      items[#items + 1] = { text = d and d.name or "전체",
        pick = function() dun, boss, page = i, 0, 1 Refresh() end }
    end
    ns.Menu(win.dun, 260, items, dun + 1)
  end)
  win.boss = Button("", 260, "TOPRIGHT", -14, -28, function()
    local items, bosses = {}, BossList()
    for i = 0, #bosses do
      items[#items + 1] = { text = bosses[i] and bosses[i].name or "전체",
        pick = function() boss, page = i, 1 Refresh() end }
    end
    ns.Menu(win.boss, 260, items, boss + 1)
  end)
  win:SetScript("OnHide", ns.MenuClose)
  Button("< 이전", 70, "BOTTOMLEFT", 14, 12, function() page = page - 1 Refresh() end)
  Button("다음 >", 70, "BOTTOMRIGHT", -14, 12, function() page = page + 1 Refresh() end)
  pageText = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  pageText:SetPoint("BOTTOM", 0, 17)
  win:Hide()
end

function ns.OpenEditor()
  if not win then Build() end
  if win:IsShown() then win:Hide() return end
  win:Show()
  Refresh()
end

SLASH_MPTEDIT1 = "/mptedit"
SlashCmdList.MPTEDIT = ns.OpenEditor

-- 기본 타임라인은 투명하게만 만든다 (데이터는 계속 받아야 하므로 끄지 않는다)
local hidden = false
function ns.ApplyTimelineHide()
  local frame, db = _G.EncounterTimeline, ns.S()
  if not frame or not db then return end
  if db.hideTimeline then
    frame:SetAlpha(0)
    hidden = true
  elseif hidden then
    frame:SetAlpha(1)
    hidden = false
  end
end
C_Timer.NewTicker(0.5, ns.ApplyTimelineHide)

local f = CreateFrame("Frame")
f:RegisterEvent("ENCOUNTER_START")
f:RegisterEvent("ENCOUNTER_END")
if C_EncounterTimeline then f:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_ADDED") end
f:SetScript("OnEvent", function(_, event, a, b)
  if event == "ENCOUNTER_START" then
    if not Secret(a) then encID = a end
    if not Secret(b) then encName = b end
  elseif event == "ENCOUNTER_END" then
    encID, encName = 0, "보스전 밖"
  else
    C_Timer.After(1, function() pcall(Record, a) end)
  end
end)
