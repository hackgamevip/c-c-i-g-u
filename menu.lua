-- ============================================================
-- CO VUA 2D PRO (CHESS) v1.0 - LUAT QUOC TE + AI ALPHA-BETA + 4 BAN CO + PHONG CAP + GOI Y
-- Full-Screen Mobile & PC | Tu dong luu ky luc | Phim tat PC: RightShift
-- ============================================================
local _ok, _err = pcall(function()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

local GUI_NAME = "CoVuaPro_Standalone"
local SAVE_FILE = "CoVuaPro_Save_" .. tostring(player.UserId) .. ".json"

local THEME = {
	Outline    = Color3.fromRGB(10, 12, 20),
	TextMain   = Color3.fromRGB(224, 228, 236),
	TextMuted  = Color3.fromRGB(154, 164, 184),
	TextGold   = Color3.fromRGB(234, 194, 72),
	TextCyan   = Color3.fromRGB(98, 206, 232),
	TextGreen  = Color3.fromRGB(98, 208, 134),
	TextRed    = Color3.fromRGB(228, 92, 98),
	TextPurple = Color3.fromRGB(186, 132, 232),
	FontHead   = Enum.Font.GothamSemibold,
	FontBold   = Enum.Font.GothamBlack,
	FontBody   = Enum.Font.GothamMedium,
}

local BOARD_THEMES = {
	{ Id = "wood",   Name = "Gỗ Cổ Điển",   Light = Color3.fromRGB(236, 212, 174), Dark = Color3.fromRGB(168, 114, 72),  Border = Color3.fromRGB(92, 56, 32),  LastL = Color3.fromRGB(238, 224, 118), LastD = Color3.fromRGB(194, 166, 66) },
	{ Id = "green",  Name = "Giải Đấu",     Light = Color3.fromRGB(234, 236, 208), Dark = Color3.fromRGB(114, 152, 86),  Border = Color3.fromRGB(58, 86, 46),  LastL = Color3.fromRGB(242, 234, 118), LastD = Color3.fromRGB(184, 198, 72) },
	{ Id = "marble", Name = "Cẩm Thạch",    Light = Color3.fromRGB(224, 230, 238), Dark = Color3.fromRGB(118, 136, 164), Border = Color3.fromRGB(56, 68, 94),  LastL = Color3.fromRGB(186, 224, 246), LastD = Color3.fromRGB(116, 174, 212) },
	{ Id = "royal",  Name = "Hoàng Gia",    Light = Color3.fromRGB(218, 208, 236), Dark = Color3.fromRGB(112, 82, 158),  Border = Color3.fromRGB(64, 42, 108), LastL = Color3.fromRGB(228, 198, 138), LastD = Color3.fromRGB(168, 132, 96) },
}

local PIECE_VAL = { P = 100, N = 320, B = 330, R = 500, Q = 900, K = 20000 }
local PIECE_MAT = { P = 1, N = 3, B = 3, R = 5, Q = 9, K = 0 }
local PIECE_NAME_VI = { K = "Vua", Q = "Hậu", R = "Xe", B = "Tượng", N = "Mã", P = "Tốt" }
local FILES = { "a", "b", "c", "d", "e", "f", "g", "h" }

-- Piece-Square Tables (tu goc nhin quan Trang, hang 1 = tren cung / hang 8 cua co vua)
local PST = {
	P = {
		{  0,  0,  0,  0,  0,  0,  0,  0 },
		{ 50, 50, 50, 50, 50, 50, 50, 50 },
		{ 10, 10, 20, 30, 30, 20, 10, 10 },
		{  5,  5, 10, 25, 25, 10,  5,  5 },
		{  0,  0,  0, 22, 22,  0,  0,  0 },
		{  5, -5,-10,  0,  0,-10, -5,  5 },
		{  5, 10, 10,-20,-20, 10, 10,  5 },
		{  0,  0,  0,  0,  0,  0,  0,  0 },
	},
	N = {
		{-50,-40,-30,-30,-30,-30,-40,-50 },
		{-40,-20,  0,  0,  0,  0,-20,-40 },
		{-30,  0, 10, 15, 15, 10,  0,-30 },
		{-30,  5, 15, 20, 20, 15,  5,-30 },
		{-30,  0, 15, 20, 20, 15,  0,-30 },
		{-30,  5, 10, 15, 15, 10,  5,-30 },
		{-40,-20,  0,  5,  5,  0,-20,-40 },
		{-50,-40,-30,-30,-30,-30,-40,-50 },
	},
	B = {
		{-20,-10,-10,-10,-10,-10,-10,-20 },
		{-10,  0,  0,  0,  0,  0,  0,-10 },
		{-10,  0,  5, 10, 10,  5,  0,-10 },
		{-10,  5,  5, 10, 10,  5,  5,-10 },
		{-10,  0, 10, 10, 10, 10,  0,-10 },
		{-10, 10, 10, 10, 10, 10, 10,-10 },
		{-10,  5,  0,  0,  0,  0,  5,-10 },
		{-20,-10,-10,-10,-10,-10,-10,-20 },
	},
	R = {
		{  0,  0,  0,  0,  0,  0,  0,  0 },
		{  5, 10, 10, 10, 10, 10, 10,  5 },
		{ -5,  0,  0,  0,  0,  0,  0, -5 },
		{ -5,  0,  0,  0,  0,  0,  0, -5 },
		{ -5,  0,  0,  0,  0,  0,  0, -5 },
		{ -5,  0,  0,  0,  0,  0,  0, -5 },
		{ -5,  0,  0,  0,  0,  0,  0, -5 },
		{  0,  0,  0,  5,  5,  0,  0,  0 },
	},
	Q = {
		{-20,-10,-10, -5, -5,-10,-10,-20 },
		{-10,  0,  0,  0,  0,  0,  0,-10 },
		{-10,  0,  5,  5,  5,  5,  0,-10 },
		{ -5,  0,  5,  5,  5,  5,  0, -5 },
		{  0,  0,  5,  5,  5,  5,  0, -5 },
		{-10,  5,  5,  5,  5,  5,  0,-10 },
		{-10,  0,  5,  0,  0,  0,  0,-10 },
		{-20,-10,-10, -5, -5,-10,-10,-20 },
	},
	K = {
		{-30,-40,-40,-50,-50,-40,-40,-30 },
		{-30,-40,-40,-50,-50,-40,-40,-30 },
		{-30,-40,-40,-50,-50,-40,-40,-30 },
		{-30,-40,-40,-50,-50,-40,-40,-30 },
		{-20,-30,-30,-40,-40,-30,-30,-20 },
		{-10,-20,-20,-20,-20,-20,-20,-10 },
		{ 20, 20,  0,  0,  0,  0, 20, 20 },
		{ 20, 30, 10,  0,  0, 10, 30, 20 },
	},
}

local canWriteFile = (typeof(writefile) == "function") and (typeof(readfile) == "function")
local saveState = {
	Wins = 0,
	Losses = 0,
	Draws = 0,
	ThemeIdx = 1,
	Mode = "ai",       -- "ai" | "pvp"
	Diff = "normal",   -- "easy" | "normal" | "hard"
	PlayerSide = "w",  -- "w" | "b"
	TimeLimit = 0,     -- 0 = Khong gioi han, 300 = 5 phut, 600 = 10 phut
}

local FN = {}
local UI = {}
local connections = {}

local function track(conn)
	table.insert(connections, conn)
	return conn
end

function FN.saveData()
	if not canWriteFile then return end
	pcall(function()
		writefile(SAVE_FILE, HttpService:JSONEncode(saveState))
	end)
end

function FN.loadData()
	if not canWriteFile then return end
	pcall(function()
		if typeof(isfile) == "function" and not isfile(SAVE_FILE) then return end
		local raw = readfile(SAVE_FILE)
		if type(raw) ~= "string" or #raw < 2 then return end
		local tbl = HttpService:JSONDecode(raw)
		if type(tbl) == "table" then
			if type(tbl.Wins) == "number" then saveState.Wins = math.max(0, math.floor(tbl.Wins)) end
			if type(tbl.Losses) == "number" then saveState.Losses = math.max(0, math.floor(tbl.Losses)) end
			if type(tbl.Draws) == "number" then saveState.Draws = math.max(0, math.floor(tbl.Draws)) end
			if type(tbl.ThemeIdx) == "number" then saveState.ThemeIdx = math.clamp(math.floor(tbl.ThemeIdx), 1, #BOARD_THEMES) end
			if tbl.Mode == "ai" or tbl.Mode == "pvp" then saveState.Mode = tbl.Mode end
			if tbl.Diff == "easy" or tbl.Diff == "normal" or tbl.Diff == "hard" then saveState.Diff = tbl.Diff end
			if tbl.PlayerSide == "w" or tbl.PlayerSide == "b" then saveState.PlayerSide = tbl.PlayerSide end
			if type(tbl.TimeLimit) == "number" then saveState.TimeLimit = tbl.TimeLimit end
		end
	end)
end
FN.loadData()

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then
		local canW = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = coreGui
			f:Destroy()
		end)
		if canW then return coreGui end
	end
	return player:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then pcall(function() oldGui:Destroy() end) end

-- ============================================================
-- TIEN ICH DO HOA 2D/3D ARCADE
-- ============================================================
local function addCorner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
	return c
end

local function addStroke(obj, col, thick)
	local s = Instance.new("UIStroke")
	s.Color = col or THEME.Outline
	s.Thickness = thick or 1.6
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function addGradient(obj, c1, c2, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) })
	g.Rotation = rot or 90
	g.Parent = obj
	return g
end

local function darkenCol(col, factor)
	return Color3.new(math.clamp(col.R * factor, 0, 1), math.clamp(col.G * factor, 0, 1), math.clamp(col.B * factor, 0, 1))
end

local function lightenCol(col, amt)
	return Color3.new(math.clamp(col.R + (1 - col.R) * amt, 0, 1), math.clamp(col.G + (1 - col.G) * amt, 0, 1), math.clamp(col.B + (1 - col.B) * amt, 0, 1))
end

