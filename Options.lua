local _, ns = ...

-- 설정창 하나에 탭 4개
local win, category, page, y
local WIDTH, HEIGHT = 720, 560
local pages, tabs, rows = {}, {}, {}

local function Clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function Pct(v) return math.floor(v * 100 + 0.5) .. "%" end
local function OnOff(v) return v and "|cff40ff40켜짐|r" or "|cff999999꺼짐|r" end
local function K() local db = ns.S() db.keys = db.keys or {} return db.keys end
local function Update() for _, r in ipairs(rows) do r() end end

local function Text(text, x, dy, font, parent)
  local l = (parent or page):CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
  l:SetPoint("TOPLEFT", x, dy)
  l:SetText(text)
  return l
end

local function Button(text, w, x, dy, fn, parent)
  local b = ns.Skin.Button(parent or page, w)
  b:SetPoint("TOPLEFT", x, dy)
  b:SetText(text)
  b:SetScript("OnClick", function() fn() Update() ns.RefreshMovers() end)
  return b
end

-- 제목 + 가로줄
local function Header(text)
  y = y - 8
  Text(text, 16, y, "GameFontNormal")
  local line = page:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(0.95, 0.68, 0.20, 0.35)
  line:SetSize(540, 1)
  line:SetPoint("TOPLEFT", 16, y - 16)
  y = y - 24
end

-- 왼쪽 이름, 오른쪽 조작 (한 줄)
local function Label(text) Text(text, 24, y - 5) end

