-- MplusTips 파티 쐐기돌 목록 (원본: Keystone Group List 2.5.6, 제작 DieLifeTW)
local _, ns = ...
local KGL = { L = {} }
local L = KGL.L
local SV = {}   -- MplusTipsDB.keys

    L.TITLE = "파티 쐐기돌"
    L.NO_PORT = "포탈 없음"
    L.PORTAL_PREFIX = ": 순간이동"
    L.CLICK_TO_PORT = "클릭하여 순간이동"
    L.NOT_LEARNED = "순간이동 불가: 주문을 배우지 않았습니다."
    L.CD_REMAINING = "재사용 대기시간 (%02d:%02d)"
    L.SETTINGS_TITLE = "파티 쐐기돌 설정"
    L.LOCK_FRAME = "프레임 잠금"
    L.ICON_SIZE = "아이콘 크기"
    L.FONT_SIZE = "글꼴 크기"
    L.OPT_AUTO_ANNOUNCE = "키 교체 알림 자동 전송"
    L.REROLL_TIP = "키 교체를 잊지 마세요!"
    L.ANNOUNCE_MSG = "키 교체 알림! {rt1} %s {rt1}, 현재 키: {rt2} %s {rt2}"
    L.YOUR_KEY = "내 키: "
    
    -- 手動通報功能新增
    L.REROLL_ANNOUNCE_BTN = "파티에 알림 보내기"
    L.REROLL_MSG_L1 = "KGL: 파티원 여러분 수고하셨습니다! '%s' 시간 내 클리어!"
    L.REROLL_MSG_L2 = "{rt1} 다음 플레이어는 키를 교체할 수 있습니다! {rt1}"

    -- 傳送法術通報新增
    L.OPT_AUTO_PORTAL = "순간이동 주문 알림 활성화"
    L.OPT_ANNOUNCE_START = "시전 시작 시 알림"
    L.OPT_ANNOUNCE_SUCCESS = "시전 완료 시 알림"
    L.OPT_CUSTOM_MSG_START = "시전 시작 메시지 (태그: [spell], [dungeon], 기본값은 빈칸):"
    L.OPT_CUSTOM_MSG_SUCCESS = "시전 완료 메시지 (태그: [spell], [dungeon], 기본값은 빈칸):"
    L.PREVIEW_TEXT = "미리보기"
    L.PORTAL_ANNOUNCE_DEFAULT = "{rt1}[spell]{rt1} 시전 중, {rt8}[dungeon]{rt8}(으)로 이동합니다"
    L.PORTAL_ANNOUNCE_START = "{rt1}[spell]{rt1} 시전 중"
    L.PORTAL_ANNOUNCE_SUCCESS = "{rt8}[dungeon]{rt8}(으)로 이동합니다"

    -- 自動插入鑰石新增
    L.OPT_AUTO_SLOT = "현재 던전 쐐기돌 자동 삽입"
    L.KEYSTONE_SLOTTED_FRAME = "쐐기돌 삽입됨"
    L.KEYSTONE_SLOTTED_CHAT = "힘의 샘에 %s을(를) 삽입했습니다."

-- ==========================================
-- 🇩🇪 德文 (German - deDE)

-- ==========================================
-- 🌍 核心變數與設定
-- ==========================================
KGL.Prefix = "WA-KeyStGrList"
KGL.PartyData = {} -- 隊伍鑰匙
KGL.GuildData = {} -- 公會/外部鑰匙
KGL.IsChallengeActive = false 
KGL.NeedUpdate = false 
KGL.NeedVisibilityUpdate = false 

local GuildFrame -- 🌟 提前宣告，避免下方函式找不到變數而產生 nil 報錯

if not C_ChatInfo.IsAddonMessagePrefixRegistered(KGL.Prefix) then
    C_ChatInfo.RegisterAddonMessagePrefix(KGL.Prefix)
end

-- ==========================================
-- 🚪 全版本 M+ 傳送門法術資料庫 (包含 12.1 S2)
-- ==========================================
local DungeonPorts = {
    [438] = 410080, [456] = 424142, [507] = 445424, 
    [2]   = 131204, 
    [165] = 159899, [166] = 159900, [168] = 159901, [169] = 159896, 
    [198] = 424163, [199] = 424153, [200] = 393764, [206] = 410078, [210] = 393766, [227] = 393768, [234] = 393768, [239] = 1254551,
    [244] = 424187, [245] = 410071, [247] = {467553, 467555}, [248] = 424167, [249] = 1286831, [250] = 1286828, [251] = 410074, [353] = {445418, 464256}, [369] = 373274, [370] = 373274, 
    [375] = 354464, [376] = 354462, [377] = 354463, [378] = 354465, [379] = 354468, [380] = 354466, [381] = 354469, [382] = 354467, [391] = 367416, [392] = 367416, 
    [399] = 393256, [400] = 393262, [401] = 393279, [402] = 393273, [403] = 393222, [404] = 393276, [405] = 393267, [406] = 393283, [463] = 424197, [464] = 424197, 
    [499] = 445444, [500] = 445443, [501] = 445269, [502] = 445416, [503] = 445417, [504] = 445441, [505] = 445414, [506] = 445440, [525] = 1216786, [542] = 1237215, 
    [548] = 445424, [476] = 464122, 
    [9001] = 1283720, [9002] = 1283721, [9003] = 1283722, [9004] = 1283723, [9005] = 464120, 
    -- Midnight S1 (12.0)
    [557] = 1254400, [558] = 1254572, [559] = 1254563, [560] = 1254559,
    [161] = 159898, [556] = 1254555, 
    -- Midnight S2 (12.1) 新增
    [584] = 1286801, -- 盲目谷地 (The Blinding Vale)
    [585] = 1286804, -- 虛無之痕競技場 (Voidscar Arena)
    [586] = 1286807, -- 納羅拉克之穴 (Den of Nalorakk)
    [587] = 1286809, -- 兇殺路 (Murder Row)
    [588] = 1286812, -- 毒牙祭壇 (Altar of Fangs)
}

local SpellToMapID = {}
for mapID, port in pairs(DungeonPorts) do
    if type(port) == "table" then
        for _, id in ipairs(port) do SpellToMapID[id] = mapID end
    else
        SpellToMapID[port] = mapID
    end
end

local function GetFactionPortID(mapID)
    local port = DungeonPorts[mapID]
    if type(port) == "table" then return UnitFactionGroup("player") == "Horde" and port[2] or port[1] end
    return port
end

local function GetPlayerFullName(unit)
    local name, realm = UnitName(unit)
    if not name then return nil end
    if not realm or realm == "" then realm = GetRealmName() end
    return name .. "-" .. realm
end

local function GetSafeLoc(key, fallback)
    return (L[key] and L[key] ~= key) and L[key] or fallback
end

local function GetPartyUnitToken(name)
    if UnitIsUnit("player", name) then return "player" end
    for i = 1, GetNumSubgroupMembers() do
        if UnitName("party"..i) == name then return "party"..i end
    end
    return name
end

