local ADDON, ns = ...
local D = ns.dungeons
local DB

-- 기능 두 가지만: (1) 채팅 전송 버튼(Quick.lua)  (2) DBM/BigWigs 경고 상단 출력
local BACKDROP = {
  bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
}

local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[MplusTips]|r " .. msg) end

local function Clean(v)
  if issecretvalue and issecretvalue(v) then return nil end
  return v
end

local function SpellIcon(id)
  id = Clean(id)
  if type(id) ~= "number" or id <= 0 then return nil end
  if C_Spell and C_Spell.GetSpellTexture then return Clean(C_Spell.GetSpellTexture(id)) end
  if GetSpellTexture then return Clean(GetSpellTexture(id)) end
end

local function SpellNameOf(id)
  id = Clean(id)
  if type(id) ~= "number" or id <= 0 then return nil end
  if C_Spell and C_Spell.GetSpellName then return Clean(C_Spell.GetSpellName(id)) end
  if GetSpellInfo then return Clean((GetSpellInfo(id))) end
end

local function Squash(str) return (str:gsub("%s", "")) end

local toast = CreateFrame("Frame", "MplusTipsToast", UIParent, "BackdropTemplate")
toast:SetSize(360, 40)
toast:SetFrameStrata("DIALOG")
toast:SetBackdrop(BACKDROP)
toast:SetBackdropColor(0, 0, 0, 0.85)
toast:SetBackdropBorderColor(1, 0.82, 0, 1)
toast:Hide()
toast.text = toast:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
toast.text:SetPoint("TOPLEFT", 10, -8)
toast.text:SetWidth(340)
toast.text:SetJustifyH("LEFT")
toast.token = 0
toast:SetMovable(true)
if toast.SetDontSavePosition then toast:SetDontSavePosition(true) end
toast:RegisterForDrag("LeftButton")
toast:SetScript("OnDragStart", toast.StartMoving)
toast:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  DB.toastPos = { p, rp, x, y }
end)

local function OpenToast(text)
  ns.Place("warn", toast)
  toast.text:ClearAllPoints()
  toast.text:SetPoint("TOPLEFT", 8, -5)
  ns.Font(toast.text, 13)
  toast:SetBackdropColor(0, 0, 0, ns.Alpha())
  toast.text:SetWidth(ns.Cfg("warn").width - 16)
  toast.text:SetText(text)
  toast:SetHeight(toast.text:GetStringHeight() + 10)
  toast:Show()
  toast.token = toast.token + 1
end

local function ShowToast(t, icon)
  if toast.moving or DB.warnOff then return end
  local text = t[2]:gsub("<(.-)>", "|cffff66cc<%1>|r")
  if icon then text = "|T" .. icon .. ":16|t " .. text end
  OpenToast(text)
  ns.Sound("warn")
  local tok = toast.token
  C_Timer.After(DB.toastSecs or 6, function() if toast.token == tok then toast:Hide() end end)
end

local function Allowed() return true end

local SKILL_ALIAS = {
  ["귀청 터질듯한 비명"] = { "귀청이 터질 듯한 비명", "귀청이 터질듯한 비명" },
}

