--[[
    ========================================================================
    CỜ CARO PRO - STANDALONE v4.2 (VIP LOBBY & ROUND MENU EDITION)
    Game Cờ Caro 2D Toàn Màn Hình cho Roblox Mobile & PC
    - Nút mở lại game dạng tròn 3D nổi bật với biểu tượng X-O sắc nét
    - Sảnh Chính phong cách VIP viền vàng: Xem Trước Bàn Cờ trực tiếp theo chủ đề,
      Thống kê Thắng / Hòa / Thua, tóm tắt Cấu Hình Đã Chọn & nút Bắt Đầu Ván Cờ 3D
    - Đưa Chế Độ Chơi (Đấu Với Máy / 2 Người Chơi) lên trên cùng; nút Độ Khó &
      Chủ Đề Bàn Cờ dạng 3D bóng đẹp mắt (không còn chấm tròn phía trước)
    - Loại bỏ hoàn toàn hệ thống Xu (Đi lại & Gợi ý miễn phí 100%)
    - Giữ nguyên 100% AI 4 cấp độ, 8 màn (3x3 -> 100x100) & hộp thoại xác nhận thoát
    ========================================================================
]]

if _G.CoCaroProCleanup then
    pcall(_G.CoCaroProCleanup)
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ========================================================================
-- [PHẦN 01] CẤU HÌNH, BẢNG MÀU ROYAL-NAVY 3D & 4 CHỦ ĐỀ BÀN CỜ
-- ========================================================================
local SAVE_FILE = "CoCaroPro_Stats_v3.json"

local UITheme = {
    BgMain        = Color3.fromRGB(10, 14, 28),
    BgMainTop     = Color3.fromRGB(18, 24, 48),
    BgPanel       = Color3.fromRGB(17, 23, 44),
    BgPanelLight  = Color3.fromRGB(25, 34, 64),
    BgCard        = Color3.fromRGB(22, 31, 58),
    BgButton      = Color3.fromRGB(28, 40, 72),
    BgActive      = Color3.fromRGB(26, 66, 96),
    StrokeSubtle  = Color3.fromRGB(52, 74, 118),
    StrokeStrong  = Color3.fromRGB(74, 168, 206),
    Outline       = Color3.fromRGB(10, 14, 26),
    AccentCyan    = Color3.fromRGB(78, 206, 232),
    AccentPurple  = Color3.fromRGB(152, 92, 232),

    TextPrimary   = Color3.fromRGB(232, 238, 246),
    TextSecondary = Color3.fromRGB(162, 182, 208),
    TextMuted     = Color3.fromRGB(116, 138, 172),

    ColorX        = Color3.fromRGB(236, 92, 102),
    ColorO        = Color3.fromRGB(68, 206, 232),
    ColorGold     = Color3.fromRGB(242, 196, 72),
    ColorGreen    = Color3.fromRGB(72, 206, 134),
    ColorDanger   = Color3.fromRGB(224, 78, 88),
}

local BoardThemes = {
    Dark = {
        Name        = "Tối",
        BtnTop      = Color3.fromRGB(54, 72, 114),
        BtnBot      = Color3.fromRGB(28, 38, 66),
        BoardOuter  = Color3.fromRGB(12, 18, 34),
        BoardBg     = Color3.fromRGB(21, 31, 52),
        GridLine    = Color3.fromRGB(44, 66, 98),
        CellLast    = Color3.fromRGB(36, 62, 94),
        CellWin     = Color3.fromRGB(78, 68, 34),
        CellHint    = Color3.fromRGB(30, 76, 62),
        CellPending = Color3.fromRGB(72, 58, 36),
        CenterDot   = Color3.fromRGB(88, 174, 202),
        PieceX      = Color3.fromRGB(238, 92, 102),
        PieceO      = Color3.fromRGB(68, 208, 236),
        WinLine     = Color3.fromRGB(246, 202, 76),
        NumText     = Color3.fromRGB(184, 202, 222),
    },
    Wood = {
        Name        = "Gỗ",
        BtnTop      = Color3.fromRGB(186, 134, 82),
        BtnBot      = Color3.fromRGB(122, 78, 40),
        BoardOuter  = Color3.fromRGB(48, 32, 20),
        BoardBg     = Color3.fromRGB(164, 128, 88),
        GridLine    = Color3.fromRGB(104, 74, 44),
        CellLast    = Color3.fromRGB(188, 152, 98),
        CellWin     = Color3.fromRGB(204, 172, 86),
        CellHint    = Color3.fromRGB(118, 156, 98),
        CellPending = Color3.fromRGB(184, 136, 82),
        CenterDot   = Color3.fromRGB(88, 60, 34),
        PieceX      = Color3.fromRGB(174, 34, 38),
        PieceO      = Color3.fromRGB(24, 82, 138),
        WinLine     = Color3.fromRGB(232, 182, 52),
        NumText     = Color3.fromRGB(46, 32, 20),
    },
    Emerald = {
        Name        = "Ngọc",
        BtnTop      = Color3.fromRGB(58, 152, 106),
        BtnBot      = Color3.fromRGB(28, 92, 66),
        BoardOuter  = Color3.fromRGB(12, 30, 26),
        BoardBg     = Color3.fromRGB(24, 56, 48),
        GridLine    = Color3.fromRGB(46, 92, 78),
        CellLast    = Color3.fromRGB(42, 88, 74),
        CellWin     = Color3.fromRGB(86, 84, 38),
        CellHint    = Color3.fromRGB(48, 104, 78),
        CellPending = Color3.fromRGB(74, 68, 42),
        CenterDot   = Color3.fromRGB(118, 192, 168),
        PieceX      = Color3.fromRGB(238, 104, 98),
        PieceO      = Color3.fromRGB(88, 214, 224),
        WinLine     = Color3.fromRGB(244, 206, 86),
        NumText     = Color3.fromRGB(186, 214, 204),
    },
    Paper = {
        Name        = "Vở Ô Ly",
        BtnTop      = Color3.fromRGB(168, 178, 196),
        BtnBot      = Color3.fromRGB(112, 124, 146),
        BoardOuter  = Color3.fromRGB(154, 150, 140),
        BoardBg     = Color3.fromRGB(214, 210, 200),
        GridLine    = Color3.fromRGB(142, 158, 178),
        CellLast    = Color3.fromRGB(194, 190, 158),
        CellWin     = Color3.fromRGB(216, 198, 128),
        CellHint    = Color3.fromRGB(164, 198, 166),
        CellPending = Color3.fromRGB(208, 182, 148),
        CenterDot   = Color3.fromRGB(88, 106, 126),
        PieceX      = Color3.fromRGB(196, 46, 54),
        PieceO      = Color3.fromRGB(34, 98, 174),
        WinLine     = Color3.fromRGB(214, 154, 34),
        NumText     = Color3.fromRGB(54, 62, 76),
    },
}

local THEME_ORDER = { "Dark", "Wood", "Emerald", "Paper" }

local STAGES = {
    { size = 3,   winLen = 3, title = "3x3",     sub = "3 ô thắng" },
    { size = 12,  winLen = 5, title = "12x12",   sub = "5 ô thắng" },
    { size = 15,  winLen = 5, title = "15x15",   sub = "5 ô thắng" },
    { size = 20,  winLen = 5, title = "20x20",   sub = "5 ô thắng" },
    { size = 35,  winLen = 5, title = "35x35",   sub = "5 ô thắng" },
    { size = 50,  winLen = 5, title = "50x50",   sub = "5 ô thắng" },
    { size = 70,  winLen = 5, title = "70x70",   sub = "5 ô thắng" },
    { size = 100, winLen = 5, title = "100x100", sub = "5 ô thắng" },
}

local DIFF_META = {
    { key = "Easy",   label = "Dễ",       top = Color3.fromRGB(64, 196, 118), bot = Color3.fromRGB(28, 128, 72) },
    { key = "Medium", label = "Vừa",      top = Color3.fromRGB(56, 152, 224), bot = Color3.fromRGB(28, 92, 164) },
    { key = "Hard",   label = "Khó",      top = Color3.fromRGB(234, 142, 52), bot = Color3.fromRGB(168, 82, 24) },
    { key = "Master", label = "Siêu Khó", top = Color3.fromRGB(218, 62, 82),  bot = Color3.fromRGB(142, 26, 44) },
}

local TIME_CYCLE = { 0, 15, 30, 60 }

local FONT_MAIN = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium

local Config = {
    BoardSize       = 15,
    Mode            = "AI",
    Difficulty      = "Medium",
    BlockTwoEnds    = true,
    PlayerSide      = 1,
    ThemeKey        = "Dark",
    TurnTimeLimit   = 0,
    ConfirmTwoTap   = false,
    ShowMoveNumbers = false,
    SoundEnabled    = true,
    CellSize        = 30,
}

local State = {
    Screen          = "HOME",
    Grid            = {},
    CurrentTurn     = 1,
    GameOver        = false,
    Winner          = 0,
    IsDraw          = false,
    AIThinking      = false,
    History         = {},
    WinCells        = {},
    HintCell        = nil,
    PendingCell     = nil,
    Minimized       = false,
    Destroyed       = false,
    ActiveMatchId   = 0,
    MatchElapsed    = 0,
    TurnTimeLeft    = 0,
    SessionX        = 0,
    SessionO        = 0,
    ThreatAlert     = "",
    ResetConfirmAt  = 0,
}

local Stats = {
    Wins       = 0,
    Losses     = 0,
    Draws      = 0,
    Streak     = 0,
    BestStreak = 0,
}

local UI = {
    PieceNodes  = {},
    Connections = {},
}

-- ========================================================================
-- [PHẦN 02] TIỆN ÍCH LƯU DỮ LIỆU, ÂM THANH & BỘ ĐỒ HỌA VECTOR 3D
-- ========================================================================
local function getTheme()
    return BoardThemes[Config.ThemeKey] or BoardThemes.Dark
end

local function getWinLength(boardSize)
    return (boardSize <= 3) and 3 or 5
end

local function isBlockTwoEndsActive()
    return Config.BlockTwoEnds and getWinLength(Config.BoardSize) >= 5
end

local function cellKey(r, c)
    return r * 1000 + c
end

local function getDiffLabel(diffKey)
    for _, d in ipairs(DIFF_META) do
        if d.key == diffKey then return d.label end
    end
    return "Vừa"
end

local function loadStats()
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, SAVE_FILE)
        if ok and exists then
            local okRead, raw = pcall(readfile, SAVE_FILE)
            if okRead and type(raw) == "string" and #raw > 0 then
                local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
                if okDec and type(data) == "table" then
                    Stats.Wins       = tonumber(data.Wins) or 0
                    Stats.Losses     = tonumber(data.Losses) or 0
                    Stats.Draws      = tonumber(data.Draws) or 0
                    Stats.Streak     = tonumber(data.Streak) or 0
                    Stats.BestStreak = tonumber(data.BestStreak) or 0
                    if data.ThemeKey and BoardThemes[data.ThemeKey] then
                        Config.ThemeKey = data.ThemeKey
                    end
                end
            end
        end
    end
end

local function saveStats()
    if type(writefile) == "function" then
        pcall(function()
            writefile(SAVE_FILE, HttpService:JSONEncode({
                Wins       = Stats.Wins,
                Losses     = Stats.Losses,
                Draws      = Stats.Draws,
                Streak     = Stats.Streak,
                BestStreak = Stats.BestStreak,
                ThemeKey   = Config.ThemeKey,
            }))
        end)
    end
end

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local okCore = pcall(function() return CoreGui.Name end)
    if okCore then return CoreGui end
    if LocalPlayer then return LocalPlayer:WaitForChild("PlayerGui") end
    return CoreGui
end

local function trackConn(conn)
    if conn then table.insert(UI.Connections, conn) end
    return conn
end

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or UITheme.StrokeSubtle
    s.Thickness = thickness or 1.4
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function addTextStroke(label, thickness, color)
    local s = Instance.new("UIStroke")
    s.Color = color or UITheme.Outline
    s.Thickness = thickness or 1.4
    s.Transparency = 0.2
    s.Parent = label
    return s
end

local function addGradient(parent, topColor, bottomColor, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(topColor, bottomColor)
    g.Rotation = rot or 90
    g.Parent = parent
    return g
end

-- Cảm ứng tức thì cho mobile & PC (lọc cử chỉ vuốt/cuộn > 14px)
local function bindInstantTap(button, callback)
    local pressPos = nil
    local lastFire = 0

    trackConn(button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressPos = input.Position
        end
    end))

    trackConn(button.InputEnded:Connect(function(input)
        if not pressPos then return end
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            local delta = (input.Position - pressPos).Magnitude
            pressPos = nil
            local now = os.clock()
            if delta <= 14 and (now - lastFire) >= 0.08 then
                lastFire = now
                callback(input.Position)
            end
        end
    end))
end

-- Nút 3D Tactile Arcade sắc nét (có khối chiều sâu, ánh bóng phía trên, không bị lỗi trên nền tối)
local function makeTactileBtn(parent, text, size, pos, topCol, botCol, strokeCol, opts)
    opts = opts or {}
    local r = opts.Radius or 9
    local depth = opts.Depth or 3

    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = botCol
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.ZIndex = opts.ZIndex or 3
    btn.Parent = parent
    addCorner(btn, r)
    local st = addStroke(btn, strokeCol or UITheme.Outline, opts.Stroke or 1.6, 0.1)

    local face = Instance.new("Frame")
    face.Size = UDim2.new(1, 0, 1, -depth)
    face.Position = UDim2.fromOffset(0, 0)
    face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    face.BorderSizePixel = 0
    face.ZIndex = (opts.ZIndex or 3) + 1
    face.Parent = btn
    addCorner(face, r)
    addGradient(face, topCol, botCol, 90)

    if r < 18 then
        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -12, 0, 3)
        gloss.Position = UDim2.fromOffset(6, 3)
        gloss.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
        gloss.BackgroundTransparency = 0.78
        gloss.BorderSizePixel = 0
        gloss.ZIndex = (opts.ZIndex or 3) + 2
        gloss.Parent = face
        addCorner(gloss, 2)
    end

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 1, 0)
    lbl.Position = UDim2.fromOffset(5, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text or ""
    lbl.Font = opts.Font or FONT_MAIN
    lbl.TextSize = opts.TextSize or 13
    lbl.TextColor3 = opts.TextColor or UITheme.TextPrimary
    lbl.ZIndex = (opts.ZIndex or 3) + 3
    lbl.Parent = face
    if (text or "") ~= "" then
        addTextStroke(lbl, 1.3, UITheme.Outline)
    end

    if opts.OnTap then
        bindInstantTap(btn, opts.OnTap)
    end
    return btn, lbl, face, st
end

-- Bộ icon vector sắc nét
local Icons = {}

function Icons.drawMinus(parent, color, z)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 14, 0, 3)
    bar.AnchorPoint = Vector2.new(0.5, 0.5)
    bar.Position = UDim2.new(0.5, 0, 0.5, 0)
    bar.BackgroundColor3 = color or UITheme.TextPrimary
    bar.BorderSizePixel = 0
    bar.ZIndex = z or 6
    bar.Parent = parent
    addCorner(bar, 2)
end

function Icons.drawPlus(parent, color, z)
    local col = color or UITheme.TextPrimary
    Icons.drawMinus(parent, col, z)
    local vbar = Instance.new("Frame")
    vbar.Size = UDim2.new(0, 3, 0, 14)
    vbar.AnchorPoint = Vector2.new(0.5, 0.5)
    vbar.Position = UDim2.new(0.5, 0, 0.5, 0)
    vbar.BackgroundColor3 = col
    vbar.BorderSizePixel = 0
    vbar.ZIndex = z or 6
    vbar.Parent = parent
    addCorner(vbar, 2)
end