local function makeArcadeBtn(parent, text, size, pos, c1, c2, radius, opts)
	opts = opts or {}
	local depth = opts.Depth or 3
	local z = opts.ZIndex or 5

	local btn = Instance.new("TextButton")
	btn.Size = size
	if pos then btn.Position = pos end
	btn.BackgroundColor3 = darkenCol(c2, 0.56)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = z
	btn.Parent = parent
	addCorner(btn, radius or 9)
	local st = addStroke(btn, opts.StrokeCol or THEME.Outline, opts.Stroke or 1.8)

	local face = Instance.new("Frame")
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.Position = UDim2.fromOffset(0, 0)
	face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	face.BorderSizePixel = 0
	face.ZIndex = z + 1
	face.Parent = btn
	addCorner(face, radius or 9)
	addGradient(face, lightenCol(c1, 0.12), c2, 90)

	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(1, -8, 0.40, 0)
	shine.Position = UDim2.fromOffset(4, 2)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.76
	shine.BorderSizePixel = 0
	shine.ZIndex = z + 2
	shine.Parent = face
	addCorner(shine, math.max(3, (radius or 9) - 2))

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = opts.TextColor or Color3.fromRGB(255, 255, 255)
	lbl.Font = opts.Font or THEME.FontHead
	lbl.TextSize = opts.TextSize or 12
	lbl.ZIndex = z + 3
	lbl.Parent = face
	local ts = Instance.new("UIStroke")
	ts.Color = THEME.Outline
	ts.Thickness = 1.4
	ts.Parent = lbl

	btn.MouseButton1Down:Connect(function() face.Position = UDim2.fromOffset(0, math.max(1, depth - 1)) end)
	local function resetP() face.Position = UDim2.fromOffset(0, 0) end
	btn.MouseButton1Up:Connect(resetP)
	btn.MouseLeave:Connect(resetP)

	return btn, lbl, face, st
end

-- ============================================================
-- VE QUAN CO 2D/3D SAC NET (KHONG DUNG EMOJI, PHAN BIET CUC RO)
-- ============================================================
function FN.buildPieceVisual(parent, pieceCode, size, zBase)
	local side = string.sub(pieceCode, 1, 1)
	local kind = string.sub(pieceCode, 2, 2)
	local isW = (side == "w")

	local colTop  = isW and Color3.fromRGB(252, 248, 236) or Color3.fromRGB(58, 68, 92)
	local colBot  = isW and Color3.fromRGB(214, 198, 168) or Color3.fromRGB(22, 26, 40)
	local colRim  = isW and Color3.fromRGB(112, 78, 42)   or Color3.fromRGB(168, 194, 232)
	local colAcc  = isW and Color3.fromRGB(228, 184, 58)  or Color3.fromRGB(112, 206, 242)

	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(size, size)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = zBase
	root.Parent = parent

	-- Bong do mem duoi chan quan co
	local shad = Instance.new("Frame")
	shad.Size = UDim2.fromScale(0.84, 0.28)
	shad.Position = UDim2.fromScale(0.52, 0.86)
	shad.AnchorPoint = Vector2.new(0.5, 0.5)
	shad.BackgroundColor3 = Color3.fromRGB(4, 6, 12)
	shad.BackgroundTransparency = 0.45
	shad.BorderSizePixel = 0
	shad.ZIndex = zBase
	shad.Parent = root
	addCorner(shad, 99)

	-- De tron 3D cua quan co
	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(0.76, 0.22)
	base.Position = UDim2.fromScale(0.5, 0.80)
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.BackgroundColor3 = colTop
	base.BorderSizePixel = 0
	base.ZIndex = zBase + 1
	base.Parent = root
	addCorner(base, 6)
	addStroke(base, colRim, 1.6)
	addGradient(base, colTop, colBot, 90)

	local function part(wS, hS, xS, yS, rad, rot, useAcc)
		local p = Instance.new("Frame")
		p.Size = UDim2.fromScale(wS, hS)
		p.Position = UDim2.fromScale(xS, yS)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Rotation = rot or 0
		p.BackgroundColor3 = useAcc and colAcc or colTop
		p.BorderSizePixel = 0
		p.ZIndex = zBase + 2
		p.Parent = root
		addCorner(p, rad or 4)
		addStroke(p, colRim, 1.4)
		if not useAcc then addGradient(p, colTop, colBot, 90) end
		return p
	end

	if kind == "P" then
		-- Tot: than hinh tru thon + dau tron
		part(0.36, 0.34, 0.5, 0.60, 5)
		part(0.46, 0.12, 0.5, 0.44, 99)
		part(0.40, 0.38, 0.5, 0.30, 99)
	elseif kind == "R" then
		-- Xe: thanh thap vuong + 3 rang cua dinh thap
		part(0.50, 0.44, 0.5, 0.54, 4)
		part(0.64, 0.16, 0.5, 0.30, 3)
		part(0.16, 0.18, 0.25, 0.18, 2)
		part(0.18, 0.18, 0.50, 0.18, 2)
		part(0.16, 0.18, 0.75, 0.18, 2)
	elseif kind == "N" then
		-- Ma: co ngua cong + mom ngua + bom vang/xanh
		part(0.46, 0.38, 0.48, 0.58, 6)
		part(0.48, 0.30, 0.54, 0.32, 7, -14)
		part(0.34, 0.18, 0.32, 0.34, 5, -24)
		part(0.16, 0.22, 0.60, 0.18, 4, 18, true)
		-- Mat ngua
		local eye = Instance.new("Frame")
		eye.Size = UDim2.fromScale(0.10, 0.10)
		eye.Position = UDim2.fromScale(0.42, 0.29)
		eye.AnchorPoint = Vector2.new(0.5, 0.5)
		eye.BackgroundColor3 = colAcc
		eye.BorderSizePixel = 0
		eye.ZIndex = zBase + 4
		eye.Parent = root
		addCorner(eye, 99)
	elseif kind == "B" then
		-- Tuong: than cao + mu giot le cheo + hat dinh
		part(0.42, 0.40, 0.5, 0.56, 6)
		part(0.52, 0.12, 0.5, 0.40, 99, 0, true)
		part(0.36, 0.34, 0.5, 0.27, 99)
		part(0.14, 0.14, 0.5, 0.10, 99, 0, true)
	elseif kind == "Q" then
		-- Hau: than thanh thoat + vuong mien 3 dinh ngoc
		part(0.48, 0.42, 0.5, 0.56, 6)
		part(0.64, 0.22, 0.5, 0.32, 5, 0, true)
		part(0.16, 0.16, 0.22, 0.16, 99, 0, true)
		part(0.18, 0.18, 0.50, 0.11, 99, 0, true)
		part(0.16, 0.16, 0.78, 0.16, 99, 0, true)
	elseif kind == "K" then
		-- Vua: than be the + dai vang + thanh gia dinh dau
		part(0.54, 0.42, 0.5, 0.56, 6)
		part(0.64, 0.20, 0.5, 0.34, 5)
		part(0.16, 0.28, 0.5, 0.16, 2, 0, true)
		part(0.34, 0.12, 0.5, 0.15, 2, 0, true)
	end

	return root
end

-- ============================================================
-- ENGINE CO VUA CHUAN QUOC TE (BOARD, LEGAL MOVES, AI ALPHA-BETA)
-- ============================================================
local G = {
	board = {},          -- board[r][c] = "wP", "bK", nil (r=1..8 tren->duoi, c=1..8 trai->phai)
	turn = "w",
	castling = { wK = true, wQ = true, bK = true, bQ = true },
	ep = nil,            -- { r = ..., c = ... }
	halfmove = 0,
	fullmove = 1,
	selected = nil,      -- { r = ..., c = ... }
	legalMoves = {},     -- cac nuoc hop le cua quan dang chon
	lastMove = nil,      -- { fr, fc, tr, tc }
	hintMove = nil,      -- { fr, fc, tr, tc }
	history = {},        -- stack de Undo
	notations = {},      -- lich su ky hieu dai so
	capturedW = {},      -- quan Trang an duoc (quan Den bi an)
	capturedB = {},      -- quan Den an duoc (quan Trang bi an)
	over = false,
	resultText = "",
	aiThinking = false,
	pendingPromo = nil,  -- { fr, fc, tr, tc }
	timeW = 0,
	timeB = 0,
	flipped = false,
	active = false,
}

local function opp(side)
	return (side == "w") and "b" or "w"
end

local function inBounds(r, c)
	return r >= 1 and r <= 8 and c >= 1 and c <= 8
end

function FN.cloneBoard(b)
	local nb = {}
	for r = 1, 8 do
		nb[r] = {}
		for c = 1, 8 do nb[r][c] = b[r][c] end
	end
	return nb
end

function FN.findKing(b, side)
	local target = side .. "K"
	for r = 1, 8 do
		for c = 1, 8 do
			if b[r][c] == target then return r, c end
		end
	end
	return nil, nil
end

function FN.isSquareAttacked(b, tr, tc, bySide)
	-- Tan cong cua Tot
	local pDir = (bySide == "w") and 1 or -1
	local pr = tr + pDir
	if inBounds(pr, tc - 1) and b[pr][tc - 1] == bySide .. "P" then return true end
	if inBounds(pr, tc + 1) and b[pr][tc + 1] == bySide .. "P" then return true end

	-- Tan cong cua Ma
	local knOff = {{-2,-1},{-2,1},{-1,-2},{-1,2},{1,-2},{1,2},{2,-1},{2,1}}
	for _, d in ipairs(knOff) do
		local nr, nc = tr + d[1], tc + d[2]
		if inBounds(nr, nc) and b[nr][nc] == bySide .. "N" then return true end
	end

	-- Tan cong cua Vua
	for dr = -1, 1 do
		for dc = -1, 1 do
			if not (dr == 0 and dc == 0) then
				local nr, nc = tr + dr, tc + dc
				if inBounds(nr, nc) and b[nr][nc] == bySide .. "K" then return true end
			end
		end
	end

	-- Duong thang (Xe / Hau)
	local ortho = {{-1,0},{1,0},{0,-1},{0,1}}
	for _, d in ipairs(ortho) do
		local nr, nc = tr + d[1], tc + d[2]
		while inBounds(nr, nc) do
			local p = b[nr][nc]
			if p then
				if string.sub(p, 1, 1) == bySide then
					local k = string.sub(p, 2, 2)
					if k == "R" or k == "Q" then return true end
				end
				break
			end
			nr += d[1]; nc += d[2]
		end
	end

	-- Duong cheo (Tuong / Hau)
	local diag = {{-1,-1},{-1,1},{1,-1},{1,1}}
	for _, d in ipairs(diag) do
		local nr, nc = tr + d[1], tc + d[2]
		while inBounds(nr, nc) do
			local p = b[nr][nc]
			if p then
				if string.sub(p, 1, 1) == bySide then
					local k = string.sub(p, 2, 2)
					if k == "B" or k == "Q" then return true end
				end
				break
			end
			nr += d[1]; nc += d[2]
		end
	end

	return false
