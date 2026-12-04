-- ============================================================
-- CO VUA v2.2 - NUT ? GIAI THICH LICH SU NUOC DI + 20 THE CO + DO HOA 3D HOAN CHINH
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
	{ Id = "wood",   Name = "Gỗ Cổ Điển", Light = Color3.fromRGB(242, 218, 180), Dark = Color3.fromRGB(172, 116, 72),  Border = Color3.fromRGB(88, 52, 28),  BorderTop = Color3.fromRGB(122, 74, 40),  BorderBot = Color3.fromRGB(54, 30, 16),  LastL = Color3.fromRGB(246, 230, 122), LastD = Color3.fromRGB(204, 174, 68) },
	{ Id = "green",  Name = "Giải Đấu",   Light = Color3.fromRGB(238, 240, 212), Dark = Color3.fromRGB(112, 154, 86),  Border = Color3.fromRGB(52, 82, 42),  BorderTop = Color3.fromRGB(76, 112, 58),  BorderBot = Color3.fromRGB(32, 52, 26),  LastL = Color3.fromRGB(246, 236, 122), LastD = Color3.fromRGB(186, 202, 74) },
	{ Id = "marble", Name = "Cẩm Thạch",  Light = Color3.fromRGB(232, 238, 246), Dark = Color3.fromRGB(116, 138, 168), Border = Color3.fromRGB(52, 66, 94),  BorderTop = Color3.fromRGB(78, 96, 132),  BorderBot = Color3.fromRGB(32, 42, 64),  LastL = Color3.fromRGB(190, 228, 250), LastD = Color3.fromRGB(118, 178, 218) },
	{ Id = "royal",  Name = "Hoàng Gia",  Light = Color3.fromRGB(228, 218, 246), Dark = Color3.fromRGB(114, 82, 164),  Border = Color3.fromRGB(62, 40, 106), BorderTop = Color3.fromRGB(92, 60, 146),  BorderBot = Color3.fromRGB(38, 22, 70),  LastL = Color3.fromRGB(236, 206, 142), LastD = Color3.fromRGB(174, 136, 98) },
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
	Mode = "ai",       -- "ai" | "pvp" | "puzzle"
	Diff = "hard",     -- "easy" | "normal" | "hard" | "master" | "hell"
	PlayerSide = "w",  -- "w" | "b"
	TimeLimit = 0,     -- 0 = Khong gioi han, 300 = 5 phut, 600 = 10 phut, 900 = 15 phut
	ShowEval = true,
	PuzzleIdx = 1,
	PuzzlesSolved = 0,
	SavedMatch = nil,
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
			if tbl.Mode == "ai" or tbl.Mode == "pvp" or tbl.Mode == "puzzle" then saveState.Mode = tbl.Mode end
			if type(tbl.ShowEval) == "boolean" then saveState.ShowEval = tbl.ShowEval end
			if type(tbl.PuzzleIdx) == "number" then saveState.PuzzleIdx = math.max(1, math.floor(tbl.PuzzleIdx)) end
			if type(tbl.PuzzlesSolved) == "number" then saveState.PuzzlesSolved = math.max(0, math.floor(tbl.PuzzlesSolved)) end
			if type(tbl.SavedMatch) == "table" and type(tbl.SavedMatch.boardStr) == "string" then saveState.SavedMatch = tbl.SavedMatch end
			if tbl.Diff == "easy" or tbl.Diff == "normal" or tbl.Diff == "hard" or tbl.Diff == "master" or tbl.Diff == "hell" then saveState.Diff = tbl.Diff end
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

local BTN_IMG_B64 = {
	undo = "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",
	hint = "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",
	flip = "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",
	theme = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAYAAABXAvmHAAAEr0lEQVR42u1YvW8cRRT/vZk9X+Lj7ESIKCFtsERFcalSxaGlD11Ekw7yFziOJco0RMpHA0gUlAgQSDTo6OICSxAESCgQjFGwUOL4bF+8t7PzfhS7R84ot58XGYSfNJrR7c2895v3PcABHdAB/adJ8v5A0uyrgCL6/9UAyUMA5vZZxp9EJBz3MRhnNqnq5pT4NvkNFMk3uUnQKC8jeAXAnRGZ8gEMabPfN+3DrSEoQQX5vfcUESb7c+2dySR/89p83M/0wUwAWw+3bOtki0MAAmEJ06QIZKphBcWRCwBEscJAQIBbD7dsZQB7/URQVBCSCKxIOIiiW++9+2l/e2cAI0aIsRcg1hqqDjqnOy+dO3v2TBQrjTG5/IIC9rhnLgZAKAKJYx9fevOt26rxdsor6xQDYHthcUlfnT97hgRJiKsNYMw6b48CmGo2o6tXr338/kcfPjrUbBrb7489on3iVLDx2/rg/PnXZwG8IcYoE1BVokCSvFZX73fCiAwjcnegHK7zxu6AGisZRtwgOZM6aCZPGyR3+WCjd4Ekw4gujMi7q/c7WQk1E6FLb7POWFvrBQDk8uXLJvWhp44by8sNABIOBhYj+/PIFPEBpqexwpiZmSUAXrlyJRPr3HYnXRvu4esm6AMo4QOsuLcs38JRqMypoxqokY0nBGB0Ic9eAzpRDbiRm2C525uUBlxdJx69SpJQBfMGOZwVACStg4Tk2NFuJ9+9H9EzJ2BCOixsAFgrMFKkCYI0GoDSmMjBpUVanjgOAH5ZexATgE7CB9yIOkWAcDeKCDoSki2PsBEAzktfA31+c5MBZoFeL0MQAxsrvOz22lrC9ApFIVXVmZYxN6/f+uLmjWvL1tqWc25sq2cMBAp/7Pjxw598/uWybWPK9YF2I9NUBRZE0G7uhAQpwQTDqCEEsI1gbfXez98BmAbgcypYVZG2NeaItWiqJlrM52fgfXEVSFZH9uPd+51jx098DSButxA8eLh74eQLrQ+sDeB9nNWYpA6v7Y0+frUWR+O4eCAWedI8/bn+x+mXT724Mq4jK1xKEEBveycgKdev325kRZSFhQVDUr5f6zUSf4EM5yJjNAzXCqP/3GytSeqWuU5mXTOse9pJHfRMKT+Mcm+GLJ1Z+WRUehGoVcw5wGtiul4B78ty78HrLEQBr5rbEzyt6HJ184D3yd3H3sKVRdAD4ucUIgbelwUghSBkA3AOLg1pzgO+gh3FXgExcJ4oLP+oBur2A16T8OEV0JIIegCmlRBlck4FALV8wDnA+wRA7AGnMN1uNwC+Crrd7th9Kysr0u12ORUY65WAZ3JOFQ3UMiEAsRLCRAOx8zvz8/MxgLjg48DGD78PCGFyTiUAtaKQg/cESROGiuah6XPf3HssoDZEjB+fSSExwTurYUvIJukra6CeCQFwid2b7Z0Q0+0jF4NALhYJ6M00iz/u74IuTsuWMnmNk9AAoMo0qAn6/b6W680EEFiBgGClRObqaiBOwmhaDaHMQ+0QK2u8T1R7G007KLy9eGm9YeUd7CM5z/VRmYoiHHaRRwG8hv2lzwA8GpGplIpkcXHR7qf0S0tLvuYb2QEd0AH9m+kvj4RO70nyJzMAAAAASUVORK5CYII=",
	new = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAYAAABXAvmHAAAEgklEQVR42u1YT2gcVRj/fW8mWydNNq3USzysGPAQjGhp7MGDCvYgeAulFlF7qOBRyM1L48XiIRe9FGywGgpNS1paCrlIbY61pVjRHKSKHgxVScj+yc5m5r338zCzdZtkdzbJjN3A/uBjl3nvfe/7/773gC666KKLxwnJijFJ55GNRMyusQpJaedbGnAzEFxExGrymFgcBQAqXBKRGZIKAEWEnWp5BwBCwwmuQ2g4sVlodZLwCgCqVRZCw9AY6kAzCDQDY6hDw7BaZaFxbhpQaRcE6cGQq+BqCwHQA6BHW4ir4EoPhtIuHm4GScXIyI3eiX7isc5N4kZvsEFYZliy3eySosn/lKHSZqgbZG6kxrFd4YFNcgC7KoT+pwhqX4G4drdKRIckajoKyyYeUPFB5rC1WygiNjUFSKo2GBoAWA1YaeYBS1Tips6ktGeyAiRFROzyMgteP57Vuqn0jgMYrfFS6ADkf94iIaEFtMYrZZ+99bmbCuQCfhm/icgf8d7cdjtdt0LR5yd7XIw7LvYmFXMLwPcBkQbTSxRGnpdc9gjAaKyuaUwOeHIqyRPSqjETEbNS5bEBDxfKNcBaGCYoHbWjUNzkOwmblNACUCk4/U8ARR9v7+uVmbos2zsHLI5bwGpjNQSOAKoVARuFb8gDlbhe4BiL0AIWFsd3nsQq2pvcQj3nzuqvtTayhUrmlOiBq1cu31OAUo5ytDY0xrYma1lXdj0ZaxPXa22oHOUoQF29cvnejtoMpRQAHJmavjhf9APft2SNrWlVk0tlcqmyjsrRWNJ635JFP/Cnpi/OAzgSy6C2U4UEAD3PG/R9/+ih0cODBw+9PEAb323XsXSUK6Kw9vwLB595/8S7b/k+KBLxJ0HPg3x9bvr6Tz/e/Z0We4zV3FC+AIgS3r3zffHO7VuLnudd8n1/sS7Ldl4lBADz+fxQqVQ6DKA3IRyr77x38sWz574cL5UtHaUEiEIn36/k5IkPJs9/c/aHmE+rQ6qaz+dvlUqlX1sJ326PLgColMLY2JjXbNLw8LCzsLBgPp088+rg00/OVSqwIg/bCtvXB7X45/KbH49/OF+f24zX7Oysb61FkvBbuWQkMqqfmv/4fC3n4rvVirUiEitAu7dPqUDj9ac8udnOCdvOnltp5tiGwgqAqdUgjgcYYyEideVgjEKt9nC9SgghtluM3a1X6YQLjQZCA4SGiOUHSYQmGku7y07/PqA1jHFh7KMKGIMNGnSkAjUAjgFMY9dEQptorOMV0BrQBtDrPKBNJg7I4kqpoY0LbSxUVIRgaaFNNtf61F4lJiaipJy7NrNULFVAKAlCbYJQG0JJsVTB3LWZpca5nQaJ+5YDpz+fvnF/mfx5MaL7y+TpL6ZvADgQz0ntkSvVl2KSKBQKdvbCV87aGld7+/fpv/968OD81Jmbn5366HqhULi9srKSahyl/dwnAJjL5Z4LguANAPXWw8/lct8GQfBLuyfsYw0lABgZGdnv5fOjXj4/OjIysj8jg2WrRMbeztwi0sCfnR42XXSxW/Ev27wPmtA/XzMAAAAASUVORK5CYII=",
	home = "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",
	medallion = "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",
	play = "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",
}
local btnIconCache = {}
function FN.getBtnIconAsset(iconKey)
	if btnIconCache[iconKey] ~= nil then return btnIconCache[iconKey] end
	local getAsset = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
	if not getAsset or type(writefile) ~= "function" or not FN.b64Decode then
		btnIconCache[iconKey] = false
		return false
	end
	local b64 = BTN_IMG_B64[iconKey]
	if not b64 then btnIconCache[iconKey] = false; return false end
	local fileName = "CoVuaPro_Icon_v17_" .. iconKey .. ".png"
	local okW = pcall(function()
		if type(isfile) ~= "function" or not isfile(fileName) then
			writefile(fileName, FN.b64Decode(b64))
		end
	end)
	if not okW then btnIconCache[iconKey] = false; return false end
	local okA, assetId = pcall(getAsset, fileName)
	if okA and type(assetId) == "string" and #assetId > 0 then
		btnIconCache[iconKey] = assetId
		return assetId
	end
	btnIconCache[iconKey] = false
	return false
end

