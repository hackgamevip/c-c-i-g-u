-- ============================================================
-- CO TUONG v1.2 - SACH KHAI CUOC + DAU HOA THI BAN CO + 20 CO THE + CHU HAN/VIET
-- Full-Screen Mobile & PC | Tu dong luu van choi | Phim tat PC: RightShift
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

local GUI_NAME = "CoTuong_Standalone"
local SAVE_FILE = "CoTuong_Save_" .. tostring(player.UserId) .. ".json"

local THEME = {
	Outline    = Color3.fromRGB(10, 12, 20),
	TextMain   = Color3.fromRGB(228, 232, 240),
	TextMuted  = Color3.fromRGB(154, 164, 184),
	TextGold   = Color3.fromRGB(238, 198, 76),
	TextCyan   = Color3.fromRGB(98, 206, 232),
	TextGreen  = Color3.fromRGB(98, 208, 134),
	TextRed    = Color3.fromRGB(236, 96, 102),
	TextPurple = Color3.fromRGB(186, 132, 232),
	FontHead   = Enum.Font.GothamSemibold,
	FontBold   = Enum.Font.GothamBlack,
	FontBody   = Enum.Font.GothamMedium,
}

local BOARD_THEMES = {
	{ Id = "wood",    Name = "Gỗ Hoàng Đàn", Surface = Color3.fromRGB(224, 182, 122), SurfaceBot = Color3.fromRGB(198, 152, 92),  Line = Color3.fromRGB(78, 44, 22),  River = Color3.fromRGB(132, 76, 36),  BorderTop = Color3.fromRGB(122, 68, 34),  BorderBot = Color3.fromRGB(54, 26, 14) },
	{ Id = "jade",    Name = "Ngọc Bích",    Surface = Color3.fromRGB(204, 224, 204), SurfaceBot = Color3.fromRGB(174, 202, 176), Line = Color3.fromRGB(36, 68, 48),  River = Color3.fromRGB(52, 96, 68),   BorderTop = Color3.fromRGB(58, 98, 66),   BorderBot = Color3.fromRGB(26, 48, 32) },
	{ Id = "bamboo",  Name = "Trúc Cổ",      Surface = Color3.fromRGB(232, 218, 178), SurfaceBot = Color3.fromRGB(208, 190, 144), Line = Color3.fromRGB(82, 66, 38),  River = Color3.fromRGB(116, 94, 54),  BorderTop = Color3.fromRGB(118, 98, 56),  BorderBot = Color3.fromRGB(58, 46, 24) },
	{ Id = "royal",   Name = "Hoàng Gia",    Surface = Color3.fromRGB(228, 204, 188), SurfaceBot = Color3.fromRGB(202, 174, 156), Line = Color3.fromRGB(88, 28, 38),  River = Color3.fromRGB(132, 42, 54),  BorderTop = Color3.fromRGB(116, 34, 48),  BorderBot = Color3.fromRGB(52, 14, 24) },
}

local PIECE_VAL = { K = 20000, R = 900, C = 460, H = 410, A = 210, E = 200, P = 110 }
local PIECE_MAT = { K = 0, R = 9, C = 5, H = 4, A = 2, E = 2, P = 1 }
local PIECE_NAME_VI = { K = "Tướng", A = "Sĩ", E = "Tượng", R = "Xe", H = "Mã", C = "Pháo", P = "Tốt" }
local NOTATION_VI = { K = "Tg", A = "S", E = "T", R = "X", H = "M", C = "P", P = "B" }
local PIECE_CHAR = { rK="帥", rA="仕", rE="相", rR="車", rH="馬", rC="炮", rP="兵", bK="將", bA="士", bE="象", bR="車", bH="馬", bC="砲", bP="卒" }

-- Bang diem vi tri (PST) cho Co Tuong (goc nhin quan Do: hang 1 = tren cung cua Den, hang 10 = day cua Do)
local PST_P = {
	{ 10, 14, 18, 24, 28, 24, 18, 14, 10 },
	{ 24, 38, 52, 66, 74, 66, 52, 38, 24 },
	{ 28, 46, 62, 76, 86, 76, 62, 46, 28 },
	{ 24, 40, 54, 66, 72, 66, 54, 40, 24 },
	{ 18, 32, 44, 52, 56, 52, 44, 32, 18 },
	{  4,  0,  8,  0, 12,  0,  8,  0,  4 },
	{  0,  0,  0,  0,  6,  0,  0,  0,  0 },
	{  0,  0,  0,  0,  0,  0,  0,  0,  0 },
	{  0,  0,  0,  0,  0,  0,  0,  0,  0 },
	{  0,  0,  0,  0,  0,  0,  0,  0,  0 },
}
local PST_H = {
	{  4, 12, 18, 16, 12, 16, 18, 12,  4 },
	{  8, 18, 28, 34, 28, 34, 28, 18,  8 },
	{ 12, 24, 36, 40, 42, 40, 36, 24, 12 },
	{ 12, 26, 34, 38, 40, 38, 34, 26, 12 },
	{ 10, 22, 30, 34, 36, 34, 30, 22, 10 },
	{  8, 18, 24, 28, 26, 28, 24, 18,  8 },
	{  4, 14, 18, 22, 20, 22, 18, 14,  4 },
	{  4, 12, 16, 18, 16, 18, 16, 12,  4 },
	{  0,  6, 10, 12, 10, 12, 10,  6,  0 },
	{ -6,  0,  4,  4,  0,  4,  4,  0, -6 },
}
local PST_R = {
	{ 18, 22, 20, 24, 24, 24, 20, 22, 18 },
	{ 20, 26, 24, 30, 32, 30, 24, 26, 20 },
	{ 16, 22, 20, 26, 28, 26, 20, 22, 16 },
	{ 16, 22, 22, 26, 26, 26, 22, 22, 16 },
	{ 14, 20, 20, 24, 24, 24, 20, 20, 14 },
	{ 12, 18, 18, 22, 22, 22, 18, 18, 12 },
	{ 10, 16, 16, 20, 20, 20, 16, 16, 10 },
	{  8, 14, 14, 18, 18, 18, 14, 14,  8 },
	{  6, 12, 12, 16, 16, 16, 12, 12,  6 },
	{  2, 10, 10, 16, 14, 16, 10, 10,  2 },
}
local PST_C = {
	{ 10, 12, 12, 14, 16, 14, 12, 12, 10 },
	{ 10, 14, 16, 18, 20, 18, 16, 14, 10 },
	{ 12, 16, 18, 22, 26, 22, 18, 16, 12 },
	{  8, 12, 14, 18, 22, 18, 14, 12,  8 },
	{  6, 10, 12, 16, 20, 16, 12, 10,  6 },
	{  6, 10, 12, 14, 18, 14, 12, 10,  6 },
	{  4,  8, 10, 12, 18, 12, 10,  8,  4 },
	{  6, 12, 14, 16, 24, 16, 14, 12,  6 },
	{  2,  6,  8, 10, 14, 10,  8,  6,  2 },
	{  0,  4,  6,  8, 10,  8,  6,  4,  0 },
}

local canWriteFile = (typeof(writefile) == "function") and (typeof(readfile) == "function")
local saveState = {
	Wins = 0,
	Losses = 0,
	Draws = 0,
	ThemeIdx = 1,
	Mode = "ai",       -- "ai" | "pvp" | "puzzle"
	Diff = "hard",     -- "easy" | "normal" | "hard" | "master" | "hell"
	PlayerSide = "r",  -- "r" (Do di truoc) | "b" (Den di sau)
	TimeLimit = 0,
	ShowEval = true,
	PieceStyle = "zh", -- "zh" (Chu Han) | "vi" (Chu Viet)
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
			if tbl.Diff == "easy" or tbl.Diff == "normal" or tbl.Diff == "hard" or tbl.Diff == "master" or tbl.Diff == "hell" then saveState.Diff = tbl.Diff end
			if tbl.PlayerSide == "r" or tbl.PlayerSide == "b" then saveState.PlayerSide = tbl.PlayerSide end
			if type(tbl.TimeLimit) == "number" then saveState.TimeLimit = tbl.TimeLimit end
			if type(tbl.ShowEval) == "boolean" then saveState.ShowEval = tbl.ShowEval end
			if tbl.PieceStyle == "zh" or tbl.PieceStyle == "vi" then saveState.PieceStyle = tbl.PieceStyle end
			if type(tbl.PuzzleIdx) == "number" then saveState.PuzzleIdx = math.max(1, math.floor(tbl.PuzzleIdx)) end
			if type(tbl.PuzzlesSolved) == "number" then saveState.PuzzlesSolved = math.max(0, math.floor(tbl.PuzzlesSolved)) end
			if type(tbl.SavedMatch) == "table" and type(tbl.SavedMatch.boardStr) == "string" then saveState.SavedMatch = tbl.SavedMatch end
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
			local t = Instance.new("Folder")
			t.Parent = coreGui
			t:Destroy()
		end)
		if canW then return coreGui end
	end
	return player:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then pcall(function() oldGui:Destroy() end) end

-- ============================================================
-- TIEN ICH UI & DO HOA 3D (NUT BAM BONG GUONG + ICON + QUAN CO)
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
	g.Color = ColorSequence.new(c1, c2)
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