-- ==========================================
-- 📡 KGL Mesh Network (網路廣播/中繼核心)
-- ==========================================
local function SetPartyKeystone(name, mapID, level, source)
    if not name or not mapID or not level then return false end
    KGL.Raw = KGL.Raw or {}
    KGL.Raw[name] = { mapID = mapID, level = level, source = source }
    local existing = KGL.PartyData[name]
    
    -- 若資料有更新，才寫入並進行後續處理
    if not existing or existing.mapID ~= mapID or existing.level ~= level then
        local inParty = false
        if UnitIsUnit("player", name) then
            inParty = true
        else
            for i = 1, GetNumSubgroupMembers() do
                if UnitName("party"..i) == name then
                    inParty = true; break
                end
            end
        end
        
        if inParty then
            KGL.PartyData[name] = { unit = GetPartyUnitToken(name), name = name, mapID = mapID, level = level }
            
            -- 🌟 [廣播核心]：如果是透過外部 UI (Details/Astral) 讀取到的，代為廣播給其他只有裝 KGL 的隊友！
            if source == "External" and IsInGroup() then
                local msg = string.format("KSGL:Sync:%s:%d:%d", name, mapID, level)
                C_ChatInfo.SendAddonMessage(KGL.Prefix, msg, "PARTY")
            end
            return true
        end
    end
    return false
end

-- ==========================================
-- 🎨 方案 A: 隊伍極簡 HUD 介面 (自動顯示/隱藏)
-- ==========================================
local MainFrame = CreateFrame("Frame", "MplusTipsKeyMainFrame", UIParent, "BackdropTemplate")
MainFrame:SetSize(260, 20)
MainFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 100, -200)
MainFrame:SetMovable(true); MainFrame:RegisterForDrag("LeftButton")
if MainFrame.SetDontSavePosition then MainFrame:SetDontSavePosition(true) end
MainFrame:SetScript("OnDragStart", MainFrame.StartMoving)
MainFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    SV.point = {point, relativePoint, x, y}
end)

MainFrame.bg = MainFrame:CreateTexture(nil, "BACKGROUND")
MainFrame.bg:SetAllPoints()
MainFrame.bg:SetColorTexture(0.04, 0.05, 0.07, 0.95)

MainFrame.line = MainFrame:CreateTexture(nil, "ARTWORK")
MainFrame.line:SetPoint("BOTTOMLEFT"); MainFrame.line:SetPoint("BOTTOMRIGHT")
MainFrame.line:SetHeight(1)
MainFrame.line:SetColorTexture(0.85, 0.68, 0.3, 0.9)

MainFrame.title = MainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
MainFrame.title:SetPoint("LEFT", MainFrame, "LEFT", 8, 0)
MainFrame.title:SetText(GetSafeLoc("TITLE", "隊伍鑰匙 (拖曳此處)"))

-- 한글 이름은 기본 글꼴, 그 외(라틴 확장/키릴)는 ARIALN 사용 (네모 깨짐 방지)
local function SetNameFont(row, text, size)
    local font = STANDARD_TEXT_FONT
    if text and text ~= "" and not text:find("[\234-\237]") then font = "Fonts\\ARIALN.TTF" size = size + 1 end
    row.name:SetFont(font, size, "")
end

local Rows = {}
for i = 1, 5 do
    local row = CreateFrame("Button", "MplusTipsKeyRow"..i, MainFrame, "SecureActionButtonTemplate")
    row:RegisterForClicks("LeftButtonDown"); row:SetAttribute("type", "spell")

    local bg = row:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.04, 0.05, 0.07, 0.82)
    local hl = row:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.08)

    -- 현재 던전과 같은 키: 은은한 금색 배경
    row.glow = row:CreateTexture(nil, "BORDER"); row.glow:SetAllPoints()
    row.glow:SetColorTexture(1, 0.78, 0.2, 0.2); row.glow:Hide()

    -- 왼쪽 직업 색 띠
    row.accent = row:CreateTexture(nil, "ARTWORK")
    row.accent:SetPoint("TOPLEFT"); row.accent:SetPoint("BOTTOMLEFT"); row.accent:SetWidth(3)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("LEFT", row, "LEFT", 8, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.level = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    row.level:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.level:SetJustifyH("RIGHT")

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("BOTTOMLEFT", row.icon, "RIGHT", 8, 1)
    row.name:SetPoint("RIGHT", row, "RIGHT", -48, 0)
    row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)

    row.mapName = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.mapName:SetPoint("TOPLEFT", row.icon, "RIGHT", 8, -2)
    row.mapName:SetPoint("RIGHT", row, "RIGHT", -48, 0)
    row.mapName:SetJustifyH("LEFT"); row.mapName:SetWordWrap(false)

    row:Hide(); Rows[i] = row
end

local function UpdateVisibilityCondition()
    if InCombatLockdown() then
        KGL.NeedVisibilityUpdate = true
        return
    end
    KGL.NeedVisibilityUpdate = false 

    if KGL.preview then return end
    local condition = "[combat] hide; [group:raid] hide; "
    if SV.off or KGL.IsChallengeActive then condition = condition .. "hide;" else condition = condition .. "[group:party] show; hide;" end
    RegisterStateDriver(MainFrame, "visibility", condition)
end

-- ==========================================
-- 🔄 核心鑰匙更新與廣播
-- ==========================================
local function UpdateMyKeystone()
    local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local level = C_MythicPlus.GetOwnedKeystoneLevel()
    
    if mapID and level then
        local myName = UnitName("player")
        SetPartyKeystone(myName, mapID, level, "KGL")
        local msg = "KSGL:Send:" .. mapID .. ":" .. level .. ":0:0"
        if IsInGroup() then C_ChatInfo.SendAddonMessage(KGL.Prefix, msg, "PARTY") end
        if IsInGuild() then C_ChatInfo.SendAddonMessage(KGL.Prefix, msg, "GUILD") end
    end

    if not InCombatLockdown() then
        if KGL.RenderPartyUI then KGL.RenderPartyUI() end
        if KGL.RenderGuildUI and GuildFrame and GuildFrame:IsShown() then KGL.RenderGuildUI() end
    end
end

-- ==========================================
-- 🔄 靜態同步外部插件資料 (Details! / Astral Keys)
-- ==========================================
local function SyncExternalKeystones()
    if not IsInGroup() then return end
    
    for i = 1, GetNumSubgroupMembers() do
        local unit = "party" .. i
        local name, realm = UnitName(unit)
        if name then
            local fullName = name .. "-" .. (realm and realm ~= "" and realm or GetRealmName())
            
            local openRaidLib = _G.LibStub and _G.LibStub("LibOpenRaid-1.0", true)
            if openRaidLib and openRaidLib.GetKeystoneInfo then
                local mapID, level = openRaidLib.GetKeystoneInfo(unit)
                if mapID and level and mapID > 0 then
                    SetPartyKeystone(name, mapID, level, "External")
                end
            end
            
            if _G.AstralCharacters and _G.AstralCharacters[fullName] then
                local data = _G.AstralCharacters[fullName]
                local mapID = data.mapId or data.map
                local level = data.key_level or data.level
                if mapID and level and mapID > 0 and level > 0 then
                    SetPartyKeystone(name, mapID, level, "External")
                end
            end
        end
    end
end