function Icons.drawCloseX(parent, color, z)
    local col = color or UITheme.TextPrimary
    for _, rot in ipairs({ 45, -45 }) do
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 15, 0, 3)
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.new(0.5, 0, 0.5, 0)
        bar.Rotation = rot
        bar.BackgroundColor3 = col
        bar.BorderSizePixel = 0
        bar.ZIndex = z or 6
        bar.Parent = parent
        addCorner(bar, 2)
    end
end

function Icons.drawHome(parent, color, z)
    local col = color or UITheme.TextPrimary
    local zi = z or 6
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(0, 18, 0, 18)
    wrap.AnchorPoint = Vector2.new(0.5, 0.5)
    wrap.Position = UDim2.new(0.5, 0, 0.5, 0)
    wrap.BackgroundTransparency = 1
    wrap.ZIndex = zi
    wrap.Parent = parent

    for _, cfg in ipairs({ { -4, -38 }, { 4, 38 } }) do
        local roof = Instance.new("Frame")
        roof.Size = UDim2.new(0, 11, 0, 2.6)
        roof.AnchorPoint = Vector2.new(0.5, 0.5)
        roof.Position = UDim2.new(0.5, cfg[1], 0, 5)
        roof.Rotation = cfg[2]
        roof.BackgroundColor3 = col
        roof.BorderSizePixel = 0
        roof.ZIndex = zi + 1
        roof.Parent = wrap
        addCorner(roof, 2)
    end
    local body = Instance.new("Frame")
    body.Size = UDim2.new(0, 12, 0, 9)
    body.AnchorPoint = Vector2.new(0.5, 1)
    body.Position = UDim2.new(0.5, 0, 1, -1)
    body.BackgroundColor3 = col
    body.BorderSizePixel = 0
    body.ZIndex = zi
    body.Parent = wrap
    addCorner(body, 2)

    local door = Instance.new("Frame")
    door.Size = UDim2.new(0, 4, 0, 5)
    door.AnchorPoint = Vector2.new(0.5, 1)
    door.Position = UDim2.new(0.5, 0, 1, 0)
    door.BackgroundColor3 = Color3.fromRGB(24, 58, 92)
    door.BorderSizePixel = 0
    door.ZIndex = zi + 1
    door.Parent = body
    addCorner(door, 1)
end

function Icons.drawSpeaker(parent, muted, color)
    local col = color or UITheme.AccentCyan
    local wrap = Instance.new("Frame")
    wrap.Name = "SpeakerIcon"
    wrap.Size = UDim2.new(0, 20, 0, 16)
    wrap.AnchorPoint = Vector2.new(0, 0.5)
    wrap.Position = UDim2.new(0, 10, 0.5, 0)
    wrap.BackgroundTransparency = 1
    wrap.ZIndex = 6
    wrap.Parent = parent

    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 5, 0, 7)
    box.Position = UDim2.new(0, 1, 0.5, -3)
    box.BackgroundColor3 = col
    box.BorderSizePixel = 0
    box.ZIndex = 6
    box.Parent = wrap
    addCorner(box, 1)

    local cone = Instance.new("Frame")
    cone.Size = UDim2.new(0, 5, 0, 12)
    cone.Position = UDim2.new(0, 5, 0.5, -6)
    cone.BackgroundColor3 = col
    cone.BorderSizePixel = 0
    cone.ZIndex = 6
    cone.Parent = wrap
    addCorner(cone, 2)

    if muted then
        for _, rot in ipairs({ 45, -45 }) do
            local xbar = Instance.new("Frame")
            xbar.Size = UDim2.new(0, 8, 0, 2.2)
            xbar.AnchorPoint = Vector2.new(0.5, 0.5)
            xbar.Position = UDim2.new(0, 15, 0.5, 0)
            xbar.Rotation = rot
            xbar.BackgroundColor3 = UITheme.ColorX
            xbar.BorderSizePixel = 0
            xbar.ZIndex = 6
            xbar.Parent = wrap
            addCorner(xbar, 1)
        end
    else
        for idx, h in ipairs({ 6, 11 }) do
            local wave = Instance.new("Frame")
            wave.Size = UDim2.new(0, 2, 0, h)
            wave.AnchorPoint = Vector2.new(0.5, 0.5)
            wave.Position = UDim2.new(0, 11 + idx * 3, 0.5, 0)
            wave.BackgroundColor3 = col
            wave.BorderSizePixel = 0
            wave.ZIndex = 6
            wave.Parent = wrap
            addCorner(wave, 2)
        end
    end
    return wrap
end

local SoundFolder = nil
local function playSfx(soundId, volume, pitch)
    if not Config.SoundEnabled or State.Destroyed or not SoundFolder then return end
    pcall(function()
        local snd = Instance.new("Sound")
        snd.SoundId = soundId
        snd.Volume = volume or 0.35
        snd.PlaybackSpeed = pitch or 1.0
        snd.Parent = SoundFolder
        snd:Play()
        task.delay(1.2, function()
            if snd and snd.Parent then snd:Destroy() end
        end)
    end)
end

local function sfxPlace(player)
    playSfx("rbxassetid://421058925", 0.34, (player == 1) and 1.15 or 0.92)
end
local function sfxWin()   playSfx("rbxassetid://4590662766", 0.45, 1.0) end
local function sfxWarn()  playSfx("rbxassetid://421058925", 0.38, 0.72) end
local function sfxClick() playSfx("rbxassetid://421058925", 0.22, 1.35) end

local function formatTime(sec)
    local s = math.max(0, math.floor(sec))
    return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

-- ========================================================================
-- [PHẦN 03] LOGIC BÀN CỜ (3 Ô CHO 3x3 & 5 Ô CHO 12x12..100x100)
-- ========================================================================
local DIRS = { { 0, 1 }, { 1, 0 }, { 1, 1 }, { 1, -1 } }

local function inBounds(r, c)
    local n = Config.BoardSize
    return r >= 1 and r <= n and c >= 1 and c <= n
end

local function initGrid()
    local n = Config.BoardSize
    State.Grid = {}
    for r = 1, n do
        local row = {}
        for c = 1, n do row[c] = 0 end
        State.Grid[r] = row
    end
end

local function checkWinAt(r, c, p)
    local grid = State.Grid
    local opp = (p == 1) and 2 or 1
    local winLen = getWinLength(Config.BoardSize)
    local blockRule = isBlockTwoEndsActive()

    for _, d in ipairs(DIRS) do
        local dr, dc = d[1], d[2]
        local negCells = {}
        local pr, pc = r - dr, c - dc
        while inBounds(pr, pc) and grid[pr][pc] == p do
            table.insert(negCells, { pr, pc })
            pr = pr - dr
            pc = pc - dc
        end
        local blockedNeg = inBounds(pr, pc) and grid[pr][pc] == opp

        local posCells = {}
        local nr, nc = r + dr, c + dc
        while inBounds(nr, nc) and grid[nr][nc] == p do
            table.insert(posCells, { nr, nc })
            nr = nr + dr
            nc = nc + dc
        end
        local blockedPos = inBounds(nr, nc) and grid[nr][nc] == opp

        local line = {}
        for i = #negCells, 1, -1 do table.insert(line, negCells[i]) end
        table.insert(line, { r, c })
        for i = 1, #posCells do table.insert(line, posCells[i]) end

        local count = #line
        if count >= winLen then
            if blockRule then
                if count > winLen or not (blockedPos and blockedNeg) then return line end
            else
                return line
            end
        end
    end
    return nil
end

local function detectThreatAfterMove(r, c, p)
    if getWinLength(Config.BoardSize) < 5 then return "" end
    local grid = State.Grid
    local open3, open4, half4 = 0, 0, 0

    for _, d in ipairs(DIRS) do
        local dr, dc = d[1], d[2]
        local count, openEnds = 1, 0

        local nr, nc = r + dr, c + dc
        while inBounds(nr, nc) and grid[nr][nc] == p do
            count = count + 1
            nr = nr + dr
            nc = nc + dc
        end
        if inBounds(nr, nc) and grid[nr][nc] == 0 then openEnds = openEnds + 1 end

        local pr, pc = r - dr, c - dc
        while inBounds(pr, pc) and grid[pr][pc] == p do
            count = count + 1
            pr = pr - dr
            pc = pc - dc
        end
        if inBounds(pr, pc) and grid[pr][pc] == 0 then openEnds = openEnds + 1 end

        if count == 4 then
            if openEnds == 2 then open4 = open4 + 1
            elseif openEnds == 1 then half4 = half4 + 1 end
        elseif count == 3 and openEnds == 2 then
            open3 = open3 + 1
        end
    end

    local sym = (p == 1) and "X" or "O"
    if open4 >= 1 then return "NGUY HIỂM: " .. sym .. " tạo 4 thoáng!"
    elseif half4 >= 1 and open3 >= 1 then return "THẾ 4-3: " .. sym .. " đang ép thắng!"
    elseif half4 >= 1 then return "CHIẾU 4: " .. sym .. " còn 1 nước!"
    elseif open3 >= 2 then return "THẾ 3 ĐÔI: " .. sym .. " rất mạnh!" end
    return ""
end

local function isBoardFull()
    return #State.History >= (Config.BoardSize * Config.BoardSize)
end

-- ========================================================================
-- [PHẦN 04] AI 4 CẤP ĐỘ CÂN BẰNG RÕ RỆT (DỄ / VỪA / KHÓ / SIÊU KHÓ)
-- ========================================================================
local AI = {}

function AI.scoreLine(r, c, dr, dc, p, useGaps)
    local grid = State.Grid
    local opp = (p == 1) and 2 or 1
    local winLen = getWinLength(Config.BoardSize)
    local blockRule = isBlockTwoEndsActive()

    local count, openEnds, blockedByOpp = 1, 0, 0

    local nr, nc = r + dr, c + dc
    while inBounds(nr, nc) and grid[nr][nc] == p do
        count = count + 1
        nr = nr + dr
        nc = nc + dc
    end
    local gapPosCount, gapPosOpen = 0, false
    if inBounds(nr, nc) then
        if grid[nr][nc] == 0 then
            openEnds = openEnds + 1
            if useGaps then
                local gr, gc = nr + dr, nc + dc
                while inBounds(gr, gc) and grid[gr][gc] == p do
                    gapPosCount = gapPosCount + 1
                    gr = gr + dr
                    gc = gc + dc
                end
                if gapPosCount > 0 and inBounds(gr, gc) and grid[gr][gc] == 0 then gapPosOpen = true end
            end
        elseif grid[nr][nc] == opp then
            blockedByOpp = blockedByOpp + 1
        end
    end

    local pr, pc = r - dr, c - dc
    while inBounds(pr, pc) and grid[pr][pc] == p do
        count = count + 1
        pr = pr - dr
        pc = pc - dc
    end
    local gapNegCount, gapNegOpen = 0, false
    if inBounds(pr, pc) then
        if grid[pr][pc] == 0 then
            openEnds = openEnds + 1
            if useGaps then
                local gr, gc = pr - dr, pc - dc
                while inBounds(gr, gc) and grid[gr][gc] == p do
                    gapNegCount = gapNegCount + 1
                    gr = gr - dr
                    gc = gc - dc
                end
                if gapNegCount > 0 and inBounds(gr, gc) and grid[gr][gc] == 0 then gapNegOpen = true end
            end
        elseif grid[pr][pc] == opp then
            blockedByOpp = blockedByOpp + 1
        end
    end

    if count >= winLen then
        if not blockRule or count > winLen or blockedByOpp < 2 then
            return 10000000, "WIN"
        else
            return 60, "BLOCKED5"
        end
    end

    local need = winLen - count
    local score, tag = 0, "NONE"

    if need == 1 then
        if openEnds == 2 then score = 1350000; tag = "OPEN4"
        elseif openEnds == 1 then score = 160000; tag = "HALF4" end
    elseif need == 2 then
        if openEnds == 2 then score = 54000; tag = "OPEN3"
        elseif openEnds == 1 then score = 4800; tag = "HALF3" end
    elseif need == 3 then
        if openEnds == 2 then score = 1500; tag = "OPEN2"
        elseif openEnds == 1 then score = 240 end
    else
        if openEnds == 2 then score = 65 elseif openEnds == 1 then score = 18 end
    end

    if useGaps then
        local bestGap = math.max(gapPosCount, gapNegCount)
        if bestGap > 0 then
            local totalSpan = count + bestGap
            local spanOpen = (bestGap == gapPosCount and gapPosOpen) or (bestGap == gapNegCount and gapNegOpen)
            if totalSpan >= winLen - 1 then
                if 130000 > score then score = 130000; tag = "HALF4" end
            elseif totalSpan == winLen - 2 and openEnds >= 1 and spanOpen then
                if 42000 > score then score = 42000; tag = "OPEN3" end
            elseif totalSpan >= 2 and openEnds >= 1 and spanOpen then
                score = score + 850
            end
        end
    end

    return score, tag
end

function AI.evaluatePointFor(r, c, p, forkMult, useGaps)
    local total, half4Count, open3Count = 0, 0, 0
    local fMult = (forkMult ~= nil) and forkMult or 1.0
    local gaps = (useGaps ~= false)
    for _, d in ipairs(DIRS) do
        local s, tag = AI.scoreLine(r, c, d[1], d[2], p, gaps)
        total = total + s
        if tag == "WIN" then return 10000000
        elseif tag == "HALF4" then half4Count = half4Count + 1
        elseif tag == "OPEN3" then open3Count = open3Count + 1 end
    end
    if fMult > 0 then
        if half4Count >= 2 then total = total + math.floor(1100000 * fMult)
        elseif half4Count >= 1 and open3Count >= 1 then total = total + math.floor(900000 * fMult)
        elseif open3Count >= 2 then total = total + math.floor(620000 * fMult) end
    end
    return total
end

function AI.getCandidates(radius)
    local n = Config.BoardSize
    local grid = State.Grid
    local candidates = {}

    if #State.History == 0 then
        local mid = math.floor((n + 1) / 2)
        return { { r = mid, c = mid } }
    end

    if n <= 3 then
        for r = 1, n do
            for c = 1, n do
                if grid[r][c] == 0 then table.insert(candidates, { r = r, c = c }) end
            end
        end
        return candidates
    end

    local rad = radius or 2
    local mark = {}
    for _, mv in ipairs(State.History) do
        local mr, mc = mv.r, mv.c
        for dr = -rad, rad do
            local r = mr + dr
            if r >= 1 and r <= n then
                for dc = -rad, rad do
                    local c = mc + dc
                    if c >= 1 and c <= n and grid[r][c] == 0 then
                        local key = cellKey(r, c)
                        if not mark[key] then
                            mark[key] = true
                            table.insert(candidates, { r = r, c = c })
                        end
                    end
                end
            end
        end
    end
    return candidates
end