local function makeArcadeBtn(parent, text, size, pos, c1, c2, radius, opts)
	opts = opts or {}
	local depth = opts.Depth or 4
	local z = opts.ZIndex or 5
	local rad = radius or 9

	local btn = Instance.new("TextButton")
	btn.Size = size
	if pos then btn.Position = pos end
	btn.BackgroundColor3 = darkenCol(c2, 0.48)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = z
	btn.Parent = parent
	addCorner(btn, rad)
	local st = addStroke(btn, opts.StrokeCol or Color3.fromRGB(14, 16, 28), opts.Stroke or 1.8)

	local face = Instance.new("Frame")
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.Position = UDim2.fromOffset(0, 0)
	face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	face.BorderSizePixel = 0
	face.ClipsDescendants = true
	face.ZIndex = z + 1
	face.Parent = btn
	addCorner(face, rad)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, lightenCol(c1, 0.08)),
		ColorSequenceKeypoint.new(0.45, darkenCol(c1, 0.90)),
		ColorSequenceKeypoint.new(1, darkenCol(c2, 0.80)),
	})
	grad.Rotation = 90
	grad.Parent = face

	-- Vien sang ben trong mat nut tao cam giac khoi 3D cao cap
	local innerRim = Instance.new("UIStroke")
	innerRim.Color = Color3.fromRGB(255, 255, 255)
	innerRim.Transparency = 0.76
	innerRim.Thickness = 1.2
	innerRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	innerRim.Parent = face

	-- Lop bong guong nhe phia tren de khong lam loa chu
	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(1, -6, 0.36, 0)
	shine.Position = UDim2.fromOffset(3, 2)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BorderSizePixel = 0
	shine.ZIndex = z + 2
	shine.Parent = face
	addCorner(shine, math.max(3, rad - 2))
	local shGrad = Instance.new("UIGradient")
	shGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.80),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	shGrad.Rotation = 90
	shGrad.Parent = shine

	-- Icon 3D + Chu sac net co vien toi ro rang de doc tren moi nen
	local iconAsset = opts.Icon and FN.getBtnIconAsset(opts.Icon) or false
	local iconSz = opts.IconSize or 16
	local txtOffX = iconAsset and math.floor(iconSz * 0.62) or 0
	local useFont = opts.Font or Enum.Font.GothamBold
	local useSize = (opts.TextSize or 12) + 1

	if iconAsset then
		local ic = Instance.new("ImageLabel")
		ic.Size = UDim2.fromOffset(iconSz, iconSz)
		ic.Position = UDim2.new(0, opts.IconPad or 12, 0.5, -math.floor(iconSz / 2))
		ic.BackgroundTransparency = 1
		ic.Image = iconAsset
		ic.ScaleType = Enum.ScaleType.Fit
		ic.ZIndex = z + 4
		ic.Parent = face
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -txtOffX, 1, 0)
	lbl.Position = UDim2.fromOffset(txtOffX, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = opts.TextColor or Color3.fromRGB(255, 255, 255)
	lbl.Font = useFont
	lbl.TextSize = useSize
	lbl.ZIndex = z + 4
	lbl.Parent = face
	local lblStroke = Instance.new("UIStroke")
	lblStroke.Color = Color3.fromRGB(8, 10, 18)
	lblStroke.Thickness = 1.6
	lblStroke.Transparency = 0.06
	lblStroke.Parent = lbl

	btn.MouseEnter:Connect(function() shine.BackgroundTransparency = 0; innerRim.Transparency = 0.52 end)
	btn.MouseButton1Down:Connect(function() face.Position = UDim2.fromOffset(0, math.max(1, depth - 1)) end)
	local function resetP() face.Position = UDim2.fromOffset(0, 0); innerRim.Transparency = 0.72 end
	btn.MouseButton1Up:Connect(resetP)
	btn.MouseLeave:Connect(resetP)

	return btn, lbl, face, st
end

-- ============================================================
-- DO HOA QUAN CO 3D STAUNTON SAC NET (PNG + getcustomasset + FALLBACK)
-- ============================================================
local PIECE_IMG_B64 = {
	wK = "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",
	wQ = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAA2GklEQVR42u19eZwcZZ339/c8dXT3HN09V+ZIMslkcgJJIApB0YDhEpRVMKuuq6Lour6+ui8e6+4qq677ruiLoq7rwbrqrsfugrqKiidI5FBEZLkCgTAQyEGOmZ6e6auqnuf5vX9UdXd1T08SJJBhmZpPfaqmjqer6vd7fvcBzC/zy/wyv8wv88v8Mr/ML/PL/DK/zC/zy/wyv8wvz4mFnqPvLaOtibYi2up5lPifj/D0FM7PU4Bn+bsyAKxc1H0BgbYorVcAgCXldgZ/e/vj49c2XzuPAP+DgL84nc4mOuTXgsBcUCr5SCYdAIxyWSGVsmHb4geVaf3Gx/L53HMFCeg5AnxaA1hqqOvnFU+9uK+nTb31klPolA0LAQZ+e+cu/tKXb8OBg0Ur4Vpbrd0TZ28DVIQAPI8Ax+7ZxKboGbeGgPhDhDQLgFox1PV/fF9fuXBh2v/WV1/tLFrZB5SD8Iqkhccf2I8/edN/+rt2TzmuI//P9t0Tn6ne+4cImU3PbeYqIsk5CnxRnX07AbOz8QOKJ/kxecsWyCceT/5zxVM9n738PLH+BcNU2TcFaAMTKPj5CrqHM1jS14Fv/+A+2LZctPnc8lXbttW0hGPx3M/IYs1R4BsAdNxw9+kArSOCMZp+v+3xAzdH50RMhTvsWNt+nx30KmpkeFFGnHLSEJtcCbYlQBTCw7YFzGQZJ580KBYvzNDuPVPLHrizawCY2PVkfwsA1izqPU1IPokZQoHv2r5z/MYn+dzPWQQQAMyygfQGy5JfmC6q51c8BQKQSFhYuajrVxVFb9u5d/yBJ/MxhRYpzcpuTzmwbQIZA+bYdGQAhmHbhPaUDcNsQ1Hbk33u4YHuVQmLv1Ss+C+uVBQYQMK1sHJR1+1lpd/+2N78HXMNCaw5BnxetiB7nCS6vlAI0itGu/UZpy3hQGvcsPURevSx/ItTKeuGkYHsxrG9uceP4GMyAAhW+xxb5nfvneo6OF5C/2AHjKcgREiVtWZYrsTBfUXseWKaHVvmBat98TEO99xL+jPDtjA3FApqYMnijN68aQlLKXHjTY/Qgw9PPD+VtK9ftiD7wof35bbNJSSYSzIAAeDebNu3CsVgzStfttL/2pdeYW8+a1SccfqIuOhlq8QD2w/6D41NZNyEHBifKn/7CPmq2Jf3yn3Z1Asn894q15H6xecuFygH0FrDGIYUBJlN4B8/+2u99dbHZCpl/WLb45NfO9LxAZi+bOqL5ZI6dfOLlvrf+JcL7XPPWyk2bVoqtvzRavHY43n/nm372xJJa/n4VPnrc0nFpKd5TH4yJPS40c5lhSl6oDuTlL/47uuQ7U5RueCFgnraxeNjOT7nj/8DZS8oZDqSy/57xxMHjuBjSgB6dKhrI5hv8Dztvv+dp9Jb3rSB3FRIAL1igH/+6h388c/9hhOu9IjojId2T9xWvfdwSLt2ZEHfdLGyI+Ha7T+95rVYtDRL5XwlfO52B7nxEp954bcwPlnW7Z286r4dUw8/SSrwh3zTZ5wFUPRS+jDHZn1BYRJLPK9krVnZY7LdSeEVPdhW+O7+tIeh/jZaPpLF7+56okOzWgzgSBBAbwHkNbsnfjPSn/lGMmG99aOfull997rt1ob1gwCAO+7cg/u2H9DpDtdS2nxj7IncbVsAec2RPTcz6UWebzpOWJPFUH8bgulK7bm9godsd5JWr+w2N/xqpyVMagkw9fARTj7ZQoWUR1OttI4m+QagN2yAbQrdvWXyvQcemB6PgH9E2M6EkpSEyakKQWswG2hDAANEQKAM56c9EoKYFRePlLpcA5gl/ZlhQfQyzcwd7Y68/8EDuPW3jwIAspk2dLQ7UhtmQfTy4QXpJdfsy+884ueWXBSCeGrKp0BpJoCM5mi6Mlhp5Kc8EpIAgeKToIoaAFat6uhOsuOK9vEDd9yBoOmbP2XB66gAP5vNplcu7ro8vyd738Hx4IHKhNy+cmH3z0f6s+fFVKDZFgMAFVL3JRPW/rvv28/X3zhmEgvaYEuCbRGc3hR+8NOH+KGxHJIJa1vFzj5yhB+BALAkfMG2rYGp/LR596XvoJ//7Bp85csfx1f++eP4+c+uxrsv/V80NTVtbNvql4K+EI17uFnKAKhiso8kE9a2h8Ym8MOfPsRObwq2RbAlkFiQwg1bx8zd9+3nZMLaX4baFn/nQ7HE5UPZ81Yu7P55ZUJuPzgePJDfk7135cKuy7PZbPoIn+9pFwIFACzuSQ10JuzrKxV9EYO7hwY6XClEajxXGXFd+bqu9kRlolC5Ofq92QAmJybKla50mxCgs6+/aadOu1J0ZxOYLvr49rfvx/+98jdaEASI/2nHzj03bADsvYcm0xKAXjqQfotrO++eyOXVGWe8yPqHyz+Evr4enLB+LU5Yezx6u7M4acM63Hnn3eL+Bx5SHW2pFR0pe/dkwbvjMM+MDYB938SE39Xh9lhSnvGrX+/WSUGiryeJ6aKPH1y7HR+8/GZjDCRJ8Xc7Hp24IUbGZwX+6ED2/QB9tVDwR7q7kqnurqQ7Ne13B4E5rTMhzmt36fv5UlB4qgYmOgoIYJYv7LquUlYvXbumx/vQ+15oLx/JUsVT+M73H9RXfPF3ZFlCMukzHt6dv/EwgpUAgOVD2S9rxW8qlgPT250Svh9g155JtKVs7sqmobTaw5peOrY/d88hxhMAeGQgu0gS3a2N6bBtG9///jfFstERlIrF6OUZhhmpVAoP7xjDKy98g/H9AFKI6cCYdY8+MflY9J3MbAg2siB7PAn+sZRyaHJyGsVSQEODGTi2hQPjJdOWtIUQ9LUde3OXHGb2SwB62VD6DGJ5g1JGv+ftG/CqC1aKpCuxfSzHH/nErcE994+7yaS87sFdE+c/VZVSPkXqYVYt7tnge/r/9XQl9X9+6Xx75ZpeEspQW9KijS9ZIkwpMDfe+jglXbt3fKr8rcNh7BZA3DRd+V53JtnTlnROKZYD3dGZFi9/+Vk46aR1dPsdd3IqlUwz8fldHcnv5KYrk7PMUgHAdHUk/t22reNzuby57LL3ybPPPxvF/BQsKSEEQQgBQQTf8zA0vAiubdF1P/6F6WhvSxpjVuUKlW/M8sxV7WIhCL+wLGvx1FSRX3XReWLN6hHs3zeBqUJZd7Q5kgn/uGNP7s+3AGLboWerAMC96fbPTRf85e9+2wbzF+/ZaCWYyZJEi0ey9JKNQ9b3frJDF0tqZX93+w8P5kt7DkelnhYZoOrsENKcWi4rPvv0xdy/qBOFg0UYNvB9BT1RwivPWyYznS4FgV63ceHCZDRbZ6M8vL8alMGAUhqpZIL/8+p/w+e/+iV86oufwete92px8OCEdmx7MQx+MDyczsQEzRmk37Htl07k8urMM0+XF7/5dShOTkLKOt4zhw4/KSUKk5O4+OLXYPPmF8uJXF65tn3u0oH0W6LxZbOANjyczrDmHzqWNTw+ntNbXnW++OQnLsM/XvlRfPmqTyCVdFkpA3D4TvsPLbMQAL1x4cJkEKh1mXSCXnneMqknyvA9BWMMpg8WMbCwA+ecPszlsmIhzalxWBwTIZA1JRhAe8oCG139qiACjDZwbILjSBgDN3CKzuHG21ol50SnVTwPi4cXiWWjI6hMTqKSn8LHP/kPePnLz5P7D4wrx7XXSZ++u2YNnCa10yzpzwxbJK/w/MBkMmnxoQ//JQgMNlyT30Lg10FiIvvwhy57DzKZtPB831gkrxgZyC6OCbIEAGvWwJE+fddx7XUHx3Pqpee8RP79R96H6akCJvN5LB1ehIVDA8LzfYDotIZ3O8QSOEXHGCRcW8CxCcZoEEXfFAw2Bu1JC8wADLnHTAvYWv1sRNtcR9Itt+8lrii4DkEFGipQsNMO7rx7nzk4UYbjyG13jOXykep5qFnAa3p7FxDRqO/5WL16JVnJJAyHL89a4x+/eCVedNqp1vh4TiUc54zKROYbMQCJqtRvWTI9NTXN73nPO8Sq49egXCjWzL814EcufwZDEKFYLGL18avwnkvfJqamCmxZMk3gL0YXVsc3lYnM113HOWNiYlKdcvKJ1hX/74ORZdGAmZFMuFg+uoR8PwARja7p7V0QG2M2jcK6YyyXdxx534GJMn5/9z5jd7pQSkMFGq4jYCoKt/xuL7mOJAZta4DFM0wBDACa9O0bXVeO3bXtoPzwJ3+tlDFo77TRkXZwx2278dHP/I5sSzADi5cNZl+A0L8uZ2EDAgDKtj5ekmg3zOaEE44jCAEYhhAE5ftIui6u+pfPYc2alVZuMq9c19kysiD9TxGpVstipH/z5k3yTW9+HYq5SUhLzgR+jQqEiGBZEtO5Sbzxja/G5s0vkhO5KWXb9kuXDaTfGj27HulPf8517D+ezE8HK1cssz73mb9HwnHg+z6ICGwYJAirVy0nw2wEUXvZ1scfQvCm6Juo0b6ujQReZFuCP/rp2+n3t+1GR6eD9k4bymh8+JO/UXdtG5euK8dSvr31EALqM6IFhFLwYHqzhPxJsRxYq0azZv3xPTw56eGm2/ZSxdfCdURkykFgWP/l2N78p+P3x+QKayugRgeyfyWk+Fi5XFFXf/sb1sbTTkV5ehqCwsdVSiHV3oZHxh7Flov+FPv2H1Cd7W2W56m/sh3xda3NA8Zwm23b+N73viFGR0dQKZcghGgJ/KocUEUEbQySSRc7djyKC191iQmCAEJQUUqxKvDNn7qu/Ph0oax6e7usr3/1M1gyvBDThQKklGBjoI1BWyqJ2357Jy552/tVMulaRpu/3rE3d3n1HZu/IQAsG8i8k0hcAcABmD3fUMKV5kUnD3Am4+LOew7S9odzoi1pKw197tie/PVHYK5+Wu0ADEDkpr2xTCp1SzIh1u47WB68696DYsejU8KyBVkWMTOR0sqwMZbruud2ppzVbRnnhqkprxSxBAMAOyMW0NWZvFQrtbq7u8e8811/LhKOA6N1OLvAECTgVypYMNiPU55/Eq699joqVzy2bWuz0voi27IW5CbzuOyy94pzzj8bxXw+BE7TbG8FfAaDiOBVPCxeNATbtujHP/0l2tpSbqD0hVLKizw/4GQyIa76/Mdp9erlmJqajsY39XGY4dg2rvvJjaZcKgsSNDUxXbl6Z0wQ3ARYOyNhsieZ/IptW3/pB0oaw4aIhGUJZmZx/4M5cc+2cZGf9qk9Zf23CvQbxp7IX380vIpHwxJoAIixfeM3bN818bzOlHNaT3fikq4u5wJB/AlBglQQ6MGBftHT080TEznlOs6rXS1vXTaYPTXGEgQAvQGwicTaSsXHyMgS0dPbgyAUpMC1WcuQVii1rz/5JHz+C58igIXWWiRcd+lkforP3LyJLn7Tn6A4OQlRAz4fFvjVfSkFJicn8cbXb8FLTn8h5fPTnHDdpVprwQxx5RUfopNOOgH5yakY8Lk2ZuAH6O7OYnjxoPB8HwRatwGwYxqL3AqoZX3ZU61A/Npx7Nfm8tMqm+nkvt4uoZTWgkCC+BNdXc4FPd2JSzpTzmnbd01sGNt/dIB/NN3BXLULHMiXHt8/WbrzwGT5wYnpyi+z7ckLhaB+Lwj033zg/aJSroi77rpXdXa29zHwhky7O5UrVH5dpSbJno4RaVsfKBSL4rzzz8FLXnoWeaUyhKA6v65qGoJQKRSx6oQ1WDTYj2uv/QkXS2Xu7OwQV33pSnR1ZRGEQlgE/JjQFxeb4sA34T4zYIyGZVk4/oRV+N61P6PJ3JTRWuPyf/hrevn5Z2J8IgdLyuje8B7mcKu1QVt7Etvufwi/v/M+SibdzpJjfTNX8ierzpyRgcy7hBTfkkIuOHAwp15wynpryyvPoV/dckeodjLdt2NvbsuByfID+ydLdx7Ilx6PCZJHJZ7gaMYDVG3Tckv4gPYBQHW1u9ss27o4l5vkQqEgvnn111GYnha33vIbY0nLcl3n3HTSWZXstG+cnvZLXZm2sywh/7jiVfSb3vx6seaE4xBUyjX+3wAwBoQgeKUi1j//RPR1d9GjO/fQBz/wbrxo0wtQmC5ASnEI4HM0FpqAz5EqS/A8DwsHFqC/vxc7Hn6MLv2Lt9BrX30BJnKTIfAZNdYSAt8ADBjWcB0HBw5O0PW/vFUnk67Fgm7JTVfuHRzs6O5rS/2LY1vvC5SShWLJvHbL+fLDf/O/8bkvfROPPLKLk8mEMFq9Olf0HlkDOKcD2Fan2EfNJfx0BITwNoAPRG7YmwuVRzpTznC6o/2ku+/epru7MuKvPnwFFg910c033cKTk1O6vb1trdS4sKPTvUkSnQ7mF1u2Y975zreJ3p4uqEBFs7gR+FWAEgl45Qqet2Ed/vR1F+G4NStQjKl8hwc+NwEfNSogiFDxKjhu9XK85o9fjrUnrEZhugAhKAorM3V2EgG/yqqICEYbXPeTXxpBEMx4IJNOjLssf+o49ulT0yWVSibo/e9+q3jfpZfgK//2HVz9nR/rnq609AP1tbF9+c9siVjFtqcpRP3pDgsXADDa39/NwruPDXfbto0fXPddsfz4Dbj/v2/Dey99P2677Xeqp6fL0toUAZ7y/WBg8eJF/MPrvk3JhAutq8YQzAA+x/aNNhCCYIxpQJiqno8jBr6p77OpsQMgHLvKjep8H7WZXwW+idTWcrmC11/yHt6zex9ZtrUXhA5LyvaJibxat3aV9YG//HOsX7sad9+7HX/2jstMoDRIYJy1f/zYvuLBI/AcHnN38GFtBTueeOIAa/N+17HFxESOP3H5J2G8SaxetRLf/v5/4K1/9mYrl8sbrXWbYzsDvh9g+YpR6sykoVQYFNoK+M374azkFsDHDOBrY6C1ggoUtDE1sh8CvAr8OoJV5YgQ+NwE/DjVCJ1LAEMphXRnO0aWLCJfKTi2PWC0ac/np81rtpxvffGzH8GykcWYmi7gqq9cjfzUNDu2JYw2fzW2r7j/qer4cwEBULWjj+3Lf9UL1Nburqy89vs/0j/+wXWALQFt8LErP4bPff5TwnVczk9Nc6noYfWqFSDHDq1/QIMGUJ/BLRAhJifUgV+/r6qnp1IJZNKdyGbSSCZdGGNgjKmNx1yX6Gv70bYW6sF10h+XHarXaW1gWRKjy4ZRLlcwXSiy4zj8d5f9hfjg+98OZoYUAjfc+Btcf+OvdTrdIX2ltj6yL/+Vp6rfH0sZYFYvVzaTvAOMSwCWd999Hy688AJyHAdesYD1G5+Pzae/iO6//wHq7GzHe973TnR1dkCrui28peDGmDnLWwI/9E3YjoWE6+Lee+7HL264GXfdvQ3QBkND/WAOjUzhbSYm2DUBP6IS4dARgsav4bhqCWTSnbjr7vsxPDxEH//oe+nFL3wecpNTkEJgerqIv/3oZ7lcrkBIEbDAK3JTlf14hhJJnsnUMAuAGulL/4ObdP96//6D6l3verv1t5d/BKWD42AC2tpS8CoefN9HKpWE73nVqLtZgN8sBxwa+I5rYzI3iQ986BP43g9/BtswSEoEtoU/OmsTPnLZpehMd8L3vNDoNAP4cSDXBdKZwK/vs2HYtoVSuQzbsmDbForFEsCMdLoDV3z6K/jXb31P9XRlLM9XHxt7Ivc3+MNT0uY0AhAAGhgYSKRQuZuIRoJA8Xe/+01x4sknoTRdAIEhhAARQetI8m8Q+FqQ+BYyQQPwIwGNRCiRv+6N78Svb/oN/vrFm3FyhaGmp/Frv4Qrx7Zh42kn46tXXRFK7zHP5qzAn3G8jqBxodBoDSFEyGa0jgJQErj7nu14x6UfNbYlyTCPtRln3d379pXxDCalPtN5AaJQKPjZ9uQOy5KvKxVLZuzRR8WFF/0RYEzN2MNVKf4QhpvZgR+XCcKtNhqdnR34t69/G1/44rfwH297O97wlj/D4uFFENt24AUyhWXd3fj8nb/D4IJebDzlRJRK5egZojFNXTUMj5kaojXM/Brw69pBiFBmxmz4yMc+j927nzCJhCu04jc8sO/gfXiGk0bEM4wAoUD4RO66QKlrMplOedOvbtXf/NdvIpnphI74b91a3grQRwr8uqBIICg/wHW/vAnP72jDWYPDgC3BXRkEjo19qoLT3U48ryOLn2y9JbQexoFr4qphpCkYzJz5hhuB32ByDq9XSqOjPYXvfv/nuP2Oe3RnZ7sMAnXN2L7cj54pwa+ZLz/TCwMgIcS7ldJnt7e3dVz56c+bM886Q/QPLIDveRAkZgE+WrhzZwM+ajNUEMGrVDA+mcfitnaM/+JXEFNT8Hfugs5NgmwLxIxBJ4GdU9PwKnUZIM5+6rMfM7WDGOupaweNMoIOIz2w87E9+Oo3/ovbUklSSueFFO/GMcoWEscAAQwAuWP3xC6jzWXJhCv27n2CP/HxT8NOuFHEzpECv1nPbwZ+aMTRRsN1XfR3Z/GI8uAVijjwg58hv2072LJAHE67R7wSFnRl4boOtNY1oFf1/Brp5xbA5/rvhc9oZgqIxsC2LVz1laux/8CEcV1HGG3+dsfuJ5WF/KxHgBoreHjf5Of9IPhtdzYrv/Oda/XPr/sZ2tMd0FodIfAxQ9pvBj7AofVOCvzR2Wfgv6cnca2fR386g45kEm0k0Ctt/Fd5HHcV8rjgzE0gQTH7vqnbBUJBoAbQmcDnOvC5UTVUWqO9PYWtN92On/7iZp1Jt8sgULdv2Df5Tzh0mPj/KCGwGfl0pt25SwjxZq01tm3bTq985ctIWhJaqxiPNbVQq5D/hvuNxximCoTIqFMNIwOAcqWCVatG8ejYTnzmpluRkwYWCexSPr6S24NPPbwdr7rgLPzv//UGFEvlGjCNicaOjRcajWLPZULTb/1Y9b76vhQC5UoFH/6//8STUwW2LIu1VhfdUvSO2ew/1gjAAORkwduVTiV6UqnkxrGxx7TjWOKMl54FyxgkEi4cx4Ft23AcG47jwIn2bceJjkXHq/u2Xb++um/bsC0LruvgvHNPhy0Frn34Ifww9wR+VslhT5uNd7z5NfjIZZfCti1IIeE6NmxbRmOF+nt1dezG/8PVhmPLSNeP9m07Go/Q0ZHCP3/1Gvz0+lt1Nt1uBUp//pF9+S8fC8HvWNkBZmVBI9lsByVwL8ALpbTMVVddKdIdHSgUiyBBM9S61mSfI5tRzFjUII1HrIAE2lJJPLZzFx5+ZCfAjJGli7Fw0SCKxVLkeKIGPT5u64+P3Xi+URCtshCtNZLJBAqFIj7w4c8YbbQAaJcqmRN25vNTT7ezZ64jQJUK6dH+9BaS8t+V0rAtKQOlEQRBFAaGJ50JRy1voRpZd10XrmsDADwvgOd5NSPU0fy6zIBtSViWhNJGSyHAWv3Jw/umrj7Ws3+uIEANXiMLMg9Yllg5VQyMY0vhOrLR+nc0+U/MZk9ERxfw8RcjwPMNAsWmIyWF0ubBsScmV2KOFImYMxRgpD97niXp2kJZ0YVnLRSvf8Vw6HqNSHujNtBs+8dMC2Dc3x873sqGEL+eDjle8282uqm5adjqcW0Y//nzCfzo5pxpS0hWmi8YeyJ33VygAMe8RtAmgLYCkBKv8nwj14x0qsvfd4JwHUIQmLonsJXBpxWwmi2FrSyKPBtQG3n9TETi2M9wDBe4Kb2gahIOr7MEYeXiBB7aWTZje3zLsfEqANdV3/05jQBbIwFIEBZVfIO1q9Lk2ISJSQ+WpJk2AG5O7WqcejNiBGIm2VmBPAvgGwXOVsDmpmFjPosYsgSKkW6XWLM0Sfc/WoHriEXxd39OI0CVDTFjWgriJw5UIIlhyzqLDGP1oy9NiNn4qyNEACQGNQYKRMea0sAoIvXUyEIIXBsLxNHPcXy0mIDZmFc42zkGYElAELA/F0BKYhhMzRUWLOcAC5A7AZNuTyxIOPKlj+4u6cG+hDxueWeoJwrAEgRJ4b5sWoUAJLU4Jij8PzonqltBsCg8Xz/GsKr3Uv2+cOwwM03U7gnvE4Jq5ySF9wlRP1e7jsJClD+6ZRL//tMJnXSF1MxfyBUqv62++3NdCCQAGE6n01abuBMGS7ThYPVIOyUSEsZwVVyu5RNKIVCLEo0rfdxsZ4pL/a2Pz7ieZz3TPBDi2mnoczCI8Sdd1wIYDz5eYSmETeCdJol1Y2O5qcM80HNKDQxTuocy6yzQ1QK0ouyZBhXQxISrYqEEbXQtZqAavkVCHNGrzdT46El/KYodYISxfalUsqZWCqpDVxAh4RCM4QdB5jU79uTvxBwpFjmXqoWHFT26ujozCbzSkjieDFLRB9YMnEOgFURkzj3nDJFOd4QRwyRgJTJgoxBU8ojrZ9ysssXVtTjFaFIZm8+3Vv/qaqWUAlNTBdx48+2GmQWA7QT8jEOuAgaVGOYeUZH/tX18fBpzqFLoXCsXP+uHGR3I/huA11u2rX7yo29YwyPD8EslSDsBmV4F8DS8Aw+FOYSxDJ0Gb95sIVwtY/tCC21IXEws7asxWNQYA9ex8ciju/CGP/sbpZWyAPzrjr25i5/sOz5XtYD4YgDQpkg43QpgFJBDgN4N6jFsYFmSKhUP+fEcvEoF0gnQbufgl3Io5iYBEo1Ru+BZgjvrSR+tgjviIV11d3B9jOo9xjBsS8LzfUgpSCkGIHo3AdZuQO4A9Ka6yqsxXy388FbaeP78DkDvAHgUSJvIQ9jWlow0BIK0bEjLjgJKKXLkiBhAAa5l8kRaHkfKGokZ16B23kTHRN2wYxBRGANmAsHUIipSyQRc10G5XIGUSEfvYACYrZi7i8DcXmo+HSJ0GmPQ1pYi27ajWAADEhJggtFBLauHY8EZjQkbiAVvmpZhW42RPaYhvJsbModMzepnjIFtSaSSCYqCP9MxUj+n2/LMdQQAAKzs7m4HoU8rjUy6s5YvGKaI2wAYRnmxUK3qdI2KQsUCS0LSHefpzbzfNLEJnhEb2ChThC5f13XQ2dFOWhsA6O3t7U09G77ts4ECoGypHoAyShv09HTBti0YrUMVywoRQCu/CagIZ208SYMZJhaqVUvpMq3j+uszvXkMU88MjlGAbLYTWhsQKJMSfs8cFbSffQhgCTEohHCM0dy/oJeEEDCRNC6kC9YaRvkx6dzUYviaZzlMnLwjChlrBDAbE0sUnUkpUIsPrP+WEITe7gwZY1gIci0pBucR4KmbiSNPMI9SaGExixYO1pJHQAJCOtDah9Z+ncfHgIeW6p5pIOEz2UBjaHeoDjapjyZWESSKTRzo7wUIhgiA4dGGd5iji4VnxUIrmBm2ZfHChf1QSoVp4MKCkDaCSgFGB6hG/NQ8e7WEDjSpd9Uw76pOb2bJCI4JhGiyJ3BjxpJSGgMLumFZFoeIRSufDV92TiNAtQAiEU7QWqOjo52GBhcgCAIABkI6ICGhg3KUTiZnGnIagNiYvh0H9EwbQLNM0EhNgMZ9FSgs6O1GWypBOiwicXz8HeZZwB/G//UGwBZEq/0gwIK+Hurr7YbvB2HGj50AkYDyS41kvRab3wRg08zrUSPtVWEPzQJhlVLE076arIYA4AcBurvS6OnOUBBogGjNpnCC6bksB8x1BMBUX3oRiBb7foDh4SFqb2uLcvgJ0k6CjYHyizP1dm5O2GhRxAF1FjAjuaMmI5hYbiBqOQjVSiBcKwah0ZZKYGigj/wgAIEW712QXjTXBcE5jwBaYL0UwtHa6JUrRsiyRJi6TQTLTkErH8qvxPg/x/R/E6vl0wpBGgVCEwvzbjAAtaImcQoQqYKWFBgZHiKtjZaSHCWwfh4BnqIGQCQ3MjNs2+LjVi+HUhpsDISwIW0XKihBN6iAXNP/TRzAcak9RsarxxEzErUq9oBaNZBG9hKPK1RaY/myRbAti0Ozs3zK5dyfs0JgvWw8TlVKIZtN08jIYni+D4Ah7QRI2lBeEcYoEMkZlbriEj+zacwZnM3x08ASuGYoqgmMTRbCONXx/QCLFi5AurONPC8ABDY2vMs8BXhSz8VL+/oWEGFdxfOwdMki0d/XA9/zw1KubjsIBL8yXRPc6u7fZkEumrlxww6arYQmxtcbgc9osi5ynVLEKYDvB+jpymDh0ALh+QEItH5pX9/hysTPI8Bs/F/AP8USssMPlFm/djUlkwkoHQqAttMGowMElUJjpQ6gwbRrYhm8rfg+zyjs1Jhw2qgWNscY1E3JiATBhGtj9fJhCpQyUooOSf7Jc1kOmJMIUOOZgjYjNACZ9evWhNI/Gwhpw3JTUH4Z2i/XBMA60EyjoNYsEFa3ptkm0OjpaxYI417EmpYRLzKJ0DG0euVSWFIaMIOJNs9lOWBOIsDWMIjCgsBZXhCgr69HrF61DJWKF5J/OwFpuQgq09A6iFnzOGb8ae3pq5P2JgCbOlBN7T4z03bQUEE07hMIw8o9z8eyJYPo7uoUvlIA4ayoR4CeR4AjWyQA3juUWSOFWFkue3zCcSvEgr5u+L4fZtokOgAh4ZXzNTt8XEWbod41+fvD4pOtWUG93q+ZWRuoISYgYhemMc8wCBS6u9JYsWyx8LyApRCrHhvKrJmrcoCYq+RfKTpXkBDGGH3y89dBClmrAewkO2FUgKA81ajfo8nTx9XKn03CXpNAONMEbGLC3+zUpFYZKCZ4VotBrD1uGYwxWggSxHRO9G7zCHDE6p+gVyilkMl00PNOPL5G/oW0YbvtUF4RgVcGIBpmKIxpVP/MLJ4+wzPKvLau9RdDmubYQdOIbFUq4Hk+jlu1FB3tbaTCwJVXzFV1UMzB5+GlPR0rpKDnlcoVXrN6uVwyPISK5wFsYLntkJYLr5yHUX6DO7eu2mFGeJiJR/ZU6w/HYwJasIIGAFdLxMTXZgthlK7m+T6G+nsxunRIlis+CxLPHxnqWD4X2YCYY+RfAICwrAukFHaglD7t1A1wHDuMAGIDJ5kOZ1kxF/X54xnAa5iVQOM1ph4TgJayQ1z/NzNr/zaNFbc9IJItwn6JFk48YTmU0tqSwmZtXTAX2YCYg+SfQHi1ChQy6U7aeMr6kPwj9P+7qTSUqsAv5WulXBpCtptIO2YJEuUG619cBaxb/tDCoTTTTNwsd4RJp57vY/1xo+joSJHSGoLwaoTp4HoeAQ5B/pcPptdJKU4qliq87oRVcmTJooj/G1hOElaiDX4pj6CV/t9suDGzePpMHTEaTb+mBZJUjT2mUUVsYUWsUg6K5ICFg71YObIoZANCbFg+lFk719iAmGvk3xh6jRBCaKP1GZtOgW1ZtVr+TjINQRYqhRyM0Q0FnOKFGRv4eEOACM8IFDWzqpFNcQNojBtoJTQiii80xkBrAykFnn/iKmhttBQkjKbXzDU2MFcehLYCeuHChUkI8Rrf87Ggr0dsPHk9SuVymMxJBLctA6MVKsVcZLWNk/eZNftnFHE0jUgCbkHmYWK+hXgAaBOlMDMDSU0MoQCgXPGxds0ydGc7hR8ogPDahQsXJrfOoSARMUdmvwQAV0+fY0kxXCyVzamnrBcLBxfA8zywMZCWCyeZhl+ZRlApgCDqfBemITizkUQ3xgSAmxJCwI083rSICThE3ABaUYyad9BHX08Ga49bJsoVz1iWGHZ14eyYwWseASLhL6q9LS4BMyzb5nPOPA06qtnPRsNNpmHZCZQLE9DKizmATF3/B2ZY7WYIgQYt4vy50UvYLDSaFgknbGYFfsPYWuPUDWtgSRl5kuktkRxg5hGg/gxm6WDPCkF0drFU4VUrlsr1a1ejVCyDwqbpcNu7YIxGZfrgzHBvxGdtC3295iVsMgGbOBuIyLxpFAhhmqlJXSBstDHEytfW+g+FbGDFyBCGF/VHNgE6e+lgzwrUu53PIwAAkFZvtS3peH6gzznzNLS3JaG0BrOGtFy4bVn4lSK8Uh5Eol4XuJnMxyN3GuL4Tcxs26LHT60JBDeUfGe0ChKNgkej+sQwBsYgBHpTrKDSCknXxcYNq+EHSltSOILVW+bK9z/WD0AA9GhXVycJ+tOK52Ogv0e8ZNNGlEpht1CtFZxkGpaTRKVwECrwUC3B2ejyNU2NnVqXdG+w4qGJDZgmT98sQaIG8cLUTRSgheew7Hl43toVoYcwUADo9aNdXZ2YA8LgsUYACYCNw6+1bau/WCrrTaedLIYG+yLjTwjIZEcPhJAo5fe3zv41TSbgeOXwJkm9fg0ajD9o4P8zu4Y1uI1bRAXPvCaSTQB4foCerk6cePyoKFc8bVuy3zj8WtR7Lj9nEUBv2AAbhHdppdGWSuL8czeFcf+oA6GY34eJPdtRLkyASDTxY27g/w0u3ThgTVPQRytPn+GZY5sjEfbqJeVDdTBSCTncBzMCpfCC561BIuFCaQMQ3rVhQ62b+HMSASwAPLknfb5tyTXTxZI59eT18rjVy2oNm0KzqkBpch/Gd90fS+Scme4VT9Koq2gxYQ+zBHTEqIBpdQ3QukZATNgzBjVAmxbUoCoMLlm4AMetGJblsmdsKdZM7smcF1EB61gC4VgtEY2l90btXvnl558Bow201mEbWBOLwiVZE7Jal3NpzNfjFmlczb3+mrN7mhNKm8c2zU6lljy/VTh62EVUWxIvfN4a3Hnvw5Fhkt4L4PvHUiV8phCAAIhqsMcBQGwD/JG+7s3SohcWCkXzwlNOlGe86GR4no+O9lRrgMywwTfn86Mh7PuwTR2bQ8fBM8ZpEO7MIXh+tcl0MyUwsZoChrHuuBEcv3JY3vfgTpNKuqeNLEi/ZGxf/oY1gNMbIcLWup2An+0IIGNGDz2jVo40HwAEQMTLR4dx+x33oFAsQdR6BMSKQ3Nj8CU3F3yeUc0DszZ6aByDG2sAz8gVmNk0kg+ZXDpLujkArcOuYUMD3bjvwZ0cFRH8IIAbtgH+LCyank45gZ7mWc8AMLKgrU+QvZoJJ4BpFIRRAi0kQeuAsACQUgpBoJ563X56ajfT0/ylmQFLSlhSwHCty8ldDOwCYwcEP0QG9xoO7o86iDd8y2cLAggAZmQg/UoB+VYSdLIQ1B3WTQjj57UyCJRiYwyZqkePDv+o9JTeho7sLP2B99KT+92oqhlbUpAUIupYEpFMzRMAfsvQX3p4b/57eJrqC9LTRPb16GDXmwXhXxhAuezB9wNDRMZ1HbS1Jamzo50ymQ6R7uxAJt2JTKYdCcdtJNdNDSCrEn5jKfj4/szy8A3nY6VnedaS8mhMAZtt25KNYIYgGmdXtVRyP0ChWMF0sYxiuYJisWxKFZ8rns9K6TDz3ZLCcSyEkwaX7Ngz8bS0lH86EIA2bICV2529XwoaUVqr0WXD1rrjV9KykcUYGlyAnu4MOjrakEy4sG0LgkLMD1v1ckseOpv03jqIs0korMkDZkaCKLi1V8+YFmHjDZK/aVIN4/EFrUvMVQVEbaoxAxpBoFDxApTKFeSnihjPTWHvgUns3LWfnzg4qSwhLG14LDuUW33HHVBHmxXQ0zH7Rwa7NzuSfjE5VTBnvPhk8cmPvR/V5l9aaQRKQSkNozW0MTOyejFDpWtdrbOhkXPcQdTCft9aXWy2C2DWtLHmdDPMZgk0s7mSm8dGQ+czikrOE4VxDkobfPN7W7Ftxy7TlnRFYNSZY3vy1x9tKvD0aAFsLq54BECYl513tiArhYncFIRArCMHAYhmftUuH7UMbqjaCYSxtsSxYxTeXpvtVOvQ1XBf+DVrx8NGEah1jWEgdh9Fpempta+W4gIO1+K6OL5GTStM1Hwi1mMcM8vZR7yeqRZjUKU6WjNSCRvr1oxi247dxlcsiMTFAK6fyzIAAeC1Iwv6xvOVB1//0u70uadmuW9wGdmJLFi0g2U7IFKASIBFAkwOABtMAoAMP1sEqUZrnmkR5mVibtwWqV8zqoWZlmwirj4ecmY31RgwMepiZqiIaDISVd3M1WfXYKMB1oBRYOODjA+wDxgPZMoQpgKtSihMjfPtD/p0/d1BPtvhr7h7rLj/aGoFR40CbALkVkB5Ff9CKUT6Revb9QlLWR4YvwumWI2Yl2BIgKwQ+OSAyQVEuA33oy3ZYHLAZEf7du1+hgznIQkwRIQwFBGXat9fimZ5teeYjOakqBqLwSTrxp/aX4u0sZo8YGqADMPCQnc1GQUYDXC4JVZgE0CYAOAAbAIg2ofxQSbcglV0LABYgVhH/o9qAUqgr8+msmfpG+9V6VLFuQgofqH6reciBcDygeytgeaNg32u/uzfvVpmOySCSg6kC2BVBOsS2PiA9sHGiz6iAVjHeHWVU4gIgCIiqlUkigBf21K0jc4xRUWdq4hBqHX/YWpo9lQNFGltUTSN2UFsgIbn5WhrIgeUCRuFNNcPqEURIfa7VHvW8H0sGEgY2DDsQMMBiwSmy4yv/fABPT5tpCD+zcN7J18Q4yBzhgIIAGZ0MH0iCXGyXy5xZ3aZTC8+G4FSQAfDaB+sK9Fs8AFTAesyoMsgUwHrCmAqIF0Gay+6xgdMfAbFSCfraBaZWYpCcENiSKO5FzFXbx0oAGpNp6o9pVDrIRVrARJRF6oiJVcRVILJDpGRBAysGsUykBGQrRDIsGG4+n+0sgXDAgYicjABlALsxF6pcgc44donjw6m1x/NjiPW0Zz9bMTFJEkYw+q1W861ejM2pssOMoOrUC5MwisXEFSKCAIvrO2rdeRV0zCmPpuqfDLkj9Ea/5+DcCYaBWZVQ4zqPoyO7EocIkw8r8/oeiCpiWsaMSESDBNRjVBIQ20fEDCIStKDajPYVGcyR/tMMSGPYrICYh3R455FHZNjgojWAZ3tSWxcN4Jr9hzQgshSWlwM4M6jRb2towT8amTLuVoblUy6+O3td8OWAstGR+F29iOd7YYzOAwICRiG0QGU7yPwPQSBB6V86MCH1ipMAzORilhtxMTxFlEUNoYgARICJCSIwq0QEkKGtgVh2Qi8Mh65Z2tUSIqagkXQQp+POXWaon3i4d/NrezrTqPmY2ZG+bmIhkASgYgBQaAoLsRwmFPgeQGKJQ+P7DqAscf3w7EltGEF8LlH0z9wNBCAa7op8Y1SiBWAwHe+/zP93R/8gjOd7dTTnaahwX4aHBygoaEhLOjvR29fH7LZbqQzGaTa2pFIJZHqyMC2bAghIKSMAEuN+nw0iw2bWABmaFMwJlojZPI9Da80HUrVrGq6NxmDGdO+aRVcFRnr/QcRqaoN1cNE1aAoYsKnrF1jTHU1deOPUggCDc8PUK74KJUrKJQqmCqUkZ8qYXKqyPnpEqYKZVOqeMzMlHBtSwpCYLC14ZvPESGQAGDhwoUJRxc+SqA3WJbsBcIaukEQOnq0VszMLASxJSUSCQeu61AqmUR7W5JSqSTa2lJoa0tRKplAKpWodeJwbBuuY8NxLDi2HXbktmW9l1/U809Qo1EFAKS06i0oeaZHsJrMUSXJxsSseoahjYZSIfCU1qEvQ1eBGb2fUvB9BT8I4Pvh+/pBgIoXrp7vo1LxOdwPUPEC9vwAgdIcKAWtDSLfEAlBJIWAJQWkFJFvwOw34K/7sv2yXbt2VY6WIHi0LYECgOnPJIZdx3khCXqBIHGCIBomYIEQIlH19lU/sImCJYwx0NEsieneoT0HVMsOijp9sxBElpQhtRAUmpMFRf+LeiNHIWrvKKLfJkEN/xtTn62IHFZVZDHGsDGN/n0TsxuEM5thwpsp7loOlV8iCnlWHTGj5602mKQYsjIDmo0HxgE2eMTA3GOYbw0C/6a9ucpjR9spREcZ+G60GgBBRKbaHAfdSdvtd4QcsiwxJAQNkkCfBPWSEFki6hCENiJKEeCCyCaCjL5ca1RvMPE2d/DmWEe4mZOk1jU2EhVbefIimMU8fdTgLayen3GuBX+M5A0N5oABj5lLDBSZMc3GTGjwQRjap43Zq4x5wld6V8k3e4MgOAigGJF6O/rGXrSauYYABMCJHtQB4CYAuxLKGRRbRYQYDoBEhDBtUiIpWLhCypRlURsRkpIoKUmkBFGSiF0QJQRRggiOIHIBShCxDSKLCBYxWSBYACQRWWCWIBLU+Ps1vOJqTkL0MWs5JjHLbtiYiDQzKwAazIoZigkq3KcA4Iph9pjhG+YKmCvM5BnmsmZT0sxlZpSV4qLRumTIeFqjHAHXA1BBGBCiY5FADIATgKqEk8mLrgmiLc81BKhSAbtptZoQw7Gi46p+XkariAEKTUgTX6npHhk7J5uujY8b38bfn2Nxity0rQLFtPhfx7Y6dk985dj43DSuBqCsEKhK1YFbBfRs65xkAc1ewSpwm5HBavq/eevEgFsDpqj3Do4jgTCNgG3eb14P997cTL1brHGgGjETYUxoR5yBKNXVR2jGDVpsq/uqCeDV/496aNjTnZVSnanWLMC2m5Alfq3VdKx5drcC9mwU5GggAGZBglYIUAW+qs7yplU3ATWYBSlUjLI8nZFqz9gimma33QLossV2trUVaxB/4Ow/UipgZiH1+hCrarGNAzhouv4ZCxOfC0UK4jxdHAbgzTy/FRK0QoRmnn84CtAsExwK8M2ywOGQIX7NMU8Tn9MdrWYh76KFYEhHSAUORQmeDP83syAEt9gy5nDfoLmOAE/1vegpvCsfgjLML/PL/DK/zC/zy/wyvzyrl/8PJhbeW0NOnZoAAAAASUVORK5CYII=",
	wR = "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",
	wB = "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",
	wN = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAybElEQVR42u29eZhcZ3kn+nu/75xTWy9V3Wp1t9TaumVZki1vAtvCBtnYxh7wggkEbGcuDiFwAw42EHLDnUluGEgCJAYmcwOEMCRAkvtMQpiZLGwTg0UMjle8YFmyLcnapd6XWs72ve/8cU5VnTpVbRyuJUtyf89znqo6dep0db37710+YGktraW1tJbW0lpaS2tpLa2ltbSW1tJaWktraS2tM2Sp7YAFQC39FEtriQlSS5/hxJYNg73r+noLH+3tynizZXc/Im3AS6R/hUhESOqrWtFvKtD/Gh0svQlAuBWwl0h/ZjOABsBjK0qvUQqvDYz4WusMKXxzdLD0pkeAYIkJXgEaQFjuVEohNKFaWFhgrbWzxARnPgMoALx+1cCYVuqmSqUqZ29Yr2+97RfV1NQ0aytignWDxeuXmODMXBYAjA4X/2jTmuXSn1PBFz7zuyJSlg++9zbpzylz9qoBGRsu+esGi9cDwBITnDmLANDmkZ6+seG+yXXLe/iCDav58J6HxV/YL1w7JB9+37+XvogJeIkJzljp77tz0+rlsiyvw9/5yK+J8IQsTDwttZnnhN2ICfqXmODM1ADr16/PjA2Vnlm/osTrV/SZpx/5ZzHVg1KZekaqk7ulNvOMcO2AfPjXlpjgTHMCLQCC8vT1tmOdNT9flquuvkJt3HIO3GoFigBSBDEMt1bDp+/+BG6//VY1OTkllmVZStHfpRxDio8lBjidNIBA7mJm2LYtt932dogkQD8RgAjCDK9Ww6f/6OO4/fZb1MTElFiW5ShFf7d+sHjDI0BQ/wQAxLmEM5IZzgQomDYDzgQQnDXYd7Gy9ccXFip86bZX67s+/OvwazUoRYAAEtETBECEYUKDf/fGazAxPkH33/8gd3d3WQK8rVjI4Lyy+yN/eDhbLpeD/U3oWNc/vsQAp8735wnAjA2WzhElX7Bta2WlWsVv/daH6NwLz4sYgKhBfEjMBAQwM0wY4o1vvBoTE5P0L/f9q+RyWW3b1pUzeed6h8xv9Hdlf7HUnc339+aPTC/U5mLiqzOFEeg0/t4KgBkZQS7Lxd8E6Ddt285PTEzJxo0b6Nvf/SZsS4MNx/+lxOSSFm0gzFCKYDsOvvCFr+Czn/2i+L7P3V0FHYYhiAggQFhmQfQN5vBP9x6bfzjJgKczI+jTVeoByNhg75UW8t9wbPvtYWjsmZlZ3rTpbPWpT38Ma0fXwvc8UKz+Gya9QfzoOREgIgiDAK+94nJctu1V9PAjj6mDBw9zLp8TZhYRGBHkFdFFWqt3lwqZc0vdmT0zZe9I4jvJEgOc4LUdsPYDZmRkJDdQ0J9WWn3RsqzBmZm5MJfL0l0ffJ/6zGd+D+s3bkLIOVhOHhxUOxAfDW0QWwQQAbVyBevWrsaNN16Hfc8foMcff4oKhTwxi8o4SkIWnpv3dSHvnAPQu0pd2aFiXj8yWwkWTldzerp8aQKg9gNm3WDfxTb8/+HY1s1+EMrs7Jxcfc2V+vNfuJtuesfbYOkuGMpDWzbYr0CMG5t+aWGEiPit55Qi1Go15HJZ3HTjtZidncP99z+MQj6H0DC99U3r1brVPXj0yQnDAiufs18tULcUu3LHZsruE4nISpYY4ESo/KHSh0jTX9q2NTIzMxd2d3fr3/3YR+k/feI/YvmKtfA9G8rKQsIKwupELP2UsABNgkvKLNR1gyJCGAZgw3jjG69GpVrDffc9AMfJYN+Befw/H7oYb7lhvXrq6SnZd3DeZBxdtC31C8VCdm2/k//BdK3m4jQqOjnVGcACYDYMdy0rdhe+Ztn6LhG2pqZnePv2y/WXvvzHuPqGGxCGGYjKgRDCVCdhvLno9294/wkHsKENWqMCgTQjBAAsAs/zcO012zE3N48H/vVhMCx86559+MCvnIf3vvNcchSphx6fkGot4ELOvsiQuaFUyP3LTMU9FpsrXmKAn1/lWwDCdYM9F4Osf3Js+/JytRoaw/QbH/mA+sO7PxFJvW9DWxbYm0VYm4JwAJDqYO+RMgVJHmi5ABL7BBCB63p4w9Xb8fyBQ/jpT3fCsIUdPzqIt163Dle+fjUuv3CQnnh6Su05MB92F5whgdxa6so99pOy++zpoAn0KUp8AmBGh4rv1Ep9w7btwenpmXDVqpXW57/4Wbr1Xe+EMRkI5UEIInXvVyKqEQHCKbUvCbWf1AaJcw3ipzSDCIwxuOr1l+PBhx7DsaNHcHwqxPGJCt7wmhUYHsjh5uvWYnyiph58fMLks1YeoHeU8tlnZiruk6e6JjjVGKDhQI0NFz9jWfpTpMienJzma665Uv/5V7+ALa96NfyahuXkwP4cwuokwCaS+sVs+yL2Hm3EjxdHjCAiICIEYYiM42DbpRfhH7/1fQj7eOypGaxaUcCWTX0Ifcabr1sLBagf3H+UM45SStPbil3ZZx6LnMNTVhOcSgxgATCjpVJvXyn3N7Zlv9MPAlMul+n9d7xXffZzn0RvaRBBmIVlKXjlcfi1OQgLQElYTjo4e9KB+NJOfJGGFpD685gJPNfF0NAARkaG8A//+M/IZh088Ng4rnvdCIo9DioVH69/3UoUux363g8Pi2Ur0Yre0pvP/GS24u46VZnglGCAWE2GYwM968lR33Yc63XlcjW0bcv6w7t/j97/oTtgTAbQXYB48MrHkc/ZyPT0wsll4CiC53sRapcgbGuYl3T2muekBSPgxufqR50hFBGq1Rq2nLsRExPTeOTRx1HzFI5PVHHTtavh+wZeLcBrLh5EX49D37n3sGRsTaTw5lJX5rszZe/wqRgi6lOB+DuAcN1w8bWk6NuO46yfnpkLVwwPW1/5i8/j2puuh1dVsDLd4GAeQXUS+UIO9/3wfvzV1/4ajz74CLRWWLduDQI/WIT46HiuhfjCDW1RJ3zDJ5CmGQmCAK/augXf/8H9qJbnsGvvAjaO9uC8jSV4bgi3FmLbqwbgaKLv3XdUCjnbYcG1/V3WX02X/eqpxgT6VCD+6HDvzRrqv9u2XZqcnDav2nqh9bW//BLOueAC+K4NJ5NH6E4jqE6j0FXA5+7+E3zlK3+FXTufwd9943/gf/7Pb8OyLGy77GL4nt9m7zuFfklnryHtiBghonnyfGwKIAiDEKViD/r6SvjWd34Ay7LxzN55vPmaVdA6MkRuLcT2SwYxOePRjx+dCHu67L6QactM2f3LJQZIhHn7gXB0qPRepdTXtdb25OQ03/Tm6/WXv/InGBwaQRDmYDk2guo4AncehZ5e3PvP9+JrX/9v+Kd7vod3vedd+PG/3Ifjx47h/h8/iEsv2Yq169bA931Q7BVICwCUcvbSxGduXC8t0UNTKxABtZqHzRvH8PTuPdi7dy+OT4VY3pfBtq3LUKuFUIrgByGu3DaIR386o559fiHsytkbuvPOwmzZ+/Gp5A+ol4n4CkA4OlT8bUurLxIRT01Ny7vf/U71pS//MQpdfQilAK0Bv3wsQvSEQLaFe+/9IYQBbWejEI0NLMtCGBrsuPdH0I4FYRMTXxI+AbeodLBAuEnciPh1dc/xuZQv0NAcAmMY7/mVW5DN5pBxCH/+jedwfKIG2yaIMMJQoAn45EfOw7JSRtc8Yyylfn9ssHQOgPBU8b/Uy0D8KMYfLP6hbVn/yTCbubl5+r8++iH65N2fAEsGsHpACOFXjkOMF39NBoxBNpvDow8/iltuvAG/8KabsPOnO5HL5aLcPnNDwiWV/m0AQyJgNjF7SMrzT/gCHaIBgdQBRpQrFZx/3ia88borEfgunj9cwze+vR+FXJSC1kpQqQZYv6YLH/21TVTzDJRWGVH4f1+pTmCd+Dw2WPyi7VgfCMIwdF1X//4ffIze/6H3w3cJVrYIMTUE1QlATIP4IgLLsiDG4O///ls4cuQIJsYnUCjkEYYGvu/jrjvfi9WrViDw/QjJA1Lp3yikcxwHYRi2E7ch7VFEELkDyfOtTEEErFgxiG9/516wMA4ereLG16+A4ygwMxQBVTfERZuL2LV3Xj2xezbsytujvfnMvpmy+xhOgTSyPsmahkaHSl93HPuXPc8PwzC0PvufP023/covwasAdq4EDsoIapMtsXyUtycEnofR9esQ+D4eeOARMDOq1Rpc18Mdd7wbt9z6C6hWqlEJWIu9j9S5UoRKuYy9u3eht1gCKZWQ7KYWQKwFksRvdQijFJPn+RhZOYS9zx/Erl27MTMnWLcqj63nlGJfIPoOioBNYz34h+8fhR8ISNHWVfnePzteqQSvBA1Q93rV2HDxbxzbfnvVdUOllPWFL34ON739ZrhlQSZXhPHnENam0ALWt9TyCUwY4nVXXIYLzt+Cvr5eXHTRebjrrvfi1tveCrfmJiQ/EeNzZNe1ZWF6cgL3/NPfo2/ZAPoHliMMfFD8N1o0Qh0XELQ5hEmm0Fqh1NuL73xvB1gIM/M+bnr9cMOxJBJ4vsGaFTkslA3d++CE6SnYpZoJZ2cq7o9ebi2gT4Lal+2ApYeK33Ac+y2VWi3IZbP2f/3K53H1m94Ar0rI5IsIvFkYd6aF+IvF8r4fYOOm9bjyqu248vWvxbo1q1CpVFPElxZYFwCYDfKFLhw7fAgL8/NYO7YebExTSyQjgiTxE6q/yQDRVb7vY2TlIB57YhcOHDyEiRmDS84vYXQkD88zjfREEDLOXteF7/1oHLMLISxN5/U5+T+brtU8vIylefpE2/z169c7c45803HsGyuValDI5+0//+oXcflVV8CtEjK5XgS1aRhvpvk7pEK1Vlg3+kE914VXq8F1Xfi+3672U46ciICZ4TgO5mdnceTAAYxuOBva0pG3j87gTxIXQMok1KOBXDYLZoMf7LgfgdHIOIQ3XLYcrhfGTCkIAsZgn4NKzdD3/3WCuwp2jwEfnam4D7ycYeEJiwK2x4Ucpjz5F45jXV8uV4Puri77q1//ErZtvzxB/CkYbxYNND8RaiGteuv1lyJQSkEpBa0oLvtOOnPcYrdbkD1m9BSLCHwP1WoFRBQTORkSthM/yUhJXyCCiKvYdvGFGBlZAUUhfvjQFI4cr8G2oh4EiECToFwN8OarBrFqOEeez0KK7ti6FTYAc6aFgXoHEI4Nl97jWNY7ajU36O3tsb/6l1/CxZdvg1fTyOR6YuLPJSQfbenYVggXi+Tw07BuPcjjNpvNIrBtu1EIGrkIKUZBAgsQic1BB0xAODYDAZYtK+I1l1wI5hBHxj3c/9gU8hkFjrEExL7A6qEsbrhiuVqohmJZasPM4dLV8X+lzxQGUAB41ar+FQA+ycxsjNH/+Y8/hVdddgkqsxXY2S4EtUkYdy4h+dxB8rlF9UJS5xoagxPqmZvSnoJ068QLg0g1K6XAaelvsfWdoWGJo4pkjiAMQmx/7cXIZhwYZvzz/RMwzPHno79BELheiOu3D6CnYLExIqTwq62sffozAAEQOwg/6thWaWZ2jm+//ZfUVW+6FuWJKSgK4ZcPw3gL9bKb2ONO5esbCbzWNK68UA4/6cFzXfqT5iAys+WFeSit4WQyYNNuLppSzg1i1zUC6iYCEmsOBhFQrbnYvHEMa1atBMHgJzvncXS8BsemBqJIJKi6ITaPFXDJll5droakCNesWZMfiu0bne4MoACYs1f1r1BK3V6tubJ6zYi+49ffA3+hDKXjog3jpzz9pIT/HDl8TqN2nJBkJFR7FAlMjo+j0N2DTCYL5jBhclLwsETIX2RK0KIBIK0AURiG6OkuYOuF5wAS4tikj588PYesQzFCyQ3msTVw9bY+ClmMVqpL+ZnrX67czIlgAIRBeIttWV3lctXc8o630uDqEfhuDUQENiaCbY2BMablx2/N2iUYImkW2pA7bvX0JQ3oRFqAhaFIoVIuY2L8GAaHhqHjzqG6dkhGA437gRNaIb5fiknq/BqGBhe/6jzYtoUgZNz/2ExUk5wsLoGg6hpcdkEvBvsd+AGLhtxc12OnOwNE/4DSNwdBKH19Rbrhxn8HU6tGqBszstksCt3d6OouoFDIR14y8MI5fFksh183CylPv0X1Rxk+YYa2NI4c2A/fdbFyzRqwCVtDvnSY1yB2KzooaI8siADX9bDhrLVYvqwfRAY/eXoecwsBtGpqIYLA9w1GBjO44OxuVXUNEanXbFzR3f9ymAH1Et+Lz+7vX6GILqxUa3Te+eeq9etH4dVcQASZbAa7dz+LX/2VX8cv3fYe/Oi+B5DLZ2HYLGIK0s5eOhbnFscv6aDV1X9d7YIIvudj986nsHxwCH3LlsUFJAA3sn/cVgkkqYgAvLjPEAQB+vt6sWHDOkBC7D/q4fnDVWTsqBEVcdTAzNBasO28HjIsRmsqBqIvfznMwEvJAAQAQSbcpJXKB0HAF16whXQ2A2MMtFaoVKq4687fwt/+7d/ju9/9Pt73/t/AwQOH4dh2w9tuOnudcvjtIVg9ZucGgZI5fI4BIAPbtrHvuWcwMzmJs8/dAgI1IoBO5WAsTU8/CQolfYpkelgahFXYsvksEATlqsFPn12AbVEjHIzMABB4Bls3daE7b4lhAYSuiPGT09MEbI8ZQAnWAoBSikdH1zRUsW1ZGD92HHv37cfw8ACGhpZjfHwSe/c+j0zGiU3BC+Tw0cH2MhoxekPlpyBbZoHSGgtzc3ji4Yewau06DK0cQeB7LQRvag1uMSWSZrg00MStEHLgB9i4YR1y2QyYGY/tWoikvxGqMogErs9YPexg1VBGeT6DFLYBwI6TDAq95GGgiCoBEVJXLBYBE9tHz8Oq1SuxbdurcfjwBA4dOorNm8/Gli2bUKtGDmJLqXZLDh8QFnAajwe3hn4JgiSregjAI//6YzAztmzdCmZuB3TS90EH/J9btUAaZCIAvh9g1cgQlvWXADB276+hUg2hqTU0DUNGb0Fh07oceT6DCOdsHhgYin+Bk+YHWCfgng2vjo1pUeME4DN3fxxbt56ParWKW97+FvT2dkdZPEWxjeyk8uPbptVvqo4PjXCNG0TOZLN44pGHcWDfXrzmitejp7cXnus12sIbsC6SoA+3NJCmGaphDpKhbPxeEATo7enCypVDOHBoHEfGPRyb9LBy0IHvS0zZZm3COaN5+rt7plgRdXnK3wTgWD2cPk0ZQCZABGMMjU9MQmKcnpRCEATo7i7grg+/DwDgV6pw3VQPf7pUu/6aUynbWEUwR84bxyVdRAStFRzHhlIaO598Ao8//CA2n38B1o6OwXPdqGewQ+l309Z3qAhCe71Ap/SwYYZtaYytW4X7H3wMs2WDfYdrWLfCgccSda3FzBIGjPWrMsjYxACUKH0+gB9sB2jH6aYBdsSST1o9G0umevLJp0B12x5LaxgazE/NRKpZUVS82bFOP+nJc0NChSNni+PQS2sFO5OBbVkQEdRqNczMzOH4+BRq5Tk8++SjWLf+LGy58CL4sd1HouyrFVdAAy2sgz9YFPxJaIFUGMrMGF27EpZW8APBnkM1XH1Jb+M715ndDwQjgw6K3RZqnkBDzot/S5yOJkAAoJczT8yye7hQyK+4994f8bHDR1SpVGykbAkR0SRVtt1WwIGmk8VswLEJsSyNbDYD29IIwhCzM3PYvXsvnt71LJ7a+Sye27MPR44cx/TsPCwSfOQD/we2vW47fN9PlHuhTbJby77Q5u23ppabTJlODwNAEIZYObwc2WwGfoWx56AbjaqBQIQakYcfCopdGgNFi/Yc8uBkaH38W5rTlQGsR44erY4NF/8mm8188NDhI+a//Jcvq9/7o4/Bm5iECaN5PM0+riYTMKIYmxO4OxHBtiw4ThZaK/h+gKmpaTy3Zz+eePJpPP74U7L72X1y5OhxrpSrBIi2LAu2bSGbzWB8YgbZnmVwHBvVahVa64TU8iLgD9qvSWkASAdzkChCCYIAA8tK6O3pxkJlBgeOeah5HE8nazIhG0E+ozC0zKZd+11kQKvXrEF2/364OElDqKwT4AASiD4bBOG7i709hb/46v/Hg4MD6gMf+FWIMGrVGowJW6SNCFCkoG0blqWhtQZEUHNdjI9P4rnn9uGJJ3fhiSd3yq7de+TYsXGu1VxSSutMxqFMxlZ9pV6wiIgwaa0xNT2Lm2+8BldfeSnm58tQMRLZVPVoa/xAKiPYqRAELfBvqoI4xiBMwOgq5NDfV8ShI1MYnw4wXwlRyCqEJiptizAlgdbAigGHDAtIsNwO+5YB04dO1yiAAeg9R2YOjg0V7yCor+ZyWfMHn/yceeTRx/Qv334Lzj3nbPT2dsPSumHXAz9AtVrD7Owcjh49jr37DmDXruewa/dzsnffAZmYmGLP98nSEcGzmYzK53NgZhaWvcJ4NDDhQ4B8yLKt4dnZebn4VefTx377zobHXpe+Vsnu0AuIBILY4n+kHMYXKCI1zChks1g+0AfgWcyWDSZnAvSszMIPmn4Ac8RkA0WbJGpAzIHNAIBDJysSOBFhoAGg9xyb/dq6od5lltJ39/Z047vfu9fcc8+/YM3qlbRi5TD1dHfBsjQ8z8f8Qhkz07MyNT0jc3MLUnNdQETZtqUymQx1FfKqu7sAYzgUwbPM/BCz/JBZHvDtmT2HDqE2Olj6E9uxhsuVKq9bu0r94R/8Fmzbgut6KelPFn22O3Bt5WBAQ7LRkVHaTQlLZOoGl/fHKWDB+HSA9auy0b0SzWGGBcuKFrQCE6CZ1RBOUyewjQn2HZv7zNhQaaeI+WSpt/t8EeDwkWPY9/zBGB2Lyr2VIljaIsvWyGYc5HPZGFqVeRF+JjTmQQrl/lDph54/MvVcWjLWDRU/5dj6fTXXM7093fruT/3fWL6sDwvlCrRSMGEQdQ4jgoxbvP102Re3a4FkgWjaZLTfr5kgGugvQimFMGQcnwoao2eUUMMMGSModetmTSNoeR1Z3XEaM0BCE8x8B8A9Zw313SBKbrJt+wLHcVaCkIVAARICVIVgisGHDfOzJjQ7ifDTwNi7909MHetUcrYGsPcD7uhg7+2W1r/pB2EIwPqDj38Em84ew8zsHCytwWzg5IsIvDI4DFpSzk28J10O1hoRoBPy13Ak2vMIEEFoGMv6irC0ghcAx+oMwM2xVRFuIMhnFWyLoq9FKJ0JGqCFCQAEzx6b/iaAbwLAmjW9xSxb+cCwJcb3HJOt7p6aqiyWD4+HNdexBgaA/YA7NlB6DSn8qQCmWq3p3/2Pd+KK116CqekZaK1hTIDuZWvRMzCG6cNPoTx9CEpbLd0/nVrDW0q/kxhEI1klbdBxizYBYIxBsacAx7HhBozJ2QCmoV2oEQEZI8hlVVQ5FDWc9J1JDFBnAkrkHcz+/XOzAGabl1QauYnt8XU7GtkgyI6ombIl7bxmID8ELf/NsmxnanqW3/2uX6R3vO36BvHZBOjqW43uZevgLkzCLU+CSMWOV9rTRwdEMJHpS6KDHXoGG61kCXDJmBCFQg4ZxwEqNUzPhzAm4S/UNYABMhbB0oQgUlBdZxoD1DECk0wbJ54nY13e8cJVMY0Z/lo7f2079sj0zJy5+qrL9F13/DLm5uehlQaHPvKllegZGIVXncXU4Z/CBF48PYwXzyOgE/iTbBjlRJ1iMo+QKiKN+wXy+Syy2QwIVcyWDfygSfgEr0BrQCuCH32R7JnIAG2IYYfnL2ZpAOHoUO/vO7Z1ZblcDdePrbF+9z98AGEYRtLNIbJdy9C7fD0Cr4zpQxHxiXSzArit7x8/oxewtRpp0fcTwBEbA8e2UMhlARFUaoI464dmUCFgBiyNuGoIUIRcQgOefungE7g0ol6Da7W2PuoHYZhxHOvjv/NB9JV64Xk+IAwr04XeobPBJsD0oZ0IvGpMfNMkLndA/lIVxK29gM08RLI6GNKhiDS+nplhaY1s1gHiOkDPb4aVdf8hTpU0OohAJ5cmpwsDKAAS1c3Jf1VEUq5U1Z13vBMXXbA5QvoIIKVRHNoApTVmjjwNrzoLUlZM/HZPHnHMnsz0ySLFINKp1wCtxalINKSwCCxLIZvNABDUvKgIBEgiyoncwsv4w57y623xXAGfrT92bHvlzNy8edN1V6hb3n4DZmbnobUCG4Oe5WNw8r2YG9+L6tw4SMfTQjpU9aQLPZJFpO3lYE08oEVTcJpZ6poCjWLXXDYTN4cKXI9jGDhVfJLsbzjJyzodVP/fAmZsuPfNlla3VqpuOLJiyPrQne+K1D4AYwIUiitQKK5AZfYo5if3g5RulcpUnn+xvn90DPXS5gAdhkq0dxcRgEzGib+jwPXrvQlR23gEChJCE/kCkR1gv4Oz/IrVAARAzu7v7wbU5wSQIAjVBz/wyxgeXA7X9SK77+TRM7AOgVfG7LFnmt47t45+Sc7/4Y6hXnt1cNvMgISmSNYoNvoRksASgIxjx5AvIh+gpXsputYPGIbr1UJUi7GPJRNQj/kDx/yOY1trZucWzLXXXK6uu+a1mJubh1YKIoyegXVQloPZY88h9GoAqUZXbtKGJwmERBVxui4QqTx/U91zi8pu6w9It6IhKoYFIsQvCCOoj1MlbUEQ4QFxmZq7ZAKaXj9vGO7fKCS/7no+L+sv6fe957ZI9RNgjI98zxDyvYMoTx9Cde54pPqZOxR6tCN/7angJJqXSvW2xfovnEeo3zOaHRjxSNjoQmqaEQJQ8xihiUbYMGN+yQlM4AQhzCe01plypSr//pY309joatRqbgQtKhvdy9Yg9F3Mje9r7+pJN3qmGkbaw7ikk4hF7tfajyCL9iPEcwG0buQAwhAtf7PeFFVxOZodBIAEM0sMEEm/WTfU82qt9Fsq1RqfvX6dfuvN12J+vgytowxfvjgMJ9uD+cn9CNxypPrrapg7dO+g1YZ3LAeT9mteqB9BFulHaJSKJ1w55sjxS2oAAKjUGIYlGnWsaCYGgl7RDCCRB0j/QStFnh/Ire+4EcXebgRhEHXgWBl0lUbgu/OoTB9uED9yyNBWxJls8YIsEvNDErX7dUet2Y+ARfoRGlLN6aLR1hg/WVjCcdMKQTBbDutV81CgiZ8TJT1jGEAD4NGR0hatrTdVqjXZdPaovvbqyxr5fTYhcr2DsDN5LEwdRBjUS72b/XcinT35Zs1fh15ATg+MTHQnpR1CTkQW4DZ4uQUxrFM0Zf/r32d63ohhKBEIkXnFM0AUDBm5Q2tleZ5v3nLTG9DdVYiGOzJDaQtdpRXwvTIqs0cTXj86giytff8JECclkU1Hj1PdQK1aAkhpgfiapHfP9fJ1aeC8UUzL0sIIzIKZBVPfosZlqKlXMgMQ4k2iCOoXazUPq1et0FddcSkqlSoUKRgTIFvog53tRnn6SBT2gVpawcHcPvMXnVG9ll5A7nBN3M/3s/IIHSFkFgRBlMlWKjrSIWBoBJOzIbQiCDBTlezUK9kJ1AAQiv0LlqWL1ZprrrryUhoY6IPvB7H0EfLFIZjQR2X2WCPFi9TQ5xb7DElJaBPEwaK9gJyS1kXyCC1mghNH9H59CIai6JCEIwhE+YHJ2ZC1JgjkyNGjR6s4ifsSn2o4QNRdRLjVGCNdhTyuumIbfC+a/SsmhOXkkSn0obYwBd9diIo8FundS1f74N/cCxh9pZYC0Q7XNIdQt5oLNpzQAASt6tFixASaoghgpmxgaQCggwnBNK80DaAA8NhAz3pF6tJqzaVzNo2pDevXolaLnDxmg2yhBK1tVOeOx4ketIZxnB7xBqRz+PVr0Ckp09J7yJ19ilRncdS9lHY8o/Y1zw8ARMS3NcGYJgysFDCzYLBQYbGiHso9MQxMrzgTUC8Fg6Wu01o5fhCGl227iLJZJ1KjwhAQst39CEMPbnkKgGpO91gEsYtULncgXLL0u/NMwZZrEjkC7jAhpJXBuFHw6cVTSLQCbKvpA7AIlAKOT4eoegylAMNq1ys2G9gsBaPrjDHo7srT1gvPgef5jeFS2sogk++FV5mJCz1Ux2rddNhX9/Z//l5Aad9ZrCPhW7UAs4HnRYVeWhNsTeCIlyMGAOHIZIDQxGNhFD8T/xbyStMABIBHS6VeIrrE9XysWb1SrVm9Msr4UTTezckWYNlZuAvT0ZDnhlrmtmmfyaHPLeFfJy3QYaYgt5WMtRKbEwSvdytzAuCpTw1zPR8AwbEo1gDcwBoMCw6MB0IEYuaapdXekxkCnkoMoABAsnKeVmqZ5wdyzqYx6ipkYUzYUOdOrgciArcy2wLrLpbDby3fwiLbwHSYKYgOeYT6uLk4vheORs+lcwlJTMEPgrhmgZDNRH6AiepToqmhPuPgeCC2VgCw79lD08eSzvArhgGa84Xo4ni8utm8caxFwgGCk+tBGHjw3XIj9m8ZB5fWAtwhh5/q6uk0U7Atj4AmuJP+OyyLOZhAEIQNJzBrEywVD4viyP7PlRnHpw3bFoGFdqLZR/HKwgEaNk/hIsOMQj6H0bUjCPyoOEaYQUrDyhQQ+lWEQXPAEycmerbZZkiHMvBO8DC35RFaTAUvZu8TzznhA8SZQc8L4LqRBshlCFrXE0ICrYCjUwHmKnEIKPLYyY4ATiUTUI//NwaBQV+pVy0f6IfvBzF8ylDahmVn4NfKYBPvtJKM9dPJHrxAJc+iMwWbeQT8LE+/QfjIFLAkfIC4G7lSdeEHAUCE7rxqlIExRxjA3iMBvEAUEWBIPXSyHcBTJQogADJaKvUCtDoIAgwu76furjx834/ifzFwtAOlNAKvGjltlJZ0dBzp0g7aoMPQp5Tnz03sgDvUE/CLYAxY0QDpqGUR6M4pEKixNyEzsOdIIESkWLicD+0nTrYDeKpoAAIAk1XDBCoZwxhcvgy2bcXTNSMpU3YG2s4i9GvtdficyuEvMs83PVOwYyNovbCjPniq4fRJQ8I7a4LmwXF9X7lSQxgaEBF68qqBACoCyjXG/uO+OBZBBLt3Tkwcr0dDr0gGsDgcUoo0C/PyZSVS1KydI1LwKrMYP/AkKnPH4/i/dUOHNDTbNlMwjfyhfaag1EO5ehavUxFpJ8K3hYgRDWfnyzAcbTxd7FJxBCGwFHBsOsSxKcNRUyg9gGhvpZM+LfxUMQGAVsvjpKmUSj2tc4BBCLwqJg88BVKqMeatvcmTO88URDL9G+P+nYY8vVi7L4uEfi1IIDA3X4GwQNuEYkHBxAygNWHP4QAVl6mnoMFsdrxcP/7LzgBbAXokIukyAaCVkq5CHkEYwhgTT9WKiUk6HgDJzeEMaN/YSaTTNC9u6wJu2ySyba+hDuf4hRmE4xExYRhGDADAsYBCjhCEsRkxgl0HfQGRFhbPkHqgFQ09MxmAELV/U8Lb5YeBkAARphx0dFVfqReFXBYmNFCKOpZudZTcDhm+F7w+vRkUd8b1+WdqAk7gBAJmDdvSmFuoQOIQcKCoYWmgK6vgBoJnD/mcsUkz8NTzx2YPbwXsrqgVvu4HnDHpYBUT3wBo03Ub+/u7Ry03R4R1wgLL0ti77yBsW0fVv0QtOLxAUtIOtHbwNsuwJI3fo/WadEQgHfcNQCpnsBjjtY6MAQST03NQSsOxCAePhzg8AdgaODQZYnzOiGMpGJZvAQgf6VwbISfaKaSTQHwGgM0DA12BMptFYQuDNyrQBhCGidQQgF4AXURQAMH3o8LPRllE8vHf/A/Sy/br2ZYFFQ/BNpxITEXZQSGAROQZCHYxybME2qWYnlAhPb17amoh/RuebgxAAGTNit4LLFEfVoq2K1Kr6kOajWGExiAMDQw3hzvX9+Jr/2b0s78w/f//d+kFL6V/0+caG12mzhNR47C0gtYKilTcGQQI8yEG7jVK/uj5w7OP4wRWCNEJlHw5a6hvIxM/qLXu8jwfNdcTAOw4jnQVctTd3YVSsYeKPd1ULHZTsdiDrGO3FHIgMc6tnvJZdAuZDptMpQdPN4iT2qEsKZ7SZi46PErrHkctu5wluoMUEbSlwIZhTFQgslCpoVyuoVx1Ua7UuOp64nqBhKEhIijHtsi2LBg2C0rUJc8em951ojAC6wRKPzPxnZbWXa4feMNDy52LLjiHNpy1Rq8eGcbAsj709nQhm8sgY9uIojtqwevRoUpn8feSDaCpsS4NG915969OIWCnxE8rEsgdHUdmboseWs5xFCUYY+AHITzPV+WKi9n5Miam5nDk+DT2HjguM/Nl37GtbmPMnQD+zxOF2dCJUv2jpVKvzuOZIDADfaVefPnzH6eRFYMI493CwsAgNNHgpGjnrqa3jY6E7eTRI9Go0RkGXnRDKHSq7u0UCrZ7/ZzMJv5MnCAdLbTWIFLDJETV4wRgcnoef/rX35NyzYNWNME1bNg7MzN3IkzBieAqDQAqLzcYo5bPl2t8xfbX0MqRNZiY8TC3EKJSZXiBwBiCSNMeKopy5ip5xNW09deaIh+hXmQZXUONPYSVIuj4XtH+wvF5IlD9/fh1+nNUv3fCRnc6FNXnG6cOAIqiDSJVfFDyiJLYDceUhRAywQsFVU9QrjJmyyF6e4vYeNYaqrkBi6jlKi83JH/bU10DKCLwYG/PPZdf0PP6X72pzwwMrtI9pRUwKABWN0QXAMpCVDZ6JA1AQ6Bbd4xJwbH1zp9FdwxrGQiR/Cxa5v112hn8Z0q2tDeENub8tBWWphtF6lVHMYjFBiIhwGE0D4J9QDyAPZCpQcOFW53D/MKs+fbDgf7pgeCeI1OzV4u89BGBdQKcP770rP6Nzx0LXnvOaFa2nZPVR8b3IJx8BoCKhoOShsAGyIEoB6AMhDIQlYmeq2z0XnyA7PixziQ6vpeO7geV2FaWEo+C5iYtOq4ZincvhUBIN9PISGw4nW4t40TNP5vW52xAEiIq9gtBbCAcABxASRATOCa01IldPx9En5UAkLhYsL7JllJYNWLrnQeUPPE8XnfRWf0bH3lmatdLHRa+pAywHVA7AB5f4NuK3bb99X86Fm4+Z6t16UVrUV0YB5kyYMpAWAPYgxgXElYgYmKpaB3nXleYgIJI/bmGkIKIajIUKNIiohLvRdc3P1fflIoSQyDq1QgMapyLN3puafOuE7y+BaxpOd/yOt4hrO50pvsVIieXIFDR94MCw4IgCyYbRjkw7EA7BfxwzxzueWyP6crZ9uxCeBuA367/xqciA9AOwGzGZsfD0VuZDSw7q5aPXYOwZxiScQEJwaEbS4gHcC06TA0wLmBcENcgoRu/7wGxNNUlKVKhYZzw8WPGSdXuJTd8TiR80Kj2QSLaSMXsiddUZxgISJJb3BNQfx0zoUiskVT8XGkILIhoMGmIWGCywbDAYoNhQ2DBoH7OAkOBRYE52j/B6ZkH6f0q2g9J3bp58+aP79i5M3gpnUHrJVb/pjZ45A2OZY3Ozi7w226+Vl147hpMzS5g5dj5CIMAtcocfLeKwK+CwwAmjNRnlHM3rVIX20rh6IBE6lU4jJkheT6MNImE0e6esXwJGyRn/kX3rCeAWmP4ZCzPEmkNFopn+1IkdqLADY0UPSZfszS1VeQfqIRPgFSOgZu+QYORg3hWFLB2RS/OPWuVeuiJPVzIZ0ZrU0feAOAfY2fQnFIMUB9vrhRugIixHdscOTrufPMf7sHo2lXI9KxA/8AK9A0MAZYdOVtBgDDw4fsewsBFGPgIAx9swmifoHij6WZISE3flQhEKjqUBqnoUSkNpWyQUtCWjcCrYd+TO2DCqDYv2SjSOhiqNVTjuH+Q0wWnjeRQeqBUPZTlVH+AaatLJAgUAZoIpBD3N0ZNLmHIcD0f8wtV7N57FLPzFVhahYBYSuF6AP/4Uo6Sf8kYYHldJTHdI0rek8s6+oGHn+AfPfAT6e3pQn+ph1auGKSVK1fQyMhKDA0NY2D5IPr6+9FbLKHQ1YVsLo+uni5YlgWl68RUbYmdZFk2M8eMEsaPBmx8mMBH4Bm41QUQ16AkbGAFFBO3TfQTh5K6yxgjfhRrC9WKKUQpG2qYgTTWYBK7nJm4VzAIDDw/QM31Ua25KFdczJWrmJ2vYHauIjPzFVmo1KTq+tBKUca2HAggRPcmMqmnZBhIAGRsuPQeAT5iKbVeKUIYGgShQRAECI0RERZFJJYVbRCRzTiUz+fQ1ZWPHgsFdBVylM/nkM9lkctlkcnYcGwbGceG49hwbAu2pWFZKo756zF8HKPHsT4g0Npu9ggm6v3qjFXXMtxo9GgieHXCNQCsMELxjDEIjUEQGARBCD8I4Putj54XwPV9uF6AmuuL6/nROS8Q1w8QBKFEdQ8MESGASCmiKD+goRXF9QXyHAGf3nN05s9eajDoROAAGoDp7kZ/KdO9jZS+XCtsJUXrFNGwIpVPQr4c7xRmmGHYgE0i/x4RQkCQBhDTTKaI1pq0VjHgE4M+pGLAp/G6/ucambn67hyqvosINzehjACaZhURswin6wK4GeNHiSwRESFpyS0AAom+aQPpowaIpZRKAE5Nx5OZawIcZ5E9zHiUjblvLli4b34e07HGDk9lIIgA2EA08RpA3WPNA+jr6soOZRRGHG2NKEUrSalBRTKgSJWIqEcRCiDkFcgBkU1ELYnBFrZvgXc7J4VaE0Ktn22mjKgtW9dII1Mym9e8jhJvEKhlEFT6z8QOIItIAMAHUGWRigjmhXnagCbAcjxgPsIhH/HZHK4F3lHfxySaGynY8WMt/k1PaRNgAXDiL53NAo4bnVPJyqD4OhvRfPwsgILWyClRWdvWea2oQIS8JsqBKK+1yoIkq0FZEGUUURagjCJkiMgCxAJgEcgCwSIiTSKWEGKQt7lpBcUTuaX+Oo6rRRrxdaPNhAQsRKGIGAhCgYQChCIUEiRkgQeIxyIeRFwDciHiGmEXRqpGpCaCqmGpBIGpMLFnDGoxcd34CGLJ5kbIAkgWCN2IaerX+PF1p7QJqGuBTodTZw4rerTCJiPoxFG/DyVCTJUgYv2oX686PKrUa0rdJ5kL4YTQJvZ6B8fhFicO0+ExfU3yPkgQFYnrDYDAiggahhFx60SuP+90yKlsAtK4gNWBCaxFHju930Jg1c4AxK3EpQ7Pk8y02G4lacdKUkSTBFFbnqt2gsfjqtoYJExIepKg4SKP6WtOSFXQyepDqxOyE9GtF3HUP5uWcEJnBqAORKcX+T9Lh8dOB3d4TGqGMEH4n3V0YgaDkzAm5qQ2IqZ8ANWBwGmi6xd4rjuoeP0itMBi/3snDbCY9JsOJsKkpH2x58kjeS5pPk4qMU6VlZRknbLxugPhX8juvxiNkPz/F1P/i0n8Yv5AmhFMykcwqfu87OtUYoAX812pg4T/vKbghRjg36r60xpCTrYkL62ltbSW1tJaWktraS2tpfWi1/8G6cHSOYaLH54AAAAASUVORK5CYII=",
	wP = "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",
	bK = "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",
	bQ = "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",
	bR = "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",
	bB = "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",
	bN = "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",
	bP = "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",
}

local pieceAssetCache = {}
do
	local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local b64lookup = {}
	for i = 1, #b64chars do
		b64lookup[string.byte(b64chars, i)] = i - 1
	end

	function FN.b64Decode(data)
		local out = {}
		local len = #data
		local idx = 1
		while idx <= len do
			local b1 = string.byte(data, idx)
			local b2 = string.byte(data, idx + 1)
			local b3 = string.byte(data, idx + 2)
			local b4 = string.byte(data, idx + 3)
			local v1 = b64lookup[b1] or 0
			local v2 = b64lookup[b2] or 0
			local v3 = (b3 and b3 ~= 61) and (b64lookup[b3] or 0) or 0
			local v4 = (b4 and b4 ~= 61) and (b64lookup[b4] or 0) or 0
			local n = bit32.lshift(v1, 18) + bit32.lshift(v2, 12) + bit32.lshift(v3, 6) + v4
			table.insert(out, string.char(bit32.band(bit32.rshift(n, 16), 255)))
			if b3 and b3 ~= 61 then
				table.insert(out, string.char(bit32.band(bit32.rshift(n, 8), 255)))
			end
			if b4 and b4 ~= 61 then
				table.insert(out, string.char(bit32.band(n, 255)))
			end
			idx += 4
		end
		return table.concat(out)
	end

	function FN.getPieceAsset(pieceCode)
		if pieceAssetCache[pieceCode] ~= nil then return pieceAssetCache[pieceCode] end
		local getAsset = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
		if not getAsset or type(writefile) ~= "function" then
			pieceAssetCache[pieceCode] = false
			return false
		end
		local b64 = PIECE_IMG_B64[pieceCode]
		if not b64 then
			pieceAssetCache[pieceCode] = false
			return false
		end
		local fileName = "CoVuaPro_Piece_v11_" .. pieceCode .. ".png"
		local okWrite = pcall(function()
			if type(isfile) ~= "function" or not isfile(fileName) then
				writefile(fileName, FN.b64Decode(b64))
			end
		end)
		if not okWrite then
			pieceAssetCache[pieceCode] = false
			return false
		end
		local okAsset, assetId = pcall(getAsset, fileName)
		if okAsset and type(assetId) == "string" and #assetId > 0 then
			pieceAssetCache[pieceCode] = assetId
			return assetId
		end
		pieceAssetCache[pieceCode] = false
		return false
	end
end

function FN.buildPieceVisual(parent, pieceCode, size, zBase)
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(size, size)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = zBase
	root.Parent = parent

	-- Uu tien hien thi sprite PNG 3D Staunton sac net qua getcustomasset
	local assetId = FN.getPieceAsset(pieceCode)
	if assetId then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.BackgroundTransparency = 1
		img.Image = assetId
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = zBase + 2
		img.Parent = root
		return root
	end

	-- Du phong do hoa vector 2D/3D (khi moi truong khong ho tro getcustomasset)
	local side = string.sub(pieceCode, 1, 1)
	local kind = string.sub(pieceCode, 2, 2)
	local isW = (side == "w")

	local colTop  = isW and Color3.fromRGB(254, 250, 240) or Color3.fromRGB(76, 92, 124)
	local colBot  = isW and Color3.fromRGB(198, 178, 146) or Color3.fromRGB(18, 22, 34)
	local colRim  = isW and Color3.fromRGB(52, 36, 22)    or Color3.fromRGB(10, 14, 24)
	local colAcc  = isW and Color3.fromRGB(242, 194, 62)  or Color3.fromRGB(96, 198, 246)
	local colSpec = isW and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(196, 224, 255)

	local shad = Instance.new("Frame")
	shad.Size = UDim2.fromScale(0.84, 0.24)
	shad.Position = UDim2.fromScale(0.52, 0.87)
	shad.AnchorPoint = Vector2.new(0.5, 0.5)
	shad.BackgroundColor3 = Color3.fromRGB(4, 6, 12)
	shad.BackgroundTransparency = 0.44
	shad.BorderSizePixel = 0
	shad.ZIndex = zBase
	shad.Parent = root
	addCorner(shad, 99)

	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(0.76, 0.20)
	base.Position = UDim2.fromScale(0.5, 0.80)
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.BackgroundColor3 = colTop
	base.BorderSizePixel = 0
	base.ZIndex = zBase + 1
	base.Parent = root
	addCorner(base, 6)
	addStroke(base, colRim, 1.8)
	addGradient(base, colTop, colBot, 90)

	local baseTrim = Instance.new("Frame")
	baseTrim.Size = UDim2.fromScale(0.86, 0.26)
	baseTrim.Position = UDim2.fromScale(0.5, 0.54)
	baseTrim.AnchorPoint = Vector2.new(0.5, 0.5)
	baseTrim.BackgroundColor3 = colAcc
	baseTrim.BorderSizePixel = 0
	baseTrim.ZIndex = zBase + 2
	baseTrim.Parent = base
	addCorner(baseTrim, 99)

	local function part(wS, hS, xS, yS, rad, rot, useAcc, zOff)
		local p = Instance.new("Frame")
		p.Size = UDim2.fromScale(wS, hS)
		p.Position = UDim2.fromScale(xS, yS)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Rotation = rot or 0
		p.BackgroundColor3 = useAcc and colAcc or colTop
		p.BorderSizePixel = 0
		p.ZIndex = zBase + (zOff or 2)
		p.Parent = root
		addCorner(p, rad or 4)
		addStroke(p, colRim, 1.6)
		if not useAcc then
			addGradient(p, colTop, colBot, 35)
			local hi = Instance.new("Frame")
			hi.Size = UDim2.fromScale(0.24, 0.62)
			hi.Position = UDim2.fromScale(0.24, 0.45)
			hi.AnchorPoint = Vector2.new(0.5, 0.5)
			hi.BackgroundColor3 = colSpec
			hi.BackgroundTransparency = isW and 0.45 or 0.62
			hi.BorderSizePixel = 0
			hi.ZIndex = p.ZIndex + 1
			hi.Parent = p
			addCorner(hi, 99)
		end
		return p
	end

	if kind == "P" then
		part(0.38, 0.34, 0.5, 0.60, 6)
		part(0.46, 0.11, 0.5, 0.45, 99, 0, true, 3)
		part(0.38, 0.36, 0.5, 0.30, 99, 0, false, 3)
	elseif kind == "R" then
		part(0.50, 0.44, 0.5, 0.55, 4)
		part(0.58, 0.10, 0.5, 0.36, 99, 0, true, 3)
		part(0.62, 0.16, 0.5, 0.27, 3, 0, false, 2)
		part(0.16, 0.18, 0.25, 0.17, 2, 0, false, 3)
		part(0.18, 0.18, 0.50, 0.17, 2, 0, false, 3)
		part(0.16, 0.18, 0.75, 0.17, 2, 0, false, 3)
	elseif kind == "N" then
		part(0.20, 0.52, 0.66, 0.50, 8, -10, true, 2)
		part(0.46, 0.40, 0.48, 0.58, 7, 0, false, 3)
		part(0.46, 0.30, 0.52, 0.32, 8, -16, false, 3)
		part(0.34, 0.18, 0.30, 0.36, 6, -24, false, 3)
		part(0.14, 0.18, 0.48, 0.15, 3, -12, false, 3)
		local eye = Instance.new("Frame")
		eye.Size = UDim2.fromScale(0.09, 0.09)
		eye.Position = UDim2.fromScale(0.39, 0.30)
		eye.AnchorPoint = Vector2.new(0.5, 0.5)
		eye.BackgroundColor3 = isW and colRim or colAcc
		eye.BorderSizePixel = 0
		eye.ZIndex = zBase + 5
		eye.Parent = root
		addCorner(eye, 99)
	elseif kind == "B" then
		part(0.42, 0.38, 0.5, 0.57, 6)
		part(0.48, 0.11, 0.5, 0.44, 99, 0, true, 3)
		part(0.36, 0.34, 0.5, 0.28, 99, 0, false, 3)
		part(0.14, 0.14, 0.5, 0.11, 99, 0, true, 4)
	elseif kind == "Q" then
		part(0.48, 0.40, 0.5, 0.57, 6)
		part(0.54, 0.11, 0.5, 0.42, 99, 0, true, 4)
		part(0.62, 0.22, 0.5, 0.30, 5, 0, false, 3)
		part(0.14, 0.14, 0.20, 0.17, 99, 0, true, 4)
		part(0.15, 0.15, 0.35, 0.14, 99, 0, true, 4)
		part(0.17, 0.17, 0.50, 0.11, 99, 0, true, 4)
		part(0.15, 0.15, 0.65, 0.14, 99, 0, true, 4)
		part(0.14, 0.14, 0.80, 0.17, 99, 0, true, 4)
	elseif kind == "K" then
		part(0.52, 0.38, 0.5, 0.58, 6)
		part(0.58, 0.11, 0.5, 0.43, 99, 0, true, 4)
		part(0.62, 0.24, 0.5, 0.32, 8, 0, false, 3)
		part(0.14, 0.26, 0.5, 0.14, 2, 0, true, 4)
		part(0.32, 0.11, 0.5, 0.13, 2, 0, true, 4)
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
	posCounts = {},
	isPuzzle = false,
	puzzleIdx = 1,
	puzzleStep = 1,
}