end

function FN.isInCheck(b, side)
	local kr, kc = FN.findKing(b, side)
	if not kr then return false end
	return FN.isSquareAttacked(b, kr, kc, opp(side))
end

function FN.applyMoveOnCopy(b, castling, ep, mv)
	local nb = FN.cloneBoard(b)
	local nc = { wK = castling.wK, wQ = castling.wQ, bK = castling.bK, bQ = castling.bQ }
	local nep = nil
	local piece = nb[mv.fr][mv.fc]
	local side = string.sub(piece, 1, 1)
	local kind = string.sub(piece, 2, 2)
	local captured = nb[mv.tr][mv.tc]

	nb[mv.fr][mv.fc] = nil
	if mv.isEp then
		local capR = (side == "w") and (mv.tr + 1) or (mv.tr - 1)
		captured = nb[capR][mv.tc]
		nb[capR][mv.tc] = nil
	end
	if mv.promo then
		nb[mv.tr][mv.tc] = side .. mv.promo
	else
		nb[mv.tr][mv.tc] = piece
	end

	if mv.castle == "K" then
		nb[mv.fr][6] = nb[mv.fr][8]
		nb[mv.fr][8] = nil
	elseif mv.castle == "Q" then
		nb[mv.fr][4] = nb[mv.fr][1]
		nb[mv.fr][1] = nil
	end

	if kind == "P" and math.abs(mv.tr - mv.fr) == 2 then
		nep = { r = (mv.fr + mv.tr) * 0.5, c = mv.fc }
	end

	-- Cap nhat quyen nhap thanh
	if piece == "wK" then nc.wK = false; nc.wQ = false end
	if piece == "bK" then nc.bK = false; nc.bQ = false end
	if (mv.fr == 8 and mv.fc == 1) or (mv.tr == 8 and mv.tc == 1) then nc.wQ = false end
	if (mv.fr == 8 and mv.fc == 8) or (mv.tr == 8 and mv.tc == 8) then nc.wK = false end
	if (mv.fr == 1 and mv.fc == 1) or (mv.tr == 1 and mv.tc == 1) then nc.bQ = false end
	if (mv.fr == 1 and mv.fc == 8) or (mv.tr == 1 and mv.tc == 8) then nc.bK = false end

	return nb, nc, nep, captured
end

function FN.genLegalMovesForPiece(b, castling, ep, r, c)
	local piece = b[r][c]
	if not piece then return {} end
	local side = string.sub(piece, 1, 1)
	local kind = string.sub(piece, 2, 2)
	local enemy = opp(side)
	local pseudo = {}

	local function pushMove(tr, tc, extra)
		local mv = { fr = r, fc = c, tr = tr, tc = tc }
		if extra then for k, v in pairs(extra) do mv[k] = v end end
		table.insert(pseudo, mv)
	end

	if kind == "P" then
		local dir = (side == "w") and -1 or 1
		local startR = (side == "w") and 7 or 2
		local promoR = (side == "w") and 1 or 8
		local nr = r + dir
		if inBounds(nr, c) and not b[nr][c] then
			if nr == promoR then
				pushMove(nr, c, { promo = "Q", needsChoice = true })
			else
				pushMove(nr, c)
				local nr2 = r + dir * 2
				if r == startR and not b[nr2][c] then
					pushMove(nr2, c)
				end
			end
		end
		for _, dc in ipairs({-1, 1}) do
			local nc = c + dc
			if inBounds(nr, nc) then
				local tgt = b[nr][nc]
				if tgt and string.sub(tgt, 1, 1) == enemy then
					if nr == promoR then
						pushMove(nr, nc, { promo = "Q", needsChoice = true })
					else
						pushMove(nr, nc)
					end
				elseif ep and ep.r == nr and ep.c == nc then
					pushMove(nr, nc, { isEp = true })
				end
			end
		end
	elseif kind == "N" then
		for _, d in ipairs({{-2,-1},{-2,1},{-1,-2},{-1,2},{1,-2},{1,2},{2,-1},{2,1}}) do
			local nr, nc = r + d[1], c + d[2]
			if inBounds(nr, nc) then
				local tgt = b[nr][nc]
				if not tgt or string.sub(tgt, 1, 1) == enemy then pushMove(nr, nc) end
			end
		end
	elseif kind == "B" or kind == "R" or kind == "Q" then
		local dirs = {}
		if kind == "B" or kind == "Q" then
			for _, d in ipairs({{-1,-1},{-1,1},{1,-1},{1,1}}) do table.insert(dirs, d) end
		end
		if kind == "R" or kind == "Q" then
			for _, d in ipairs({{-1,0},{1,0},{0,-1},{0,1}}) do table.insert(dirs, d) end
		end
		for _, d in ipairs(dirs) do
			local nr, nc = r + d[1], c + d[2]
			while inBounds(nr, nc) do
				local tgt = b[nr][nc]
				if not tgt then
					pushMove(nr, nc)
				else
					if string.sub(tgt, 1, 1) == enemy then pushMove(nr, nc) end
					break
				end
				nr += d[1]; nc += d[2]
			end
		end
	elseif kind == "K" then
		for dr = -1, 1 do
			for dc = -1, 1 do
				if not (dr == 0 and dc == 0) then
					local nr, nc = r + dr, c + dc
					if inBounds(nr, nc) then
						local tgt = b[nr][nc]
						if not tgt or string.sub(tgt, 1, 1) == enemy then pushMove(nr, nc) end
					end
				end
			end
		end
		-- Nhap thanh (Castling)
		local homeR = (side == "w") and 8 or 1
		if r == homeR and c == 5 and not FN.isSquareAttacked(b, homeR, 5, enemy) then
			if (side == "w" and castling.wK or side == "b" and castling.bK)
				and not b[homeR][6] and not b[homeR][7]
				and b[homeR][8] == side .. "R"
				and not FN.isSquareAttacked(b, homeR, 6, enemy)
				and not FN.isSquareAttacked(b, homeR, 7, enemy) then
				pushMove(homeR, 7, { castle = "K" })
			end
			if (side == "w" and castling.wQ or side == "b" and castling.bQ)
				and not b[homeR][4] and not b[homeR][3] and not b[homeR][2]
				and b[homeR][1] == side .. "R"
				and not FN.isSquareAttacked(b, homeR, 4, enemy)
				and not FN.isSquareAttacked(b, homeR, 3, enemy) then
				pushMove(homeR, 3, { castle = "Q" })
			end
		end
	end

	local legal = {}
	for _, mv in ipairs(pseudo) do
		local nb = FN.applyMoveOnCopy(b, castling, ep, mv)
		if not FN.isInCheck(nb, side) then
			table.insert(legal, mv)
		end
	end
	return legal
end

function FN.genAllLegalMoves(b, castling, ep, side)
	local all = {}
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p and string.sub(p, 1, 1) == side then
				local mvs = FN.genLegalMovesForPiece(b, castling, ep, r, c)
				for _, mv in ipairs(mvs) do table.insert(all, mv) end
			end
		end
	end
	return all
end

function FN.isInsufficientMaterial(b)
	local pieces = {}
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p and string.sub(p, 2, 2) ~= "K" then
				table.insert(pieces, string.sub(p, 2, 2))
			end
		end
	end
	if #pieces == 0 then return true end
	if #pieces == 1 and (pieces[1] == "B" or pieces[1] == "N") then return true end
	return false
end

-- ============================================================
-- AI MINIMAX + ALPHA-BETA PRUNING (3 CAP DO)
-- ============================================================
function FN.evaluateBoard(b)
	local score = 0
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p then
				local side = string.sub(p, 1, 1)
				local kind = string.sub(p, 2, 2)
				local pstR = (side == "w") and r or (9 - r)
				local val = (PIECE_VAL[kind] or 0) + (PST[kind] and PST[kind][pstR][c] or 0)
				if side == "w" then score += val else score -= val end
			end
		end
	end
	return score
end

function FN.orderMoves(b, moves)
	table.sort(moves, function(a, cMv)
		local va = b[a.tr][a.tc] and (PIECE_VAL[string.sub(b[a.tr][a.tc], 2, 2)] or 0) or 0
		local vb = b[cMv.tr][cMv.tc] and (PIECE_VAL[string.sub(b[cMv.tr][cMv.tc], 2, 2)] or 0) or 0
		if a.promo then va += 800 end
		if cMv.promo then vb += 800 end
		return va > vb
	end)
end

function FN.minimax(b, castling, ep, depth, alpha, beta, maximizing)
	local side = maximizing and "w" or "b"
	local moves = FN.genAllLegalMoves(b, castling, ep, side)
	if #moves == 0 then
		if FN.isInCheck(b, side) then
			return maximizing and (-100000 - depth) or (100000 + depth), nil
		end
		return 0, nil
	end
	if depth == 0 then
		return FN.evaluateBoard(b), nil
	end
	FN.orderMoves(b, moves)
	local bestMove = moves[1]
	if maximizing then
		local bestVal = -999999
		for _, mv in ipairs(moves) do
			local nb, nc, nep = FN.applyMoveOnCopy(b, castling, ep, mv)
			local v = FN.minimax(nb, nc, nep, depth - 1, alpha, beta, false)
			if v > bestVal then bestVal = v; bestMove = mv end
			if v > alpha then alpha = v end
			if beta <= alpha then break end
		end
		return bestVal, bestMove
	else
		local bestVal = 999999
		for _, mv in ipairs(moves) do
			local nb, nc, nep = FN.applyMoveOnCopy(b, castling, ep, mv)
			local v = FN.minimax(nb, nc, nep, depth - 1, alpha, beta, true)
			if v < bestVal then bestVal = v; bestMove = mv end
			if v < beta then beta = v end
			if beta <= alpha then break end
		end
		return bestVal, bestMove
	end
end