function AI.pickOpeningReply()
    local mv = State.History[1]
    if not mv then return nil end
    local diagOffsets = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }
    local valid = {}
    for _, off in ipairs(diagOffsets) do
        local nr, nc = mv.r + off[1], mv.c + off[2]
        if inBounds(nr, nc) and State.Grid[nr][nc] == 0 then
            table.insert(valid, { nr, nc })
        end
    end
    if #valid > 0 then
        local pick = valid[math.random(1, #valid)]
        return pick[1], pick[2]
    end
    return nil
end

function AI.rankOnPool(pool, side, defWeight, forkMult, useGaps)
    local opp = (side == 1) and 2 or 1
    local grid = State.Grid
    local n = Config.BoardSize
    local mid = (n + 1) / 2
    local ranked = {}

    for _, cand in ipairs(pool) do
        local r, c = cand.r, cand.c
        if grid[r][c] == 0 then
            local atk = AI.evaluatePointFor(r, c, side, forkMult, useGaps)
            local def = AI.evaluatePointFor(r, c, opp, forkMult, useGaps)
            local combined
            if atk >= 10000000 then
                combined = 60000000
            elseif def >= 10000000 then
                combined = 35000000 + atk
            else
                local dist = math.abs(r - mid) + math.abs(c - mid)
                combined = atk + def * defWeight + math.max(0, (n - dist)) * 6
            end
            table.insert(ranked, { r = r, c = c, score = combined, atk = atk, def = def })
        end
    end

    table.sort(ranked, function(a, b) return a.score > b.score end)
    return ranked
end

function AI.chooseMove(side, difficulty)
    local opp = (side == 1) and 2 or 1
    local n = Config.BoardSize
    local candidates = AI.getCandidates(difficulty == "Easy" and 1 or 2)

    if #candidates == 0 then
        candidates = AI.getCandidates(2)
        if #candidates == 0 then return nil end
    end
    if #candidates == 1 then return candidates[1].r, candidates[1].c end

    if #State.History == 1 and n >= 12 and (difficulty == "Hard" or difficulty == "Master") then
        local orow, ocol = AI.pickOpeningReply()
        if orow and ocol then return orow, ocol end
    end

    if difficulty == "Easy" then
        local ranked = AI.rankOnPool(candidates, side, 0.55, 0, false)
        if #ranked == 0 then return nil end
        if ranked[1].atk >= 10000000 and math.random() < 0.75 then
            return ranked[1].r, ranked[1].c
        end
        if ranked[1].def >= 10000000 and math.random() < 0.65 then
            return ranked[1].r, ranked[1].c
        end
        local limit = math.min(6, #ranked)
        local pick = ranked[math.random(1, limit)]
        return pick.r, pick.c
    end

    if difficulty == "Medium" then
        local ranked = AI.rankOnPool(candidates, side, 0.94, 0.45, true)
        if #ranked == 0 then return nil end
        if ranked[1].atk >= 10000000 or ranked[1].def >= 10000000 or ranked[1].def >= 1200000 then
            return ranked[1].r, ranked[1].c
        end
        local topScore = ranked[1].score
        local pool = { ranked[1] }
        for i = 2, math.min(4, #ranked) do
            if ranked[i].score >= topScore * 0.78 then
                table.insert(pool, ranked[i])
            end
        end
        local pick = pool[math.random(1, #pool)]
        return pick.r, pick.c
    end

    if difficulty == "Hard" then
        local ranked = AI.rankOnPool(candidates, side, 1.12, 1.0, true)
        if #ranked == 0 then return nil end
        if ranked[1].score >= 30000000 then
            return ranked[1].r, ranked[1].c
        end

        local topK = math.min(10, #ranked)
        local checkPool = math.min(14, #ranked)
        local bestMove, bestEval = ranked[1], -1e15
        local grid = State.Grid

        for i = 1, topK do
            local mv = ranked[i]
            grid[mv.r][mv.c] = side
            local oppBest, sideFollowUp, sideThreats = 0, 0, 0
            for j = 1, checkPool do
                if j ~= i then
                    local c2 = ranked[j]
                    if grid[c2.r][c2.c] == 0 then
                        local oScore = AI.evaluatePointFor(c2.r, c2.c, opp, 1.0, true)
                        if oScore > oppBest then oppBest = oScore end
                        local sScore = AI.evaluatePointFor(c2.r, c2.c, side, 1.0, true)
                        if sScore > sideFollowUp then sideFollowUp = sScore end
                        if sScore >= 130000 then sideThreats = sideThreats + 1 end
                    end
                end
            end
            grid[mv.r][mv.c] = 0

            local evalVal = mv.score + sideFollowUp * 0.34 - oppBest * 0.50
            if sideThreats >= 2 then evalVal = evalVal + 950000 end
            if oppBest >= 10000000 then evalVal = evalVal - 22000000
            elseif oppBest >= 1200000 and mv.atk < 1200000 then evalVal = evalVal - 4000000 end

            if evalVal > bestEval then bestEval = evalVal; bestMove = mv end
        end
        return bestMove.r, bestMove.c
    end

    local ranked = AI.rankOnPool(candidates, side, 1.18, 1.15, true)
    if #ranked == 0 then return nil end
    if ranked[1].score >= 30000000 then
        return ranked[1].r, ranked[1].c
    end

    local grid = State.Grid
    local top1 = math.min(10, #ranked)
    local subPool = {}
    for i = 1, math.min(16, #ranked) do
        table.insert(subPool, { r = ranked[i].r, c = ranked[i].c })
    end

    local bestMove = ranked[1]
    local bestVal = -1e15

    for i = 1, top1 do
        local m1 = ranked[i]
        grid[m1.r][m1.c] = side

        local oppReplies = AI.rankOnPool(subPool, opp, 1.10, 1.1, true)
        local worstForAI = 1e15

        if #oppReplies == 0 then
            worstForAI = m1.score
        else
            local top2 = math.min(5, #oppReplies)
            for j = 1, top2 do
                local m2 = oppReplies[j]
                local branchVal
                if m2.atk >= 10000000 then
                    branchVal = -40000000
                else
                    grid[m2.r][m2.c] = opp
                    local aiBest3, oppBest3 = 0, 0
                    for k = 1, #subPool do
                        local c3 = subPool[k]
                        if grid[c3.r][c3.c] == 0 then
                            local s3 = AI.evaluatePointFor(c3.r, c3.c, side, 1.15, true)
                            if s3 > aiBest3 then aiBest3 = s3 end
                            local o3 = AI.evaluatePointFor(c3.r, c3.c, opp, 1.15, true)
                            if o3 > oppBest3 then oppBest3 = o3 end
                        end
                    end
                    grid[m2.r][m2.c] = 0

                    if aiBest3 >= 10000000 then
                        branchVal = 25000000 + m1.score * 0.1
                    elseif oppBest3 >= 10000000 and aiBest3 < 1300000 then
                        branchVal = -18000000
                    else
                        branchVal = m1.score * 0.55 + aiBest3 * 0.55 - m2.atk * 0.65 - oppBest3 * 0.35
                    end
                end

                if branchVal < worstForAI then
                    worstForAI = branchVal
                end
                if worstForAI <= bestVal then
                    break
                end
            end
        end

        grid[m1.r][m1.c] = 0

        if worstForAI > bestVal then
            bestVal = worstForAI
            bestMove = m1
        end
    end

    return bestMove.r, bestMove.c
end

-- ========================================================================
-- [PHẦN 05] KHỞI TẠO SCREEN GUI, NỀN ÁNH SÁNG & NÚT THU GỌN NỔI
-- ========================================================================
loadStats()

local guiParent = getGuiParent()
do
    local old = guiParent:FindFirstChild("CoCaroPro_Standalone")
    if old then pcall(function() old:Destroy() end) end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoCaroPro_Standalone"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 10000
ScreenGui.Parent = guiParent

SoundFolder = Instance.new("Folder")
SoundFolder.Name = "CaroAudio"
SoundFolder.Parent = ScreenGui

local Root = Instance.new("Frame")
Root.Name = "Root"
Root.Size = UDim2.new(1, 0, 1, 0)
Root.BackgroundColor3 = UITheme.BgMain
Root.BorderSizePixel = 0
Root.Active = true
Root.ClipsDescendants = true
Root.Parent = ScreenGui
addGradient(Root, UITheme.BgMainTop, UITheme.BgMain, 135)

-- Vầng sáng trang trí nhẹ tạo chiều sâu hiện đại
do
    local glow1 = Instance.new("Frame")
    glow1.Size = UDim2.new(0, 380, 0, 380)
    glow1.Position = UDim2.new(0, -110, 0, -100)
    glow1.BackgroundColor3 = UITheme.ColorX
    glow1.BackgroundTransparency = 0.93
    glow1.BorderSizePixel = 0
    glow1.ZIndex = 1
    glow1.Parent = Root
    addCorner(glow1, 999)

    local glow2 = Instance.new("Frame")
    glow2.Size = UDim2.new(0, 420, 0, 420)
    glow2.Position = UDim2.new(1, -260, 1, -240)
    glow2.BackgroundColor3 = UITheme.AccentCyan
    glow2.BackgroundTransparency = 0.93
    glow2.BorderSizePixel = 0
    glow2.ZIndex = 1
    glow2.Parent = Root
    addCorner(glow2, 999)
end

-- Nút nổi thu gọn dạng tròn 3D sang trọng với biểu tượng X-O sắc nét
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "FloatingReopen"
FloatBtn.Size = UDim2.fromOffset(56, 56)
FloatBtn.Position = UDim2.new(0, 18, 0, 74)
FloatBtn.BackgroundColor3 = Color3.fromRGB(20, 32, 62)
FloatBtn.BorderSizePixel = 0
FloatBtn.AutoButtonColor = false
FloatBtn.Text = ""
FloatBtn.Visible = false
FloatBtn.ZIndex = 60
FloatBtn.Parent = ScreenGui
addCorner(FloatBtn, 99)
addStroke(FloatBtn, UITheme.ColorGold, 2.2, 0.05)
addGradient(FloatBtn, Color3.fromRGB(36, 56, 102), Color3.fromRGB(14, 22, 46), 135)

do
    local innerRing = Instance.new("Frame")
    innerRing.Size = UDim2.new(1, -8, 1, -8)
    innerRing.AnchorPoint = Vector2.new(0.5, 0.5)
    innerRing.Position = UDim2.fromScale(0.5, 0.5)
    innerRing.BackgroundColor3 = Color3.fromRGB(16, 26, 52)
    innerRing.BorderSizePixel = 0
    innerRing.ZIndex = 61
    innerRing.Parent = FloatBtn
    addCorner(innerRing, 99)
    addStroke(innerRing, UITheme.AccentCyan, 1.3, 0.25)

    -- Đường lưới caro mini mờ bên trong vòng tròn
    local gH = Instance.new("Frame")
    gH.Size = UDim2.new(0.72, 0, 0, 1)
    gH.AnchorPoint = Vector2.new(0.5, 0.5)
    gH.Position = UDim2.fromScale(0.5, 0.5)
    gH.BackgroundColor3 = UITheme.StrokeSubtle
    gH.BackgroundTransparency = 0.45
    gH.BorderSizePixel = 0
    gH.ZIndex = 62
    gH.Parent = innerRing

    local gV = Instance.new("Frame")
    gV.Size = UDim2.new(0, 1, 0.72, 0)
    gV.AnchorPoint = Vector2.new(0.5, 0.5)
    gV.Position = UDim2.fromScale(0.5, 0.5)
    gV.BackgroundColor3 = UITheme.StrokeSubtle
    gV.BackgroundTransparency = 0.45
    gV.BorderSizePixel = 0
    gV.ZIndex = 62
    gV.Parent = innerRing

    -- Quân X góc trên-trái
    for _, rot in ipairs({ 45, -45 }) do
        local xb = Instance.new("Frame")
        xb.Size = UDim2.fromOffset(14, 3.2)
        xb.AnchorPoint = Vector2.new(0.5, 0.5)
        xb.Position = UDim2.fromScale(0.32, 0.34)
        xb.Rotation = rot
        xb.BackgroundColor3 = UITheme.ColorX
        xb.BorderSizePixel = 0
        xb.ZIndex = 63
        xb.Parent = innerRing
        addCorner(xb, 2)
    end

    -- Quân O góc dưới-phải
    local ob = Instance.new("Frame")
    ob.Size = UDim2.fromOffset(12, 12)
    ob.AnchorPoint = Vector2.new(0.5, 0.5)
    ob.Position = UDim2.fromScale(0.68, 0.66)
    ob.BackgroundTransparency = 1
    ob.ZIndex = 63
    ob.Parent = innerRing
    addCorner(ob, 99)
    addStroke(ob, UITheme.ColorO, 2.8, 0)

    local dragging, dragStart, startPos, moved = false, nil, nil, false
    trackConn(FloatBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; moved = false; dragStart = input.Position; startPos = FloatBtn.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 8 then moved = true end
            FloatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not moved then
                State.Minimized = false
                Root.Visible = true
                FloatBtn.Visible = false
                sfxClick()
            end
        end
    end))
end

local openHomeScreen, enterGameScreen, rebuildBoard, refreshBoardVisuals, updateTopStatus
local updateControlsUI, updateHomeUI, openExitConfirm
local startNewGame, performMove, undoMove, showHint, surrenderGame, showWinBanner, hideWinBanner, drawWinLine

-- Hộp thoại xác nhận thoát game
local ExitOverlay = Instance.new("Frame")
ExitOverlay.Size = UDim2.fromScale(1, 1)
ExitOverlay.BackgroundColor3 = Color3.fromRGB(6, 10, 20)
ExitOverlay.BackgroundTransparency = 0.32
ExitOverlay.Visible = false
ExitOverlay.Active = true
ExitOverlay.ZIndex = 80
ExitOverlay.Parent = Root

do
    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(348, 178)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.BackgroundColor3 = UITheme.BgPanel
    card.BorderSizePixel = 0
    card.ZIndex = 81
    card.Parent = ExitOverlay
    addCorner(card, 16)
    addStroke(card, UITheme.ColorDanger, 2.2, 0.1)
    addGradient(card, UITheme.BgPanelLight, UITheme.BgPanel, 135)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -24, 0, 32)
    t.Position = UDim2.fromOffset(12, 16)
    t.BackgroundTransparency = 1
    t.Text = "THOÁT CỜ CARO?"
    t.Font = FONT_MAIN
    t.TextSize = 19
    t.TextColor3 = UITheme.ColorGold
    t.ZIndex = 82
    t.Parent = card
    addTextStroke(t, 1.5, UITheme.Outline)

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -32, 0, 44)
    sub.Position = UDim2.fromOffset(16, 52)
    sub.BackgroundTransparency = 1
    sub.Text = "Bạn có muốn đóng game Cờ Caro không?\nThống kê của bạn đã được lưu tự động."
    sub.Font = FONT_BODY
    sub.TextSize = 12
    sub.TextColor3 = UITheme.TextSecondary
    sub.TextWrapped = true
    sub.ZIndex = 82
    sub.Parent = card

    makeTactileBtn(card, "Ở LẠI", UDim2.fromOffset(142, 42), UDim2.fromOffset(22, 116),
        Color3.fromRGB(62, 198, 122), Color3.fromRGB(28, 132, 78), UITheme.ColorGreen,
        { TextSize = 14, ZIndex = 82, Radius = 10, OnTap = function()
            sfxClick()
            ExitOverlay.Visible = false
        end }
    )
    makeTactileBtn(card, "THOÁT", UDim2.fromOffset(142, 42), UDim2.fromOffset(184, 116),
        Color3.fromRGB(224, 72, 82), Color3.fromRGB(154, 30, 42), UITheme.ColorDanger,
        { TextSize = 14, ZIndex = 82, Radius = 10, OnTap = function()
            ExitOverlay.Visible = false
            if _G.CoCaroProCleanup then _G.CoCaroProCleanup() end
        end }
    )
end

openExitConfirm = function()
    sfxClick()
    ExitOverlay.Visible = true
end

-- ========================================================================
-- [PHẦN 06] SẢNH CHÍNH (HOME SCREEN - VIP GOLD & LIVE BOARD PREVIEW)
-- ========================================================================
local HomeScreen = Instance.new("Frame")
HomeScreen.Name = "HomeScreen"
HomeScreen.Size = UDim2.new(1, 0, 1, 0)
HomeScreen.BackgroundTransparency = 1
HomeScreen.Visible = true
HomeScreen.ZIndex = 2
HomeScreen.Parent = Root
UI.HomeScreen = HomeScreen

local renderPreviewBoard

do
    local HomeTop = Instance.new("Frame")
    HomeTop.Size = UDim2.new(1, 0, 0, 50)
    HomeTop.BackgroundColor3 = UITheme.BgPanel
    HomeTop.BorderSizePixel = 0
    HomeTop.ZIndex = 4
    HomeTop.Parent = HomeScreen
    addGradient(HomeTop, UITheme.BgPanelLight, UITheme.BgPanel, 90)

    local topBarLine = Instance.new("Frame")
    topBarLine.Size = UDim2.new(1, 0, 0, 2)
    topBarLine.Position = UDim2.new(0, 0, 1, -2)
    topBarLine.BackgroundColor3 = UITheme.AccentPurple
    topBarLine.BackgroundTransparency = 0.45
    topBarLine.BorderSizePixel = 0
    topBarLine.ZIndex = 5
    topBarLine.Parent = HomeTop

    -- Huy hiệu X-O viền vàng góc trái
    local miniBadge = Instance.new("Frame")
    miniBadge.Size = UDim2.fromOffset(34, 34)
    miniBadge.Position = UDim2.new(0, 14, 0.5, -17)
    miniBadge.BackgroundColor3 = Color3.fromRGB(24, 34, 62)
    miniBadge.BorderSizePixel = 0
    miniBadge.ZIndex = 5
    miniBadge.Parent = HomeTop
    addCorner(miniBadge, 9)
    addStroke(miniBadge, UITheme.ColorGold, 1.6, 0.08)

    for _, rot in ipairs({ 45, -45 }) do
        local xb = Instance.new("Frame")
        xb.Size = UDim2.fromOffset(11, 2.5)
        xb.AnchorPoint = Vector2.new(0.5, 0.5)
        xb.Position = UDim2.fromOffset(11, 17)
        xb.Rotation = rot
        xb.BackgroundColor3 = UITheme.ColorX
        xb.BorderSizePixel = 0
        xb.ZIndex = 6
        xb.Parent = miniBadge
        addCorner(xb, 2)
    end
    local mo = Instance.new("Frame")
    mo.Size = UDim2.fromOffset(9, 9)
    mo.AnchorPoint = Vector2.new(0.5, 0.5)
    mo.Position = UDim2.fromOffset(24, 17)
    mo.BackgroundTransparency = 1
    mo.ZIndex = 6
    mo.Parent = miniBadge
    addCorner(mo, 99)
    addStroke(mo, UITheme.ColorO, 2.2, 0)

    local HomeBrand = Instance.new("TextLabel")
    HomeBrand.Size = UDim2.new(0, 160, 1, 0)
    HomeBrand.Position = UDim2.new(0, 56, 0, 0)
    HomeBrand.BackgroundTransparency = 1
    HomeBrand.Text = "CỜ CARO"
    HomeBrand.Font = FONT_MAIN
    HomeBrand.TextSize = 18
    HomeBrand.TextColor3 = UITheme.ColorGold
    HomeBrand.TextXAlignment = Enum.TextXAlignment.Left
    HomeBrand.ZIndex = 5
    HomeBrand.Parent = HomeTop
    addTextStroke(HomeBrand, 1.4, UITheme.Outline)

    -- Thanh trạng thái giữa TopBar giống Cờ Vua
    local StatusPill = Instance.new("Frame")
    StatusPill.Size = UDim2.new(0, 260, 0, 32)
    StatusPill.AnchorPoint = Vector2.new(0.5, 0.5)
    StatusPill.Position = UDim2.new(0.5, 0, 0.5, 0)
    StatusPill.BackgroundColor3 = Color3.fromRGB(16, 22, 42)
    StatusPill.BorderSizePixel = 0
    StatusPill.ZIndex = 5
    StatusPill.Parent = HomeTop
    addCorner(StatusPill, 10)
    addStroke(StatusPill, UITheme.StrokeSubtle, 1.4, 0.2)

    local StatusLbl = Instance.new("TextLabel")
    StatusLbl.Size = UDim2.new(1, -16, 1, 0)
    StatusLbl.Position = UDim2.fromOffset(8, 0)
    StatusLbl.BackgroundTransparency = 1
    StatusLbl.Text = "Sẵn sàng khai cuộc"
    StatusLbl.Font = FONT_BODY
    StatusLbl.TextSize = 12
    StatusLbl.TextColor3 = UITheme.AccentCyan
    StatusLbl.ZIndex = 6
    StatusLbl.Parent = StatusPill
    UI.HomeStatusLbl = StatusLbl

    local _, _, minFace = makeTactileBtn(HomeTop, "", UDim2.fromOffset(36, 32), UDim2.new(1, -88, 0.5, -16),
        Color3.fromRGB(72, 88, 126), Color3.fromRGB(40, 52, 82), UITheme.StrokeSubtle,
        { Radius = 9, ZIndex = 5, OnTap = function()
            State.Minimized = true
            Root.Visible = false
            FloatBtn.Visible = true
            sfxClick()
        end }
    )
    Icons.drawMinus(minFace, UITheme.TextPrimary, 8)

    local _, _, closeFace = makeTactileBtn(HomeTop, "", UDim2.fromOffset(36, 32), UDim2.new(1, -44, 0.5, -16),
        Color3.fromRGB(224, 68, 76), Color3.fromRGB(152, 28, 38), UITheme.ColorDanger,
        { Radius = 9, ZIndex = 5, OnTap = openExitConfirm }
    )
    Icons.drawCloseX(closeFace, UITheme.TextPrimary, 8)

    local HomeBody = Instance.new("Frame")
    HomeBody.Size = UDim2.new(1, -24, 1, -64)
    HomeBody.Position = UDim2.new(0, 12, 0, 57)
    HomeBody.BackgroundTransparency = 1
    HomeBody.ZIndex = 3
    HomeBody.Parent = HomeScreen

    -- ====================================================================
    -- CỘT TRÁI: XEM TRƯỚC BÀN CỜ + THẮNG/HÒA/THUA + CẤU HÌNH + BẮT ĐẦU
    -- ====================================================================
    local LeftCard = Instance.new("Frame")
    LeftCard.Size = UDim2.new(0.355, -6, 1, 0)
    LeftCard.BackgroundColor3 = UITheme.BgPanel
    LeftCard.BorderSizePixel = 0
    LeftCard.ZIndex = 3
    LeftCard.Parent = HomeBody
    addCorner(LeftCard, 14)
    addStroke(LeftCard, UITheme.ColorGold, 1.8, 0.12)
    addGradient(LeftCard, UITheme.BgPanelLight, UITheme.BgPanel, 135)

    -- Khung Xem Trước Bàn Cờ (tự đổi màu khi chọn Tối / Gỗ / Ngọc / Vở Ô Ly)
    local PreviewCard = Instance.new("Frame")
    PreviewCard.Size = UDim2.new(1, -20, 0.35, 0)
    PreviewCard.Position = UDim2.fromOffset(10, 10)
    PreviewCard.BackgroundColor3 = Color3.fromRGB(15, 21, 40)
    PreviewCard.BorderSizePixel = 0
    PreviewCard.ZIndex = 4
    PreviewCard.Parent = LeftCard
    addCorner(PreviewCard, 11)
    addStroke(PreviewCard, UITheme.StrokeSubtle, 1.3, 0.25)

    local PrevTitle = Instance.new("TextLabel")
    PrevTitle.Size = UDim2.new(1, 0, 0, 18)
    PrevTitle.Position = UDim2.fromOffset(0, 5)
    PrevTitle.BackgroundTransparency = 1
    PrevTitle.Text = "XEM TRƯỚC BÀN CỜ"
    PrevTitle.Font = FONT_MAIN
    PrevTitle.TextSize = 10
    PrevTitle.TextColor3 = UITheme.AccentCyan
    PrevTitle.ZIndex = 5
    PrevTitle.Parent = PreviewCard

    local PreviewOuter = Instance.new("Frame")
    PreviewOuter.Size = UDim2.new(1, -24, 1, -30)
    PreviewOuter.AnchorPoint = Vector2.new(0.5, 0)
    PreviewOuter.Position = UDim2.new(0.5, 0, 0, 24)
    PreviewOuter.BackgroundColor3 = getTheme().BoardOuter
    PreviewOuter.BorderSizePixel = 0
    PreviewOuter.ClipsDescendants = true
    PreviewOuter.ZIndex = 5
    PreviewOuter.Parent = PreviewCard
    addCorner(PreviewOuter, 8)
    addStroke(PreviewOuter, UITheme.ColorGold, 1.5, 0.15)
    UI.PreviewOuter = PreviewOuter

    local PreviewBoard = Instance.new("Frame")
    PreviewBoard.Size = UDim2.new(1, -8, 1, -8)
    PreviewBoard.AnchorPoint = Vector2.new(0.5, 0.5)
    PreviewBoard.Position = UDim2.fromScale(0.5, 0.5)
    PreviewBoard.BackgroundColor3 = getTheme().BoardBg
    PreviewBoard.BorderSizePixel = 0
    PreviewBoard.ClipsDescendants = true
    PreviewBoard.ZIndex = 6
    PreviewBoard.Parent = PreviewOuter
    addCorner(PreviewBoard, 4)
    UI.PreviewBoard = PreviewBoard

    renderPreviewBoard = function()
        local th = getTheme()
        PreviewOuter.BackgroundColor3 = th.BoardOuter
        PreviewBoard.BackgroundColor3 = th.BoardBg
        for _, ch in ipairs(PreviewBoard:GetChildren()) do
            if not ch:IsA("UICorner") then ch:Destroy() end
        end

        local cols, rows = 5, 3
        -- Lưới caro mini 5x3
        for c = 1, cols - 1 do
            local vl = Instance.new("Frame")
            vl.Size = UDim2.new(0, 1, 1, 0)
            vl.Position = UDim2.fromScale(c / cols, 0)
            vl.BackgroundColor3 = th.GridLine
            vl.BorderSizePixel = 0
            vl.ZIndex = 7
            vl.Parent = PreviewBoard
        end
        for r = 1, rows - 1 do
            local hl = Instance.new("Frame")
            hl.Size = UDim2.new(1, 0, 0, 1)
            hl.Position = UDim2.fromScale(0, r / rows)
            hl.BackgroundColor3 = th.GridLine
            hl.BorderSizePixel = 0
            hl.ZIndex = 7
            hl.Parent = PreviewBoard
        end

        -- Highlight ô đi gần nhất
        local lastCell = Instance.new("Frame")
        lastCell.Size = UDim2.fromScale(1 / cols, 1 / rows)
        lastCell.Position = UDim2.fromScale(2 / cols, 1 / rows)
        lastCell.BackgroundColor3 = th.CellLast
        lastCell.BorderSizePixel = 0
        lastCell.ZIndex = 7
        lastCell.Parent = PreviewBoard

        -- Các quân mẫu X & O sắc nét
        local samples = {
            { r = 1, c = 2, p = 1 },
            { r = 1, c = 3, p = 2 },
            { r = 2, c = 2, p = 2 },
            { r = 2, c = 3, p = 1 },
            { r = 2, c = 4, p = 2 },
            { r = 3, c = 4, p = 1 },
        }
        for _, s in ipairs(samples) do
            local cell = Instance.new("Frame")
            cell.Size = UDim2.fromScale(1 / cols, 1 / rows)
            cell.Position = UDim2.fromScale((s.c - 1) / cols, (s.r - 1) / rows)
            cell.BackgroundTransparency = 1
            cell.ZIndex = 8
            cell.Parent = PreviewBoard

            if s.p == 1 then
                for _, rot in ipairs({ 45, -45 }) do
                    local bar = Instance.new("Frame")
                    bar.Size = UDim2.new(0.58, 0, 0, 3)
                    bar.AnchorPoint = Vector2.new(0.5, 0.5)
                    bar.Position = UDim2.fromScale(0.5, 0.5)
                    bar.Rotation = rot
                    bar.BackgroundColor3 = th.PieceX
                    bar.BorderSizePixel = 0
                    bar.ZIndex = 9
                    bar.Parent = cell
                    addCorner(bar, 2)
                end
            else
                local ring = Instance.new("Frame")
                ring.Size = UDim2.fromOffset(14, 14)
                ring.AnchorPoint = Vector2.new(0.5, 0.5)
                ring.Position = UDim2.fromScale(0.5, 0.5)
                ring.BackgroundTransparency = 1
                ring.ZIndex = 9
                ring.Parent = cell
                addCorner(ring, 99)
                addStroke(ring, th.PieceO, 2.6, 0)
            end
        end
    end

    -- 3 Thẻ Thống Kê (THẮNG / HÒA / THUA) giống Cờ Vua
    local StatsRow = Instance.new("Frame")
    StatsRow.Size = UDim2.new(1, -20, 0.15, 0)
    StatsRow.Position = UDim2.new(0, 10, 0.37, 10)
    StatsRow.BackgroundTransparency = 1
    StatsRow.ZIndex = 4
    StatsRow.Parent = LeftCard

    local function makeStatMini(xScale, titleTxt, valCol)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0.315, 0, 1, 0)
        box.Position = UDim2.new(xScale, 0, 0, 0)
        box.BackgroundColor3 = Color3.fromRGB(16, 22, 42)
        box.BorderSizePixel = 0
        box.ZIndex = 4
        box.Parent = StatsRow
        addCorner(box, 9)
        addStroke(box, UITheme.StrokeSubtle, 1.2, 0.25)

        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(1, -4, 0.54, 0)
        val.Position = UDim2.new(0, 2, 0.08, 0)
        val.BackgroundTransparency = 1
        val.Text = "0"
        val.Font = FONT_MAIN
        val.TextSize = 15
        val.TextColor3 = valCol
        val.ZIndex = 5
        val.Parent = box

        local sub = Instance.new("TextLabel")
        sub.Size = UDim2.new(1, -4, 0.32, 0)
        sub.Position = UDim2.new(0, 2, 0.62, 0)
        sub.BackgroundTransparency = 1
        sub.Text = titleTxt
        sub.Font = FONT_BODY
        sub.TextSize = 9
        sub.TextColor3 = UITheme.TextMuted
        sub.ZIndex = 5
        sub.Parent = box
        return val
    end

    UI.StatWinLbl  = makeStatMini(0,     "THẮNG", UITheme.ColorGreen)
    UI.StatDrawLbl = makeStatMini(0.342, "HÒA",   UITheme.ColorGold)
    UI.StatLossLbl = makeStatMini(0.684, "THUA",  UITheme.ColorX)

    -- Khung CẤU HÌNH ĐÃ CHỌN giống ảnh 3
    local SummaryBox = Instance.new("Frame")
    SummaryBox.Size = UDim2.new(1, -20, 0.46, -68)
    SummaryBox.Position = UDim2.new(0, 10, 0.54, 10)
    SummaryBox.BackgroundColor3 = Color3.fromRGB(15, 21, 40)
    SummaryBox.BorderSizePixel = 0
    SummaryBox.ZIndex = 4
    SummaryBox.Parent = LeftCard
    addCorner(SummaryBox, 10)
    addStroke(SummaryBox, UITheme.StrokeSubtle, 1.2, 0.25)

    local SumTitle = Instance.new("TextLabel")
    SumTitle.Size = UDim2.new(1, -16, 0, 16)
    SumTitle.Position = UDim2.fromOffset(10, 6)
    SumTitle.BackgroundTransparency = 1
    SumTitle.Text = "CẤU HÌNH ĐÃ CHỌN"
    SumTitle.Font = FONT_MAIN
    SumTitle.TextSize = 9
    SumTitle.TextColor3 = UITheme.TextMuted
    SumTitle.TextXAlignment = Enum.TextXAlignment.Left
    SumTitle.ZIndex = 5
    SumTitle.Parent = SummaryBox

    local SumBody = Instance.new("TextLabel")
    SumBody.Size = UDim2.new(1, -18, 1, -24)
    SumBody.Position = UDim2.fromOffset(10, 22)
    SumBody.BackgroundTransparency = 1
    SumBody.Text = ""
    SumBody.Font = FONT_BODY
    SumBody.TextSize = 10
    SumBody.TextColor3 = UITheme.TextPrimary
    SumBody.TextXAlignment = Enum.TextXAlignment.Left
    SumBody.TextYAlignment = Enum.TextYAlignment.Top
    SumBody.TextWrapped = true
    SumBody.ZIndex = 5
    SumBody.Parent = SummaryBox
    UI.SummaryBodyLbl = SumBody

    -- Nút BẮT ĐẦU VÁN CỜ 3D xanh lá lớn ở đáy cột trái
    makeTactileBtn(LeftCard, "BẮT ĐẦU VÁN CỜ",
        UDim2.new(1, -20, 0, 42), UDim2.new(0, 10, 1, -52),
        Color3.fromRGB(64, 214, 126), Color3.fromRGB(24, 134, 72), UITheme.ColorGreen,
        { Radius = 12, Depth = 4, TextSize = 15, ZIndex = 4, OnTap = function()
            sfxClick()
            enterGameScreen()
        end }
    )

    -- ====================================================================
    -- CỘT PHẢI: CÁC KHUNG CON ĐẸP MẮT GIỐNG CỜ VUA (KHÔNG BỊ CẮT ĐẦU)
    -- ====================================================================
    local RightCard = Instance.new("ScrollingFrame")
    RightCard.Size = UDim2.new(0.645, -4, 1, 0)
    RightCard.Position = UDim2.new(0.355, 4, 0, 0)
    RightCard.BackgroundColor3 = UITheme.BgPanel
    RightCard.BorderSizePixel = 0
    RightCard.ScrollBarThickness = 4
    RightCard.ScrollBarImageColor3 = UITheme.StrokeStrong
    RightCard.AutomaticCanvasSize = Enum.AutomaticSize.Y
    RightCard.CanvasSize = UDim2.new(0, 0, 0, 0)
    RightCard.ZIndex = 3
    RightCard.Parent = HomeBody
    addCorner(RightCard, 14)
    addStroke(RightCard, UITheme.StrokeSubtle, 1.5, 0.15)
    addGradient(RightCard, UITheme.BgPanelLight, UITheme.BgPanel, 135)

    local rPad = Instance.new("UIPadding")
    rPad.PaddingTop = UDim.new(0, 10)
    rPad.PaddingBottom = UDim.new(0, 12)
    rPad.PaddingLeft = UDim.new(0, 10)
    rPad.PaddingRight = UDim.new(0, 10)
    rPad.Parent = RightCard

    local rList = Instance.new("UIListLayout")
    rList.SortOrder = Enum.SortOrder.LayoutOrder
    rList.Padding = UDim.new(0, 8)
    rList.Parent = RightCard

    local function makeSubCard(titleText, order, totalH)
        local box = Instance.new("Frame")
        box.LayoutOrder = order
        box.Size = UDim2.new(1, 0, 0, totalH)
        box.BackgroundColor3 = Color3.fromRGB(15, 21, 40)
        box.BorderSizePixel = 0
        box.ZIndex = 4
        box.Parent = RightCard
        addCorner(box, 11)
        addStroke(box, UITheme.StrokeSubtle, 1.3, 0.25)

        local hdr = Instance.new("TextLabel")
        hdr.Size = UDim2.new(1, -18, 0, 16)
        hdr.Position = UDim2.fromOffset(10, 6)
        hdr.BackgroundTransparency = 1
        hdr.Text = titleText
        hdr.Font = FONT_MAIN
        hdr.TextSize = 10
        hdr.TextColor3 = UITheme.AccentCyan
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.ZIndex = 5
        hdr.Parent = box

        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, -16, 1, -28)
        content.Position = UDim2.fromOffset(8, 24)
        content.BackgroundTransparency = 1
        content.ZIndex = 5
        content.Parent = box
        return box, content
    end

    -- 1. CHẾ ĐỘ CHƠI (Đưa 2 Người Chơi & Đấu Với Máy lên trên cùng)
    local _, modeHolder = makeSubCard("CHẾ ĐỘ CHƠI", 1, 64)
    UI.HomeModeBtns = {}
    local modeDefs = {
        { key = "AI",  label = "Đấu Với Máy",  x = 0,     top = Color3.fromRGB(62, 164, 236), bot = Color3.fromRGB(28, 96, 174) },
        { key = "PVP", label = "2 Người Chơi", x = 0.512, top = Color3.fromRGB(168, 96, 242), bot = Color3.fromRGB(102, 42, 184) },
    }
    for _, md in ipairs(modeDefs) do
        local btn, lbl, face, st = makeTactileBtn(modeHolder, md.label,
            UDim2.new(0.488, 0, 1, 0), UDim2.fromScale(md.x, 0),
            md.top, md.bot, UITheme.Outline,
            { Radius = 10, Depth = 3, TextSize = 13, ZIndex = 5, OnTap = function()
                Config.Mode = md.key
                sfxClick()
                updateHomeUI()
            end }
        )
        UI.HomeModeBtns[md.key] = { btn = btn, lbl = lbl, face = face, stroke = st }
    end

    -- 2. CHỌN MÀN CHƠI (2 hàng x 4 ô gọn gàng)
    local _, stageHolder = makeSubCard("CHỌN MÀN CHƠI", 2, 114)
    UI.HomeStageBtns = {}
    for idx, stg in ipairs(STAGES) do
        local col = (idx - 1) % 4
        local row = math.floor((idx - 1) / 4)
        local card = Instance.new("TextButton")
        card.Size = UDim2.new(0.238, 0, 0, 40)
        card.Position = UDim2.new(col * 0.254, 0, 0, row * 44)
        card.BackgroundColor3 = UITheme.BgCard
        card.BorderSizePixel = 0
        card.AutoButtonColor = false
        card.Text = ""
        card.ZIndex = 5
        card.Parent = stageHolder
        addCorner(card, 9)
        local st = addStroke(card, UITheme.StrokeSubtle, 1.4, 0.25)

        local t1 = Instance.new("TextLabel")
        t1.Size = UDim2.new(1, 0, 0, 19)
        t1.Position = UDim2.new(0, 0, 0, 4)
        t1.BackgroundTransparency = 1
        t1.Text = stg.title
        t1.Font = FONT_MAIN
        t1.TextSize = 13
        t1.TextColor3 = UITheme.TextPrimary
        t1.ZIndex = 6
        t1.Parent = card

        local t2 = Instance.new("TextLabel")
        t2.Size = UDim2.new(1, 0, 0, 13)
        t2.Position = UDim2.new(0, 0, 0, 23)
        t2.BackgroundTransparency = 1
        t2.Text = stg.sub
        t2.Font = FONT_BODY
        t2.TextSize = 9
        t2.TextColor3 = UITheme.TextSecondary
        t2.ZIndex = 6
        t2.Parent = card

        local szVal = stg.size
        bindInstantTap(card, function()
            Config.BoardSize = szVal
            sfxClick()
            updateHomeUI()
        end)
        UI.HomeStageBtns[szVal] = { card = card, stroke = st, t1 = t1 }
    end

    -- 3. ĐỘ KHÓ MÁY (4 nút 3D màu nổi bật giống Cờ Vua, không còn Xu)
    local diffSubCard, diffHolder = makeSubCard("ĐỘ KHÓ MÁY", 3, 64)
    UI.DiffSubCard = diffSubCard
    UI.HomeDiffBtns = {}
    for idx, d in ipairs(DIFF_META) do
        local btn, lbl, face, st = makeTactileBtn(diffHolder, d.label,
            UDim2.new(0.238, 0, 1, 0), UDim2.fromScale((idx - 1) * 0.254, 0),
            d.top, d.bot, UITheme.Outline,
            { Radius = 10, Depth = 3, TextSize = 12, ZIndex = 5, OnTap = function()
                Config.Difficulty = d.key
                sfxClick()
                updateHomeUI()
            end }
        )
        UI.HomeDiffBtns[d.key] = { btn = btn, lbl = lbl, face = face, stroke = st, meta = d }
    end

    -- 4. CHỦ ĐỀ BÀN CỜ (4 nút 3D theo màu chủ đề giống ảnh 3, xóa chấm tròn đứng trước)
    local _, themeHolder = makeSubCard("CHỦ ĐỀ BÀN CỜ", 4, 64)
    UI.HomeThemeBtns = {}
    for idx, key in ipairs(THEME_ORDER) do
        local th = BoardThemes[key]
        local btn, lbl, face, st = makeTactileBtn(themeHolder, th.Name,
            UDim2.new(0.238, 0, 1, 0), UDim2.fromScale((idx - 1) * 0.254, 0),
            th.BtnTop, th.BtnBot, UITheme.Outline,
            { Radius = 10, Depth = 3, TextSize = 12, ZIndex = 5, OnTap = function()
                Config.ThemeKey = key
                saveStats()
                sfxClick()
                updateHomeUI()
            end }
        )
        UI.HomeThemeBtns[key] = { btn = btn, lbl = lbl, face = face, stroke = st }
    end

    -- 5. TÙY CHỌN TRẬN ĐẤU (Thời gian / Quân / Chặn 2 đầu)
    local _, optHolder = makeSubCard("TÙY CHỌN TRẬN ĐẤU", 5, 64)

    local function makeHomeOptBtn(parent, xScale, wScale, text, topC, botC, onTap)
        local btn, lbl, face, st = makeTactileBtn(parent, text,
            UDim2.new(wScale, 0, 1, 0), UDim2.fromScale(xScale, 0),
            topC, botC, UITheme.StrokeSubtle,
            { Radius = 9, Depth = 3, TextSize = 11, ZIndex = 5, OnTap = onTap }
        )
        return btn, lbl, st
    end

    UI.HomeTimeSingleBtn, UI.HomeTimeSingleLbl, UI.HomeTimeSingleStroke = makeHomeOptBtn(
        optHolder, 0, 0.39, "Thời gian: Không hẹn giờ",
        Color3.fromRGB(54, 108, 186), Color3.fromRGB(28, 62, 126),
        function()
            local curIdx = 1
            for i, v in ipairs(TIME_CYCLE) do
                if v == Config.TurnTimeLimit then curIdx = i; break end
            end
            Config.TurnTimeLimit = TIME_CYCLE[(curIdx % #TIME_CYCLE) + 1]
            sfxClick()
            updateHomeUI()
        end
    )

    UI.HomeSideBtn, UI.HomeSideLbl, UI.HomeSideStroke = makeHomeOptBtn(
        optHolder, 0.408, 0.254, "Quân: X",
        Color3.fromRGB(168, 64, 78), Color3.fromRGB(108, 34, 48),
        function()
            Config.PlayerSide = (Config.PlayerSide == 1) and 2 or 1
            sfxClick()
            updateHomeUI()
        end
    )

    UI.HomeRuleBtn, UI.HomeRuleLbl, UI.HomeRuleStroke = makeHomeOptBtn(
        optHolder, 0.68, 0.32, "Chặn 2 đầu: Bật",
        Color3.fromRGB(156, 118, 44), Color3.fromRGB(98, 70, 24),
        function()
            Config.BlockTwoEnds = not Config.BlockTwoEnds
            sfxClick()
            updateHomeUI()
        end
    )
end

-- ========================================================================
-- [PHẦN 07] MÀN HÌNH CHƠI GAME (GAME SCREEN - HUD & BÀN CỜ 3D)
-- ========================================================================
local GameScreen = Instance.new("Frame")
GameScreen.Name = "GameScreen"
GameScreen.Size = UDim2.new(1, 0, 1, 0)
GameScreen.BackgroundTransparency = 1
GameScreen.Visible = false
GameScreen.ZIndex = 2
GameScreen.Parent = Root
UI.GameScreen = GameScreen

do
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 54)
    TopBar.BackgroundColor3 = UITheme.BgPanel
    TopBar.BorderSizePixel = 0
    TopBar.ZIndex = 4
    TopBar.Parent = GameScreen
    addGradient(TopBar, UITheme.BgPanelLight, UITheme.BgPanel, 90)

    local topBarLine = Instance.new("Frame")
    topBarLine.Size = UDim2.new(1, 0, 0, 2)
    topBarLine.Position = UDim2.new(0, 0, 1, -2)
    topBarLine.BackgroundColor3 = UITheme.AccentCyan
    topBarLine.BackgroundTransparency = 0.55
    topBarLine.BorderSizePixel = 0
    topBarLine.ZIndex = 5
    topBarLine.Parent = TopBar

    -- Nút Home 3D tím-xanh về Sảnh Chính
    local _, _, homeFace = makeTactileBtn(TopBar, "", UDim2.fromOffset(38, 36), UDim2.new(0, 12, 0.5, -18),
        Color3.fromRGB(142, 74, 218), Color3.fromRGB(88, 34, 162), UITheme.AccentPurple,
        { Radius = 10, ZIndex = 5, OnTap = function()
            sfxClick()
            openHomeScreen()
        end }
    )
    Icons.drawHome(homeFace, UITheme.TextPrimary, 8)

    local StageInfoLabel = Instance.new("TextLabel")
    StageInfoLabel.Size = UDim2.new(0, 150, 0, 18)
    StageInfoLabel.Position = UDim2.new(0, 58, 0, 8)
    StageInfoLabel.BackgroundTransparency = 1
    StageInfoLabel.Text = "Màn 15x15"
    StageInfoLabel.Font = FONT_MAIN
    StageInfoLabel.TextSize = 13
    StageInfoLabel.TextColor3 = UITheme.TextPrimary
    StageInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    StageInfoLabel.ZIndex = 5
    StageInfoLabel.Parent = TopBar
    UI.StageInfoLabel = StageInfoLabel

    local ClockLabel = Instance.new("TextLabel")
    ClockLabel.Size = UDim2.new(0, 175, 0, 16)
    ClockLabel.Position = UDim2.new(0, 58, 0, 28)
    ClockLabel.BackgroundTransparency = 1
    ClockLabel.Text = "00:00  |  X 0 - 0 O"
    ClockLabel.Font = FONT_BODY
    ClockLabel.TextSize = 11
    ClockLabel.TextColor3 = UITheme.TextSecondary
    ClockLabel.TextXAlignment = Enum.TextXAlignment.Left
    ClockLabel.ZIndex = 5
    ClockLabel.Parent = TopBar
    UI.ClockLabel = ClockLabel

    -- Bảng trạng thái lượt đi trung tâm (nổi bật + thanh đếm ngược mượt)
    local TurnPill = Instance.new("Frame")
    TurnPill.Size = UDim2.new(0, 238, 0, 36)
    TurnPill.AnchorPoint = Vector2.new(0.5, 0.5)
    TurnPill.Position = UDim2.new(0.5, 0, 0.5, 0)
    TurnPill.BackgroundColor3 = Color3.fromRGB(20, 26, 50)
    TurnPill.BorderSizePixel = 0
    TurnPill.ClipsDescendants = true
    TurnPill.ZIndex = 5
    TurnPill.Parent = TopBar
    addCorner(TurnPill, 12)
    addGradient(TurnPill, Color3.fromRGB(30, 38, 72), Color3.fromRGB(16, 22, 44), 90)
    UI.TurnStroke = addStroke(TurnPill, UITheme.ColorX, 1.8, 0.1)

    local TurnLabel = Instance.new("TextLabel")
    TurnLabel.Size = UDim2.new(1, -12, 1, -4)
    TurnLabel.Position = UDim2.new(0, 6, 0, 0)
    TurnLabel.BackgroundTransparency = 1
    TurnLabel.Text = "Lượt: X  |  Nước: 0"
    TurnLabel.Font = FONT_MAIN
    TurnLabel.TextSize = 13
    TurnLabel.TextColor3 = UITheme.TextPrimary
    TurnLabel.ZIndex = 6
    TurnLabel.Parent = TurnPill
    addTextStroke(TurnLabel, 1.2, UITheme.Outline)
    UI.TurnLabel = TurnLabel

    local TimerBarBg = Instance.new("Frame")
    TimerBarBg.Size = UDim2.new(1, 0, 0, 4)
    TimerBarBg.Position = UDim2.new(0, 0, 1, -4)
    TimerBarBg.BackgroundColor3 = UITheme.BgMain
    TimerBarBg.BorderSizePixel = 0
    TimerBarBg.Visible = false
    TimerBarBg.ZIndex = 6
    TimerBarBg.Parent = TurnPill
    UI.TimerBarBg = TimerBarBg

    local TimerBarFill = Instance.new("Frame")
    TimerBarFill.Size = UDim2.new(1, 0, 1, 0)
    TimerBarFill.BackgroundColor3 = UITheme.ColorGold
    TimerBarFill.BorderSizePixel = 0
    TimerBarFill.ZIndex = 7
    TimerBarFill.Parent = TimerBarBg
    UI.TimerBarFill = TimerBarFill

    local _, _, minFace = makeTactileBtn(TopBar, "", UDim2.fromOffset(36, 34), UDim2.new(1, -88, 0.5, -17),
        Color3.fromRGB(54, 72, 112), Color3.fromRGB(32, 44, 76), UITheme.AccentCyan,
        { Radius = 9, ZIndex = 5, OnTap = function()
            State.Minimized = true
            Root.Visible = false
            FloatBtn.Visible = true
            sfxClick()
        end }
    )
    Icons.drawMinus(minFace, UITheme.TextPrimary, 8)

    local _, _, closeFace = makeTactileBtn(TopBar, "", UDim2.fromOffset(36, 34), UDim2.new(1, -44, 0.5, -17),
        Color3.fromRGB(224, 68, 76), Color3.fromRGB(152, 28, 38), UITheme.ColorDanger,
        { Radius = 9, ZIndex = 5, OnTap = openExitConfirm }
    )
    Icons.drawCloseX(closeFace, UITheme.TextPrimary, 8)
end

local MainArea = Instance.new("Frame")
MainArea.Size = UDim2.new(1, -20, 1, -66)
MainArea.Position = UDim2.new(0, 10, 0, 60)
MainArea.BackgroundTransparency = 1
MainArea.ZIndex = 3
MainArea.Parent = GameScreen

local BoardContainer = Instance.new("Frame")
BoardContainer.Size = UDim2.new(1, -252, 1, 0)
BoardContainer.BackgroundColor3 = getTheme().BoardOuter
BoardContainer.BorderSizePixel = 0
BoardContainer.ClipsDescendants = true
BoardContainer.ZIndex = 3
BoardContainer.Parent = MainArea
addCorner(BoardContainer, 14)
addStroke(BoardContainer, UITheme.StrokeStrong, 1.8, 0.25)
UI.BoardContainer = BoardContainer

local AlertStrip = Instance.new("TextLabel")
AlertStrip.Size = UDim2.new(0, 276, 0, 26)
AlertStrip.AnchorPoint = Vector2.new(0.5, 0)
AlertStrip.Position = UDim2.new(0.5, 0, 0, 8)
AlertStrip.BackgroundColor3 = Color3.fromRGB(26, 22, 44)
AlertStrip.BackgroundTransparency = 0.05
AlertStrip.BorderSizePixel = 0
AlertStrip.Text = ""
AlertStrip.Font = FONT_MAIN
AlertStrip.TextSize = 11
AlertStrip.TextColor3 = UITheme.ColorGold
AlertStrip.Visible = false
AlertStrip.ZIndex = 25
AlertStrip.Parent = BoardContainer
addCorner(AlertStrip, 8)
addStroke(AlertStrip, UITheme.ColorGold, 1.5, 0.15)
UI.AlertStrip = AlertStrip

local BoardScroll = Instance.new("ScrollingFrame")
BoardScroll.Size = UDim2.new(1, -10, 1, -10)
BoardScroll.Position = UDim2.new(0, 5, 0, 5)
BoardScroll.BackgroundTransparency = 1
BoardScroll.BorderSizePixel = 0
BoardScroll.ScrollBarThickness = 5
BoardScroll.ScrollBarImageColor3 = UITheme.StrokeStrong
BoardScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
BoardScroll.ScrollingDirection = Enum.ScrollingDirection.XY
BoardScroll.CanvasSize = UDim2.new(0, 500, 0, 500)
BoardScroll.ZIndex = 4
BoardScroll.Parent = BoardContainer
UI.BoardScroll = BoardScroll

local BoardFrame = Instance.new("Frame")
BoardFrame.Size = UDim2.new(0, 450, 0, 450)
BoardFrame.BackgroundColor3 = getTheme().BoardBg
BoardFrame.BorderSizePixel = 0
BoardFrame.ClipsDescendants = true
BoardFrame.ZIndex = 4
BoardFrame.Parent = BoardScroll
addCorner(BoardFrame, 6)
addStroke(BoardFrame, UITheme.StrokeStrong, 2, 0.15)
UI.BoardFrame = BoardFrame

local GridLayer = Instance.new("Frame")
GridLayer.Size = UDim2.new(1, 0, 1, 0)
GridLayer.BackgroundTransparency = 1
GridLayer.ZIndex = 5
GridLayer.Parent = BoardFrame

local HighlightLayer = Instance.new("Frame")
HighlightLayer.Size = UDim2.new(1, 0, 1, 0)
HighlightLayer.BackgroundTransparency = 1
HighlightLayer.ZIndex = 6
HighlightLayer.Parent = BoardFrame

local PiecesLayer = Instance.new("Frame")
PiecesLayer.Size = UDim2.new(1, 0, 1, 0)
PiecesLayer.BackgroundTransparency = 1
PiecesLayer.ZIndex = 8
PiecesLayer.Parent = BoardFrame

local WinLineLayer = Instance.new("Frame")
WinLineLayer.Size = UDim2.new(1, 0, 1, 0)
WinLineLayer.BackgroundTransparency = 1
WinLineLayer.ZIndex = 12
WinLineLayer.Parent = BoardFrame

local InputOverlay = Instance.new("TextButton")
InputOverlay.Size = UDim2.new(1, 0, 1, 0)
InputOverlay.BackgroundTransparency = 1
InputOverlay.Text = ""
InputOverlay.AutoButtonColor = false
InputOverlay.ZIndex = 15
InputOverlay.Parent = BoardFrame

bindInstantTap(InputOverlay, function(screenPos)
    if State.GameOver or State.AIThinking then return end
    if Config.Mode == "AI" and State.CurrentTurn ~= Config.PlayerSide then return end

    local absPos = BoardFrame.AbsolutePosition
    local cs = Config.CellSize
    local c = math.floor((screenPos.X - absPos.X) / cs) + 1
    local r = math.floor((screenPos.Y - absPos.Y) / cs) + 1
    if not inBounds(r, c) or State.Grid[r][c] ~= 0 then return end

    if Config.ConfirmTwoTap then
        if State.PendingCell and State.PendingCell.r == r and State.PendingCell.c == c then
            State.PendingCell = nil
            performMove(r, c)
        else
            State.PendingCell = { r = r, c = c }
            sfxClick()
            refreshBoardVisuals()
        end
    else
        performMove(r, c)
    end
end)

-- Bảng thông báo Thắng / Thua / Hòa 3D
do
    local Banner = Instance.new("Frame")
    Banner.Size = UDim2.new(0, 326, 0, 168)
    Banner.AnchorPoint = Vector2.new(0.5, 0.5)
    Banner.Position = UDim2.new(0.5, 0, 0.5, 0)
    Banner.BackgroundColor3 = UITheme.BgPanel
    Banner.BorderSizePixel = 0
    Banner.Visible = false
    Banner.ZIndex = 35
    Banner.Parent = BoardContainer
    addCorner(Banner, 16)
    addGradient(Banner, UITheme.BgPanelLight, UITheme.BgPanel, 135)
    UI.BannerStroke = addStroke(Banner, UITheme.ColorGold, 2.4, 0.08)
    UI.WinBanner = Banner

    local BannerTitle = Instance.new("TextLabel")
    BannerTitle.Size = UDim2.new(1, -24, 0, 38)
    BannerTitle.Position = UDim2.new(0, 12, 0, 18)
    BannerTitle.BackgroundTransparency = 1
    BannerTitle.Text = "BẠN ĐÃ THẮNG!"
    BannerTitle.Font = FONT_MAIN
    BannerTitle.TextSize = 22
    BannerTitle.TextColor3 = UITheme.ColorGold
    BannerTitle.ZIndex = 36
    BannerTitle.Parent = Banner
    addTextStroke(BannerTitle, 1.6, UITheme.Outline)
    UI.BannerTitle = BannerTitle

    local BannerSub = Instance.new("TextLabel")
    BannerSub.Size = UDim2.new(1, -24, 0, 40)
    BannerSub.Position = UDim2.new(0, 12, 0, 58)
    BannerSub.BackgroundTransparency = 1
    BannerSub.Text = ""
    BannerSub.Font = FONT_BODY
    BannerSub.TextSize = 13
    BannerSub.TextColor3 = UITheme.TextSecondary
    BannerSub.TextWrapped = true
    BannerSub.ZIndex = 36
    BannerSub.Parent = Banner
    UI.BannerSub = BannerSub

    makeTactileBtn(Banner, "Chơi ván mới", UDim2.fromOffset(142, 40), UDim2.new(0, 16, 1, -52),
        Color3.fromRGB(54, 196, 114), Color3.fromRGB(24, 128, 72), UITheme.ColorGreen,
        { Radius = 10, ZIndex = 36, TextSize = 13, OnTap = function()
            sfxClick()
            startNewGame()
        end }
    )
    makeTactileBtn(Banner, "Xem bàn cờ", UDim2.fromOffset(136, 40), UDim2.new(1, -152, 1, -52),
        Color3.fromRGB(54, 74, 118), Color3.fromRGB(30, 44, 78), UITheme.StrokeStrong,
        { Radius = 10, ZIndex = 36, TextSize = 13, OnTap = function()
            sfxClick()
            hideWinBanner()
        end }
    )
end

-- ========================================================================
-- [PHẦN 08] BẢNG ĐIỀU KHIỂN PHẢI (3D TACTILE CONTROLS + ZOOM)
-- ========================================================================
do
    local SidePanel = Instance.new("ScrollingFrame")
    SidePanel.Name = "SidePanel"
    SidePanel.Size = UDim2.new(0, 242, 1, 0)
    SidePanel.Position = UDim2.new(1, -242, 0, 0)
    SidePanel.BackgroundColor3 = UITheme.BgPanel
    SidePanel.BorderSizePixel = 0
    SidePanel.ScrollBarThickness = 4
    SidePanel.ScrollBarImageColor3 = UITheme.StrokeStrong
    SidePanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SidePanel.CanvasSize = UDim2.new(0, 0, 0, 0)
    SidePanel.ZIndex = 3
    SidePanel.Parent = MainArea
    addCorner(SidePanel, 14)
    addStroke(SidePanel, UITheme.StrokeSubtle, 1.5, 0.1)
    addGradient(SidePanel, UITheme.BgPanelLight, UITheme.BgPanel, 135)

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = SidePanel

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 7)
    layout.Parent = SidePanel

    local function makeSectionLabel(text, order)
        local lbl = Instance.new("TextLabel")
        lbl.LayoutOrder = order
        lbl.Size = UDim2.new(1, 0, 0, 16)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.Font = FONT_MAIN
        lbl.TextSize = 11
        lbl.TextColor3 = UITheme.AccentCyan
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 4
        lbl.Parent = SidePanel
        return lbl
    end

    makeSectionLabel("THAO TÁC NHANH", 1)

    local QuickRow1 = Instance.new("Frame")
    QuickRow1.LayoutOrder = 2
    QuickRow1.Size = UDim2.new(1, 0, 0, 38)
    QuickRow1.BackgroundTransparency = 1
    QuickRow1.ZIndex = 4
    QuickRow1.Parent = SidePanel

    makeTactileBtn(QuickRow1, "Ván mới", UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0, 0),
        Color3.fromRGB(48, 184, 112), Color3.fromRGB(22, 118, 68), UITheme.ColorGreen,
        { Radius = 9, TextSize = 12, ZIndex = 4, OnTap = function()
            sfxClick()
            startNewGame()
        end }
    )

    makeTactileBtn(QuickRow1, "Đi lại", UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0.52, 0),
        Color3.fromRGB(46, 146, 208), Color3.fromRGB(24, 84, 146), UITheme.AccentCyan,
        { Radius = 9, TextSize = 11, ZIndex = 4, OnTap = function()
            sfxClick()
            undoMove()
        end }
    )

    local QuickRow2 = Instance.new("Frame")
    QuickRow2.LayoutOrder = 3
    QuickRow2.Size = UDim2.new(1, 0, 0, 38)
    QuickRow2.BackgroundTransparency = 1
    QuickRow2.ZIndex = 4
    QuickRow2.Parent = SidePanel

    makeTactileBtn(QuickRow2, "Gợi ý", UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0, 0),
        Color3.fromRGB(218, 162, 44), Color3.fromRGB(154, 98, 18), UITheme.ColorGold,
        { Radius = 9, TextSize = 11, ZIndex = 4, OnTap = function()
            sfxClick()
            showHint()
        end }
    )

    makeTactileBtn(QuickRow2, "Đầu hàng", UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0.52, 0),
        Color3.fromRGB(204, 64, 76), Color3.fromRGB(134, 28, 38), UITheme.ColorDanger,
        { Radius = 9, TextSize = 12, ZIndex = 4, OnTap = function()
            sfxClick()
            surrenderGame()
        end }
    )

    makeSectionLabel("TIỆN ÍCH", 4)

    local function makeToggle(order, initText, onTap)
        local b = Instance.new("TextButton")
        b.LayoutOrder = order
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = UITheme.BgCard
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Text = initText
        b.Font = FONT_MAIN
        b.TextSize = 11
        b.TextColor3 = UITheme.TextPrimary
        b.ZIndex = 4
        b.Parent = SidePanel
        addCorner(b, 8)
        local st = addStroke(b, UITheme.StrokeSubtle, 1.3, 0.25)
        bindInstantTap(b, onTap)
        return b, st
    end

    UI.TwoTapBtn, UI.TwoTapStroke = makeToggle(5, "2 chạm xác nhận: Tắt", function()
        Config.ConfirmTwoTap = not Config.ConfirmTwoTap
        State.PendingCell = nil
        sfxClick()
        updateControlsUI()
        refreshBoardVisuals()
    end)

    UI.NumBtn, UI.NumStroke = makeToggle(6, "Số thứ tự nước đi: Tắt", function()
        Config.ShowMoveNumbers = not Config.ShowMoveNumbers
        sfxClick()
        updateControlsUI()
        refreshBoardVisuals()
    end)

    UI.SoundBtn, UI.SoundStroke = makeToggle(7, "Âm thanh: Bật", function()
        Config.SoundEnabled = not Config.SoundEnabled
        if Config.SoundEnabled then sfxClick() end
        updateControlsUI()
    end)

    UI.ResetStatsBtn, UI.ResetStatsStroke = makeToggle(8, "Đặt lại thống kê", function()
        local now = os.clock()
        if (now - State.ResetConfirmAt) <= 3.0 then
            State.ResetConfirmAt = 0
            Stats.Wins, Stats.Losses, Stats.Draws, Stats.Streak, Stats.BestStreak = 0, 0, 0, 0, 0
            State.SessionX, State.SessionO = 0, 0
            saveStats()
            sfxClick()
            UI.ResetStatsBtn.Text = "Đặt lại thống kê"
            updateTopStatus()
        else
            State.ResetConfirmAt = now
            sfxWarn()
            UI.ResetStatsBtn.Text = "Chạm lần nữa để xóa!"
            task.delay(3.1, function()
                if not State.Destroyed and State.ResetConfirmAt == now then
                    UI.ResetStatsBtn.Text = "Đặt lại thống kê"
                end
            end)
        end
    end)
    UI.ResetStatsBtn.BackgroundColor3 = Color3.fromRGB(58, 26, 36)
    UI.ResetStatsBtn.TextColor3 = UITheme.ColorX
    UI.ResetStatsStroke.Color = UITheme.ColorDanger

    makeSectionLabel("PHÓNG TO / THU NHỎ", 9)

    local ZoomRow = Instance.new("Frame")
    ZoomRow.LayoutOrder = 10
    ZoomRow.Size = UDim2.new(1, 0, 0, 36)
    ZoomRow.BackgroundTransparency = 1
    ZoomRow.ZIndex = 4
    ZoomRow.Parent = SidePanel

    local _, _, zoFace = makeTactileBtn(ZoomRow, "", UDim2.new(0.28, 0, 1, 0), UDim2.fromScale(0, 0),
        Color3.fromRGB(48, 66, 108), Color3.fromRGB(28, 40, 72), UITheme.AccentCyan,
        { Radius = 9, ZIndex = 4, OnTap = function()
            Config.CellSize = math.max(16, Config.CellSize - 4)
            sfxClick()
            rebuildBoard(true)
        end }
    )
    Icons.drawMinus(zoFace, UITheme.AccentCyan, 7)

    makeTactileBtn(ZoomRow, "Vừa màn", UDim2.new(0.40, 0, 1, 0), UDim2.fromScale(0.30, 0),
        Color3.fromRGB(36, 86, 126), Color3.fromRGB(22, 54, 86), UITheme.StrokeStrong,
        { Radius = 9, TextSize = 11, ZIndex = 4, OnTap = function()
            local availW = math.max(180, BoardScroll.AbsoluteSize.X - 18)
            local availH = math.max(180, BoardScroll.AbsoluteSize.Y - 18)
            local maxFit = (Config.BoardSize <= 3 and 92) or 44
            local minFit = (Config.BoardSize >= 35 and 24) or 20
            local fit = math.floor(math.min(availW, availH) / Config.BoardSize)
            Config.CellSize = math.clamp(fit, minFit, maxFit)
            sfxClick()
            rebuildBoard(false)
        end }
    )

    local _, _, ziFace = makeTactileBtn(ZoomRow, "", UDim2.new(0.28, 0, 1, 0), UDim2.fromScale(0.72, 0),
        Color3.fromRGB(48, 66, 108), Color3.fromRGB(28, 40, 72), UITheme.AccentCyan,
        { Radius = 9, ZIndex = 4, OnTap = function()
            local maxZoom = (Config.BoardSize <= 3) and 96 or 48
            Config.CellSize = math.min(maxZoom, Config.CellSize + 4)
            sfxClick()
            rebuildBoard(true)
        end }
    )
    Icons.drawPlus(ziFace, UITheme.AccentCyan, 7)
end

-- ========================================================================
-- [PHẦN 09] VẼ BÀN CỜ & QUÂN CỜ 3D SẮC NÉT + HIỆU ỨNG PHÁO SÁNG KHI THẮNG
-- ========================================================================
local function createPieceNode(r, c, side, animate)
    local th = getTheme()
    local cs = Config.CellSize
    local holder = Instance.new("Frame")
    holder.Name = "P_" .. r .. "_" .. c
    holder.Size = UDim2.new(0, cs, 0, cs)
    holder.Position = UDim2.new(0, (c - 1) * cs, 0, (r - 1) * cs)
    holder.BackgroundTransparency = 1
    holder.ZIndex = 8
    holder.Parent = PiecesLayer

    local targetVisual
    if side == 1 then
        local xWrap = Instance.new("Frame")
        xWrap.Size = UDim2.new(0.70, 0, 0.70, 0)
        xWrap.AnchorPoint = Vector2.new(0.5, 0.5)
        xWrap.Position = UDim2.new(0.5, 0, 0.5, 0)
        xWrap.BackgroundTransparency = 1
        xWrap.ZIndex = 8
        xWrap.Parent = holder

        for _, rot in ipairs({ 45, -45 }) do
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0.96, 0, 0.21, 0)
            bar.AnchorPoint = Vector2.new(0.5, 0.5)
            bar.Position = UDim2.new(0.5, 0, 0.5, 0)
            bar.Rotation = rot
            bar.BackgroundColor3 = th.PieceX
            bar.BorderSizePixel = 0
            bar.ZIndex = 8
            bar.Parent = xWrap
            addCorner(bar, 5)
            addStroke(bar, UITheme.Outline, 1, 0.35)
        end
        targetVisual = xWrap
    else
        local ring = Instance.new("Frame")
        ring.Size = UDim2.new(0.62, 0, 0.62, 0)
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.new(0.5, 0, 0.5, 0)
        ring.BackgroundTransparency = 1
        ring.ZIndex = 8
        ring.Parent = holder
        addCorner(ring, 40)
        addStroke(ring, th.PieceO, math.clamp(cs * 0.095, 2.5, 5.4), 0)
        targetVisual = ring
    end

    local numLbl = Instance.new("TextLabel")
    numLbl.Size = UDim2.new(1, -2, 0, 10)
    numLbl.Position = UDim2.new(0, 1, 1, -10)
    numLbl.BackgroundTransparency = 1
    numLbl.Text = ""
    numLbl.Font = FONT_BODY
    numLbl.TextSize = 8
    numLbl.TextColor3 = th.NumText
    numLbl.TextXAlignment = Enum.TextXAlignment.Right
    numLbl.Visible = false
    numLbl.ZIndex = 10
    numLbl.Parent = holder

    if animate and targetVisual then
        local finalSize = targetVisual.Size
        targetVisual.Size = UDim2.new(0.24, 0, 0.24, 0)
        TweenService:Create(
            targetVisual,
            TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = finalSize }
        ):Play()
    end

    return { holder = holder, numLbl = numLbl }