local function Toggle(text, get, fn)
  Label(text)
  local b = Button("", 100, 260, y, fn)
  rows[#rows + 1] = function() b:SetText(OnOff(get())) end
  y = y - 26
end

local function Number(text, get, fn)
  Label(text)
  Button("-", 26, 260, y, function() fn(-1) end)
  local v = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  v:SetPoint("TOP", page, "TOPLEFT", 310, y - 5)
  Button("+", 26, 334, y, function() fn(1) end)
  rows[#rows + 1] = function() v:SetText(get()) end
  y = y - 26
end

local function Input(w, x, get, set)
  local e = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
  e:SetSize(w, 20)
  e:SetPoint("TOPLEFT", x, y - 1)
  e:SetAutoFocus(false)
  e:SetScript("OnTextChanged", function(self, user) if user then set(self:GetText()) end end)
  rows[#rows + 1] = function() if not e:HasFocus() then e:SetText(get() or "") e:SetCursorPosition(0) end end
end

local function General()
  local db = ns.S()
  Header("보스 알림")
  Toggle("보스 경고 / 기믹 창", function() return db.dbm end, function() db.dbm = not db.dbm end)
  Number("경고 표시 시간", function() return (db.toastSecs or 6) .. "초" end,
    function(d) db.toastSecs = Clamp((db.toastSecs or 6) + d, 2, 15) end)
  Number("시전 몇 초 전 표시", function() return (db.lead or 5) .. "초" end,
    function(d) db.lead = Clamp((db.lead or 5) + d, 3, 10) end)
  Toggle("탱커 대상도 표시", function() return db.showTankTarget end,
    function() db.showTankTarget = not db.showTankTarget end)
  Toggle("기본 타임라인 숨김", function() return db.hideTimeline end, function()
    db.hideTimeline = not db.hideTimeline
    if ns.ApplyTimelineHide then ns.ApplyTimelineHide() end
  end)
  Header("파티 채팅 전송 버튼")
  Toggle("전송 버튼 창", function() return ns.QuickShown() end, function() ns.cmds.bar() end)
  Number("버튼 창 크기", function() return Pct(db.quickScale or 1) end, function(d)
    db.quickScale = Clamp((db.quickScale or 1) + d * 0.1, 0.6, 2)
    ns.QuickRefresh()
  end)
  Toggle("미니맵 버튼", function() return not db.minimapOff end, function()
    db.minimapOff = not db.minimapOff
    ns.MinimapRefresh()
  end)
  Header("도구")
  Button("스킬 기믹 편집", 130, 24, y, function() ns.OpenEditor() end)
  local pv
  pv = Button("미리보기", 130, 160, y, function() ns.SetPreview(not ns.previewing) end)
  function ns.SetPreview(on)
    ns.previewing = on
    pv.sel:SetShown(on)
    if on then ns.Preview() ns.QuickPreview()
    else ns.HidePreview() ns.QuickPreviewOff() end
  end
  Button("위치 옮기기/저장", 130, 296, y, function() ns.ToastMove() end)
  Button("위치 초기화", 130, 432, y, function()
    db.ui, db.quickPos, db.bossPos = nil, nil, nil
    ns.QuickRefresh()
    ns.keys.reset()
  end)
end

local function Alerts()
  Header("공통 모양")
  Number("배경 진하기", function() return Pct(ns.Alpha()) end,
    function(d) ns.S().bgAlpha = Clamp(ns.Alpha() + d * 0.1, 0, 1) ns.RefreshMovers() end)
  Number("글자 두께", function() return ({ [0] = "보통", "굵게", "더 굵게" })[ns.S().bold or 1] end,
    function(d) ns.S().bold = Clamp((ns.S().bold or 1) + d, 0, 2) ns.RefreshMovers() end)
  for _, k in ipairs(ns.KEYS) do
    local key = k[1]
    local function C() return ns.Cfg(key) end
    Header(k[2])
    local flag = ({ line = "lineOff", target = "targetOff", warn = "warnOff", boss = "panelOff" })[key]
    if flag then
      Toggle("표시", function() return not ns.S()[flag] end, function()
        ns.S()[flag] = not ns.S()[flag]
        if key == "boss" then ns.RefreshPanel() end
      end)
    end
    Number("크기", function() return Pct(C().scale) end,
      function(d) C().scale = Clamp(C().scale + d * 0.1, 0.5, 2) ns.RefreshMovers() end)
    Number("너비", function() return C().width end,
      function(d) C().width = Clamp(C().width + d * 20, 180, 480) ns.RefreshMovers() end)
    Label("경고음")
    local s
    s = Button("", 100, 260, y, function()
      local items = {}
      local function Add(n, name)
        items[#items + 1] = {
          text = name,
          pick = function() C().sound = n ns.Sound(key) Update() end,
          play = n > 0 and function()
            local old = C().sound
            C().sound = n
            ns.Sound(key)
            C().sound = old
          end or nil,
        }
      end
      for n, snd in ipairs(ns.SOUNDS) do Add(n, snd[1]) end
      Add(0, "끄기")
      local cur = C().sound
      ns.Menu(s, 200, items, cur == 0 and #items or cur)
    end)
    Button("듣기", 50, 364, y, function() ns.Sound(key) end)
    Input(130, 426, function() return C().custom end, function(v) C().custom = v end)
    rows[#rows + 1] = function()
      local snd = ns.SOUNDS[C().sound]
      s:SetText(snd and snd[1] or "끄기")
    end
    y = y - 26
  end
  Text("오른쪽 칸: '직접 입력'일 때 소리 번호 또는 파일 경로", 24, y - 6, "GameFontDisableSmall")
end

local function Keys()
  Header("파티 쐐기돌 목록")
  Toggle("목록 표시", function() return not K().off end, function() K().off = not K().off ns.keys.apply() end)
  Toggle("목록 위치 잠금", function() return K().locked end, function() K().locked = not K().locked ns.keys.apply() end)
  Number("아이콘 크기", function() return K().iconSize or 28 end,
    function(d) K().iconSize = Clamp((K().iconSize or 28) + d * 2, 16, 48) ns.keys.apply() end)
  Number("글꼴 크기", function() return K().fontSize or 12 end,
    function(d) K().fontSize = Clamp((K().fontSize or 12) + d, 8, 24) ns.keys.apply() end)
  Header("쐐기돌")
  Toggle("쐐기돌 자동 삽입", function() return K().autoSlotKeystone end,
    function() K().autoSlotKeystone = not K().autoSlotKeystone end)
  Toggle("키 교체 알림", function() return K().autoAnnounceReroll end,
    function() K().autoAnnounceReroll = not K().autoAnnounceReroll end)
  Toggle("!keys 명령", function() return K().keysCommand ~= false end,
    function() K().keysCommand = K().keysCommand == false end)
  Toggle("파티원 !keys에도 응답", function() return K().keysForOthers end,
    function() K().keysForOthers = not K().keysForOthers end)
  y = y - 8
  Button("목록 미리보기", 130, 24, y, function() ns.keys.preview() end)
  Button("길드/친구 창", 130, 160, y, function() ns.keys.window() end)
end

local function Teleport()
  Header("순간이동 파티 알림")
  Toggle("알림 사용", function() return K().enableTeleportAnnounce end,
    function() K().enableTeleportAnnounce = not K().enableTeleportAnnounce end)
  Toggle("시전 시작 때", function() return K().announceOnStart end, function()
    K().announceOnStart = not K().announceOnStart
    if not K().announceOnStart then K().announceOnSuccess = true end
  end)
  Toggle("시전 완료 때", function() return K().announceOnSuccess end, function()
    K().announceOnSuccess = not K().announceOnSuccess
    if not K().announceOnSuccess then K().announceOnStart = true end
  end)
  Header("알림 문구  ([spell] [dungeon], 비우면 기본 문구)")
  for _, v in ipairs({ { "시전 시작 문구", "portalMessageStart" }, { "시전 완료 문구", "portalMessageSuccess" } }) do
    Label(v[1])
    Input(390, 160, function() return K()[v[2]] end, function(t) K()[v[2]] = t end)
    y = y - 28
  end
end

local function Extra()
  local db = ns.S()
  Header("보스 기믹 창")
  Toggle("기믹 창 표시", function() return not db.panelOff end, function()
    db.panelOff = not db.panelOff
    ns.RefreshPanel()
  end)
  Number("글자 크기", function() return db.panelFont or 12 end,
    function(d) db.panelFont = Clamp((db.panelFont or 12) + d, 9, 20) ns.RefreshPanel() end)
  Number("배경 진하기", function() return Pct(db.panelAlpha or 0.8) end,
    function(d) db.panelAlpha = Clamp((db.panelAlpha or 0.8) + d * 0.1, 0, 1) ns.RefreshPanel() end)
  Header("음성")
  Toggle("기믹 음성 읽기", function() return db.tts end, function() db.tts = not db.tts end)
  Button("음성 테스트", 100, 260, y, function()
    if not ns.Speak("바닥 외곽에 깔기") then ns.Print("이 클라이언트에서는 음성을 쓸 수 없습니다.") end
  end)
end

local function Select(n)
  ns.MenuClose()
  for i, p in ipairs(pages) do
    p:SetShown(i == n)
    tabs[i].sel:SetShown(i == n)
  end
  Update()
end

-- 길어지는 탭은 마우스 휠로 스크롤
local function Page()
  local sf = CreateFrame("ScrollFrame", nil, win)
  sf:SetPoint("TOPLEFT", 140, -40)
  sf:SetPoint("BOTTOMRIGHT", -8, 8)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(WIDTH - 148, 10)
  sf:SetScrollChild(child)
  sf:EnableMouseWheel(true)
  sf:SetScript("OnMouseWheel", function(self, d)
    local max = math.max(0, child:GetHeight() - self:GetHeight())
    self:SetVerticalScroll(Clamp(self:GetVerticalScroll() - d * 40, 0, max))
  end)
  return sf, child
end

local function Build()
  win = CreateFrame("Frame", "MplusTipsOptions", UIParent)
  win:SetSize(WIDTH, HEIGHT)
  win:SetPoint("CENTER")
  win:SetFrameStrata("HIGH")
  win:SetClampedToScreen(true)
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  win:Hide()
  tinsert(UISpecialFrames, "MplusTipsOptions")
  ns.Skin.Fill(win, 0.075, 0.08, 0.09, 0.97)
  ns.Skin.Edge(win, 0.55)
  local bar = win:CreateTexture(nil, "BORDER")
  bar:SetColorTexture(0.11, 0.115, 0.13, 1)
  bar:SetPoint("TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", -1, -1)
  bar:SetHeight(32)
  Text("|cfff2ad33MplusTips|r 설정", 14, -9, "GameFontNormalLarge", win)
  local close = Button("X", 24, WIDTH - 30, -6, function() win:Hide() end, win)
  close:SetHeight(22)
  for i, v in ipairs({ { "일반", General }, { "상단 알림", Alerts }, { "보스 창·음성", Extra }, { "쐐기돌", Keys }, { "순간이동", Teleport } }) do
    tabs[i] = Button(v[1], 120, 10, -44 - (i - 1) * 30, function() Select(i) end, win)
    tabs[i]:SetHeight(26)
    pages[i], page = Page()
    y = 0
    v[2]()
    page:SetHeight(-y + 40)
  end
  win:SetScript("OnShow", Update)
  win:SetScript("OnHide", function() if ns.previewing then ns.SetPreview(false) end ns.HideMovers() ns.MenuClose() end)
  Select(1)
end

-- 게임 설정 > 애드온 목록에는 여는 버튼만 둔다
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  Build()
  local stub = CreateFrame("Frame")
  local b = ns.Skin.Button(stub, 180, 28)
  b:SetPoint("TOPLEFT", 16, -16)
  b:SetText("MplusTips 설정 열기")
  b:SetScript("OnClick", function() ns.Options() end)
  category = Settings.RegisterCanvasLayoutCategory(stub, "MplusTips")
  Settings.RegisterAddOnCategory(category)
end)

function ns.Options()
  if InCombatLockdown() then ns.Print("설정창은 전투 후에 열 수 있습니다.") return end
  if not win then return end
  if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
  win:SetShown(not win:IsShown())
end

function MplusTips_Options() ns.Options() end