function FN.chooseBestMove(b, castling, ep, side, diff)
	local moves = FN.genAllLegalMoves(b, castling, ep, side)
	if #moves == 0 then return nil end
	if diff == "easy" then
		-- 45% uu tien an quan, con lai di ngau nhien nhe nhang
		local caps = {}
		for _, mv in ipairs(moves) do
			if b[mv.tr][mv.tc] or mv.isEp or mv.promo then table.insert(caps, mv) end
		end
		if #caps > 0 and math.random(1, 100) <= 55 then
			return caps[math.random(1, #caps)]
		end
		return moves[math.random(1, #moves)]
	end
	local depth = (diff == "hard") and 3 or 2
	local _, best = FN.minimax(b, castling, ep, depth, -999999, 999999, side == "w")
	return best or moves[1]
end

-- ============================================================
-- KHOI TAO GIAO DIEN FULL-SCREEN (SANH + BAN CO + BAO LOI)
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ScreenInsets = Enum.ScreenInsets.None
screenGui.DisplayOrder = 2147483647
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(10, 12, 24)
backdrop.BorderSizePixel = 0
backdrop.ZIndex = 1
backdrop.Parent = screenGui
addGradient(backdrop, Color3.fromRGB(22, 26, 52), Color3.fromRGB(8, 10, 20), 115)

local BASE_W, BASE_H = 840, 460
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(BASE_W, BASE_H)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 38)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 2
mainFrame.Parent = screenGui
addCorner(mainFrame, 16)
addStroke(mainFrame, Color3.fromRGB(124, 96, 214), 2.4)
addGradient(mainFrame, Color3.fromRGB(24, 28, 56), Color3.fromRGB(12, 14, 28), 110)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

function FN.applyScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min(vp.X / BASE_W, vp.Y / BASE_H), 0.45, 2.2)
end
FN.applyScale()

-- Nut noi khi thu nho (keo di chuyen duoc)
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.fromOffset(52, 52)
floatBtn.Position = UDim2.new(0, 14, 0.42, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(48, 36, 98)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "VUA"
floatBtn.TextColor3 = THEME.TextGold
floatBtn.Font = THEME.FontBold
floatBtn.TextSize = 13
floatBtn.Visible = false
floatBtn.ZIndex = 100
floatBtn.Parent = screenGui
addCorner(floatBtn, 99)
addStroke(floatBtn, THEME.TextGold, 2.2)

local floatDragged = false
do
	local dragging, startP, origP = false, nil, nil
	floatBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true; floatDragged = false; startP = inp.Position; origP = floatBtn.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - startP
			if d.Magnitude > 6 then floatDragged = true end
			floatBtn.Position = UDim2.new(origP.X.Scale, origP.X.Offset + d.X, origP.Y.Scale, origP.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end))
end

-- Thanh TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, -16, 0, 42)
topBar.Position = UDim2.fromOffset(8, 6)
topBar.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
topBar.BorderSizePixel = 0
topBar.ZIndex = 10
topBar.Parent = mainFrame
addCorner(topBar, 11)
addStroke(topBar, Color3.fromRGB(78, 88, 146), 1.6)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.fromOffset(220, 42)
titleLbl.Position = UDim2.fromOffset(14, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "CỜ VUA 2D PRO"
titleLbl.TextColor3 = THEME.TextGold
titleLbl.Font = THEME.FontBold
titleLbl.TextSize = 16
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 11
titleLbl.Parent = topBar

local statusPill = Instance.new("TextLabel")
statusPill.Size = UDim2.fromOffset(330, 28)
statusPill.Position = UDim2.new(0.5, -145, 0.5, -14)
statusPill.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
statusPill.BorderSizePixel = 0
statusPill.Text = "Sẵn sàng khai cuộc"
statusPill.TextColor3 = THEME.TextCyan
statusPill.Font = THEME.FontHead
statusPill.TextSize = 12
statusPill.ZIndex = 11
statusPill.Parent = topBar
addCorner(statusPill, 8)
addStroke(statusPill, Color3.fromRGB(68, 78, 128), 1.3)
UI.statusPill = statusPill

local minBtn = makeArcadeBtn(topBar, "-", UDim2.fromOffset(32, 30), UDim2.new(1, -76, 0, 6), Color3.fromRGB(74, 86, 128), Color3.fromRGB(44, 52, 82), 8, { TextSize = 16, ZIndex = 12, Depth = 3 })
local closeBtn = makeArcadeBtn(topBar, "X", UDim2.fromOffset(32, 30), UDim2.new(1, -38, 0, 6), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 8, { TextSize = 13, ZIndex = 12, Depth = 3 })

-- Toast thong bao nhe
local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.fromOffset(390, 30)
toastLbl.Position = UDim2.new(0.5, -195, 0, 52)
toastLbl.BackgroundColor3 = Color3.fromRGB(16, 20, 40)
toastLbl.BorderSizePixel = 0
toastLbl.Text = ""
toastLbl.TextColor3 = THEME.TextGold
toastLbl.Font = THEME.FontHead
toastLbl.TextSize = 12
toastLbl.Visible = false
toastLbl.ZIndex = 70
toastLbl.Parent = mainFrame
addCorner(toastLbl, 9)
addStroke(toastLbl, THEME.TextGold, 1.8)

local toastToken = 0
function FN.showToast(msg, col, dur)
	toastToken += 1
	local tk = toastToken
	toastLbl.Text = msg
	toastLbl.TextColor3 = col or THEME.TextGold
	toastLbl.Visible = true
	task.delay(dur or 2.0, function()
		if toastToken == tk and toastLbl.Parent then toastLbl.Visible = false end
	end)
end

-- ============================================================
-- TRANG SANH CHINH (CHON CHE DO, DO KHO, MAU QUAN, BAN CO)
-- ============================================================
local lobbyPage = Instance.new("Frame")
lobbyPage.Size = UDim2.new(1, -16, 1, -58)
lobbyPage.Position = UDim2.fromOffset(8, 52)
lobbyPage.BackgroundTransparency = 1
lobbyPage.ZIndex = 4
lobbyPage.Parent = mainFrame

local lobbyCard = Instance.new("Frame")
lobbyCard.Size = UDim2.fromOffset(560, 368)
lobbyCard.Position = UDim2.fromScale(0.5, 0.5)
lobbyCard.AnchorPoint = Vector2.new(0.5, 0.5)
lobbyCard.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
lobbyCard.BorderSizePixel = 0
lobbyCard.ZIndex = 5
lobbyCard.Parent = lobbyPage
addCorner(lobbyCard, 14)
addStroke(lobbyCard, THEME.TextGold, 2.0)
addGradient(lobbyCard, Color3.fromRGB(30, 36, 72), Color3.fromRGB(16, 18, 38), 90)

local statLbl = Instance.new("TextLabel")
statLbl.Size = UDim2.new(1, -24, 0, 26)
statLbl.Position = UDim2.fromOffset(12, 12)
statLbl.BackgroundTransparency = 1
statLbl.TextColor3 = THEME.TextGold
statLbl.Font = THEME.FontHead
statLbl.TextSize = 13
statLbl.ZIndex = 6
statLbl.Parent = lobbyCard
UI.statLbl = statLbl

local function makeOptRow(yPos, labelTxt, options, getCur, onPick)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -28, 0, 56)
	row.Position = UDim2.fromOffset(14, yPos)
	row.BackgroundColor3 = Color3.fromRGB(16, 20, 42)
	row.BorderSizePixel = 0
	row.ZIndex = 6
	row.Parent = lobbyCard
	addCorner(row, 10)
	addStroke(row, Color3.fromRGB(64, 74, 124), 1.4)

	local lb = Instance.new("TextLabel")
	lb.Size = UDim2.new(1, -16, 0, 18)
	lb.Position = UDim2.fromOffset(10, 3)
	lb.BackgroundTransparency = 1
	lb.Text = labelTxt
	lb.TextColor3 = THEME.TextCyan
	lb.Font = THEME.FontHead
	lb.TextSize = 10
	lb.TextXAlignment = Enum.TextXAlignment.Left
	lb.ZIndex = 7
	lb.Parent = row

	local btns = {}
	local n = #options
	local gap = 6
	local availW = 512
	local bw = math.floor((availW - gap * (n - 1)) / n)
	for i, opt in ipairs(options) do
		local b, _, _, st = makeArcadeBtn(
			row, opt.Label,
			UDim2.fromOffset(bw, 28), UDim2.fromOffset(10 + (i - 1) * (bw + gap), 23),
			opt.C1 or Color3.fromRGB(54, 118, 198), opt.C2 or Color3.fromRGB(30, 68, 142),
			8, { TextSize = 11, ZIndex = 7, Depth = 3 }
		)
		local ring = Instance.new("Frame")
		ring.Size = UDim2.new(1, 4, 1, 4)
		ring.Position = UDim2.fromOffset(-2, -2)
		ring.BackgroundTransparency = 1
		ring.Visible = (getCur() == opt.Val)
		ring.ZIndex = 12
		ring.Parent = b
		addCorner(ring, 10)
		addStroke(ring, Color3.fromRGB(254, 214, 58), 2.6)
		btns[opt.Val] = ring
		b.MouseButton1Click:Connect(function()
			onPick(opt.Val)
			FN.saveData()
			for k, rObj in pairs(btns) do rObj.Visible = (k == opt.Val) end
		end)
	end
end

makeOptRow(44, "CHẾ ĐỘ CHƠI", {
	{ Val = "ai",  Label = "Đấu Với Máy (AI)", C1 = Color3.fromRGB(54, 168, 224), C2 = Color3.fromRGB(26, 94, 174) },
	{ Val = "pvp", Label = "2 Người Chơi (Chung Máy)", C1 = Color3.fromRGB(148, 76, 218), C2 = Color3.fromRGB(92, 38, 162) },
}, function() return saveState.Mode end, function(v) saveState.Mode = v end)

makeOptRow(106, "ĐỘ KHÓ MÁY (AI)", {
	{ Val = "easy",   Label = "Dễ",          C1 = Color3.fromRGB(58, 194, 92),  C2 = Color3.fromRGB(26, 132, 54) },
	{ Val = "normal", Label = "Bình Thường", C1 = Color3.fromRGB(54, 152, 224), C2 = Color3.fromRGB(28, 88, 168) },
	{ Val = "hard",   Label = "Khó (Cao Thủ)", C1 = Color3.fromRGB(224, 92, 52), C2 = Color3.fromRGB(154, 38, 28) },
}, function() return saveState.Diff end, function(v) saveState.Diff = v end)

makeOptRow(168, "CHỌN QUÂN & THỜI GIAN", {
	{ Val = "w_0",   Label = "Trắng (Không hẹn giờ)" },
	{ Val = "b_0",   Label = "Đen (Không hẹn giờ)" },
	{ Val = "w_300", Label = "Trắng (5 Phút)" },
	{ Val = "w_600", Label = "Trắng (10 Phút)" },
}, function() return saveState.PlayerSide .. "_" .. tostring(saveState.TimeLimit) end, function(v)
	local s, t = string.match(v, "^(%a)_(%d+)$")
	if s and t then saveState.PlayerSide = s; saveState.TimeLimit = tonumber(t) or 0 end
end)

makeOptRow(230, "CHỦ ĐỀ BÀN CỜ", {
	{ Val = 1, Label = "Gỗ Cổ Điển", C1 = Color3.fromRGB(196, 142, 86), C2 = Color3.fromRGB(128, 78, 42) },
	{ Val = 2, Label = "Giải Đấu",   C1 = Color3.fromRGB(114, 168, 86), C2 = Color3.fromRGB(68, 112, 52) },
	{ Val = 3, Label = "Cẩm Thạch",  C1 = Color3.fromRGB(128, 152, 184), C2 = Color3.fromRGB(76, 94, 124) },
	{ Val = 4, Label = "Hoàng Gia",  C1 = Color3.fromRGB(134, 92, 186), C2 = Color3.fromRGB(78, 48, 128) },
}, function() return saveState.ThemeIdx end, function(v) saveState.ThemeIdx = v end)

local playBtn = makeArcadeBtn(
	lobbyCard, "BẮT ĐẦU VÁN CỜ",
	UDim2.fromOffset(240, 46), UDim2.new(0.5, -120, 1, -60),
	Color3.fromRGB(54, 214, 92), Color3.fromRGB(22, 144, 52), 12,
	{ TextSize = 15, Font = THEME.FontBold, ZIndex = 8, Depth = 4, Stroke = 2.2 }
)

-- ============================================================
-- TRANG BAN CO 8x8 + COT THONG TIN & LICH SU NUOC DI
-- ============================================================
local gamePage = Instance.new("Frame")
gamePage.Size = UDim2.new(1, -16, 1, -58)
gamePage.Position = UDim2.fromOffset(8, 52)
gamePage.BackgroundTransparency = 1
gamePage.Visible = false
gamePage.ZIndex = 4
gamePage.Parent = mainFrame

local CELL = 46
local BOARD_PX = CELL * 8 -- 368x368

-- Khung vien ban co ben trai
local boardFrame = Instance.new("Frame")
boardFrame.Size = UDim2.fromOffset(BOARD_PX + 24, BOARD_PX + 24)
boardFrame.Position = UDim2.fromOffset(18, 4)
boardFrame.BackgroundColor3 = Color3.fromRGB(48, 34, 24)
boardFrame.BorderSizePixel = 0
boardFrame.ZIndex = 5
boardFrame.Parent = gamePage
addCorner(boardFrame, 10)
addStroke(boardFrame, THEME.TextGold, 2.0)
UI.boardFrame = boardFrame

local boardGrid = Instance.new("Frame")
boardGrid.Size = UDim2.fromOffset(BOARD_PX, BOARD_PX)
boardGrid.Position = UDim2.fromOffset(12, 12)
boardGrid.BackgroundTransparency = 1
boardGrid.ZIndex = 6
boardGrid.Parent = boardFrame

UI.tiles = {}
for r = 1, 8 do
	UI.tiles[r] = {}
	for c = 1, 8 do
		local tBtn = Instance.new("TextButton")
		tBtn.Size = UDim2.fromOffset(CELL, CELL)
		tBtn.Position = UDim2.fromOffset((c - 1) * CELL, (r - 1) * CELL)
		tBtn.BorderSizePixel = 0
		tBtn.Text = ""
		tBtn.AutoButtonColor = false
		tBtn.ZIndex = 7
		tBtn.Parent = boardGrid

		local hl = Instance.new("Frame")
		hl.Size = UDim2.fromScale(1, 1)
		hl.BackgroundColor3 = Color3.fromRGB(255, 214, 68)
		hl.BackgroundTransparency = 1
		hl.BorderSizePixel = 0
		hl.ZIndex = 8
		hl.Parent = tBtn

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(14, 14)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = Color3.fromRGB(46, 208, 104)
		dot.BackgroundTransparency = 0.25
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 12
		dot.Parent = tBtn
		addCorner(dot, 99)

		local capRing = Instance.new("Frame")
		capRing.Size = UDim2.fromOffset(CELL - 6, CELL - 6)
		capRing.Position = UDim2.fromScale(0.5, 0.5)
		capRing.AnchorPoint = Vector2.new(0.5, 0.5)
		capRing.BackgroundTransparency = 1
		capRing.Visible = false
		capRing.ZIndex = 12
		capRing.Parent = tBtn
		addCorner(capRing, 99)
		addStroke(capRing, Color3.fromRGB(238, 62, 68), 3.2)

		local pieceHolder = Instance.new("Frame")
		pieceHolder.Size = UDim2.fromScale(1, 1)
		pieceHolder.BackgroundTransparency = 1
		pieceHolder.ZIndex = 10
		pieceHolder.Parent = tBtn

		local coordF = Instance.new("TextLabel")
		coordF.Size = UDim2.fromOffset(12, 12)
		coordF.Position = UDim2.new(1, -13, 1, -13)
		coordF.BackgroundTransparency = 1
		coordF.Font = THEME.FontHead
		coordF.TextSize = 9
		coordF.Text = ""
		coordF.ZIndex = 9
		coordF.Parent = tBtn

		local coordR = Instance.new("TextLabel")
		coordR.Size = UDim2.fromOffset(12, 12)
		coordR.Position = UDim2.fromOffset(2, 1)
		coordR.BackgroundTransparency = 1
		coordR.Font = THEME.FontHead
		coordR.TextSize = 9
		coordR.Text = ""
		coordR.ZIndex = 9
		coordR.Parent = tBtn

		UI.tiles[r][c] = { Btn = tBtn, Hl = hl, Dot = dot, CapRing = capRing, Holder = pieceHolder, CoordF = coordF, CoordR = coordR }
	end
end

-- Bang dieu khien ben phai
local sidePanel = Instance.new("Frame")
sidePanel.Size = UDim2.fromOffset(396, BOARD_PX + 24)
sidePanel.Position = UDim2.fromOffset(422, 4)
sidePanel.BackgroundColor3 = Color3.fromRGB(20, 24, 48)
sidePanel.BorderSizePixel = 0
sidePanel.ZIndex = 5
sidePanel.Parent = gamePage
addCorner(sidePanel, 12)
addStroke(sidePanel, Color3.fromRGB(78, 88, 142), 1.6)

-- 2 the nguoi choi (Tren = Doi thu / Den, Duoi = Nguoi choi / Trang)
local function makePlayerCard(yPos, nameTxt)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -16, 0, 56)
	card.Position = UDim2.fromOffset(8, yPos)
	card.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
	card.BorderSizePixel = 0
	card.ZIndex = 6
	card.Parent = sidePanel
	addCorner(card, 9)
	local st = addStroke(card, Color3.fromRGB(64, 74, 118), 1.6)

	local nm = Instance.new("TextLabel")
	nm.Size = UDim2.fromOffset(230, 20)
	nm.Position = UDim2.fromOffset(10, 4)
	nm.BackgroundTransparency = 1
	nm.Text = nameTxt
	nm.TextColor3 = THEME.TextMain
	nm.Font = THEME.FontHead
	nm.TextSize = 12
	nm.TextXAlignment = Enum.TextXAlignment.Left
	nm.ZIndex = 7
	nm.Parent = card

	local clk = Instance.new("TextLabel")
	clk.Size = UDim2.fromOffset(84, 22)
	clk.Position = UDim2.new(1, -92, 0, 4)
	clk.BackgroundColor3 = Color3.fromRGB(26, 30, 56)
	clk.BorderSizePixel = 0
	clk.Text = "--:--"
	clk.TextColor3 = THEME.TextGold
	clk.Font = THEME.FontBold
	clk.TextSize = 12
	clk.ZIndex = 7
	clk.Parent = card
	addCorner(clk, 6)

	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(1, -20, 0, 22)
	cap.Position = UDim2.fromOffset(10, 29)
	cap.BackgroundTransparency = 1
	cap.Text = "Quân ăn được: chưa có"
	cap.TextColor3 = THEME.TextMuted
	cap.Font = THEME.FontBody
	cap.TextSize = 10
	cap.TextXAlignment = Enum.TextXAlignment.Left
	cap.ZIndex = 7
	cap.Parent = card

	return { Card = card, Stroke = st, Name = nm, Clock = clk, Cap = cap }