end

drawWinLine = function()
    for _, child in ipairs(WinLineLayer:GetChildren()) do child:Destroy() end
    if #State.WinCells < 2 then return end

    local first, last = State.WinCells[1], State.WinCells[#State.WinCells]
    local cs = Config.CellSize
    local x1, y1 = (first[2] - 0.5) * cs, (first[1] - 0.5) * cs
    local x2, y2 = (last[2] - 0.5) * cs, (last[1] - 0.5) * cs
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy) + cs * 0.45
    local cx, cy = (x1 + x2) / 2, (y1 + y2) / 2

    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 0, 0, math.clamp(cs * 0.14, 4, 6.5))
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.new(0, cx, 0, cy)
    line.Rotation = math.deg(math.atan2(dy, dx))
    line.BackgroundColor3 = getTheme().WinLine
    line.BorderSizePixel = 0
    line.ZIndex = 13
    line.Parent = WinLineLayer
    addCorner(line, 4)
    addStroke(line, UITheme.Outline, 1.2, 0.25)

    TweenService:Create(
        line,
        TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.new(0, len, 0, line.Size.Y.Offset) }
    ):Play()

    -- Hieu ung hat phao sang chuc mung nhe nhang quanh duong thang
    for k = 1, 10 do
        local sp = Instance.new("Frame")
        sp.Size = UDim2.fromOffset(7, 7)
        sp.AnchorPoint = Vector2.new(0.5, 0.5)
        sp.Position = UDim2.fromOffset(cx, cy)
        sp.Rotation = 45
        sp.BackgroundColor3 = (k % 2 == 0) and UITheme.ColorGold or UITheme.AccentCyan
        sp.BorderSizePixel = 0
        sp.ZIndex = 14
        sp.Parent = WinLineLayer
        addCorner(sp, 2)
        local ang = math.rad(k * 36 + math.random(-12, 12))
        local dist = math.random(28, 62)
        TweenService:Create(sp, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.fromOffset(cx + math.cos(ang) * dist, cy + math.sin(ang) * dist),
            Size = UDim2.fromOffset(2, 2),
            BackgroundTransparency = 1,
        }):Play()
        task.delay(0.58, function() if sp and sp.Parent then sp:Destroy() end end)
    end