local PIECE_IMG_B64 = {
	rK = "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",
	rA = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAA7KElEQVR42u29d7xkZ33f/36e06beuf3u3t27XbtadWlVEEiogBGIALYxhpDYmBRc4jghcWwnbhA7zTG/gAuOS2IcAo7BgMAIC1ElJCShrpV2V9vb3bu3l2mnPc/398c5M3d2tbuSaI5/P8++zs7cKad8y+dbn++Bv3v8jT7U39JzPd95y3le/93j23howN0FHtnmvIzfOoCX/9bN9/V3GvASia5z6TVnn+gbd+0q1amX2svNAtrxjCcawEmUxZqkWCuHVaqtux9/vCXnZooCbL79HQN6iK7OILiCXRetHV5ptS+JI7MlitPtaWI3pNaMGmMHrZWqCCVB3OzrKlWKltaq7jh6wdXOtOvpk4HnHvAKwaEhT+975OjM9Fmg5OSMlr9JuPqbZICbP6cA8olPOFf+0j/fubjYel27Hd4aG3uxtXZMa9VXLAT0VYv095XoKxepVosUfA/PzWiYpIYwTqjXQ5YbbZbqLRqNNu0wxhhZcbSacR29r1IsfL02UPri0//5d/eqH/1Rc5ZmpP9/YcAZEn/VlnUXLa0037BSb/5IlCTXu54TjAzU2LxhhJ1b17Jj61qzaXzUjo1UVbVSolDwlOs6KOUorXLxtSCSSpJYwjCS5XqLmbkVOTo5q58/NOU8f2SaoydmmF2okxgTBa5+tK+/9Mm+UnDPM0fm9p+lEfb/qwxYvUCl2Do+eFvYDN9Zb7TfIjAyMT7EdVdu4ZW7dpgrdqxn3dohVSwWlXY9LJ4y4iAq20CD0kh++koEEQtiUBiUpDikKImxaSLNZksmp+blmedP8siTh5zHdh/h5NQ8KDVXLZc+Wy77H98/ufDVHIleCIl/yxmgcrhJAC6ZGLlpYbn+bxrt+PZS4FV2Xb6NN95+VfrKay/Sa8cGte8XMconVQVEBzhOgHZctHbQOndmtHqh8ykZlIsIxgjWplibYE2MSkO0hDg2JA5bnJpesA8/cdDe/bVn3Cf3HKUdxc1Kyf/qQF/1t/acmH0g36uXw5L8bWZAx6ORnVuGL2oshr+0WG/9WKXoe7e+8jLe8aYb012Xb9WFYkGnFBC3gvbLaNdDKwetFUorcF2UA6hsd2IFBBTZs6gzr0ZEwFpILTa1iLVYsZg0wSYNVFJH2xatZss++ewR+xdfeNT9xrf20WhF6WC19LFyqfAf9k7OHcj3qL6XsPS9ZIALpG97G84T99X+5eJK699Ya8dufdWl/NO3v8bsunyzdvyiiijiFPrx/CIKjdKgfAftuSBgwwSz3MQstzD1FqbeRtoREqeIsRl/HQftu6iCj1MuoPuKOLUyulpAFTyUUtgkxSYmY5i1JHGbNFzEsw3SsCWPPXPE/tmnH3Du+9Y+HK2nq5Xib1936/J/++QnMZ1r+dvCAJXjfbpzbOzSlajxgZV6645tW9byL/7RnekP3HSZ6xdKhJTxioN4foBSCuVqtOciRkgX6iQnZomOz5BOL5LOr2DbUUZAI6ty2XNAyaFIaYXyXHQpwOkv440N4E0M460fwRksg1ZImiKJBYEkjYibC/hmhXarzlce3Jt++GNfdQ8dO01fpfjFasX/+X0nF5/NmWC+25CkvgfE14DZPj7w9oXF5u8ba4fe+YM3J//8J17nDA/367Yt4ZaG8YNi9uWCh3IczGKT8MAk4b7jRMdmMEtNBEEXA9xaGXewijtQxa2V0eUC2vfAzYPj1GCiGGmEJCsNzFKTdLGOWW5h21HmAfSV8TeOEGxfR7B1DXqgnDEiShEUcRySNmfw0jrTcwv2Dz9+n/nkFx7xtNbztWrpZw5NL34iFyz73WSC+i7jvQXU5rHa++YXG78yOtSnf+1f/kh6561XupHxoTRMUKqhraACDx14JKcWaD15kPZzx4in5jPrN9JPYeMagk1rCNaP4g7341SLqMBHOXr1zK2sUsJaBEGMQeIEs9IinVsmnpwlOjadadPsMqIU3lg/hZ0TFK7YjDfej40TJEpBa8LWMqY5g2PbfPHru9P/8kd3u7OLdRnsK//Gkdnl9+XE198tu/DdYoADmPXrKXph/4dnF1d+4prLN5v/8m/fqbZvWacbpkixNoajXdAKt1QknVuh8c3naD15kGRhBV0KKG2foHzlNgrb1uOPDKCDABGLJCkSxUgcQ5yCScFKHgBkVyFag3bAc8DzwHPBczJ/Mo5J55YID5+itfsI4YFTSCvGGShTvGIzpVfswBmqYlohSsBYQ2tpikBW2H/olP21D94lz+w97gz0V/7MFJZ/+uRJ2p1r/r+BARqwl4yMVBqm9dGF5dYPvuG2q5L/+AvvcKt9NRU7Ncq1ETAWXQ5QBhoP7aX+jd3Epxdw+kpUrtpG3ysuo7h1HF0sYlML7RBptaDVRqUmczO1ymBHO6D16tlbQawBY5A0zTwgwDouBB6UikjBB1cj7ZDoyGkajz5Pe/cRTL2NO9pP5ZUXU7x2O+KCtGNwHFrLc+hwlqWlZXnf796VfumBZ72Baumuqlv6sT2zs43vhiao7wLxuX5wsHKa6C8Wllqvf8dbXpm+/1/9qCvaR5XXUChWQCxuX5n4+BxLd3+L9nNHUa6mfNVF9L/mWorbJ9Cuh22HUG9AswlpCq6HKhZQQQECH5yc8C/IN0vGoNz9lCTBxnHGxDBEJTFWa6RURMolVMFHjCE6NMnK/btp7z4CqSXYsZ7qHVfjrh/E1NtoRxO2myQrk5ioyX/8759P//KvH3MH+8r3uOK+4/DiYr0jAt8JdHwnzFO7du1yZhuzH51fbL75x956c/ob/+rtboKHU1tHwS+CArdSovHQPub/z9eIDk/hTwwz+vbbGXrTTQTjI9COkbkFmJ+HJEWXK6ihIdTAAKpcAd/Pgy+1Cj1WUFZQ1qJsDwNQKEejggDKRVSlAqXsPFSzha7XkShBHBdvbIDiZRvxRmrE04tEhyaJnj+JDnz8TWPYJMZxXHRQJY3b3HLtNr200kwffebI9kLJvWjbzss/PTU1Jd8pdn8nrqYNktbvzi+s/Pjb3nhj/Bs//3YvEh+/bx2+56M9B8cPWPrsQyx9/ptIO6J20+WsefcbKe3cDMYiM/MwO4sSQQ8Po0aGoVTOpN12Ez3ZIZXK2a7z1yoPzlT+p+qqtBLJGQO4DqpYRKqVzD40m+jlZSQ2EPj4G0Yp7dyACUPiw6cJ956AMCbYsR4RQYnGCSrEYZObrtqsp+dXoqf2HL+cqD681Irv7kmzfN8Y4ALp5jW19y4s1n/l1hsvNb/9y//QEyfA6xvHc3207wKKhY99lZWvP40q+gz/yK2MvO123HIJu9yAU1OQJKjRUdTIKPheLskdKqoc61cJnv0DpTSoPCboMKf7M9XzdvZaRFAI4nuoahU8D7Wygqo3EKVRfRXKl21EFXzCw1NEz5/CLNQJdq4HV6EF3KBKEjd55VWb3OcPT5vnj5y+fmK4srzQjL+Z08R+PxjgAObiicHXzc03/+dFm9fw+7/xj3WpUlW6PIrvBqjARRnF3Ee+RPNbe3GHa6z9x2+i/7ZdSGqR2XmYm4VaP3p8PIMLY3N4ySGkS+zef/RIfs+7SlZzRHmGtKstnYSdAkFlsCUWCXyoVsGmqPlFEIP1fAoXrcMbrREdmiI6cAozu0zhkg0oBxQa7RVRaZvrr9ioHnryoJ2aXXnNupH+RxYa7YPfjiY434bRlc2jo2Mr9cZfFgre6O/9+38kmzeO68QdIChUUK6Dox3m/+xemo/tw187xPjP/BDVq3dgmxFyehpaLfT6CXR/f+axWMlI6ftopZE4yYS7w4ju1sOADlU7kbDtMLDn+rvfowtTWQYpsx0iAuUSFAqoxUUIQ6zj4U+M4E0MEx2cJDo4iZmvU7h8EyjBUS6pcqn4Rl28eY3c++BzXjtKbhjrH/rEYrPZ6Ml/fU8Y4AC6r6A+1GhGr/m3/+wHkztfc7XbNCVK1QGUAqdQYP7jX6H+4LN4awZZ97M/QmXnZkyjDadOoZTC2bQJ5fmQWpTSWfrAdbHNEB34eIPDeVoiRVKb01CBcs6AoA7uIwq3VsUtF1GemzFOq9XEnQKlZNVWCIiW7HVqEc9FqhV0vQH1FYzn464dINg4SrT/JNHBU9h6m8IVm5AkwQsKhFHKxEhB+76b3PfIvlHfk+Hldnz3y03evdxCt9k+MfSm2bmV/3DHLVeYX/ypt7gt46li3wjKCm6twvLnH2bpnkdx+ius+2c/TPmybdh6G5mcRBWL6IkNmcQLKMcBpRAjeP39HP5Pf8CBX/0AycIiynUJRkfwBvrRhSDLe4p0qL/qhgrgaha//gjNfYdI600kjEBAOy5OtWgVSklqc3haha9OJlWZLJ6SWhXVDtHLy1gvwB3rxx0fJNxznPjAFMrRBJdMYMMQv1im1Wpx6aZhffDYTLr38NSVE6O1pxYb4d6XA0Xq5cQLb7vkkvLXjx16tFwqXvyx3/kZu3nThKYwhOtk+Zr2k4eY+cNMCNb+1A8ycPsuzEobJidRpRJ6/QQkaW5AOx4MoB207/P4G9/N/NcexPECdKlI5eJtDN1+I4O3vVKqF29TTq2SX1VexrUWUYIKAnnsde9Siw8+gj84jPY93EoJd6BGIMLgD79W1v3sP1S20cwYju16WFYMYiwiFmstohXq9DS23cKMjaIqAc0H9jD/v74MwMC7bqdw5QZMvU2cpqT1Uxw6ctL+5K/+L91sRXuv3rrjui8980zrpbbGOC/D67EtiX5xpdF+2z971+vMnbfvctpSwg8quIGHXWwy+8dfIJlbZviHb2H4TTdj2zGcmkT5QSb5qQGlUVqD1hkjLDilEtGJKY79zkdQysGtVkAgOnmKhfseYep/f0bFU9PN4Te91tWOVmJttg8BrRTKcTj9mXuJT0wrJ/CxUSTpckMl03OihwcfH/+Jt82U142sTaJElFIqE3ubGw+F5EZcdZjaV0G1Wqh6HesFBJtHsXFCuPso6eQ8waUT6GJmr5LUMlbzVRQl5qEnD422TKu13Izuf6lekX7J0LOhtnml3vqnO7etk3e8+VWqlWj8QhmFoDyXxbseJDwyReXaHYz80KuRxMDMdEakiQlITY73ehUCcg3QfkBj9/NE03PgaGySgEKcconC+Fiy/YO/fvfm3/ilb2rPkwzTddfRyf/LCGdzQnqe0r6L01dJr/7Uh+3QbddPmFaIdjrHzpVaMjjSKLRSmTuqFCo1yJoxlIBeWMTGhtrrd1G4ciPxsWnqX3gC5ToghqDUR4zHj7z+GnXRpjFp1Ns/uWOstinPEznfDQYoQKK2fVdq7cQ/fOvN6fBATVtdxEXj9hVpPX6QlW88gztcY/Qdr0UXi8jCElKvozduyFxMeipXPUGV0g4ozcKDj2GjOLMLAI5GGi0qO7ac3vRz/2JbefO6W5URRymN1rm/2SG+OhNJlYAYixVx7dLi9bRaw0ak6wehZTVgU3mOSam80tmxD4IdH0O1WrBcRwU+/W+5EWewSuvhfYRPH81qDgjKqzI82K9/9M7r0tTIRFvMu+imCb8zBmggvXpiaHyl3n7XJVvXyxtvv1o3U4UfFMHT2GbE4ucfwrZCBu98BaUdG7H1JszOoMfXoxw3T6TpvI6SSRlKoURlKemlFZYeejzL8XcOLChrTTL6zreGkG6VZsuzKq/DK5XBV7dmqF5g0Dqv49TYtKManfell3+rrmqmlSAatAi4LjI6jLOwgDTaBFvXUn3NldhWSOPeJ5BWDI4mKBSIrMcdN1+qL9o0JvV69BNXTwyN51U0/Z0wQAEspukbk8Rseuud15taX8UR5WfuZKlI45vP0X7uCMXt6xm844asBjszA5UyulbLUsc58VE6P6JC5e6yLhZpPX+Ixp5DOKUiYkwmkWFEYfPEwvg73uxh2q5RSpTSqtu0oOgx5he0eLlsr35vtYSWV9FySBSd2xQUohTaGKhUkFIxh6KUyq2XEWxZQ7j3JK1v7UcV/Uxn3IBatey86fYrTZrYTYuRfeNLcXRejAHma79+i7uy1Hr3+rWD8tpXX6HCKEEhaM/FLDeof/UpxFoG3/AKvOF+WFhEhW30mrVZxanb5aG6F646KQYAFbDw1W+SLq+gAi8LzJTGhKFd9+Nvn3fKo8MSR2jXyzXnfGnB81+E9DZPcDY45AV+1aNJOZu7LurIMDqOUMt13IEKldsvR6yl9cAeZKWd5ZqUEKeG267fqdaN1qReb777a79+i/tiNQP9Yp/93Ef2XhtFyQ2vvn4n42uGnDjJQnld8Gk/dYjW3mOULp6g75WXYdoJzC+ghoaygoiVMyJYJR3oUFkc4HrYdoOZv/4aKvDBCKKU6CTBWTO6MPFT73KhXREh815QPZFwbzSseg3MC5hzRkB8Dv3osEj17kbT1VJxHGythl5axrQTStdeRLBtLdH+ScLdx9CBixZDaoW1awacG67eShQnN/zcR3Zf+2J0flEGLCw33lYsePq1r7rMZn05CqUFSVLqDz6LjWJqt1yNM9AHS0sZhAwMImmaRaNnZAMyDzALvgy6WKK+ey/1Z/bglkuIMSjXJW212fRTP37SG1o7TthCO26nA4teO95tB7qQop/rc9UV/DM+Uz3niajMLVUKjIFaNUt91xvoWpnyjTuQMKb1yD5snGTnphxcx+HV1223QcHTM8vtt327DFCAfc97dnnNML5147oRrrhkE2GUoJVGF3ziI1O0njqMv36EynU7IDGwuIiq9WUq2XvRPdLZUXMRAV1g+nNfxtSbKMdBtBanHarixNrJdT/97hLSqoi1L8QZdaYn9aLhjsgZUr4KQYKkpuulrR5Fugm+rMtAEK2Rahm9vIIkKYWrNuOuHSR87gTJsRmU7+BoTZgYLrtoPRvWDBGH5pb3vGeX16mVvxwGOIC9/+4Tu9LEbLnq0k0yOFDVUWJxtEZ7Do3H95EurFC+civ+uhGk3oA4QvX35xekVkFX9bSSSFZA18Ui6cI0s3d/GVUIEES0ApvE4aZf+Nkpf2BkHWEb5TiSJRBWCy6ddEvmFHWYIBdwI3Js6aiMyvalAG+gD10IsGnWHdFFOlRPw5dCicVWK6gkgUYLb2yQ4NIJzEKT9lMHUF7GgMRYhgYr+rKLxiU16dZv3H3kmpwBzsvVAFpxeK3j6P5XXLUtVUorLOjAw7Zi6vc/hfIcytdsR/sesrQMhQIUArAW1VtDUb3MIIOfQon5rz5Ec+9B3GIx+6AVqdKVF8+uf89P1kDKeWSlukjSIbT0qpd9UZdbdRjYOSlrUY5GBPb/uw9S33MIf3QQSZIsUwpZiqNXtaygfA8JfNRKA+VpildsRHnQfHgPthWhPRetQGtHXXPpRuNo3d9sR9ddCCTPxwALqDCMr6pVS1y8fT1xatBKoQsB8cl5WrsP4w5VKF28AYkSaDRQfdVuNeqMw8lZcOBqxCSc/tTnsUkKrgZjlAQerWOnx5949esuWvzivVAoK8SsQkjXhbEXAPsXNI2ehf+CGItTrXD8dz/O0Q/9T5591y8z91f34Y8NZhG1sZ2c61n+KlmZs9XGxinBtrXoWonwuWOkU0uogoejFElq2bF5XPoqRaLEXnmhDKk+j/Sb1+7a0hdF8cXr1gywdqRfJ4lBOwrlOUSHTpHMLOKN1QjWDmaBlzWocjn3+ztFkrx3U2yXGFYMTqlE/elnmbv3G7h9lQyHIfOAwtBpN8InvPVjB1AWa4xIpywpZxbfkTynf14joLqQ1zkHiVP8kQFOf+pejn7gTymMjpPMLbH7Xb/KsQ9+DG+gD1wXjOnhW54CTC1SLKCsQRotnOF+nJEyZnaJ5Mgsys2aiFNjWDta02tHakRxvPO1W7b05e6oeqkMYL4djySp3bZp/TDlclGlxqK1AwLxgVOISQm2rsnwu17P2kV8P8f/syS2B0uxFuV6TH38syQLS+jAz33/DM1NktqdH/i1cuXSGwcxqdXFkqhiYFUQWFUIrCoWrC4WrC5lz06hYLVfMsrRcgYU5TxxSoHVpaJ1ikWrPM96I4O2vvuAPfBL/83qYsEC2b5KgT34qx+2z/+bD1qlscp3s3p0j3lRYhHPQxwH1WqjCi7exkFsYokPnQYRtKOxFkrFQE2sGSBJZOuiTobPB0Pu+RjQbsbDAqMbx0eso/N+cK2RKCU6No1yXIrb1mJNCu0ww39N1rvZATG9GuiIErApulikfeQo05+6Z1X6e3I5SZoqrN7RfOwb7H3Pe/GqlazSlVNCzgE7CqVbx05kkbTtNOxqSI3a/2O/6LiBj7UZlGnPo3X0JJyaJSgWkLiZGWRH4xcDTv/hxzBHJ9n64V9CHA1xwhkrmbSGwEO1Q6wx+BtHUZ5DcmIOidNugOk4Sk2sGbQoxpbbzRHg0EtlQEaIMNzgKqXGx4YMKFcB2tWYZpt4agG3WsJfP4pEEcQhqlZdFRVZJX7mWUjX5XOKJU599LO0jp/CHxkUSVJ1VmOpNWms/K075tT48HPG9T2l1LkxRmmwVuE5Vk5MXqWFPlnlklJgZGjoSekrNyW1jspAi9LEBH3FQtbM1RsYaK2Utam/aZ0L6jqNBIlYUUqUdD04k9WT221s1MYbH0RXiqQzS0grQvsOSikEpdaM9htHKTeN0g3Aw+fL85/zESZmned5jA5XsR1f3HGw9RZmYQVnoII3VEPiCJXEWbuH6bSQ2Kx4pVZfYzLih8dOMPm/P4NTKaHjRJne2m2mZQoT4g0M9e36/F9WwO3hqj0LPQ1gFZTTx157B0sPPIbqK2fOS5KgfI9L/+jfe8UNlwSwolcRN+3JEPTaEAPgpnE4GE9Pu2kcobRSYmVVs6xk15pESBzjDFZxaiXMYhPTDHGK1e4ZjgxV8DyHxJrxCxVazglCqbFDvu9QrRRzQ5d1HUizjW2E+BvXoMpFJE4gTTIbIHnZr9MC0mmUytPDTjngyP/zaVqHjkthoE85Y0PzdmaxJsa43QK7AsEIxAUa9evwnBcGVJ3z6Uhw4COugxGLRy+7lGZx4UpGTkCzlSd4pCskSE5YlRX0Jf/MJkkGWd04T1aDR7KqGUmcNZGVApy+EsnJOaQRwmhfdg0iVEoFPM8hTezwy2GAKBQmNYOlgk+5GHRb8tEa04owYYxTLaIDD4lN7mP3eN0CCpvldRFEUpxykeb+I5z8yKelYK0avOWmp4ff9Nrmgff+2isSpfJKlZxBviQKRVl3VUJFMmJ0jLu1COAoRMSievsW8/1ESWKdOFJpHGfxSKdQ32EAq68RQcTkK3BEZSGGrHpaSrKmPEyWrjYG5Xs4lQJRmGDaCV6e+bVWKAY+vuvQiuKB7PJeGC2e0wtSGVgWHK3x86WgXWmIk6zRtuBlBidN80BTsNasSonKu9rITlQXA47+wZ+LOXJI9d3yit1XfOpP5oLh6q4oipTS51r0ZVFaqbM3rbXS+bPSSjk6z/KtdgedHQfkv+n87hwb2edKKaWVVlp1wmabM1xWA0AxWRu8VpBaxNVQyOE3TvMjZqGf52kcrcBSPJ8XpC+QwvW0ViillPREnjbNpcVx8ryK9DgJZjUylbxfP01wBvtYfPBxO/cHf64G7viBJy//zB9PQeO2NGr5yLnymNLdRzcQ6265Py89nknXTzzfxdhz/k7otVmrn2eHOusYHYZY02OycojVOtuPMWcs13FQSmuNVXhKvfRknDbGKqWtEQsmvzjJF0PoTpNsVvLL1LK3Q9n2EsygXFfscp2jv/I7uu/1tz10zT0fWfCk9RpJQy1amdU8RY8Bsvk0ATF5I27Weo412XqBDmPyAEuw3ZQTL0irSU90kMONkq6PfyYTBSGX8M5x7Orn1pjsWNJzLMkNs8rKqEryTACCEcGKoJQ1xlh1Lnrr86evtDXGYNJUunkUsdkCCEdnKVhjkMwVxHZ6a3qMpVgrylFKGs1ozbvf8cWrP/v7KSuzt0Vh6OQGT5+Z1+m9qAyLJTeOHUJiO1Fwb1ScP6sLSL/YDrbn2tlznmdoXPasuiFMvsqy4wWJ6kbgojUYk9HCyRaHrDJckRoj1lgUrn05gRjve9/7lFaaODU023FXSMUKqhigCz620caGEY7rrqpf96JsjgoaiWJUrSLrfuyOnXbu9IbUSjfhdV6icVba4ey6Vtcxla60XagcpqSXyHLm/umVcroZU+kwrusd2dXD5MxQWmOTFGmGKN9FF/weYVC0w4TEWLTKaPqSIej973+/Uo7jxIlhpdHOHBTIfPlSgFP2s6WjrRBcL+N6nklctQGCUqIsFkmTgl1c2BCnWVSpsEjXXpwjayc298l7NskHqHQhJ4enLo5fqCBpz8hHrdqSVRsAuRORwxw5BGXeVc9vlYIkzeDN85B2hFlp45R9dClrMra5gNWbkYrSFKUd5/3vf/9LhqAs5NLiJqlhbqmOzv1aawyqWsDpr5AuNUgX6uA7iNJIGHYhQrouXSah1lrCNJVOm7j0wsA5SSar8NPZsF046tUO6UjrObUok2bbI9mrXj09vv2ZRZveFvnuLAqypKIoQSUJVinws9WdZrmJrpVRlSCzE3nD2MJygzSxuFq8l1MPyFx+pa2xlumZxdWLSS26VMAdG8DUW8RTc+A6iOdCu71KXLUqaR240WcUBc7yXs4jtb3eBy+Q4NwuyIX2o1ahp5eiZ8NRh+k5M6Xn77OPmaUJIsR1UK5DMr2IrYc4ozV0qZC3OWbnNjO/krU7KszLd0NFEqXg2Mk5TGryPLpBBS7exDASJUSHTmXEDgKk1cxgJXcbs3O1q3hKrxHsCYbOV40Q+0JbID3aIJ2q1ksb+aNyaOvVIOk1+mK7752hafny164Q2nwBYSEADcmRGSRKcdcNoQIXmzPAppYTpxY6TQPRy6kJK0BSIyue43D45Jw0W2HWumcMaAi2rEU5Du29x7FhhFRKEEbYKM5oZ2yPIZbVHAqruLpq/M4l/3kMISbf5MzfyapWZMSyF64Hd91VemIAetLNPcLRcYHtqiR3GZ/jv4oTpFjEhjHh/klwFf6mMUSDJFmc0Aojjk0tiutojDGN85XtzgtBqUmWPN9lcmqBmbllPE9n6pQa/K1rcPortJ8/SXJ6ASqlLN1cr4NSmcvWg9Gc7YXIBdzGLgL1QsR5tKE3Uj23HHU/O+N7cubrDnQKZ7m32HwXmQCJApqt7LlaIJ1dITo0hdNfxt86iqQGYw2eo5mZX+HUzJLyPYckZfHlQJDN8vIy5ziahZWmev7wFJ7rZIFFGOFvHMHfPEZ8fIb2vuOogo8tFGFpOb9QkyWzur51T+JrFWEvILmdgCjXks7GKqFEOhNT7IVhR/WY3a5QrE4bsMZ0pV5sFjhZm7O216HI0yu63sAUAlTBJz4wSXpyHm/DCO76IWyYkFqL6zocPj7LUr2FdjSpyNz5lrPq88iftiKns9k7Vj2++7CoPNNpoxjVV6R41RZsM6TxyN5sJUutD2k0sVGUHcXaPN/e40d31F0sytqzYFvOjIRzomeksN2AqAtdslqS7JYsz44YFKv+fCfV0HF9RfLOvVWiC/ZMgelExNbm8BMj7TZSrSBpSvuxg9hmSOHKjei+AjaK8yhZeHLvcTHGquzM0+nzLV06HwOcVKtTVlj2XK2f3HOMxeUGrqsxxkKaUrphB7pSpPnw3swbqlUyDFxYRBTZwoduy3hvMJOH9Rf038/hfZyRiu7J68iLFemlp0IqvVF61oFtzep59UTdnSCsC59KoZYb2aSuvjLp9DKtxw+iK0WK125DUkOaGhwHlutNdj8/iedqba0sp6JOnW/VzPkgyPVDZ1rEnvB9j8PHZ2TPgZMEroNVkDZCChevo3j5JtrPn6TxyD4oeJhaH8zPddU6C+FNT6LLnonnXMAI9xrfjgZ0jbGcKdkXcoKEblDVtQfGgKMwYZQvfxJsmnQHPWXnLT2uacYwvbiE6augAo/2EweJ958iuGQ93o5xTCMkNYLvOew7PMWRyTnxPBcROeGHzvT5FmycjwHOCtGisRx1HEW9Fdn7v7VvVeXjBMoBldsvB2NZ+sIj2JUGDPRnF7ewgFEKa1LEmjw4savehO3Jcp6XaHKGZK7CTs9zry1R51591TXU3c6GFFyHdKXJs//gfZz8g0+jK8XuwpCuZnagx5ps2dLyMmItpr+KNFrU730SMZbyLZeiSj4mThAMSuChJw/TaEfW0QprObJCtMjqqJuXBEEAbWPtc2LB91zue+R5ZuaX8JzM7Nl2RPmVOwm2jdN65HkaD+9BVQqY/gE4PZPZhfwi6A3x6TWmcr4YZBWybIcQOTF6/zbZhr3ACB8jXZtikxSxFuVpDr3vf1B/fB/HP/DnHPqFD+fdekE2mUWydEJH27AWPTuPqfWhK0Vajx2g/fhB/G1rKN64HduKMNbgKsXc4goPPnEQ33Wy+XXW7gHa52teOp8GZD0Njn0sMSYqFT3n4PEZeeDR/QSuxorBtkOc8QGqr7sa246Y/4v7MSt1ZLg/Y/PpaayjEWMy99VkGVMxZlWqO7mVc6YRcsMXuNnC78BFBV7P62zT+XbO/QhZksx3wdMoT+GO1Dj5B59m9q778MYGcWsVpj/+Ffa9578SnZ7H6StnzWJ51lVcBzUzhyiFHejD1pssffphbDuhcvsV6LEaaTsiMQbfc3joyUMcOjkrxYLnJMZGOPYxVqeq2JcaCSeAb2Oz21h7yldKBY6WT3/xUVqtsCulthlSvXMXwfZ1NB7ay/I9j6GKPmZsGJmdQxoNrAIxaTfRZbqQZLrD917YFpxrSRwTTc4QnZqRaLJnOzUr0eSsRKdmpX1qRqKpGSFJBK0FlfUUSrbGQpK5RWlNzkh4clqSpbpMf+brcuxDnxSnVhGxVqyx4o7WZOXRffL8P/4tqT+5H130s15RrbNF5QtLJMODqHJA/ctP0X50P8G2tZTuuBLTjjDGgBXaYcRffe1pPK3FUShr7Skbm92An9P0JXdFJEClHnO65qhHE2M3rx8oy+PPHeP+b+3l9bdeQyNMUO0Id6yf2ltfxcx//RRzH/0y5et34K0dxjT7cY4eRy7enkGKMei8YNExaiLmrLZBBVpnBVkNJk7Mnp94H8mxU47qrJ45j8svYYyvFdJqr+4yNWr/u39jtSVaa2y9hSsWrAtRLpAhBKWA9NAkx37ud83mP/0F5Y31axMnOCenMP190F8hPT7D8v95AKxQ/aHrccdqRLNLJKmhXPD48jef4+l9JxmrFmQlSrCob9VjTgMB0Hg5DOjkgQUrf91KzI9WAq0rrsOffeZBbr7uYrTjYpWQLjepvv5qmg/uoXHfs8z+j79m/N+9EzM8gGq30ceOYzZvwklSDC6OZF6IMWlWpFY6a/1WKJWmOO22I8YYSQ1BrRxP/PxPPdg6cKrllgJXLpBz0G42cTFT8tUOFEnONPbKz6Z2YeXMdves0Vrc4X6cgcLNaGr61JSgtUoH+1FiWfjoVwkPTFJ51U5KP3AFyVKDNI9NWu2UP7/7WwRaUXSUnrUWMXIPq4PIzcthgAARUHZFPdy29vBymG6+bG3N3v/MEX33157kbW+8kUaY4AlQ9Bn8R68l2n+Spc89TPGyTQy87dWYNWOoYydQk6cw68azNC5O1xOSJHXcdhsXg1UafD+qveH25/quvWSNbbXH0zgujP69XZfowk0NsalLp0FLzlW/savVrdw1tdl/Z8QhnbyP2J6uiE57ixUxcbsYNetlOXkK1WqreN1adMVn+a6HWfnCE3ij/dTedQvKVZh6QpIkVIoed937OI/vOcEVY1U7305UYuRQJMnDQBFons9LuBADUkDNx/HMQCX47GQ9fO9VI1W7tq/IH/7F/dy8azv9gzUMglppElwywcCP3c7ch/6KmT+4G3/TGOVrtpOsW4t//CQ4DjI2iiRpFu8kkSqMjyzWXvfqI261Yis7ti4N3nnLYt+VmwbjxZM7k3aYgfjSwriobo9dby28W59dDbRWo+3eypb0BF/dWMKuZmqttd3I3bgOMruInl8kHl+L7i/RfuIgC398LxhL7R/cjH/xOqK5FRJrcB3F9Mwyf3rXQwyVPPo8R/YvtbSn9GfrMTM5/p93Aq/zIhlcD3ADj6XY8BZXq+L16wf40r5TSlnDbTfsJIoNjusgUULxqs2YuTrtxw4Q7jtJ+bptuGsGMV6AnpzKiNBXyYKaNFXemtHG+p98x5GhN99M/6suGXTKyZVmYfrSNE48m5UbVWpFEmtIrSU5a0uNkFpLaoXsO5K9Z0z2ec93Te97RjDWkkjn95bUGlLXRWYXcGbmVLxurIv70//hkyTHZ6neuYv+n7iVZKVJagxxHFPyPT78sa/y1ccOcPPEgJyoh2ohSpex5jcjI3M58cPz5d6dF6nlaaAUJXK66rsXzYbJ5deNlk0h8PXdjx7ksi1j7Ni6ljA2ef+LULp2G/GB07SfPER4YJLy9dvRI/1Yr4CaOp2tMOnvU9ZYJI7KLM9uleX5jaa+tCYNo1JsrOSJNpVLbu7TnGMj36T32b7gO0pEiRWF2O5vRKxSiBJjFUqUOI7SU9PKWVhUydoxGKhiZhaY/s1PEO0+RvH6ixj612/CGkMSx0RxTLXo8fWH9/LbH/0Kl432MeRrs3ux7Tiau5ba6UdzAW7mcP5tzYrQuQpR8Jz5xMqbW6kN7twyzO7Zunr0uePcdv0OatUiqbUoI+iiT+mabYR7TtB++gjh/knKu7bhjvWT+kX0/DwsryC1KlZr0thYg9jEghGbr9DN2+uEF1ajXtDBsJqM60bFvXn8nu+ckdns+Pk6ywc5x06g2m2S8TEYqJCenmfmNz9B+/HDFC6bYOTf/jCUA5JmSJym+I7i9PQiv/yhu7CJ4ZbxPnlyrqmXYtNUKb8WGjOZn2ybC4w9fjEGdLSgEibmRL/vbj7dSi7f0l+Uq8dr6gt7TjE1NccPvOpSIJ/RE6XogSqla7YSPZcz4dljFC7dgDcxjC2UUM0W6vR0tp6gVFBirVbG5iukZbWQIzZPDfSmJlbzPyKC7aYrbI+hlZ6OBpuntXvyQcZiVbb8lPoK7rGTiO+RrBlF95dJDp5i+jc/SfjEEQoXr2Po370VPdZHstwkMWk3Kn/f797FU/tPcefWYRpxIk8vtLSn+NRCGP8pUMilP7xQue6lMMDJN88P1EEt6i2Tjah4x6YhgsBTn3/qKEkr4pYbdhDFBu05SBTjDtcoXreNeP8U7aeO0HxsP/74EMH2dZhiCUHhnJ5BtVpIsYj4+SJt25tmXl1h01udslbOSEN3q2LdylaequhohD1TM4yjII5xJk+jFxZJB/tJR4fR5Ww0zcx/+kuifScpXL6J4V/+IfTafpKlBkYMSZxQDDQf+siX+PTXdnPzpiG2lH35yqkVlRq7GFv5+Ti1K0CcS3/8YpNQXspDA8UwtrN9gcdyZG6JjLU/dNGwno0tn39kP2Xf4cart9GOEhzPhTDGGahSfuVOktOLhE8fpfXQXsQYipdMoIZqmKCAarZxZmZRUZx1Ofte3l3Rk/fv6RUSOato380v2W5fahd6bI+3o3XWzxlF6Jl5nOkZxHNIxkaQ4X5UHLP05/cx/3t3k04vU775EoZ+6QdRg1kHiBFLFMX0FX0+8qkH+O9/+SCXr+3n1WsqfPN03Z5sxtpVfGC5nX6xB/tDXmRkzUthgKyunaCYJmZPueBed6IeTayrBOntmwb04XrM3Q/spb8ScP3lm2mFcTbjOTaoSkDl1ZeijCXcfZzWw3uJDk7hjw/gbRzF9lWwroeqN1Cz89BqITrrucHROfqsrgnjrLoCkk9U70mc0aloKZXtSyyq3kRPz6Jn5xGEdHgQOzqEqviEu48y98G/YvnTDwFQ+5EbGfjnb0B8h3SlRWoNcZxQKwf8+ece5gP/6ytsHKpw54Z+jtej9OGZhuvCt+qt5P15RNEGWi8m/S9HAzpaEBiIA9c5oBVvOLTcLlwz1seuNVV1cCXicw/soa/gcd3lmwjjBLRC5WuGS6+8GG9imPjwNO0nDtF4cC9mpYW/fhhnzSCm1of1faQdoheW0MtLqLzVBQVWqyw3o/Lu41UfKMs3dd5DYa1kCzSaTfT8Inp6FlYaWNfBjAxgx4ZQlQLp9AJLH7+P+d//AuGzx/E3jzLws3dSfesrsGGEaYckxpCmCdWiz/++65v81ke+zHh/ib+3aYDEiNxzYkmlRpatmPc2Uzme0+olSf/LYUBvRb8SpuZEJXDiVmJvm2xE5qb1/XrncJljjYS77n8WLZYbrtqCtZm/7ealzODi9ZRvvBhJLdH+UzS/uYfmt/Zjm228oSrO+AAM9WMr5azntB2hl1dQi8vo5RV0owHNVjbDJwyztWntMFsw12igllfQi0vohQX04jK0WljA9FUxa4ZgbBAKHunkHCufe4S53/sCjS89hdKayhuuYei9byS4bIJksYFJEsIkRWPxXc0f/Z/7+ODHv8bEYJk3bhyg7Gm+cHzRLIapo7H/ebFt7s4Nbz0nfvJSCPtyNEB6vl9txebJvoK3droZXb4cGXPTRL/eMVRiJjJ86oG9LM4tccMVWygGHu0kwXEcpB3j9JUo3XwJhR3rkGZEvPckzW88S/OR50kmF9AanMEKanQAGerH9FWwxSLWzYZ/SJIgcYxqhzkT2hBFWX3XZqsYTbmEHahhxwaRkUGolZB2SPvpwyx/8pss/PG91P/6caQdU3rFdgZ++g6qP3wDeJp4OcvvhFFMwXMIw4jf+qO/5k8/9wg71tR4w8Z+BgKHL59YNoeXQtdX6hPzreS3c+I3cp//JUn/i86yOcfDBypAmWxZQqFWDv4wNPbG128ZSt6yY9RbDFM+s3+Orx+a4cZLN/ArP/Mmdl60nlaYohwH380Wsem+MoQJ7UcPUr/nSdqPHcKuNNH9FQrbxyles5XC5ZvwN4/hDvWhCl4+zni1I7q7WqY7OygbR0kq2DDGLtSJjpwm2n2U9pOHCfdPYZea6FqR4q6tlF93JcXrtiK+h1lukKaGOJ++Xip67D8wyX/6k3t45LnjXL9xiFevrVLxNPefXE4eOV33fM1Dy834J5OM4GEOPY2Xgv3fLgNUnlwqAX2AqhTctQXX+ZPIyo43bxs2d2wZdkJj+fqJJe56doq+SoF//eOv4U0/sAvH9QjjFN930UqjXBenXEASQ7RvktZ9ewgfP0h8fC5b+l8McMdqWRvMxAjuuiG84QqqUkIVfbSbrVu2xiDtOLvHzNwK6dQS8YlZ4mOzpNP56sWSj7thhOKuLRRvupjg4vVZabLRwkQxqViS1FL0NcYYPv+Vp/idj3+dlUbIa7YOc/VwCU8pHppaNg+cWnE8pZ4PjfknjTCdytFhJTe8bV7G4NZvZ3y9kzOgwwTbFzhbPc/574lh89+7aDi9Y8uwK0rYO9/mL587zZH5Bm981SX81N+/lUsuWk+YZHkbz3VxlEa5Gqec1WXN7ArRvknC3ceJn58kOT6HmV/BRkl2so6D8pxsQKurV1ewpynEWcVNAO17OMNVvIlh/B3jBJduINi5Dme4ik0NptHGpCmpsaRpiusoip7LnoOT/PEn7+eL39zH+oEyP7BlkE2VACvCw1PL6QOnVlxHcbidmJ9uReZQ7px0iN/iZd7U4du9f4DXgSGgBpi+krPNU+6HYivbX7d5MLnzohHPdzQLYcqXjy5w775p+ioF3vmGa/nRO69nzdgAcZol1LSjcdFZTr/gows+SsA2QsxcnfT0IsmpBcz0Mma+jl1pY8IIkhxmPY0uBKhqAXeoD3eshru2H3dtP85wH7pcyPoq2hE2jEnTlDS/6YOjNYGnmZ5Z4pP3PMYn7n2S5UabmzYPccPaKlXPIUmFb5xcTB45XfdcrQ7Ecfov6rE5kAvjcg/8JHwbkPLtPoJcC4o5E5Jy4Gwu+u5/C1N76Q3jtfSHd465tcDFIBxYDPn83mmemVpmw1g/f/8N1/L6my9n3dohUIowMVgBRylc7WQjJj0H7TkoNyuiqLzvVNJ8oIbtTGPMmCeOyqegqKyAn6bYOEWSFGMMaZrdT0wpKOSjCE5NL/LFbzzLJ770JMenFtk51sdtmwdZX/Ey0Y4MXz66kD4733IDrZ5rJ+l7m5E5kgvhco/PH307RPxOGKByJnQ0oQ8whYI7XHHd32yn6W2bB0ryzkvXyIb+kgYhNsJT0w2+eGCW52frbBjt5w2v2slrbtzJJRetp1wqEKeGODXZkmOlcDpzRlU+cbFzc7fe+XGd1EReaLHdNARZvTZP5Pm+g+9omq2QfYem+MrD+7j3oT0cn15m63CFV20cZOdAETcfO3GyHtl7Ds2ryUakfMf5eiNNfzkM07lc8ld6JD/i27x/wHd6CxOVE7+UP1dzTHRHyv7PRpZ/UvSUesv2sfRVGwccRyvlKGgmlufmm3x1/xx7Ti9TLPpcuX0dr951ETdcsZkN64eolIp5UGXzyfadVha16v1IzySTzrK8vP6rFTg6G8iKCK12yNHJOR579hj3P36QZw6cot2OuGikyk2bBtk2UCTQKq8pWHnidN187diiG6ZGfK3+ZLYZ/16e1bQ9vn7rxZJt32sG9HpGxVwjqrl6xsNF9w0G9YsJsvaK0T775otH2dhf1CLZMD9RikOLbR46vsjTk4vMrMQUiz7bNoxw1fZxLt22js3rhxgd7KNcLhAELo7Ob3GoVlstO8tKbS79UZRQb4bMLdQ5cnKOZw+e4pkDpzh4YpZ2O2a47HPZ2j6uGa8xUQuy1EW+CvTkcmi/emyR/fNN7Wh1WmH/y0Iz/UJPZ0M9l/j2y/V4vlcM6NWEYs9zGQhLjrO5XHB/umXMWyqey80bB+xrtgwxXPZ1agXXyWBmKUo4uNBmz3SdvVMrnFxqExpLIfAYGagwMlBhbLDCUK1CtVykWHDx8jEGSWIIw4TlZpuFlRazCw2m5+vMrzRptWMCR7GuVmLHWJXtw2U2DgTUPIc4hcRaHGCuFcvDJ5fk0VN13UoNgeJzrch+uGXM0VywmjnBw55n+W4Qju8iE4IeTSjkQZsAarDov9Yq+08Soy4dKXvctHHAvGrDACNl38nGQYOrs3sChEZYCBMml0OOL7Y5ttBkthGx1Epox4bYCCYzEt22c0dpfEcReJpa0WOkWmB9rcjEQJHxasBAwcXN0IgkX+OsLMy3E/OtyWUePbXiLLQTfC3PIfzJQjv9cg+yNXKCdyQ/4rt0N73vxa0M/Zz4hfx1OWdIVHAZqBSDN6fGvj2xsnmw6HPtupp5xfoaGwZKuuQ5qtMurpTC0xrXzVpMUiOEqaWdWsLEkFghtd31Z7haETiKwNUErsbNF4okxpIkOcPytvR2auXkUts+MbXC06cbzlKY4GiOukr/xVIUfS5NWeiccy75MavRbsz/pbcy7N2n26MFQY/L6gBR2XHWFAvuHUbkzjA1V5Q8hy1DZa5YU5VLxyp2fV9RlQNHKZQy0lkHn7mo2lE4SuPozqr9jDkmL9IbY0lFumWC7K7bIo0wlcmVSJ6fbeo9cw11dLFNM7X4Wj3jKbmnHtp7ImOmcqGxPa5l1CP93/X7C38vb2ere4jf0YaORggQF1yGS4F/rYjcHqVyE4qBiu+wtlpg82CJrUMls7G/yHDFp+K7quBqtJMPnFfZfKWcAWLz8mSaikSpoR4bmavHnFhuc2ih5RxfbHO6GdOMUoAlXzsPWC1faUbx42nKbH5uqkfi4x7CR3yP7in8vb6hc682dDa3x04owHjgFkrOOg9nlxV5RWLkEoMMO0qVC65DreDSX/IYLPrUii4Vz5Wir3EdLWSYrtqJoR6lajk0LLZjlsKYemgIU4u1tqWVmnWU2uNp9VCUmifC2JxMVmf8Sw++pz1E/55I/feTAb3a4PVogps/B/lzZ7psAriBw0gh8DY6wkUW2WqtrE0twxYGBSogAUo5Kp+zks2jEwMqUoqG1iy4MKeVOq0ddViEA60oORIZZnOCevk5JbmkR/lz2iP5Cd/DO2l/vxnQm8jzeuDIy5nh9hhvp6eX0gKOC8UgcCqedqpKSxmhrEQCdN7ZZ0lFqQhFU6xqJtbUo8g00oyQnRn+Ts++wx6Cpz2MiPPX5vtFkO83A+ipL3s9zHB7pNLr+dvtOUfhHJPoz9qvOsdr6SFy2iPZSY/EJz3vy/ebGH+TD92jAZ15Cm6PtPZuGnpvRvCCcz9zslK2mXNsnYl9SY8G2L8pAvxNM+BseHLOYoI+i/j6LCk/mwGcxQDbA2W9xDffT5i50OP/BX8ifSPF/pWOAAAAAElFTkSuQmCC",
	rE = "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",
	rR = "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",
	rH = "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",
	rC = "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",
	rP = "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",
	bK = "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",
	bA = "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",
	bE = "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",
	bR = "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",
	bH = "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",
	bC = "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",
	rBlank = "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",
	bBlank = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAA0W0lEQVR42u29eZhd11nm+1tr7b3PXPMkqUrzLFuSLU+y4zEOdogzkAT6Ag0PYWgIdAeaJtyGCzcNPTA8aegO0KRJA2ZIOgkJIQNxnMRJjO1YtiwrtjUPJZWk0lCDajjTntZa948z1D6nqmwrcRLoS/nZPlU6097f+33vN6614Z9/vqs/4v/Ac7b/DMBrd24C7pa1Px+3gHkVAhaAhLvr1/Z44z32nwF45R9ZE/jjFtCLTlaAMVbeccdbc1ejsudI6wDERsQ9bi586qlPl6UUxtqX/WxTB/KfAWgTjE5q6Z6HHspePHppq44q28MwvC6K4g061sPa6l5rbAFrU4BTf3kshAiQoqikmlZKXVCuM5py04czXupwfnjD8SOP/02p9brvVv8YwBDfXcEjGpougOENu3b4QXSv75fvD4LoBm30aikV6UyafL5AR0cH+XyBXD5PKp1GKQew6DjG9wPK5RKlYpHi/Bzlchnfr2K0Rip5wfPSz2fSmS+nU+5XLpx+4XDCSFQdePP/FwDqnF674A07bhqZm6+8s1opvzMI/FuldFR3Tw+r16xl4+bNrF+/Ua8aWW17+wbI53MilUoJqZSQUiKFqJG7tWit0VrbIAhsab5kp6cnGb9wToyePqlOnzzJ+XNjzM5cxWitvZT3bCab/URHIfeJ0SMHzi11Xv8nAtCi8as27by1Uqr8bLlUfptFdAwODbFz9w3cuveOePPW7WJgcFCk0ymppARrEBgEtuZhRc0hiAZn2RoIBrAWLAJra+/QxlCt+ubKlcv2+NEj9vn9+5yXXniBiSuXAIq5XPZTGS/9wYtjh57+bljEdwoA1RD8yg07bq+Uw/eWy8W3eV6a63ft4r43PBDffOte0dfXLx1XCWE0SlgcJXCVQiqBFPWgSDROvCZ+2xZ82roHNnWriGJDrC2xBYsijGI7MTlhnt//jP3alx91Dh96iSgIyORyn/Gyqd+dHD38VP0THSD+pw6AbISA/SM7Nhgd/7/FUvFHvVSK2++40z70tneY63bukpl0WmAiXAUp18F1JAhZ03YpkEqhpEJKURdyTeLJaEeI2uVYLMYYtDYYrdHGNIGJY40fxYSxxeJQrlTs4UMvmUc++yn5zNNPiSgIyOULf6WU8xuT5w+fXgiFv33WIL4TWj8wsuMXSuX592ltum7be4f9v/7lj5kdO3cqR0mkjcikXFKuU1NwIXAdB8epBTi+H1AslZibKzJfKlIslqlWfcIwRBuDBZSUeJ5LJp0mn8/RUSjQ2VEgn8+RSqUQQBTHxHGMtTWrCcOYShARW0kYaQ6/+KL+5Mf+Wj737D4hpZzL5vK/MXX+yO+3X8s/FQAcIO5bv22TrsZ/XCwWX79m7Tp+4l+9O779rnscz1FIG5PPejiOwlpwXQfPc9GxZvrqDBcuXubchXGuTEwxMztHpVIlimOMMYg6/9fVHupCxVqElLiOQzaboauzg8GBPoZXrmDVyhX09nShlEMQhGgdI4QgijWlSkBkJH4Y8fUnvqY//PCfqvPnxsjn819RafXuqTPHTny7KEl8Gz5PAnpwZNsPlKrVD+o47n7L970j/tF3/ZTq6e0V6IBCNoXrOlhr8TwXz3WZmZ3jxKlRjp88zfnxS8zNF7HGkk6n6Ows0NPdRXdXJx2FAtlshpTn4ShVSwK0JggCypUq88USs3NzXJ2ZZX6+RNX3kUJQKOQZXrmCLZs2sHH9Wro6O4niiCCMkEIQxTHz5QCNw+TkpP3oX/25/sLnPuMoR83kMpmfuXL+6MfrlvBqsvHvCgCNz7L9Izt+c35+7te7e7r5+V/8ZX3XffcrEwfkUopsJo0xFs9zSHkeFy9PcPCFQxw+doLJqWmshZ7uLtaMrGL92hGGVw7R29NNPpfFcx2Ukq1OlwV/YK1FG0MYxZRKFaZnapZ0duwC5y9c5OrsLAB9vT1s27KJ3ddvZ3BwgCiMCKMIKSXVasB8NcKgePJrj+k/+aP/rmZnZygU8v9p8vyxX3+t/YJ4DZ2tAZy+4a1/Njc39yPbd1yn/+9f+w9y7fr1wkY+XYUsUgqEEOSyGSanr/L1fc/xwqGjXJ2dJZvJsHH9GnZdt41N69fS19uN5zpYYwhjTRjFBHE9qjEWY2yTzwUCKUBJgasErqPwHIXjKIQQhFHM9NVZTo2e5dDR44yePU+lUqWrq5Prt2/h1ptvpK+nh0rVx1qDtTAzX0YLlzOnT9sPvP+/mOPHjqqOjo6/nrpw7F11KpKvBQjiNYt01qxJ9UTpT8zPz7/pnvvui37pV37dzeVypJShkM9gjCWTSmGt5evPHuCpffuZmJwmn8uy67pt3HrzDWxYO0Im5RHHNQdZ9mPKkSbSNWELIXCkQMlaWNpwAcbWAImNJda13xEWVwoyriSXckh7Lo5SVIOIs+fOs//5Fzh89ASlcoW+3h723ryHm2/ajZQS3w9QSlIsVSkHhvlikT/8vd+JnnricbdQ6Pj7guu/c2xsLHgtLEG8FgBu377dvTJnPjM3N/vAm9/69ujn3/vvXYGhkHbIpD2MtRRyOS5cvMTnHn2M4ydHUUqyc/tWXn/37WxcvwZHCap+yHw1Yr4aEWqLpyTZlEPWU6RciSMb+cDS9ecaBVlibfBjQyWIqQQxYWxwlKDgKQpph1TKIzaWM2Pn+YennuHw0RNordm4YS0Pvv5eVq4colyu1MAIQmaKAVGs+eAf/H70xUc+6+YLhS+u6HLefOTIkehbBUG9Bg7Xaq/nk3Ozc2/6vnf+QPQL7/33LiaiK58i5bk1ysll2Lf/IB/95Gc5d/4iK4cG+P63vpE3P/h6Bvq6CYKQK3M+l+d8gtjQmXUZ6kzTV0hTSDt4jkLIWh5s6+mXtWDqR+N3Wz8tKQUpV5JPOXRlXfJpFwHM+TEzlYgwjnEFDPT1cN32rfT1dnP5yiRnxi5w7MQp0imPtWtGiKIYpRRpTxFEETfddruan5uNDr/04uYIb2e1OP2xRAnjOw3A3Q6M6b7hrR+cm5v/4e996C3RL/7yr7jWRHTlMyglcZTC9Vw+/fkv8fkvfgXfD9h7825+7IfeydZN64njkMm5KuOzPtbCUFeaFV0ZcimnVuexjdLCQhIsRI3zhagdiMbvyYRswTJqeYIgm3Lozrp4jmK+GjNdiTA6Jq0Eq4dXsX3rZsqVKmfPnefYiVNUqz5bNm2oZ9aWdMrF9wN233Sbmpq8Eh07cmR7z8Cqwcr81GfrsjDfQQDuduDxeGBk+7+dm5/7f27be0f0K+/7TVdg6MylUaqWGFngIx//FE8+/RypVIq3v/kB3vnWN5JLp5gvVzl3tYofGVb1ZFnRlcFzFNo0HCsISVPQIiFokWjXNP4W9T9EHSlRR0LUSxgNS0k5kq6sR8qRTJcj5vwYB0Mhl+b6HdtIp9OcOXuOU6Nnmbo6w7Ytm5BKYa0l7bkEYcTum25VZ06diMbOnrm1e2DVfGX+wNe/WRDUNwfamB5cs+OeYrH44TVr1urf/O33O5lMWhSyLo6jcF0XazR/8ZFPcOAbh+jp7uTH/+X3c9fttxBHIRNFn4uzPj25FGv6cqQcVYtqACkaDlYgkDVtb/9PNKpBohWMpqUkzaEOWqJ4Z6wl5Ui6sx7aGC7PhVhrSSnYuGEdgwP9nBo9y+iZMa5MTLJj62aUqiWMniuJtGXn7pvkgf379MzV6Qc6B1c/XpndfyZRyPu2ASABVq++vqtYrTzqeamu3/it32VkZI1MO5aU56KUQgp4+MOf4PkXDzHY38e7f+KH2LljK9VqlQszPvPVmPUDebrzNQdtEQgpkEIuopWljoamN1/btAAWUZFI/j8ZOdV9ST7tkk8prhRDqpEmJQyrVq5g9cgwJ06fYfTsOSanptm5YysIkEIihUV5GbFh0xaefPwrMgrC+4b6hv9ibm7Cr3+Z/XYCYFSu639VKuU73/2efxvffd/rFXFAPpsGIJNO8eGP/x37nvsG/X29/NxP/ShbNq6jUqlyZqqKFLB5qICjanQjZULjWyhlCfpJNoubYCSEvwBFU/NJWoVNPlsHwtSqrj05j9lKxEw1JqMM/f19rF09zLETpxk9e45iscTO67YTxzGu6xBHIT39QyLlpeJn9z3VjaOGq8XpTyYKkK85AArQg+t2PDQ/N/9br7vrnvhnfu7nHR35dOYzWGvpKOT53KOP8cWvPkFnR4Gf/ckfYfvm9VQqVUYnK2RTDusH8vWYrRatNAWdEHgtYZPL8P+ChSQFKRYYpxWEZsxmE5VT0RLKNZx1d9alEmqmShEZZRjo62XliiEOHzvO6bNjSCnYvmUzfhCQTnlUqhXWbdoqz4yejsdGR3f3Da55rjw3cfxaqEhdS7w/fNtt6eLlmc/k84XuX/0P/1F0dXWKXNpFICgUchx84RAf+9vPoqTkx3/4+7nlxp1UKlVOT1UopB3W9uWIjW1xpu1ClmKB2xcfCXqq84xYIvxZeC5JQgucZBsg2EQxwwq0sXRlXfzIMFWKyCrLiqFBOjoKvHT4GKNnzjE40M/IqpUEYYjnOESxZs3aDTz1xFfxq9XbBnq2fmh+/kL8WluAAkxKdPxSqVT8/h9910/qe+67X6FDUikPz/OYm5vnf/3lR5mZmeOt33s/b3rwPvxqlbPTFdKuYt1AnsjYuoBByBrvi7rApVhwqLXoh0WRT0tPRogWZyvaNLt1mkKw2CPYOhiiqatCUAMh41AOYmarMVnHsGb1CEEYcuTYSS5cvMh127eSyWQA0HFER3efiKJQHzywv0+lKFWLU0+8WiuQr1L7zYrNe/pKpeJ712/YaB9629tVFFTJpGulBc91+NTnvsC5C+Psum4bb3voAeIw4GI9vl/fnyfSdkGTZTKiEQjZEPyCBUhkawyUcM4knTIL1mCbFtKaD5CwCJEIl4SttTdFwpIkgthYRnoyWGCiGBGFAW+8/162b93MhfFLfO6RL+M4DsZYctk0Vod8zxvfolavXWcrlcp7V2ze01f38+I1AOBuBdiwXHpPHOued/yLH9Ld3V3CdWrsmc9lOfDCSzz1zPN0d3Xxg9//FtKew3QxYLYasXGwgLam3ssViQimVYgyEdmIBRNoc8ILbnYh/LSLqAqxOOpp9gyS0VGCvZoWJG0zb1jTm2HO18xWIjzX4fseeoCuzk6eff4bvPDSYbKZDNZC2nPo7ukWb3rL27XWcU9YLv2bmvbfrb5VAAQ8rtfv2dNZLpd/esOmTfbue18vo9DHc12UVFSrPp/7wmNUqlXeeP/dbFq/hnLFZ3zGZ21fHiVrGW1Dg2UjOmnG5qIZWjaqpUKCrB+NZCzJ6QtgLFjGQggqaJF0MgRtUr5oRYDF52NtrdM23J3m8nxIueqzbs1q7rvrdqq+z6Nf/lqt1yAlKc/D6ojb77xHrlm33lbK5Z9ev2dPZ33WSXwLANS0vzRR+cE41gMPfu9DpqOjo96atWSzab7+7AGOHj/NpvVr+Z777iQKA8ZnAzqyLt1ZF20tQopWrRMs0EvS+baFocnoRiYcNgKsWHCuydcjksJeoj4h6p1jm6Qm0WzyJ8HWxtKZdiikFVfqVHT36/aybvUIJ0+N8uyBg2TSacDiKklHZ6e87/4HjDZmsDRR+cFGJeRbAOBxba0V5XLlJwcHB+3d976eIPARQqAch1K5zGOPP4Wxhgfvv5ve7g5mywGlIGKkJ0vUiHjsQokgGbeTdLQsUFEtIZNNWkoqUSvvJ71cokxRd7DNr7EsHSk1R1panXoyioqtZagzTSXUzFUCujoL3HPXHRhr+Yen9lEql1FKIaQkCgNue93d9Pb120q18hO2pgH6mwVAAXb1hhv3BGFw4y17b2dgaEjFUYQxlmw6zYFvHObk6bNsXL+WvbfcgB8EXJoLGOxI4zqyRj1tpYIFzW4voiWiIpGIguQCRbWA0CzKJXvDi4vsNjHK0uyiCdGCQLvvSEZP1oKrBL15j8lSjO/73HTD9axds5rTZ87xwqEjpNMpjLEYo+kfGFS799xMEIR71mzYc+MrWcHLAFCbLi76pXe6rifuvPteba1t8nQURTy5bz9BGHH3HbfS3VFgphQQactAZ5pYG2RC5ELYhWg+UUJomH0y020PwUQy0UrM/rS/wTZf0AhLLULYZpm66cBt+/ta0WviU/ddsbb05lwiY5mrRHTm8+y9ZQ9hFLFv//OEYQxC1CwBuO32O7XruqJYLb4zKctrBOBx/b73vU8GlepDwyMjbNm2Q4ZB3emkUoyOnefIsROsGOznlj27iKKIqWJIb96rO17RSsG2pTiTJJVF/nBJGNpeZJOWlIhklpDsggEkKavtfGwyimozV0utC9eddblaiYiiiN07dzDQ18vxE6cYO3cBz3WRUhJFIRs3b5VDK1fhV/yH3ve+9zUGj68JAAnYP/+bR7ZGUbR1x3U76erqklrXPsd1HQ584xBXr86y67ptrBoaYL7iU40M/YUUWttE2di2UINoq1aJNiEsdbQFKy0RjW3/kLZewMIX2dbn2lBp6ohoA6g+7qVNrVThx5ZiNWBooI8d2zYzMzvHwUOHcRynTlmGzs4uuWXrduI42vbwJz6zpf6V8hoAqC2KKBeLd0nlqN037okbl+goRdX3eXLfcyhHsWf39ThKcrUckfEUKVdhkhfd1lBhqfTwFfLFZRin1YkuspZlgGgS0mIrE8nzFq1dIGMtnhJkHMlcNUZJyfU7tiGVYt+zB/GDAEfJWgAhBduv3x1LpVRptnJXUqavEoDHAYgC//ZCocCGTVuI4wghBJ7ncfHSFV46cpyeri62bFpPEIbMV2O6c1495gfxKgTb3s99pVfZ5iyo5RoxbIIgWCJLpn0JjWife6FROurIOBQDTRhGbFy/ls6ODo4cP8GlyxN4roeQAq1j1q3fQC5fIIrC25MyfbUUFFtrRRAEuwdXrKB/YEDGca3/nPJcTo2eZXJqmqGhQQb6eyhVAmJj6ci4aGsSF9Qah9uGNreqJKYu2HYQGv/WeJ9NWIRtF5ttfU2rl2m1psYMUfP9Yik0RNtzNSvIpRSxsZT9gL7eHgYG+pmcusqZsTHceg/cxDF9/QOyf2CQMAhvsNaK5abq5HKVz+tve/2AjvW6lauGyWazwmhT02wpOHnqDCaOWbd2NWnPY96PcZTEc0R9XmcZDbOt2tgQRPOxIfD6sTByuNCITzKJXUr9G5/3KsxvMRgvYzrUGv+eqk1nlIIYz3UYGV6FjjWnR882Q2drLZlsVgytWIHWeu36628bWG4KRS4HyszVubUW8sMjq61yHAEWKSVhGHH23AUcz2PDutUYYygHMVlPLsnRTc22rf9qWx5pzvgvCCVxJKTdAKrVBtoEaBcAesVBf5EEo1V5bIvV2qYxp11FJTQYY1m7egTXczl34SJRFDcnuB2lxIqVwxYohKXq2uXkvWwYGviVNVJKBoeGTOPilJKUKxUuXZmgkM+zasUQYRjhR4aMp9rc2wJjJ0Mam+ARs8gKGgJe+G9BoxcoylqaizEW6vksT+x2AYhFPmRJa7WLwlKbACntSoLYEIQRKwYHyOdzXJmYpFKuoKRqUm7/wKARUhLoaM01hKG1pEHreLXjuPT1DVhjapVVRymKxTIzs3P1gdlOgigmiA1pt9FYty1cb237ddqF1SwkqcW28n2S0xuUlBR6Gy0l37+YlhYrwaJQdykY2ixCNGlIEMS1GdTawHCeubl5iuUyjlK11ZzW0t3bZx3HQet49XIJ2RIADNhao8EMOK5LvlDA1hc5SKkolkpUKtXa/H02SxhrIm1wlFww9caJtwnfYjFYTJvXbAiPNh/QPFp8SMIXtFtGq+0sIdpW5WApuklyVxJYu3AOjpJEsSGKNdlsho5CgUq1SqlcRtaHh6015HN5HMdFx3F/UravioKs1T2u65LJZOuzliClpFKtEoRhbVo55RHHGmvrH2SWsO76xZimY2URrTR+N0kqSgi9wcFJa0muCWiJjOwCECYZLdllwtYkNy1mzDanUvt+Uf/uWBs8zyWXzRKEIdVqrVIAojZan8nguC7W2p7l5OwsD4BNSylrMz71qxOC2soUrUmlUigp8U3czFeMtc2Vi8kQU9YGT+phqU2UMWsfKhJTzhb7MtycpJ82jW6jJZJj67SCtCgiWyoyaqG3hdcZa5olEGMtjlKkUh5aG8IwSowBWFzXQUqJtTZzzQBgrSelRMjW1masNbb+xQ2uazxtsGBF3axsokiZCDUalXdhF2LtFkCWitbsotDT0uoTFgvSLpPELY6gFoNJawjVtOLaGEtTuWwjOFHNpbIkCoZCKqSQYPGuAYBRWa9ha2sM1ugWTWkMT2ljFsrNTe5sTV6sTRTbGily/bXCigUQRFu6+TIxfDJZaxF+i/bbljC0hRaTEm6JohJAJP0ObRSZgLOh7Y1lU1LKxGcKrDF1i7G6TbavwgKE0NoYojhupubGWtx61a+2zkoj63USbSxKLpyobDFG2xaeNgipBoJoNESsban5s1TS1SLUJLUkhN6WMrfQUoNiREt00Op0m47XNC3EWNP84IYRSAlaG4IwRErRXHZVn7Ekrq9pQwh9DRYwJ2vdGCN0HFOtVGotRVtDOpNJ43kulUoFPwhxXAesRWsLTkPDRNN6G4IW9VZgrTvWsAabLEu21OOXy6ZZpPULXN+iyYmQ1LJEtGRaLaYZEJilchPT/C5BrVVpLThSEkQRlUoVz/PIpNMYa5ozrn61io5jVDM+nHs1iVhUH2CwKooiyuUiQkgsNbTzuSzZTIa5YolKxcetL5QLYrMobmhRsUSYkox+GtENLc5v6SMZCWEXMmDbtkh7qRIGbY54keOl/ftZlJM03tkYsXGUpFqtUiyVyKTT5HJZdN1HCgSVSpkojhDCqJqso1eTB4wBSGW1E8cR01NTohZa1RxwIZ+ns6PA3Nw8M3NzuI5CSfCjuC3ctK2alOBTFtV/EhnwUqWIJUoTi7Jn28bli0oY7VHUYl5rBZfmdSSBEgL8SKMkuI7D7FyR+fkiHR0FCvl8M0gRUjJzdVroOEZZ49ZkPfbqi3HSxtoaw+TERFN1dKzJ5bIM9vcxXyxx6fIEjlJ4SlDy45aSQDLCaI332x6tXQxEWzkiycvJHIIWWlla+C1V1iV8SQsttdSeWn1K0o9UI4OnBI6juDIxSbFUZqCvl2w2g4518zOnpiatMQZpY30txbj6ioYwFMIyfuEcuv5+bQwpz2NkZBVhEDI6dh6EIOspSkHc1H7bng1buwgEFmmyXQKMxWWJhfpQ62t5BeEvnyskKqLWtmTaC+WNhK+wlkqoybi1aHDs/DhBEDC8agWeV8sHaqUczeWL40gs1oQhtI13vGImHEdFVwounL9ApVpBSNlcwrlx3RqElBw/cZogjCikHfxIE0a6JghjWzTULgWCtUtSyrLlCNvGzSzOkBfVh9qEb1sjz7byB4sVIfn6+muj2BLGhnxKEUYxJ0+PIqVk/do1LYmaX61y8eJFHAXEwfy19oStjYMZVwkuX7rI1MQESjlYC2EUsWH9Oro6Ozh28jQTUzPk0x4SmKtGzeSstY6zBAi8kgNeuiSR1NZFgl/CIS8SflvzZ0HDbRt4ie+pn48UUApihIBc2mPq6iynTp+hq7OD9evWEIVR7XVKMT09xcSVS7hKYONoZrnkZjkAhNX6iis1c3Oz4syZ0yjHrUU7QcDI8ErWrRnh3IWLHD81SjrlkfckU6WwmZiYJWhnaUtYEALtjjYJSFuhrVXjbWvNaFnNbytNtISeyxQBm6XsWuRztRKRcwXplMfJ0TNcuHiJ1SPDDK9ciR+EGKNxlMP5sbMU5+eFi0YbfeVamvIGUBrGhQ7RcSQPvfhCU1uiWFPI5di1czvVSpV9+5/HWEF3zmW+EhJEteKcMTUqYikHbJcuQZuksJdrziz1GlpzALuc8NsSO2saBTu75PckfY2wEMaWkh/TlXGwCJ57/gUqlSo7r9tGPpcliqN6SV5w7MhL6DiSwoRYyzjLrKxfDgAnNM64jYMg5Uhx+KUXbbE4X5tatpY4jrl1zw0UCjmefvZ5Lk9M0ZVNoaRgshigarsb1lawJ2PzpRwwyTCy3QEvRmBRryBhJbBU5bS1VvSyZe9ltL82kFbTfiUFndkUE1PT7D/wDQqFPDfdsIso1vWqsaBcKnLsyGHrOUKYOAhC44zXk95XD0A1ji9bE11KOzB29ow9dfIErudhgUq1ytbNm9i2ZROnzpxl33MHSaXS9OccLs/66PpFGGOaQCymI9tCGYvC0HYfQrvmtzvuZDctGQ3ZRbmCqQcKpnme9cclP982rXOiGNCbVaRSKfY//yKjZ8+xZdMGtmzaSKVaxRqD67icHT3N+XPnbFqBNdGlahxfvhYAGhn3rDUcd22AX63aZ7/+FEJIjKk1InK5DPfcuRejDZ//4lcoVqr05FMYa5mc95ENK2gcS3E/7W3JZWjFsrgJs1TeYBO95SWioaWEv0jQpvXfjLFIAVdLEcZaerIe5arPl77yOMYY7rz9NrLZDFEUobVGSMnz+/cR+FXr2AAMx4G55RbvyZfppIYGcdDGVdKetPuefpLp6SmkVICgUqly1x17WbdmhAMHX2Lf/ufJZTMMFlzOXa2imxdpahdsFsJTm4i3ac+Al4r1lyhJYJdxyAln3p6oNc7BtGl2c6uDNoozCQDH53wGcrWNoPY//wIHXzzEmtXD3Ln3FiqVau17pGRmZobn9u8j5QpLXMUgngdCltlnaDkANOBEiGetjskooy6cP8/+fU/jpdIYo/GDkMH+Pr7n9fdQqfp8/G8/R7Hi05f3UALOX63g1Gfsja1TUZ2SFjXgW4Bo0MErlyRoi5ha+r3t5YmET1r4DtNKRW1AG2txJFycDXCEoDfnUfYDPvXZR6j6Pvffcyf9/f34QUAcazwvzTeee4aL4xfIKK2sjokQ++v0o68FgBjwSlUOG+y4MoFwlDRffOSzVCqV5khsuVrle7/nPjauX8MzB77BFx97nEwmy0hXikuzPkU/Bmql6kZoWgNhMRCmTft4uZLEEn6gPY9Iar1pCDtBKzVrSGp+q+Br3T1LJdBcLgas7HDJZLM89rUnee7gC2xYu4YH7r+XSqXSpC3fr/LVLz+KFMJI7QsD46VqeBjw6jJ91T3h+tKacNJa+SSxbzvyOXvk0Evsf6ZmBdoYgiBkoL+Xd7z1TVhr+cv//UnOX7xMZy7NYMHl+OUSwiaEkPAHDaGYJTJg2sLJ5csSrVFQ0iE3vy/5vcmNnixt1tBGT3X+OTVZYSDv0plLM35pgo/+zd9hjeVtD72R/r5eqr5PHMd4qTQHn3uWY0cPk0t7ljiw1oongEkS+6VeCwAasJEWX9BxJFwRC+V4fPoTH6VarTY3UJovlnjjG+7llj27OTV6lg/9xf8GqRgseLgKTlwp4dQbFwvav2AFrdRkEzM/9lUerfV+syTltWr2IotolE8SFuIqwehUBVfCYN4FqXj4wx/j9NkxbrpxF99z393MzxebFhwEAY985m+RQqJMIKzRIjL2CwlK19e6TlgBGbSech3xFinoyveNmFMnjooVK4fZuuM6ojCoz4umWLt6mKefPcCRoyfo7+th53XbyUjNhbkAbSw9Oa++ZKndDttq+C1Nd1h+Ltq2jTm2RT1LVVwb/2Zq4zHN59pCUkcJxmd8Ziox63tS5Ap5PvfIl/nrj/8tXZ2d/OK//ml6erqp+gFRFJFKZ3n8sS/xyGc/RUdnlxHVCWl0NFapxr+ta9Tj1x3xNQEggYyG+bTnriD2b810D5nYCHn65FFuv/NeMulMc1Ji9cgqHMfhmecOcujoCa7btoXVIyvJKcOZaR8lBJ0Zl1gbFu9n0TbdlqxsWpbxActMMCTHVFoirCXAaHO+DeFfmQsYnwvY2Juio5DnxUNH+a9/8D+pVn3e9SM/yJ2338bs3Dymvm/pzMwM//MD7yeKDWmpjalOS23lX5Uj/fd1B1xZbjj3ldaxOoCHcicd4n8hwO1asZGxU8dEHGtuu+NOwjDAcRz8IGDXdduYmJziGy8e5vCxE9xy040M9HSTc+F0faOOrqxLbGzbvEKyWdJWzn4ZP2CWGfA1i4Z9XwmMBdq5NBdwYdZnQ2+KznyWCxev8J9+978xPn6ZB+6/lx/74R9grljEmNpoYiqV4SMPf4iDB56hu2fAmtIlYaKgWjH21+LYzAARUF1uRFW9wki9ArJxHF9Jp7zNxi9uz/auNG46L186+Axr1m9i3YaNRGFYm38xhptv3MWJU6c5dOQ4x46fYu+te+jpLJD3LGemfcK4Rkc60W1qH55qr1Ril6gNYZdoH7YX/JYqPbAow7VYHCk4d7XKlfma5nfmMkzPzPGbv/P7HDtxkht37+Tfvedn0NoQRTFhGJHKZHn26Sf58MMfotDVh7KhMaXLUlv16VI1+gvArWt/8HI8/0qzww6gpHQuKmF+wMaB6h7ZTnFmUhw59CK33H4n+UIeW3d8qbTHTTfs5MXDRzl89DhHj5/m5ptuoK+7kw7XcnEuZKYc0pPzkLK2QUbrPGYrDbXE+3aZcnV7e5O2upNdugtnDLVJDms5MVGmFGg29KbpyGeZnJ7hN3/n93nx0GE2b9zAr77358llc1SqVeJYI6RicnKCD7z/PxOFIYWOHhvPnsPEQeRr88uRthMJ7Y+/WQAaviAXaT2eSXtrdXX++lS+x3QMjMjzp48yfuE8d9x1H9ZalJREcUxnRwd7du/kpSPHOHT0OC8dOsr1O7axcmiAgmsoBppzV6vNLSWbCVLbqOHimn9iXsou3Utervzcyvl1flUwW4k4fqVMWknW9nh0FPKMjl3gP/7O7/PS4WNsXL+OX3vvL9Df10uxVEbr2sbgFssf/NffZvTUcXoHhrHVWaNLl1Vs1d8U/egv6rF/ua799psFoLG4TAGeNeKE58h3ROWrqa7hbXiptDjy4gGqlQq37r2TMAxxlCIMI3p6urh5z26OnzjFoaPHefbANxhetYKN69dRcC1KCMau+pSCmHzKwVMC00iM2pvptq0vYJawhGZCx+JhgHbBSwhjw5npCleKASsLLis6U2TzBb7+7AH+y/s/wOkzZ9m2ZTO/9su/wODAAPPFEsZYoigmlc7w8If+mCe++iX6BlbhOq4Npk8JY/R8NTS/EBtTqgu+ulz0cy0W0AxJY2Mm054rbeTfZXRselZfJ9Ehzz/7NI7rsXvPTQS+j+M4hGFEd2cnd9x2MxcuXuLw0eN8/Znn0MawfftWuvMZCp6lFMScn6ltV5lxFSklmtMVxtqlC3As0SlrmxVqCLyRcdd21q0JfnzW59xVn5QSrO1O0dNZ28foI3/zd/zRn/w5U1PT7L3lZn7l3/0buru7KZZqwg/DkEw2xyc/9mH+7uMfpqd3gGy+h+DqWWP9WRkZ9XvlMPpCgvv9V1of8moAaFiBBHJ+pF/IpLzXxaXplV6223QPrRdxUOKZr/8D2VyB63ffSOD7KKWIophsNs09d+wljqO6JRzkxKlRhodXsXrVSjoziqwjmK1GXJwNKIUxSgpSTm2X3GQUZAytXbOWbLb2fLIUIQW13oS1FH3N+IzP+KwPwHCny4quDJlMliPHT/N7f/gnfObzj2KB73vL9/Ked/8krudSLldrwg9CMrk8n/3UJ/jIw39CR2c3+a5B4sq0iWbGlEYdnK0Ev5YIO19R+6/FAhoguIAWgiOOlG8LihNOvn8NHT1DIqgW2ffk10ilM1y/60bCIEDKWvka4PbbbmZk5QpOnxnjhZeO8NS+/czPFxkZGWaov5eejCLrQDXUXCkGTBZDKqHGWIsSoERjy2ISq+BbN/OT9U1ALBDFhnk/5koxZHzWZ6YS4TmwssNlZXeWQj7LlcmrfOTjn+J/fOhhjh4/xerhVfzcT/0Y73zbm6n6Pn4QomNNFMWkszk+87cf56/+7IPkC5109gyBjmz1yjGMNVU/0j8baXuxnvG+Ku2/FgAMC/eAyUTajqdSXlXEwb1BaUZ3DG2S+c4eQr/E0098lVhrdt1408KUmBD4QcDWTRvYe8tNhGHIydOj7HvuIM889zylcpX+vn6G+nvpzafoSklcaalGmqvliIlSyHQ5ZKYSUfRjSmFMJdRUwtr6tJKvmavGXC2HTBQDrsyHTJRCSn6EEtCbdVjVlWaoK08mneLilSk+/feP8ocfepivPvEUUkoeeP09/OK//ml2bN/K7Nw8sa4J3liL43p8/MMP89G/+lMKHV109gwhpKJy+Yi2UVmFVvznkh9/PuF4/Vej/a+4QcASYOWALNABhN259PuVCd+RG9oUD2y+3YmCMpfGjjNx6QJveOOb+cl3v4dcLksUhbU9dawlnUqRSnk8d/AFPvF3n+P5b7yE7wesXr2KO/fewp2338aWTevoLOTBWvwwpOpHVMIYPzKEurZJt04kag3td4TAcwRpR5LxnNqdOTwXEMyVypw4OcqT+57lqaefZez8OOlUiht2Xcfb3/om9uzeSRCEtc6WhTAIcT2PSrXKw3/yR3z1S4/Q3TtAZ/cAQrmULx+N4/lLToz65Ew5+KW68Ofr2l/mVd5x41o37/bqIOSBDJDqyaf+VOjo5s7Vu3TvuhuUDn0mxk8zPnaK7dfv4t3v+SU2btqMX63gOApVnyXN57PEseaZ/c/zhS99hYMvHWZuvkhHIc+WjRu4Ydd1XL99K2vXDNPb3U0m7aGkXKjl1J20qM8LysRWxtpYqn7A1ZlZzp47z6Ejxzn4wiFOnBplvliko1Bg1/XbefD+e7nlphtwlMN8sYQ2pnE7LNKZHKOnTvKh//HfOH7kJfqHVlHo6APlUpk4pYPpUWWE89zVcvDjiYinVBd++GoFeq0AiLrgs0ABcBzH6e9Myb/E6g3da/fonjXXKxNHzE6Nc+7UEXL5PD/8rn/FGx58E0oKoijEc2sLmqWS5LNZ4jjmyPETPPH1Zzhw8EXOXbiI7/tkMhkG+/sYXrWSkeEVrBwapLenh0KhRiXKccCC1jFV32e+WGJ6eoZLVya4MH6R8+MXmZicolKpkk6nGBlexZ7dO3nd3lvYtmUTjuNQLJZrY+TWEkYRrluz1Me++Agf+8s/o1wuMbhyNZlcFwhFZWpU+5MnlUGengvCH41jJuuJVjHhfO23C4AGFWUTIJBSam0+o/5MGD3StfZG3bNmpxLWUC7OMH7mKHMz09x6x1380I/8BBs2byYKA4wxuI6DELXlr9lMBqUU01dnOHbiFC8ePsKx46e4cPESM7OzBGEE1uLUb/DjOk5zQZzRpnmTnri+niGVcunq7GR41Qq2bNrIzh3b2Lp5E7093cQ6plyuENXnOOM4RkqF43mcOXWKj334z9n/9JMUOrroGxzBTWUwVlCZPK2rkyeVFfJCqarfFWh9ti6ThvArXOPNfr7Z+we4bSCYbEptzLjqg+h4Tdfqnbpn3Y1KSoEOA6YujTE+doJsNseDb/4+HnzorQwOragBoTXKUfWVN+B5Hul0CikElWqVickpLl6+wvjFy0xMTHJ1ZpZiqYTvB8T13VscpUinU+TzOXq7uxno72PFiiFWrRikv6+XbDaLqd3QjSAMm70CrTVSKVw3xeTEZR79+8/wxc9/hkq5zOCK1RS6+hDKwRhD6fIJ7U+fVhZ1rujrnwm1PlkPTJLCj/gmKOWb/UnVAcjUQbAppVbn0+4HMMG2/OBG3b9pr3LcFGColua4NHaCySsXGFqxije88S3cdd8bWLFiRW3SIgpr1iBVc+M+Rzm4rovrOnX+rw296lgT6xijDba+etNRNf9S2zRJoI0mjCLCMKqvVLFYY5pLq1zXQ0rJ5cuXePJrj/HlRz/HlUsX6ekbpHdgGDeVAQtxHFIcP6SD2XFlhXO05MfvCbQeSwi/+koFt28XAKINhDwgHOjuyKV+S5jw7lTHgBnc8jqR6ugTot6BKs5McOncSWamr9A/MMTtd93L7Xfey4ZNm0inM+g4qo14Y5beurixl1xiDVNjFUuj52wTbUWTSMwcx0UpB9/3GR09xdNPfJV9Tz7O5MQVOrp66B9aTSbX2VxYGJSv2rlzL1hdnZVGOI/Pl4NfjeFqneNLbcK332kAGu9P10FI10FwANWdS79H2ugnpPLo3XCT7lq1VdWEV5sdLc5OcOXCKFcnLpFKp9m8dQc33rKX63fdwIpVw+RyudrOI/WopDaZvUQzp2XnlIVVl0LK2t336isYy+UyF8cvcOSlFzjw7NOcOn4E3/fp6umnb3CYTL6rtvTUWIzVlCfO6OKlo8qaCI3zpzNl/wN1fo/rwvcTCZf9VgT4rf7IhCUkwQgLGe9BT9hfwerBbN9q07/xZjId/dIaU19RaKmW5pieOM/k5fNUy0Uy2Rwjq9eycfNWNmzeyvDIGnr7+snl83ieh1LOwmZ/LTum2Ob9I8MwoFwqcXV6ivPnxhg9dZxTx49y4fwYlXKZTDZHT/9KunoGSWVy9TKGBiRBedrMXThEMHdZWqmuhJrfLlbDR+oheFLoDc3/rt7Ep90SMonHHBCklFqdS7s/L0z4Jul4dA5v172rr5dupkNgdG0TQKnQcUi5OMPs1GVmpi5TKs5itCaVTtHZ2U13Ty/dPb10dveQzxdIpdM4jgvUopjA9ymViszPzjAzc5Wr05PMz80R+FWkVGTznXT29NPR3U8m21GzDK1rlCUkUbVo5y+fMOWJ08roCCvcvy/70X8PtD5XV7BynXL8xKN9LQTHawhCKgFCqg6CAGwh493vCvszwsRbnUyBruFtunvVNuFlOyW1tbTIOmUYrQmDKtXSLOXiLKX5WaqVIoFfJY5CjI7rdJRcVSuRysFxXLx0hkw2Ty7fSTbfSTpbwPVStdFKHRPruLlgJazOm+KV07Z05ZSKgzJWqOORFX9crIaPJepgjbp+Q/jBayH81xqAZHSUToDQACQEurpyqbcqq3/QGr3aTecpDG20XSs2m2zXgJSOK6g7ayklSjoIKevbIBiM0RgdY+qaSwIEISVSKIRSzXsPWFu7o6rRcX0Ve03oOg6tPz9lildOy/L0mIiDMgh1PhbqI3Pl4NPAbIJyqgnh+99stPOdBKDRzE+C0PARCggdxxnIpdQDyuq3Y+It0vHIdA5SGFhrCv3rbLrQLR03Vd+jeGGksrEaXUhVX3tcG7lvzBlZUwfJmEWbPMWhb4PSrClfPS9KU+dkUJxE6wiEOq6F+lTJjx/VWl+pC14nOD4p/H/0N/Ncyjm3H+n6cxHQVch4N7uSB9HxrWC6lZsilesh2z1EtmuFznT042ULwkllUMoVsqbhorkBLI3Q02CNtUbHxHFo46BCWClavzhFZfayqs5NEJZnMHGIRcygnGciw6PFavhsXePdukP1E4JPHt+Wewp/u2/oLBLW4CWOBhiqrlXKU2pVOuXeJK2+Fat3CmtWCSGEclycVBYnlcPLFGq/exmU41mhnBoAcYyOQ6HDKlFQIfKLxH6FOKxgdISpjS6PW6FeNELt84PoQKj1eGMIuf7YEHSYOPzlZjr/qQCQtAav7XATYLiJoWCllOpJue6IK+xWIexGjF4rrBkE22ktOSGW3uPCQiygDHLOCjGBlGPWypOR4XgQx2Na66sJoYu6FTaEHrUJP+Q7cF/57xQAyUKemxB643ASgDiJ+VTTpDLHyXpSFqSUeWltXkhSIOuvNbE1BEaIkjGmFBpTJI6TcbpMNJ/ihMDj+mOUACPi23T37H8MALQD0Q6CU3/OaftbtC0eWWqrt0U30kgMxsaJI/l31Hbo77QgvlsAJKnJWeJQiUMmHhttUdl2/jbROm1s1GISVqQTR7zEYb5bAvhuA5A8D5nQ/nYA2oUvXmZ4oB2EpQDQvMa3Jv9mf/4/yn/n+F09ufcAAAAASUVORK5CYII=",
	bP = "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",
}