local function RenderPartyUI()
    if InCombatLockdown() then
        KGL.NeedUpdate = true
        return
    end
    KGL.NeedUpdate = false

    if KGL.preview then return end
    if not IsInGroup() or IsInRaid() then return end
    
    SyncExternalKeystones()

    for i = 1, GetNumSubgroupMembers() do
        local name = UnitName("party" .. i)
        local raw = name and KGL.Raw and KGL.Raw[name]
        if raw and not KGL.PartyData[name] then
            KGL.PartyData[name] = { unit = "party" .. i, name = name, mapID = raw.mapID, level = raw.level }
        end
    end

    local list = {}
    for keyName, data in pairs(KGL.PartyData) do
        local inParty = false
        if UnitIsUnit("player", data.name) then
            inParty = true
            data.unit = "player" -- 🌟 修正：每次渲染時動態更新最新的順位標籤
        else
            for i = 1, GetNumSubgroupMembers() do
                if UnitName("party"..i) == data.name then
                    inParty = true
                    data.unit = "party"..i -- 🌟 修正：動態更新最新的順位標籤
                    break
                end
            end
        end

        if inParty then 
            table.insert(list, data) 
        else 
            KGL.PartyData[keyName] = nil 
        end
    end
    -- 쐐기돌 정보가 없는 파티원도 줄은 보여줌
    local have = {}
    for _, d in ipairs(list) do have[d.name] = true end
    for i = 0, GetNumSubgroupMembers() do
        local unit = i == 0 and "player" or ("party" .. i)
        local name = UnitName(unit)
        if name and not have[name] and UnitIsPlayer(unit) then
            list[#list + 1] = { unit = unit, name = name, level = 0 }
        end
    end
    table.sort(list, function(a, b) return a.level > b.level end)

    local _, _, _, _, _, _, _, currentInstanceID = GetInstanceInfo() -- 取得當前地圖副本ID

    for i = 1, 5 do
        local row = Rows[i]
        local data = list[i]
        if data and data.level == 0 then
            local _, class = UnitClass(data.unit)
            local c = class and RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
            row.icon:SetTexture("Interface\\Icons\\inv_misc_questionmark")
            row.icon:SetDesaturated(true)
            row.level:SetText("-"); row.level:SetTextColor(0.5, 0.5, 0.5)
            row.glow:Hide()
            SetNameFont(row, data.name, SV.fontSize or 12)
            row.name:SetText(data.name); row.name:SetTextColor(c.r, c.g, c.b)
            row.accent:SetColorTexture(c.r, c.g, c.b, 1)
            row.mapName:SetTextColor(0.55, 0.55, 0.55)
            row.mapName:SetText((KGL.NoKey and KGL.NoKey[data.name]) and "쐐기돌 없음" or "정보 없음 (응답 없음)")
            row:SetAttribute("spell", nil)
            row:Show()
        elseif data and data.mapID and data.level > 0 then
            local mapName, _, _, mapTexture, _, keyInstanceID = C_ChallengeMode.GetMapUIInfo(data.mapID)
            local portID = GetFactionPortID(data.mapID)
            row.icon:SetTexture(mapTexture or "Interface\\Icons\\inv_relics_hourglass_02")
            row.level:SetText("+" .. data.level)
            local rarity = C_ChallengeMode.GetKeystoneLevelRarityColor and C_ChallengeMode.GetKeystoneLevelRarityColor(data.level)
            if rarity then row.level:SetTextColor(rarity.r, rarity.g, rarity.b) end

            -- 현재 던전의 키면 강조
            row.glow:SetShown(currentInstanceID ~= nil and currentInstanceID == keyInstanceID)

            local _, class = UnitClass(data.unit)
            local classColor = class and RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
            SetNameFont(row, data.name, SV.fontSize or 12)
            row.name:SetText(data.name); row.name:SetTextColor(classColor.r, classColor.g, classColor.b)
            row.accent:SetColorTexture(classColor.r, classColor.g, classColor.b, 1)
            row.mapName:SetTextColor(0.72, 0.74, 0.78)

            if portID and IsPlayerSpell(portID) then
                row.icon:SetDesaturated(false)
                row.mapName:SetText(mapName or "")
                row:SetAttribute("spell", portID)
            else
                row.icon:SetDesaturated(true)
                row.mapName:SetText((mapName or "") .. "  |cff777777(" .. GetSafeLoc("NO_PORT", "未開門") .. ")|r")
                row:SetAttribute("spell", nil)
            end
            row:Show()
        else
            row:Hide()
        end
    end

    if KGL.EvaluateReroll then KGL.EvaluateReroll() end
end
KGL.RenderPartyUI = RenderPartyUI

-- ==========================================
-- ⚙️ 應用外觀與鎖定設定
-- ==========================================
KGL.ApplySettings = function()
    if InCombatLockdown() then return end
    SV.iconSize = SV.iconSize or 28
    SV.fontSize = SV.fontSize or 12
    if SV.locked == nil then SV.locked = false end

    if SV.locked then
        MainFrame:EnableMouse(false)
        MainFrame.bg:Hide()
        MainFrame.line:Hide()
        MainFrame.title:Hide()
    else
        MainFrame:EnableMouse(true)
        MainFrame.bg:Show()
        MainFrame.line:Show()
        MainFrame.title:Show()
    end

    local size = SV.fontSize
    local rowHeight = math.max(SV.iconSize + 8, size * 2 + 12)
    local frameWidth = math.max(240, SV.iconSize + size * 17)
    MainFrame:SetSize(frameWidth, 22)

    for i = 1, 5 do
        local row = Rows[i]
        row:SetSize(frameWidth, rowHeight)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", MainFrame, "BOTTOMLEFT", 0, -2 - (i-1) * (rowHeight + 2))
        row.icon:SetSize(SV.iconSize, SV.iconSize)
        SetNameFont(row, row.name:GetText(), size)
        row.mapName:SetFont(STANDARD_TEXT_FONT, size - 1, "")
        row.level:SetFont(STANDARD_TEXT_FONT, size + 7, "OUTLINE")
    end
end

-- ==========================================
-- 🖥️ 獨立公會與好友查詢面板 (/kgl)
-- ==========================================
GuildFrame = CreateFrame("Frame", "MplusTipsKeyGuildFrame", UIParent, "BasicFrameTemplateWithInset")
GuildFrame:SetSize(350, 450); GuildFrame:SetPoint("CENTER"); GuildFrame:Hide()
GuildFrame:SetMovable(true); GuildFrame:EnableMouse(true); GuildFrame:RegisterForDrag("LeftButton")
GuildFrame:SetScript("OnDragStart", GuildFrame.StartMoving); GuildFrame:SetScript("OnDragStop", GuildFrame.StopMovingOrSizing)
GuildFrame.title = GuildFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
GuildFrame.title:SetPoint("CENTER", GuildFrame.TitleBg, "CENTER", 0, 0)
GuildFrame.title:SetText(GetSafeLoc("TITLE", "Party Keystones") .. (GetLocale() == "koKR" and " - 길드 및 친구" or " - Guild & Friends"))

local scrollFrame = CreateFrame("ScrollFrame", nil, GuildFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 10, -35); scrollFrame:SetPoint("BOTTOMRIGHT", -30, 10)
local scrollChild = CreateFrame("Frame"); scrollChild:SetSize(300, 10); scrollFrame:SetScrollChild(scrollChild)

GuildFrame.rows = {}

local function GetSampleList()
    local maps = C_ChallengeMode.GetMapTable() or {}
    local samples = { {"예시전사","WARRIOR",12}, {"예시법사","MAGE",10}, {"Sample","DRUID",9}, {"예시사제","PRIEST",7}, {"예시도적","ROGUE",4} }
    local list = {}
    for i, v in ipairs(samples) do
        list[i] = { name = v[1], class = v[2], level = v[3], mapID = (#maps > 0) and maps[(i-1) % #maps + 1] or 557 }
    end
    return list
end

local function RenderGuildUI()
    local list = {}
    for _, data in pairs(KGL.PartyData) do table.insert(list, data) end
    for _, data in pairs(KGL.GuildData) do
        local isDuplicate = false
        for _, p in ipairs(list) do if p.name == data.name then isDuplicate = true; break end end
        if not isDuplicate then table.insert(list, data) end
    end
    if _G.AstralCharacters then
        for fullName, data in pairs(_G.AstralCharacters) do
            local mapID = data.mapId or data.map
            local level = data.key_level or data.level
            if mapID and level and mapID > 0 and level > 0 then
                local charName = fullName:match("^([^-]+)") or fullName
                local isDuplicate = false
                for _, p in ipairs(list) do if p.name == charName then isDuplicate = true; break end end
                if not isDuplicate then
                    table.insert(list, { name = charName, mapID = mapID, level = level, source = "Astral" })
                end
            end
        end
    end

    table.sort(list, function(a, b) return a.level > b.level end)
    if #list == 0 then list = GetSampleList() end -- 데이터가 없으면 미리보기

    local yOff = 0
    for i, data in ipairs(list) do
        local row = GuildFrame.rows[i]
        if not row then
            row = CreateFrame("Frame", nil, scrollChild)
            row:SetSize(306, 38)
            row.bg = row:CreateTexture(nil, "BACKGROUND"); row.bg:SetAllPoints(); row.bg:SetColorTexture(1, 1, 1, 0.05)
            row.accent = row:CreateTexture(nil, "ARTWORK"); row.accent:SetPoint("TOPLEFT"); row.accent:SetPoint("BOTTOMLEFT"); row.accent:SetWidth(3)
            row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(28, 28); row.icon:SetPoint("LEFT", 8, 0); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.level = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge"); row.level:SetPoint("RIGHT", -8, 0)
            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal"); row.name:SetPoint("BOTTOMLEFT", row.icon, "RIGHT", 8, 1); row.name:SetWidth(210); row.name:SetJustifyH("LEFT"); row.name:SetWordWrap(false)
            row.mapName = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.mapName:SetPoint("TOPLEFT", row.icon, "RIGHT", 8, -2); row.mapName:SetWidth(210); row.mapName:SetJustifyH("LEFT"); row.mapName:SetWordWrap(false)
            GuildFrame.rows[i] = row
        end

        local mapName, _, _, mapTexture = C_ChallengeMode.GetMapUIInfo(data.mapID)
        row.icon:SetTexture(mapTexture or "Interface\\Icons\\inv_relics_hourglass_02")
        row.level:SetText("+" .. data.level)
        local class = data.class
        if not class and data.unit and UnitExists(data.unit) then class = select(2, UnitClass(data.unit)) end
        local c = class and RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
        SetNameFont(row, data.name, 12)
        row.name:SetText(data.name); row.name:SetTextColor(c.r, c.g, c.b)
        row.accent:SetColorTexture(c.r, c.g, c.b, 1)
        local rarity = C_ChallengeMode.GetKeystoneLevelRarityColor and C_ChallengeMode.GetKeystoneLevelRarityColor(data.level)
        if rarity then row.level:SetTextColor(rarity.r, rarity.g, rarity.b) end
        row.mapName:SetText(mapName or "?")
        
        row:SetPoint("TOPLEFT", 0, yOff)
        row:Show(); yOff = yOff - 40
    end
    for i = #list + 1, #GuildFrame.rows do GuildFrame.rows[i]:Hide() end
    scrollChild:SetHeight(math.max(10, -yOff))
end
KGL.RenderGuildUI = RenderGuildUI

GuildFrame:SetScript("OnShow", function()
    KGL.GuildData = {} 
    if IsInGuild() then C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "GUILD") end
    RenderGuildUI()
end)

SLASH_MPTKEYS1 = "/mptkey"
local function TogglePreview()
    if InCombatLockdown() then return end
    KGL.preview = not KGL.preview
    if not KGL.preview then
        for i = 1, 5 do Rows[i]:Hide() end
        UpdateVisibilityCondition()
        KGL.RenderPartyUI()
        return
    end
    RegisterStateDriver(MainFrame, "visibility", "[combat] hide; show")
    for i, data in ipairs(GetSampleList()) do
        local row = Rows[i]
        local mapName, _, _, mapTexture = C_ChallengeMode.GetMapUIInfo(data.mapID)
        local c = RAID_CLASS_COLORS[data.class]
        row.icon:SetTexture(mapTexture or "Interface\\Icons\\inv_relics_hourglass_02")
        row.icon:SetDesaturated(i == 5)
        row.level:SetText("+" .. data.level)
        local rarity = C_ChallengeMode.GetKeystoneLevelRarityColor and C_ChallengeMode.GetKeystoneLevelRarityColor(data.level)
        if rarity then row.level:SetTextColor(rarity.r, rarity.g, rarity.b) end
        SetNameFont(row, data.name, SV.fontSize or 12)
        row.name:SetText(data.name); row.name:SetTextColor(c.r, c.g, c.b)
        row.accent:SetColorTexture(c.r, c.g, c.b, 1)
        row.mapName:SetText((mapName or "?") .. (i == 5 and ("  |cff777777(" .. GetSafeLoc("NO_PORT", "No Port") .. ")|r") or ""))
        row.glow:SetShown(i == 2)
        row:SetAttribute("spell", nil)
        row:Show()
    end
end

SlashCmdList["MPTKEYS"] = function(msg)
    if msg and msg:lower():match("test") then TogglePreview() return end
    if GuildFrame:IsShown() then GuildFrame:Hide() else GuildFrame:Show() end
end

-- ==========================================
-- 🔗 跨插件通訊橋樑
-- ==========================================
local openRaidLib = _G.LibStub and _G.LibStub("LibOpenRaid-1.0", true)
if openRaidLib then
    function KGL:OnKeystoneUpdate(unitName, keystoneInfo, allKeystonesInfo)
        if type(unitName) ~= "string" or type(keystoneInfo) ~= "table" then return end
        
        local charName = unitName:match("^([^-]+)") or unitName
        local mapID = keystoneInfo.challengeMapID
        local level = keystoneInfo.level
        
        if mapID and level and mapID > 0 and level > 0 then
            if SetPartyKeystone(charName, mapID, level, "External") then
                KGL.NeedUpdate = true
                if not InCombatLockdown() then KGL.RenderPartyUI() end
                if GuildFrame and GuildFrame:IsShown() then KGL.RenderGuildUI() end
            end
        end
    end
    openRaidLib.RegisterCallback(KGL, "KeystoneUpdate", "OnKeystoneUpdate")
end

local libKeystone = _G.LibStub and _G.LibStub("LibKeystone", true)
if libKeystone then
    local function OnLibKeystoneUpdate(keyLevel, keyMap, playerRating, playerName, channel)
        if channel == "GUILD" then
            local charName = playerName:match("^([^-]+)") or playerName
            if charName ~= UnitName("player") and KGL.GuildSeen then KGL.GuildSeen[charName] = keyLevel or 0 end
            if keyMap and keyLevel and keyMap > 0 and keyLevel > 0 then
                KGL.GuildData[charName] = { unit = charName, name = charName, mapID = keyMap, level = keyLevel }
            end
        elseif channel == "PARTY" then
            local charName = playerName:match("^([^-]+)") or playerName
            if keyLevel == 0 then
                -- 상대가 "쐐기돌 없음"이라고 응답
                KGL.NoKey = KGL.NoKey or {}
                KGL.NoKey[charName] = true
                if not InCombatLockdown() then KGL.RenderPartyUI() end
            end
            if keyMap and keyLevel and keyMap > 0 and keyLevel > 0 then
                if SetPartyKeystone(charName, keyMap, keyLevel, "External") then
                    KGL.NeedUpdate = true
                    if not InCombatLockdown() then KGL.RenderPartyUI() end
                    if GuildFrame and GuildFrame:IsShown() then KGL.RenderGuildUI() end
                end
            end
        end
    end
    libKeystone.Register(KGL, OnLibKeystoneUpdate)
end

-- ==========================================
-- 📡 遊戲事件監聽器
-- ==========================================
local EventFrame = CreateFrame("Frame")
EventFrame:RegisterEvent("PLAYER_LOGIN")
EventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
EventFrame:RegisterEvent("CHAT_MSG_ADDON")
EventFrame:RegisterEvent("CHALLENGE_MODE_START")
EventFrame:RegisterEvent("CHALLENGE_MODE_COMPLETED")
EventFrame:RegisterEvent("CHALLENGE_MODE_RESET")
EventFrame:RegisterEvent("PLAYER_REGEN_ENABLED") 
EventFrame:RegisterEvent("BAG_UPDATE_DELAYED") 
EventFrame:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
EventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
EventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
EventFrame:RegisterEvent("CHALLENGE_MODE_KEYSTONE_RECEPTABLE_OPEN")

EventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        ns.S().keys = ns.S().keys or {}
        SV = ns.S().keys
        if SV.point then 
            MainFrame:ClearAllPoints()
            MainFrame:SetPoint(SV.point[1], UIParent, SV.point[2], SV.point[3], SV.point[4]) 
        end
        -- 키 교체 알림은 기본 꺼짐 (이전 버전에서 저장된 "켜짐"도 한 번만 끔)
        if not SV.rerollDefaultOff then SV.autoAnnounceReroll = false; SV.rerollDefaultOff = true end
        
        if SV.enableTeleportAnnounce == nil then SV.enableTeleportAnnounce = true end 
        if SV.announceOnStart == nil then SV.announceOnStart = false end
        if SV.announceOnSuccess == nil then SV.announceOnSuccess = true end
        if SV.portalMessageStart == nil then SV.portalMessageStart = "" end
        if SV.portalMessageSuccess == nil then SV.portalMessageSuccess = "" end
        
        if not SV.announceOnStart and not SV.announceOnSuccess then
            SV.announceOnSuccess = true
        end

        if SV.autoSlotKeystone == nil then SV.autoSlotKeystone = true end

        KGL.ApplySettings()
        
        -- 🌟 註冊 AstralKeys 頻率，準備偷聽封包
        if not C_ChatInfo.IsAddonMessagePrefixRegistered("AstralKeys") then
            C_ChatInfo.RegisterAddonMessagePrefix("AstralKeys")
        end

        UpdateVisibilityCondition()

    elseif event == "PLAYER_ENTERING_WORLD" then
        local isActive = C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive() or false
        if KGL.IsChallengeActive and not isActive then
            KGL.IsChallengeActive = false
            UpdateVisibilityCondition()
            C_Timer.After(2, UpdateMyKeystone)
        elseif not KGL.IsChallengeActive and isActive then
            KGL.IsChallengeActive = true
            UpdateVisibilityCondition()
        end

    elseif event == "BAG_UPDATE_DELAYED" then
        if IsInGroup() and not IsInRaid() then UpdateMyKeystone() end

    elseif event == "GROUP_ROSTER_UPDATE" then
        UpdateVisibilityCondition()
        if IsInGroup() and not IsInRaid() then
            C_Timer.After(1, function()
                UpdateMyKeystone()
                C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "PARTY")
                if openRaidLib and openRaidLib.RequestKeystoneDataFromParty then openRaidLib.RequestKeystoneDataFromParty() end
                if libKeystone then libKeystone.Request("PARTY") end
            end)
            -- 응답 없는 파티원이 있으면 다시 요청 (로딩 중이라 첫 요청을 놓친 경우)
            for _, delay in ipairs({ 6, 15, 30 }) do
                C_Timer.After(delay, function()
                    if not IsInGroup() or IsInRaid() or KGL.IsChallengeActive then return end
                    for i = 1, GetNumSubgroupMembers() do
                        local name = UnitName("party" .. i)
                        if name and not KGL.PartyData[name] and not (KGL.NoKey and KGL.NoKey[name]) then
                            C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "PARTY")
                            if openRaidLib and openRaidLib.RequestKeystoneDataFromParty then openRaidLib.RequestKeystoneDataFromParty() end
                            if libKeystone then libKeystone.Request("PARTY") end
                            return
                        end
                    end
                end)
            end
        else
            KGL.PartyData = {} 
            KGL.Raw = {}
            KGL.NoKey = {}
            RenderPartyUI()
        end

    elseif event == "CHAT_MSG_ADDON" then
        local prefix, text, channel, sender = ...
        
        -- ==========================================
        -- 📡 KGL 內部與 Mesh 廣播處理
        -- ==========================================
        if prefix == KGL.Prefix and sender ~= GetPlayerFullName("player") then
            local msgType = text:match("KSGL:(%a+):")
            if msgType == "Send" then
                local mapID = tonumber(text:match("KSGL:.-:(%d+):")); local level = tonumber(text:match("KSGL:.-:%d+:(%d+):"))
                local senderName = sender:match("^([^-]+)") or sender
                if mapID and level then
                    if channel == "PARTY" then
                        if SetPartyKeystone(senderName, mapID, level, "KGL") then RenderPartyUI() end
                    elseif channel == "GUILD" then
                        KGL.GuildData[senderName] = { unit = senderName, name = senderName, mapID = mapID, level = level }
                        if GuildFrame:IsShown() then RenderGuildUI() end
                    end
                end
            elseif msgType == "Sync" then
                local targetName, mapStr, levelStr = text:match("KSGL:Sync:([^:]+):(%d+):(%d+)")
                local mapID = tonumber(mapStr)
                local level = tonumber(levelStr)
                if targetName and mapID and level then
                    if channel == "PARTY" then
                        if SetPartyKeystone(targetName, mapID, level, "KGL") then RenderPartyUI() end
                    end
                end
            elseif msgType == "Request" then
                UpdateMyKeystone()
                -- 애드온이 없는 파티원의 돌만 대신 전달 (10초에 한 번)
                if channel == "PARTY" and GetTime() - (KGL.lastSync or 0) > 10 then
                    KGL.lastSync = GetTime()
                    for name, data in pairs(KGL.PartyData) do
                        local raw = KGL.Raw and KGL.Raw[name]
                        if name ~= UnitName("player") and raw and raw.source ~= "KGL" then
                            local syncMsg = string.format("KSGL:Sync:%s:%d:%d", name, data.mapID, data.level)
                            C_ChatInfo.SendAddonMessage(KGL.Prefix, syncMsg, "PARTY")
                        end
                    end
                end
            end
            
        -- ==========================================
        -- 🕵️‍♂️ 偷聽攔截 AstralKeys 的背景廣播
        -- ==========================================
        elseif prefix == "AstralKeys" and sender ~= GetPlayerFullName("player") then
            local msgType, content = text:match("^(%w+)%s+(.+)")
            if msgType and (string.sub(msgType, 1, 7) == "updateV" or string.sub(msgType, 1, 4) == "sync") then
                for chunk in content:gmatch("[^_]+") do
                    local fullName, mapID, level = chunk:match("^([^:]+):[^:]+:(%d+):(%d+)")
                    if fullName and mapID and level then
                        local charName = fullName:match("^([^-]+)") or fullName
                        mapID = tonumber(mapID)
                        level = tonumber(level)
                        if mapID and level and mapID > 0 and level > 0 then
                            if channel == "PARTY" then
                                -- 透過偷聽得到的資料，並觸發 SetPartyKeystone 中繼廣播給其他 KGL 玩家
                                if SetPartyKeystone(charName, mapID, level, "External") then
                                    RenderPartyUI()
                                end
                            end
                        end
                    end
                end
            end
        end

    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, spellID = ...
        if unit == "player" and SV.enableTeleportAnnounce then
            
            local isStart = (event == "UNIT_SPELLCAST_START")
            local isSuccess = (event == "UNIT_SPELLCAST_SUCCEEDED")
            local isBothChecked = SV.announceOnStart and SV.announceOnSuccess
            
            local shouldAnnounce = false
            if isStart and SV.announceOnStart then shouldAnnounce = true end
            if isSuccess and SV.announceOnSuccess then shouldAnnounce = true end
            
            if shouldAnnounce then
                local mapID = SpellToMapID[spellID]
                if mapID then
                    local spellLink
                    if C_Spell and C_Spell.GetSpellLink then
                        spellLink = C_Spell.GetSpellLink(spellID)
                    elseif GetSpellLink then
                        spellLink = GetSpellLink(spellID)
                    end
                    
                    local mapName = C_ChallengeMode.GetMapUIInfo(mapID)
                    if spellLink and mapName and IsInGroup() then
                        local msg = ""
                        local txtDefault = GetSafeLoc("PORTAL_ANNOUNCE_DEFAULT", "正在詠唱{rt1}[spell]{rt1}，穿越時空前往{rt8}[dungeon]{rt8}")
                        local txtStart   = GetSafeLoc("PORTAL_ANNOUNCE_START", "正在詠唱{rt1}[spell]{rt1}")
                        local txtSuccess = GetSafeLoc("PORTAL_ANNOUNCE_SUCCESS", "穿越時空前往{rt8}[dungeon]{rt8}")
                        
                        if isStart then
                            msg = SV.portalMessageStart or ""
                            if msg == "" then 
                                msg = isBothChecked and txtStart or txtDefault 
                            end
                        elseif isSuccess then
                            msg = SV.portalMessageSuccess or ""
                            if msg == "" then 
                                msg = isBothChecked and txtSuccess or txtDefault 
                            end
                        end
                        
                        msg = string.gsub(msg, "%[spell%]", function() return spellLink end)
                        msg = string.gsub(msg, "%[dungeon%]", function() return mapName end)
                        SendChatMessage(msg, "PARTY")
                    end
                end
            end
        end

    elseif event == "CHALLENGE_MODE_START" then
        KGL.IsChallengeActive = true; UpdateVisibilityCondition()
    elseif event == "CHALLENGE_MODE_COMPLETED" or event == "CHALLENGE_MODE_RESET" then
        KGL.IsChallengeActive = false; UpdateVisibilityCondition()
        C_Timer.After(3, UpdateMyKeystone)
        
    elseif event == "PLAYER_REGEN_ENABLED" then
        if KGL.NeedVisibilityUpdate then UpdateVisibilityCondition() end
        if KGL.NeedUpdate then RenderPartyUI() end

    -- ==========================================
    -- 🔑 自動插入當前副本鑰石
    -- ==========================================
    elseif event == "CHALLENGE_MODE_KEYSTONE_RECEPTABLE_OPEN" then
        if SV.autoSlotKeystone then
            local _, _, _, _, _, _, _, instanceID = GetInstanceInfo()
            if C_MythicPlus.GetOwnedKeystoneMapID() == instanceID then
                for bag = 0, 4 do
                    for slot = 1, C_Container.GetContainerNumSlots(bag) do
                        local itemLink = C_Container.GetContainerItemLink(bag, slot)
                        if itemLink and itemLink:match("|Hkeystone:") then
                            if not KGL.SlotText then
                                KGL.SlotText = ChallengesKeystoneFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                                KGL.SlotText:SetPoint("BOTTOM", ChallengesKeystoneFrame, "BOTTOM", 0, 180)
                                KGL.SlotText:SetSize(300, 30)
                                KGL.SlotText:SetJustifyH("CENTER")
                            end
                            KGL.SlotText:SetText("|TInterface\\Icons\\inv_misc_orb_05:16|t " .. GetSafeLoc("KEYSTONE_SLOTTED_FRAME", "鑰石已插入"))
                            
                            if not C_ChallengeMode.HasSlottedKeystone() then
                                C_Container.PickupContainerItem(bag, slot)
                                C_ChallengeMode.SlotKeystone()
                                print("|cffffff00KGL:|r " .. string.format(GetSafeLoc("KEYSTONE_SLOTTED_CHAT", "已將 %s 插入能量之泉。"), itemLink))
                            end
                            return
                        end
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- 🚪 附加模組：M+ 介面地城傳送門按鈕
-- ==========================================
local PortalEventFrame = CreateFrame("Frame")
PortalEventFrame:RegisterEvent("ADDON_LOADED")