-- 10 The Co Chien Thuat Kinh Dien (Chieu bi trong 1-2 nuoc, da kiem chung 100%)
-- Toa do: r=1 (hang 8) .. r=8 (hang 1), c=1 (cot a) .. c=8 (cot h)
local PUZZLES = {
	{
		Title = "Chiếu bí hàng ngang cuối (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {8,1,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {7,8,"wP"}, {1,7,"bK"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=8, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Pháo đài Hậu + Tượng (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {4,7,"wQ"}, {7,2,"wB"}, {7,6,"wP"}, {7,7,"wP"}, {7,8,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=4, fc=7, tr=2, tc=7 } },
	},
	{
		Title = "Chiếu bí nghẹt bằng Mã (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {4,7,"wN"}, {7,6,"wP"}, {7,7,"wP"}, {1,8,"bK"}, {1,7,"bR"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=4, fc=7, tr=2, tc=6 } },
	},
	{
		Title = "Chiếu bí Ả Rập: Xe + Mã (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {2,3,"wR"}, {3,6,"wN"}, {1,8,"bK"}, {3,7,"bP"} },
		Steps = { { fr=2, fc=3, tr=2, tc=8 } },
	},
	{
		Title = "Song Xe khóa cổ Vua (1 nước)",
		Side = "w",
		Pieces = { {8,5,"wK"}, {2,1,"wR"}, {8,2,"wR"}, {1,8,"bK"} },
		Steps = { { fr=8, fc=2, tr=1, tc=2 } },
	},
	{
		Title = "Nụ hôn tử thần của Hậu (1 nước)",
		Side = "w",
		Pieces = { {3,6,"wK"}, {2,4,"wQ"}, {1,8,"bK"} },
		Steps = { { fr=2, fc=4, tr=2, tc=7 } },
	},
	{
		Title = "Đòn phối hợp Hậu + Mã (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {3,6,"wQ"}, {4,8,"wN"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=3, fc=6, tr=2, tc=7 } },
	},
	{
		Title = "Tượng mở đường Hậu sát cục (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {3,6,"wQ"}, {6,3,"wB"}, {7,6,"wP"}, {7,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=3, fc=6, tr=2, tc=7 } },
	},
	{
		Title = "Chiếu bí cột h mở (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {3,8,"wQ"}, {8,8,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"}, {2,7,"bP"} },
		Steps = { { fr=3, fc=8, tr=1, tc=8 } },
	},
	{
		Title = "Đôi Tượng chéo kiểu Boden (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {5,6,"wB"}, {7,5,"wB"}, {1,3,"bK"}, {1,4,"bR"}, {2,1,"bP"}, {2,4,"bP"} },
		Steps = { { fr=7, fc=5, tr=3, tc=1 } },
	},
	{
		Title = "Chiếu bí Damiano: Hậu + Tốt (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {4,8,"wQ"}, {3,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"} },
		Steps = { { fr=4, fc=8, tr=2, tc=8 } },
	},
	{
		Title = "Chiếu bí Anastasia: Xe + Mã (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {2,5,"wN"}, {4,1,"wR"}, {2,8,"bK"}, {2,7,"bP"} },
		Steps = { { fr=4, fc=1, tr=4, tc=8 } },
	},
	{
		Title = "Chiếu bí Opera: Xe + Tượng (1 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {8,4,"wR"}, {4,7,"wB"}, {1,5,"bK"}, {2,6,"bP"} },
		Steps = { { fr=8, fc=4, tr=1, tc=4 } },
	},
	{
		Title = "Hy sinh Hậu phá hàng cuối (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {5,4,"wQ"}, {8,4,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {7,8,"wP"}, {1,7,"bK"}, {1,3,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=5, fc=4, tr=1, tc=4, reply = { fr=1, fc=3, tr=1, tc=4 } }, { fr=8, fc=4, tr=1, tc=4 } },
	},
	{
		Title = "Hy sinh Xe dẫn dụ Vua (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {3,8,"wQ"}, {8,5,"wR"}, {7,2,"wB"}, {7,6,"wP"}, {7,7,"wP"}, {1,8,"bK"}, {1,7,"bR"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=8, fc=5, tr=1, tc=5, reply = { fr=1, fc=7, tr=1, tc=5 } }, { fr=3, fc=8, tr=2, tc=7 } },
	},
	{
		Title = "Song Xe chồng cột đánh hàng 8 (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {7,5,"wR"}, {8,5,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {7,8,"wP"}, {1,7,"bK"}, {1,3,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=7, fc=5, tr=1, tc=5, reply = { fr=1, fc=3, tr=1, tc=5 } }, { fr=8, fc=5, tr=1, tc=5 } },
	},
	{
		Title = "Thí Xe phá thành mở đường Hậu (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {3,8,"wQ"}, {1,5,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,5,"bP"}, {2,6,"bP"}, {2,7,"bP"} },
		Steps = { { fr=1, fc=5, tr=1, tc=6, reply = { fr=1, fc=7, tr=1, tc=6 } }, { fr=3, fc=8, tr=1, tc=8 } },
	},
	{
		Title = "Thí Hậu dọn ổ cho Xe (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {1,2,"wQ"}, {8,4,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,5,"bP"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=1, fc=2, tr=1, tc=6, reply = { fr=1, fc=7, tr=1, tc=6 } }, { fr=8, fc=4, tr=1, tc=4 } },
	},
	{
		Title = "Song Xe ép góc tử thần (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {7,1,"wR"}, {8,1,"wR"}, {7,6,"wP"}, {7,7,"wP"}, {1,7,"bK"}, {1,6,"bR"}, {2,6,"bP"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=7, fc=1, tr=1, tc=1, reply = { fr=1, fc=6, tr=1, tc=1 } }, { fr=8, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Kinh điển Anastasia: Thí Hậu (2 nước)",
		Side = "w",
		Pieces = { {8,7,"wK"}, {4,8,"wQ"}, {2,5,"wN"}, {5,1,"wR"}, {1,8,"bK"}, {2,7,"bP"}, {2,8,"bP"} },
		Steps = { { fr=4, fc=8, tr=2, tc=8, reply = { fr=1, fc=8, tr=2, tc=8 } }, { fr=5, fc=1, tr=5, tc=8 } },
	},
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
-- AI CHUYEN NGHIEP v1.3: NEGAMAX ALPHA-BETA + QUIESCENCE + TRANSPOSITION TABLE + KHAI CUOC
-- ============================================================
local PST_KING_END = {
	{-50,-40,-30,-20,-20,-30,-40,-50},
	{-30,-20,-10,  0,  0,-10,-20,-30},
	{-30,-10, 20, 30, 30, 20,-10,-30},
	{-30,-10, 30, 40, 40, 30,-10,-30},
	{-30,-10, 30, 40, 40, 30,-10,-30},
	{-30,-10, 20, 30, 30, 20,-10,-30},
	{-30,-30,  0,  0,  0,  0,-30,-30},
	{-50,-30,-30,-30,-30,-30,-30,-50},
}