end

UI.topCard = makePlayerCard(8, "Đen (Máy)")
UI.botCard = makePlayerCard(70, "Trắng (Bạn)")

-- Lich su nuoc di
local histBox = Instance.new("Frame")
histBox.Size = UDim2.new(1, -16, 0, 142)
histBox.Position = UDim2.fromOffset(8, 134)
histBox.BackgroundColor3 = Color3.fromRGB(13, 16, 32)
histBox.BorderSizePixel = 0
histBox.ZIndex = 6
histBox.Parent = sidePanel
addCorner(histBox, 9)
addStroke(histBox, Color3.fromRGB(58, 68, 112), 1.3)

local histTitle = Instance.new("TextLabel")
histTitle.Size = UDim2.new(1, -16, 0, 20)
histTitle.Position = UDim2.fromOffset(8, 4)
histTitle.BackgroundTransparency = 1
histTitle.Text = "LỊCH SỬ NƯỚC ĐI"
histTitle.TextColor3 = THEME.TextGold
histTitle.Font = THEME.FontHead
histTitle.TextSize = 10
histTitle.TextXAlignment = Enum.TextXAlignment.Left
histTitle.ZIndex = 7
histTitle.Parent = histBox

local histScroll = Instance.new("ScrollingFrame")
histScroll.Size = UDim2.new(1, -12, 1, -26)
histScroll.Position = UDim2.fromOffset(6, 24)
histScroll.BackgroundTransparency = 1
histScroll.BorderSizePixel = 0
histScroll.ScrollBarThickness = 4
histScroll.ScrollBarImageColor3 = THEME.TextGold
histScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
histScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
histScroll.ZIndex = 7
histScroll.Parent = histBox

local histLbl = Instance.new("TextLabel")
histLbl.Size = UDim2.new(1, -8, 0, 0)
histLbl.AutomaticSize = Enum.AutomaticSize.Y
histLbl.BackgroundTransparency = 1
histLbl.Text = "Chưa có nước đi nào."
histLbl.TextColor3 = THEME.TextMain
histLbl.Font = THEME.FontBody
histLbl.TextSize = 11
histLbl.TextWrapped = true
histLbl.TextXAlignment = Enum.TextXAlignment.Left
histLbl.TextYAlignment = Enum.TextYAlignment.Top
histLbl.ZIndex = 8
histLbl.Parent = histScroll
UI.histLbl = histLbl
UI.histScroll = histScroll