end

local function centerBoardScroll()
    task.defer(function()
        if State.Destroyed then return end
        local cw, ch = BoardScroll.CanvasSize.X.Offset, BoardScroll.CanvasSize.Y.Offset
        local vw, vh = BoardScroll.AbsoluteSize.X, BoardScroll.AbsoluteSize.Y
        BoardScroll.CanvasPosition = Vector2.new(
            math.max(0, math.floor((cw - vw) / 2)),
            math.max(0, math.floor((ch - vh) / 2))
        )
    end)
end

rebuildBoard = function(preserveScroll)
    local th = getTheme()
    BoardContainer.BackgroundColor3 = th.BoardOuter
    BoardFrame.BackgroundColor3 = th.BoardBg

    for _, child in ipairs(GridLayer:GetChildren()) do child:Destroy() end
    for _, child in ipairs(HighlightLayer:GetChildren()) do child:Destroy() end
    for _, child in ipairs(PiecesLayer:GetChildren()) do child:Destroy() end
    for _, child in ipairs(WinLineLayer:GetChildren()) do child:Destroy() end
    UI.PieceNodes = {}

    local n, cs = Config.BoardSize, Config.CellSize
    local totalPx = n * cs

    BoardFrame.Size = UDim2.new(0, totalPx, 0, totalPx)
    local vw, vh = math.max(180, BoardScroll.AbsoluteSize.X), math.max(180, BoardScroll.AbsoluteSize.Y)
    local padX, padY = math.max(14, math.floor((vw - totalPx) / 2)), math.max(14, math.floor((vh - totalPx) / 2))

    BoardFrame.Position = UDim2.new(0, padX, 0, padY)
    BoardScroll.CanvasSize = UDim2.new(0, totalPx + padX * 2, 0, totalPx + padY * 2)

    for i = 1, n - 1 do
        local vLine = Instance.new("Frame")
        vLine.Size = UDim2.new(0, 1, 1, 0)
        vLine.Position = UDim2.new(0, i * cs, 0, 0)
        vLine.BackgroundColor3 = th.GridLine
        vLine.BorderSizePixel = 0
        vLine.ZIndex = 5
        vLine.Parent = GridLayer

        local hLine = Instance.new("Frame")
        hLine.Size = UDim2.new(1, 0, 0, 1)
        hLine.Position = UDim2.new(0, 0, 0, i * cs)
        hLine.BackgroundColor3 = th.GridLine
        hLine.BorderSizePixel = 0
        hLine.ZIndex = 5
        hLine.Parent = GridLayer
    end

    if n >= 12 then
        local mid = math.floor((n + 1) / 2)
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 7, 0, 7)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.new(0, (mid - 0.5) * cs, 0, (mid - 0.5) * cs)
        dot.BackgroundColor3 = th.CenterDot
        dot.BorderSizePixel = 0
        dot.ZIndex = 5
        dot.Parent = GridLayer
        addCorner(dot, 4)
    end

    for _, mv in ipairs(State.History) do
        UI.PieceNodes[cellKey(mv.r, mv.c)] = createPieceNode(mv.r, mv.c, mv.p, false)
    end

    refreshBoardVisuals()
    if State.GameOver and #State.WinCells >= 2 then drawWinLine() end
    if not preserveScroll then centerBoardScroll() end