local function InitKGLPortals()
    if not _G.ChallengesFrame then return end
    hooksecurefunc(_G.ChallengesFrame, "Update", function(self)
        if not self.DungeonIcons then return end
        for _, icon in ipairs(self.DungeonIcons) do
            if not icon.kglHooked then
                icon:HookScript("OnEnter", function(self)
                    local challengeModeID = self.mapID
                    if not challengeModeID then return end
                    local portID = GetFactionPortID(challengeModeID)
                    GameTooltip:AddLine("|cffffff00KGL" .. GetSafeLoc("PORTAL_PREFIX", "：傳送") .. "|r")
                    if portID then
                        local spellInfo = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(portID)
                        local name = spellInfo and spellInfo.name or (GetSpellInfo and GetSpellInfo(portID))
                        local tex = spellInfo and spellInfo.iconID or (GetSpellTexture and GetSpellTexture(portID))
                        if name then
                            local iconStr = tex and ("|T" .. tex .. ":16|t ") or ""
                            GameTooltip:AddLine(iconStr .. "|cff20ff20" .. name .. "|r")
                            if IsPlayerSpell(portID) then
                                local start, duration = 0, 0
                                if C_Spell and C_Spell.GetSpellCooldown then
                                    local cdInfo = C_Spell.GetSpellCooldown(portID)
                                    if cdInfo then start = cdInfo.startTime; duration = cdInfo.duration end
                                elseif GetSpellCooldown then
                                    start, duration = GetSpellCooldown(portID)
                                end
                                if start and start > 0 and duration > 0 then
                                    local cdLeft = (start + duration) - GetTime()
                                    local hours = math.floor(cdLeft / 3600)
                                    local minutes = math.floor((cdLeft % 3600) / 60)
                                    GameTooltip:AddLine("|cffff0000" .. string.format(GetSafeLoc("CD_REMAINING", "冷卻中 (%02d:%02d)"), hours, minutes) .. "|r")
                                else
                                    GameTooltip:AddLine("|cff20ff20" .. GetSafeLoc("CLICK_TO_PORT", "點擊傳送至此") .. "|r")
                                end
                            else
                                GameTooltip:AddLine("|cff999999" .. GetSafeLoc("NOT_LEARNED", "無法傳送：尚未學會。") .. "|r")
                            end
                        end
                    end
                    GameTooltip:Show()
                end)
                icon.kglHooked = true
            end
            if not icon.kglPortBtn then
                local btn = CreateFrame("Button", nil, icon, "SecureActionButtonTemplate")
                btn:SetAllPoints(); btn:RegisterForClicks("LeftButtonDown"); icon.kglPortBtn = btn
                btn:SetScript("OnEnter", function() icon:GetScript("OnEnter")(icon) end)
                btn:SetScript("OnLeave", function() icon:GetScript("OnLeave")(icon) end)
                hooksecurefunc(icon, "SetUp", function()
                    if InCombatLockdown() then return end
                    local portID = icon.mapID and GetFactionPortID(icon.mapID) or nil
                    if portID and IsPlayerSpell(portID) then
                        btn:SetAttribute("type", "spell"); btn:SetAttribute("spell", portID)
                    else
                        btn:SetAttribute("type", nil); btn:SetAttribute("spell", nil)
                    end
                end) 
            end
        end
    end)
