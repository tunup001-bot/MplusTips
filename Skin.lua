local _, ns = ...

-- 한밤나는한방과 같은 색: 어두운 배경 + 금색 포인트
local Skin = {}
ns.Skin = Skin

function Skin.Fill(f, r, g, b, a, layer)
  local t = f:CreateTexture(nil, layer or "BACKGROUND")
  t:SetColorTexture(r, g, b, a)
  t:SetAllPoints()
  return t
end

function Skin.Edge(f, a)
  for _, p in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
    { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
    local t = f:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0.95, 0.68, 0.20, a)
    t:SetPoint(p[1])
    t:SetPoint(p[2])
    if p[1]:sub(1, 3) == p[2]:sub(1, 3) then t:SetHeight(1) else t:SetWidth(1) end
  end
end

function Skin.Button(parent, w, h)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h or 22)
  Skin.Fill(b, 0.16, 0.17, 0.19, 1)
  Skin.Fill(b, 0.95, 0.68, 0.20, 0.18, "HIGHLIGHT")
  b.sel = Skin.Fill(b, 0.95, 0.68, 0.20, 0.30, "ARTWORK")
  b.sel:Hide()
  b:SetNormalFontObject("GameFontHighlight")
  b:SetText(" ")
  return b
end