-- Sach khai cuoc chuan Dai Kien Tuong (theo chuoi lich su ky hieu dai so)
local OPENING_BOOK = {
	[""] = { {7,5,5,5}, {7,4,5,4}, {8,7,6,6}, {7,3,5,3} },
	["e4"] = { {2,3,4,3}, {2,5,4,5}, {2,5,3,5}, {2,3,3,3} },
	["d4"] = { {1,7,3,6}, {2,4,4,4}, {2,5,3,5} },
	["Nf3"] = { {2,4,4,4}, {1,7,3,6}, {2,3,4,3} },
	["c4"] = { {2,5,4,5}, {1,7,3,6}, {2,3,4,3} },
	["e4 e5"] = { {8,7,6,6}, {8,6,5,3}, {7,4,5,4} },
	["e4 e5 Nf3"] = { {1,2,3,3}, {1,7,3,6} },
	["e4 e5 Nf3 Nc6"] = { {8,6,4,2}, {8,6,5,3}, {7,4,5,4} },
	["e4 e5 Nf3 Nc6 Bb5"] = { {2,1,3,1}, {1,7,3,6} },
	["e4 e5 Nf3 Nc6 Bc4"] = { {1,6,4,3}, {1,7,3,6} },
	["e4 c5"] = { {8,7,6,6}, {8,2,6,3}, {7,3,6,3} },
	["e4 c5 Nf3"] = { {2,4,3,4}, {1,2,3,3}, {2,5,3,5} },
	["e4 e6"] = { {7,4,5,4} },
	["e4 e6 d4"] = { {2,4,4,4} },
	["e4 c6"] = { {7,4,5,4} },
	["e4 c6 d4"] = { {2,4,4,4} },
	["d4 d5"] = { {7,3,5,3}, {8,7,6,6}, {8,3,5,6} },
	["d4 d5 c4"] = { {2,5,3,5}, {2,3,3,3} },
	["d4 Nf6"] = { {7,3,5,3}, {8,7,6,6}, {8,3,5,6} },
	["d4 Nf6 c4"] = { {2,5,3,5}, {2,7,3,7} },
}