local BTN_IMG_B64 = {
	medallion = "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",
	undo = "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",
	hint = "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",
	flip = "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",
	theme = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAYAAABXAvmHAAAEr0lEQVR42u1YvW8cRRT/vZk9X+Lj7ESIKCFtsERFcalSxaGlD11Ekw7yFziOJco0RMpHA0gUlAgQSDTo6OICSxAESCgQjFGwUOL4bF+8t7PzfhS7R84ot58XGYSfNJrR7c2895v3PcABHdAB/adJ8v5A0uyrgCL6/9UAyUMA5vZZxp9EJBz3MRhnNqnq5pT4NvkNFMk3uUnQKC8jeAXAnRGZ8gEMabPfN+3DrSEoQQX5vfcUESb7c+2dySR/89p83M/0wUwAWw+3bOtki0MAAmEJ06QIZKphBcWRCwBEscJAQIBbD7dsZQB7/URQVBCSCKxIOIiiW++9+2l/e2cAI0aIsRcg1hqqDjqnOy+dO3v2TBQrjTG5/IIC9rhnLgZAKAKJYx9fevOt26rxdsor6xQDYHthcUlfnT97hgRJiKsNYMw6b48CmGo2o6tXr338/kcfPjrUbBrb7489on3iVLDx2/rg/PnXZwG8IcYoE1BVokCSvFZX73fCiAwjcnegHK7zxu6AGisZRtwgOZM6aCZPGyR3+WCjd4Ekw4gujMi7q/c7WQk1E6FLb7POWFvrBQDk8uXLJvWhp44by8sNABIOBhYj+/PIFPEBpqexwpiZmSUAXrlyJRPr3HYnXRvu4esm6AMo4QOsuLcs38JRqMypoxqokY0nBGB0Ic9eAzpRDbiRm2C525uUBlxdJx69SpJQBfMGOZwVACStg4Tk2NFuJ9+9H9EzJ2BCOixsAFgrMFKkCYI0GoDSmMjBpUVanjgOAH5ZexATgE7CB9yIOkWAcDeKCDoSki2PsBEAzktfA31+c5MBZoFeL0MQAxsrvOz22lrC9ApFIVXVmZYxN6/f+uLmjWvL1tqWc25sq2cMBAp/7Pjxw598/uWybWPK9YF2I9NUBRZE0G7uhAQpwQTDqCEEsI1gbfXez98BmAbgcypYVZG2NeaItWiqJlrM52fgfXEVSFZH9uPd+51jx098DSButxA8eLh74eQLrQ+sDeB9nNWYpA6v7Y0+frUWR+O4eCAWedI8/bn+x+mXT724Mq4jK1xKEEBveycgKdev325kRZSFhQVDUr5f6zUSf4EM5yJjNAzXCqP/3GytSeqWuU5mXTOse9pJHfRMKT+Mcm+GLJ1Z+WRUehGoVcw5wGtiul4B78ty78HrLEQBr5rbEzyt6HJ184D3yd3H3sKVRdAD4ucUIgbelwUghSBkA3AOLg1pzgO+gh3FXgExcJ4oLP+oBur2A16T8OEV0JIIegCmlRBlck4FALV8wDnA+wRA7AGnMN1uNwC+Crrd7th9Kysr0u12ORUY65WAZ3JOFQ3UMiEAsRLCRAOx8zvz8/MxgLjg48DGD78PCGFyTiUAtaKQg/cESROGiuah6XPf3HssoDZEjB+fSSExwTurYUvIJukra6CeCQFwid2b7Z0Q0+0jF4NALhYJ6M00iz/u74IuTsuWMnmNk9AAoMo0qAn6/b6W680EEFiBgGClRObqaiBOwmhaDaHMQ+0QK2u8T1R7G007KLy9eGm9YeUd7CM5z/VRmYoiHHaRRwG8hv2lzwA8GpGplIpkcXHR7qf0S0tLvuYb2QEd0AH9m+kvj4RO70nyJzMAAAAASUVORK5CYII=",
	new = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAYAAABXAvmHAAAEgklEQVR42u1YT2gcVRj/fW8mWydNNq3USzysGPAQjGhp7MGDCvYgeAulFlF7qOBRyM1L48XiIRe9FGywGgpNS1paCrlIbY61pVjRHKSKHgxVScj+yc5m5r338zCzdZtkdzbJjN3A/uBjl3nvfe/7/773gC666KKLxwnJijFJ55GNRMyusQpJaedbGnAzEFxExGrymFgcBQAqXBKRGZIKAEWEnWp5BwBCwwmuQ2g4sVlodZLwCgCqVRZCw9AY6kAzCDQDY6hDw7BaZaFxbhpQaRcE6cGQq+BqCwHQA6BHW4ir4EoPhtIuHm4GScXIyI3eiX7isc5N4kZvsEFYZliy3eySosn/lKHSZqgbZG6kxrFd4YFNcgC7KoT+pwhqX4G4drdKRIckajoKyyYeUPFB5rC1WygiNjUFSKo2GBoAWA1YaeYBS1Tips6ktGeyAiRFROzyMgteP57Vuqn0jgMYrfFS6ADkf94iIaEFtMYrZZ+99bmbCuQCfhm/icgf8d7cdjtdt0LR5yd7XIw7LvYmFXMLwPcBkQbTSxRGnpdc9gjAaKyuaUwOeHIqyRPSqjETEbNS5bEBDxfKNcBaGCYoHbWjUNzkOwmblNACUCk4/U8ARR9v7+uVmbos2zsHLI5bwGpjNQSOAKoVARuFb8gDlbhe4BiL0AIWFsd3nsQq2pvcQj3nzuqvtTayhUrmlOiBq1cu31OAUo5ytDY0xrYma1lXdj0ZaxPXa22oHOUoQF29cvnejtoMpRQAHJmavjhf9APft2SNrWlVk0tlcqmyjsrRWNJ635JFP/Cnpi/OAzgSy6C2U4UEAD3PG/R9/+ih0cODBw+9PEAb323XsXSUK6Kw9vwLB595/8S7b/k+KBLxJ0HPg3x9bvr6Tz/e/Z0We4zV3FC+AIgS3r3zffHO7VuLnudd8n1/sS7Ldl4lBADz+fxQqVQ6DKA3IRyr77x38sWz574cL5UtHaUEiEIn36/k5IkPJs9/c/aHmE+rQ6qaz+dvlUqlX1sJ326PLgColMLY2JjXbNLw8LCzsLBgPp088+rg00/OVSqwIg/bCtvXB7X45/KbH49/OF+f24zX7Oysb61FkvBbuWQkMqqfmv/4fC3n4rvVirUiEitAu7dPqUDj9ac8udnOCdvOnltp5tiGwgqAqdUgjgcYYyEideVgjEKt9nC9SgghtluM3a1X6YQLjQZCA4SGiOUHSYQmGku7y07/PqA1jHFh7KMKGIMNGnSkAjUAjgFMY9dEQptorOMV0BrQBtDrPKBNJg7I4kqpoY0LbSxUVIRgaaFNNtf61F4lJiaipJy7NrNULFVAKAlCbYJQG0JJsVTB3LWZpca5nQaJ+5YDpz+fvnF/mfx5MaL7y+TpL6ZvADgQz0ntkSvVl2KSKBQKdvbCV87aGld7+/fpv/968OD81Jmbn5366HqhULi9srKSahyl/dwnAJjL5Z4LguANAPXWw8/lct8GQfBLuyfsYw0lABgZGdnv5fOjXj4/OjIysj8jg2WrRMbeztwi0sCfnR42XXSxW/Ev27wPmtA/XzMAAAAASUVORK5CYII=",
	home = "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",
	play = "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",
}

