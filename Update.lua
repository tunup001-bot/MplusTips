local _, ns = ...

-- 새 버전을 낼 때: TOC 의 Version 과 아래 VERSION, NOTES 를 같이 바꿀 것
local VERSION = "5.9"
local NOTES = [[
- 보르다자 영혼 흡수, 락툴 정신 파괴 기믹 연결
- 상단 표시 크기를 줄이고 여백 정리
- 표시별 크기, 너비, 위치, 경고음 설정 추가
- 탱커 대상 표시 켜기/끄기 추가
]]
local URL = "https://github.com/tunup001-bot/MplusTips"
local PREFIX, lastSent, told = "MPTVER", 0, false
local frame

local function Show()
  if not frame then
    frame = CreateFrame("Frame", nil, UIParent, "BasicFrameTemplateWithInset")
    frame:SetSize(420, 220)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOP", 0, -5)
    title:SetText("MplusTips " .. VERSION .. " 업데이트")
    local body = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    body:SetPoint("TOPLEFT", 16, -36)
    body:SetPoint("TOPRIGHT", -16, -36)
    body:SetJustifyH("LEFT")
    body:SetSpacing(5)
    body:SetText(NOTES)
  end
  frame:Show()
end

local function Num(v)
  local a, b = tostring(v):match("^(%d+)%.(%d+)$")
  return a and (a * 1000 + b) or 0
end

local function Send()
  if GetTime() - lastSent < 30 then return end
  lastSent = GetTime()
  if IsInGuild() then pcall(C_ChatInfo.SendAddonMessage, PREFIX, VERSION, "GUILD") end
  if IsInGroup(LE_PARTY_CATEGORY_HOME) then pcall(C_ChatInfo.SendAddonMessage, PREFIX, VERSION, "PARTY") end
end

C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("CHAT_MSG_ADDON")
f:SetScript("OnEvent", function(_, event, prefix, msg)
  if event == "PLAYER_LOGIN" then
    C_Timer.After(6, function()
      local db = ns.S()
      if db and db.seenVersion ~= VERSION then
        db.seenVersion = VERSION
        Show()
      end
      Send()
    end)
  elseif event == "GROUP_ROSTER_UPDATE" then
    Send()
  elseif not told and not (issecretvalue and (issecretvalue(prefix) or issecretvalue(msg)))
    and prefix == PREFIX and Num(msg) > Num(VERSION) then
    told = true
    ns.Print("새 버전 " .. msg .. " 이 있습니다. 게임 종료 후 업데이트하세요: " .. URL)
  end
end)
