local _, ns = ...

-- 보스전 동안 그 보스의 기믹 전체를 띄운다 (스킬 이름이 비밀값이어도 나온다)
local box = CreateFrame("Frame", "MplusTipsBoss", UIParent, "BackdropTemplate")
box:SetWidth(360)
box:SetBackdrop(ns.BACKDROP)
box:SetBackdropColor(0, 0, 0, 0.8)
box:SetBackdropBorderColor(1, 0.82, 0, 1)
box:SetMovable(true)
if box.SetDontSavePosition then box:SetDontSavePosition(true) end
box:SetClampedToScreen(true)
box:EnableMouse(true)
box:RegisterForDrag("LeftButton")
box:SetScript("OnDragStart", box.StartMoving)
box:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  ns.S().bossPos = { p, rp, x, y }
end)
box:Hide()

local text = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
text:SetPoint("TOPLEFT", 8, -8)
text:SetWidth(344)
text:SetJustifyH("LEFT")
text:SetSpacing(4)

function ns.BossPanel(boss)
  ns.curBoss = boss
  local db = ns.S()
  if not boss or not db or not db.dbm or db.panelOff then box:Hide() return end
  local font, _, flags = GameFontHighlight:GetFont()
  text:SetFont(font, db.panelFont or 12, flags)
  box:SetBackdropColor(0, 0, 0, db.panelAlpha or 0.8)
  local lines = { "|cffffd100" .. boss.name .. "|r" }
  for _, t in ipairs(boss.tips) do
    lines[#lines + 1] = "- " .. t[2]:gsub("<(.-)>", "|cffff66cc<%1>|r")
  end
  text:SetText(table.concat(lines, "\n"))
  box:SetHeight(text:GetStringHeight() + 16)
  local p = db.bossPos
  box:ClearAllPoints()
  if p then box:SetPoint(p[1], UIParent, p[2], p[3], p[4])
  else box:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120) end
  box:Show()
end

-- 설정을 바꾸면 떠 있는 창도 바로 반영
function ns.RefreshPanel() ns.BossPanel(ns.curBoss) end

-- /mptboss 벡사무스 : 던전 밖에서 보스 기믹 창 확인 (다시 입력하면 닫힘)
SLASH_MPTBOSS1 = "/mptboss"
SlashCmdList.MPTBOSS = function(msg)
  if box:IsShown() then ns.BossPanel(nil) return end
  local want = strtrim(msg or ""):lower()
  if want == "" then want = "벡사무스" end
  local db = ns.S()
  if not db.dbm or db.panelOff then
    ns.Print("설정에서 '보스 경고 / 기믹 창' 또는 '보스 기믹 창'이 꺼져 있습니다.")
    return
  end
  for _, d in pairs(ns.dungeons) do
    for _, b in ipairs(d.bosses) do
      for _, m in ipairs(b.match) do
        if m:lower():find(want, 1, true) then ns.BossPanel(b) return end
      end
    end
  end
  ns.Print("보스를 찾지 못했습니다: " .. want)
end