end

PortalEventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "Blizzard_ChallengesUI" then
        InitKGLPortals(); self:UnregisterEvent("ADDON_LOADED")
    end
end)

-- ==========================================
-- 🎲 附加模組：換鑰匙提醒
-- ==========================================
local RerollFrame = CreateFrame("Frame", "MplusTipsKeyRerollFrame", UIParent, "BackdropTemplate")
RerollFrame:SetSize(460, 110); RerollFrame:SetPoint("TOP", 0, -120); RerollFrame:Hide()
RerollFrame:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    tile = true, tileSize = 32, edgeSize = 2,
    insets = { left = 0, right = 0, top = 0, bottom = 0 }
})
RerollFrame:SetBackdropColor(0, 0, 0, 0.85); RerollFrame:SetBackdropBorderColor(1, 0.84, 0, 1)

RerollFrame.icon = RerollFrame:CreateTexture(nil, "ARTWORK")
RerollFrame.icon:SetSize(64, 64); RerollFrame.icon:SetPoint("TOPLEFT", 20, -15); RerollFrame.icon:SetTexture(4352494)

RerollFrame.text = RerollFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
RerollFrame.text:SetPoint("TOPLEFT", RerollFrame.icon, "TOPRIGHT", 15, -4)

RerollFrame.timerText = RerollFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
local font, _, flags = RerollFrame.timerText:GetFont()
RerollFrame.timerText:SetFont(font or STANDARD_TEXT_FONT, 16, flags)
RerollFrame.timerText:SetPoint("TOPLEFT", RerollFrame.text, "BOTTOMLEFT", 0, -12); RerollFrame.timerText:SetJustifyH("LEFT") 