end

refreshBoardVisuals = function()
    local th, cs = getTheme(), Config.CellSize
    for _, child in ipairs(HighlightLayer:GetChildren()) do child:Destroy() end

    local function placeHighlight(r, c, color, borderStroke)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0, cs - 1, 0, cs - 1)
        f.Position = UDim2.new(0, (c - 1) * cs + 1, 0, (r - 1) * cs + 1)
        f.BackgroundColor3 = color
        f.BorderSizePixel = 0
        f.ZIndex = 6
        f.Parent = HighlightLayer
        if borderStroke then addStroke(f, borderStroke, 1.8, 0.05) end
    end

    if State.HintCell and State.Grid[State.HintCell.r] and State.Grid[State.HintCell.r][State.HintCell.c] == 0 then
        placeHighlight(State.HintCell.r, State.HintCell.c, th.CellHint, UITheme.ColorGreen)
    end
    if State.PendingCell and State.Grid[State.PendingCell.r] and State.Grid[State.PendingCell.r][State.PendingCell.c] == 0 then
        placeHighlight(State.PendingCell.r, State.PendingCell.c, th.CellPending, UITheme.ColorGold)
    end
    local lastMove = State.History[#State.History]
    if lastMove and not State.GameOver then
        placeHighlight(lastMove.r, lastMove.c, th.CellLast, th.WinLine)
    end
    for _, cell in ipairs(State.WinCells) do
        placeHighlight(cell[1], cell[2], th.CellWin, nil)
    end

    for idx, mv in ipairs(State.History) do
        local node = UI.PieceNodes[cellKey(mv.r, mv.c)]
        if node then
            node.numLbl.Text = Config.ShowMoveNumbers and tostring(idx) or ""
            node.numLbl.Visible = Config.ShowMoveNumbers
        end
    end
end

-- ========================================================================
-- [PHẦN 10] CẬP NHẬT SẢNH CHÍNH, TRẠNG THÁI TRONG TRẬN & CHUYỂN MÀN HÌNH
-- ========================================================================
updateHomeUI = function()
    if UI.StatWinLbl then UI.StatWinLbl.Text = tostring(Stats.Wins) end
    if UI.StatDrawLbl then UI.StatDrawLbl.Text = tostring(Stats.Draws) end
    if UI.StatLossLbl then UI.StatLossLbl.Text = tostring(Stats.Losses) end

    for key, pack in pairs(UI.HomeModeBtns) do
        local active = (Config.Mode == key)
        pack.stroke.Color = active and UITheme.ColorGold or UITheme.Outline
        pack.stroke.Thickness = active and 2.4 or 1.4
        pack.stroke.Transparency = active and 0 or 0.2
    end

    for sz, pack in pairs(UI.HomeStageBtns) do
        local active = (Config.BoardSize == sz)
        pack.card.BackgroundColor3 = active and UITheme.BgActive or UITheme.BgCard
        pack.stroke.Color = active and UITheme.ColorGold or UITheme.StrokeSubtle
        pack.stroke.Thickness = active and 2.2 or 1.3
        pack.t1.TextColor3 = active and UITheme.ColorGold or UITheme.TextPrimary
    end

    for key, pack in pairs(UI.HomeDiffBtns) do
        local active = (Config.Difficulty == key)
        pack.stroke.Color = active and UITheme.ColorGold or UITheme.Outline
        pack.stroke.Thickness = active and 2.4 or 1.4
        pack.stroke.Transparency = active and 0 or 0.25
    end

    for key, pack in pairs(UI.HomeThemeBtns) do
        local active = (Config.ThemeKey == key)
        pack.stroke.Color = active and UITheme.ColorGold or UITheme.Outline
        pack.stroke.Thickness = active and 2.4 or 1.4
        pack.stroke.Transparency = active and 0 or 0.25
    end

    local timeTxt = (Config.TurnTimeLimit == 0) and "Không hẹn giờ" or (Config.TurnTimeLimit .. " giây/lượt")
    if UI.HomeTimeSingleLbl then
        UI.HomeTimeSingleLbl.Text = (Config.TurnTimeLimit == 0) and "Thời gian: Không hẹn giờ" or ("Thời gian: " .. Config.TurnTimeLimit .. "s")
        UI.HomeTimeSingleStroke.Color = (Config.TurnTimeLimit == 0) and UITheme.StrokeStrong or UITheme.ColorGold
    end

    if UI.HomeSideLbl then
        UI.HomeSideLbl.Text = (Config.PlayerSide == 1) and "Quân: X" or "Quân: O"
        UI.HomeSideStroke.Color = (Config.PlayerSide == 1) and UITheme.ColorX or UITheme.AccentCyan
    end

    local ruleAllowed = getWinLength(Config.BoardSize) >= 5
    local ruleTxt = ruleAllowed and (Config.BlockTwoEnds and "Bật" or "Tắt") or "Tự do (3x3)"
    if UI.HomeRuleLbl then
        if ruleAllowed then
            UI.HomeRuleLbl.Text = Config.BlockTwoEnds and "Chặn 2 đầu: Bật" or "Chặn 2 đầu: Tắt"
            UI.HomeRuleStroke.Color = Config.BlockTwoEnds and UITheme.ColorGold or UITheme.StrokeSubtle
        else
            UI.HomeRuleLbl.Text = "3x3: Tự do"
            UI.HomeRuleStroke.Color = UITheme.StrokeSubtle
        end
    end

    local modeTxt = (Config.Mode == "AI") and ("Đấu Máy • " .. getDiffLabel(Config.Difficulty)) or "2 Người Chơi"
    local sideTxt = (Config.PlayerSide == 1) and "Quân X" or "Quân O"
    if UI.HomeStatusLbl then
        UI.HomeStatusLbl.Text = string.format("%s  •  Màn %dx%d", modeTxt, Config.BoardSize, Config.BoardSize)
    end
    if UI.SummaryBodyLbl then
        UI.SummaryBodyLbl.Text = string.format(
            "Chế độ: %s\nMàn: %dx%d • %s • %s\nBàn cờ: %s • Chặn 2 đầu: %s",
            modeTxt, Config.BoardSize, Config.BoardSize, sideTxt, timeTxt, getTheme().Name, ruleTxt
        )
    end

    if renderPreviewBoard then renderPreviewBoard() end
end

openHomeScreen = function()
    State.Screen = "HOME"
    State.ActiveMatchId = State.ActiveMatchId + 1
    State.AIThinking = false
    HomeScreen.Visible = true
    GameScreen.Visible = false
    updateHomeUI()
end

enterGameScreen = function()
    State.Screen = "GAME"
    HomeScreen.Visible = false
    GameScreen.Visible = true
    task.defer(function()
        if not State.Destroyed then startNewGame(true) end
    end)
end

updateTopStatus = function()
    local moves = #State.History
    UI.StageInfoLabel.Text = string.format("Màn %dx%d", Config.BoardSize, Config.BoardSize)

    if State.GameOver then
        if State.IsDraw then
            UI.TurnLabel.Text = "HÒA CỜ!  |  Nước: " .. moves
            UI.TurnStroke.Color = UITheme.ColorGold
        elseif State.Winner == 1 then
            UI.TurnLabel.Text = "QUÂN X THẮNG!  |  Nước: " .. moves
            UI.TurnStroke.Color = UITheme.ColorX
        else
            UI.TurnLabel.Text = "QUÂN O THẮNG!  |  Nước: " .. moves
            UI.TurnStroke.Color = UITheme.AccentCyan
        end
    elseif State.AIThinking then
        UI.TurnLabel.Text = "Máy đang suy nghĩ...  |  Nước: " .. moves
        UI.TurnStroke.Color = UITheme.ColorGold
    else
        local sym = (State.CurrentTurn == 1) and "X" or "O"
        local timeSuffix = (Config.TurnTimeLimit > 0) and string.format("  |  %ds", math.ceil(State.TurnTimeLeft)) or ("  |  Nước: " .. moves)
        UI.TurnLabel.Text = "Lượt: " .. sym .. timeSuffix
        UI.TurnStroke.Color = (State.CurrentTurn == 1) and UITheme.ColorX or UITheme.AccentCyan
    end

    UI.ClockLabel.Text = string.format("%s  |  X %d - %d O", formatTime(State.MatchElapsed), State.SessionX, State.SessionO)

    if State.ThreatAlert ~= "" and not State.GameOver then
        UI.AlertStrip.Text = State.ThreatAlert
        UI.AlertStrip.Visible = true
    else
        UI.AlertStrip.Visible = false
    end
end

updateControlsUI = function()
    UI.TimerBarBg.Visible = (Config.TurnTimeLimit > 0 and not State.GameOver)

    UI.TwoTapBtn.Text = Config.ConfirmTwoTap and "2 chạm xác nhận: Bật" or "2 chạm xác nhận: Tắt"
    UI.TwoTapBtn.TextColor3 = Config.ConfirmTwoTap and UITheme.ColorGreen or UITheme.TextSecondary
    UI.TwoTapStroke.Color = Config.ConfirmTwoTap and UITheme.ColorGreen or UITheme.StrokeSubtle

    UI.NumBtn.Text = Config.ShowMoveNumbers and "Số thứ tự nước đi: Bật" or "Số thứ tự nước đi: Tắt"
    UI.NumBtn.TextColor3 = Config.ShowMoveNumbers and UITheme.AccentCyan or UITheme.TextSecondary
    UI.NumStroke.Color = Config.ShowMoveNumbers and UITheme.AccentCyan or UITheme.StrokeSubtle

    UI.SoundBtn.Text = Config.SoundEnabled and "Âm thanh: Bật" or "Âm thanh: Tắt"
    UI.SoundBtn.TextColor3 = Config.SoundEnabled and UITheme.AccentCyan or UITheme.TextSecondary
    UI.SoundStroke.Color = Config.SoundEnabled and UITheme.StrokeStrong or UITheme.StrokeSubtle

    local oldIcon = UI.SoundBtn:FindFirstChild("SpeakerIcon")
    if oldIcon then oldIcon:Destroy() end
    Icons.drawSpeaker(UI.SoundBtn, not Config.SoundEnabled, Config.SoundEnabled and UITheme.AccentCyan or UITheme.TextMuted)
end

showWinBanner = function(titleText, subText, accentColor)
    UI.BannerTitle.Text = titleText
    UI.BannerTitle.TextColor3 = accentColor or UITheme.ColorGold
    UI.BannerStroke.Color = accentColor or UITheme.ColorGold
    UI.BannerSub.Text = subText
    UI.WinBanner.Visible = true
end

hideWinBanner = function()
    UI.WinBanner.Visible = false
end

-- ========================================================================
-- [PHẦN 11] LUỒNG NƯỚC ĐI, AI, ĐẦU HÀNG, ĐI LẠI & ĐỒNG HỒ LƯỢT
-- ========================================================================
local function finishMatch(winnerSide, reasonText)
    State.GameOver = true
    State.Winner = winnerSide
    State.ThreatAlert = ""
    UI.TimerBarBg.Visible = false

    if winnerSide == 1 then State.SessionX = State.SessionX + 1
    elseif winnerSide == 2 then State.SessionO = State.SessionO + 1 end

    local titleText, subText, accent
    if Config.Mode == "AI" then
        if winnerSide == Config.PlayerSide then
            Stats.Wins = Stats.Wins + 1
            Stats.Streak = Stats.Streak + 1
            if Stats.Streak > Stats.BestStreak then Stats.BestStreak = Stats.Streak end
            saveStats()
            titleText = "BẠN ĐÃ THẮNG!"
            subText = string.format("Chuỗi thắng: %d  •  Hoàn thành sau %d nước", Stats.Streak, #State.History)
            accent = UITheme.ColorGreen
        else
            Stats.Losses = Stats.Losses + 1
            Stats.Streak = 0
            saveStats()
            titleText = "MÁY ĐÃ THẮNG!"
            subText = reasonText or "Thử lại ván mới hoặc bật Gợi ý nhé"
            accent = UITheme.ColorX
        end
    else
        local sym = (winnerSide == 1) and "QUÂN X" or "QUÂN O"
        titleText = sym .. " THẮNG!"
        subText = reasonText or string.format("Hoàn thành sau %d nước đi", #State.History)
        accent = (winnerSide == 1) and UITheme.ColorX or UITheme.AccentCyan
    end

    refreshBoardVisuals()
    if #State.WinCells >= 2 then drawWinLine() end
    updateTopStatus()
    showWinBanner(titleText, subText, accent)
end

local function triggerAITurn()
    if State.GameOver or State.Destroyed or State.Screen ~= "GAME" or Config.Mode ~= "AI" then return end
    local aiSide = (Config.PlayerSide == 1) and 2 or 1
    if State.CurrentTurn ~= aiSide then return end

    State.AIThinking = true
    updateTopStatus()
    local matchId = State.ActiveMatchId

    task.delay(0.18, function()
        if State.Destroyed or State.GameOver or State.ActiveMatchId ~= matchId then return end
        local r, c = AI.chooseMove(aiSide, Config.Difficulty)
        State.AIThinking = false
        if r and c and State.Grid[r][c] == 0 then
            performMove(r, c)
        else
            updateTopStatus()
        end
    end)
end

performMove = function(r, c)
    if State.GameOver or not inBounds(r, c) or State.Grid[r][c] ~= 0 then return end

    local p = State.CurrentTurn
    State.Grid[r][c] = p
    table.insert(State.History, { r = r, c = c, p = p })
    State.HintCell = nil
    State.PendingCell = nil
    State.TurnTimeLeft = Config.TurnTimeLimit
    UI.TimerBarFill.Size = UDim2.new(1, 0, 1, 0)
    sfxPlace(p)

    UI.PieceNodes[cellKey(r, c)] = createPieceNode(r, c, p, true)

    local winLine = checkWinAt(r, c, p)
    if winLine then
        State.WinCells = winLine
        sfxWin()
        finishMatch(p)
        return
    end

    if isBoardFull() then
        State.GameOver = true
        State.IsDraw = true
        State.ThreatAlert = ""
        UI.TimerBarBg.Visible = false
        if Config.Mode == "AI" then
            Stats.Draws = Stats.Draws + 1
            saveStats()
        end
        refreshBoardVisuals()
        updateTopStatus()
        showWinBanner("HÒA CỜ!", "Bàn cờ đã kín không còn nước đi", UITheme.ColorGold)
        return
    end

    State.ThreatAlert = detectThreatAfterMove(r, c, p)
    if State.ThreatAlert ~= "" then sfxWarn() end

    State.CurrentTurn = (p == 1) and 2 or 1
    refreshBoardVisuals()
    updateTopStatus()

    if Config.Mode == "AI" and State.CurrentTurn ~= Config.PlayerSide then
        triggerAITurn()
    end
end

surrenderGame = function()
    if State.GameOver or State.AIThinking or #State.History == 0 then return end
    local loser = (Config.Mode == "AI") and Config.PlayerSide or State.CurrentTurn
    local winner = (loser == 1) and 2 or 1
    sfxWarn()
    finishMatch(winner, "Đối thủ đã đầu hàng")
end

local function showTempAlert(msg)
    State.ThreatAlert = msg
    UI.AlertStrip.Text = msg
    UI.AlertStrip.Visible = true
    local token = os.clock()
    State.TempAlertToken = token
    task.delay(2.4, function()
        if not State.Destroyed and State.TempAlertToken == token and State.ThreatAlert == msg then
            State.ThreatAlert = ""
            UI.AlertStrip.Visible = false
        end
    end)
end

undoMove = function()
    if State.AIThinking or #State.History == 0 then return end

    local steps = 1
    if Config.Mode == "AI" then
        if not State.GameOver and State.CurrentTurn == Config.PlayerSide and #State.History >= 2 then
            steps = 2
        elseif State.GameOver and State.Winner ~= Config.PlayerSide and #State.History >= 2 then
            steps = 2
        end
    end

    for _ = 1, steps do
        local last = table.remove(State.History)
        if last then
            State.Grid[last.r][last.c] = 0
            State.CurrentTurn = last.p
            local key = cellKey(last.r, last.c)
            if UI.PieceNodes[key] then
                UI.PieceNodes[key].holder:Destroy()
                UI.PieceNodes[key] = nil
            end
        end
    end

    State.GameOver = false
    State.Winner = 0
    State.IsDraw = false
    State.WinCells = {}
    State.HintCell = nil
    State.PendingCell = nil
    State.ThreatAlert = ""
    State.TurnTimeLeft = Config.TurnTimeLimit
    UI.TimerBarFill.Size = UDim2.new(1, 0, 1, 0)
    for _, child in ipairs(WinLineLayer:GetChildren()) do child:Destroy() end
    hideWinBanner()

    refreshBoardVisuals()
    updateControlsUI()
    updateTopStatus()
end

showHint = function()
    if State.GameOver or State.AIThinking then return end
    if State.HintCell then return end
    local r, c = AI.chooseMove(State.CurrentTurn, "Master")
    if r and c then
        State.HintCell = { r = r, c = c }
        refreshBoardVisuals()
        updateTopStatus()
    end
end

startNewGame = function(forceRebuild)
    State.ActiveMatchId = State.ActiveMatchId + 1
    State.CurrentTurn = 1
    State.GameOver = false
    State.Winner = 0
    State.IsDraw = false
    State.AIThinking = false
    State.History = {}
    State.WinCells = {}
    State.HintCell = nil
    State.PendingCell = nil
    State.ThreatAlert = ""
    State.MatchElapsed = 0
    State.TurnTimeLeft = Config.TurnTimeLimit
    UI.TimerBarFill.Size = UDim2.new(1, 0, 1, 0)
    hideWinBanner()

    initGrid()

    local availW = math.max(180, BoardScroll.AbsoluteSize.X - 20)
    local availH = math.max(180, BoardScroll.AbsoluteSize.Y - 20)
    if Config.BoardSize <= 3 then
        Config.CellSize = math.clamp(math.floor(math.min(availW, availH) / 3.4), 56, 92)
    elseif Config.BoardSize <= 15 then
        Config.CellSize = math.clamp(math.floor(math.min(availW, availH) / Config.BoardSize), 22, 38)
    else
        Config.CellSize = 26
    end

    rebuildBoard(not forceRebuild)
    updateControlsUI()
    updateTopStatus()

    if Config.Mode == "AI" and Config.PlayerSide == 2 then
        triggerAITurn()
    end
end

task.spawn(function()
    while not State.Destroyed do
        task.wait(0.25)
        if not State.Destroyed and State.Screen == "GAME" and not State.GameOver and not State.Minimized and #State.History > 0 then
            State.MatchElapsed = State.MatchElapsed + 0.25
            if Config.TurnTimeLimit > 0 and not State.AIThinking then
                State.TurnTimeLeft = math.max(0, State.TurnTimeLeft - 0.25)
                local ratio = math.clamp(State.TurnTimeLeft / Config.TurnTimeLimit, 0, 1)
                UI.TimerBarFill.Size = UDim2.new(ratio, 0, 1, 0)
                UI.TimerBarFill.BackgroundColor3 = (ratio <= 0.3) and UITheme.ColorX or UITheme.ColorGold

                if State.TurnTimeLeft <= 0 then
                    local winner = (State.CurrentTurn == 1) and 2 or 1
                    sfxWarn()
                    finishMatch(winner, string.format("Hết %d giây suy nghĩ!", Config.TurnTimeLimit))
                else
                    updateTopStatus()
                end
            else
                UI.ClockLabel.Text = string.format("%s  |  X %d - %d O", formatTime(State.MatchElapsed), State.SessionX, State.SessionO)
            end
        end
    end
end)

-- ========================================================================
-- [PHẦN 12] PHÍM TẮT PC & DỌN DẸP TOÀN BỘ SCRIPT
-- ========================================================================
trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or State.Destroyed then return end
    if State.Screen == "GAME" and Root.Visible then
        if input.KeyCode == Enum.KeyCode.Z then
            undoMove()
        elseif input.KeyCode == Enum.KeyCode.R then
            startNewGame()
        elseif input.KeyCode == Enum.KeyCode.H then
            showHint()
        end
    end
    if input.KeyCode == Enum.KeyCode.M then
        State.Minimized = not State.Minimized
        Root.Visible = not State.Minimized
        FloatBtn.Visible = State.Minimized
    end
end))

_G.CoCaroProCleanup = function()
    State.Destroyed = true
    State.ActiveMatchId = State.ActiveMatchId + 1
    for _, conn in ipairs(UI.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    UI.Connections = {}
    if ScreenGui and ScreenGui.Parent then
        pcall(function() ScreenGui:Destroy() end)
    end
    _G.CoCaroProCleanup = nil
end

openHomeScreen()