-- 6 nut thao tac nhanh o duoi cot phai (2 hang x 3 nut)
local undoBtn   = makeArcadeBtn(sidePanel, "ĐI LẠI",   UDim2.fromOffset(122, 34), UDim2.fromOffset(8,   286), Color3.fromRGB(68, 134, 218), Color3.fromRGB(34, 78, 158), 9, { TextSize = 11, ZIndex = 7 })
local hintBtn   = makeArcadeBtn(sidePanel, "GỢI Ý",    UDim2.fromOffset(122, 34), UDim2.fromOffset(137, 286), Color3.fromRGB(228, 168, 42), Color3.fromRGB(168, 104, 18), 9, { TextSize = 11, ZIndex = 7 })
local flipBtn   = makeArcadeBtn(sidePanel, "XOAY BÀN", UDim2.fromOffset(122, 34), UDim2.fromOffset(266, 286), Color3.fromRGB(132, 74, 208), Color3.fromRGB(82, 38, 148), 9, { TextSize = 11, ZIndex = 7 })

local themeBtn  = makeArcadeBtn(sidePanel, "ĐỔI MÀU",  UDim2.fromOffset(122, 36), UDim2.fromOffset(8,   328), Color3.fromRGB(58, 168, 148), Color3.fromRGB(28, 108, 92), 9, { TextSize = 11, ZIndex = 7 })
local newBtn    = makeArcadeBtn(sidePanel, "VÁN MỚI",  UDim2.fromOffset(122, 36), UDim2.fromOffset(137, 328), Color3.fromRGB(54, 198, 92),  Color3.fromRGB(24, 132, 54), 9, { TextSize = 11, ZIndex = 7 })
local lobbyBtn  = makeArcadeBtn(sidePanel, "VỀ SẢNH",  UDim2.fromOffset(122, 36), UDim2.fromOffset(266, 328), Color3.fromRGB(218, 62, 68),  Color3.fromRGB(148, 28, 36), 9, { TextSize = 11, ZIndex = 7 })

-- Popup chon quan Phong Cap Tot (Hau / Xe / Tuong / Ma)
local promoOv = Instance.new("TextButton")
promoOv.Size = UDim2.fromScale(1, 1)
promoOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
promoOv.BackgroundTransparency = 0.42
promoOv.Text = ""
promoOv.AutoButtonColor = false
promoOv.Active = true
promoOv.Modal = true
promoOv.Visible = false
promoOv.ZIndex = 50
promoOv.Parent = mainFrame

local promoBox = Instance.new("Frame")
promoBox.Size = UDim2.fromOffset(336, 132)
promoBox.Position = UDim2.fromScale(0.5, 0.5)
promoBox.AnchorPoint = Vector2.new(0.5, 0.5)
promoBox.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
promoBox.BorderSizePixel = 0
promoBox.ZIndex = 51
promoBox.Parent = promoOv
addCorner(promoBox, 12)
addStroke(promoBox, THEME.TextGold, 2.2)

local promoTtl = Instance.new("TextLabel")
promoTtl.Size = UDim2.new(1, -20, 0, 26)
promoTtl.Position = UDim2.fromOffset(10, 8)
promoTtl.BackgroundTransparency = 1
promoTtl.Text = "CHỌN QUÂN PHONG CẤP"
promoTtl.TextColor3 = THEME.TextGold
promoTtl.Font = THEME.FontBold
promoTtl.TextSize = 14
promoTtl.ZIndex = 52
promoTtl.Parent = promoBox

UI.promoBtns = {}
for i, pk in ipairs({ "Q", "R", "B", "N" }) do
	local pb = Instance.new("TextButton")
	pb.Size = UDim2.fromOffset(72, 78)
	pb.Position = UDim2.fromOffset(12 + (i - 1) * 80, 42)
	pb.BackgroundColor3 = Color3.fromRGB(32, 38, 72)
	pb.BorderSizePixel = 0
	pb.Text = ""
	pb.AutoButtonColor = false
	pb.ZIndex = 52
	pb.Parent = promoBox
	addCorner(pb, 9)
	addStroke(pb, THEME.TextCyan, 1.6)

	local hld = Instance.new("Frame")
	hld.Size = UDim2.fromOffset(48, 48)
	hld.Position = UDim2.fromOffset(12, 4)
	hld.BackgroundTransparency = 1
	hld.ZIndex = 53
	hld.Parent = pb

	local lb = Instance.new("TextLabel")
	lb.Size = UDim2.new(1, 0, 0, 18)
	lb.Position = UDim2.fromOffset(0, 56)
	lb.BackgroundTransparency = 1
	lb.Text = PIECE_NAME_VI[pk]
	lb.TextColor3 = THEME.TextMain
	lb.Font = THEME.FontHead
	lb.TextSize = 11
	lb.ZIndex = 53
	lb.Parent = pb

	UI.promoBtns[pk] = { Btn = pb, Holder = hld }
	pb.MouseButton1Click:Connect(function()
		if G.pendingPromo then
			local mv = G.pendingPromo
			mv.promo = pk
			mv.needsChoice = false
			G.pendingPromo = nil
			promoOv.Visible = false
			FN.commitMove(mv)
		end
	end)
end

-- Popup Ket Qua Van Co
local endOv = Instance.new("TextButton")
endOv.Size = UDim2.fromScale(1, 1)
endOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
endOv.BackgroundTransparency = 0.44
endOv.Text = ""
endOv.AutoButtonColor = false
endOv.Active = true
endOv.Modal = true
endOv.Visible = false
endOv.ZIndex = 55
endOv.Parent = mainFrame

local endBox = Instance.new("Frame")
endBox.Size = UDim2.fromOffset(370, 174)
endBox.Position = UDim2.fromScale(0.5, 0.5)
endBox.AnchorPoint = Vector2.new(0.5, 0.5)
endBox.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
endBox.BorderSizePixel = 0
endBox.ZIndex = 56
endBox.Parent = endOv
addCorner(endBox, 14)
addStroke(endBox, THEME.TextGold, 2.2)

local endTitle = Instance.new("TextLabel")
endTitle.Size = UDim2.new(1, -24, 0, 30)
endTitle.Position = UDim2.fromOffset(12, 16)
endTitle.BackgroundTransparency = 1
endTitle.Text = "CHIẾU HẾT!"
endTitle.TextColor3 = THEME.TextGold
endTitle.Font = THEME.FontBold
endTitle.TextSize = 18
endTitle.ZIndex = 57
endTitle.Parent = endBox
UI.endTitle = endTitle

local endSub = Instance.new("TextLabel")
endSub.Size = UDim2.new(1, -24, 0, 44)
endSub.Position = UDim2.fromOffset(12, 52)
endSub.BackgroundTransparency = 1
endSub.Text = ""
endSub.TextColor3 = THEME.TextMain
endSub.Font = THEME.FontBody
endSub.TextSize = 12
endSub.TextWrapped = true
endSub.ZIndex = 57
endSub.Parent = endBox
UI.endSub = endSub

local endReplayBtn = makeArcadeBtn(endBox, "CHƠI LẠI", UDim2.fromOffset(156, 40), UDim2.fromOffset(20, 114), Color3.fromRGB(48, 176, 238), Color3.fromRGB(22, 96, 186), 10, { TextSize = 13, ZIndex = 57, Depth = 4 })
local endLobbyBtn  = makeArcadeBtn(endBox, "VỀ SẢNH",  UDim2.fromOffset(156, 40), UDim2.fromOffset(194, 114), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 10, { TextSize = 13, ZIndex = 57, Depth = 4 })

-- ============================================================
-- LOGIC VAN CO, HIEN THI BAN CO & TUONG TAC
-- ============================================================
function FN.refreshLobbyStats()
	UI.statLbl.Text = string.format("Thắng: %d  •  Hòa: %d  •  Thua: %d", saveState.Wins, saveState.Draws, saveState.Losses)
end

local function fmtClock(sec)
	if saveState.TimeLimit <= 0 then return "∞" end
	local s = math.max(0, math.floor(sec))
	return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

local function formatCaptured(list, myAdv)
	if #list == 0 then return (myAdv > 0) and ("Ưu thế: +" .. tostring(myAdv)) or "Chưa ăn quân nào" end
	local counts = {}
	for _, p in ipairs(list) do
		local k = string.sub(p, 2, 2)
		counts[k] = (counts[k] or 0) + 1
	end
	local parts = {}
	for _, k in ipairs({ "Q", "R", "B", "N", "P" }) do
		if counts[k] then table.insert(parts, PIECE_NAME_VI[k] .. "x" .. tostring(counts[k])) end
	end
	local advStr = (myAdv > 0) and ("  (+" .. tostring(myAdv) .. ")") or ""
	return table.concat(parts, " ") .. advStr
end

