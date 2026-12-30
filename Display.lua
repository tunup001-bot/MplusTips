local _, ns = ...

-- 상단 표시 3종의 크기/너비/위치/소리 설정
local KEYS = {
  { "line",   "타임라인 스킬", y = -100, sound = 0 },
  { "target", "대상자 표시",   y = -250, sound = 0 },
  { "warn",   "경고 문구",     y = -310, sound = 1 },
}
local SOUNDS = {
  { "공격대 경보", SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959 },
  { "준비 확인",   SOUNDKIT and SOUNDKIT.READY_CHECK or 8960 },
  { "자명종",      SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3 or 12889 },
  { "지도 신호",   SOUNDKIT and SOUNDKIT.MAP_PING or 3175 },
  { "직접 입력" },
}
ns.frames = {}

function ns.Cfg(key)
  local db = ns.S()
  db.ui = db.ui or {}
  local c = db.ui[key]
  if not c then
    for _, k in ipairs(KEYS) do
      if k[1] == key then c = { scale = 1, width = 260, x = 0, y = k.y, sound = k.sound, custom = "" } end
    end
    db.ui[key] = c
  end
  return c
end

-- 크기와 위치 적용 (위치는 화면 위 가운데 기준)
function ns.Place(key, frame)
  local c = ns.Cfg(key)
  frame:SetScale(c.scale)
  frame:SetWidth(c.width)
  frame:ClearAllPoints()
  frame:SetPoint("TOP", UIParent, "TOP", c.x / c.scale, c.y / c.scale)
end

function ns.Sound(key)
  local c = ns.Cfg(key)
  local s = SOUNDS[c.sound]
  if not s then return end
  if s[2] then PlaySound(s[2], "Master") return end
  local v = strtrim(c.custom or "")
  if tonumber(v) then PlaySound(tonumber(v), "Master")
  elseif v ~= "" then PlaySoundFile(v, "Master") end
end

-- 위치 옮기기: 세 칸의 틀을 띄워 끌어서 옮긴다
local movers, moving = {}, false
local function Mover(k)
  local key = k[1]
  local m = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
  m:SetHeight(30)
  m:SetFrameStrata("TOOLTIP")
  m:SetBackdrop(ns.BACKDROP)
  m:SetBackdropColor(0, 0.3, 0.6, 0.9)
  m:EnableMouse(true)
  m:SetMovable(true)
  m:RegisterForDrag("LeftButton")
  local t = m:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  t:SetPoint("CENTER")
  t:SetText(k[2] .. " (끌어서 이동)")
  m:SetScript("OnDragStart", m.StartMoving)
  m:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local c, s = ns.Cfg(key), self:GetScale()
    c.x = math.floor(self:GetCenter() * s - UIParent:GetWidth() / 2 + 0.5)
    c.y = math.floor(self:GetTop() * s - UIParent:GetHeight() + 0.5)
    ns.Place(key, self)
  end)
  m:Hide()
  return m
end

local function ShowMovers(on)
  moving = on
  for _, k in ipairs(KEYS) do
    movers[k[1]] = movers[k[1]] or Mover(k)
    ns.Place(k[1], movers[k[1]])
    movers[k[1]]:SetShown(on)
  end
end

function ns.ToastMove() ShowMovers(not moving) end

-- 설정창
local win, refresh = nil, {}
local function Update() for _, r in ipairs(refresh) do r() end end
local function Clamp(v, a, b) return math.max(a, math.min(b, v)) end

local function Button(text, w, x, y, fn)
  local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetPoint("TOPLEFT", x, y)
  b:SetText(text)
  b:SetScript("OnClick", function()
    fn()
    Update()
    if moving then ShowMovers(true) end
  end)
  return b
end

local function Text(text, x, y, font)
  local l = win:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
  l:SetPoint("TOPLEFT", x, y - 5)
  l:SetText(text)
  return l
end

local function Number(label, y, get, fn)
  Text(label, 16, y)
  Button("-", 26, 110, y, function() fn(-1) end)
  local v = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  v:SetPoint("TOP", win, "TOPLEFT", 172, y - 5)
  Button("+", 26, 206, y, function() fn(1) end)
  refresh[#refresh + 1] = function() v:SetText(get()) end
end

local function Section(k, y)
  local key = k[1]
  Text(k[2], 16, y, "GameFontNormal")
  Number("크기", y - 24, function() return math.floor(ns.Cfg(key).scale * 100 + 0.5) .. "%" end,
    function(d) local c = ns.Cfg(key) c.scale = Clamp(c.scale + d * 0.1, 0.5, 2) end)
  Number("너비", y - 50, function() return ns.Cfg(key).width end,
    function(d) local c = ns.Cfg(key) c.width = Clamp(c.width + d * 20, 180, 480) end)
  Text("경고음", 270, y - 24)
  local s = Button("", 110, 330, y - 24, function()
    local c = ns.Cfg(key)
    c.sound = (c.sound + 1) % (#SOUNDS + 1)
    ns.Sound(key)
  end)
  Button("듣기", 60, 446, y - 24, function() ns.Sound(key) end)
  Text("직접 입력", 270, y - 50)
  local e = CreateFrame("EditBox", nil, win, "InputBoxTemplate")
  e:SetSize(166, 20)
  e:SetPoint("TOPLEFT", 338, y - 51)
  e:SetAutoFocus(false)
  e:SetScript("OnTextChanged", function(self, user) if user then ns.Cfg(key).custom = self:GetText() end end)
  refresh[#refresh + 1] = function()
    local c = ns.Cfg(key)
    s:SetText(SOUNDS[c.sound] and SOUNDS[c.sound][1] or "끄기")
    if not e:HasFocus() then e:SetText(c.custom or "") e:SetCursorPosition(0) end
  end
end

local function Build()
  win = CreateFrame("Frame")
  win:Hide()
  Text("상단 알림 표시 설정", 16, -10, "GameFontNormalLarge")
  for i, k in ipairs(KEYS) do Section(k, -44 - (i - 1) * 90) end

  local t = Button("", 80, 200, -318, function()
    local db = ns.S()
    db.showTankTarget = not db.showTankTarget
  end)
  Text("탱커 대상도 표시", 16, -318)
  refresh[#refresh + 1] = function() t:SetText(ns.S().showTankTarget and "켜짐" or "꺼짐") end

  Button("위치 옮기기/저장", 140, 16, -352, function() ns.ToastMove() end)
  Button("위치 초기화", 110, 164, -352, function()
    for _, k in ipairs(KEYS) do local c = ns.Cfg(k[1]) c.x, c.y = 0, k.y end
  end)
  Text("직접 입력: 소리 번호 또는 Interface\\AddOns\\MySounds\\a.ogg 같은 파일 경로", 16, -386, "GameFontDisableSmall")
  Button("스킬 기믹 편집", 140, 16, -408, function() if ns.OpenEditor then ns.OpenEditor() end end)
  Text("기본 타임라인 숨김", 190, -408)
  local h = Button("", 80, 330, -408, function()
    local db = ns.S()
    db.hideTimeline = not db.hideTimeline
    if ns.ApplyTimelineHide then ns.ApplyTimelineHide() end
  end)
  refresh[#refresh + 1] = function() h:SetText(ns.S().hideTimeline and "켜짐" or "꺼짐") end
  win:SetScript("OnShow", Update)
  win:SetScript("OnHide", function() if moving then ShowMovers(false) end end)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  Build()
  local c = Settings.RegisterCanvasLayoutCategory(win, "MplusTips 알림")
  Settings.RegisterAddOnCategory(c)
  ns.alertCategory = c
end)
