local _, ns = ...

local b = CreateFrame("Button", "MplusTipsMinimap", Minimap)
b:SetSize(31, 31)
b:SetFrameStrata("MEDIUM")
b:SetFrameLevel(8)
b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
b:RegisterForDrag("LeftButton")
b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local icon = b:CreateTexture(nil, "BACKGROUND")
icon:SetTexture("Interface\\Icons\\INV_Relics_Hourglass")
icon:SetSize(20, 20)
icon:SetPoint("CENTER")
local ring = b:CreateTexture(nil, "OVERLAY")
ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
ring:SetSize(53, 53)
ring:SetPoint("TOPLEFT")

function ns.MinimapRefresh()
  local db = ns.S()
  if not db then return end
  local a = math.rad(db.minimapAngle or 200)
  local r = Minimap:GetWidth() / 2 + 8
  b:ClearAllPoints()
  b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
  b:SetShown(not db.minimapOff)
end

local function Drag()
  local mx, my = Minimap:GetCenter()
  local x, y = GetCursorPosition()
  local s = Minimap:GetEffectiveScale()
  ns.S().minimapAngle = math.deg(math.atan2(y / s - my, x / s - mx))
  ns.MinimapRefresh()
end
b:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", Drag) end)
b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
b:SetScript("OnClick", function(_, button)
  if button == "RightButton" then ns.OpenEditor() else ns.Options() end
end)
b:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine("MplusTips")
  GameTooltip:AddLine("왼쪽: 설정 / 오른쪽: 기믹 편집 / 끌기: 이동", 1, 1, 1)
  GameTooltip:Show()
end)
b:SetScript("OnLeave", function() GameTooltip:Hide() end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() ns.MinimapRefresh() end)