function FN.renderBoard()
	local th = BOARD_THEMES[saveState.ThemeIdx] or BOARD_THEMES[1]
	UI.boardFrame.BackgroundColor3 = th.Border
	local checkSide = FN.isInCheck(G.board, G.turn) and G.turn or nil
	local kingR, kingC = nil, nil
	if checkSide then kingR, kingC = FN.findKing(G.board, checkSide) end

	local legalMap = {}
	for _, mv in ipairs(G.legalMoves) do
		legalMap[mv.tr .. "_" .. mv.tc] = mv
	end

	for vr = 1, 8 do
		for vc = 1, 8 do
			local r = G.flipped and (9 - vr) or vr
			local c = G.flipped and (9 - vc) or vc
			local tile = UI.tiles[vr][vc]
			local isLight = ((r + c) % 2 == 0)
			local baseCol = isLight and th.Light or th.Dark
			if G.lastMove and ((G.lastMove.fr == r and G.lastMove.fc == c) or (G.lastMove.tr == r and G.lastMove.tc == c)) then
				baseCol = isLight and th.LastL or th.LastD
			end
			tile.Btn.BackgroundColor3 = baseCol

			-- Toa do a-h & 1-8 o mep ban co
			tile.CoordF.Text = (vr == 8) and FILES[c] or ""
			tile.CoordF.TextColor3 = isLight and th.Dark or th.Light
			tile.CoordR.Text = (vc == 1) and tostring(9 - r) or ""
			tile.CoordR.TextColor3 = isLight and th.Dark or th.Light

			-- Highlight o dang chon / bi chieu / goi y
			if kingR == r and kingC == c then
				tile.Hl.BackgroundColor3 = Color3.fromRGB(238, 46, 56)
				tile.Hl.BackgroundTransparency = 0.35
			elseif G.selected and G.selected.r == r and G.selected.c == c then
				tile.Hl.BackgroundColor3 = Color3.fromRGB(255, 224, 72)
				tile.Hl.BackgroundTransparency = 0.45
			elseif G.hintMove and ((G.hintMove.fr == r and G.hintMove.fc == c) or (G.hintMove.tr == r and G.hintMove.tc == c)) then
				tile.Hl.BackgroundColor3 = Color3.fromRGB(68, 224, 246)
				tile.Hl.BackgroundTransparency = 0.45
			else
				tile.Hl.BackgroundTransparency = 1
			end

			-- Cham goi y nuoc di hop le
			local lmv = legalMap[r .. "_" .. c]
			local piece = G.board[r][c]
			if lmv then
				local isCap = (piece ~= nil) or (lmv.isEp == true)
				tile.Dot.Visible = not isCap
				tile.CapRing.Visible = isCap
			else
				tile.Dot.Visible = false
				tile.CapRing.Visible = false
			end

			-- Ve quan co
			for _, ch in ipairs(tile.Holder:GetChildren()) do ch:Destroy() end
			if piece then
				FN.buildPieceVisual(tile.Holder, piece, CELL - 6, 10)
			end
		end
	end

	-- Cap nhat 2 the nguoi choi & chenh lech diem chat
	local matW, matB = 0, 0
	for r = 1, 8 do
		for c = 1, 8 do
			local p = G.board[r][c]
			if p then
				local v = PIECE_MAT[string.sub(p, 2, 2)] or 0
				if string.sub(p, 1, 1) == "w" then matW += v else matB += v end
			end
		end
	end
	local topSide = G.flipped and "w" or "b"
	local botSide = G.flipped and "b" or "w"

	local function sideLabel(s)
		local n = (s == "w") and "Trắng" or "Đen"
		if saveState.Mode == "pvp" then return n .. " (Người chơi)" end
		if s == saveState.PlayerSide then return n .. " (Bạn)" end
		local dName = (saveState.Diff == "hard") and "Khó" or ((saveState.Diff == "normal") and "Bình Thường" or "Dễ")
		return n .. " (Máy • " .. dName .. ")"
	end

	UI.topCard.Name.Text = sideLabel(topSide)
	UI.botCard.Name.Text = sideLabel(botSide)
	UI.topCard.Clock.Text = fmtClock(topSide == "w" and G.timeW or G.timeB)
	UI.botCard.Clock.Text = fmtClock(botSide == "w" and G.timeW or G.timeB)
	UI.topCard.Cap.Text = formatCaptured(topSide == "w" and G.capturedW or G.capturedB, topSide == "w" and (matW - matB) or (matB - matW))
	UI.botCard.Cap.Text = formatCaptured(botSide == "w" and G.capturedW or G.capturedB, botSide == "w" and (matW - matB) or (matB - matW))
	UI.topCard.Stroke.Color = (not G.over and G.turn == topSide) and THEME.TextGold or Color3.fromRGB(64, 74, 118)
	UI.botCard.Stroke.Color = (not G.over and G.turn == botSide) and THEME.TextGold or Color3.fromRGB(64, 74, 118)

	if G.over then
		UI.statusPill.Text = G.resultText
		UI.statusPill.TextColor3 = THEME.TextGold
	elseif G.aiThinking then
		UI.statusPill.Text = "Máy đang suy nghĩ..."
		UI.statusPill.TextColor3 = THEME.TextPurple
	else
		local tTxt = (G.turn == "w") and "Lượt Trắng đi" or "Lượt Đen đi"
		if checkSide then
			UI.statusPill.Text = tTxt .. "  •  ĐANG BỊ CHIẾU!"
			UI.statusPill.TextColor3 = THEME.TextRed
		else
			UI.statusPill.Text = tTxt
			UI.statusPill.TextColor3 = THEME.TextCyan
		end
	end

	-- Cap nhat lich su nuoc di
	if #G.notations == 0 then
		UI.histLbl.Text = "Chưa có nước đi nào."
	else
		local rows = {}
		for i = 1, #G.notations, 2 do
			local num = math.floor((i + 1) / 2)
			local wMv = G.notations[i] or ""
			local bMv = G.notations[i + 1] or ""
			table.insert(rows, string.format("%d. %-8s %s", num, wMv, bMv))
		end
		UI.histLbl.Text = table.concat(rows, "\n")
	end
end

function FN.buildNotation(piece, mv, captured, isCheck, isMate)
	if mv.castle == "K" then return "O-O" .. (isMate and "#" or (isCheck and "+" or "")) end
	if mv.castle == "Q" then return "O-O-O" .. (isMate and "#" or (isCheck and "+" or "")) end
	local kind = string.sub(piece, 2, 2)
	local dst = FILES[mv.tc] .. tostring(9 - mv.tr)
	local capStr = (captured or mv.isEp) and "x" or ""
	local pre = (kind == "P") and ((captured or mv.isEp) and FILES[mv.fc] or "") or kind
	local pro = mv.promo and ("=" .. mv.promo) or ""
	local suf = isMate and "#" or (isCheck and "+" or "")
	return pre .. capStr .. dst .. pro .. suf
end

function FN.finishGame(title, sub, outcomeForPlayer)
	G.over = true
	G.aiThinking = false
	G.resultText = title
	if saveState.Mode == "ai" then
		if outcomeForPlayer == "win" then saveState.Wins += 1
		elseif outcomeForPlayer == "loss" then saveState.Losses += 1
		else saveState.Draws += 1 end
		FN.saveData()
		FN.refreshLobbyStats()
	end
	UI.endTitle.Text = title
	UI.endSub.Text = sub
	endOv.Visible = true
	FN.renderBoard()
end

function FN.triggerAiTurn()
	if G.over or saveState.Mode ~= "ai" or G.turn == saveState.PlayerSide then return end
	G.aiThinking = true
	FN.renderBoard()
	local snapBoard = FN.cloneBoard(G.board)
	local snapCast = { wK = G.castling.wK, wQ = G.castling.wQ, bK = G.castling.bK, bQ = G.castling.bQ }
	local snapEp = G.ep and { r = G.ep.r, c = G.ep.c } or nil
	local aiSide = G.turn
	local diff = saveState.Diff
	task.spawn(function()
		task.wait(0.28)
		if G.over or not G.active or G.turn ~= aiSide then G.aiThinking = false return end
		local best = FN.chooseBestMove(snapBoard, snapCast, snapEp, aiSide, diff)
		G.aiThinking = false
		if best and G.active and not G.over and G.turn == aiSide then
			best.needsChoice = false
			FN.commitMove(best)
		end
	end)
end