local assetCache = {}
do
	local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local b64lookup = {}
	for i = 1, #b64chars do b64lookup[string.byte(b64chars, i)] = i - 1 end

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
			if b3 and b3 ~= 61 then table.insert(out, string.char(bit32.band(bit32.rshift(n, 8), 255))) end
			if b4 and b4 ~= 61 then table.insert(out, string.char(bit32.band(n, 255))) end
			idx += 4
		end
		return table.concat(out)
	end

	function FN.getAsset(prefix, tbl, key)
		local ck = prefix .. "_" .. key
		if assetCache[ck] ~= nil then return assetCache[ck] end
		local getA = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
		if not getA or type(writefile) ~= "function" then assetCache[ck] = false; return false end
		local b64 = tbl[key]
		if not b64 then assetCache[ck] = false; return false end
		local fname = "CoTuong_v10_" .. ck .. ".png"
		local okW = pcall(function()
			if type(isfile) ~= "function" or not isfile(fname) then writefile(fname, FN.b64Decode(b64)) end
		end)
		if not okW then assetCache[ck] = false; return false end
		local okA, id = pcall(getA, fname)
		if okA and type(id) == "string" and #id > 0 then assetCache[ck] = id; return id end
		assetCache[ck] = false
		return false
	end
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

	local innerRim = Instance.new("UIStroke")
	innerRim.Color = Color3.fromRGB(255, 255, 255)
	innerRim.Transparency = 0.76
	innerRim.Thickness = 1.2
	innerRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	innerRim.Parent = face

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

	local iconAsset = opts.Icon and FN.getAsset("ic", BTN_IMG_B64, opts.Icon) or false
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

	btn.MouseEnter:Connect(function() innerRim.Transparency = 0.52 end)
	btn.MouseButton1Down:Connect(function() face.Position = UDim2.fromOffset(0, math.max(1, depth - 1)) end)
	local function resetP() face.Position = UDim2.fromOffset(0, 0); innerRim.Transparency = 0.76 end
	btn.MouseButton1Up:Connect(resetP)
	btn.MouseLeave:Connect(resetP)

	return btn, lbl, face, st
end