local aiSearch = {
	nodes = 0,
	deadline = 0,
	aborted = false,
	tt = {},
	ttCount = 0,
	killers = {},
}

function FN.boardKey(b, side, castling)
	local t = { side, castling.wK and "1" or "0", castling.wQ and "1" or "0", castling.bK and "1" or "0", castling.bQ and "1" or "0" }
	local idx = 6
	for r = 1, 8 do
		for c = 1, 8 do
			t[idx] = b[r][c] or "."
			idx += 1
		end
	end
	return table.concat(t)
end

function FN.moveKey(mv)
	return mv.fr * 1000 + mv.fc * 100 + mv.tr * 10 + mv.tc
end

function FN.evaluateBoard(b)
	local score = 0
	local nonPawnMat = 0
	local wBishops, bBishops = 0, 0
	local wPawnFiles = { 0, 0, 0, 0, 0, 0, 0, 0 }
	local bPawnFiles = { 0, 0, 0, 0, 0, 0, 0, 0 }
	local wPawns, bPawns = {}, {}
	local wKingR, wKingC, bKingR, bKingC = 8, 5, 1, 5

	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p then
				local side = string.sub(p, 1, 1)
				local kind = string.sub(p, 2, 2)
				local val = PIECE_VAL[kind] or 0
				if kind ~= "P" and kind ~= "K" then nonPawnMat += val end
				if kind == "B" then
					if side == "w" then wBishops += 1 else bBishops += 1 end
				elseif kind == "P" then
					if side == "w" then
						wPawnFiles[c] += 1
						table.insert(wPawns, { r, c })
					else
						bPawnFiles[c] += 1
						table.insert(bPawns, { r, c })
					end
				elseif kind == "K" then
					if side == "w" then wKingR, wKingC = r, c else bKingR, bKingC = r, c end
				end
				if kind ~= "K" then
					local pstR = (side == "w") and r or (9 - r)
					local pv = val + (PST[kind] and PST[kind][pstR][c] or 0)
					if side == "w" then score += pv else score -= pv end
				end
			end
		end
	end

	-- Vua: trung cuoc an toan (che chan tot) vs tan cuoc tien trung tam
	local isEndgame = (nonPawnMat <= 2600)
	local kTbl = isEndgame and PST_KING_END or PST.K
	score += kTbl[wKingR][wKingC]
	score -= kTbl[9 - bKingR][bKingC]

	-- Cap Tuong (+35)
	if wBishops >= 2 then score += 35 end
	if bBishops >= 2 then score -= 35 end

	-- Cau truc Tot: tot chong, tot co lap, tot thong
	local passedBonus = { 0, 110, 72, 46, 26, 14, 6, 0 }
	for _, wp in ipairs(wPawns) do
		local r, c = wp[1], wp[2]
		if wPawnFiles[c] > 1 then score -= 14 end
		local leftOk = (c > 1 and wPawnFiles[c - 1] > 0)
		local rightOk = (c < 8 and wPawnFiles[c + 1] > 0)
		if not leftOk and not rightOk then score -= 12 end
		local blocked = false
		for _, bp in ipairs(bPawns) do
			if bp[1] < r and math.abs(bp[2] - c) <= 1 then blocked = true; break end
		end
		if not blocked then score += passedBonus[r] end
	end
	for _, bp in ipairs(bPawns) do
		local r, c = bp[1], bp[2]
		if bPawnFiles[c] > 1 then score += 14 end
		local leftOk = (c > 1 and bPawnFiles[c - 1] > 0)
		local rightOk = (c < 8 and bPawnFiles[c + 1] > 0)
		if not leftOk and not rightOk then score += 12 end
		local blocked = false
		for _, wp in ipairs(wPawns) do
			if wp[1] > r and math.abs(wp[2] - c) <= 1 then blocked = true; break end
		end
		if not blocked then score -= passedBonus[9 - r] end
	end

	-- Xe tren cot mo / nua mo & hang 7; la chan tot bao ve Vua
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p then
				local side = string.sub(p, 1, 1)
				local kind = string.sub(p, 2, 2)
				if kind == "R" then
					if side == "w" then
						if wPawnFiles[c] == 0 then score += (bPawnFiles[c] == 0) and 24 or 12 end
						if r == 2 then score += 26 end
					else
						if bPawnFiles[c] == 0 then score -= (wPawnFiles[c] == 0) and 24 or 12 end
						if r == 7 then score -= 26 end
					end
				end
			end
		end
	end

	if not isEndgame then
		-- La chan tot truoc Vua da nhap thanh
		if wKingR == 8 and (wKingC >= 6 or wKingC <= 3) then
			for dc = -1, 1 do
				local sc = wKingC + dc
				if sc >= 1 and sc <= 8 then
					if b[7][sc] == "wP" then score += 14 elseif b[6][sc] == "wP" then score += 7 end
				end
			end
		end
		if bKingR == 1 and (bKingC >= 6 or bKingC <= 3) then
			for dc = -1, 1 do
				local sc = bKingC + dc
				if sc >= 1 and sc <= 8 then
					if b[2][sc] == "bP" then score -= 14 elseif b[3][sc] == "bP" then score -= 7 end
				end
			end
		end
	end

	return score
end

function FN.scoreMove(b, mv, pvKey, killerKey)
	local mk = FN.moveKey(mv)
	if pvKey and mk == pvKey then return 100000 end
	local s = 0
	local target = b[mv.tr][mv.tc]
	local attacker = b[mv.fr][mv.fc]
	if target then
		local tv = PIECE_VAL[string.sub(target, 2, 2)] or 100
		local av = attacker and (PIECE_VAL[string.sub(attacker, 2, 2)] or 100) or 100
		-- MVV-LVA: uu tien lay quan nho an quan lon
		s += 10000 + tv * 10 - av
	elseif mv.isEp then
		s += 10900
	end
	if mv.promo then s += 9500 end
	if mv.castle then s += 650 end
	if killerKey and mk == killerKey then s += 5000 end
	if (mv.tr == 4 or mv.tr == 5) and (mv.tc == 4 or mv.tc == 5) then s += 45 end
	return s
end

function FN.orderMoves(b, moves, pvKey, killerKey)
	local scores = {}
	for i, mv in ipairs(moves) do
		scores[mv] = FN.scoreMove(b, mv, pvKey, killerKey)
	end
	table.sort(moves, function(a, cMv)
		return (scores[a] or 0) > (scores[cMv] or 0)
	end)
end

-- Quiescence Search: tinh tiep cac nuoc an quan & phong cap de tranh mat quan oan (Horizon Effect)
function FN.quiesce(b, castling, ep, side, alpha, beta, qDepth)
	aiSearch.nodes += 1
	if aiSearch.nodes % 350 == 0 then
		if os.clock() >= aiSearch.deadline then
			aiSearch.aborted = true
			return alpha
		end
		task.wait()
	end

	local rawEval = FN.evaluateBoard(b)
	local standPat = (side == "w") and rawEval or -rawEval
	if standPat >= beta then return beta end
	if standPat > alpha then alpha = standPat end
	if qDepth <= 0 then return alpha end

	local allMoves = FN.genAllLegalMoves(b, castling, ep, side)
	local tactical = {}
	for _, mv in ipairs(allMoves) do
		if b[mv.tr][mv.tc] or mv.isEp or mv.promo then
			table.insert(tactical, mv)
		end
	end
	if #tactical == 0 then return alpha end

	FN.orderMoves(b, tactical, nil, nil)
	local nextSide = opp(side)
	for _, mv in ipairs(tactical) do
		local target = b[mv.tr][mv.tc]
		local gain = target and (PIECE_VAL[string.sub(target, 2, 2)] or 100) or 100
		if mv.promo then gain += 800 end
		-- Delta pruning: bo qua nuoc an khong du keo diem len alpha
		if standPat + gain + 180 >= alpha then
			local nb, nc, nep = FN.applyMoveOnCopy(b, castling, ep, mv)
			local score = -FN.quiesce(nb, nc, nep, nextSide, -beta, -alpha, qDepth - 1)
			if aiSearch.aborted then return alpha end
			if score >= beta then return beta end
			if score > alpha then alpha = score end
		end
	end
	return alpha
end

function FN.negamax(b, castling, ep, side, depth, alpha, beta, qDepth, ply)
	aiSearch.nodes += 1
	if aiSearch.nodes % 350 == 0 then
		if os.clock() >= aiSearch.deadline then
			aiSearch.aborted = true
			return 0, nil
		end
		task.wait()
	end

	local origAlpha = alpha
	local bKey = FN.boardKey(b, side, castling)
	local ttEntry = aiSearch.tt[bKey]
	local pvKey = nil
	if ttEntry then
		pvKey = ttEntry.bestKey
		if ttEntry.depth >= depth and ply > 0 then
			if ttEntry.flag == "EXACT" then return ttEntry.score, nil
			elseif ttEntry.flag == "LOWER" then
				if ttEntry.score > alpha then alpha = ttEntry.score end
			elseif ttEntry.flag == "UPPER" then
				if ttEntry.score < beta then beta = ttEntry.score end
			end
			if alpha >= beta then return ttEntry.score, nil end
		end
	end

	local moves = FN.genAllLegalMoves(b, castling, ep, side)
	if #moves == 0 then
		if FN.isInCheck(b, side) then
			return -100000 + ply, nil
		end
		return 0, nil
	end

	if depth <= 0 then
		if qDepth > 0 then
			return FN.quiesce(b, castling, ep, side, alpha, beta, qDepth), nil
		end
		local ev = FN.evaluateBoard(b)
		return (side == "w") and ev or -ev, nil
	end

	FN.orderMoves(b, moves, pvKey, aiSearch.killers[ply])
	local bestMove = moves[1]
	local bestVal = -999999
	local nextSide = opp(side)

	for _, mv in ipairs(moves) do
		local nb, nc, nep = FN.applyMoveOnCopy(b, castling, ep, mv)
		local score = -FN.negamax(nb, nc, nep, nextSide, depth - 1, -beta, -alpha, qDepth, ply + 1)
		if aiSearch.aborted then return bestVal, bestMove end
		if score > bestVal then
			bestVal = score
			bestMove = mv
		end
		if score > alpha then alpha = score end
		if alpha >= beta then
			if not b[mv.tr][mv.tc] and not mv.isEp then
				aiSearch.killers[ply] = FN.moveKey(mv)
			end
			break
		end
	end

	-- Luu Transposition Table
	if aiSearch.ttCount > 14000 then
		aiSearch.tt = {}
		aiSearch.ttCount = 0
	end
	local flag = "EXACT"
	if bestVal <= origAlpha then flag = "UPPER"
	elseif bestVal >= beta then flag = "LOWER" end
	if not aiSearch.tt[bKey] then aiSearch.ttCount += 1 end
	aiSearch.tt[bKey] = { depth = depth, score = bestVal, flag = flag, bestKey = bestMove and FN.moveKey(bestMove) or nil }

	return bestVal, bestMove
end

