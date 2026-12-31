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
  { "알람 1", SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_1 or 18871 },
  { "알람 2", SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_2 or 12867 },
  { "귓속말", SOUNDKIT and SOUNDKIT.TELL_MESSAGE or 3081 },
  { "보스 귓속말", SOUNDKIT and SOUNDKIT.UI_RAID_BOSS_WHISPER_WARNING or 37666 },
  { "퀘스트 완료", SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE or 878 },
  { "전장 입장", SOUNDKIT and SOUNDKIT.PVP_THROUGH_QUEUE or 8459 },
  { "파티 초대", SOUNDKIT and SOUNDKIT.IG_PLAYER_INVITE or 880 },
  { "배틀넷 알림", SOUNDKIT and SOUNDKIT.UI_BNET_TOAST or 18019 },
  { "획득 알림", SOUNDKIT and SOUNDKIT.UI_EPICLOOT_TOAST or 31578 },
  { "전설 획득", SOUNDKIT and SOUNDKIT.UI_LEGENDARY_LOOT_TOAST or 63971 },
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
function ns.HideMovers() if moving then ShowMovers(false) end end

ns.KEYS, ns.SOUNDS = KEYS, SOUNDS
function ns.RefreshMovers() if moving then ShowMovers(true) end end
