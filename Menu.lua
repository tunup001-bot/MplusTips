local _, ns = ...

-- 펼침 목록. items = { { text=, pick=함수, play=함수(선택) }, ... }
local menu, shade
local rows = {}

function ns.MenuClose()
  if menu then menu:Hide() shade:Hide() end
end

local function Build()
  shade = CreateFrame("Button", nil, UIParent) -- 바깥을 누르면 닫힘
  shade:SetAllPoints(UIParent)
  shade:SetFrameStrata("FULLSCREEN")
  shade:SetScript("OnClick", ns.MenuClose)
  menu = CreateFrame("Frame", "MplusTipsMenu", UIParent, "BackdropTemplate")
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetBackdrop(ns.BACKDROP)
  menu:SetBackdropColor(0.05, 0.05, 0.05, 0.98)
  menu:SetBackdropBorderColor(1, 0.82, 0, 1)
  menu:SetClampedToScreen(true)
  menu:EnableMouse(true)
  menu:SetScript("OnHide", function() shade:Hide() end)
  tinsert(UISpecialFrames, "MplusTipsMenu")
end

local function Row(i)
  local r = CreateFrame("Button", nil, menu)
  r:SetHeight(20)
  r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.text:SetPoint("LEFT", 6, 0)
  r.text:SetPoint("RIGHT", -52, 0)
  r.text:SetHeight(12)
  r.text:SetJustifyH("LEFT")
  r.play = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
  r.play:SetSize(44, 18)
  r.play:SetPoint("RIGHT", -2, 0)
  r.play:SetText("듣기")
  r:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20)
  rows[i] = r
  return r
end

function ns.Menu(anchor, width, items, current)
  if not menu then Build() end
  for i, it in ipairs(items) do
    local r = rows[i] or Row(i)
    r:SetWidth(width - 8)
    r.text:SetText((i == current and "|cffffd100> " or "") .. it.text)
    r:SetScript("OnClick", function() ns.MenuClose() it.pick() end)
    r.play:SetShown(it.play ~= nil)
    r.play:SetScript("OnClick", it.play)
    r:Show()
  end
  for i = #items + 1, #rows do rows[i]:Hide() end
  menu:SetSize(width, #items * 20 + 8)
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
  shade:Show()
  menu:Show()
end
