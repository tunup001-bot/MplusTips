local _, ns = ...
local win, category, rows = nil, nil, {}

local function Pct(v) return math.floor(v * 100 + 0.5) .. "%" end
local function Clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function Update() for _, r in ipairs(rows) do r() end end
local function K() return ns.S().keys or {} end

local function Button(text, w, x, y, fn)
  local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  b:SetSize(w, 24)
  b:SetPoint("TOPLEFT", x, y)
  b:SetText(text)
  b:SetScript("OnClick", function() fn() Update() end)
  return b
end

local function Text(text, x, y, font)
  local l = win:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
  l:SetPoint("TOPLEFT", x, y - 5)
  l:SetText(text)
  return l
end

local function Toggle(text, x, y, get, fn)
  Text(text, x, y)
  local b = Button("", 80, x + 170, y, fn)
  rows[#rows + 1] = function() b:SetText(get() and "켜짐" or "꺼짐") end
end

local function Number(text, x, y, get, fn)
  Text(text, x, y)
  Button("-", 26, x + 150, y, function() fn(-1) end)
  local v = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  v:SetPoint("TOP", win, "TOPLEFT", x + 210, y - 5)
  Button("+", 26, x + 244, y, function() fn(1) end)
  rows[#rows + 1] = function() v:SetText(get()) end
end

local function KeyToggle(text, y, key)
  Toggle(text, 320, y, function() return K()[key] end, function() K()[key] = not K()[key] end)
end

local function EditBox(text, y, key)
  Text(text, 16, y)
  local e = CreateFrame("EditBox", nil, win, "InputBoxTemplate")
  e:SetSize(380, 20)
  e:SetPoint("TOPLEFT", 200, y - 2)
  e:SetAutoFocus(false)
  e:SetScript("OnTextChanged", function(self, user) if user then K()[key] = self:GetText() end end)
  rows[#rows + 1] = function() if not e:HasFocus() then e:SetText(K()[key] or "") e:SetCursorPosition(0) end end
end

local function Build()
  local db = ns.S()
  win = CreateFrame("Frame", "MplusTipsOptions")
  win:Hide()
  Text("MplusTips 설정", 16, -10, "GameFontNormalLarge")

  Text("전송 버튼 / 보스 경고", 16, -44, "GameFontNormal")
  Toggle("전송 버튼 창", 16, -68, function() return ns.QuickShown() end, function() ns.cmds.bar() end)
  Number("버튼 창 크기", 16, -98, function() return Pct(db.quickScale or 1) end, function(d)
    db.quickScale = Clamp((db.quickScale or 1) + d * 0.1, 0.6, 2)
    ns.QuickRefresh()
  end)
  Toggle("DBM/BigWigs 경고", 16, -128, function() return db.dbm end, function() db.dbm = not db.dbm end)
  Number("경고 크기", 16, -158, function() return Pct(db.toastScale or 1.3) end, function(d)
    db.toastScale = Clamp((db.toastScale or 1.3) + d * 0.1, 0.7, 2.5)
    ns.Preview()
  end)
  Number("경고 표시 시간", 16, -188, function() return (db.toastSecs or 6) .. "초" end, function(d)
    db.toastSecs = Clamp((db.toastSecs or 6) + d, 2, 15)
  end)
  Button("경고 위치 옮기기/저장", 160, 16, -224, function() ns.ToastMove() end)
  Button("미리보기", 90, 180, -224, function() ns.Preview() ns.QuickPreview() end)

  Toggle("!keys 명령", 16, -262, function() return K().keysCommand ~= false end, function() K().keysCommand = K().keysCommand == false end)
  Toggle("파티원 !keys에도 응답", 16, -292, function() return K().keysForOthers end, function() K().keysForOthers = not K().keysForOthers end)

  Text("파티 쐐기돌 목록", 320, -44, "GameFontNormal")
  Toggle("목록 표시", 320, -68, function() return not K().off end, function() K().off = not K().off ns.keys.apply() end)
  Toggle("목록 위치 잠금", 320, -98, function() return K().locked end, function() K().locked = not K().locked ns.keys.apply() end)
  Number("아이콘 크기", 320, -128, function() return K().iconSize or 28 end, function(d)
    K().iconSize = Clamp((K().iconSize or 28) + d * 2, 16, 48)
    ns.keys.apply()
  end)
  Number("글꼴 크기", 320, -158, function() return K().fontSize or 12 end, function(d)
    K().fontSize = Clamp((K().fontSize or 12) + d, 8, 24)
    ns.keys.apply()
  end)
  KeyToggle("쐐기돌 자동 삽입", -188, "autoSlotKeystone")
  KeyToggle("키 교체 알림", -218, "autoAnnounceReroll")
  KeyToggle("순간이동 파티 알림", -248, "enableTeleportAnnounce")
  Toggle("  시전 시작 때", 320, -278, function() return K().announceOnStart end, function()
    K().announceOnStart = not K().announceOnStart
    if not K().announceOnStart then K().announceOnSuccess = true end
  end)
  Toggle("  시전 완료 때", 320, -308, function() return K().announceOnSuccess end, function()
    K().announceOnSuccess = not K().announceOnSuccess
    if not K().announceOnSuccess then K().announceOnStart = true end
  end)
  Button("목록 미리보기", 120, 320, -342, function() ns.keys.preview() end)
  Button("길드/친구 창", 120, 444, -342, function() ns.keys.window() end)

  Text("순간이동 알림 문구  ([spell] [dungeon], 비우면 기본 문구)", 16, -382, "GameFontNormal")
  EditBox("시전 시작 문구", -406, "portalMessageStart")
  EditBox("시전 완료 문구", -432, "portalMessageSuccess")

  Button("위치 초기화 (전체)", 160, 16, -470, function()
    db.toastPos = { "TOP", "TOP", 0, -100 }
    db.quickPos = nil
    ns.QuickRefresh()
    ns.keys.reset()
  end)
  win:SetScript("OnShow", Update)
end

-- 게임 설정 > 애드온 목록에 등록
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  Build()
  category = Settings.RegisterCanvasLayoutCategory(win, "MplusTips")
  Settings.RegisterAddOnCategory(category)
end)

function ns.Options()
  if InCombatLockdown() then ns.Print("설정창은 전투 후에 열 수 있습니다.") return end
  if category then Settings.OpenToCategory(category:GetID()) end
end

function MplusTips_Options() ns.Options() end