function FN.chooseBestMove(b, castling, ep, side, diff, notations)
	local moves = FN.genAllLegalMoves(b, castling, ep, side)
	if #moves == 0 then return nil end
	if #moves == 1 then return moves[1] end

	-- Cap do DE & BINH THUONG: cham diem tung nuoc va co chu dich di sai vai nuoc nhu nguoi choi that
	if diff == "easy" or diff == "normal" then
		aiSearch.nodes = 0
		aiSearch.deadline = os.clock() + ((diff == "easy") and 0.25 or 0.45)
		aiSearch.aborted = false
		aiSearch.killers = {}

		local searchD = (diff == "easy") and 0 or 1 -- 0 = 1-ply, 1 = 2-ply
		local qD = (diff == "easy") and 0 or 1
		local nextSide = opp(side)
		local scored = {}
		for _, mv in ipairs(moves) do
			local nb, nc, nep = FN.applyMoveOnCopy(b, castling, ep, mv)
			local sc
			if searchD == 0 then
				local ev = FN.evaluateBoard(nb)
				sc = (side == "w") and ev or -ev
			else
				sc = -FN.negamax(nb, nc, nep, nextSide, searchD, -999999, 999999, qD, 1)
			end
			-- Them nhieu nhe de loi choi da dang
			local noise = (diff == "easy") and math.random(-55, 55) or math.random(-22, 22)
			table.insert(scored, { mv = mv, sc = sc + noise, raw = sc })
			if aiSearch.aborted then break end
		end
		table.sort(scored, function(a, b2) return a.sc > b2.sc end)

		if diff == "easy" then
			-- Muc De: 45% di nuoc sai/thieu chinh xac (top 2..7), 55% di nuoc kha (top 1..2)
			if #scored >= 3 and math.random(1, 100) <= 45 then
				local maxIdx = math.min(#scored, 7)
				return scored[math.random(2, maxIdx)].mv
			elseif #scored >= 2 and math.random(1, 100) <= 35 then
				return scored[2].mv
			end
			return scored[1].mv
		else
			-- Muc Binh Thuong: 30% di sai chien thuat nhe (top 2..4) de nguoi choi khai thac, 70% di chuan
			if #scored >= 3 and math.abs(scored[1].raw) < 90000 and math.random(1, 100) <= 30 then
				local maxIdx = math.min(#scored, 4)
				return scored[math.random(2, maxIdx)].mv
			end
			return scored[1].mv
		end
	end

	-- Muc KHO & SIEU KHO: dung sach khai cuoc + Negamax Alpha-Beta + Quiescence + Transposition Table
	if notations and #notations <= 6 then
		local histKey = table.concat(notations, " ")
		local bookList = OPENING_BOOK[histKey]
		if bookList and #bookList > 0 then
			local pick = bookList[math.random(1, #bookList)]
			for _, mv in ipairs(moves) do
				if mv.fr == pick[1] and mv.fc == pick[2] and mv.tr == pick[3] and mv.tc == pick[4] then
					return mv
				end
			end
		end
	end

	local maxDepth, qDepth, budget = 4, 4, 1.35
	if diff == "master" then
		maxDepth, qDepth, budget = 5, 6, 2.35
	elseif diff == "hell" then
		maxDepth, qDepth, budget = 6, 7, 3.20
	end

	aiSearch.nodes = 0
	aiSearch.deadline = os.clock() + budget
	aiSearch.aborted = false
	aiSearch.killers = {}

	local bestMove = moves[1]
	local secondMove = moves[2] or moves[1]
	local lastVal = 0
	for d = 1, maxDepth do
		aiSearch.aborted = false
		local val, mv = FN.negamax(b, castling, ep, side, d, -999999, 999999, qDepth, 0)
		if not aiSearch.aborted and mv then
			if mv ~= bestMove then secondMove = bestMove end
			bestMove = mv
			lastVal = val
			if math.abs(val) > 90000 then break end
		else
			break
		end
	end

	-- Ty le di sai theo cap do (Dia Nguc = 0% tuyet doi)
	if #moves >= 2 and math.abs(lastVal) < 90000 then
		if diff == "hard" then
			-- Kho: 5% den 10% di sai nhe (chon nuoc thu 2/3)
			local slipChance = math.random(5, 10)
			if math.random(1, 100) <= slipChance then
				FN.orderMoves(b, moves, FN.moveKey(bestMove), nil)
				local altIdx = (#moves >= 3 and math.random(1, 2) == 2) and 3 or 2
				return moves[altIdx]
			end
		elseif diff == "master" then
			-- Sieu Kho: 0.1% den 0.5% di sai cuc hiem (1..5 tren 1000)
			local slipPer1000 = math.random(1, 5)
			if math.random(1, 1000) <= slipPer1000 then
				FN.orderMoves(b, moves, FN.moveKey(bestMove), nil)
				return (secondMove ~= bestMove) and secondMove or moves[2]
			end
		end
	end

	return bestMove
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

-- Nut menu noi 3D huy hieu Co Vua khi thu nho (keo di chuyen duoc)
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.fromOffset(58, 58)
floatBtn.Position = UDim2.new(0, 14, 0.42, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 62)
floatBtn.BorderSizePixel = 0
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Visible = false
floatBtn.ZIndex = 100
floatBtn.Parent = screenGui
addCorner(floatBtn, 99)
do
	local medAsset = FN.getBtnIconAsset("medallion")
	if medAsset then
		floatBtn.BackgroundTransparency = 1
		local medImg = Instance.new("ImageLabel")
		medImg.Size = UDim2.fromScale(1, 1)
		medImg.BackgroundTransparency = 1
		medImg.Image = medAsset
		medImg.ScaleType = Enum.ScaleType.Fit
		medImg.ZIndex = 101
		medImg.Parent = floatBtn
	else
		addStroke(floatBtn, THEME.TextGold, 2.4)
		addGradient(floatBtn, Color3.fromRGB(54, 68, 126), Color3.fromRGB(20, 24, 52), 135)
		FN.buildPieceVisual(floatBtn, "wK", 44, 101)
	end
end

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

do
	local logoHolder = Instance.new("Frame")
	logoHolder.Size = UDim2.fromOffset(30, 30)
	logoHolder.Position = UDim2.fromOffset(8, 6)
	logoHolder.BackgroundColor3 = Color3.fromRGB(34, 40, 76)
	logoHolder.BorderSizePixel = 0
	logoHolder.ZIndex = 11
	logoHolder.Parent = topBar
	addCorner(logoHolder, 8)
	addStroke(logoHolder, THEME.TextGold, 1.3)
	FN.buildPieceVisual(logoHolder, "wK", 26, 12)
end

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.fromOffset(180, 42)
titleLbl.Position = UDim2.fromOffset(44, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "CỜ VUA"
titleLbl.TextColor3 = THEME.TextGold
titleLbl.Font = THEME.FontBold
titleLbl.TextSize = 15
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 11
titleLbl.Parent = topBar

local statusPill = Instance.new("TextLabel")
statusPill.Size = UDim2.fromOffset(296, 28)
statusPill.Position = UDim2.new(0.45, 0, 0.5, 0)
statusPill.AnchorPoint = Vector2.new(0.5, 0.5)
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

local evalToggleBtn, evalToggleLbl = makeArcadeBtn(topBar, "Ưu thế: BẬT", UDim2.fromOffset(88, 28), UDim2.new(1, -242, 0, 7), Color3.fromRGB(56, 124, 198), Color3.fromRGB(30, 68, 132), 7, { TextSize = 9, ZIndex = 12, Depth = 3 })
evalToggleBtn.Visible = false
UI.evalToggleBtn = evalToggleBtn
UI.evalToggleLbl = evalToggleLbl

local resignTopBtn = makeArcadeBtn(topBar, "Đầu hàng", UDim2.fromOffset(66, 28), UDim2.new(1, -148, 0, 7), Color3.fromRGB(186, 68, 76), Color3.fromRGB(118, 30, 38), 7, { TextSize = 9, ZIndex = 12, Depth = 3 })
resignTopBtn.Visible = false
UI.resignTopBtn = resignTopBtn

local minBtn = makeArcadeBtn(topBar, "-", UDim2.fromOffset(32, 30), UDim2.new(1, -76, 0, 6), Color3.fromRGB(74, 86, 128), Color3.fromRGB(44, 52, 82), 8, { TextSize = 16, ZIndex = 12, Depth = 3 })
local closeBtn = makeArcadeBtn(topBar, "X", UDim2.fromOffset(32, 30), UDim2.new(1, -38, 0, 6), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 8, { TextSize = 13, ZIndex = 12, Depth = 3 })

-- Toast thong bao nhe
local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.fromOffset(390, 30)
toastLbl.Position = UDim2.new(0.5, 0, 0, 52)
toastLbl.AnchorPoint = Vector2.new(0.5, 0)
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
-- TRANG SANH CHINH (BO CUC 2 COT CAN DOI: PREVIEW + CAI DAT)
-- ============================================================
local lobbyPage = Instance.new("Frame")
lobbyPage.Size = UDim2.new(1, -16, 1, -58)
lobbyPage.Position = UDim2.fromOffset(8, 52)
lobbyPage.BackgroundTransparency = 1
lobbyPage.ZIndex = 4
lobbyPage.Parent = mainFrame

-- Cot trai: Xem truoc ban co + Thong ke + Nut Bat Dau
local heroCard = Instance.new("Frame")
heroCard.Size = UDim2.fromOffset(274, 392)
heroCard.Position = UDim2.fromOffset(4, 4)
heroCard.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
heroCard.BorderSizePixel = 0
heroCard.ZIndex = 5
heroCard.Parent = lobbyPage
addCorner(heroCard, 14)
addStroke(heroCard, THEME.TextGold, 1.8)
addGradient(heroCard, Color3.fromRGB(30, 36, 72), Color3.fromRGB(15, 18, 36), 110)

do
	-- Khung xem truoc ban co mini (4x2 o + 2 quan co 3D)
	local prevWrap = Instance.new("Frame")
	prevWrap.Size = UDim2.fromOffset(250, 128)
	prevWrap.Position = UDim2.fromOffset(12, 12)
	prevWrap.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
	prevWrap.BorderSizePixel = 0
	prevWrap.ZIndex = 6
	prevWrap.Parent = heroCard
	addCorner(prevWrap, 11)
	addStroke(prevWrap, Color3.fromRGB(76, 88, 146), 1.5)

	local prevHdr = Instance.new("TextLabel")
	prevHdr.Size = UDim2.new(1, -16, 0, 18)
	prevHdr.Position = UDim2.fromOffset(8, 5)
	prevHdr.BackgroundTransparency = 1
	prevHdr.Text = "XEM TRƯỚC BÀN CỜ"
	prevHdr.TextColor3 = THEME.TextCyan
	prevHdr.Font = THEME.FontHead
	prevHdr.TextSize = 10
	prevHdr.ZIndex = 7
	prevHdr.Parent = prevWrap

	local miniBoard = Instance.new("Frame")
	miniBoard.Size = UDim2.fromOffset(216, 92)
	miniBoard.Position = UDim2.fromOffset(17, 26)
	miniBoard.BackgroundColor3 = Color3.fromRGB(48, 34, 24)
	miniBoard.BorderSizePixel = 0
	miniBoard.ZIndex = 7
	miniBoard.Parent = prevWrap
	addCorner(miniBoard, 7)
	addStroke(miniBoard, THEME.TextGold, 1.4)
	UI.miniBoard = miniBoard

	UI.miniSquares = {}
	local sqW, sqH = 52, 42
	for mr = 1, 2 do
		for mc = 1, 4 do
			local sq = Instance.new("Frame")
			sq.Size = UDim2.fromOffset(sqW, sqH)
			sq.Position = UDim2.fromOffset(4 + (mc - 1) * sqW, 4 + (mr - 1) * sqH)
			sq.BorderSizePixel = 0
			sq.ZIndex = 8
			sq.Parent = miniBoard
			table.insert(UI.miniSquares, { Frame = sq, IsLight = ((mr + mc) % 2 == 0) })
		end
	end

	-- 4 quan co trung bay tren ban co xem truoc
	local demoPieces = {
		{ Code = "bR", X = 30,  Y = 25 },
		{ Code = "bK", X = 82,  Y = 25 },
		{ Code = "bQ", X = 134, Y = 25 },
		{ Code = "bN", X = 186, Y = 25 },
		{ Code = "wN", X = 30,  Y = 67 },
		{ Code = "wQ", X = 82,  Y = 67 },
		{ Code = "wK", X = 134, Y = 67 },
		{ Code = "wR", X = 186, Y = 67 },
	}
	for _, dp in ipairs(demoPieces) do
		local slot = Instance.new("Frame")
		slot.Size = UDim2.fromOffset(40, 40)
		slot.Position = UDim2.fromOffset(dp.X, dp.Y)
		slot.AnchorPoint = Vector2.new(0.5, 0.5)
		slot.BackgroundTransparency = 1
		slot.ZIndex = 9
		slot.Parent = miniBoard
		FN.buildPieceVisual(slot, dp.Code, 38, 10)
	end

	-- 3 o thong ke Thang / Hoa / Thua
	local statDefs = {
		{ Key = "statWin",  Label = "THẮNG", Col = THEME.TextGreen },
		{ Key = "statDraw", Label = "HÒA",   Col = THEME.TextGold  },
		{ Key = "statLoss", Label = "THUA",  Col = THEME.TextRed   },
	}
	for i, sd in ipairs(statDefs) do
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(78, 58)
		box.Position = UDim2.fromOffset(12 + (i - 1) * 86, 150)
		box.BackgroundColor3 = Color3.fromRGB(15, 19, 38)
		box.BorderSizePixel = 0
		box.ZIndex = 6
		box.Parent = heroCard
		addCorner(box, 9)
		addStroke(box, Color3.fromRGB(64, 74, 122), 1.4)

		local num = Instance.new("TextLabel")
		num.Size = UDim2.new(1, 0, 0, 28)
		num.Position = UDim2.fromOffset(0, 8)
		num.BackgroundTransparency = 1
		num.Text = "0"
		num.TextColor3 = sd.Col
		num.Font = THEME.FontBold
		num.TextSize = 20
		num.ZIndex = 7
		num.Parent = box
		UI[sd.Key] = num

		local cap = Instance.new("TextLabel")
		cap.Size = UDim2.new(1, 0, 0, 16)
		cap.Position = UDim2.fromOffset(0, 36)
		cap.BackgroundTransparency = 1
		cap.Text = sd.Label
		cap.TextColor3 = THEME.TextMuted
		cap.Font = THEME.FontHead
		cap.TextSize = 10
		cap.ZIndex = 7
		cap.Parent = box
	end

	-- Tom tat cau hinh tran dau
	local sumBox = Instance.new("Frame")
	sumBox.Size = UDim2.fromOffset(250, 88)
	UI.sumBox = sumBox
	sumBox.Position = UDim2.fromOffset(12, 218)
	sumBox.BackgroundColor3 = Color3.fromRGB(15, 19, 38)
	sumBox.BorderSizePixel = 0
	sumBox.ZIndex = 6
	sumBox.Parent = heroCard
	addCorner(sumBox, 10)
	addStroke(sumBox, Color3.fromRGB(64, 74, 122), 1.4)

	local sumTtl = Instance.new("TextLabel")
	sumTtl.Size = UDim2.new(1, -16, 0, 18)
	sumTtl.Position = UDim2.fromOffset(10, 6)
	sumTtl.BackgroundTransparency = 1
	sumTtl.Text = "CẤU HÌNH ĐÃ CHỌN"
	sumTtl.TextColor3 = THEME.TextGold
	sumTtl.Font = THEME.FontHead
	sumTtl.TextSize = 10
	sumTtl.TextXAlignment = Enum.TextXAlignment.Left
	sumTtl.ZIndex = 7
	sumTtl.Parent = sumBox

	local sumTxt = Instance.new("TextLabel")
	sumTxt.Size = UDim2.new(1, -20, 0, 58)
	sumTxt.Position = UDim2.fromOffset(10, 24)
	sumTxt.BackgroundTransparency = 1
	sumTxt.Text = ""
	sumTxt.TextColor3 = Color3.fromRGB(238, 242, 250)
	sumTxt.Font = THEME.FontHead
	sumTxt.TextSize = 12
	sumTxt.LineHeight = 1.28
	sumTxt.TextWrapped = true
	sumTxt.TextXAlignment = Enum.TextXAlignment.Left
	sumTxt.TextYAlignment = Enum.TextYAlignment.Top
	sumTxt.ZIndex = 7
	sumTxt.Parent = sumBox
	UI.lobbySummary = sumTxt
end

local resumeBtn = makeArcadeBtn(
	heroCard, "CHƠI TIẾP VÁN CŨ",
	UDim2.fromOffset(250, 38), UDim2.fromOffset(12, 294),
	Color3.fromRGB(56, 154, 232), Color3.fromRGB(26, 86, 168), 11,
	{ TextSize = 12, Font = THEME.FontBold, ZIndex = 8, Depth = 4, Stroke = 1.8, Icon = "play", IconSize = 15, IconPad = 26 }
)
resumeBtn.Visible = false
UI.resumeBtn = resumeBtn

local playBtn = makeArcadeBtn(
	heroCard, "BẮT ĐẦU VÁN CỜ",
	UDim2.fromOffset(250, 58), UDim2.fromOffset(12, 320),
	Color3.fromRGB(54, 214, 98), Color3.fromRGB(20, 140, 52), 13,
	{ TextSize = 16, Font = THEME.FontBold, ZIndex = 8, Depth = 5, Stroke = 2.0, Icon = "play", IconSize = 20, IconPad = 24 }
)
UI.playBtn = playBtn

-- Cot phai: 5 hang cai dat rong rai, tach rieng phe quan va thoi gian
local lobbyCard = Instance.new("Frame")
lobbyCard.Size = UDim2.fromOffset(534, 392)
lobbyCard.Position = UDim2.fromOffset(286, 4)
lobbyCard.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
lobbyCard.BorderSizePixel = 0
lobbyCard.ZIndex = 5
lobbyCard.Parent = lobbyPage
addCorner(lobbyCard, 14)
addStroke(lobbyCard, Color3.fromRGB(88, 98, 162), 1.8)
addGradient(lobbyCard, Color3.fromRGB(28, 34, 68), Color3.fromRGB(16, 18, 38), 90)

function FN.refreshLobbyPreview()
	local th = BOARD_THEMES[saveState.ThemeIdx] or BOARD_THEMES[1]
	if UI.miniBoard then UI.miniBoard.BackgroundColor3 = th.Border end
	if UI.miniSquares then
		for _, sq in ipairs(UI.miniSquares) do
			sq.Frame.BackgroundColor3 = sq.IsLight and th.Light or th.Dark
		end
	end
	if UI.lobbySummary then
		local diffName = (saveState.Diff == "hell") and "Địa Ngục" or ((saveState.Diff == "master") and "Siêu Khó" or ((saveState.Diff == "hard") and "Khó" or ((saveState.Diff == "normal") and "Bình Thường" or "Dễ")))
		if saveState.Mode == "puzzle" then
			UI.lobbySummary.Text = string.format("Chế độ: Giải Thế Cờ\nTiến độ: %d / %d thế cờ\nBàn cờ: %s", saveState.PuzzlesSolved, #PUZZLES, th.Name)
		else
			local modeStr = (saveState.Mode == "pvp") and "2 Người Chơi" or ("Đấu Máy • " .. diffName)
			local sideStr = (saveState.Mode == "pvp") and "Trắng đi trước" or ((saveState.PlayerSide == "w") and "Quân Trắng" or "Quân Đen")
			local timeStr = (saveState.TimeLimit <= 0) and "Không hẹn giờ" or (tostring(math.floor(saveState.TimeLimit / 60)) .. " Phút")
			UI.lobbySummary.Text = string.format("Chế độ: %s\nPhe: %s • %s\nBàn cờ: %s", modeStr, sideStr, timeStr, th.Name)
		end
	end
	local hasSaved = (type(saveState.SavedMatch) == "table" and type(saveState.SavedMatch.boardStr) == "string")
	if UI.resumeBtn and UI.playBtn and UI.sumBox then
		UI.resumeBtn.Visible = hasSaved
		if hasSaved then
			UI.sumBox.Size = UDim2.fromOffset(250, 72)
			UI.resumeBtn.Position = UDim2.fromOffset(12, 296)
			UI.playBtn.Size = UDim2.fromOffset(250, 46)
			UI.playBtn.Position = UDim2.fromOffset(12, 340)
		else
			UI.sumBox.Size = UDim2.fromOffset(250, 88)
			UI.playBtn.Size = UDim2.fromOffset(250, 58)
			UI.playBtn.Position = UDim2.fromOffset(12, 320)
		end
	end
end

local function makeOptRow(yPos, labelTxt, options, getCur, onPick)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -24, 0, 66)
	row.Position = UDim2.fromOffset(12, yPos)
	row.BackgroundColor3 = Color3.fromRGB(15, 19, 40)
	row.BorderSizePixel = 0
	row.ZIndex = 6
	row.Parent = lobbyCard
	addCorner(row, 10)
	addStroke(row, Color3.fromRGB(64, 74, 124), 1.4)

	local lb = Instance.new("TextLabel")
	lb.Size = UDim2.new(1, -18, 0, 18)
	lb.Position = UDim2.fromOffset(10, 5)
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
	local gap = 8
	local availW = 490
	local bw = math.floor((availW - gap * (n - 1)) / n)
	for i, opt in ipairs(options) do
		local b = makeArcadeBtn(
			row, opt.Label,
			UDim2.fromOffset(bw, 32), UDim2.fromOffset(10 + (i - 1) * (bw + gap), 26),
			opt.C1 or Color3.fromRGB(54, 118, 198), opt.C2 or Color3.fromRGB(30, 68, 142),
			8, { TextSize = (n >= 5) and 10 or 11, ZIndex = 7, Depth = 3 }
		)
		local ring = Instance.new("Frame")
		ring.Size = UDim2.new(1, 4, 1, 4)
		ring.Position = UDim2.fromOffset(-2, -2)
		ring.BackgroundTransparency = 1
		ring.Visible = (getCur() == opt.Val)
		ring.ZIndex = 12
		ring.Parent = b
		addCorner(ring, 10)
		addStroke(ring, Color3.fromRGB(254, 214, 58), 2.5)
		btns[opt.Val] = ring
		b.MouseButton1Click:Connect(function()
			onPick(opt.Val)
			FN.saveData()
			for k, rObj in pairs(btns) do rObj.Visible = (k == opt.Val) end
			FN.refreshLobbyPreview()
		end)
	end
end

makeOptRow(12, "CHẾ ĐỘ CHƠI", {
	{ Val = "ai",     Label = "Đấu Với Máy",  C1 = Color3.fromRGB(54, 168, 224), C2 = Color3.fromRGB(26, 94, 174) },
	{ Val = "pvp",    Label = "2 Người Chơi", C1 = Color3.fromRGB(148, 76, 218), C2 = Color3.fromRGB(92, 38, 162) },
	{ Val = "puzzle", Label = "Giải Thế Cờ",  C1 = Color3.fromRGB(234, 162, 42), C2 = Color3.fromRGB(164, 96, 18) },
}, function() return saveState.Mode end, function(v) saveState.Mode = v end)

makeOptRow(86, "ĐỘ KHÓ MÁY", {
	{ Val = "easy",   Label = "Dễ",          C1 = Color3.fromRGB(58, 194, 92),  C2 = Color3.fromRGB(26, 132, 54) },
	{ Val = "normal", Label = "Bình Thường", C1 = Color3.fromRGB(54, 152, 224), C2 = Color3.fromRGB(28, 88, 168) },
	{ Val = "hard",   Label = "Khó",         C1 = Color3.fromRGB(228, 128, 42), C2 = Color3.fromRGB(164, 68, 18) },
	{ Val = "master", Label = "Siêu Khó",    C1 = Color3.fromRGB(214, 52, 72),  C2 = Color3.fromRGB(134, 20, 38) },
	{ Val = "hell",   Label = "Địa Ngục",    C1 = Color3.fromRGB(148, 26, 118), C2 = Color3.fromRGB(68, 10, 56) },
}, function() return saveState.Diff end, function(v) saveState.Diff = v end)

makeOptRow(160, "CHỌN PHE QUÂN", {
	{ Val = "w", Label = "Quân Trắng", C1 = Color3.fromRGB(196, 172, 128), C2 = Color3.fromRGB(128, 106, 72) },
	{ Val = "b", Label = "Quân Đen",     C1 = Color3.fromRGB(72, 92, 132),   C2 = Color3.fromRGB(36, 46, 76) },
}, function() return saveState.PlayerSide end, function(v) saveState.PlayerSide = v end)

makeOptRow(234, "ĐỒNG HỒ THỜI GIAN", {
	{ Val = 0,   Label = "Không hẹn giờ" },
	{ Val = 300, Label = "5 Phút" },
	{ Val = 600, Label = "10 Phút" },
	{ Val = 900, Label = "15 Phút" },
}, function() return saveState.TimeLimit end, function(v) saveState.TimeLimit = v end)

makeOptRow(308, "CHỦ ĐỀ BÀN CỜ", {
	{ Val = 1, Label = "Gỗ Cổ Điển", C1 = Color3.fromRGB(196, 142, 86),  C2 = Color3.fromRGB(128, 78, 42) },
	{ Val = 2, Label = "Giải Đấu",   C1 = Color3.fromRGB(114, 168, 86),  C2 = Color3.fromRGB(68, 112, 52) },
	{ Val = 3, Label = "Cẩm Thạch",  C1 = Color3.fromRGB(128, 152, 184), C2 = Color3.fromRGB(76, 94, 124) },
	{ Val = 4, Label = "Hoàng Gia",  C1 = Color3.fromRGB(134, 92, 186),  C2 = Color3.fromRGB(78, 48, 128) },
}, function() return saveState.ThemeIdx end, function(v) saveState.ThemeIdx = v end)

FN.refreshLobbyPreview()

-- ============================================================
-- TRANG BAN CO 8x8 + COT THONG TIN & DIEU KHIEN CAN DOI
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

-- Khung vien ban co ben trai co ranh toa do ngoai 1-8 & a-h
local boardFrame = Instance.new("Frame")
boardFrame.Size = UDim2.fromOffset(BOARD_PX + 28, BOARD_PX + 28) -- 396x396
boardFrame.Position = UDim2.fromOffset(4, 3)
boardFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
boardFrame.BorderSizePixel = 0
boardFrame.ZIndex = 5
boardFrame.Parent = gamePage
addCorner(boardFrame, 12)
addStroke(boardFrame, Color3.fromRGB(242, 202, 82), 2.2)
local boardGrad = addGradient(boardFrame, Color3.fromRGB(112, 68, 38), Color3.fromRGB(52, 28, 16), 135)
UI.boardFrame = boardFrame
UI.boardGrad = boardGrad

-- Vien vang noi ben trong khung ban co tao do sau 3D
local boardBezel = Instance.new("Frame")
boardBezel.Size = UDim2.fromOffset(BOARD_PX + 4, BOARD_PX + 4)
boardBezel.Position = UDim2.fromOffset(18, 6)
boardBezel.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
boardBezel.BorderSizePixel = 0
boardBezel.ZIndex = 6
boardBezel.Parent = boardFrame
addCorner(boardBezel, 4)
addStroke(boardBezel, Color3.fromRGB(224, 186, 78), 1.5)

local boardGrid = Instance.new("Frame")
boardGrid.Size = UDim2.fromOffset(BOARD_PX, BOARD_PX)
boardGrid.Position = UDim2.fromOffset(20, 8)
boardGrid.BackgroundTransparency = 1
boardGrid.ClipsDescendants = true
boardGrid.ZIndex = 7
boardGrid.Parent = boardFrame
addCorner(boardGrid, 3)

-- Lop hieu ung truot quan & no an quan muot ma
local animLayer = Instance.new("Frame")
animLayer.Size = UDim2.fromScale(1, 1)
animLayer.BackgroundTransparency = 1
animLayer.ZIndex = 20
animLayer.Parent = boardGrid
UI.animLayer = animLayer

-- Toa do 1-8 (mep trai) & a-h (mep duoi) khong bi quan co che khuat
UI.rankLbls = {}
UI.fileLbls = {}
for i = 1, 8 do
	local rl = Instance.new("TextLabel")
	rl.Size = UDim2.fromOffset(16, CELL)
	rl.Position = UDim2.fromOffset(2, 8 + (i - 1) * CELL)
	rl.BackgroundTransparency = 1
	rl.Text = tostring(9 - i)
	rl.TextColor3 = Color3.fromRGB(238, 224, 188)
	rl.Font = THEME.FontHead
	rl.TextSize = 10
	rl.ZIndex = 7
	rl.Parent = boardFrame
	UI.rankLbls[i] = rl

	local fl = Instance.new("TextLabel")
	fl.Size = UDim2.fromOffset(CELL, 16)
	fl.Position = UDim2.fromOffset(20 + (i - 1) * CELL, 8 + BOARD_PX + 2)
	fl.BackgroundTransparency = 1
	fl.Text = FILES[i]
	fl.TextColor3 = Color3.fromRGB(238, 224, 188)
	fl.Font = THEME.FontHead
	fl.TextSize = 10
	fl.ZIndex = 7
	fl.Parent = boardFrame
	UI.fileLbls[i] = fl
end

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

		local sqSheen = Instance.new("UIGradient")
		sqSheen.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(234, 236, 242)),
		})
		sqSheen.Rotation = 135
		sqSheen.Parent = tBtn

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(15, 15)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = Color3.fromRGB(46, 224, 114)
		dot.BackgroundTransparency = 0.16
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 12
		dot.Parent = tBtn
		addCorner(dot, 99)
		addStroke(dot, Color3.fromRGB(220, 255, 232), 1.6)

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

		UI.tiles[r][c] = { Btn = tBtn, Hl = hl, Dot = dot, CapRing = capRing, Holder = pieceHolder }
	end
end

-- Thanh danh gia uu the (Evaluation Bar: Trang vs Den)
local evalBar = Instance.new("Frame")
evalBar.Size = UDim2.fromOffset(11, BOARD_PX + 28)
evalBar.Position = UDim2.fromOffset(403, 3)
evalBar.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
evalBar.BorderSizePixel = 0
evalBar.ClipsDescendants = true
evalBar.ZIndex = 6
evalBar.Parent = gamePage
addCorner(evalBar, 5)
addStroke(evalBar, Color3.fromRGB(96, 108, 162), 1.3)
UI.evalBar = evalBar

local evalFill = Instance.new("Frame")
evalFill.Size = UDim2.fromScale(1, 0.5)
evalFill.Position = UDim2.fromScale(0, 0.5)
evalFill.BackgroundColor3 = Color3.fromRGB(244, 238, 220)
evalFill.BorderSizePixel = 0
evalFill.ZIndex = 7
evalFill.Parent = evalBar
UI.evalFill = evalFill

local evalMid = Instance.new("Frame")
evalMid.Size = UDim2.new(1, 0, 0, 2)
evalMid.Position = UDim2.fromScale(0, 0.5)
evalMid.AnchorPoint = Vector2.new(0, 0.5)
evalMid.BackgroundColor3 = THEME.TextGold
evalMid.BorderSizePixel = 0
evalMid.ZIndex = 8
evalMid.Parent = evalBar

-- Bang dieu khien ben phai (can deu chieu cao 396 voi ban co)
local sidePanel = Instance.new("Frame")
sidePanel.Size = UDim2.fromOffset(402, BOARD_PX + 28)
sidePanel.Position = UDim2.fromOffset(418, 3)
sidePanel.BackgroundColor3 = Color3.fromRGB(20, 24, 48)
sidePanel.BorderSizePixel = 0
sidePanel.ZIndex = 5
sidePanel.Parent = gamePage
addCorner(sidePanel, 12)
addStroke(sidePanel, Color3.fromRGB(78, 88, 142), 1.6)

-- The nguoi choi co anh dai dien quan Vua + Dong ho noi bat
local function makePlayerCard(yPos, nameTxt)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -16, 0, 62)
	card.Position = UDim2.fromOffset(8, yPos)
	card.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
	card.BorderSizePixel = 0
	card.ZIndex = 6
	card.Parent = sidePanel
	addCorner(card, 10)
	local st = addStroke(card, Color3.fromRGB(64, 74, 118), 1.6)

	local avBg = Instance.new("Frame")
	avBg.Size = UDim2.fromOffset(42, 42)
	avBg.Position = UDim2.fromOffset(8, 10)
	avBg.BackgroundColor3 = Color3.fromRGB(26, 32, 60)
	avBg.BorderSizePixel = 0
	avBg.ZIndex = 7
	avBg.Parent = card
	addCorner(avBg, 9)
	addStroke(avBg, Color3.fromRGB(74, 86, 134), 1.3)

	local nm = Instance.new("TextLabel")
	nm.Size = UDim2.fromOffset(230, 22)
	nm.Position = UDim2.fromOffset(58, 8)
	nm.BackgroundTransparency = 1
	nm.Text = nameTxt
	nm.TextColor3 = THEME.TextMain
	nm.Font = THEME.FontHead
	nm.TextSize = 13
	nm.TextXAlignment = Enum.TextXAlignment.Left
	nm.ZIndex = 7
	nm.Parent = card

	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.fromOffset(234, 22)
	cap.Position = UDim2.fromOffset(58, 33)
	cap.BackgroundTransparency = 1
	cap.Text = "Chưa ăn quân nào"
	cap.TextColor3 = THEME.TextMuted
	cap.Font = THEME.FontBody
	cap.TextSize = 10
	cap.TextXAlignment = Enum.TextXAlignment.Left
	cap.ZIndex = 7
	cap.Parent = card

	local clk = Instance.new("TextLabel")
	clk.Size = UDim2.fromOffset(84, 34)
	clk.Position = UDim2.new(1, -92, 0.5, -17)
	clk.BackgroundColor3 = Color3.fromRGB(26, 30, 56)
	clk.BorderSizePixel = 0
	clk.Text = "--:--"
	clk.TextColor3 = THEME.TextGold
	clk.Font = THEME.FontBold
	clk.TextSize = 14
	clk.ZIndex = 7
	clk.Parent = card
	addCorner(clk, 8)
	local clkSt = addStroke(clk, Color3.fromRGB(68, 78, 126), 1.3)

	return { Card = card, Stroke = st, Avatar = avBg, AvatarSide = "", Name = nm, Clock = clk, ClockStroke = clkSt, Cap = cap }
end

-- The doi thu o TREN, Lich su o GIUA, The cua ban o DUOI (dong bo truc tiep voi ban co!)
UI.topCard = makePlayerCard(8, "Đen • Máy")

-- Khu vuc giua chia 2 khung: Trai = LICH SU NUOC DI dang bang | Phai = QUAN DA MAT cua 2 doi
local histBox = Instance.new("Frame")
histBox.Size = UDim2.fromOffset(208, 146)
histBox.Position = UDim2.fromOffset(8, 78)
histBox.BackgroundColor3 = Color3.fromRGB(13, 16, 32)
histBox.BorderSizePixel = 0
histBox.ZIndex = 6
histBox.Parent = sidePanel
addCorner(histBox, 10)
addStroke(histBox, Color3.fromRGB(58, 68, 112), 1.4)

do
	local histTitle = Instance.new("TextLabel")
	histTitle.Size = UDim2.fromOffset(112, 20)
	histTitle.Position = UDim2.fromOffset(8, 4)
	histTitle.BackgroundTransparency = 1
	histTitle.Text = "LỊCH SỬ NƯỚC ĐI"
	histTitle.TextColor3 = THEME.TextGold
	histTitle.Font = THEME.FontHead
	histTitle.TextSize = 10
	histTitle.TextXAlignment = Enum.TextXAlignment.Left
	histTitle.ZIndex = 7
	histTitle.Parent = histBox

	local histHelpBtn = Instance.new("TextButton")
	histHelpBtn.Size = UDim2.fromOffset(18, 18)
	histHelpBtn.Position = UDim2.new(1, -86, 0, 5)
	histHelpBtn.BackgroundColor3 = Color3.fromRGB(36, 46, 86)
	histHelpBtn.BorderSizePixel = 0
	histHelpBtn.Text = "?"
	histHelpBtn.TextColor3 = THEME.TextGold
	histHelpBtn.Font = THEME.FontBold
	histHelpBtn.TextSize = 11
	histHelpBtn.AutoButtonColor = false
	histHelpBtn.ZIndex = 9
	histHelpBtn.Parent = histBox
	addCorner(histHelpBtn, 99)
	addStroke(histHelpBtn, THEME.TextGold, 1.3)

	local histCount = Instance.new("TextLabel")
	histCount.Size = UDim2.fromOffset(58, 17)
	histCount.Position = UDim2.new(1, -64, 0, 5)
	histCount.BackgroundColor3 = Color3.fromRGB(24, 30, 56)
	histCount.BorderSizePixel = 0
	histCount.Text = "0 nước"
	histCount.TextColor3 = THEME.TextCyan
	histCount.Font = THEME.FontHead
	histCount.TextSize = 9
	histCount.ZIndex = 7
	histCount.Parent = histBox
	addCorner(histCount, 5)
	UI.histCount = histCount

	-- Bang giai thich ky hieu lich su nuoc di khi bam ?
	local helpOv = Instance.new("TextButton")
	helpOv.Size = UDim2.fromScale(1, 1)
	helpOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
	helpOv.BackgroundTransparency = 0.44
	helpOv.Text = ""
	helpOv.AutoButtonColor = false
	helpOv.Active = true
	helpOv.Modal = true
	helpOv.Visible = false
	helpOv.ZIndex = 64
	helpOv.Parent = mainFrame

	local helpBox = Instance.new("Frame")
	helpBox.Size = UDim2.fromOffset(420, 272)
	helpBox.Position = UDim2.fromScale(0.5, 0.5)
	helpBox.AnchorPoint = Vector2.new(0.5, 0.5)
	helpBox.BackgroundColor3 = Color3.fromRGB(20, 24, 50)
	helpBox.BorderSizePixel = 0
	helpBox.ZIndex = 65
	helpBox.Parent = helpOv
	addCorner(helpBox, 14)
	addStroke(helpBox, THEME.TextGold, 2.2)
	addGradient(helpBox, Color3.fromRGB(28, 34, 68), Color3.fromRGB(15, 18, 38), 90)

	local helpTtl = Instance.new("TextLabel")
	helpTtl.Size = UDim2.new(1, -24, 0, 28)
	helpTtl.Position = UDim2.fromOffset(12, 10)
	helpTtl.BackgroundTransparency = 1
	helpTtl.Text = "GIẢI THÍCH KÝ HIỆU LỊCH SỬ NƯỚC ĐI"
	helpTtl.TextColor3 = THEME.TextGold
	helpTtl.Font = THEME.FontBold
	helpTtl.TextSize = 14
	helpTtl.ZIndex = 66
	helpTtl.Parent = helpBox

	local helpBody = Instance.new("Frame")
	helpBody.Size = UDim2.new(1, -28, 0, 174)
	helpBody.Position = UDim2.fromOffset(14, 42)
	helpBody.BackgroundColor3 = Color3.fromRGB(13, 17, 34)
	helpBody.BorderSizePixel = 0
	helpBody.ZIndex = 66
	helpBody.Parent = helpBox
	addCorner(helpBody, 10)
	addStroke(helpBody, Color3.fromRGB(64, 74, 124), 1.3)

	local helpRows = {
		{ K = "V / H / X / T / M", V = "Vua / Hậu / Xe / Tượng / Mã",       Col = THEME.TextGold },
		{ K = "d4, e4",            V = "Quân Tốt đi đến ô đó (không ghi chữ đầu)", Col = Color3.fromRGB(252, 246, 224) },
		{ K = "x  (vd: Mxb4)",     V = "Ăn quân đối thủ tại ô b4",          Col = THEME.TextRed },
		{ K = "+  và  #",          V = "+ là Chiếu tướng, # là Chiếu hết",  Col = THEME.TextCyan },
		{ K = "O-O / O-O-O",       V = "Nhập thành gần / Nhập thành xa",    Col = THEME.TextGreen },
		{ K = "=H, =X, =T, =M",    V = "Tốt lên hàng cuối phong cấp quân",  Col = THEME.TextPurple },
	}
	for ri, hr in ipairs(helpRows) do
		local ry = 8 + (ri - 1) * 27
		local kLbl = Instance.new("TextLabel")
		kLbl.Size = UDim2.fromOffset(122, 22)
		kLbl.Position = UDim2.fromOffset(10, ry)
		kLbl.BackgroundColor3 = Color3.fromRGB(24, 30, 56)
		kLbl.BorderSizePixel = 0
		kLbl.Text = hr.K
		kLbl.TextColor3 = hr.Col
		kLbl.Font = Enum.Font.GothamBold
		kLbl.TextSize = 10
		kLbl.ZIndex = 67
		kLbl.Parent = helpBody
		addCorner(kLbl, 5)

		local vLbl = Instance.new("TextLabel")
		vLbl.Size = UDim2.new(1, -144, 0, 22)
		vLbl.Position = UDim2.fromOffset(138, ry)
		vLbl.BackgroundTransparency = 1
		vLbl.Text = hr.V
		vLbl.TextColor3 = THEME.TextMain
		vLbl.Font = THEME.FontHead
		vLbl.TextSize = 11
		vLbl.TextXAlignment = Enum.TextXAlignment.Left
		vLbl.ZIndex = 67
		vLbl.Parent = helpBody
	end

	local helpOk = makeArcadeBtn(helpBox, "ĐÃ HIỂU", UDim2.fromOffset(148, 36), UDim2.new(0.5, -74, 1, -46), Color3.fromRGB(54, 172, 232), Color3.fromRGB(24, 92, 174), 9, { TextSize = 12, ZIndex = 66 })
	histHelpBtn.MouseButton1Click:Connect(function() helpOv.Visible = true end)
	helpOk.MouseButton1Click:Connect(function() helpOv.Visible = false end)
	helpOv.MouseButton1Click:Connect(function() helpOv.Visible = false end)

	-- Thanh tieu de 3 cot: # | TRANG | DEN
	local colHdr = Instance.new("Frame")
	colHdr.Size = UDim2.new(1, -12, 0, 16)
	colHdr.Position = UDim2.fromOffset(6, 25)
	colHdr.BackgroundColor3 = Color3.fromRGB(22, 28, 54)
	colHdr.BorderSizePixel = 0
	colHdr.ZIndex = 7
	colHdr.Parent = histBox
	addCorner(colHdr, 4)

	local function makeHdrCol(txt, x, w, col, align)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromOffset(w, 16)
		l.Position = UDim2.fromOffset(x, 0)
		l.BackgroundTransparency = 1
		l.Text = txt
		l.TextColor3 = col
		l.Font = THEME.FontHead
		l.TextSize = 9
		l.TextXAlignment = align or Enum.TextXAlignment.Left
		l.ZIndex = 8
		l.Parent = colHdr
	end
	makeHdrCol("TRẮNG", 28, 74, Color3.fromRGB(250, 242, 214), Enum.TextXAlignment.Center)
	makeHdrCol("ĐEN", 108, 74, THEME.TextCyan, Enum.TextXAlignment.Center)
end

local histScroll = Instance.new("ScrollingFrame")
histScroll.Size = UDim2.new(1, -12, 1, -46)
histScroll.Position = UDim2.fromOffset(6, 43)
histScroll.BackgroundTransparency = 1
histScroll.BorderSizePixel = 0
histScroll.ScrollBarThickness = 4
histScroll.ScrollBarImageColor3 = THEME.TextGold
histScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
histScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
histScroll.ClipsDescendants = true
histScroll.ZIndex = 7
histScroll.Parent = histBox
UI.histScroll = histScroll

do
	local histList = Instance.new("UIListLayout")
	histList.SortOrder = Enum.SortOrder.LayoutOrder
	histList.Padding = UDim.new(0, 2)
	histList.Parent = histScroll
end

-- Khung ben phai: QUAN DA MAT cua hai doi (hien icon 3D mini truc quan)
local lostBox = Instance.new("Frame")
lostBox.Size = UDim2.fromOffset(170, 146)
lostBox.Position = UDim2.fromOffset(224, 78)
lostBox.BackgroundColor3 = Color3.fromRGB(13, 16, 32)
lostBox.BorderSizePixel = 0
lostBox.ZIndex = 6
lostBox.Parent = sidePanel
addCorner(lostBox, 10)
addStroke(lostBox, Color3.fromRGB(58, 68, 112), 1.4)

do
	local lostTitle = Instance.new("TextLabel")
	lostTitle.Size = UDim2.new(1, -14, 0, 20)
	lostTitle.Position = UDim2.fromOffset(8, 4)
	lostTitle.BackgroundTransparency = 1
	lostTitle.Text = "QUÂN ĐÃ MẤT"
	lostTitle.TextColor3 = THEME.TextGold
	lostTitle.Font = THEME.FontHead
	lostTitle.TextSize = 10
	lostTitle.TextXAlignment = Enum.TextXAlignment.Left
	lostTitle.ZIndex = 7
	lostTitle.Parent = lostBox

	local function makeLostGroup(yPos, titleTxt, titleCol, lightTray)
		local gBox = Instance.new("Frame")
		gBox.Size = UDim2.new(1, -12, 0, 56)
		gBox.Position = UDim2.fromOffset(6, yPos)
		gBox.BackgroundColor3 = Color3.fromRGB(19, 24, 46)
		gBox.BorderSizePixel = 0
		gBox.ZIndex = 7
		gBox.Parent = lostBox
		addCorner(gBox, 7)
		addStroke(gBox, lightTray and Color3.fromRGB(110, 146, 202) or Color3.fromRGB(58, 68, 112), 1.2)

		local gLbl = Instance.new("TextLabel")
		gLbl.Size = UDim2.fromOffset(108, 15)
		gLbl.Position = UDim2.fromOffset(6, 2)
		gLbl.BackgroundTransparency = 1
		gLbl.Text = titleTxt
		gLbl.TextColor3 = titleCol
		gLbl.Font = THEME.FontHead
		gLbl.TextSize = 9
		gLbl.TextXAlignment = Enum.TextXAlignment.Left
		gLbl.ZIndex = 8
		gLbl.Parent = gBox

		local gCnt = Instance.new("TextLabel")
		gCnt.Size = UDim2.fromOffset(44, 15)
		gCnt.Position = UDim2.new(1, -48, 0, 2)
		gCnt.BackgroundTransparency = 1
		gCnt.Text = "0"
		gCnt.TextColor3 = THEME.TextMuted
		gCnt.Font = THEME.FontHead
		gCnt.TextSize = 9
		gCnt.TextXAlignment = Enum.TextXAlignment.Right
		gCnt.ZIndex = 8
		gCnt.Parent = gBox

		local tray = Instance.new("Frame")
		tray.Size = UDim2.new(1, -8, 0, 36)
		tray.Position = UDim2.fromOffset(4, 17)
		tray.BackgroundColor3 = lightTray and Color3.fromRGB(186, 198, 218) or Color3.fromRGB(14, 18, 34)
		tray.BackgroundTransparency = lightTray and 0.12 or 0.25
		tray.BorderSizePixel = 0
		tray.ZIndex = 8
		tray.Parent = gBox
		addCorner(tray, 5)

		local icons = Instance.new("Frame")
		icons.Size = UDim2.new(1, -4, 1, -2)
		icons.Position = UDim2.fromOffset(2, 1)
		icons.BackgroundTransparency = 1
		icons.ZIndex = 9
		icons.Parent = tray

		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Size = UDim2.fromScale(1, 1)
		emptyLbl.BackgroundTransparency = 1
		emptyLbl.Text = "Chưa mất quân"
		emptyLbl.TextColor3 = lightTray and Color3.fromRGB(48, 58, 78) or Color3.fromRGB(106, 116, 144)
		emptyLbl.Font = THEME.FontBody
		emptyLbl.TextSize = 9
		emptyLbl.ZIndex = 9
		emptyLbl.Parent = tray

		return { Box = gBox, Count = gCnt, Icons = icons, Empty = emptyLbl }
	end

	UI.lostBlack = makeLostGroup(26, "Đội Đen mất", THEME.TextCyan, true)
	UI.lostWhite = makeLostGroup(86, "Đội Trắng mất", Color3.fromRGB(250, 240, 206), false)
end

UI.botCard = makePlayerCard(232, "Trắng • Bạn")

-- 6 nut thao tac nhanh o duoi cot phai (2 hang x 3 nut deu nhau)
local undoBtn   = makeArcadeBtn(sidePanel, "ĐI LẠI",   UDim2.fromOffset(124, 38), UDim2.fromOffset(8,   302), Color3.fromRGB(64, 146, 232), Color3.fromRGB(28, 76, 162),  10, { TextSize = 11, ZIndex = 7, Icon = "undo",  IconSize = 15, IconPad = 14 })
local hintBtn   = makeArcadeBtn(sidePanel, "GỢI Ý",    UDim2.fromOffset(124, 38), UDim2.fromOffset(139, 302), Color3.fromRGB(238, 174, 42), Color3.fromRGB(168, 98, 16),  10, { TextSize = 11, ZIndex = 7, Icon = "hint",  IconSize = 16, IconPad = 14 })
local flipBtn   = makeArcadeBtn(sidePanel, "XOAY BÀN", UDim2.fromOffset(124, 38), UDim2.fromOffset(270, 302), Color3.fromRGB(142, 82, 224), Color3.fromRGB(82, 36, 152),  10, { TextSize = 11, ZIndex = 7, Icon = "flip",  IconSize = 15, IconPad = 10 })

local themeBtn  = makeArcadeBtn(sidePanel, "ĐỔI MÀU",  UDim2.fromOffset(124, 38), UDim2.fromOffset(8,   348), Color3.fromRGB(48, 176, 154), Color3.fromRGB(22, 108, 96),  10, { TextSize = 11, ZIndex = 7, Icon = "theme", IconSize = 14, IconPad = 12 })
local newBtn    = makeArcadeBtn(sidePanel, "VÁN MỚI",  UDim2.fromOffset(124, 38), UDim2.fromOffset(139, 348), Color3.fromRGB(52, 206, 98),  Color3.fromRGB(22, 132, 54),  10, { TextSize = 11, ZIndex = 7, Icon = "new",   IconSize = 14, IconPad = 12 })
local lobbyBtn  = makeArcadeBtn(sidePanel, "VỀ SẢNH",  UDim2.fromOffset(124, 38), UDim2.fromOffset(270, 348), Color3.fromRGB(226, 66, 74),  Color3.fromRGB(146, 26, 36),  10, { TextSize = 11, ZIndex = 7, Icon = "home",  IconSize = 15, IconPad = 12 })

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

local endReplayBtn, endReplayLbl = makeArcadeBtn(endBox, "CHƠI LẠI", UDim2.fromOffset(156, 40), UDim2.fromOffset(20, 114), Color3.fromRGB(48, 176, 238), Color3.fromRGB(22, 96, 186), 10, { TextSize = 13, ZIndex = 57, Depth = 4 })
local endLobbyBtn  = makeArcadeBtn(endBox, "VỀ SẢNH",  UDim2.fromOffset(156, 40), UDim2.fromOffset(194, 114), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 10, { TextSize = 13, ZIndex = 57, Depth = 4 })

-- ============================================================
-- LOGIC VAN CO, HIEN THI BAN CO & TUONG TAC
-- ============================================================
function FN.refreshLobbyStats()
	if UI.statWin then UI.statWin.Text = tostring(saveState.Wins) end
	if UI.statDraw then UI.statDraw.Text = tostring(saveState.Draws) end
	if UI.statLoss then UI.statLoss.Text = tostring(saveState.Losses) end
	if FN.refreshLobbyPreview then FN.refreshLobbyPreview() end
end

local function fmtClock(sec)
	if G.isPuzzle or saveState.TimeLimit <= 0 then return "∞" end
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
	local advStr = (myAdv > 0) and ("  +" .. tostring(myAdv)) or ""
	return table.concat(parts, " ") .. advStr
end

function FN.renderBoard()
	local th = BOARD_THEMES[saveState.ThemeIdx] or BOARD_THEMES[1]
	UI.boardFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	if UI.boardGrad then
		UI.boardGrad.Color = ColorSequence.new(th.BorderTop or th.Border, th.BorderBot or darkenCol(th.Border, 0.55))
	end
	for i = 1, 8 do
		local rIdx = G.flipped and i or (9 - i)
		local fIdx = G.flipped and (9 - i) or i
		if UI.rankLbls[i] then UI.rankLbls[i].Text = tostring(rIdx) end
		if UI.fileLbls[i] then UI.fileLbls[i].Text = FILES[fIdx] end
	end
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

			-- Toa do duoc ve o ranh vien ngoai ban co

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
				FN.buildPieceVisual(tile.Holder, piece, CELL - 2, 10)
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
		if G.isPuzzle then return (s == G.turn) and (n .. " • Thế cờ") or (n .. " • Mục tiêu") end
		if saveState.Mode == "pvp" then return n .. " • Người chơi" end
		if s == saveState.PlayerSide then return n .. " • Bạn" end
		local dName = (saveState.Diff == "hell") and "Địa Ngục" or ((saveState.Diff == "master") and "Siêu Khó" or ((saveState.Diff == "hard") and "Khó" or ((saveState.Diff == "normal") and "Bình Thường" or "Dễ")))
		return n .. " • Máy " .. dName
	end

	UI.topCard.Name.Text = sideLabel(topSide)
	UI.botCard.Name.Text = sideLabel(botSide)
	UI.topCard.Clock.Text = fmtClock(topSide == "w" and G.timeW or G.timeB)
	UI.botCard.Clock.Text = fmtClock(botSide == "w" and G.timeW or G.timeB)
	UI.topCard.Cap.Text = formatCaptured(topSide == "w" and G.capturedW or G.capturedB, topSide == "w" and (matW - matB) or (matB - matW))
	UI.botCard.Cap.Text = formatCaptured(botSide == "w" and G.capturedW or G.capturedB, botSide == "w" and (matW - matB) or (matB - matW))
	local topActive = (not G.over and G.turn == topSide)
	local botActive = (not G.over and G.turn == botSide)
	UI.topCard.Stroke.Color = topActive and THEME.TextGold or Color3.fromRGB(64, 74, 118)
	UI.botCard.Stroke.Color = botActive and THEME.TextGold or Color3.fromRGB(64, 74, 118)
	UI.topCard.Card.BackgroundColor3 = topActive and Color3.fromRGB(24, 28, 56) or Color3.fromRGB(14, 18, 36)
	UI.botCard.Card.BackgroundColor3 = botActive and Color3.fromRGB(24, 28, 56) or Color3.fromRGB(14, 18, 36)
	UI.topCard.ClockStroke.Color = topActive and THEME.TextGold or Color3.fromRGB(68, 78, 126)
	UI.botCard.ClockStroke.Color = botActive and THEME.TextGold or Color3.fromRGB(68, 78, 126)
	if UI.topCard.AvatarSide ~= topSide then
		UI.topCard.AvatarSide = topSide
		for _, ch in ipairs(UI.topCard.Avatar:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		FN.buildPieceVisual(UI.topCard.Avatar, topSide .. "K", 36, 8)
	end
	if UI.botCard.AvatarSide ~= botSide then
		UI.botCard.AvatarSide = botSide
		for _, ch in ipairs(UI.botCard.Avatar:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		FN.buildPieceVisual(UI.botCard.Avatar, botSide .. "K", 36, 8)
	end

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

	-- Cap nhat bang lich su nuoc di de nhin (3 cot # | TRANG | DEN)
	if UI.histCount then UI.histCount.Text = tostring(#G.notations) .. " nước" end
	if UI.histScroll then
		for _, ch in ipairs(UI.histScroll:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
		end
		if #G.notations == 0 then
			local emp = Instance.new("TextLabel")
			emp.Size = UDim2.new(1, -4, 0, 28)
			emp.BackgroundTransparency = 1
			emp.Text = "Chưa có nước đi nào"
			emp.TextColor3 = THEME.TextMuted
			emp.Font = THEME.FontBody
			emp.TextSize = 11
			emp.ZIndex = 8
			emp.Parent = UI.histScroll
		else
			local totalTurns = math.ceil(#G.notations / 2)
			for tIdx = 1, totalTurns do
				local wMv = G.notations[(tIdx - 1) * 2 + 1] or ""
				local bMv = G.notations[(tIdx - 1) * 2 + 2] or ""
				local isLast = (tIdx == totalTurns)
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -6, 0, 24)
				row.LayoutOrder = tIdx
				row.BackgroundColor3 = isLast and Color3.fromRGB(30, 38, 72) or ((tIdx % 2 == 0) and Color3.fromRGB(18, 23, 44) or Color3.fromRGB(14, 18, 36))
				row.BorderSizePixel = 0
				row.ZIndex = 8
				row.Parent = UI.histScroll
				addCorner(row, 5)
				if isLast then addStroke(row, Color3.fromRGB(118, 134, 198), 1.0) end

				local cNum = Instance.new("TextLabel")
				cNum.Size = UDim2.fromOffset(24, 24)
				cNum.Position = UDim2.fromOffset(2, 0)
				cNum.BackgroundTransparency = 1
				cNum.Text = tostring(tIdx)
				cNum.TextColor3 = isLast and THEME.TextGold or Color3.fromRGB(134, 144, 172)
				cNum.Font = THEME.FontBold
				cNum.TextSize = 10
				cNum.ZIndex = 9
				cNum.Parent = row

				local cW = Instance.new("TextLabel")
				cW.Size = UDim2.fromOffset(74, 18)
				cW.Position = UDim2.fromOffset(28, 3)
				cW.BackgroundColor3 = Color3.fromRGB(40, 38, 56)
				cW.BackgroundTransparency = (wMv == "") and 1 or 0.45
				cW.BorderSizePixel = 0
				cW.Text = wMv
				cW.TextColor3 = Color3.fromRGB(255, 248, 224)
				cW.Font = Enum.Font.GothamBold
				cW.TextSize = 11
				cW.ZIndex = 9
				cW.Parent = row
				addCorner(cW, 4)

				local cB = Instance.new("TextLabel")
				cB.Size = UDim2.fromOffset(74, 18)
				cB.Position = UDim2.fromOffset(108, 3)
				cB.BackgroundColor3 = Color3.fromRGB(24, 42, 68)
				cB.BackgroundTransparency = (bMv == "") and 1 or 0.45
				cB.BorderSizePixel = 0
				cB.Text = bMv
				cB.TextColor3 = Color3.fromRGB(142, 222, 255)
				cB.Font = Enum.Font.GothamBold
				cB.TextSize = 11
				cB.ZIndex = 9
				cB.Parent = row
				addCorner(cB, 4)
			end
			UI.histScroll.CanvasPosition = Vector2.new(0, math.max(0, totalTurns * 26 - 96))
		end
	end

	-- Cap nhat khung QUAN DA MAT cua ca 2 doi (ve icon quan co 3D mini)
	local function renderLostGroup(grp, list)
		if not grp then return end
		for _, ch in ipairs(grp.Icons:GetChildren()) do ch:Destroy() end
		grp.Count.Text = tostring(#list) .. " quân"
		grp.Empty.Visible = (#list == 0)
		if #list == 0 then return end
		local rankOrd = { Q = 1, R = 2, B = 3, N = 4, P = 5 }
		local sorted = {}
		for _, pc in ipairs(list) do table.insert(sorted, pc) end
		table.sort(sorted, function(a, b2)
			return (rankOrd[string.sub(a, 2, 2)] or 9) < (rankOrd[string.sub(b2, 2, 2)] or 9)
		end)
		for idx, pc in ipairs(sorted) do
			local rowI = math.floor((idx - 1) / 8)
			local colI = (idx - 1) % 8
			local cell = Instance.new("Frame")
			cell.Size = UDim2.fromOffset(18, 18)
			cell.Position = UDim2.fromOffset(colI * 18, rowI * 17)
			cell.BackgroundTransparency = 1
			cell.ZIndex = 9
			cell.Parent = grp.Icons
			FN.buildPieceVisual(cell, pc, 18, 10)
		end
	end
	renderLostGroup(UI.lostBlack, G.capturedW)
	renderLostGroup(UI.lostWhite, G.capturedB)
	FN.updateEvalBar()
	if G.isPuzzle and not G.over then
		local pz = PUZZLES[G.puzzleIdx]
		if pz then
			UI.statusPill.Text = "Thế cờ " .. tostring(G.puzzleIdx) .. "/" .. tostring(#PUZZLES) .. " • " .. pz.Title
			UI.statusPill.TextColor3 = THEME.TextGold
		end
	end
end

local NOTATION_VI = { K = "V", Q = "H", R = "X", B = "T", N = "M" }
function FN.buildNotation(piece, mv, captured, isCheck, isMate)
	if mv.castle == "K" then return "O-O" .. (isMate and "#" or (isCheck and "+" or "")) end
	if mv.castle == "Q" then return "O-O-O" .. (isMate and "#" or (isCheck and "+" or "")) end
	local kind = string.sub(piece, 2, 2)
	local dst = FILES[mv.tc] .. tostring(9 - mv.tr)
	local capStr = (captured or mv.isEp) and "x" or ""
	local pre = (kind == "P") and ((captured or mv.isEp) and FILES[mv.fc] or "") or (NOTATION_VI[kind] or kind)
	local pro = mv.promo and ("=" .. (NOTATION_VI[mv.promo] or mv.promo)) or ""
	local suf = isMate and "#" or (isCheck and "+" or "")
	return pre .. capStr .. dst .. pro .. suf
end

function FN.serializeBoard(b)
	local out = {}
	local idx = 1
	for r = 1, 8 do
		for c = 1, 8 do
			out[idx] = b[r][c] or "."
			idx += 1
		end
	end
	return table.concat(out, ",")
end

function FN.deserializeBoard(str)
	local b = {}
	for r = 1, 8 do b[r] = {} end
	local idx = 0
	for tok in string.gmatch(str, "[^,]+") do
		idx += 1
		local r = math.floor((idx - 1) / 8) + 1
		local c = ((idx - 1) % 8) + 1
		if r <= 8 and c <= 8 then
			b[r][c] = (tok ~= ".") and tok or nil
		end
	end
	return b
end

function FN.saveOngoingMatch()
	if G.isPuzzle or G.over or not G.active or #G.notations == 0 then return end
	saveState.SavedMatch = {
		boardStr = FN.serializeBoard(G.board),
		turn = G.turn,
		castling = { wK = G.castling.wK, wQ = G.castling.wQ, bK = G.castling.bK, bQ = G.castling.bQ },
		ep = G.ep and { r = G.ep.r, c = G.ep.c } or nil,
		lastMove = G.lastMove,
		capturedW = G.capturedW,
		capturedB = G.capturedB,
		notations = G.notations,
		halfmove = G.halfmove,
		timeW = G.timeW,
		timeB = G.timeB,
		mode = saveState.Mode,
		diff = saveState.Diff,
		playerSide = saveState.PlayerSide,
		timeLimit = saveState.TimeLimit,
	}
	FN.saveData()
end

function FN.updateEvalBar()
	if not UI.evalBar or not UI.evalFill then return end
	UI.evalBar.Visible = saveState.ShowEval and not G.isPuzzle
	if not UI.evalBar.Visible then return end
	local ev = FN.evaluateBoard(G.board)
	-- Chuyen diem centipawn sang ty le 0.05..0.95 cho phe Trang
	local wRatio = math.clamp(0.5 + ev / 1400, 0.05, 0.95)
	local topIsWhite = G.flipped
	local targetSize = UDim2.fromScale(1, wRatio)
	local targetPos = topIsWhite and UDim2.fromScale(0, 0) or UDim2.fromScale(0, 1 - wRatio)
	TweenService:Create(UI.evalFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetSize,
		Position = targetPos,
	}):Play()
end

function FN.playMoveEffects(pieceCode, mv, captured)
	if not UI.animLayer then return end
	local fvr = G.flipped and (9 - mv.fr) or mv.fr
	local fvc = G.flipped and (9 - mv.fc) or mv.fc
	local tvr = G.flipped and (9 - mv.tr) or mv.tr
	local tvc = G.flipped and (9 - mv.tc) or mv.tc

	-- An tam quan o dich trong luc truot 0.16s
	local dstTile = UI.tiles[tvr] and UI.tiles[tvr][tvc]
	if dstTile then dstTile.Holder.Visible = false end

	local ghost = Instance.new("Frame")
	ghost.Size = UDim2.fromOffset(CELL, CELL)
	ghost.Position = UDim2.fromOffset((fvc - 1) * CELL, (fvr - 1) * CELL)
	ghost.BackgroundTransparency = 1
	ghost.ZIndex = 22
	ghost.Parent = UI.animLayer
	FN.buildPieceVisual(ghost, pieceCode, CELL - 2, 23)

	local tw = TweenService:Create(ghost, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset((tvc - 1) * CELL, (tvr - 1) * CELL),
	})
	tw:Play()
	tw.Completed:Connect(function()
		if ghost.Parent then ghost:Destroy() end
		if dstTile and dstTile.Holder then dstTile.Holder.Visible = true end
	end)

	-- Hieu ung vong sang bung no khi an quan
	if captured or mv.isEp then
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromOffset(14, 14)
		ring.Position = UDim2.fromOffset((tvc - 1) * CELL + CELL / 2, (tvr - 1) * CELL + CELL / 2)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 21
		ring.Parent = UI.animLayer
		addCorner(ring, 99)
		local rst = addStroke(ring, Color3.fromRGB(255, 206, 72), 3.0)
		local twR = TweenService:Create(ring, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(CELL + 8, CELL + 8),
		})
		local twS = TweenService:Create(rst, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 1,
		})
		twR:Play(); twS:Play()
		twR.Completed:Connect(function() if ring.Parent then ring:Destroy() end end)
	end
end

function FN.finishGame(title, sub, outcomeForPlayer)
	G.over = true
	G.aiThinking = false
	G.resultText = title
	if not G.isPuzzle then
		saveState.SavedMatch = nil
		FN.saveData()
	end
	if saveState.Mode == "ai" then
		if outcomeForPlayer == "win" then saveState.Wins += 1
		elseif outcomeForPlayer == "loss" then saveState.Losses += 1
		else saveState.Draws += 1 end
		FN.saveData()
		FN.refreshLobbyStats()
	end
	UI.endTitle.Text = title
	UI.endSub.Text = sub
	if endReplayLbl then endReplayLbl.Text = G.isPuzzle and "THẾ CỜ TIẾP" or "CHƠI LẠI" end
	endOv.Visible = true
	FN.renderBoard()
end

function FN.triggerAiTurn()
	if G.over or G.isPuzzle or saveState.Mode ~= "ai" or G.turn == saveState.PlayerSide then return end
	G.aiThinking = true
	FN.renderBoard()
	local snapBoard = FN.cloneBoard(G.board)
	local snapCast = { wK = G.castling.wK, wQ = G.castling.wQ, bK = G.castling.bK, bQ = G.castling.bQ }
	local snapEp = G.ep and { r = G.ep.r, c = G.ep.c } or nil
	local aiSide = G.turn
	local diff = saveState.Diff
	local snapNot = {}
	for _, nt in ipairs(G.notations) do table.insert(snapNot, nt) end
	task.spawn(function()
		task.wait(0.18)
		if G.over or not G.active or G.turn ~= aiSide then G.aiThinking = false return end
		local best = FN.chooseBestMove(snapBoard, snapCast, snapEp, aiSide, diff, snapNot)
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

	-- Cap nhat bo dem 50 nuoc & lap the co 3 lan (chuan FIDE)
	if captured or mv.isEp or string.sub(piece, 2, 2) == "P" then
		G.halfmove = 0
	else
		G.halfmove += 1
	end
	local pKey = FN.boardKey(G.board, G.turn, G.castling)
	G.posCounts[pKey] = (G.posCounts[pKey] or 0) + 1

	local nextMoves = FN.genAllLegalMoves(G.board, G.castling, G.ep, G.turn)
	local inChk = FN.isInCheck(G.board, G.turn)
	local isMate = (#nextMoves == 0 and inChk)
	table.insert(G.notations, FN.buildNotation(piece, mv, captured, inChk, isMate))

	-- Xu ly che do GIAI THE CO
	if G.isPuzzle then
		local pz = PUZZLES[G.puzzleIdx]
		local step = pz and pz.Steps[G.puzzleStep]
		local isExact = step and (mv.fr == step.fr and mv.fc == step.fc and mv.tr == step.tr and mv.tc == step.tc)
		if isMate or isExact then
			FN.renderBoard()
			FN.playMoveEffects(mv.promo and (mover .. mv.promo) or piece, mv, captured)
			if isMate or G.puzzleStep >= #pz.Steps then
				saveState.PuzzlesSolved = math.min(#PUZZLES, math.max(saveState.PuzzlesSolved, G.puzzleIdx))
				saveState.PuzzleIdx = (G.puzzleIdx % #PUZZLES) + 1
				FN.saveData()
				FN.finishGame("GIẢI THÀNH CÔNG!", "Xuất sắc! Bạn đã giải đúng thế cờ #" .. tostring(G.puzzleIdx) .. ": " .. pz.Title, "win")
				return
			elseif step and step.reply then
				G.puzzleStep += 1
				G.aiThinking = true
				task.delay(0.42, function()
					G.aiThinking = false
					if not G.active or G.over then return end
					local rp = step.reply
					local rPiece = G.board[rp.fr][rp.fc]
					local rnb, rnc, rnep, rcap = FN.applyMoveOnCopy(G.board, G.castling, G.ep, rp)
					G.board = rnb; G.castling = rnc; G.ep = rnep
					G.lastMove = { fr = rp.fr, fc = rp.fc, tr = rp.tr, tc = rp.tc }
					G.turn = opp(G.turn)
					if rcap then table.insert(G.capturedB, rcap) end
					table.insert(G.notations, FN.buildNotation(rPiece or "bP", rp, rcap, false, false))
					FN.renderBoard()
					FN.playMoveEffects(rPiece or "bP", rp, rcap)
					FN.showToast("Tuyệt vời! Đi tiếp nước kết liễu!", THEME.TextGreen, 2.0)
				end)
				return
			end
		else
			-- Nuoc di chua dung trong the co -> quay lai de thu lai
			local snap = table.remove(G.history)
			if snap then
				G.board = snap.board; G.turn = snap.turn; G.castling = snap.castling; G.ep = snap.ep
				G.lastMove = snap.lastMove; G.capturedW = snap.capturedW; G.capturedB = snap.capturedB
				while #G.notations > snap.notationsLen do table.remove(G.notations) end
			end
			FN.renderBoard()
			FN.showToast("Chưa chính xác! Hãy thử nước khác hoặc bấm Gợi ý.", THEME.TextRed, 2.2)
			return
		end
	end

	if #nextMoves == 0 then
		FN.renderBoard()
		FN.playMoveEffects(mv.promo and (mover .. mv.promo) or piece, mv, captured)
		if inChk then
			local winnerName = (mover == "w") and "Trắng" or "Đen"
			local outcome = (mover == saveState.PlayerSide) and "win" or "loss"
			FN.finishGame("CHIẾU HẾT!", winnerName .. " giành chiến thắng sau " .. tostring(math.ceil(#G.notations / 2)) .. " lượt!", outcome)
		else
			FN.finishGame("HÒA PAT!", "Bên đi kế tiếp không còn nước đi hợp lệ nhưng không bị chiếu.", "draw")
		end
		return
	elseif FN.isInsufficientMaterial(G.board) then
		FN.renderBoard()
		FN.finishGame("HÒA CỜ!", "Cả hai bên không còn đủ lực lượng để chiếu hết.", "draw")
		return
	elseif G.posCounts[pKey] >= 3 then
		FN.renderBoard()
		FN.finishGame("HÒA CỜ!", "Hòa theo luật FIDE do lặp lại cùng một thế cờ 3 lần.", "draw")
		return
	elseif G.halfmove >= 100 then
		FN.renderBoard()
		FN.finishGame("HÒA CỜ!", "Hòa theo luật 50 nước không ăn quân hoặc đi Tốt.", "draw")
		return
	end

	FN.renderBoard()
	FN.playMoveEffects(mv.promo and (mover .. mv.promo) or piece, mv, captured)
	FN.saveOngoingMatch()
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
						FN.buildPieceVisual(info.Holder, side .. pk, 54, 53)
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

function FN.syncInGameTopBtns()
	if UI.evalToggleBtn then
		UI.evalToggleBtn.Visible = G.active and not G.isPuzzle
		UI.evalToggleLbl.Text = saveState.ShowEval and "Ưu thế: BẬT" or "Ưu thế: TẮT"
	end
	if UI.resignTopBtn then
		UI.resignTopBtn.Visible = G.active and not G.isPuzzle
	end
end

function FN.startNewGame()
	G.isPuzzle = (saveState.Mode == "puzzle")
	G.board = {}
	for r = 1, 8 do G.board[r] = {} end

	if G.isPuzzle then
		G.puzzleIdx = math.clamp(saveState.PuzzleIdx or 1, 1, #PUZZLES)
		G.puzzleStep = 1
		local pz = PUZZLES[G.puzzleIdx]
		for _, pc in ipairs(pz.Pieces) do G.board[pc[1]][pc[2]] = pc[3] end
		G.turn = pz.Side
		G.castling = { wK = false, wQ = false, bK = false, bQ = false }
		G.flipped = (pz.Side == "b")
	else
		local back = { "R", "N", "B", "Q", "K", "B", "N", "R" }
		for r = 1, 8 do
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
		G.flipped = (saveState.Mode == "ai" and saveState.PlayerSide == "b")
		saveState.SavedMatch = nil
		FN.saveData()
	end

	G.ep = nil
	G.halfmove = 0
	G.posCounts = {}
	G.posCounts[FN.boardKey(G.board, G.turn, G.castling)] = 1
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
	G.timeW = G.isPuzzle and 0 or saveState.TimeLimit
	G.timeB = G.isPuzzle and 0 or saveState.TimeLimit
	G.active = true
	promoOv.Visible = false
	endOv.Visible = false
	lobbyPage.Visible = false
	gamePage.Visible = true
	FN.syncInGameTopBtns()
	FN.renderBoard()
	if not G.isPuzzle then FN.triggerAiTurn() end
end

function FN.resumeSavedGame()
	local sm = saveState.SavedMatch
	if type(sm) ~= "table" or type(sm.boardStr) ~= "string" then
		FN.startNewGame()
		return
	end
	saveState.Mode = (sm.mode == "pvp") and "pvp" or "ai"
	saveState.Diff = sm.diff or saveState.Diff
	saveState.PlayerSide = sm.playerSide or "w"
	saveState.TimeLimit = sm.timeLimit or 0
	G.isPuzzle = false
	G.board = FN.deserializeBoard(sm.boardStr)
	G.turn = (sm.turn == "b") and "b" or "w"
	G.castling = sm.castling or { wK = false, wQ = false, bK = false, bQ = false }
	G.ep = sm.ep
	G.lastMove = sm.lastMove
	G.capturedW = sm.capturedW or {}
	G.capturedB = sm.capturedB or {}
	G.notations = sm.notations or {}
	G.halfmove = sm.halfmove or 0
	G.posCounts = {}
	G.posCounts[FN.boardKey(G.board, G.turn, G.castling)] = 1
	G.timeW = sm.timeW or 0
	G.timeB = sm.timeB or 0
	G.selected = nil
	G.legalMoves = {}
	G.hintMove = nil
	G.history = {}
	G.over = false
	G.resultText = ""
	G.aiThinking = false
	G.pendingPromo = nil
	G.flipped = (saveState.Mode == "ai" and saveState.PlayerSide == "b")
	G.active = true
	promoOv.Visible = false
	endOv.Visible = false
	lobbyPage.Visible = false
	gamePage.Visible = true
	FN.syncInGameTopBtns()
	FN.renderBoard()
	FN.showToast("Đã khôi phục ván cờ đang chơi dở!", THEME.TextCyan, 2.0)
	FN.triggerAiTurn()
end

function FN.goLobby()
	FN.saveOngoingMatch()
	G.active = false
	G.aiThinking = false
	G.pendingPromo = nil
	promoOv.Visible = false
	endOv.Visible = false
	gamePage.Visible = false
	lobbyPage.Visible = true
	FN.syncInGameTopBtns()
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

-- Hop thoai xac nhan khi bam VAN MOI hoac VE SANH (tranh bam nham mat van dang choi)
local confirmActionFn = nil
local confOv = Instance.new("TextButton")
confOv.Size = UDim2.fromScale(1, 1)
confOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
confOv.BackgroundTransparency = 0.44
confOv.Text = ""
confOv.AutoButtonColor = false
confOv.Active = true
confOv.Modal = true
confOv.Visible = false
confOv.ZIndex = 62
confOv.Parent = mainFrame

local confBox = Instance.new("Frame")
confBox.Size = UDim2.fromOffset(366, 152)
confBox.Position = UDim2.fromScale(0.5, 0.5)
confBox.AnchorPoint = Vector2.new(0.5, 0.5)
confBox.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
confBox.BorderSizePixel = 0
confBox.ZIndex = 63
confBox.Parent = confOv
addCorner(confBox, 14)
addStroke(confBox, THEME.TextGold, 2.2)

local confTtl = Instance.new("TextLabel")
confTtl.Size = UDim2.new(1, -24, 0, 28)
confTtl.Position = UDim2.fromOffset(12, 12)
confTtl.BackgroundTransparency = 1
confTtl.Text = "XÁC NHẬN"
confTtl.TextColor3 = THEME.TextGold
confTtl.Font = THEME.FontBold
confTtl.TextSize = 15
confTtl.ZIndex = 64
confTtl.Parent = confBox

local confMsg = Instance.new("TextLabel")
confMsg.Size = UDim2.new(1, -28, 0, 44)
confMsg.Position = UDim2.fromOffset(14, 42)
confMsg.BackgroundTransparency = 1
confMsg.Text = ""
confMsg.TextColor3 = THEME.TextMain
confMsg.Font = THEME.FontHead
confMsg.TextSize = 12
confMsg.TextWrapped = true
confMsg.ZIndex = 64
confMsg.Parent = confBox

local confCancelBtn = makeArcadeBtn(confBox, "HỦY BỎ", UDim2.fromOffset(154, 38), UDim2.fromOffset(20, 98), Color3.fromRGB(78, 92, 134), Color3.fromRGB(48, 56, 86), 9, { TextSize = 12, ZIndex = 64 })
local confOkBtn, confOkLbl = makeArcadeBtn(confBox, "ĐỒNG Ý", UDim2.fromOffset(154, 38), UDim2.fromOffset(192, 98), Color3.fromRGB(226, 66, 74), Color3.fromRGB(146, 26, 36), 9, { TextSize = 12, ZIndex = 64 })

confCancelBtn.MouseButton1Click:Connect(function() confOv.Visible = false; confirmActionFn = nil end)
confOv.MouseButton1Click:Connect(function() confOv.Visible = false; confirmActionFn = nil end)
confOkBtn.MouseButton1Click:Connect(function()
	local act = confirmActionFn
	confOv.Visible = false
	confirmActionFn = nil
	if act then act() end
end)

function FN.askConfirm(titleTxt, msgTxt, okTxt, onConfirm)
	if G.over then
		onConfirm()
		return
	end
	confTtl.Text = titleTxt
	confMsg.Text = msgTxt
	confOkLbl.Text = okTxt or "ĐỒNG Ý"
	confirmActionFn = onConfirm
	confOv.Visible = true
end

-- Ket noi nut bam
playBtn.MouseButton1Click:Connect(FN.startNewGame)
newBtn.MouseButton1Click:Connect(function()
	FN.askConfirm("TẠO VÁN MỚI", "Bạn có chắc muốn tạo ván cờ mới? Ván đấu hiện tại sẽ bị hủy.", "VÁN MỚI", FN.startNewGame)
end)
endReplayBtn.MouseButton1Click:Connect(FN.startNewGame)
lobbyBtn.MouseButton1Click:Connect(function()
	FN.askConfirm("QUAY VỀ SẢNH", "Bạn có chắc muốn quay về sảnh? Ván đấu hiện tại sẽ bị hủy.", "VỀ SẢNH", FN.goLobby)
end)
endLobbyBtn.MouseButton1Click:Connect(FN.goLobby)
undoBtn.MouseButton1Click:Connect(FN.undoMove)

resumeBtn.MouseButton1Click:Connect(FN.resumeSavedGame)

evalToggleBtn.MouseButton1Click:Connect(function()
	saveState.ShowEval = not saveState.ShowEval
	FN.saveData()
	FN.syncInGameTopBtns()
	FN.updateEvalBar()
end)

resignTopBtn.MouseButton1Click:Connect(function()
	if G.over or G.isPuzzle then return end
	FN.askConfirm("ĐẦU HÀNG", "Bạn có chắc muốn nhận thua ván cờ này?", "ĐẦU HÀNG", function()
		local loser = (saveState.Mode == "ai") and saveState.PlayerSide or G.turn
		local winnerName = (loser == "w") and "Đen" or "Trắng"
		FN.finishGame("ĐẦU HÀNG!", winnerName .. " giành chiến thắng do đối thủ đầu hàng.", "loss")
	end)
end)

hintBtn.MouseButton1Click:Connect(function()
	if G.over or G.aiThinking then return end
	if G.isPuzzle then
		local pz = PUZZLES[G.puzzleIdx]
		local st = pz and pz.Steps[G.puzzleStep]
		if st then
			G.hintMove = { fr = st.fr, fc = st.fc, tr = st.tr, tc = st.tc }
			local pCode = G.board[st.fr][st.fc]
			local pName = pCode and PIECE_NAME_VI[string.sub(pCode, 2, 2)] or "Quân"
			FN.showToast("Gợi ý thế cờ: Đi " .. pName .. " " .. FILES[st.fc] .. tostring(9 - st.fr) .. " → " .. FILES[st.tc] .. tostring(9 - st.tr), THEME.TextGold, 2.8)
			FN.renderBoard()
		end
		return
	end
	G.aiThinking = true
	FN.showToast("Đang phân tích nước đi tối ưu...", THEME.TextPurple, 1.4)
	local sb = FN.cloneBoard(G.board)
	local sc = { wK = G.castling.wK, wQ = G.castling.wQ, bK = G.castling.bK, bQ = G.castling.bQ }
	local sep = G.ep and { r = G.ep.r, c = G.ep.c } or nil
	local turnSide = G.turn
	local snot = {}
	for _, nt in ipairs(G.notations) do table.insert(snot, nt) end
	task.spawn(function()
		local best = FN.chooseBestMove(sb, sc, sep, turnSide, "hell", snot)
		G.aiThinking = false
		if best and G.active and not G.over and G.turn == turnSide then
			G.hintMove = best
			local pCode = G.board[best.fr][best.fc]
			local pName = pCode and PIECE_NAME_VI[string.sub(pCode, 2, 2)] or "Quân"
			FN.showToast("Gợi ý: Đi " .. pName .. " từ " .. FILES[best.fc] .. tostring(9 - best.fr) .. " → " .. FILES[best.tc] .. tostring(9 - best.tr), THEME.TextCyan, 2.6)
			FN.renderBoard()
		end
	end)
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
exitMsg.Text = "Bạn có chắc muốn đóng Cờ Vua?"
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
	FN.saveOngoingMatch()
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
	if not (G.active and not G.over and not G.isPuzzle and saveState.TimeLimit > 0 and mainFrame.Visible) then return end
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
	local errMsg = "[CoVua v2.2 ERROR]: " .. tostring(_err)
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
