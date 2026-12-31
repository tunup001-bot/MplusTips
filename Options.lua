local _, ns = ...

-- 설정창 하나에 탭 4개
local win, category, page, y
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
  local b = CreateFrame("Button", nil, parent or page, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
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
  line:SetColorTexture(1, 0.82, 0, 0.35)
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
  Header("도구")
  Button("스킬 기믹 편집", 130, 24, y, function() ns.OpenEditor() end)
  Button("미리보기", 130, 160, y, function() ns.Preview() ns.QuickPreview() end)
  Button("위치 옮기기/저장", 130, 296, y, function() ns.ToastMove() end)
  Button("위치 초기화", 130, 432, y, function()
    db.ui, db.quickPos, db.bossPos = nil, nil, nil
    ns.QuickRefresh()
    ns.keys.reset()
  end)
end

local function Alerts()
  for _, k in ipairs(ns.KEYS) do
    local key = k[1]
    local function C() return ns.Cfg(key) end
    Header(k[2])
    Number("크기", function() return Pct(C().scale) end,
      function(d) C().scale = Clamp(C().scale + d * 0.1, 0.5, 2) end)
    Number("너비", function() return C().width end,
      function(d) C().width = Clamp(C().width + d * 20, 180, 480) end)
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
  local function Flag(text, key, after)
    Toggle(text, function() return not db[key] end, function()
      db[key] = not db[key]
      if after then after() end
    end)
  end
  Header("알림 종류별 켜기")
  Flag("타임라인 스킬", "lineOff")
  Flag("대상자 표시", "targetOff")
  Flag("경고 문구", "warnOff")
  Flag("보스 기믹 창", "panelOff", ns.RefreshPanel)
  Header("타임라인 / 음성")
  Number("시전 몇 초 전 표시", function() return (db.lead or 5) .. "초" end,
    function(d) db.lead = Clamp((db.lead or 5) + d, 3, 10) end)
  Toggle("기믹 음성 읽기", function() return db.tts end, function() db.tts = not db.tts end)
  Button("음성 테스트", 100, 260, y, function()
    if not ns.Speak("바닥 외곽에 깔기") then ns.Print("이 클라이언트에서는 음성을 쓸 수 없습니다.") end
  end)
  y = y - 26
  Header("보스 기믹 창 / 미니맵")
  Number("글자 크기", function() return db.panelFont or 12 end,
    function(d) db.panelFont = Clamp((db.panelFont or 12) + d, 9, 20) ns.RefreshPanel() end)
  Number("배경 진하기", function() return Pct(db.panelAlpha or 0.8) end,
    function(d) db.panelAlpha = Clamp((db.panelAlpha or 0.8) + d * 0.1, 0, 1) ns.RefreshPanel() end)
  Flag("미니맵 버튼", "minimapOff", ns.MinimapRefresh)
end

local function Select(n)
  for i, p in ipairs(pages) do
    p:SetShown(i == n)
    if i == n then tabs[i]:LockHighlight() else tabs[i]:UnlockHighlight() end
  end
  Update()
end

local function Build()
  win = CreateFrame("Frame", "MplusTipsOptions")
  win:Hide()
  Text("MplusTips 설정", 16, -14, "GameFontNormalLarge", win)
  for i, v in ipairs({ { "일반", General }, { "상단 알림", Alerts }, { "쐐기돌", Keys }, { "순간이동", Teleport }, { "화면·음성", Extra } }) do
    tabs[i] = Button(v[1], 110, 16 + (i - 1) * 114, -40, function() Select(i) end, win)
    page = CreateFrame("Frame", nil, win)
    page:SetPoint("TOPLEFT", 0, -68)
    page:SetPoint("BOTTOMRIGHT", 0, 0)
    pages[i], y = page, 0
    v[2]()
  end
  win:SetScript("OnShow", Update)
  win:SetScript("OnHide", function() ns.HideMovers() ns.MenuClose() end)
  Select(1)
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