function FN.buildPieceVisual(parent, pieceCode, size, zBase)
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(size, size)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = zBase
	root.Parent = parent

	local isRed = (string.sub(pieceCode, 1, 1) == "r")
	local kind = string.sub(pieceCode, 2, 2)
	local useVi = (saveState.PieceStyle == "vi")

	if useVi then
		local blankKey = isRed and "rBlank" or "bBlank"
		local blankId = FN.getAsset("pc", PIECE_IMG_B64, blankKey)
		if blankId then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.fromScale(1, 1)
			img.BackgroundTransparency = 1
			img.Image = blankId
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = zBase + 1
			img.Parent = root
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(0.84, 0.84)
			lbl.Position = UDim2.fromScale(0.5, 0.47)
			lbl.AnchorPoint = Vector2.new(0.5, 0.5)
			lbl.BackgroundTransparency = 1
			lbl.Text = PIECE_NAME_VI[kind] or kind
			lbl.TextColor3 = isRed and Color3.fromRGB(184, 16, 22) or Color3.fromRGB(16, 28, 46)
			lbl.Font = Enum.Font.GothamBlack
			lbl.TextScaled = true
			lbl.ZIndex = zBase + 2
			lbl.Parent = root
			local c = Instance.new("UITextSizeConstraint")
			c.MaxTextSize = math.max(8, math.floor(size * 0.30))
			c.MinTextSize = 6
			c.Parent = lbl
			return root
		end
	else
		local assetId = FN.getAsset("pc", PIECE_IMG_B64, pieceCode)
		if assetId then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.fromScale(1, 1)
			img.BackgroundTransparency = 1
			img.Image = assetId
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = zBase + 1
			img.Parent = root
			return root
		end
	end

	-- Du phong quan co 2D tron neu moi truong khong ho tro getcustomasset
	local isRed = (string.sub(pieceCode, 1, 1) == "r")
	local disc = Instance.new("Frame")
	disc.Size = UDim2.fromScale(0.92, 0.92)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.BackgroundColor3 = isRed and Color3.fromRGB(248, 232, 198) or Color3.fromRGB(224, 234, 244)
	disc.BorderSizePixel = 0
	disc.ZIndex = zBase + 1
	disc.Parent = root
	addCorner(disc, 99)
	addStroke(disc, isRed and Color3.fromRGB(184, 24, 28) or Color3.fromRGB(22, 36, 56), 2.2)

	local ch = Instance.new("TextLabel")
	ch.Size = UDim2.fromScale(1, 1)
	ch.BackgroundTransparency = 1
	ch.Text = PIECE_CHAR[pieceCode] or "?"
	ch.TextColor3 = isRed and Color3.fromRGB(186, 18, 24) or Color3.fromRGB(18, 30, 48)
	ch.Font = THEME.FontBold
	ch.TextSize = math.max(10, math.floor(size * 0.54))
	ch.ZIndex = zBase + 2
	ch.Parent = disc
	return root
end

-- ============================================================
-- ENGINE CO TUONG CHUAN QUOC TE (9x10, LO MAT TUONG, CAN CHAN MA, NGOI PHAO)
-- ============================================================
local G = {
	board = {},
	turn = "r",
	halfmove = 0,
	selected = nil,
	legalMoves = {},
	lastMove = nil,
	hintMove = nil,
	history = {},
	notations = {},
	capturedR = {}, -- quan Den ma Do an duoc
	capturedB = {}, -- quan Do ma Den an duoc
	over = false,
	resultText = "",
	aiThinking = false,
	timeR = 0,
	timeB = 0,
	flipped = false,
	active = false,
	posCounts = {},
	isPuzzle = false,
	puzzleIdx = 1,
	puzzleStep = 1,
}

