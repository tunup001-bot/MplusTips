local _, ns = ...

-- 상단 표시 3종의 크기/너비/위치/소리 설정
local KEYS = {
  { "line",   "타임라인 스킬", y = -100, sound = 0 },
  { "target", "대상자 표시",   y = -250, sound = 0 },
  { "warn",   "경고 문구",     y = -310, sound = 1 },
}
local RW = SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959
local ALARM = SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3 or 12889
local SOUNDS = {
  { "공격대 경보", RW },
  { "준비 확인",   SOUNDKIT and SOUNDKIT.READY_CHECK or 8960 },
  { "자명종",      ALARM },
  { "경보 3연타",  RW, times = 3 },
  { "직접 입력" },
  { "자명종 3연타", ALARM, times = 3 },
  { "보스 경고",   SOUNDKIT and SOUNDKIT.RAID_BOSS_EMOTE_WARNING or 12197 },
  { "음성: 조심",  say = "조심!" },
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

-- 글자 두께: 0 보통, 1 굵게, 2 아주 굵게 (외곽선으로 두껍게 보이게 함)
function ns.Font(fs, size)
  local flags = ({ [0] = "", "OUTLINE", "THICKOUTLINE" })[ns.S().bold or 1]
  fs:SetFont(STANDARD_TEXT_FONT, size, flags)
end
function ns.Alpha() return ns.S().bgAlpha or 0.8 end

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
  if c.sound > #SOUNDS then c.sound = 1 end
  local s = SOUNDS[c.sound]
  if not s then return end
  if s.say then ns.Speak(s.say) return end
  if s[2] then
    for i = 0, (s.times or 1) - 1 do
      C_Timer.After(i * 0.4, function() PlaySound(s[2], "Master") end)
    end
    return
  end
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
    if k[1] == "line" and ns.LineSample then
      ns.LineSample(on)   -- 실제 모양 그대로 보여주고 끌어서 옮긴다
    else
      movers[k[1]] = movers[k[1]] or Mover(k)
      ns.Place(k[1], movers[k[1]])
      movers[k[1]]:SetShown(on)
    end
  end
end

function ns.ToastMove() ShowMovers(not moving) end
function ns.HideMovers() if moving then ShowMovers(false) end end

ns.KEYS, ns.SOUNDS = KEYS, SOUNDS
function ns.RefreshMovers() if moving then ShowMovers(true) end end