RerollFrame.sendBtn = CreateFrame("Button", nil, RerollFrame, "UIPanelButtonTemplate")
RerollFrame.sendBtn:SetSize(120, 25); RerollFrame.sendBtn:SetPoint("BOTTOMRIGHT", -15, 12)
RerollFrame.sendBtn:SetText(GetSafeLoc("REROLL_ANNOUNCE_BTN", "發送通報"))

RerollFrame.sendBtn:SetScript("OnClick", function()
    if not RerollFrame.currentAnnouncement then return end
    SendChatMessage(RerollFrame.currentAnnouncement.header, "PARTY")
    SendChatMessage(GetSafeLoc("REROLL_MSG_L2", "{rt1}以下隊友記得可以更換你們的鑰匙喔{rt1}"), "PARTY")
    for _, line in ipairs(RerollFrame.currentAnnouncement.list) do SendChatMessage(line, "PARTY") end
    RerollFrame.sendBtn:Hide()
end)

KGL.EvaluateReroll = function()
    if not SV.autoAnnounceReroll then return end
    if not KGL.RecentCompletion then return end
    
    if not KGL.RecentCompletion.ready then return end 

    if GetTime() > KGL.RecentCompletion.expires then
        RerollFrame:Hide()
        KGL.RecentCompletion = nil
        return
    end

    KGL.RecentCompletion.initialKeys = KGL.RecentCompletion.initialKeys or {}

    local eligibleList = {}
    local rawAnnouncementList = {} 

    for name, data in pairs(KGL.PartyData) do
        if data.level and data.level <= KGL.RecentCompletion.level then
            local hasRerolled = false
            
            if not KGL.RecentCompletion.initialKeys[name] then
                KGL.RecentCompletion.initialKeys[name] = data.mapID
            elseif KGL.RecentCompletion.initialKeys[name] ~= data.mapID then
                hasRerolled = true
            end

            if not hasRerolled then
                local mapName = C_ChallengeMode.GetMapUIInfo(data.mapID) or "Unknown"
                local classColor = "|cffffffff"
                if data.unit and UnitExists(data.unit) then
                    local _, class = UnitClass(data.unit)
                    if class and RAID_CLASS_COLORS[class] then classColor = "|c" .. RAID_CLASS_COLORS[class].colorStr end
                end
                table.insert(eligibleList, classColor .. name .. "|r: " .. mapName .. " (+" .. data.level .. ")")
                table.insert(rawAnnouncementList, name .. " -- " .. mapName .. " (+" .. data.level .. ")")
            end
        end
    end

    if #eligibleList > 0 then
        local headerMsg = GetSafeLoc("REROLL_MSG_L1", "KGL：各位隊友，我們限時通關了『%s』！")
        RerollFrame.currentAnnouncement = {
            header = string.format(headerMsg, KGL.RecentCompletion.name),
            list = rawAnnouncementList
        }
        RerollFrame.text:SetText("|cffffd700" .. GetSafeLoc("REROLL_TIP", "換鑰匙囉！") .. "|r")
        RerollFrame.timerText:SetText(table.concat(eligibleList, "\n"))
        RerollFrame:SetHeight(math.max(110, 85 + (#eligibleList * 24)))
        RerollFrame.sendBtn:Show()
        
        if not RerollFrame:IsShown() then RerollFrame:Show() end
    else
        RerollFrame:Hide()
    end
end

RerollFrame:RegisterEvent("CHALLENGE_MODE_COMPLETED")
RerollFrame:SetScript("OnEvent", function(self, event)
    local completedLevel = 0
    local isTimed = false
    local currentDungeonName = GetInstanceInfo()
    
    if C_ChallengeMode and C_ChallengeMode.GetChallengeCompletionInfo then
        local info = C_ChallengeMode.GetChallengeCompletionInfo()
        if type(info) == "table" then
            completedLevel = info.level or 0
            isTimed = (info.onTime == true)
        end
    end
    
    if isTimed and completedLevel > 0 then
        KGL.RecentCompletion = {
            level = completedLevel,
            name = currentDungeonName or "알 수 없는 던전",
            expires = GetTime() + 60,
            ready = false,
            initialKeys = {}
        }
        
        C_Timer.After(3, function()
            if KGL.RecentCompletion then
                KGL.RecentCompletion.ready = true
                UpdateMyKeystone()
            end
        end)
    end
end)

RerollFrame:EnableMouse(true); RerollFrame:SetMovable(true); RerollFrame:RegisterForDrag("LeftButton")
RerollFrame:SetScript("OnDragStart", RerollFrame.StartMoving); RerollFrame:SetScript("OnDragStop", RerollFrame.StopMovingOrSizing)
RerollFrame:SetScript("OnMouseUp", function(self, button) if button == "RightButton" then self:Hide() end end)

-- !keys : 길드원 쐐기돌을 모아 파티 채팅에 출력
local lastKeys = 0
local function Say(msg)
    local send = C_ChatInfo.SendChatMessage or SendChatMessage
    send(msg, "GUILD")
end

local function PostGuildKeys()
    if not IsInGuild() then ns.Print("길드에 가입되어 있지 않습니다.") return end
    if GetTime() - lastKeys < 15 then ns.Print("!keys 는 15초에 한 번만 됩니다.") return end
    lastKeys = GetTime()
    ns.Print("길드 쐐기돌 모으는 중...")
    KGL.GuildData = {}
    KGL.GuildSeen = {}
    C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "GUILD")
    local lib = _G.LibStub and _G.LibStub("LibKeystone", true)
    if lib then lib.Request("GUILD") else ns.Print("LibKeystone 이 없습니다. DBM 이 켜져 있는지 확인하세요.") end

    C_Timer.After(6, function()
        local list = {}
        for _, d in pairs(KGL.GuildData) do list[#list + 1] = d end
        local mapID, level = C_MythicPlus.GetOwnedKeystoneChallengeMapID(), C_MythicPlus.GetOwnedKeystoneLevel()
        local me = UnitName("player")
        if mapID and level and not KGL.GuildData[me] then list[#list + 1] = { name = me, mapID = mapID, level = level } end
        table.sort(list, function(a, b) return a.level > b.level end)
        if #list == 0 then Say("[길드 쐐기돌] 응답이 없습니다.") return end
        Say("[길드 쐐기돌] " .. math.min(#list, 10) .. "/" .. #list .. "개")
        for i = 1, math.min(#list, 10) do
            local d = list[i]
            Say(d.name .. " - " .. (C_ChallengeMode.GetMapUIInfo(d.mapID) or "?") .. " +" .. d.level)
        end
    end)
end

local chat = CreateFrame("Frame")
chat:RegisterEvent("CHAT_MSG_PARTY")
chat:RegisterEvent("CHAT_MSG_PARTY_LEADER")
chat:RegisterEvent("CHAT_MSG_GUILD")
chat:RegisterEvent("CHAT_MSG_SAY")
chat:SetScript("OnEvent", function(_, event, text, sender)
    if issecretvalue and (issecretvalue(text) or issecretvalue(sender)) then return end
    if SV.keysCommand == false or text:lower():match("^%s*(.-)%s*$") ~= "!keys" then return end
    local mine = (sender:match("^([^-]+)") or sender) == UnitName("player")
    local fromParty = event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER"
    if mine or (fromParty and SV.keysForOthers) then PostGuildKeys() end
end)

-- 설정창(Options.lua)에서 쓰는 함수
ns.keys = {
    preview = TogglePreview,
    window = function() SlashCmdList["MPTKEYS"]("") end,
    apply = function() KGL.ApplySettings(); UpdateVisibilityCondition() end,
    reset = function()
        if InCombatLockdown() then return end
        SV.point = nil
        MainFrame:ClearAllPoints()
        MainFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 100, -200)
    end,
}

-- /mptkey : 파티원별 수신 상태 확인 + 다시 요청
SLASH_MPTKEY1 = "/mptkey"
SlashCmdList.MPTKEY = function()
    if not IsInGroup() or IsInRaid() then ns.Print("5인 파티에서 사용하세요.") return end
    local raid = _G.LibStub and _G.LibStub("LibOpenRaid-1.0", true)
    local lk = _G.LibStub and _G.LibStub("LibKeystone", true)
    C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "PARTY")
    if raid and raid.RequestKeystoneDataFromParty then raid.RequestKeystoneDataFromParty() end
    if lk then lk.Request("PARTY") end
    ns.Print("요청 보냄 (LibKeystone " .. (lk and "O" or "X") .. " / OpenRaid " .. (raid and "O" or "X") .. "). 5초 후 결과")
    C_Timer.After(5, function()
        for i = 1, GetNumSubgroupMembers() do
            local name, realm = UnitName("party" .. i)
            if name then
                local raw = KGL.Raw and KGL.Raw[name]
                local state = raw and ("받음 +" .. raw.level .. " (" .. raw.source .. ")")
                    or (KGL.NoKey and KGL.NoKey[name] and "돌 없음") or "응답 없음"
                ns.Print("party" .. i .. " " .. name .. (realm and realm ~= "" and "-" .. realm or "") .. " : " .. state)
            end
        end
        if not InCombatLockdown() then KGL.RenderPartyUI() end
    end)
end

-- 접속/리로드/지역 이동 직후에도 파티 쐐기돌을 다시 요청
local ReloadFrame = CreateFrame("Frame")
ReloadFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
ReloadFrame:SetScript("OnEvent", function()
    for _, delay in ipairs({ 3, 10, 20 }) do
        C_Timer.After(delay, function()
            if not IsInGroup() or IsInRaid() or KGL.IsChallengeActive then return end
            C_ChatInfo.SendAddonMessage(KGL.Prefix, "KSGL:Request:0", "PARTY")
            local raid = _G.LibStub and _G.LibStub("LibOpenRaid-1.0", true)
            if raid and raid.RequestKeystoneDataFromParty then raid.RequestKeystoneDataFromParty() end
            local lk = _G.LibStub and _G.LibStub("LibKeystone", true)
            if lk then lk.Request("PARTY") end
            if not InCombatLockdown() then KGL.RenderPartyUI() end
        end)
    end
end)