function FN.commitMove(mv)
	if G.over then return end
	local piece = G.board[mv.fr][mv.fc]
	if not piece then return end

	-- Luu snapshot de Undo
	local capWCopy, capBCopy = {}, {}
	for _, x in ipairs(G.capturedW) do table.insert(capWCopy, x) end
	for _, x in ipairs(G.capturedB) do table.insert(capBCopy, x) end
	table.insert(G.history, {
		board = FN.cloneBoard(G.board),
		turn = G.turn,
		castling = { wK = G.castling.wK, wQ = G.castling.wQ, bK = G.castling.bK, bQ = G.castling.bQ },
		ep = G.ep and { r = G.ep.r, c = G.ep.c } or nil,
		lastMove = G.lastMove,
		capturedW = capWCopy,
		capturedB = capBCopy,
		notationsLen = #G.notations,
	})

	local nb, nc, nep, captured = FN.applyMoveOnCopy(G.board, G.castling, G.ep, mv)
	G.board = nb
	G.castling = nc
	G.ep = nep
	G.lastMove = { fr = mv.fr, fc = mv.fc, tr = mv.tr, tc = mv.tc }
	G.selected = nil
	G.legalMoves = {}
	G.hintMove = nil

	if captured then
		if G.turn == "w" then table.insert(G.capturedW, captured) else table.insert(G.capturedB, captured) end
	end

	local mover = G.turn
	G.turn = opp(G.turn)

	local nextMoves = FN.genAllLegalMoves(G.board, G.castling, G.ep, G.turn)
	local inChk = FN.isInCheck(G.board, G.turn)
	local isMate = (#nextMoves == 0 and inChk)
	table.insert(G.notations, FN.buildNotation(piece, mv, captured, inChk, isMate))

	if #nextMoves == 0 then
		if inChk then
			local winnerName = (mover == "w") and "Trắng" or "Đen"
			local outcome = (mover == saveState.PlayerSide) and "win" or "loss"
			FN.finishGame("CHIẾU HẾT!", winnerName .. " giành chiến thắng sau " .. tostring(math.ceil(#G.notations / 2)) .. " lượt!", outcome)
		else
			FN.finishGame("HÒA PAT!", "Bên đi kế tiếp không còn nước đi hợp lệ nhưng không bị chiếu.", "draw")
		end
		return
	elseif FN.isInsufficientMaterial(G.board) then
		FN.finishGame("HÒA CỜ!", "Cả hai bên không còn đủ lực lượng để chiếu hết.", "draw")
		return
	end

	FN.renderBoard()
	FN.triggerAiTurn()
end

function FN.onTileClick(vr, vc)
	if G.over or G.aiThinking or G.pendingPromo then return end
	if saveState.Mode == "ai" and G.turn ~= saveState.PlayerSide then return end
	local r = G.flipped and (9 - vr) or vr
	local c = G.flipped and (9 - vc) or vc

	-- Kiem tra neu dang bam vao mot o hop le cua quan dang chon
	if G.selected then
		for _, mv in ipairs(G.legalMoves) do
			if mv.tr == r and mv.tc == c then
				if mv.needsChoice then
					G.pendingPromo = mv
					local side = G.turn
					for pk, info in pairs(UI.promoBtns) do
						for _, ch in ipairs(info.Holder:GetChildren()) do ch:Destroy() end
						FN.buildPieceVisual(info.Holder, side .. pk, 46, 53)
					end
					promoOv.Visible = true
				else
					FN.commitMove(mv)
				end
				return
			end
		end
	end

	-- Chon quan cung mau voi luot hien tai
	local p = G.board[r][c]
	if p and string.sub(p, 1, 1) == G.turn then
		G.selected = { r = r, c = c }
		G.legalMoves = FN.genLegalMovesForPiece(G.board, G.castling, G.ep, r, c)
		FN.renderBoard()
	else
		G.selected = nil
		G.legalMoves = {}
		FN.renderBoard()
	end
end

for vr = 1, 8 do
	for vc = 1, 8 do
		UI.tiles[vr][vc].Btn.MouseButton1Click:Connect(function() FN.onTileClick(vr, vc) end)
	end
end

function FN.startNewGame()
	local back = { "R", "N", "B", "Q", "K", "B", "N", "R" }
	G.board = {}
	for r = 1, 8 do
		G.board[r] = {}
		for c = 1, 8 do
			if r == 1 then G.board[r][c] = "b" .. back[c]
			elseif r == 2 then G.board[r][c] = "bP"
			elseif r == 7 then G.board[r][c] = "wP"
			elseif r == 8 then G.board[r][c] = "w" .. back[c]
			else G.board[r][c] = nil end
		end
	end
	G.turn = "w"
	G.castling = { wK = true, wQ = true, bK = true, bQ = true }
	G.ep = nil
	G.selected = nil
	G.legalMoves = {}
	G.lastMove = nil
	G.hintMove = nil
	G.history = {}
	G.notations = {}
	G.capturedW = {}
	G.capturedB = {}
	G.over = false
	G.resultText = ""
	G.aiThinking = false
	G.pendingPromo = nil
	G.timeW = saveState.TimeLimit
	G.timeB = saveState.TimeLimit
	G.flipped = (saveState.Mode == "ai" and saveState.PlayerSide == "b")
	G.active = true
	promoOv.Visible = false
	endOv.Visible = false
	lobbyPage.Visible = false
	gamePage.Visible = true
	FN.renderBoard()
	FN.triggerAiTurn()
end

function FN.goLobby()
	G.active = false
	G.aiThinking = false
	G.pendingPromo = nil
	promoOv.Visible = false
	endOv.Visible = false
	gamePage.Visible = false
	lobbyPage.Visible = true
	UI.statusPill.Text = "Chọn chế độ & bắt đầu ván mới"
	UI.statusPill.TextColor3 = THEME.TextCyan
	FN.refreshLobbyStats()
end

function FN.undoMove()
	if G.aiThinking or G.pendingPromo then return end
	if #G.history == 0 then FN.showToast("Chưa có nước đi nào để quay lại!", THEME.TextRed, 1.6) return end
	local steps = (saveState.Mode == "ai" and #G.history >= 2 and G.turn == saveState.PlayerSide) and 2 or 1
	local snap = nil
	for _ = 1, steps do
		if #G.history > 0 then snap = table.remove(G.history) end
	end
	if not snap then return end
	G.board = snap.board
	G.turn = snap.turn
	G.castling = snap.castling
	G.ep = snap.ep
	G.lastMove = snap.lastMove
	G.capturedW = snap.capturedW
	G.capturedB = snap.capturedB
	while #G.notations > snap.notationsLen do table.remove(G.notations) end
	G.selected = nil
	G.legalMoves = {}
	G.hintMove = nil
	G.over = false
	endOv.Visible = false
	FN.renderBoard()
	FN.showToast("Đã đi lại nước trước!", THEME.TextCyan, 1.5)
end

-- Ket noi nut bam
playBtn.MouseButton1Click:Connect(FN.startNewGame)
newBtn.MouseButton1Click:Connect(FN.startNewGame)
endReplayBtn.MouseButton1Click:Connect(FN.startNewGame)
lobbyBtn.MouseButton1Click:Connect(FN.goLobby)
endLobbyBtn.MouseButton1Click:Connect(FN.goLobby)
undoBtn.MouseButton1Click:Connect(FN.undoMove)

hintBtn.MouseButton1Click:Connect(function()
	if G.over or G.aiThinking then return end
	local best = FN.chooseBestMove(G.board, G.castling, G.ep, G.turn, "normal")
	if best then
		G.hintMove = best
		local pName = PIECE_NAME_VI[string.sub(G.board[best.fr][best.fc], 2, 2)] or "Quân"
		FN.showToast("Gợi ý: Đi " .. pName .. " từ " .. FILES[best.fc] .. tostring(9 - best.fr) .. " → " .. FILES[best.tc] .. tostring(9 - best.tr), THEME.TextCyan, 2.5)
		FN.renderBoard()
	end
end)

flipBtn.MouseButton1Click:Connect(function()
	G.flipped = not G.flipped
	FN.renderBoard()
end)

themeBtn.MouseButton1Click:Connect(function()
	saveState.ThemeIdx = (saveState.ThemeIdx % #BOARD_THEMES) + 1
	FN.saveData()
	FN.renderBoard()
	FN.showToast("Bàn cờ: " .. BOARD_THEMES[saveState.ThemeIdx].Name, THEME.TextGold, 1.5)
end)

-- Thu nho / Mo lai / Xac nhan thoat gon gang
local function minimizeMenu()
	mainFrame.Visible = false
	backdrop.Visible = false
	floatBtn.Visible = true
end
local function restoreMenu()
	floatBtn.Visible = false
	mainFrame.Visible = true
	backdrop.Visible = true
end
minBtn.MouseButton1Click:Connect(minimizeMenu)
floatBtn.MouseButton1Click:Connect(function() if not floatDragged then restoreMenu() end end)

local exitOv = Instance.new("TextButton")
exitOv.Size = UDim2.fromScale(1, 1)
exitOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
exitOv.BackgroundTransparency = 0.42
exitOv.Text = ""
exitOv.AutoButtonColor = false
exitOv.Active = true
exitOv.Modal = true
exitOv.Visible = false
exitOv.ZIndex = 65
exitOv.Parent = mainFrame

local exitBox = Instance.new("Frame")
exitBox.Size = UDim2.fromOffset(350, 140)
exitBox.Position = UDim2.fromScale(0.5, 0.5)
exitBox.AnchorPoint = Vector2.new(0.5, 0.5)
exitBox.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
exitBox.BorderSizePixel = 0
exitBox.ZIndex = 66
exitBox.Parent = exitOv
addCorner(exitBox, 14)
addStroke(exitBox, THEME.TextGold, 2.0)

local exitMsg = Instance.new("TextLabel")
exitMsg.Size = UDim2.new(1, -24, 0, 56)
exitMsg.Position = UDim2.fromOffset(12, 14)
exitMsg.BackgroundTransparency = 1
exitMsg.Text = "Bạn có chắc muốn đóng Cờ Vua 2D?"
exitMsg.TextColor3 = THEME.TextMain
exitMsg.Font = THEME.FontHead
exitMsg.TextSize = 14
exitMsg.TextWrapped = true
exitMsg.ZIndex = 67
exitMsg.Parent = exitBox

local exCancel = makeArcadeBtn(exitBox, "ĐÓNG", UDim2.fromOffset(146, 38), UDim2.fromOffset(20, 86), Color3.fromRGB(78, 92, 134), Color3.fromRGB(48, 56, 86), 9, { TextSize = 13, ZIndex = 67 })
local exOk     = makeArcadeBtn(exitBox, "THOÁT", UDim2.fromOffset(146, 38), UDim2.fromOffset(184, 86), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 9, { TextSize = 13, ZIndex = 67 })
exCancel.MouseButton1Click:Connect(function() exitOv.Visible = false end)
exitOv.MouseButton1Click:Connect(function() exitOv.Visible = false end)
exOk.MouseButton1Click:Connect(function()
	FN.saveData()
	screenGui:Destroy()
end)
closeBtn.MouseButton1Click:Connect(function() exitOv.Visible = true end)

track(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then minimizeMenu() else restoreMenu() end
	end
end))

local cam = workspace.CurrentCamera
if cam then track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(FN.applyScale)) end

-- Dong ho dem nguoc (neu chon 5 phut / 10 phut)
local clockAccum = 0
track(RunService.Heartbeat:Connect(function(dt)
	if not (G.active and not G.over and saveState.TimeLimit > 0 and mainFrame.Visible) then return end
	if G.turn == "w" then
		G.timeW = math.max(0, G.timeW - dt)
		if G.timeW <= 0 then
			local outcome = (saveState.PlayerSide == "w") and "loss" or "win"
			FN.finishGame("HẾT GIỜ!", "Trắng đã hết thời gian — Đen giành chiến thắng!", outcome)
			return
		end
	else
		G.timeB = math.max(0, G.timeB - dt)
		if G.timeB <= 0 then
			local outcome = (saveState.PlayerSide == "b") and "loss" or "win"
			FN.finishGame("HẾT GIỜ!", "Đen đã hết thời gian — Trắng giành chiến thắng!", outcome)
			return
		end
	end
	clockAccum += dt
	if clockAccum >= 0.5 then
		clockAccum = 0
		local topSide = G.flipped and "w" or "b"
		local botSide = G.flipped and "b" or "w"
		UI.topCard.Clock.Text = fmtClock(topSide == "w" and G.timeW or G.timeB)
		UI.botCard.Clock.Text = fmtClock(botSide == "w" and G.timeW or G.timeB)
	end
end))

screenGui.Destroying:Connect(function()
	G.active = false
	for _, c in ipairs(connections) do
		if c.Connected then c:Disconnect() end
	end
end)

FN.refreshLobbyStats()
end)

if not _ok then
	local errMsg = "[CoVuaPro v1.0 ERROR]: " .. tostring(_err)
	warn(errMsg)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = (typeof(gethui) == "function" and select(2, pcall(gethui))) or (lp and lp:FindFirstChildOfClass("PlayerGui"))
		if pg then
			local eg = Instance.new("ScreenGui")
			eg.Name = "CoVuaPro_ErrBox"
			eg.DisplayOrder = 2147483647
			eg.Parent = pg
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.86, 0, 0, 72)
			lbl.Position = UDim2.new(0.07, 0, 0.08, 0)
			lbl.BackgroundColor3 = Color3.fromRGB(148, 28, 36)
			lbl.TextColor3 = Color3.fromRGB(245, 245, 245)
			lbl.TextWrapped = true
			lbl.Font = Enum.Font.GothamSemibold
			lbl.TextSize = 12
			lbl.Text = errMsg
			lbl.Parent = eg
			task.delay(10, function() pcall(function() eg:Destroy() end) end)
		end
	end)
end