local PUZZLES = {
	{
		Title = "Bạch Kiểm Tướng (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {5,9,"rR"}, {1,6,"bK"}, {2,6,"bP"} },
		Steps = { { fr=5, fc=9, tr=1, tc=9 } },
	},
	{
		Title = "Song Xe khóa cung (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {2,1,"rR"}, {8,2,"rR"}, {1,6,"bK"} },
		Steps = { { fr=8, fc=2, tr=1, tc=2 } },
	},
	{
		Title = "Trùng Pháo sát cục (1 nước)",
		Side = "r",
		Pieces = { {10,4,"rK"}, {6,5,"rC"}, {8,1,"rC"}, {1,5,"bK"}, {1,4,"bA"}, {1,6,"bA"}, {2,5,"bA"} },
		Steps = { { fr=8, fc=1, tr=8, tc=5 } },
	},
	{
		Title = "Thiết Môn Thuyên (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {3,3,"rH"}, {4,4,"rR"}, {1,5,"bK"}, {2,5,"bA"}, {1,6,"bA"} },
		Steps = { { fr=4, fc=4, tr=1, tc=4 } },
	},
	{
		Title = "Mã Hậu Pháo (1 nước)",
		Side = "r",
		Pieces = { {10,4,"rK"}, {3,5,"rH"}, {6,1,"rC"}, {1,5,"bK"} },
		Steps = { { fr=6, fc=1, tr=6, tc=5 } },
	},
	{
		Title = "Ngọa Tào Mã + Xe (1 nước)",
		Side = "r",
		Pieces = { {10,4,"rK"}, {3,7,"rH"}, {4,1,"rR"}, {1,5,"bK"}, {2,5,"bP"} },
		Steps = { { fr=4, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Xe Mã khóa góc cung (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {3,6,"rH"}, {5,1,"rR"}, {1,4,"bK"}, {2,4,"bP"} },
		Steps = { { fr=5, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Tốt nhập cung phối hợp Xe (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {2,5,"rP"}, {5,1,"rR"}, {1,6,"bK"}, {2,6,"bP"} },
		Steps = { { fr=5, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Pháo Tốt đánh thẳng mặt (1 nước)",
		Side = "r",
		Pieces = { {10,4,"rK"}, {3,5,"rP"}, {7,2,"rC"}, {1,5,"bK"}, {1,4,"bP"}, {1,6,"bP"} },
		Steps = { { fr=7, fc=2, tr=7, tc=5 } },
	},
	{
		Title = "Quải Giác Mã chiếu bí (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {4,5,"rH"}, {1,4,"bK"}, {2,4,"bP"} },
		Steps = { { fr=4, fc=5, tr=3, tc=3 } },
	},
	{
		Title = "Pháo đáy ngang sát cục (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {5,1,"rC"}, {1,3,"rP"}, {1,6,"bK"}, {2,6,"bP"} },
		Steps = { { fr=5, fc=1, tr=1, tc=1 } },
	},
	{
		Title = "Tốt áp cung phối hợp Xe (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {3,6,"rP"}, {5,6,"rR"}, {1,6,"bK"}, {1,5,"bP"} },
		Steps = { { fr=3, fc=6, tr=2, tc=6 } },
	},
	{
		Title = "Mã nhảy chiếu rút Xe (1 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {2,4,"rH"}, {6,4,"rR"}, {1,4,"bK"} },
		Steps = { { fr=2, fc=4, tr=4, tc=3 } },
	},
	{
		Title = "Thí Xe phá Sĩ chiếu bí (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {3,4,"rR"}, {5,4,"rR"}, {1,6,"bK"}, {2,5,"bA"}, {2,6,"bP"} },
		Steps = { { fr=3, fc=4, tr=1, tc=4, reply = { fr=2, fc=5, tr=1, tc=4 } }, { fr=5, fc=4, tr=1, tc=4 } },
	},
	{
		Title = "Song Xe bậc thang (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {4,1,"rR"}, {6,2,"rR"}, {1,6,"bK"}, {3,6,"bP"} },
		Steps = { { fr=4, fc=1, tr=1, tc=1, reply = { fr=1, fc=6, tr=2, tc=6 } }, { fr=6, fc=2, tr=2, tc=2 } },
	},
	{
		Title = "Thí Xe mở đường Trùng Pháo (2 nước)",
		Side = "r",
		Pieces = { {10,4,"rK"}, {3,5,"rR"}, {6,5,"rC"}, {8,1,"rC"}, {1,5,"bK"}, {1,4,"bA"}, {1,6,"bA"}, {2,6,"bP"} },
		Steps = { { fr=3, fc=5, tr=2, tc=5, reply = { fr=1, fc=5, tr=2, tc=5 } }, { fr=8, fc=1, tr=8, tc=5 } },
	},
	{
		Title = "Song Xe ép cung cánh phải (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {4,9,"rR"}, {6,8,"rR"}, {1,6,"bK"}, {3,6,"bP"} },
		Steps = { { fr=4, fc=9, tr=1, tc=9, reply = { fr=1, fc=6, tr=2, tc=6 } }, { fr=6, fc=8, tr=2, tc=8 } },
	},
	{
		Title = "Thí Xe phá Sĩ cánh trái (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {3,6,"rR"}, {6,6,"rR"}, {1,4,"bK"}, {2,5,"bA"}, {2,4,"bP"} },
		Steps = { { fr=3, fc=6, tr=1, tc=6, reply = { fr=2, fc=5, tr=1, tc=6 } }, { fr=6, fc=6, tr=1, tc=6 } },
	},
	{
		Title = "Pháo Xe đánh sập hàng đáy (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {4,4,"rR"}, {7,4,"rR"}, {2,3,"rP"}, {1,4,"bK"}, {2,4,"bP"}, {1,5,"bA"} },
		Steps = { { fr=4, fc=4, tr=2, tc=4, reply = { fr=1, fc=5, tr=2, tc=4 } }, { fr=7, fc=4, tr=2, tc=4 } },
	},
	{
		Title = "Xe Mã phối hợp sát cục (2 nước)",
		Side = "r",
		Pieces = { {10,5,"rK"}, {4,8,"rR"}, {4,6,"rH"}, {1,6,"bK"}, {3,6,"bP"} },
		Steps = { { fr=4, fc=8, tr=1, tc=8, reply = { fr=1, fc=6, tr=2, tc=6 } }, { fr=4, fc=6, tr=3, tc=4 } },
	},
}

local function opp(s) return (s == "r") and "b" or "r" end
local function inBounds(r, c) return r >= 1 and r <= 10 and c >= 1 and c <= 9 end
local function inPalace(side, r, c)
	if c < 4 or c > 6 then return false end
	if side == "r" then return r >= 8 and r <= 10 else return r >= 1 and r <= 3 end
end

function FN.cloneBoard(b)
	local nb = {}
	for r = 1, 10 do
		nb[r] = {}
		for c = 1, 9 do nb[r][c] = b[r][c] end
	end
	return nb
end

function FN.generalsFacing(b)
	local rkr, rkc, bkr, bkc = nil, nil, nil, nil
	for r = 1, 3 do
		for c = 4, 6 do if b[r][c] == "bK" then bkr, bkc = r, c end end
	end
	for r = 8, 10 do
		for c = 4, 6 do if b[r][c] == "rK" then rkr, rkc = r, c end end
	end
	if not rkr or not bkr or rkc ~= bkc then return false end
	for r = bkr + 1, rkr - 1 do
		if b[r][rkc] ~= nil then return false end
	end
	return true
end

function FN.isInCheck(b, side)
	if FN.generalsFacing(b) then return true end
	local kr, kc = nil, nil
	local rMin, rMax = (side == "r") and 8 or 1, (side == "r") and 10 or 3
	for r = rMin, rMax do
		for c = 4, 6 do
			if b[r][c] == side .. "K" then kr, kc = r, c; break end
		end
		if kr then break end
	end
	if not kr then return true end
	local enemy = opp(side)

	-- Kiem tra Xe / Phao tren 4 huong truc giao
	for _, d in ipairs({ {-1,0}, {1,0}, {0,-1}, {0,1} }) do
		local dr, dc = d[1], d[2]
		local nr, nc = kr + dr, kc + dc
		local screen = false
		while inBounds(nr, nc) do
			local p = b[nr][nc]
			if p then
				if not screen then
					if p == enemy .. "R" then return true end
					screen = true
				else
					if p == enemy .. "C" then return true end
					break
				end
			end
			nr += dr; nc += dc
		end
	end

	-- Kiem tra Ma chieu (chu y chan Ma o o ke voi Ma)
	local hChecks = {
		{-2,-1,-1,-1}, {-2,1,-1,1}, {2,-1,1,-1}, {2,1,1,1},
		{-1,-2,-1,-1}, {1,-2,1,-1}, {-1,2,-1,1}, {1,2,1,1},
	}
	for _, hc in ipairs(hChecks) do
		local hr, hc2, lr, lc = kr + hc[1], kc + hc[2], kr + hc[3], kc + hc[4]
		if inBounds(hr, hc2) and b[hr][hc2] == enemy .. "H" and b[lr][lc] == nil then
			return true
		end
	end

	-- Kiem tra Tot chieu
	local pf = (side == "r") and -1 or 1 -- huong Tot dich tien toi Tuong minh
	if inBounds(kr + pf, kc) and b[kr + pf][kc] == enemy .. "P" then return true end
	if inBounds(kr, kc - 1) and b[kr][kc - 1] == enemy .. "P" then return true end
	if inBounds(kr, kc + 1) and b[kr][kc + 1] == enemy .. "P" then return true end

	return false
end

function FN.genLegalMovesForPiece(b, r, c)
	local p = b[r][c]
	if not p then return {} end
	local side = string.sub(p, 1, 1)
	local kind = string.sub(p, 2, 2)
	local pseudo = {}

	local function push(tr, tc)
		local dst = b[tr][tc]
		if not dst or string.sub(dst, 1, 1) ~= side then
			table.insert(pseudo, { fr = r, fc = c, tr = tr, tc = tc })
		end
	end

	if kind == "K" then
		for _, d in ipairs({ {-1,0}, {1,0}, {0,-1}, {0,1} }) do
			local nr, nc = r + d[1], c + d[2]
			if inPalace(side, nr, nc) then push(nr, nc) end
		end
	elseif kind == "A" then
		for _, d in ipairs({ {-1,-1}, {-1,1}, {1,-1}, {1,1} }) do
			local nr, nc = r + d[1], c + d[2]
			if inPalace(side, nr, nc) then push(nr, nc) end
		end
	elseif kind == "E" then
		for _, d in ipairs({ {-2,-2}, {-2,2}, {2,-2}, {2,2} }) do
			local nr, nc = r + d[1], c + d[2]
			if inBounds(nr, nc) and ((side == "r" and nr >= 6) or (side == "b" and nr <= 5)) then
				if b[r + d[1] / 2][c + d[2] / 2] == nil then push(nr, nc) end
			end
		end
	elseif kind == "H" then
		local hm = {
			{-1,0,-2,-1}, {-1,0,-2,1}, {1,0,2,-1}, {1,0,2,1},
			{0,-1,-1,-2}, {0,-1,1,-2}, {0,1,-1,2}, {0,1,1,2},
		}
		for _, m in ipairs(hm) do
			local lr, lc, nr, nc = r + m[1], c + m[2], r + m[3], c + m[4]
			if inBounds(nr, nc) and b[lr][lc] == nil then push(nr, nc) end
		end
	elseif kind == "R" then
		for _, d in ipairs({ {-1,0}, {1,0}, {0,-1}, {0,1} }) do
			local nr, nc = r + d[1], c + d[2]
			while inBounds(nr, nc) do
				if b[nr][nc] == nil then
					push(nr, nc)
				else
					push(nr, nc)
					break
				end
				nr += d[1]; nc += d[2]
			end
		end
	elseif kind == "C" then
		for _, d in ipairs({ {-1,0}, {1,0}, {0,-1}, {0,1} }) do
			local nr, nc = r + d[1], c + d[2]
			local jumped = false
			while inBounds(nr, nc) do
				if not jumped then
					if b[nr][nc] == nil then
						table.insert(pseudo, { fr = r, fc = c, tr = nr, tc = nc })
					else
						jumped = true
					end
				else
					if b[nr][nc] ~= nil then
						if string.sub(b[nr][nc], 1, 1) ~= side then
							table.insert(pseudo, { fr = r, fc = c, tr = nr, tc = nc })
						end
						break
					end
				end
				nr += d[1]; nc += d[2]
			end
		end
	elseif kind == "P" then
		local fwd = (side == "r") and -1 or 1
		if inBounds(r + fwd, c) then push(r + fwd, c) end
		local crossed = (side == "r" and r <= 5) or (side == "b" and r >= 6)
		if crossed then
			if inBounds(r, c - 1) then push(r, c - 1) end
			if inBounds(r, c + 1) then push(r, c + 1) end
		end
	end

	local legal = {}
	for _, mv in ipairs(pseudo) do
		local saved = b[mv.tr][mv.tc]
		b[mv.tr][mv.tc] = p
		b[mv.fr][mv.fc] = nil
		local ok = not FN.isInCheck(b, side)
		b[mv.fr][mv.fc] = p
		b[mv.tr][mv.tc] = saved
		if ok then table.insert(legal, mv) end
	end
	return legal
end

function FN.genAllLegalMoves(b, side)
	local all = {}
	for r = 1, 10 do
		for c = 1, 9 do
			local p = b[r][c]
			if p and string.sub(p, 1, 1) == side then
				local mvs = FN.genLegalMovesForPiece(b, r, c)
				for _, mv in ipairs(mvs) do table.insert(all, mv) end
			end
		end
	end
	return all
end

-- ============================================================
-- AI CO TUONG 5 CAP DO (DE / BINH THUONG / KHO 5-10% / SIEU KHO 0.1-0.5% / DIA NGUC 0%)
-- ============================================================
-- Sach khai cuoc Co Tuong kinh dien (Phao dau, Binh phong ma, Thuan phao, Tien nhan chi lo, Phi tuong)
local OPENING_BOOK = {
	[""] = { {8,8,8,5}, {8,2,8,5}, {10,8,8,7}, {7,7,6,7}, {10,7,8,5} },
	["P2.5"] = { {1,8,3,7}, {3,8,3,5}, {1,2,3,3}, {3,2,3,5} },
	["P8.5"] = { {1,2,3,3}, {3,2,3,5}, {1,8,3,7}, {3,8,3,5} },
	["M2+3"] = { {4,7,5,7}, {3,8,3,5}, {1,8,3,7} },
	["B3+1"] = { {4,3,5,3}, {3,8,3,7}, {1,8,3,7} },
	["T3+5"] = { {3,2,3,5}, {1,8,3,7}, {4,7,5,7} },
	["P2.5 M8+7"] = { {10,8,8,7}, {10,9,10,8} },
	["P2.5 M8+7 M2+3"] = { {1,9,1,8}, {4,7,5,7}, {1,2,3,3} },
	["P2.5 P8.5"] = { {10,8,8,7} },
	["P2.5 P8.5 M2+3"] = { {1,8,3,7} },
	["P8.5 M2+3"] = { {10,2,8,3}, {10,1,10,2} },
	["P8.5 P2.5"] = { {10,2,8,3} },
}

local aiSearch = {
	nodes = 0,
	deadline = 0,
	aborted = false,
	tt = {},
	ttCount = 0,
	killers = {},
}

function FN.boardKey(b, side)
	local t = { side }
	local idx = 2
	for r = 1, 10 do
		for c = 1, 9 do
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
	for r = 1, 10 do
		for c = 1, 9 do
			local p = b[r][c]
			if p then
				local side = string.sub(p, 1, 1)
				local kind = string.sub(p, 2, 2)
				local pr = (side == "r") and r or (11 - r)
				local val = PIECE_VAL[kind] or 0
				if kind == "P" then val += PST_P[pr][c]
				elseif kind == "H" then val += PST_H[pr][c]
				elseif kind == "R" then val += PST_R[pr][c]
				elseif kind == "C" then val += PST_C[pr][c]
				elseif kind == "A" and pr == 9 and c == 5 then val += 14
				elseif kind == "E" and pr == 8 and (c == 3 or c == 7) then val += 12
				end
				if side == "r" then score += val else score -= val end
			end
		end
	end
	return score
end

function FN.orderMoves(b, moves, pvKey, killerKey)
	local scores = {}
	for _, mv in ipairs(moves) do
		local mk = FN.moveKey(mv)
		if pvKey and mk == pvKey then
			scores[mv] = 100000
		else
			local s = 0
			local dst = b[mv.tr][mv.tc]
			local src = b[mv.fr][mv.fc]
			if dst then
				local tv = PIECE_VAL[string.sub(dst, 2, 2)] or 100
				local av = src and (PIECE_VAL[string.sub(src, 2, 2)] or 100) or 100
				s += 10000 + tv * 10 - av
			end
			if killerKey and mk == killerKey then s += 5000 end
			if mv.tc == 5 then s += 25 end
			scores[mv] = s
		end
	end
	table.sort(moves, function(a, cMv) return (scores[a] or 0) > (scores[cMv] or 0) end)
end

function FN.quiesce(b, side, alpha, beta, qDepth)
	aiSearch.nodes += 1
	if aiSearch.nodes % 300 == 0 then
		if os.clock() >= aiSearch.deadline then aiSearch.aborted = true; return alpha end
		task.wait()
	end
	local raw = FN.evaluateBoard(b)
	local standPat = (side == "r") and raw or -raw
	if standPat >= beta then return beta end
	if standPat > alpha then alpha = standPat end
	if qDepth <= 0 then return alpha end

	local all = FN.genAllLegalMoves(b, side)
	local caps = {}
	for _, mv in ipairs(all) do
		if b[mv.tr][mv.tc] ~= nil then table.insert(caps, mv) end
	end
	if #caps == 0 then return alpha end
	FN.orderMoves(b, caps, nil, nil)
	local nextSide = opp(side)
	for _, mv in ipairs(caps) do
		local dst = b[mv.tr][mv.tc]
		local gain = dst and (PIECE_VAL[string.sub(dst, 2, 2)] or 100) or 100
		if standPat + gain + 180 >= alpha then
			local p = b[mv.fr][mv.fc]
			b[mv.tr][mv.tc] = p; b[mv.fr][mv.fc] = nil
			local sc = -FN.quiesce(b, nextSide, -beta, -alpha, qDepth - 1)
			b[mv.fr][mv.fc] = p; b[mv.tr][mv.tc] = dst
			if aiSearch.aborted then return alpha end
			if sc >= beta then return beta end
			if sc > alpha then alpha = sc end
		end
	end
	return alpha
end

function FN.negamax(b, side, depth, alpha, beta, qDepth, ply)
	aiSearch.nodes += 1
	if aiSearch.nodes % 300 == 0 then
		if os.clock() >= aiSearch.deadline then aiSearch.aborted = true; return 0, nil end
		task.wait()
	end

	local origAlpha = alpha
	local bKey = FN.boardKey(b, side)
	local ttE = aiSearch.tt[bKey]
	local pvKey = nil
	if ttE then
		pvKey = ttE.bestKey
		if ttE.depth >= depth and ply > 0 then
			if ttE.flag == "EXACT" then return ttE.score, nil
			elseif ttE.flag == "LOWER" then if ttE.score > alpha then alpha = ttE.score end
			elseif ttE.flag == "UPPER" then if ttE.score < beta then beta = ttE.score end end
			if alpha >= beta then return ttE.score, nil end
		end
	end

	local moves = FN.genAllLegalMoves(b, side)
	if #moves == 0 then
		-- Trong Co Tuong: het nuoc di (khon bi) la THUA
		return -100000 + ply, nil
	end

	if depth <= 0 then
		if qDepth > 0 then return FN.quiesce(b, side, alpha, beta, qDepth), nil end
		local ev = FN.evaluateBoard(b)
		return (side == "r") and ev or -ev, nil
	end

	FN.orderMoves(b, moves, pvKey, aiSearch.killers[ply])
	local bestMove = moves[1]
	local bestVal = -999999
	local nextSide = opp(side)

	for _, mv in ipairs(moves) do
		local p = b[mv.fr][mv.fc]
		local dst = b[mv.tr][mv.tc]
		b[mv.tr][mv.tc] = p; b[mv.fr][mv.fc] = nil
		local sc = -FN.negamax(b, nextSide, depth - 1, -beta, -alpha, qDepth, ply + 1)
		b[mv.fr][mv.fc] = p; b[mv.tr][mv.tc] = dst
		if aiSearch.aborted then return bestVal, bestMove end
		if sc > bestVal then bestVal = sc; bestMove = mv end
		if sc > alpha then alpha = sc end
		if alpha >= beta then
			if dst == nil then aiSearch.killers[ply] = FN.moveKey(mv) end
			break
		end
	end

	if aiSearch.ttCount > 12000 then aiSearch.tt = {}; aiSearch.ttCount = 0 end
	local flag = "EXACT"
	if bestVal <= origAlpha then flag = "UPPER" elseif bestVal >= beta then flag = "LOWER" end
	if not aiSearch.tt[bKey] then aiSearch.ttCount += 1 end
	aiSearch.tt[bKey] = { depth = depth, score = bestVal, flag = flag, bestKey = bestMove and FN.moveKey(bestMove) or nil }
	return bestVal, bestMove
end

function FN.chooseBestMove(b, side, diff, notations)
	local moves = FN.genAllLegalMoves(b, side)
	if #moves == 0 then return nil end
	if #moves == 1 then return moves[1] end

	-- Sach khai cuoc chuan cho cap Kho / Sieu Kho / Dia Nguc
	if (diff == "hard" or diff == "master" or diff == "hell") and notations and #notations <= 4 then
		local hKey = table.concat(notations, " ")
		local book = OPENING_BOOK[hKey]
		if book and #book > 0 then
			local pk = book[math.random(1, #book)]
			for _, mv in ipairs(moves) do
				if mv.fr == pk[1] and mv.fc == pk[2] and mv.tr == pk[3] and mv.tc == pk[4] then
					return mv
				end
			end
		end
	end

	if diff == "easy" or diff == "normal" then
		aiSearch.nodes = 0
		aiSearch.deadline = os.clock() + ((diff == "easy") and 0.25 or 0.50)
		aiSearch.aborted = false
		aiSearch.killers = {}
		local nextSide = opp(side)
		local scored = {}
		for _, mv in ipairs(moves) do
			local p = b[mv.fr][mv.fc]
			local dst = b[mv.tr][mv.tc]
			b[mv.tr][mv.tc] = p; b[mv.fr][mv.fc] = nil
			local sc
			if diff == "easy" then
				local ev = FN.evaluateBoard(b)
				sc = (side == "r") and ev or -ev
			else
				sc = -FN.negamax(b, nextSide, 1, -999999, 999999, 1, 1)
			end
			b[mv.fr][mv.fc] = p; b[mv.tr][mv.tc] = dst
			local noise = (diff == "easy") and math.random(-55, 55) or math.random(-22, 22)
			table.insert(scored, { mv = mv, sc = sc + noise, raw = sc })
			if aiSearch.aborted then break end
		end
		table.sort(scored, function(a, cMv) return a.sc > cMv.sc end)
		if diff == "easy" then
			if #scored >= 3 and math.random(1, 100) <= 45 then
				return scored[math.random(2, math.min(#scored, 7))].mv
			elseif #scored >= 2 and math.random(1, 100) <= 35 then
				return scored[2].mv
			end
			return scored[1].mv
		else
			if #scored >= 3 and math.abs(scored[1].raw) < 90000 and math.random(1, 100) <= 30 then
				return scored[math.random(2, math.min(#scored, 4))].mv
			end
			return scored[1].mv
		end
	end

	local maxDepth, qDepth, budget = 3, 4, 1.35
	if diff == "master" then maxDepth, qDepth, budget = 4, 5, 2.30
	elseif diff == "hell" then maxDepth, qDepth, budget = 5, 6, 3.10 end

	aiSearch.nodes = 0
	aiSearch.deadline = os.clock() + budget
	aiSearch.aborted = false
	aiSearch.killers = {}

	local bestMove = moves[1]
	local secondMove = moves[2] or moves[1]
	local lastVal = 0
	for d = 1, maxDepth do
		aiSearch.aborted = false
		local val, mv = FN.negamax(b, side, d, -999999, 999999, qDepth, 0)
		if not aiSearch.aborted and mv then
			if mv ~= bestMove then secondMove = bestMove end
			bestMove = mv
			lastVal = val
			if math.abs(val) > 90000 then break end
		else
			break
		end
	end

	if #moves >= 2 and math.abs(lastVal) < 90000 then
		if diff == "hard" then
			if math.random(1, 100) <= math.random(5, 10) then
				FN.orderMoves(b, moves, FN.moveKey(bestMove), nil)
				return moves[(#moves >= 3 and math.random(1, 2) == 2) and 3 or 2]
			end
		elseif diff == "master" then
			if math.random(1, 1000) <= math.random(1, 5) then
				FN.orderMoves(b, moves, FN.moveKey(bestMove), nil)
				return (secondMove ~= bestMove) and secondMove or moves[2]
			end
		end
	end
	return bestMove
end

-- ============================================================
-- KHOI TAO GIAO DIEN FULL-SCREEN (SANH 2 COT + BAN CO 9x10)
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
addGradient(backdrop, Color3.fromRGB(28, 18, 36), Color3.fromRGB(10, 10, 20), 115)

local BASE_W, BASE_H = 840, 460
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(BASE_W, BASE_H)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 34)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 2
mainFrame.Parent = screenGui
addCorner(mainFrame, 16)
addStroke(mainFrame, Color3.fromRGB(196, 134, 72), 2.4)
addGradient(mainFrame, Color3.fromRGB(30, 24, 46), Color3.fromRGB(14, 14, 26), 110)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

function FN.applyScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min(vp.X / BASE_W, vp.Y / BASE_H), 0.45, 2.2)
end
FN.applyScale()

-- Nut menu noi 3D huy hieu Co Tuong
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.fromOffset(58, 58)
floatBtn.Position = UDim2.new(0, 14, 0.42, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(88, 22, 28)
floatBtn.BorderSizePixel = 0
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Visible = false
floatBtn.ZIndex = 100
floatBtn.Parent = screenGui
addCorner(floatBtn, 99)
do
	local med = FN.getAsset("ic", BTN_IMG_B64, "medallion")
	if med then
		floatBtn.BackgroundTransparency = 1
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = med
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 101
		img.Parent = floatBtn
	else
		addStroke(floatBtn, THEME.TextGold, 2.4)
		FN.buildPieceVisual(floatBtn, "rK", 46, 101)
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

-- TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, -16, 0, 42)
topBar.Position = UDim2.fromOffset(8, 6)
topBar.BackgroundColor3 = Color3.fromRGB(24, 22, 46)
topBar.BorderSizePixel = 0
topBar.ZIndex = 10
topBar.Parent = mainFrame
addCorner(topBar, 11)
addStroke(topBar, Color3.fromRGB(118, 92, 134), 1.6)

do
	local logoH = Instance.new("Frame")
	logoH.Size = UDim2.fromOffset(30, 30)
	logoH.Position = UDim2.fromOffset(8, 6)
	logoH.BackgroundColor3 = Color3.fromRGB(56, 22, 32)
	logoH.BorderSizePixel = 0
	logoH.ZIndex = 11
	logoH.Parent = topBar
	addCorner(logoH, 8)
	addStroke(logoH, THEME.TextGold, 1.3)
	FN.buildPieceVisual(logoH, "rK", 26, 12)
end

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.fromOffset(180, 42)
titleLbl.Position = UDim2.fromOffset(44, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "CỜ TƯỚNG"
titleLbl.TextColor3 = THEME.TextGold
titleLbl.Font = THEME.FontBold
titleLbl.TextSize = 15
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 11
titleLbl.Parent = topBar

local statusPill = Instance.new("TextLabel")
statusPill.Size = UDim2.fromOffset(244, 28)
statusPill.Position = UDim2.new(0.355, 0, 0.5, 0)
statusPill.AnchorPoint = Vector2.new(0.5, 0.5)
statusPill.BackgroundColor3 = Color3.fromRGB(16, 16, 34)
statusPill.BorderSizePixel = 0
statusPill.Text = "Sẵn sàng khai cuộc"
statusPill.TextColor3 = THEME.TextCyan
statusPill.Font = THEME.FontHead
statusPill.TextSize = 12
statusPill.ZIndex = 11
statusPill.Parent = topBar
addCorner(statusPill, 8)
addStroke(statusPill, Color3.fromRGB(82, 74, 118), 1.3)
UI.statusPill = statusPill

local styleToggleBtn, styleToggleLbl = makeArcadeBtn(topBar, (saveState.PieceStyle == "vi") and "Chữ: Việt" or "Chữ: Hán", UDim2.fromOffset(70, 28), UDim2.new(1, -318, 0, 7), Color3.fromRGB(162, 92, 208), Color3.fromRGB(94, 42, 138), 7, { TextSize = 9, ZIndex = 12, Depth = 3 })
UI.styleToggleLbl = styleToggleLbl

local evalToggleBtn, evalToggleLbl = makeArcadeBtn(topBar, "Ưu thế: BẬT", UDim2.fromOffset(88, 28), UDim2.new(1, -242, 0, 7), Color3.fromRGB(56, 124, 198), Color3.fromRGB(30, 68, 132), 7, { TextSize = 9, ZIndex = 12, Depth = 3 })
evalToggleBtn.Visible = false
UI.evalToggleBtn = evalToggleBtn
UI.evalToggleLbl = evalToggleLbl

local resignTopBtn = makeArcadeBtn(topBar, "Đầu hàng", UDim2.fromOffset(66, 28), UDim2.new(1, -148, 0, 7), Color3.fromRGB(186, 68, 76), Color3.fromRGB(118, 30, 38), 7, { TextSize = 9, ZIndex = 12, Depth = 3 })
resignTopBtn.Visible = false
UI.resignTopBtn = resignTopBtn

local minBtn = makeArcadeBtn(topBar, "-", UDim2.fromOffset(32, 30), UDim2.new(1, -76, 0, 6), Color3.fromRGB(74, 86, 128), Color3.fromRGB(44, 52, 82), 8, { TextSize = 16, ZIndex = 12, Depth = 3 })
local closeBtn = makeArcadeBtn(topBar, "X", UDim2.fromOffset(32, 30), UDim2.new(1, -38, 0, 6), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 8, { TextSize = 13, ZIndex = 12, Depth = 3 })

-- Toast
local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.fromOffset(400, 30)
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
-- TRANG SANH CHINH (2 COT CAN DOI: XEM TRUOC + CAI DAT)
-- ============================================================
local lobbyPage = Instance.new("Frame")
lobbyPage.Size = UDim2.new(1, -16, 1, -58)
lobbyPage.Position = UDim2.fromOffset(8, 52)
lobbyPage.BackgroundTransparency = 1
lobbyPage.ZIndex = 4
lobbyPage.Parent = mainFrame

local heroCard = Instance.new("Frame")
heroCard.Size = UDim2.fromOffset(274, 392)
heroCard.Position = UDim2.fromOffset(4, 4)
heroCard.BackgroundColor3 = Color3.fromRGB(24, 22, 46)
heroCard.BorderSizePixel = 0
heroCard.ZIndex = 5
heroCard.Parent = lobbyPage
addCorner(heroCard, 14)
addStroke(heroCard, THEME.TextGold, 1.8)
addGradient(heroCard, Color3.fromRGB(36, 28, 60), Color3.fromRGB(16, 16, 32), 110)

do
	local prevWrap = Instance.new("Frame")
	prevWrap.Size = UDim2.fromOffset(250, 128)
	prevWrap.Position = UDim2.fromOffset(12, 12)
	prevWrap.BackgroundColor3 = Color3.fromRGB(16, 16, 34)
	prevWrap.BorderSizePixel = 0
	prevWrap.ZIndex = 6
	prevWrap.Parent = heroCard
	addCorner(prevWrap, 11)
	addStroke(prevWrap, Color3.fromRGB(98, 82, 126), 1.5)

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
	miniBoard.BackgroundColor3 = Color3.fromRGB(218, 174, 114)
	miniBoard.BorderSizePixel = 0
	miniBoard.ZIndex = 7
	miniBoard.Parent = prevWrap
	addCorner(miniBoard, 7)
	addStroke(miniBoard, THEME.TextGold, 1.5)
	UI.miniBoard = miniBoard

	local riverStrip = Instance.new("TextLabel")
	riverStrip.Size = UDim2.new(1, -8, 0, 18)
	riverStrip.Position = UDim2.fromScale(0.5, 0.5)
	riverStrip.AnchorPoint = Vector2.new(0.5, 0.5)
	riverStrip.BackgroundTransparency = 1
	riverStrip.Text = "楚 河      漢 界"
	riverStrip.TextColor3 = Color3.fromRGB(116, 66, 32)
	riverStrip.Font = THEME.FontBold
	riverStrip.TextSize = 11
	riverStrip.ZIndex = 8
	riverStrip.Parent = miniBoard
	UI.miniRiver = riverStrip

	local demoPieces = {
		{ Code = "bR", X = 32,  Y = 23 }, { Code = "bK", X = 84,  Y = 23 }, { Code = "bC", X = 136, Y = 23 }, { Code = "bH", X = 184, Y = 23 },
		{ Code = "rH", X = 32,  Y = 69 }, { Code = "rC", X = 84,  Y = 69 }, { Code = "rK", X = 136, Y = 69 }, { Code = "rR", X = 184, Y = 69 },
	}
	for _, dp in ipairs(demoPieces) do
		local slot = Instance.new("Frame")
		slot.Size = UDim2.fromOffset(36, 36)
		slot.Position = UDim2.fromOffset(dp.X, dp.Y)
		slot.AnchorPoint = Vector2.new(0.5, 0.5)
		slot.BackgroundTransparency = 1
		slot.ZIndex = 9
		slot.Parent = miniBoard
		FN.buildPieceVisual(slot, dp.Code, 34, 10)
	end

	local statDefs = {
		{ Key = "statWin",  Label = "THẮNG", Col = THEME.TextGreen },
		{ Key = "statDraw", Label = "HÒA",   Col = THEME.TextGold  },
		{ Key = "statLoss", Label = "THUA",  Col = THEME.TextRed   },
	}
	for i, sd in ipairs(statDefs) do
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(78, 58)
		box.Position = UDim2.fromOffset(12 + (i - 1) * 86, 150)
		box.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
		box.BorderSizePixel = 0
		box.ZIndex = 6
		box.Parent = heroCard
		addCorner(box, 9)
		addStroke(box, Color3.fromRGB(72, 74, 118), 1.4)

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

	local sumBox = Instance.new("Frame")
	sumBox.Size = UDim2.fromOffset(250, 88)
	sumBox.Position = UDim2.fromOffset(12, 218)
	sumBox.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	sumBox.BorderSizePixel = 0
	sumBox.ZIndex = 6
	sumBox.Parent = heroCard
	addCorner(sumBox, 10)
	addStroke(sumBox, Color3.fromRGB(72, 74, 118), 1.4)
	UI.sumBox = sumBox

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
	sumTxt.LineHeight = 1.25
	sumTxt.TextWrapped = true
	sumTxt.TextXAlignment = Enum.TextXAlignment.Left
	sumTxt.TextYAlignment = Enum.TextYAlignment.Top
	sumTxt.ZIndex = 7
	sumTxt.Parent = sumBox
	UI.lobbySummary = sumTxt
end

local resumeBtn = makeArcadeBtn(heroCard, "CHƠI TIẾP VÁN CŨ", UDim2.fromOffset(250, 38), UDim2.fromOffset(12, 294), Color3.fromRGB(56, 154, 232), Color3.fromRGB(26, 86, 168), 11, { TextSize = 12, Font = THEME.FontBold, ZIndex = 8, Depth = 4, Stroke = 1.8, Icon = "play", IconSize = 15, IconPad = 26 })
resumeBtn.Visible = false
UI.resumeBtn = resumeBtn

local playBtn = makeArcadeBtn(heroCard, "BẮT ĐẦU VÁN CỜ", UDim2.fromOffset(250, 58), UDim2.fromOffset(12, 320), Color3.fromRGB(54, 214, 98), Color3.fromRGB(20, 140, 52), 13, { TextSize = 16, Font = THEME.FontBold, ZIndex = 8, Depth = 5, Stroke = 2.0, Icon = "play", IconSize = 20, IconPad = 24 })
UI.playBtn = playBtn

local lobbyCard = Instance.new("Frame")
lobbyCard.Size = UDim2.fromOffset(534, 392)
lobbyCard.Position = UDim2.fromOffset(286, 4)
lobbyCard.BackgroundColor3 = Color3.fromRGB(24, 22, 46)
lobbyCard.BorderSizePixel = 0
lobbyCard.ZIndex = 5
lobbyCard.Parent = lobbyPage
addCorner(lobbyCard, 14)
addStroke(lobbyCard, Color3.fromRGB(108, 88, 148), 1.8)
addGradient(lobbyCard, Color3.fromRGB(32, 26, 56), Color3.fromRGB(16, 16, 32), 90)

function FN.refreshLobbyPreview()
	local th = BOARD_THEMES[saveState.ThemeIdx] or BOARD_THEMES[1]
	if UI.miniBoard then UI.miniBoard.BackgroundColor3 = th.Surface end
	if UI.miniRiver then UI.miniRiver.TextColor3 = th.River end
	if UI.lobbySummary then
		local dName = (saveState.Diff == "hell") and "Địa Ngục" or ((saveState.Diff == "master") and "Siêu Khó" or ((saveState.Diff == "hard") and "Khó" or ((saveState.Diff == "normal") and "Bình Thường" or "Dễ")))
		if saveState.Mode == "puzzle" then
			UI.lobbySummary.Text = string.format("Chế độ: Giải Cờ Thế\nTiến độ: %d / %d thế cờ\nBàn cờ: %s", saveState.PuzzlesSolved, #PUZZLES, th.Name)
		else
			local modeStr = (saveState.Mode == "pvp") and "2 Người Chơi" or ("Đấu Máy • " .. dName)
			local sideStr = (saveState.Mode == "pvp") and "Đỏ đi trước" or ((saveState.PlayerSide == "r") and "Quân Đỏ" or "Quân Đen")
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
	row.BackgroundColor3 = Color3.fromRGB(16, 18, 38)
	row.BorderSizePixel = 0
	row.ZIndex = 6
	row.Parent = lobbyCard
	addCorner(row, 10)
	addStroke(row, Color3.fromRGB(68, 72, 118), 1.4)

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
	local bw = math.floor((490 - gap * (n - 1)) / n)
	for i, opt in ipairs(options) do
		local b = makeArcadeBtn(row, opt.Label, UDim2.fromOffset(bw, 32), UDim2.fromOffset(10 + (i - 1) * (bw + gap), 26), opt.C1 or Color3.fromRGB(54, 118, 198), opt.C2 or Color3.fromRGB(30, 68, 142), 8, { TextSize = (n >= 5) and 10 or 11, ZIndex = 7, Depth = 3 })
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
	{ Val = "puzzle", Label = "Giải Cờ Thế",  C1 = Color3.fromRGB(234, 162, 42), C2 = Color3.fromRGB(164, 96, 18) },
}, function() return saveState.Mode end, function(v) saveState.Mode = v end)

makeOptRow(86, "ĐỘ KHÓ MÁY", {
	{ Val = "easy",   Label = "Dễ",          C1 = Color3.fromRGB(58, 194, 92),  C2 = Color3.fromRGB(26, 132, 54) },
	{ Val = "normal", Label = "Bình Thường", C1 = Color3.fromRGB(54, 152, 224), C2 = Color3.fromRGB(28, 88, 168) },
	{ Val = "hard",   Label = "Khó",         C1 = Color3.fromRGB(228, 128, 42), C2 = Color3.fromRGB(164, 68, 18) },
	{ Val = "master", Label = "Siêu Khó",    C1 = Color3.fromRGB(214, 52, 72),  C2 = Color3.fromRGB(134, 20, 38) },
	{ Val = "hell",   Label = "Địa Ngục",    C1 = Color3.fromRGB(148, 26, 118), C2 = Color3.fromRGB(68, 10, 56) },
}, function() return saveState.Diff end, function(v) saveState.Diff = v end)

makeOptRow(160, "CHỌN PHE QUÂN", {
	{ Val = "r", Label = "Quân Đỏ",  C1 = Color3.fromRGB(214, 62, 58),  C2 = Color3.fromRGB(136, 26, 26) },
	{ Val = "b", Label = "Quân Đen", C1 = Color3.fromRGB(72, 92, 132),  C2 = Color3.fromRGB(36, 46, 76) },
}, function() return saveState.PlayerSide end, function(v) saveState.PlayerSide = v end)

makeOptRow(234, "ĐỒNG HỒ THỜI GIAN", {
	{ Val = 0,   Label = "Không hẹn giờ" },
	{ Val = 300, Label = "5 Phút" },
	{ Val = 600, Label = "10 Phút" },
	{ Val = 900, Label = "15 Phút" },
}, function() return saveState.TimeLimit end, function(v) saveState.TimeLimit = v end)

makeOptRow(308, "CHỦ ĐỀ BÀN CỜ", {
	{ Val = 1, Label = "Gỗ Hoàng Đàn", C1 = Color3.fromRGB(196, 136, 74),  C2 = Color3.fromRGB(122, 72, 34) },
	{ Val = 2, Label = "Ngọc Bích",    C1 = Color3.fromRGB(92, 168, 112),  C2 = Color3.fromRGB(48, 102, 66) },
	{ Val = 3, Label = "Trúc Cổ",      C1 = Color3.fromRGB(184, 164, 104), C2 = Color3.fromRGB(116, 98, 54) },
	{ Val = 4, Label = "Hoàng Gia",    C1 = Color3.fromRGB(178, 68, 86),   C2 = Color3.fromRGB(108, 30, 44) },
}, function() return saveState.ThemeIdx end, function(v) saveState.ThemeIdx = v end)

FN.refreshLobbyPreview()

-- ============================================================
-- TRANG BAN CO TUONG 9x10 + THANH UU THE + COT DIEU KHIEN
-- ============================================================
local gamePage = Instance.new("Frame")
gamePage.Size = UDim2.new(1, -16, 1, -58)
gamePage.Position = UDim2.fromOffset(8, 52)
gamePage.BackgroundTransparency = 1
gamePage.Visible = false
gamePage.ZIndex = 4
gamePage.Parent = mainFrame

local DX, DY = 38, 35
local OX, OY = 34, 39 -- Toa do giao diem (1,1) ben trong boardFrame (372x396)

local boardFrame = Instance.new("Frame")
boardFrame.Size = UDim2.fromOffset(372, 396)
boardFrame.Position = UDim2.fromOffset(4, 3)
boardFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
boardFrame.BorderSizePixel = 0
boardFrame.ZIndex = 5
boardFrame.Parent = gamePage
addCorner(boardFrame, 12)
addStroke(boardFrame, Color3.fromRGB(242, 202, 82), 2.2)
UI.boardFrame = boardFrame
UI.boardGrad = addGradient(boardFrame, Color3.fromRGB(122, 68, 34), Color3.fromRGB(54, 26, 14), 135)

local boardSurface = Instance.new("Frame")
boardSurface.Size = UDim2.fromOffset(352, 376)
boardSurface.Position = UDim2.fromOffset(10, 10)
boardSurface.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
boardSurface.BorderSizePixel = 0
boardSurface.ClipsDescendants = true
boardSurface.ZIndex = 6
boardSurface.Parent = boardFrame
addCorner(boardSurface, 7)
addStroke(boardSurface, Color3.fromRGB(224, 186, 78), 1.5)
UI.surfGrad = addGradient(boardSurface, Color3.fromRGB(224, 182, 122), Color3.fromRGB(198, 152, 92), 135)

-- Ve luoi duong ke Co Tuong (10 ngang, 9 doc chia song, 2 Cuu Cung cheo, So Ha Han Gioi)
local SOX, SOY = OX - 10, OY - 10 -- (24, 26) trong boardSurface
UI.gridLines = {}
do
	local function addLine(x, y, w, h, rot)
		local ln = Instance.new("Frame")
		ln.Size = UDim2.fromOffset(w, h)
		ln.Position = UDim2.fromOffset(x, y)
		if rot then ln.AnchorPoint = Vector2.new(0.5, 0.5); ln.Rotation = rot end
		ln.BackgroundColor3 = Color3.fromRGB(78, 44, 22)
		ln.BorderSizePixel = 0
		ln.ZIndex = 7
		ln.Parent = boardSurface
		table.insert(UI.gridLines, ln)
		return ln
	end

	-- Vien doi ngoai luoi ban co
	local outerBox = Instance.new("Frame")
	outerBox.Size = UDim2.fromOffset(8 * DX + 8, 9 * DY + 8)
	outerBox.Position = UDim2.fromOffset(SOX - 4, SOY - 4)
	outerBox.BackgroundTransparency = 1
	outerBox.ZIndex = 7
	outerBox.Parent = boardSurface
	UI.gridOuterStroke = addStroke(outerBox, Color3.fromRGB(78, 44, 22), 2.0)

	-- 10 duong ngang
	for r = 1, 10 do
		addLine(SOX, SOY + (r - 1) * DY, 8 * DX + 1, (r == 1 or r == 10) and 2 or 1)
	end
	-- 2 duong doc ngoai cung
	addLine(SOX, SOY, 2, 9 * DY + 1)
	addLine(SOX + 8 * DX, SOY, 2, 9 * DY + 1)
	-- 7 duong doc trong chia doi qua song
	for c = 2, 8 do
		addLine(SOX + (c - 1) * DX, SOY, 1, 4 * DY + 1)
		addLine(SOX + (c - 1) * DX, SOY + 5 * DY, 1, 4 * DY + 1)
	end

	-- Duong cheo 2 Cuu Cung (tren & duoi)
	local diagLen = math.floor(math.sqrt((2 * DX)^2 + (2 * DY)^2) + 0.5)
	local diagAng = math.deg(math.atan2(2 * DY, 2 * DX))
	addLine(SOX + 4 * DX, SOY + 1 * DY, diagLen, 1,  diagAng)
	addLine(SOX + 4 * DX, SOY + 1 * DY, diagLen, 1, -diagAng)
	addLine(SOX + 4 * DX, SOY + 8 * DY, diagLen, 1,  diagAng)
	addLine(SOX + 4 * DX, SOY + 8 * DY, diagLen, 1, -diagAng)

	-- Chu So Ha - Han Gioi o giua song
	local riverLbl = Instance.new("TextLabel")
	riverLbl.Size = UDim2.fromOffset(8 * DX, DY)
	riverLbl.Position = UDim2.fromOffset(SOX, SOY + 4 * DY)
	riverLbl.BackgroundTransparency = 1
	riverLbl.Text = "楚 河          漢 界"
	riverLbl.TextColor3 = Color3.fromRGB(132, 76, 36)
	riverLbl.Font = THEME.FontBold
	riverLbl.TextSize = 16
	riverLbl.ZIndex = 7
	riverLbl.Parent = boardSurface
	UI.riverLbl = riverLbl

	-- Dau hoa thi (goc chu thap nho) tai 4 vi tri Phao va 10 vi tri Tot chuan ban co go truyen thong
	local function addCrossMark(r, c)
		local cx = SOX + (c - 1) * DX
		local cy = SOY + (r - 1) * DY
		local gap, arm = 3, 6
		local function corner(sx, sy)
			addLine(cx + sx * gap + (sx < 0 and -arm or 0), cy + sy * gap, arm, 1)
			addLine(cx + sx * gap, cy + sy * gap + (sy < 0 and -arm or 0), 1, arm)
		end
		if c > 1 then corner(-1, -1); corner(-1, 1) end
		if c < 9 then corner(1, -1); corner(1, 1) end
	end
	for _, pt in ipairs({ {3,2},{3,8},{8,2},{8,8}, {4,1},{4,3},{4,5},{4,7},{4,9}, {7,1},{7,3},{7,5},{7,7},{7,9} }) do
		addCrossMark(pt[1], pt[2])
	end

	-- So cot 1..9 tren & duoi thoang rong khong sat quan co
	UI.topCols = {}
	UI.botCols = {}
	for c = 1, 9 do
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromOffset(20, 13)
		tl.Position = UDim2.fromOffset(SOX + (c - 1) * DX - 10, 0)
		tl.BackgroundTransparency = 1
		tl.Text = tostring(c)
		tl.TextColor3 = Color3.fromRGB(92, 56, 30)
		tl.Font = THEME.FontHead
		tl.TextSize = 9
		tl.ZIndex = 7
		tl.Parent = boardSurface
		UI.topCols[c] = tl

		local bl = Instance.new("TextLabel")
		bl.Size = UDim2.fromOffset(20, 14)
		bl.Position = UDim2.fromOffset(SOX + (c - 1) * DX - 10, 362)
		bl.BackgroundTransparency = 1
		bl.Text = tostring(10 - c)
		bl.TextColor3 = Color3.fromRGB(92, 56, 30)
		bl.Font = THEME.FontHead
		bl.TextSize = 9
		bl.ZIndex = 7
		bl.Parent = boardSurface
		UI.botCols[c] = bl
	end
end

-- Lop hieu ung truot quan muot ma
local animLayer = Instance.new("Frame")
animLayer.Size = UDim2.fromScale(1, 1)
animLayer.BackgroundTransparency = 1
animLayer.ZIndex = 20
animLayer.Parent = boardSurface
UI.animLayer = animLayer

-- 90 nut giao diem (10 hang x 9 cot)
UI.nodes = {}
for vr = 1, 10 do
	UI.nodes[vr] = {}
	for vc = 1, 9 do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(36, 36)
		btn.Position = UDim2.fromOffset(SOX + (vc - 1) * DX, SOY + (vr - 1) * DY)
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 10
		btn.Parent = boardSurface

		local hl = Instance.new("Frame")
		hl.Size = UDim2.fromOffset(35, 35)
		hl.Position = UDim2.fromScale(0.5, 0.5)
		hl.AnchorPoint = Vector2.new(0.5, 0.5)
		hl.BackgroundColor3 = Color3.fromRGB(255, 214, 68)
		hl.BackgroundTransparency = 1
		hl.BorderSizePixel = 0
		hl.ZIndex = 11
		hl.Parent = btn
		addCorner(hl, 99)
		local hlSt = addStroke(hl, Color3.fromRGB(255, 214, 68), 2.4)
		hlSt.Transparency = 1

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(12, 12)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = Color3.fromRGB(46, 224, 114)
		dot.BackgroundTransparency = 0.14
		dot.BorderSizePixel = 0
		dot.Visible = false
		dot.ZIndex = 15
		dot.Parent = btn
		addCorner(dot, 99)
		addStroke(dot, Color3.fromRGB(224, 255, 234), 1.5)

		local capRing = Instance.new("Frame")
		capRing.Size = UDim2.fromOffset(35, 35)
		capRing.Position = UDim2.fromScale(0.5, 0.5)
		capRing.AnchorPoint = Vector2.new(0.5, 0.5)
		capRing.BackgroundTransparency = 1
		capRing.Visible = false
		capRing.ZIndex = 15
		capRing.Parent = btn
		addCorner(capRing, 99)
		addStroke(capRing, Color3.fromRGB(238, 52, 62), 3.0)

		local holder = Instance.new("Frame")
		holder.Size = UDim2.fromScale(1, 1)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 12
		holder.Parent = btn

		UI.nodes[vr][vc] = { Btn = btn, Hl = hl, HlSt = hlSt, Dot = dot, CapRing = capRing, Holder = holder }
	end
end

-- Thanh danh gia uu the (Do vs Den)
local evalBar = Instance.new("Frame")
evalBar.Size = UDim2.fromOffset(11, 396)
evalBar.Position = UDim2.fromOffset(380, 3)
evalBar.BackgroundColor3 = Color3.fromRGB(26, 34, 52)
evalBar.BorderSizePixel = 0
evalBar.ClipsDescendants = true
evalBar.ZIndex = 6
evalBar.Parent = gamePage
addCorner(evalBar, 5)
addStroke(evalBar, Color3.fromRGB(108, 92, 138), 1.3)
UI.evalBar = evalBar

local evalFill = Instance.new("Frame")
evalFill.Size = UDim2.fromScale(1, 0.5)
evalFill.Position = UDim2.fromScale(0, 0.5)
evalFill.BackgroundColor3 = Color3.fromRGB(224, 72, 68)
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

-- Cot phai (424x396)
local sidePanel = Instance.new("Frame")
sidePanel.Size = UDim2.fromOffset(424, 396)
sidePanel.Position = UDim2.fromOffset(396, 3)
sidePanel.BackgroundColor3 = Color3.fromRGB(22, 22, 44)
sidePanel.BorderSizePixel = 0
sidePanel.ZIndex = 5
sidePanel.Parent = gamePage
addCorner(sidePanel, 12)
addStroke(sidePanel, Color3.fromRGB(98, 86, 136), 1.6)

local function makePlayerCard(yPos, nameTxt)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -16, 0, 62)
	card.Position = UDim2.fromOffset(8, yPos)
	card.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	card.BorderSizePixel = 0
	card.ZIndex = 6
	card.Parent = sidePanel
	addCorner(card, 10)
	local st = addStroke(card, Color3.fromRGB(68, 74, 118), 1.6)

	local avBg = Instance.new("Frame")
	avBg.Size = UDim2.fromOffset(42, 42)
	avBg.Position = UDim2.fromOffset(8, 10)
	avBg.BackgroundColor3 = Color3.fromRGB(30, 32, 58)
	avBg.BorderSizePixel = 0
	avBg.ZIndex = 7
	avBg.Parent = card
	addCorner(avBg, 9)
	addStroke(avBg, Color3.fromRGB(84, 88, 134), 1.3)

	local nm = Instance.new("TextLabel")
	nm.Size = UDim2.fromOffset(244, 22)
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
	cap.Size = UDim2.fromOffset(246, 22)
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
	clk.Text = "∞"
	clk.TextColor3 = THEME.TextGold
	clk.Font = THEME.FontBold
	clk.TextSize = 14
	clk.ZIndex = 7
	clk.Parent = card
	addCorner(clk, 8)
	local clkSt = addStroke(clk, Color3.fromRGB(68, 78, 126), 1.3)

	return { Card = card, Stroke = st, Avatar = avBg, AvatarSide = "", Name = nm, Clock = clk, ClockStroke = clkSt, Cap = cap }
end

UI.topCard = makePlayerCard(8, "Đen • Máy")

-- Lich su nuoc di (trai) + Quan da mat (phai)
local histBox = Instance.new("Frame")
histBox.Size = UDim2.fromOffset(216, 146)
histBox.Position = UDim2.fromOffset(8, 78)
histBox.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
histBox.BorderSizePixel = 0
histBox.ZIndex = 6
histBox.Parent = sidePanel
addCorner(histBox, 10)
addStroke(histBox, Color3.fromRGB(64, 70, 112), 1.4)

do
	local histTitle = Instance.new("TextLabel")
	histTitle.Size = UDim2.fromOffset(118, 20)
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
	histHelpBtn.BackgroundColor3 = Color3.fromRGB(38, 44, 82)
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

	-- Modal giai thich ky hieu Co Tuong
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
	helpBox.Size = UDim2.fromOffset(424, 272)
	helpBox.Position = UDim2.fromScale(0.5, 0.5)
	helpBox.AnchorPoint = Vector2.new(0.5, 0.5)
	helpBox.BackgroundColor3 = Color3.fromRGB(22, 22, 46)
	helpBox.BorderSizePixel = 0
	helpBox.ZIndex = 65
	helpBox.Parent = helpOv
	addCorner(helpBox, 14)
	addStroke(helpBox, THEME.TextGold, 2.2)

	local helpTtl = Instance.new("TextLabel")
	helpTtl.Size = UDim2.new(1, -24, 0, 28)
	helpTtl.Position = UDim2.fromOffset(12, 10)
	helpTtl.BackgroundTransparency = 1
	helpTtl.Text = "GIẢI THÍCH KÝ HIỆU NƯỚC ĐI CỜ TƯỚNG"
	helpTtl.TextColor3 = THEME.TextGold
	helpTtl.Font = THEME.FontBold
	helpTtl.TextSize = 14
	helpTtl.ZIndex = 66
	helpTtl.Parent = helpBox

	local helpBody = Instance.new("Frame")
	helpBody.Size = UDim2.new(1, -28, 0, 174)
	helpBody.Position = UDim2.fromOffset(14, 42)
	helpBody.BackgroundColor3 = Color3.fromRGB(14, 16, 34)
	helpBody.BorderSizePixel = 0
	helpBody.ZIndex = 66
	helpBody.Parent = helpBox
	addCorner(helpBody, 10)
	addStroke(helpBody, Color3.fromRGB(68, 72, 118), 1.3)

	local helpRows = {
		{ K = "Tg / S / T",  V = "Tướng / Sĩ / Tượng",                  Col = THEME.TextGold },
		{ K = "X / M / P / B", V = "Xe / Mã / Pháo / Tốt (Binh)",       Col = Color3.fromRGB(252, 246, 224) },
		{ K = ". (Bình)",    V = "Đi ngang sang cột đích (vd: P2.5)",   Col = THEME.TextCyan },
		{ K = "+ (Tấn)",     V = "Đi tiến lên phía đối thủ (vd: M2+3)", Col = THEME.TextGreen },
		{ K = "- (Thoái)",   V = "Đi lùi về phía mình (vd: X9-2)",      Col = THEME.TextPurple },
		{ K = "x  và  #",    V = "x là Ăn quân, # là Chiếu bí",         Col = THEME.TextRed },
	}
	for ri, hr in ipairs(helpRows) do
		local ry = 8 + (ri - 1) * 27
		local kLbl = Instance.new("TextLabel")
		kLbl.Size = UDim2.fromOffset(118, 22)
		kLbl.Position = UDim2.fromOffset(10, ry)
		kLbl.BackgroundColor3 = Color3.fromRGB(26, 28, 54)
		kLbl.BorderSizePixel = 0
		kLbl.Text = hr.K
		kLbl.TextColor3 = hr.Col
		kLbl.Font = Enum.Font.GothamBold
		kLbl.TextSize = 10
		kLbl.ZIndex = 67
		kLbl.Parent = helpBody
		addCorner(kLbl, 5)

		local vLbl = Instance.new("TextLabel")
		vLbl.Size = UDim2.new(1, -140, 0, 22)
		vLbl.Position = UDim2.fromOffset(134, ry)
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

	local colHdr = Instance.new("Frame")
	colHdr.Size = UDim2.new(1, -12, 0, 16)
	colHdr.Position = UDim2.fromOffset(6, 25)
	colHdr.BackgroundColor3 = Color3.fromRGB(24, 26, 52)
	colHdr.BorderSizePixel = 0
	colHdr.ZIndex = 7
	colHdr.Parent = histBox
	addCorner(colHdr, 4)

	local function makeHdrCol(txt, x, w, col)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromOffset(w, 16)
		l.Position = UDim2.fromOffset(x, 0)
		l.BackgroundTransparency = 1
		l.Text = txt
		l.TextColor3 = col
		l.Font = THEME.FontHead
		l.TextSize = 9
		l.ZIndex = 8
		l.Parent = colHdr
	end
	makeHdrCol("ĐỎ", 28, 78, Color3.fromRGB(255, 148, 142))
	makeHdrCol("ĐEN", 112, 78, THEME.TextCyan)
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
	local hl = Instance.new("UIListLayout")
	hl.SortOrder = Enum.SortOrder.LayoutOrder
	hl.Padding = UDim.new(0, 2)
	hl.Parent = histScroll
end

-- Khung QUAN DA MAT (phai)
local lostBox = Instance.new("Frame")
lostBox.Size = UDim2.fromOffset(184, 146)
lostBox.Position = UDim2.fromOffset(232, 78)
lostBox.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
lostBox.BorderSizePixel = 0
lostBox.ZIndex = 6
lostBox.Parent = sidePanel
addCorner(lostBox, 10)
addStroke(lostBox, Color3.fromRGB(64, 70, 112), 1.4)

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
		gBox.BackgroundColor3 = Color3.fromRGB(20, 22, 44)
		gBox.BorderSizePixel = 0
		gBox.ZIndex = 7
		gBox.Parent = lostBox
		addCorner(gBox, 7)
		addStroke(gBox, lightTray and Color3.fromRGB(110, 146, 202) or Color3.fromRGB(78, 62, 92), 1.2)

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
		gCnt.Text = "0 quân"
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
	UI.lostRed   = makeLostGroup(86, "Đội Đỏ mất",  Color3.fromRGB(255, 148, 142), false)
end

UI.botCard = makePlayerCard(232, "Đỏ • Bạn")

-- 6 nut thao tac nhanh (co icon 3D)
local undoBtn  = makeArcadeBtn(sidePanel, "ĐI LẠI",   UDim2.fromOffset(130, 38), UDim2.fromOffset(8,   302), Color3.fromRGB(64, 146, 232), Color3.fromRGB(28, 76, 162),  10, { TextSize = 11, ZIndex = 7, Icon = "undo",  IconSize = 15, IconPad = 14 })
local hintBtn  = makeArcadeBtn(sidePanel, "GỢI Ý",    UDim2.fromOffset(130, 38), UDim2.fromOffset(147, 302), Color3.fromRGB(238, 174, 42), Color3.fromRGB(168, 98, 16),  10, { TextSize = 11, ZIndex = 7, Icon = "hint",  IconSize = 16, IconPad = 14 })
local flipBtn  = makeArcadeBtn(sidePanel, "XOAY BÀN", UDim2.fromOffset(130, 38), UDim2.fromOffset(286, 302), Color3.fromRGB(142, 82, 224), Color3.fromRGB(82, 36, 152),  10, { TextSize = 11, ZIndex = 7, Icon = "flip",  IconSize = 15, IconPad = 10 })
local themeBtn = makeArcadeBtn(sidePanel, "ĐỔI MÀU",  UDim2.fromOffset(130, 38), UDim2.fromOffset(8,   348), Color3.fromRGB(48, 176, 154), Color3.fromRGB(22, 108, 96),  10, { TextSize = 11, ZIndex = 7, Icon = "theme", IconSize = 14, IconPad = 12 })
local newBtn   = makeArcadeBtn(sidePanel, "VÁN MỚI",  UDim2.fromOffset(130, 38), UDim2.fromOffset(147, 348), Color3.fromRGB(52, 206, 98),  Color3.fromRGB(22, 132, 54),  10, { TextSize = 11, ZIndex = 7, Icon = "new",   IconSize = 14, IconPad = 12 })
local lobbyBtn = makeArcadeBtn(sidePanel, "VỀ SẢNH",  UDim2.fromOffset(130, 38), UDim2.fromOffset(286, 348), Color3.fromRGB(226, 66, 74),  Color3.fromRGB(146, 26, 36),  10, { TextSize = 11, ZIndex = 7, Icon = "home",  IconSize = 15, IconPad = 12 })

-- Popup ket qua van co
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
endBox.Size = UDim2.fromOffset(374, 174)
endBox.Position = UDim2.fromScale(0.5, 0.5)
endBox.AnchorPoint = Vector2.new(0.5, 0.5)
endBox.BackgroundColor3 = Color3.fromRGB(22, 24, 48)
endBox.BorderSizePixel = 0
endBox.ZIndex = 56
endBox.Parent = endOv
addCorner(endBox, 14)
addStroke(endBox, THEME.TextGold, 2.2)

local endTitle = Instance.new("TextLabel")
endTitle.Size = UDim2.new(1, -24, 0, 30)
endTitle.Position = UDim2.fromOffset(12, 16)
endTitle.BackgroundTransparency = 1
endTitle.Text = "CHIẾU BÍ!"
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
local endLobbyBtn = makeArcadeBtn(endBox, "VỀ SẢNH", UDim2.fromOffset(156, 40), UDim2.fromOffset(198, 114), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 10, { TextSize = 13, ZIndex = 57, Depth = 4 })

-- ============================================================
-- LOGIC VAN CO, HIEN THI, TWEEN, AUTO-SAVE & TUONG TAC
-- ============================================================
function FN.refreshLobbyStats()
	if UI.statWin then UI.statWin.Text = tostring(saveState.Wins) end
	if UI.statDraw then UI.statDraw.Text = tostring(saveState.Draws) end
	if UI.statLoss then UI.statLoss.Text = tostring(saveState.Losses) end
	FN.refreshLobbyPreview()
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
	for _, k in ipairs({ "R", "C", "H", "A", "E", "P" }) do
		if counts[k] then table.insert(parts, PIECE_NAME_VI[k] .. "x" .. tostring(counts[k])) end
	end
	local advStr = (myAdv > 0) and ("  +" .. tostring(myAdv)) or ""
	return table.concat(parts, " ") .. advStr
end

function FN.serializeBoard(b)
	local out = {}
	local idx = 1
	for r = 1, 10 do
		for c = 1, 9 do
			out[idx] = b[r][c] or "."
			idx += 1
		end
	end
	return table.concat(out, ",")
end

function FN.deserializeBoard(str)
	local b = {}
	for r = 1, 10 do b[r] = {} end
	local idx = 0
	for tok in string.gmatch(str, "[^,]+") do
		idx += 1
		local r = math.floor((idx - 1) / 9) + 1
		local c = ((idx - 1) % 9) + 1
		if r <= 10 and c <= 9 then b[r][c] = (tok ~= ".") and tok or nil end
	end
	return b
end

function FN.saveOngoingMatch()
	if G.isPuzzle or G.over or not G.active or #G.notations == 0 then return end
	saveState.SavedMatch = {
		boardStr = FN.serializeBoard(G.board),
		turn = G.turn,
		lastMove = G.lastMove,
		capturedR = G.capturedR,
		capturedB = G.capturedB,
		notations = G.notations,
		halfmove = G.halfmove,
		timeR = G.timeR,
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
	local rRatio = math.clamp(0.5 + ev / 1600, 0.05, 0.95)
	local topIsRed = G.flipped
	TweenService:Create(UI.evalFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(1, rRatio),
		Position = topIsRed and UDim2.fromScale(0, 0) or UDim2.fromScale(0, 1 - rRatio),
	}):Play()
end

function FN.playMoveEffects(pieceCode, mv, captured)
	if not UI.animLayer then return end
	local fvr = G.flipped and (11 - mv.fr) or mv.fr
	local fvc = G.flipped and (10 - mv.fc) or mv.fc
	local tvr = G.flipped and (11 - mv.tr) or mv.tr
	local tvc = G.flipped and (10 - mv.tc) or mv.tc

	local dstNode = UI.nodes[tvr] and UI.nodes[tvr][tvc]
	if dstNode then dstNode.Holder.Visible = false end

	local ghost = Instance.new("Frame")
	ghost.Size = UDim2.fromOffset(36, 36)
	ghost.Position = UDim2.fromOffset(SOX + (fvc - 1) * DX, SOY + (fvr - 1) * DY)
	ghost.AnchorPoint = Vector2.new(0.5, 0.5)
	ghost.BackgroundTransparency = 1
	ghost.ZIndex = 22
	ghost.Parent = UI.animLayer
	FN.buildPieceVisual(ghost, pieceCode, 35, 23)

	local tw = TweenService:Create(ghost, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(SOX + (tvc - 1) * DX, SOY + (tvr - 1) * DY),
	})
	tw:Play()
	tw.Completed:Connect(function()
		if ghost.Parent then ghost:Destroy() end
		if dstNode and dstNode.Holder then dstNode.Holder.Visible = true end
	end)

	if captured then
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromOffset(14, 14)
		ring.Position = UDim2.fromOffset(SOX + (tvc - 1) * DX, SOY + (tvr - 1) * DY)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 21
		ring.Parent = UI.animLayer
		addCorner(ring, 99)
		local rst = addStroke(ring, Color3.fromRGB(255, 206, 72), 3.0)
		local twR = TweenService:Create(ring, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(44, 44) })
		local twS = TweenService:Create(rst, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 })
		twR:Play(); twS:Play()
		twR.Completed:Connect(function() if ring.Parent then ring:Destroy() end end)
	end
end

function FN.buildNotation(piece, mv, captured, isMate)
	local side = string.sub(piece, 1, 1)
	local kind = string.sub(piece, 2, 2)
	local pPre = NOTATION_VI[kind] or kind
	local fCol = (side == "r") and (10 - mv.fc) or mv.fc
	local tCol = (side == "r") and (10 - mv.tc) or mv.tc
	local dr = (side == "r") and (mv.fr - mv.tr) or (mv.tr - mv.fr)
	local dirCh, dstNum
	if dr == 0 then
		dirCh = "."
		dstNum = tCol
	elseif dr > 0 then
		dirCh = "+"
		dstNum = (kind == "R" or kind == "C" or kind == "P" or kind == "K") and dr or tCol
	else
		dirCh = "-"
		dstNum = (kind == "R" or kind == "C" or kind == "P" or kind == "K") and (-dr) or tCol
	end
	local capCh = captured and "x" or ""
	local mateCh = isMate and "#" or ""
	return pPre .. tostring(fCol) .. dirCh .. tostring(dstNum) .. capCh .. mateCh
end

function FN.renderBoard()
	local th = BOARD_THEMES[saveState.ThemeIdx] or BOARD_THEMES[1]
	UI.boardGrad.Color = ColorSequence.new(th.BorderTop, th.BorderBot)
	UI.surfGrad.Color = ColorSequence.new(th.Surface, th.SurfaceBot)
	for _, ln in ipairs(UI.gridLines) do ln.BackgroundColor3 = th.Line end
	if UI.gridOuterStroke then UI.gridOuterStroke.Color = th.Line end
	if UI.riverLbl then UI.riverLbl.TextColor3 = th.River end
	for c = 1, 9 do
		UI.topCols[c].Text = tostring(G.flipped and (10 - c) or c)
		UI.botCols[c].Text = tostring(G.flipped and c or (10 - c))
		UI.topCols[c].TextColor3 = th.River
		UI.botCols[c].TextColor3 = th.River
	end

	local checkSide = FN.isInCheck(G.board, G.turn) and G.turn or nil
	local kr, kc = nil, nil
	if checkSide then
		local rMin, rMax = (checkSide == "r") and 8 or 1, (checkSide == "r") and 10 or 3
		for r = rMin, rMax do
			for c = 4, 6 do if G.board[r][c] == checkSide .. "K" then kr, kc = r, c end end
		end
	end

	local legalMap = {}
	for _, mv in ipairs(G.legalMoves) do legalMap[mv.tr .. "_" .. mv.tc] = mv end

	for vr = 1, 10 do
		for vc = 1, 9 do
			local r = G.flipped and (11 - vr) or vr
			local c = G.flipped and (10 - vc) or vc
			local nd = UI.nodes[vr][vc]
			local piece = G.board[r][c]

			if kr == r and kc == c then
				nd.Hl.BackgroundColor3 = Color3.fromRGB(238, 42, 52)
				nd.Hl.BackgroundTransparency = 0.45
				nd.HlSt.Color = Color3.fromRGB(255, 76, 86)
				nd.HlSt.Transparency = 0.05
			elseif G.selected and G.selected.r == r and G.selected.c == c then
				nd.Hl.BackgroundColor3 = Color3.fromRGB(255, 224, 72)
				nd.Hl.BackgroundTransparency = 0.55
				nd.HlSt.Color = Color3.fromRGB(255, 224, 72)
				nd.HlSt.Transparency = 0.05
			elseif G.hintMove and ((G.hintMove.fr == r and G.hintMove.fc == c) or (G.hintMove.tr == r and G.hintMove.tc == c)) then
				nd.Hl.BackgroundColor3 = Color3.fromRGB(68, 224, 246)
				nd.Hl.BackgroundTransparency = 0.55
				nd.HlSt.Color = Color3.fromRGB(68, 224, 246)
				nd.HlSt.Transparency = 0.05
			elseif G.lastMove and ((G.lastMove.fr == r and G.lastMove.fc == c) or (G.lastMove.tr == r and G.lastMove.tc == c)) then
				nd.Hl.BackgroundColor3 = Color3.fromRGB(246, 204, 76)
				nd.Hl.BackgroundTransparency = 0.72
				nd.HlSt.Color = Color3.fromRGB(238, 186, 48)
				nd.HlSt.Transparency = 0.25
			else
				nd.Hl.BackgroundTransparency = 1
				nd.HlSt.Transparency = 1
			end

			local lmv = legalMap[r .. "_" .. c]
			if lmv then
				local isCap = (piece ~= nil)
				nd.Dot.Visible = not isCap
				nd.CapRing.Visible = isCap
			else
				nd.Dot.Visible = false
				nd.CapRing.Visible = false
			end

			for _, ch in ipairs(nd.Holder:GetChildren()) do ch:Destroy() end
			if piece then FN.buildPieceVisual(nd.Holder, piece, 35, 13) end
		end
	end

	-- Cap nhat 2 the nguoi choi
	local matR, matB = 0, 0
	for r = 1, 10 do
		for c = 1, 9 do
			local p = G.board[r][c]
			if p then
				local v = PIECE_MAT[string.sub(p, 2, 2)] or 0
				if string.sub(p, 1, 1) == "r" then matR += v else matB += v end
			end
		end
	end
	local topSide = G.flipped and "r" or "b"
	local botSide = G.flipped and "b" or "r"
	local function sideLabel(s)
		local n = (s == "r") and "Đỏ" or "Đen"
		if G.isPuzzle then return (s == G.turn) and (n .. " • Thế cờ") or (n .. " • Mục tiêu") end
		if saveState.Mode == "pvp" then return n .. " • Người chơi" end
		if s == saveState.PlayerSide then return n .. " • Bạn" end
		local dName = (saveState.Diff == "hell") and "Địa Ngục" or ((saveState.Diff == "master") and "Siêu Khó" or ((saveState.Diff == "hard") and "Khó" or ((saveState.Diff == "normal") and "Bình Thường" or "Dễ")))
		return n .. " • Máy " .. dName
	end

	UI.topCard.Name.Text = sideLabel(topSide)
	UI.botCard.Name.Text = sideLabel(botSide)
	UI.topCard.Clock.Text = fmtClock(topSide == "r" and G.timeR or G.timeB)
	UI.botCard.Clock.Text = fmtClock(botSide == "r" and G.timeR or G.timeB)
	UI.topCard.Cap.Text = formatCaptured(topSide == "r" and G.capturedR or G.capturedB, topSide == "r" and (matR - matB) or (matB - matR))
	UI.botCard.Cap.Text = formatCaptured(botSide == "r" and G.capturedR or G.capturedB, botSide == "r" and (matR - matB) or (matB - matR))
	local topAct = (not G.over and G.turn == topSide)
	local botAct = (not G.over and G.turn == botSide)
	UI.topCard.Stroke.Color = topAct and THEME.TextGold or Color3.fromRGB(68, 74, 118)
	UI.botCard.Stroke.Color = botAct and THEME.TextGold or Color3.fromRGB(68, 74, 118)
	UI.topCard.Card.BackgroundColor3 = topAct and Color3.fromRGB(26, 26, 54) or Color3.fromRGB(16, 18, 36)
	UI.botCard.Card.BackgroundColor3 = botAct and Color3.fromRGB(26, 26, 54) or Color3.fromRGB(16, 18, 36)
	UI.topCard.ClockStroke.Color = topAct and THEME.TextGold or Color3.fromRGB(68, 78, 126)
	UI.botCard.ClockStroke.Color = botAct and THEME.TextGold or Color3.fromRGB(68, 78, 126)

	if UI.topCard.AvatarSide ~= topSide then
		UI.topCard.AvatarSide = topSide
		for _, ch in ipairs(UI.topCard.Avatar:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
		FN.buildPieceVisual(UI.topCard.Avatar, topSide .. "K", 36, 8)
	end
	if UI.botCard.AvatarSide ~= botSide then
		UI.botCard.AvatarSide = botSide
		for _, ch in ipairs(UI.botCard.Avatar:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
		FN.buildPieceVisual(UI.botCard.Avatar, botSide .. "K", 36, 8)
	end

	if G.over then
		UI.statusPill.Text = G.resultText
		UI.statusPill.TextColor3 = THEME.TextGold
	elseif G.isPuzzle then
		local pz = PUZZLES[G.puzzleIdx]
		UI.statusPill.Text = "Cờ thế " .. tostring(G.puzzleIdx) .. "/" .. tostring(#PUZZLES) .. " • " .. (pz and pz.Title or "")
		UI.statusPill.TextColor3 = THEME.TextGold
	elseif G.aiThinking then
		UI.statusPill.Text = "Máy đang suy nghĩ..."
		UI.statusPill.TextColor3 = THEME.TextPurple
	else
		local tTxt = (G.turn == "r") and "Lượt Đỏ đi" or "Lượt Đen đi"
		if checkSide then
			UI.statusPill.Text = tTxt .. "  •  CHIẾU TƯỚNG!"
			UI.statusPill.TextColor3 = THEME.TextRed
		else
			UI.statusPill.Text = tTxt
			UI.statusPill.TextColor3 = THEME.TextCyan
		end
	end

	-- Bang lich su nuoc di
	UI.histCount.Text = tostring(#G.notations) .. " nước"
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
			local rMv = G.notations[(tIdx - 1) * 2 + 1] or ""
			local bMv = G.notations[(tIdx - 1) * 2 + 2] or ""
			local isLast = (tIdx == totalTurns)
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -6, 0, 24)
			row.LayoutOrder = tIdx
			row.BackgroundColor3 = isLast and Color3.fromRGB(30, 34, 66) or ((tIdx % 2 == 0) and Color3.fromRGB(18, 22, 42) or Color3.fromRGB(14, 18, 34))
			row.BorderSizePixel = 0
			row.ZIndex = 8
			row.Parent = UI.histScroll
			addCorner(row, 5)
			if isLast then addStroke(row, Color3.fromRGB(128, 124, 188), 1.0) end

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

			local cR = Instance.new("TextLabel")
			cR.Size = UDim2.fromOffset(78, 18)
			cR.Position = UDim2.fromOffset(28, 3)
			cR.BackgroundColor3 = Color3.fromRGB(56, 30, 42)
			cR.BackgroundTransparency = (rMv == "") and 1 or 0.42
			cR.BorderSizePixel = 0
			cR.Text = rMv
			cR.TextColor3 = Color3.fromRGB(255, 224, 214)
			cR.Font = Enum.Font.GothamBold
			cR.TextSize = 11
			cR.ZIndex = 9
			cR.Parent = row
			addCorner(cR, 4)

			local cB = Instance.new("TextLabel")
			cB.Size = UDim2.fromOffset(78, 18)
			cB.Position = UDim2.fromOffset(112, 3)
			cB.BackgroundColor3 = Color3.fromRGB(24, 42, 68)
			cB.BackgroundTransparency = (bMv == "") and 1 or 0.42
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

	-- Quan da mat 2 doi
	local function renderLost(grp, list)
		for _, ch in ipairs(grp.Icons:GetChildren()) do ch:Destroy() end
		grp.Count.Text = tostring(#list) .. " quân"
		grp.Empty.Visible = (#list == 0)
		if #list == 0 then return end
		local ord = { R = 1, C = 2, H = 3, A = 4, E = 5, P = 6 }
		local sorted = {}
		for _, pc in ipairs(list) do table.insert(sorted, pc) end
		table.sort(sorted, function(a, b2) return (ord[string.sub(a, 2, 2)] or 9) < (ord[string.sub(b2, 2, 2)] or 9) end)
		for idx, pc in ipairs(sorted) do
			local rI = math.floor((idx - 1) / 8)
			local cI = (idx - 1) % 8
			local cell = Instance.new("Frame")
			cell.Size = UDim2.fromOffset(18, 18)
			cell.Position = UDim2.fromOffset(cI * 19, rI * 17)
			cell.BackgroundTransparency = 1
			cell.ZIndex = 9
			cell.Parent = grp.Icons
			FN.buildPieceVisual(cell, pc, 18, 10)
		end
	end
	renderLost(UI.lostBlack, G.capturedR)
	renderLost(UI.lostRed, G.capturedB)
	FN.updateEvalBar()
end

function FN.finishGame(title, sub, outcomeForPlayer)
	G.over = true
	G.aiThinking = false
	G.resultText = title
	if not G.isPuzzle then
		saveState.SavedMatch = nil
		if saveState.Mode == "ai" then
			if outcomeForPlayer == "win" then saveState.Wins += 1
			elseif outcomeForPlayer == "loss" then saveState.Losses += 1
			else saveState.Draws += 1 end
		end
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
	local aiSide = G.turn
	local diff = saveState.Diff
	task.spawn(function()
		task.wait(0.18)
		if G.over or not G.active or G.turn ~= aiSide then G.aiThinking = false; return end
		local sNot = {}
		for _, nt in ipairs(G.notations) do table.insert(sNot, nt) end
		local best = FN.chooseBestMove(snapBoard, aiSide, diff, sNot)
		G.aiThinking = false
		if best and G.active and not G.over and G.turn == aiSide then
			FN.commitMove(best)
		end
	end)
end

function FN.commitMove(mv)
	if G.over then return end
	local piece = G.board[mv.fr][mv.fc]
	if not piece then return end

	local capRCopy, capBCopy = {}, {}
	for _, x in ipairs(G.capturedR) do table.insert(capRCopy, x) end
	for _, x in ipairs(G.capturedB) do table.insert(capBCopy, x) end
	table.insert(G.history, {
		board = FN.cloneBoard(G.board),
		turn = G.turn,
		lastMove = G.lastMove,
		capturedR = capRCopy,
		capturedB = capBCopy,
		notationsLen = #G.notations,
		halfmove = G.halfmove,
	})

	local captured = G.board[mv.tr][mv.tc]
	G.board[mv.tr][mv.tc] = piece
	G.board[mv.fr][mv.fc] = nil
	G.lastMove = { fr = mv.fr, fc = mv.fc, tr = mv.tr, tc = mv.tc }
	G.selected = nil
	G.legalMoves = {}
	G.hintMove = nil

	if captured then
		if G.turn == "r" then table.insert(G.capturedR, captured) else table.insert(G.capturedB, captured) end
		G.halfmove = 0
	else
		G.halfmove += 1
	end

	local mover = G.turn
	G.turn = opp(G.turn)

	local pKey = FN.boardKey(G.board, G.turn)
	G.posCounts[pKey] = (G.posCounts[pKey] or 0) + 1

	local nextMoves = FN.genAllLegalMoves(G.board, G.turn)
	local isMate = (#nextMoves == 0)
	table.insert(G.notations, FN.buildNotation(piece, mv, captured, isMate))

	-- Che do Giai Co The
	if G.isPuzzle then
		local pz = PUZZLES[G.puzzleIdx]
		local step = pz and pz.Steps[G.puzzleStep]
		local isExact = step and (mv.fr == step.fr and mv.fc == step.fc and mv.tr == step.tr and mv.tc == step.tc)
		if isMate or isExact then
			FN.renderBoard()
			FN.playMoveEffects(piece, mv, captured)
			if isMate or G.puzzleStep >= #pz.Steps then
				saveState.PuzzlesSolved = math.min(#PUZZLES, math.max(saveState.PuzzlesSolved, G.puzzleIdx))
				saveState.PuzzleIdx = (G.puzzleIdx % #PUZZLES) + 1
				FN.saveData()
				FN.finishGame("GIẢI THÀNH CÔNG!", "Xuất sắc! Bạn đã phá giải cờ thế #" .. tostring(G.puzzleIdx) .. ": " .. pz.Title, "win")
				return
			elseif step and step.reply then
				G.puzzleStep += 1
				G.aiThinking = true
				task.delay(0.42, function()
					G.aiThinking = false
					if not G.active or G.over then return end
					local rp = step.reply
					local rPiece = G.board[rp.fr][rp.fc]
					local rCap = G.board[rp.tr][rp.tc]
					G.board[rp.tr][rp.tc] = rPiece; G.board[rp.fr][rp.fc] = nil
					G.lastMove = { fr = rp.fr, fc = rp.fc, tr = rp.tr, tc = rp.tc }
					G.turn = opp(G.turn)
					if rCap then table.insert(G.capturedB, rCap) end
					table.insert(G.notations, FN.buildNotation(rPiece or "bA", rp, rCap, false))
					FN.renderBoard()
					FN.playMoveEffects(rPiece or "bA", rp, rCap)
					FN.showToast("Chính xác! Đi tiếp nước kết liễu!", THEME.TextGreen, 2.0)
				end)
				return
			end
		else
			local snap = table.remove(G.history)
			if snap then
				G.board = snap.board; G.turn = snap.turn; G.lastMove = snap.lastMove
				G.capturedR = snap.capturedR; G.capturedB = snap.capturedB; G.halfmove = snap.halfmove
				while #G.notations > snap.notationsLen do table.remove(G.notations) end
			end
			FN.renderBoard()
			FN.showToast("Chưa chính xác! Hãy thử nước khác hoặc bấm Gợi ý.", THEME.TextRed, 2.2)
			return
		end
	end

	if isMate then
		FN.renderBoard()
		FN.playMoveEffects(piece, mv, captured)
		local winner = (mover == "r") and "Đỏ" or "Đen"
		local out = (mover == saveState.PlayerSide) and "win" or "loss"
		local inChk = FN.isInCheck(G.board, G.turn)
		local ttl = inChk and "CHIẾU BÍ!" or "HẾT NƯỚC ĐI!"
		FN.finishGame(ttl, winner .. " giành chiến thắng sau " .. tostring(math.ceil(#G.notations / 2)) .. " lượt!", out)
		return
	elseif G.posCounts[pKey] >= 3 then
		FN.renderBoard()
		FN.finishGame("HÒA CỜ!", "Hòa do lặp lại cùng một thế cờ 3 lần.", "draw")
		return
	elseif G.halfmove >= 120 then
		FN.renderBoard()
		FN.finishGame("HÒA CỜ!", "Hòa theo luật 60 nước liên tiếp không ăn quân.", "draw")
		return
	end

	FN.renderBoard()
	FN.playMoveEffects(piece, mv, captured)
	FN.saveOngoingMatch()
	FN.triggerAiTurn()
end

function FN.onNodeClick(vr, vc)
	if G.over or G.aiThinking then return end
	if not G.isPuzzle and saveState.Mode == "ai" and G.turn ~= saveState.PlayerSide then return end
	local r = G.flipped and (11 - vr) or vr
	local c = G.flipped and (10 - vc) or vc

	if G.selected then
		for _, mv in ipairs(G.legalMoves) do
			if mv.tr == r and mv.tc == c then
				FN.commitMove(mv)
				return
			end
		end
	end

	local p = G.board[r][c]
	if p and string.sub(p, 1, 1) == G.turn then
		G.selected = { r = r, c = c }
		G.legalMoves = FN.genLegalMovesForPiece(G.board, r, c)
		FN.renderBoard()
	else
		G.selected = nil
		G.legalMoves = {}
		FN.renderBoard()
	end
end

for vr = 1, 10 do
	for vc = 1, 9 do
		UI.nodes[vr][vc].Btn.MouseButton1Click:Connect(function() FN.onNodeClick(vr, vc) end)
	end
end

function FN.syncTopBtns()
	UI.evalToggleBtn.Visible = G.active and not G.isPuzzle
	UI.evalToggleLbl.Text = saveState.ShowEval and "Ưu thế: BẬT" or "Ưu thế: TẮT"
	UI.resignTopBtn.Visible = G.active and not G.isPuzzle
end

function FN.startNewGame()
	G.isPuzzle = (saveState.Mode == "puzzle")
	G.board = {}
	for r = 1, 10 do G.board[r] = {} end

	if G.isPuzzle then
		G.puzzleIdx = math.clamp(saveState.PuzzleIdx or 1, 1, #PUZZLES)
		G.puzzleStep = 1
		local pz = PUZZLES[G.puzzleIdx]
		for _, pc in ipairs(pz.Pieces) do G.board[pc[1]][pc[2]] = pc[3] end
		G.turn = pz.Side
		G.flipped = (pz.Side == "b")
	else
		local back = { "R", "H", "E", "A", "K", "A", "E", "H", "R" }
		for c = 1, 9 do
			G.board[1][c] = "b" .. back[c]
			G.board[10][c] = "r" .. back[c]
		end
		G.board[3][2] = "bC"; G.board[3][8] = "bC"
		G.board[8][2] = "rC"; G.board[8][8] = "rC"
		for c = 1, 9, 2 do
			G.board[4][c] = "bP"
			G.board[7][c] = "rP"
		end
		G.turn = "r"
		G.flipped = (saveState.Mode == "ai" and saveState.PlayerSide == "b")
		saveState.SavedMatch = nil
		FN.saveData()
	end

	G.halfmove = 0
	G.posCounts = {}
	G.posCounts[FN.boardKey(G.board, G.turn)] = 1
	G.selected = nil; G.legalMoves = {}; G.lastMove = nil; G.hintMove = nil
	G.history = {}; G.notations = {}; G.capturedR = {}; G.capturedB = {}
	G.over = false; G.resultText = ""; G.aiThinking = false
	G.timeR = G.isPuzzle and 0 or saveState.TimeLimit
	G.timeB = G.isPuzzle and 0 or saveState.TimeLimit
	G.active = true
	endOv.Visible = false; lobbyPage.Visible = false; gamePage.Visible = true
	FN.syncTopBtns()
	FN.renderBoard()
	if not G.isPuzzle then FN.triggerAiTurn() end
end

function FN.resumeSavedGame()
	local sm = saveState.SavedMatch
	if type(sm) ~= "table" or type(sm.boardStr) ~= "string" then FN.startNewGame(); return end
	saveState.Mode = (sm.mode == "pvp") and "pvp" or "ai"
	saveState.Diff = sm.diff or saveState.Diff
	saveState.PlayerSide = sm.playerSide or "r"
	saveState.TimeLimit = sm.timeLimit or 0
	G.isPuzzle = false
	G.board = FN.deserializeBoard(sm.boardStr)
	G.turn = (sm.turn == "b") and "b" or "r"
	G.lastMove = sm.lastMove
	G.capturedR = sm.capturedR or {}
	G.capturedB = sm.capturedB or {}
	G.notations = sm.notations or {}
	G.halfmove = sm.halfmove or 0
	G.posCounts = {}; G.posCounts[FN.boardKey(G.board, G.turn)] = 1
	G.timeR = sm.timeR or 0; G.timeB = sm.timeB or 0
	G.selected = nil; G.legalMoves = {}; G.hintMove = nil; G.history = {}
	G.over = false; G.resultText = ""; G.aiThinking = false
	G.flipped = (saveState.Mode == "ai" and saveState.PlayerSide == "b")
	G.active = true
	endOv.Visible = false; lobbyPage.Visible = false; gamePage.Visible = true
	FN.syncTopBtns()
	FN.renderBoard()
	FN.showToast("Đã khôi phục ván Cờ Tướng đang chơi dở!", THEME.TextCyan, 2.0)
	FN.triggerAiTurn()
end

function FN.goLobby()
	FN.saveOngoingMatch()
	G.active = false; G.aiThinking = false
	endOv.Visible = false; gamePage.Visible = false; lobbyPage.Visible = true
	FN.syncTopBtns()
	UI.statusPill.Text = "Chọn chế độ & bắt đầu ván mới"
	UI.statusPill.TextColor3 = THEME.TextCyan
	FN.refreshLobbyStats()
end

function FN.undoMove()
	if G.aiThinking then return end
	if #G.history == 0 then FN.showToast("Chưa có nước đi nào để quay lại!", THEME.TextRed, 1.6); return end
	local steps = (not G.isPuzzle and saveState.Mode == "ai" and #G.history >= 2 and G.turn == saveState.PlayerSide) and 2 or 1
	local snap = nil
	for _ = 1, steps do if #G.history > 0 then snap = table.remove(G.history) end end
	if not snap then return end
	G.board = snap.board; G.turn = snap.turn; G.lastMove = snap.lastMove
	G.capturedR = snap.capturedR; G.capturedB = snap.capturedB; G.halfmove = snap.halfmove
	while #G.notations > snap.notationsLen do table.remove(G.notations) end
	G.selected = nil; G.legalMoves = {}; G.hintMove = nil; G.over = false; endOv.Visible = false
	FN.renderBoard()
	FN.showToast("Đã đi lại nước trước!", THEME.TextCyan, 1.5)
end

-- Hop thoai xac nhan (Van Moi / Ve Sanh / Dau Hang)
local confirmFn = nil
local confOv = Instance.new("TextButton")
confOv.Size = UDim2.fromScale(1, 1); confOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18); confOv.BackgroundTransparency = 0.44
confOv.Text = ""; confOv.AutoButtonColor = false; confOv.Active = true; confOv.Modal = true; confOv.Visible = false; confOv.ZIndex = 62; confOv.Parent = mainFrame
local confBox = Instance.new("Frame")
confBox.Size = UDim2.fromOffset(366, 152); confBox.Position = UDim2.fromScale(0.5, 0.5); confBox.AnchorPoint = Vector2.new(0.5, 0.5)
confBox.BackgroundColor3 = Color3.fromRGB(22, 24, 48); confBox.BorderSizePixel = 0; confBox.ZIndex = 63; confBox.Parent = confOv
addCorner(confBox, 14); addStroke(confBox, THEME.TextGold, 2.2)
local confTtl = Instance.new("TextLabel")
confTtl.Size = UDim2.new(1, -24, 0, 28); confTtl.Position = UDim2.fromOffset(12, 12); confTtl.BackgroundTransparency = 1
confTtl.Text = "XÁC NHẬN"; confTtl.TextColor3 = THEME.TextGold; confTtl.Font = THEME.FontBold; confTtl.TextSize = 15; confTtl.ZIndex = 64; confTtl.Parent = confBox
local confMsg = Instance.new("TextLabel")
confMsg.Size = UDim2.new(1, -28, 0, 44); confMsg.Position = UDim2.fromOffset(14, 42); confMsg.BackgroundTransparency = 1
confMsg.Text = ""; confMsg.TextColor3 = THEME.TextMain; confMsg.Font = THEME.FontHead; confMsg.TextSize = 12; confMsg.TextWrapped = true; confMsg.ZIndex = 64; confMsg.Parent = confBox
local confCancelBtn = makeArcadeBtn(confBox, "HỦY BỎ", UDim2.fromOffset(154, 38), UDim2.fromOffset(20, 98), Color3.fromRGB(78, 92, 134), Color3.fromRGB(48, 56, 86), 9, { TextSize = 12, ZIndex = 64 })
local confOkBtn, confOkLbl = makeArcadeBtn(confBox, "ĐỒNG Ý", UDim2.fromOffset(154, 38), UDim2.fromOffset(192, 98), Color3.fromRGB(226, 66, 74), Color3.fromRGB(146, 26, 36), 9, { TextSize = 12, ZIndex = 64 })
confCancelBtn.MouseButton1Click:Connect(function() confOv.Visible = false; confirmFn = nil end)
confOv.MouseButton1Click:Connect(function() confOv.Visible = false; confirmFn = nil end)
confOkBtn.MouseButton1Click:Connect(function() local a = confirmFn; confOv.Visible = false; confirmFn = nil; if a then a() end end)

function FN.askConfirm(t, m, okTxt, cb)
	if G.over then cb(); return end
	confTtl.Text = t; confMsg.Text = m; confOkLbl.Text = okTxt or "ĐỒNG Ý"; confirmFn = cb; confOv.Visible = true
end

playBtn.MouseButton1Click:Connect(FN.startNewGame)
resumeBtn.MouseButton1Click:Connect(FN.resumeSavedGame)
endReplayBtn.MouseButton1Click:Connect(FN.startNewGame)
endLobbyBtn.MouseButton1Click:Connect(FN.goLobby)
undoBtn.MouseButton1Click:Connect(FN.undoMove)
newBtn.MouseButton1Click:Connect(function() FN.askConfirm("TẠO VÁN MỚI", "Bạn có chắc muốn tạo ván Cờ Tướng mới? Ván hiện tại sẽ bị hủy.", "VÁN MỚI", FN.startNewGame) end)
lobbyBtn.MouseButton1Click:Connect(function() FN.askConfirm("QUAY VỀ SẢNH", "Bạn có chắc muốn quay về sảnh? Ván hiện tại sẽ tự động lưu.", "VỀ SẢNH", FN.goLobby) end)

styleToggleBtn.MouseButton1Click:Connect(function()
	saveState.PieceStyle = (saveState.PieceStyle == "vi") and "zh" or "vi"
	FN.saveData()
	UI.styleToggleLbl.Text = (saveState.PieceStyle == "vi") and "Chữ: Việt" or "Chữ: Hán"
	if G.active then
		UI.topCard.AvatarSide = ""
		UI.botCard.AvatarSide = ""
		FN.renderBoard()
	end
	FN.showToast((saveState.PieceStyle == "vi") and "Đã chuyển mặt quân sang Chữ Việt" or "Đã chuyển mặt quân sang Chữ Hán", THEME.TextGold, 1.5)
end)

evalToggleBtn.MouseButton1Click:Connect(function()
	saveState.ShowEval = not saveState.ShowEval
	FN.saveData(); FN.syncTopBtns(); FN.updateEvalBar()
end)
resignTopBtn.MouseButton1Click:Connect(function()
	if G.over or G.isPuzzle then return end
	FN.askConfirm("ĐẦU HÀNG", "Bạn có chắc muốn nhận thua ván cờ này?", "ĐẦU HÀNG", function()
		local loser = (saveState.Mode == "ai") and saveState.PlayerSide or G.turn
		local winner = (loser == "r") and "Đen" or "Đỏ"
		FN.finishGame("ĐẦU HÀNG!", winner .. " giành chiến thắng do đối thủ đầu hàng.", "loss")
	end)
end)

hintBtn.MouseButton1Click:Connect(function()
	if G.over or G.aiThinking then return end
	if G.isPuzzle then
		local pz = PUZZLES[G.puzzleIdx]
		local st = pz and pz.Steps[G.puzzleStep]
		if st then
			G.hintMove = { fr = st.fr, fc = st.fc, tr = st.tr, tc = st.tc }
			local pc = G.board[st.fr][st.fc]
			local pn = pc and PIECE_NAME_VI[string.sub(pc, 2, 2)] or "Quân"
			FN.showToast("Gợi ý cờ thế: Đi " .. pn .. " theo ô sáng xanh!", THEME.TextGold, 2.5)
			FN.renderBoard()
		end
		return
	end
	G.aiThinking = true
	FN.showToast("Đang phân tích nước đi tối ưu...", THEME.TextPurple, 1.4)
	local sb = FN.cloneBoard(G.board)
	local ts = G.turn
	task.spawn(function()
		local sNot = {}
		for _, nt in ipairs(G.notations) do table.insert(sNot, nt) end
		local best = FN.chooseBestMove(sb, ts, "hell", sNot)
		G.aiThinking = false
		if best and G.active and not G.over and G.turn == ts then
			G.hintMove = best
			local pc = G.board[best.fr][best.fc]
			local pn = pc and PIECE_NAME_VI[string.sub(pc, 2, 2)] or "Quân"
			FN.showToast("Gợi ý: Đi " .. pn .. " theo ô sáng xanh!", THEME.TextCyan, 2.5)
			FN.renderBoard()
		end
	end)
end)

flipBtn.MouseButton1Click:Connect(function() G.flipped = not G.flipped; FN.renderBoard() end)
themeBtn.MouseButton1Click:Connect(function()
	saveState.ThemeIdx = (saveState.ThemeIdx % #BOARD_THEMES) + 1
	FN.saveData(); FN.renderBoard()
	FN.showToast("Bàn cờ: " .. BOARD_THEMES[saveState.ThemeIdx].Name, THEME.TextGold, 1.5)
end)

-- Thu nho / Mo lai / Xac nhan thoat
local function minimizeMenu() mainFrame.Visible = false; backdrop.Visible = false; floatBtn.Visible = true end
local function restoreMenu() floatBtn.Visible = false; mainFrame.Visible = true; backdrop.Visible = true end
minBtn.MouseButton1Click:Connect(minimizeMenu)
floatBtn.MouseButton1Click:Connect(function() if not floatDragged then restoreMenu() end end)

local exitOv = Instance.new("TextButton")
exitOv.Size = UDim2.fromScale(1, 1); exitOv.BackgroundColor3 = Color3.fromRGB(6, 8, 18); exitOv.BackgroundTransparency = 0.44
exitOv.Text = ""; exitOv.AutoButtonColor = false; exitOv.Active = true; exitOv.Modal = true; exitOv.Visible = false; exitOv.ZIndex = 65; exitOv.Parent = mainFrame
local exitBox = Instance.new("Frame")
exitBox.Size = UDim2.fromOffset(350, 140); exitBox.Position = UDim2.fromScale(0.5, 0.5); exitBox.AnchorPoint = Vector2.new(0.5, 0.5)
exitBox.BackgroundColor3 = Color3.fromRGB(22, 24, 48); exitBox.BorderSizePixel = 0; exitBox.ZIndex = 66; exitBox.Parent = exitOv
addCorner(exitBox, 14); addStroke(exitBox, THEME.TextGold, 2.0)
local exitMsg = Instance.new("TextLabel")
exitMsg.Size = UDim2.new(1, -24, 0, 56); exitMsg.Position = UDim2.fromOffset(12, 14); exitMsg.BackgroundTransparency = 1
exitMsg.Text = "Bạn có chắc muốn đóng Cờ Tướng?"; exitMsg.TextColor3 = THEME.TextMain; exitMsg.Font = THEME.FontHead; exitMsg.TextSize = 14; exitMsg.TextWrapped = true; exitMsg.ZIndex = 67; exitMsg.Parent = exitBox
local exCancel = makeArcadeBtn(exitBox, "ĐÓNG", UDim2.fromOffset(146, 38), UDim2.fromOffset(20, 86), Color3.fromRGB(78, 92, 134), Color3.fromRGB(48, 56, 86), 9, { TextSize = 13, ZIndex = 67 })
local exOk = makeArcadeBtn(exitBox, "THOÁT", UDim2.fromOffset(146, 38), UDim2.fromOffset(184, 86), Color3.fromRGB(218, 62, 68), Color3.fromRGB(148, 28, 36), 9, { TextSize = 13, ZIndex = 67 })
exCancel.MouseButton1Click:Connect(function() exitOv.Visible = false end)
exitOv.MouseButton1Click:Connect(function() exitOv.Visible = false end)
exOk.MouseButton1Click:Connect(function() FN.saveOngoingMatch(); FN.saveData(); screenGui:Destroy() end)
closeBtn.MouseButton1Click:Connect(function() exitOv.Visible = true end)

track(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then minimizeMenu() else restoreMenu() end
	end
end))

local cam = workspace.CurrentCamera
if cam then track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(FN.applyScale)) end

local clockAccum = 0
track(RunService.Heartbeat:Connect(function(dt)
	if not (G.active and not G.over and not G.isPuzzle and saveState.TimeLimit > 0 and mainFrame.Visible) then return end
	if G.turn == "r" then
		G.timeR = math.max(0, G.timeR - dt)
		if G.timeR <= 0 then
			local out = (saveState.PlayerSide == "r") and "loss" or "win"
			FN.finishGame("HẾT GIỜ!", "Đỏ đã hết thời gian — Đen giành chiến thắng!", out)
			return
		end
	else
		G.timeB = math.max(0, G.timeB - dt)
		if G.timeB <= 0 then
			local out = (saveState.PlayerSide == "b") and "loss" or "win"
			FN.finishGame("HẾT GIỜ!", "Đen đã hết thời gian — Đỏ giành chiến thắng!", out)
			return
		end
	end
	clockAccum += dt
	if clockAccum >= 0.5 then
		clockAccum = 0
		local topSide = G.flipped and "r" or "b"
		local botSide = G.flipped and "b" or "r"
		UI.topCard.Clock.Text = fmtClock(topSide == "r" and G.timeR or G.timeB)
		UI.botCard.Clock.Text = fmtClock(botSide == "r" and G.timeR or G.timeB)
	end
end))

screenGui.Destroying:Connect(function()
	G.active = false
	for _, c in ipairs(connections) do if c.Connected then c:Disconnect() end end
end)

FN.refreshLobbyStats()
end)

if not _ok then
	local errMsg = "[CoTuong v1.2 ERROR]: " .. tostring(_err)
	warn(errMsg)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = (typeof(gethui) == "function" and select(2, pcall(gethui))) or (lp and lp:FindFirstChildOfClass("PlayerGui"))
		if pg then
			local eg = Instance.new("ScreenGui")
			eg.Name = "CoTuong_ErrBox"; eg.DisplayOrder = 2147483647; eg.Parent = pg
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.86, 0, 0, 72); lbl.Position = UDim2.new(0.07, 0, 0.08, 0)
			lbl.BackgroundColor3 = Color3.fromRGB(148, 28, 36); lbl.TextColor3 = Color3.fromRGB(245, 245, 245)
			lbl.TextWrapped = true; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.Text = errMsg; lbl.Parent = eg
			task.delay(10, function() pcall(function() eg:Destroy() end) end)
		end
	end)
end