-- 공략 문구에서 스킬 이름(<...> 또는 "이름:" 앞부분)을 뽑아 목록을 만든다
-- 대상: 인벤 공략(Data.lua의 <스킬>)만. 간단공략(Brief.lua)은 알림과 별개
local function BuildSkillIndex()
  local idx, seen = {}, {}
  local function add(key, t)
    if not key then return end
    key = key:gsub("^%s+", ""):gsub("%s+$", "")
    key = key:gsub("%s*대상자$", ""):gsub("%s*대상$", "")
    if #key < 6 or seen[key] then return end   -- 한글 2자 이상
    seen[key] = true
    idx[#idx + 1] = { key = key, t = t }
  end
  local function scan(list)
    for _, t in ipairs(list or {}) do
      for name in t[2]:gmatch("<(.-)>") do add(name, t) end
    end
  end
  for _, k in ipairs(ns.order) do
    local d = D[k]
    scan(d.entry); scan(d.trash)
    for _, b in ipairs(d.bosses) do scan(b.tips) end
  end
  local n = #idx
  for i = 1, n do
    for _, alias in ipairs(SKILL_ALIAS[idx[i].key] or {}) do
      idx[#idx + 1] = { key = alias, t = idx[i].t }
    end
  end
  ns.skillIdx = idx
  ns.skillByKey = {}
  for _, e in ipairs(idx) do
    if not ns.skillByKey[e.key] then ns.skillByKey[e.key] = e end
  end
end

-- 스킬 ID를 이름으로 직접 연결 (로그로 확인된 것)
local DBM_SKILL_KEYS = {
  [385974] = "비전 보주", -- Vexamus: Arcane Orbs
  [386173] = "마나 폭탄", -- Vexamus: Mana Bombs
  [388537] = "비전 균열", -- Vexamus: Arcane Fissure
  [374341] = "마력 폭탄", -- Echo of Doragosa
  [388820] = "붙들기",    -- Echo of Doragosa
}
local KEY_IDS = {}
for id, name in pairs(DBM_SKILL_KEYS) do KEY_IDS[name] = id end

local function GoodIcon(v)
  v = Clean(v)
  if type(v) == "number" and v > 0 then return v end
  if type(v) == "string" and v ~= "" then return v end
  return nil
end

-- icon: 경고에 딸려 온 아이콘(있으면 기억해 두었다가 다음에도 사용)
-- 영문 경고 문구 -> 한글 스킬 (내장 목록 + /mpt alias 로 저장한 것)
local function NormEN(str) return (str:lower():gsub("[^%w]", "")) end

local aliasList
local function RebuildAliases()
  local seen, list = {}, {}
  local function add(n, key)
    if #n >= 5 and not seen[n] then seen[n] = true; list[#list + 1] = { n, key } end
  end
  for en, ko in pairs(ns.enAliases or {}) do add(NormEN(en), ko) end
  for n, ko in pairs(DB.alias or {}) do add(n, ko) end
  table.sort(list, function(x, y) if #x[1] ~= #y[1] then return #x[1] > #y[1] end return x[1] < y[1] end)
  aliasList = list
end

local function AliasKey(msg)
  if not aliasList then RebuildAliases() end
  local n = NormEN(msg)
  if #n < 5 then return nil end
  for _, a in ipairs(aliasList) do
    if n:find(a[1], 1, true) then return a[2] end
  end
end

local function Trigger(e, icon, force)
  icon = GoodIcon(icon)
  if icon then
    e.icon = icon
    DB.icons[e.key] = icon
  elseif not e.icon then
    e.icon = DB.icons[e.key] or SpellIcon(KEY_IDS[e.key])
  end
  local now = GetTime()
  if force or not e.last or now - e.last > 8 then
    e.last = now
    if force or Allowed(e.t[1]) then ShowToast(e.t, e.icon) end
  end
end

-- 경고 문구에서 스킬을 찾아 알림. 찾으면 그 항목을 돌려준다
local function MatchSkill(msg, icon)
  msg = Clean(msg)
  if type(msg) ~= "string" or not ns.skillIdx then return nil end
  local nmsg = Squash(msg)
  for _, e in ipairs(ns.skillIdx) do
    e.nkey = e.nkey or Squash(e.key)
    if nmsg:find(e.nkey, 1, true) then
      Trigger(e, icon)
      return e
    end
  end
  local key = AliasKey(msg)           -- 영문으로 뜬 경우
  local e = key and ns.skillByKey and ns.skillByKey[key]
  if e then
    Trigger(e, icon)
    return e
  end
  return nil
end

local function MatchSkillID(spellID, iconHint)
  spellID = Clean(spellID)
  if type(spellID) ~= "number" or not ns.skillIdx then return nil end
  local icon = SpellIcon(spellID) or iconHint
  local learned = DB.spellKeys[spellID]               -- 전에 인식해 둔 스킬ID
  local e = learned and ns.skillByKey and ns.skillByKey[learned]
  if e then Trigger(e, icon) return e end
  local directKey = DBM_SKILL_KEYS[spellID]
  if directKey then e = MatchSkill(directKey, icon) end
  local spellName = SpellNameOf(spellID)
  if spellName then e = MatchSkill(spellName, icon) or e end
  return e
end

-- 경고 하나를 처리: 못 찾으면 마지막 미매칭으로 기억 (/mpt alias 로 연결용)
local autoSeen
local function HandleWarning(spellId, icon, msg, others, announce)
  local hit
  if spellId and spellId > 0 then hit = MatchSkillID(spellId, icon) end
  if type(msg) == "string" then hit = MatchSkill(msg, icon) or hit end
  for _, v in ipairs(others) do
    if type(v) == "string" then hit = MatchSkill(v, icon) or hit
    elseif type(v) == "number" and v ~= spellId then hit = MatchSkillID(v) or hit end
  end
  if hit then
    -- 문구/이름으로 알아본 스킬은 스킬ID도 기억해 두면 다음부터 언어와 상관없이 인식
    if spellId and spellId > 0 and not DB.spellKeys[spellId] then DB.spellKeys[spellId] = hit.key end
  elseif announce and type(msg) == "string" then
    -- 공략에 없는 경고: 입력 없이 DBM/BigWigs 이름 그대로 상단에 알림
    local name = msg:gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%s*%(%d+%)", "")
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    local now = GetTime()
    autoSeen = autoSeen or {}
    if name ~= "" and (not autoSeen[name] or now - autoSeen[name] > 8) then
      autoSeen[name] = now
      ShowToast({ "A", "<" .. name .. "> 주의" }, GoodIcon(icon))
    end
  end
  if not hit and ((spellId and spellId > 0) or (type(msg) == "string" and #NormEN(msg) >= 5)) then
    ns.lastMiss = { t = GetTime(), id = (spellId and spellId > 0) and spellId or nil,
                    msg = type(msg) == "string" and msg or nil, name = spellId and SpellNameOf(spellId) or nil }
  end
end

local function BossModActive()
  return DB.dbm and IsInInstance()
end

local function HookDBM()
  if ns.dbmHooked then return end
  if not (DBM and DBM.RegisterCallback) then return end
  ns.dbmHooked = true
  local function handler(ev, ...)
    if not BossModActive() then return end
    local icon, spellId, msg
    if ev == "DBM_Announce" then
      local m, i, _, sid = ...            -- 문구, 아이콘, 종류, 스킬ID
      msg, icon, spellId = m, i, sid
    elseif ev == "DBM_TimerStart" then
      local _, m, _, i, _, sid = ...      -- id, 문구, 시간, 아이콘, 종류, 스킬ID
      msg, icon, spellId = m, i, sid
    end
    icon = GoodIcon(icon)
    spellId = tonumber(Clean(spellId))
    msg = Clean(msg)
    local others = {}
    for i = 1, select("#", ...) do
      local v = Clean((select(i, ...)))
      if v ~= nil and v ~= msg then others[#others + 1] = v end
    end
    HandleWarning(spellId, icon, msg, others, ev == "DBM_Announce")
  end
  DBM:RegisterCallback("DBM_Announce", handler)
  DBM:RegisterCallback("DBM_TimerStart", handler)
end

local function HookBigWigs()
  if ns.bwHooked then return end
  local L = BigWigsLoader
  if not (L and L.RegisterMessage) then return end
  ns.bwHooked = true
  local owner = {}
  local function handler(ev, ...)
    if not BossModActive() then return end
    local _, key, text, _, icon = ...     -- 모듈, 키(스킬ID), 문구, 색/시간, 아이콘
    icon = GoodIcon(icon)
    local spellId = (type(key) == "number" and key > 0) and key or nil
    text = Clean(text)
    local others = {}
    for i = 1, select("#", ...) do
      local v = Clean((select(i, ...)))
      if v ~= nil and v ~= text and v ~= key then others[#others + 1] = v end
    end
    HandleWarning(spellId, icon, text, others, ev == "BigWigs_Message")
  end
  L.RegisterMessage(owner, "BigWigs_Message", handler)
  L.RegisterMessage(owner, "BigWigs_StartBar", handler)
end

local function HookBossMods()
  HookDBM()
  HookBigWigs()
end

-- 게임이 영어로 띄우는 보스 시전 알림("... begins casting [Radiant Flare]!")을
-- 스킬ID로 찾아 클라이언트의 한글 이름으로 상단에 다시 알림 (야외 보스 포함)
do
  local last = {}
  local ef = CreateFrame("Frame")
  ef:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
  ef:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")
  ef:SetScript("OnEvent", function(_, _, raw)
    if not DB or not DB.dbm then return end
    local msg = Clean(raw)               -- 비밀값이면 nil
    if type(msg) ~= "string" then return end
    local id = tonumber(msg:match("|Hspell:(%d+)"))
    if not id or not msg:find("begins casting", 1, true) then return end
    local now = GetTime()
    if last[id] and now - last[id] < 5 then return end
    last[id] = now
    if MatchSkillID(id) then return end  -- 공략에 있는 스킬은 설명까지 표시
    local name = SpellNameOf(id)
    if name then ShowToast({ "A", "<" .. name .. "> 시전" }, SpellIcon(id)) end
  end)
end

-- 보스 판별 -> 전송 버튼 내용 교체 (전투 중이면 Quick.lua 가 전투 후에 적용)
local killed, runID = {}, nil

local function DungeonKey()
  local name, itype, _, _, _, _, _, instID = GetInstanceInfo()
  if itype ~= "party" then return nil end
  local key = ns.idMap[instID]
  if not key and name then
    for _, k in ipairs(ns.order) do
      for _, m in ipairs(D[k].match) do
        if name:find(m, 1, true) then return k, instID end
      end
    end
  end
  return key, instID
end

local function BossIndexFor(key, encID, encName)
  local d = D[key]
  local idx
  local saved = DB.boss[encID]
  if saved then
    local k, i = saved:match("^(%a+):(%d+)$")
    if k == key then idx = tonumber(i) end
  end
  if not idx and encName then
    local ln = encName:lower()
    for i, b in ipairs(d.bosses) do
      for _, m in ipairs(b.match) do
        if ln:find(m:lower(), 1, true) then idx = i break end
      end
      if idx then break end
    end
    if idx then DB.boss[encID] = key .. ":" .. idx end
  end
  return idx
end

-- force=false: 같은 던전에 10분 안에 다시 들어오면(리로드 등) 팝업을 생략

local function Load(page)
  local key, instID = DungeonKey()
  if not key then return end
  if runID ~= instID then runID, killed = instID, {} end
  if not page then
    for i = 1, #D[key].bosses do
      if not killed[i] then page = i break end
    end
  end
  if page then ns.QuickLoad(key, page) end
end

local f = CreateFrame("Frame")
for _, ev in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "CHALLENGE_MODE_START", "ENCOUNTER_START", "ENCOUNTER_END" }) do
  f:RegisterEvent(ev)
end
f:SetScript("OnEvent", function(_, ev, a1, a2, _, _, a5)
  if ev == "ADDON_LOADED" then
    if a1 ~= ADDON then return end
    MplusTipsDB = MplusTipsDB or {}
    DB = MplusTipsDB
    DB.boss = DB.boss or {}
    DB.icons = DB.icons or {}
    DB.alias = DB.alias or {}
    DB.spellKeys = DB.spellKeys or {}
    DB.toastPos = DB.toastPos or { "TOP", "TOP", 0, -100 }
    if DB.dbm == nil then DB.dbm = true end
    DB.log = false
  elseif ev == "PLAYER_LOGIN" then
    BuildSkillIndex()
    HookBossMods()
    C_Timer.After(5, HookBossMods)
  elseif ev == "PLAYER_ENTERING_WORLD" then
    HookBossMods()
    C_Timer.After(3, function() Load() end)
  elseif ev == "CHALLENGE_MODE_START" then
    killed = {}
    C_Timer.After(1, function() Load() end)
  else
    if ev == "ENCOUNTER_END" then ns.BossPanel(nil) end
    local key = DungeonKey()
    if not key then return end
    local idx = BossIndexFor(key, a1, a2)
    if ev == "ENCOUNTER_START" then ns.BossPanel(idx and D[key].bosses[idx]) end
    if ev == "ENCOUNTER_START" then
      if idx then Load(idx) end
    elseif a5 == 1 then
      if idx then killed[idx] = true end
      C_Timer.After(2, function() Load() end)
    end
  end
end)

ns.Print = Print
ns.S = function() return DB end
ns.BACKDROP = BACKDROP
ns.cmds = {}

SLASH_MPLUSTIPS1 = "/mpt"
SLASH_MPLUSTIPS2 = "/쐐기팁"
SLASH_MPLUSTIPS3 = "/ㅡㅔㅅ"
function ns.ToastMove()
  toast.moving = not toast.moving
  toast:EnableMouse(toast.moving)
  if toast.moving then OpenToast("드래그해서 옮긴 뒤 버튼을 다시 누르세요") else toast:Hide() end
end

function ns.HidePreview()
  if not toast.moving then toast:Hide() end
end

function ns.Preview()
  if toast.moving then OpenToast("드래그해서 옮긴 뒤 버튼을 다시 누르세요")
  else ShowToast({ "A", "<마력 폭탄> 대상자는 외곽에서 해제 받기" }) end
end

SlashCmdList["MPLUSTIPS"] = function(msg)
  local cmd = (msg or ""):lower():match("^(%S*)")
  if cmd == "bar" then ns.cmds.bar()
  elseif cmd == "keys" then ns.keys.window()
  elseif cmd == "test" then ns.keys.preview()
  else ns.Options() end
end
