-- ============================================================
-- SNAKE ARCADE v10.12 - TACH RIENG TUNG SKIN TRONG BANG TI LE QUAY TRUNG (1 O SKIN XOAY PHIEN TREN VONG QUAY)
-- Tu dong luu ngam (giu nguyen tien trinh cu) | Phim tat PC: RightShift
-- ============================================================
local _ok, _err = pcall(function()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local GUI_NAME = "SnakeArcadePro_Standalone"
local SAVE_FILE = "SnakeArcadePro_Save_" .. tostring(player.UserId) .. ".json"

local THEME = {
	Outline    = Color3.fromRGB(10, 12, 20),
	TextMain   = Color3.fromRGB(214, 218, 224),
	TextMuted  = Color3.fromRGB(156, 166, 186),
	TextGold   = Color3.fromRGB(214, 180, 64),
	TextGem    = Color3.fromRGB(108, 190, 210),
	TextRuby   = Color3.fromRGB(204, 118, 226),
	TextGreen  = Color3.fromRGB(104, 198, 134),
	TextRed    = Color3.fromRGB(210, 102, 108),
	TextPurple = Color3.fromRGB(182, 136, 214),
	TextBlue   = Color3.fromRGB(98, 172, 214),
	FontHead   = Enum.Font.GothamSemibold,
	FontBody   = Enum.Font.GothamMedium,
}

local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then
		local canWrite = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = coreGui
			f:Destroy()
		end)
		if canWrite then return coreGui end
	end
	return player:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

local function formatNum(n)
	local s = tostring(math.floor(n or 0))
	local k
	while true do
		s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
		if k == 0 then break end
	end
	return s
end

-- ============================================================
-- BAC HIEM & 27 SKIN RAN (HO TRO THEM SKIN BI MAT MUA BANG HONG NGOC SAU NAY)
-- ============================================================
local RARITY_ORDER = { "All", "Common", "Rare", "Epic", "Legendary", "Mythic", "Mystic", "Secret", "Supreme" }

local RARITIES = {
	All       = { Label = "Tất cả",      Color = Color3.fromRGB(184, 192, 206), BonusText = "" },
	Common    = { Label = "Thường",      Color = Color3.fromRGB(158, 170, 188), BonusText = "" },
	Rare      = { Label = "Hiếm",        Color = Color3.fromRGB(96, 172, 214),  BonusText = "+15% Xu" },
	Epic      = { Label = "Sử Thi",      Color = Color3.fromRGB(180, 134, 212), BonusText = "+35% Xu" },
	Legendary = { Label = "Huyền Thoại", Color = Color3.fromRGB(214, 180, 66),  BonusText = "+60% Xu" },
	Mythic    = { Label = "Thần Thoại",  Color = Color3.fromRGB(212, 98, 122),  BonusText = "+100% Xu & +1 KC/150đ" },
	Mystic    = { Label = "Thần Bí",     Color = Color3.fromRGB(72, 214, 206),  BonusText = "+350% Xu & +1 KC/120đ" },
	Secret    = { Label = "Bí Mật",      Color = Color3.fromRGB(214, 92, 232),  BonusText = "+150% Xu & +1 KC/100đ" },
	Supreme   = { Label = "Tối Thượng",  Color = Color3.fromRGB(255, 212, 68),  BonusText = "+500% Xu & +1 KC/80đ" },
}

local SKINS = {
	-- BAC THUONG (THIET KE DON GIAN, KHONG PHU KIEN PHUC TAP)
	{ Id = "classic_green",  Name = "Rắn Xanh Lá",       Rarity = "Common", CoinMult = 1.00, Price = 0,     Currency = "Coins", HeadColor = Color3.fromRGB(52, 198, 66),  Body1 = Color3.fromRGB(36, 178, 56),  Body2 = Color3.fromRGB(118, 210, 92) },
	{ Id = "classic_gold",   Name = "Rắn Ong Vàng",      Rarity = "Common", CoinMult = 1.05, Price = 800,   Currency = "Coins", HeadColor = Color3.fromRGB(214, 178, 42), Body1 = Color3.fromRGB(205, 162, 28), Body2 = Color3.fromRGB(36, 32, 30) },
	{ Id = "mint_slime",     Name = "Rắn Bạc Hà",        Rarity = "Common", CoinMult = 1.08, Price = 1200,  Currency = "Coins", HeadColor = Color3.fromRGB(92, 216, 178), Body1 = Color3.fromRGB(64, 196, 158), Body2 = Color3.fromRGB(162, 224, 204) },
	{ Id = "watermelon",     Name = "Rắn Dưa Hấu",       Rarity = "Common", CoinMult = 1.10, Price = 1500,  Currency = "Coins", HeadColor = Color3.fromRGB(208, 68, 82),  Body1 = Color3.fromRGB(208, 68, 82),  Body2 = Color3.fromRGB(42, 178, 88), Body3 = Color3.fromRGB(26, 26, 32) },
	{ Id = "classic_red",    Name = "Rắn Ác Quỷ Đỏ",     Rarity = "Common", CoinMult = 1.15, Price = 2500,  Currency = "Coins", HeadColor = Color3.fromRGB(210, 52, 58),  Body1 = Color3.fromRGB(192, 42, 46),  Body2 = Color3.fromRGB(216, 204, 204), Style = "Devil", EyeColor = Color3.fromRGB(22, 12, 16) },

	-- BAC HIEM (CO TAI THU, VAY CA, TINH THE, SUNG)
	{ Id = "classic_blue",   Name = "Rắn Băng Tuyết",    Rarity = "Rare",   CoinMult = 1.20, Price = 4500,  Currency = "Coins", HeadColor = Color3.fromRGB(48, 152, 215), Body1 = Color3.fromRGB(34, 124, 200), Body2 = Color3.fromRGB(122, 192, 218), Style = "Ice" },
	{ Id = "koi_fish",       Name = "Rắn Cá Koi",        Rarity = "Rare",   CoinMult = 1.25, Price = 6500,  Currency = "Coins", HeadColor = Color3.fromRGB(216, 212, 206),Body1 = Color3.fromRGB(214, 108, 42), Body2 = Color3.fromRGB(214, 210, 205), Body3 = Color3.fromRGB(198, 52, 46), Style = "Koi" },
	{ Id = "panda",          Name = "Rắn Gấu Trúc",      Rarity = "Rare",   CoinMult = 1.30, Price = 9000,  Currency = "Coins", HeadColor = Color3.fromRGB(214, 216, 222),Body1 = Color3.fromRGB(214, 216, 222),Body2 = Color3.fromRGB(32, 34, 44), Style = "Panda" },
	{ Id = "bee_queen",      Name = "Rắn Ong Chúa",      Rarity = "Rare",   CoinMult = 1.32, Price = 10500, Currency = "Coins", HeadColor = Color3.fromRGB(222, 186, 44), Body1 = Color3.fromRGB(218, 176, 36), Body2 = Color3.fromRGB(34, 30, 32), GlowColor = Color3.fromRGB(216, 184, 52), Style = "Crown" },
	{ Id = "classic_purple", Name = "Rắn Hắc Long Tím",  Rarity = "Rare",   CoinMult = 1.35, Price = 12000, Currency = "Coins", HeadColor = Color3.fromRGB(152, 74, 215), Body1 = Color3.fromRGB(132, 54, 198), Body2 = Color3.fromRGB(186, 128, 216), Style = "DarkHorn" },
	{ Id = "zombie",         Name = "Rắn Zombie",        Rarity = "Rare",   CoinMult = 1.40, Price = 15000, Currency = "Coins", HeadColor = Color3.fromRGB(96, 168, 90),  Body1 = Color3.fromRGB(76, 152, 70),  Body2 = Color3.fromRGB(148, 198, 62), Body3 = Color3.fromRGB(112, 72, 66), Style = "Zombie" },
	{ Id = "free_emerald",   Name = "Ngọc Lục Bảo",      Rarity = "Rare",   CoinMult = 1.45, GemAdd = 1, FreeOnly = true, UnlockText = "ĐIỂM DANH NGÀY 7", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(32, 192, 126), Body1 = Color3.fromRGB(22, 156, 102), Body2 = Color3.fromRGB(112, 218, 164), Body3 = Color3.fromRGB(212, 188, 72), GlowColor = Color3.fromRGB(64, 206, 144), Style = "Ice" },
	{ Id = "code_neon",      Name = "Rắn Neon Code",     Rarity = "Rare",   CoinMult = 1.35, FreeOnly = true, UnlockText = "NHẬP GIFTCODE", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(38, 196, 214), Body1 = Color3.fromRGB(28, 148, 198), Body2 = Color3.fromRGB(102, 218, 224), Body3 = Color3.fromRGB(24, 34, 58), GlowColor = Color3.fromRGB(62, 204, 220), Style = "Cyber" },

	-- BAC SU THI (PHU KIEN DOC DAO, VIEN PHAT SANG)
	{ Id = "kitty",          Name = "Rắn Mèo Nơ Hồng",   Rarity = "Epic",   CoinMult = 1.50, Price = 22000, Currency = "Coins", HeadColor = Color3.fromRGB(220, 202, 212),Body1 = Color3.fromRGB(208, 104, 158),Body2 = Color3.fromRGB(222, 194, 208), Style = "Kitty" },
	{ Id = "pumpkin",        Name = "Rắn Bí Ngô",        Rarity = "Epic",   CoinMult = 1.60, Price = 32000, Currency = "Coins", HeadColor = Color3.fromRGB(212, 108, 32), Body1 = Color3.fromRGB(196, 86, 22),  Body2 = Color3.fromRGB(138, 52, 20), Style = "Pumpkin", EyeColor = Color3.fromRGB(214, 196, 110) },
	{ Id = "deer_dragon",    Name = "Thanh Long Hươu",   Rarity = "Epic",   CoinMult = 1.65, GemAdd = 1, Price = 55,  Currency = "Gems",  HeadColor = Color3.fromRGB(30, 176, 192), Body1 = Color3.fromRGB(22, 148, 176), Body2 = Color3.fromRGB(20, 52, 76), Style = "Antlers", GlowColor = Color3.fromRGB(56, 182, 204) },
	{ Id = "sakura_snake",   Name = "Rắn Hoa Anh Đào",   Rarity = "Epic",   CoinMult = 1.70, GemAdd = 1, Price = 70,  Currency = "Gems",  HeadColor = Color3.fromRGB(226, 168, 196),Body1 = Color3.fromRGB(218, 132, 176),Body2 = Color3.fromRGB(228, 196, 212), Body3 = Color3.fromRGB(196, 86, 142), GlowColor = Color3.fromRGB(222, 142, 184), Style = "Kitty" },
	{ Id = "unicorn",        Name = "Rắn Kỳ Lân",        Rarity = "Epic",   CoinMult = 1.75, GemAdd = 1, Price = 85,  Currency = "Gems",  HeadColor = Color3.fromRGB(218, 204, 222),Body1 = Color3.fromRGB(206, 142, 214),Body2 = Color3.fromRGB(142, 206, 214), Body3 = Color3.fromRGB(216, 204, 126), Style = "Unicorn", GlowColor = Color3.fromRGB(196, 118, 212) },
	{ Id = "skull",          Name = "Rắn Đầu Lâu",       Rarity = "Epic",   CoinMult = 1.85, GemAdd = 1, Price = 120, Currency = "Gems",  HeadColor = Color3.fromRGB(210, 210, 216),Body1 = Color3.fromRGB(28, 28, 38),   Body2 = Color3.fromRGB(206, 206, 214), Style = "Skull", EyeColor = Color3.fromRGB(206, 54, 54) },
	{ Id = "free_sunset",    Name = "Hỏa Hoàng Hôn",     Rarity = "Epic",   CoinMult = 1.90, GemAdd = 2, RubyChance = 1, FreeOnly = true, UnlockText = "ONLINE 60 PHÚT", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(218, 92, 68), Body1 = Color3.fromRGB(204, 64, 96), Body2 = Color3.fromRGB(222, 152, 54), Body3 = Color3.fromRGB(132, 46, 124), GlowColor = Color3.fromRGB(216, 118, 66), Style = "Flame" },
	{ Id = "code_royal",     Name = "Rắn Hoàng Gia",     Rarity = "Epic",   CoinMult = 1.65, GemAdd = 1, FreeOnly = true, UnlockText = "NHẬP GIFTCODE", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(118, 56, 204), Body1 = Color3.fromRGB(92, 42, 178), Body2 = Color3.fromRGB(214, 178, 54), Body3 = Color3.fromRGB(214, 216, 224), GlowColor = Color3.fromRGB(210, 176, 56), Style = "Crown" },

	-- BAC HUYEN THOAI (VUONG MIEN, RONG LUA/BANG, BONG MA TANG HINH, CUC QUANG)
	{ Id = "king_snake",     Name = "Vua Rắn Hoàng Kim", Rarity = "Legendary", CoinMult = 1.90, GemAdd = 1, Price = 45000, Currency = "Coins", HeadColor = Color3.fromRGB(214, 174, 42), Body1 = Color3.fromRGB(202, 152, 26), Body2 = Color3.fromRGB(216, 200, 118), GlowColor = Color3.fromRGB(206, 172, 46), Style = "Crown" },
	{ Id = "fire_dragon",    Name = "Rồng Dung Nham",    Rarity = "Legendary", CoinMult = 2.10, GemAdd = 2, RubyChance = 1, Price = 200, Currency = "Gems", HeadColor = Color3.fromRGB(48, 36, 44),   Body1 = Color3.fromRGB(36, 26, 30),   Body2 = Color3.fromRGB(212, 108, 32), Body3 = Color3.fromRGB(202, 68, 48), EyeColor = Color3.fromRGB(218, 122, 34), GlowColor = Color3.fromRGB(210, 132, 62), Style = "Flame" },
	{ Id = "ghost_snake",    Name = "Rắn Bóng Ma",       Rarity = "Legendary", CoinMult = 2.25, GemAdd = 2, RubyChance = 1, Price = 260, Currency = "Gems", HeadColor = Color3.fromRGB(196, 212, 222),Body1 = Color3.fromRGB(162, 198, 216),Body2 = Color3.fromRGB(206, 216, 224), BodyAlpha = 0.34, GlowColor = Color3.fromRGB(126, 174, 212), EyeColor = Color3.fromRGB(62, 166, 210) },
	{ Id = "storm_dragon",   Name = "Rồng Sấm Sét",      Rarity = "Legendary", CoinMult = 2.35, GemAdd = 3, RubyChance = 1, Price = 300, Currency = "Gems", HeadColor = Color3.fromRGB(36, 88, 196),  Body1 = Color3.fromRGB(30, 72, 172),  Body2 = Color3.fromRGB(224, 196, 56), Body3 = Color3.fromRGB(82, 186, 224), EyeColor = Color3.fromRGB(232, 214, 84), GlowColor = Color3.fromRGB(96, 192, 228), Style = "Flame" },
	{ Id = "ice_dragon",     Name = "Rồng Pha Lê Băng",  Rarity = "Legendary", CoinMult = 2.40, GemAdd = 3, RubyChance = 2, Price = 340, Currency = "Gems", HeadColor = Color3.fromRGB(64, 182, 218), Body1 = Color3.fromRGB(26, 148, 204), Body2 = Color3.fromRGB(184, 214, 222), GlowColor = Color3.fromRGB(112, 188, 216), Style = "Ice" },
	{ Id = "free_aurora",    Name = "Cực Quang Băng",    Rarity = "Legendary", CoinMult = 2.55, GemAdd = 3, RubyChance = 2, FreeOnly = true, UnlockText = "ĐẠT CẤP 30", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(42, 186, 212), Body1 = Color3.fromRGB(54, 196, 156), Body2 = Color3.fromRGB(122, 96, 218), Body3 = Color3.fromRGB(186, 220, 228), EyeColor = Color3.fromRGB(196, 226, 232), GlowColor = Color3.fromRGB(72, 204, 186), Style = "Star" },
	{ Id = "code_shadow",    Name = "Rắn Bóng Tối",      Rarity = "Legendary", CoinMult = 2.00, GemAdd = 2, FreeOnly = true, UnlockText = "NHẬP GIFTCODE", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(34, 36, 52), Body1 = Color3.fromRGB(26, 28, 44), Body2 = Color3.fromRGB(118, 86, 206), Body3 = Color3.fromRGB(72, 56, 138), EyeColor = Color3.fromRGB(168, 118, 224), GlowColor = Color3.fromRGB(132, 92, 214), Style = "DarkHorn" },

	-- BAC THAN THOAI (SAMURAI, NGAN HA, HOANG DE, THIEN THAN, PHUONG HOANG, VONG QUY DAO)
	{ Id = "galaxy",         Name = "Rắn Ngân Hà",       Rarity = "Mythic", CoinMult = 2.95, GemAdd = 4, GemBonus = true, RubyChance = 3, Price = 550,  Currency = "Gems", HeadColor = Color3.fromRGB(52, 30, 114),  Body1 = Color3.fromRGB(42, 24, 98),   Body2 = Color3.fromRGB(124, 64, 204), Body3 = Color3.fromRGB(64, 168, 212), EyeColor = Color3.fromRGB(112, 204, 216), GlowColor = Color3.fromRGB(158, 92, 212), Style = "Star" },
	{ Id = "samurai",        Name = "Rắn Samurai Đỏ",    Rarity = "Mythic", CoinMult = 3.20, GemAdd = 4, GemBonus = true, RubyChance = 3, Price = 700,  Currency = "Gems", HeadColor = Color3.fromRGB(178, 36, 44),  Body1 = Color3.fromRGB(152, 32, 38),  Body2 = Color3.fromRGB(44, 38, 46), Body3 = Color3.fromRGB(206, 172, 54), Style = "Samurai", EyeColor = Color3.fromRGB(214, 186, 68), GlowColor = Color3.fromRGB(204, 168, 52) },
	{ Id = "golden_dragon",  Name = "Rồng Vàng Hoàng Đế",Rarity = "Mythic", CoinMult = 3.45, GemAdd = 5, GemBonus = true, RubyChance = 3, Price = 900,  Currency = "Gems", HeadColor = Color3.fromRGB(216, 172, 34), Body1 = Color3.fromRGB(204, 146, 24), Body2 = Color3.fromRGB(218, 204, 118), GlowColor = Color3.fromRGB(212, 192, 108), Style = "Crown" },
	{ Id = "angel",          Name = "Rắn Thiên Thần",    Rarity = "Mythic", CoinMult = 3.70, GemAdd = 5, GemBonus = true, RubyChance = 4, Price = 1150, Currency = "Gems", HeadColor = Color3.fromRGB(218, 214, 204),Body1 = Color3.fromRGB(214, 214, 218),Body2 = Color3.fromRGB(208, 176, 52), Style = "Angel", GlowColor = Color3.fromRGB(212, 194, 114) },
	{ Id = "phoenix",        Name = "Phượng Hoàng Lửa",  Rarity = "Mythic", CoinMult = 4.00, GemAdd = 6, GemBonus = true, RubyChance = 4, Price = 1450, Currency = "Gems", HeadColor = Color3.fromRGB(208, 72, 34),  Body1 = Color3.fromRGB(196, 52, 34),  Body2 = Color3.fromRGB(214, 142, 34), Body3 = Color3.fromRGB(216, 188, 66), Style = "Phoenix", EyeColor = Color3.fromRGB(218, 204, 92), GlowColor = Color3.fromRGB(212, 134, 46) },
	{ Id = "free_celestial", Name = "Thần Long Cực Hạn", Rarity = "Mythic", CoinMult = 4.20, GemAdd = 6, GemBonus = true, RubyChance = 5, RubyAdd = 1, FreeOnly = true, UnlockText = "KỶ LỤC 1,500Đ", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(32, 42, 92), Body1 = Color3.fromRGB(48, 156, 212), Body2 = Color3.fromRGB(218, 184, 56), Body3 = Color3.fromRGB(214, 222, 232), EyeColor = Color3.fromRGB(224, 204, 92), GlowColor = Color3.fromRGB(92, 198, 224), Style = "Cosmic" },
	{ Id = "cosmic_god",     Name = "Thần Vũ Trụ",       Rarity = "Mythic", CoinMult = 4.35, GemAdd = 7, GemBonus = true, RubyChance = 5, Price = 1850, Currency = "Gems", HeadColor = Color3.fromRGB(28, 16, 68),   Body1 = Color3.fromRGB(34, 18, 86),   Body2 = Color3.fromRGB(208, 176, 48), Body3 = Color3.fromRGB(154, 86, 206), EyeColor = Color3.fromRGB(214, 196, 110), GlowColor = Color3.fromRGB(206, 174, 52), Style = "Cosmic" },
	{ Id = "void_emperor",   Name = "Đế Vương Hư Không", Rarity = "Mythic", CoinMult = 4.70, GemAdd = 8, GemBonus = true, RubyChance = 6, Price = 2400, Currency = "Gems", HeadColor = Color3.fromRGB(20, 14, 34),   Body1 = Color3.fromRGB(28, 18, 48),   Body2 = Color3.fromRGB(132, 54, 196), Body3 = Color3.fromRGB(76, 32, 132), Style = "Void", EyeColor = Color3.fromRGB(192, 116, 216), GlowColor = Color3.fromRGB(154, 78, 212) },

	-- BAC THAN BI (HIEU UNG DOI MAU LANG KINH, NHAT THUC, THOI GIAN, TINH LINH)
	{ Id = "mystic_prism",   Name = "Rắn Lăng Kính",     Rarity = "Mystic", CoinMult = 4.90, GemAdd = 8,  GemBonus = true, GemStep = 120, RubyChance = 6, RubyAdd = 1, Price = 2800, Currency = "Gems",   Rainbow = true, HeadColor = Color3.fromRGB(96, 214, 218), Body1 = Color3.fromRGB(96, 214, 218), Body2 = Color3.fromRGB(186, 92, 224), Body3 = Color3.fromRGB(224, 192, 72), GlowColor = Color3.fromRGB(118, 220, 216), Style = "Star" },
	{ Id = "mystic_eclipse", Name = "Nhật Thực Hắc Kim", Rarity = "Mystic", CoinMult = 5.10, GemAdd = 8,  GemBonus = true, GemStep = 120, RubyChance = 7, RubyAdd = 1, Price = 10,   Currency = "Rubies", HeadColor = Color3.fromRGB(20, 18, 28),   Body1 = Color3.fromRGB(24, 20, 32),   Body2 = Color3.fromRGB(226, 176, 44), Body3 = Color3.fromRGB(168, 86, 26),  EyeColor = Color3.fromRGB(234, 192, 62),  GlowColor = Color3.fromRGB(228, 182, 52),  Style = "Cosmic" },
	{ Id = "mystic_chrono",  Name = "Thần Thời Gian",    Rarity = "Mystic", CoinMult = 5.40, GemAdd = 9,  GemBonus = true, GemStep = 115, RubyChance = 8, RubyAdd = 1, Price = 15,   Currency = "Rubies", Glitch = true, HeadColor = Color3.fromRGB(24, 44, 62),   Body1 = Color3.fromRGB(56, 204, 198), Body2 = Color3.fromRGB(218, 184, 58), Body3 = Color3.fromRGB(28, 48, 76),   EyeColor = Color3.fromRGB(112, 226, 218), GlowColor = Color3.fromRGB(72, 214, 206),  Style = "Void" },
	{ Id = "mystic_astral",  Name = "Tinh Linh Thần Bí", Rarity = "Mystic", CoinMult = 5.75, GemAdd = 10, GemBonus = true, GemStep = 110, RubyChance = 9, RubyAdd = 1, Price = 22,   Currency = "Rubies", BodyAlpha = 0.28, HeadColor = Color3.fromRGB(92, 214, 212), Body1 = Color3.fromRGB(68, 196, 206), Body2 = Color3.fromRGB(168, 126, 224),Body3 = Color3.fromRGB(212, 226, 232), EyeColor = Color3.fromRGB(216, 232, 236), GlowColor = Color3.fromRGB(96, 220, 216),  Style = "Angel" },
	{ Id = "mystic_kitsune", Name = "Hồ Ly Cửu Vĩ",      Rarity = "Mystic", CoinMult = 6.10, GemAdd = 11, GemBonus = true, GemStep = 105, RubyChance = 10, RubyAdd = 2, FreeOnly = true, UnlockText = "VÒNG QUAY MAY MẮN", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(246, 244, 250), Body1 = Color3.fromRGB(244, 242, 248), Body2 = Color3.fromRGB(226, 56, 72),   Body3 = Color3.fromRGB(248, 202, 66),  EyeColor = Color3.fromRGB(255, 184, 38),  GlowColor = Color3.fromRGB(255, 118, 96),  Style = "MysticKitsune" },
	{ Id = "mystic_lotus",   Name = "Liên Hoa Thần Mộc", Rarity = "Mystic", CoinMult = 6.50, GemAdd = 12, GemBonus = true, GemStep = 100, RubyChance = 12, RubyAdd = 2, FreeOnly = true, UnlockText = "VÒNG QUAY MAY MẮN", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(36, 178, 156),  Body1 = Color3.fromRGB(42, 198, 168),  Body2 = Color3.fromRGB(244, 112, 178), Body3 = Color3.fromRGB(252, 214, 88),  EyeColor = Color3.fromRGB(255, 132, 202), GlowColor = Color3.fromRGB(248, 132, 196), Style = "MysticLotus" },

	-- BAC BI MAT (PET HAC AM + CAC SKIN CO HIEU UNG DOI MAU RGB / GLITCH + FREE MAX CAP + ADMIN VIP)
	{ Id = "secret_shades",  Name = "Hắc Xà Ngầu Lòi",    Rarity = "Secret", CoinMult = 3.40, GemAdd = 5, GemBonus = true, GemStep = 100, RubyChance = 5,  RubyAdd = 0, Price = 8,   Currency = "Rubies", HeadColor = Color3.fromRGB(24, 24, 30),  Body1 = Color3.fromRGB(26, 26, 34), Body2 = Color3.fromRGB(204, 208, 218), Body3 = Color3.fromRGB(68, 72, 86),   EyeColor = Color3.fromRGB(220, 224, 232), GlowColor = Color3.fromRGB(186, 192, 208), Style = "SecretShades" },
	{ Id = "secret_toxic",   Name = "Hắc Xà Độc Ngọc",    Rarity = "Secret", CoinMult = 3.65, GemAdd = 5, GemBonus = true, GemStep = 100, RubyChance = 6,  RubyAdd = 0, Price = 12,  Currency = "Rubies", HeadColor = Color3.fromRGB(18, 26, 24),  Body1 = Color3.fromRGB(20, 28, 26), Body2 = Color3.fromRGB(48, 206, 122),  Body3 = Color3.fromRGB(26, 118, 74),  EyeColor = Color3.fromRGB(64, 218, 134),  GlowColor = Color3.fromRGB(52, 204, 124),  Style = "DarkHorn" },
	{ Id = "secret_panda",   Name = "Gấu Trúc Bóng Đêm",  Rarity = "Secret", CoinMult = 3.90, GemAdd = 6, GemBonus = true, GemStep = 100, RubyChance = 6,  RubyAdd = 0, Price = 16,  Currency = "Rubies", HeadColor = Color3.fromRGB(218, 222, 232),Body1 = Color3.fromRGB(24, 24, 34), Body2 = Color3.fromRGB(216, 220, 230), Body3 = Color3.fromRGB(156, 72, 216), EyeColor = Color3.fromRGB(178, 82, 228),  GlowColor = Color3.fromRGB(168, 78, 220),  Style = "Panda" },
	{ Id = "secret_magma",   Name = "Hắc Long Huyết Hỏa", Rarity = "Secret", CoinMult = 4.20, GemAdd = 6, GemBonus = true, GemStep = 100, RubyChance = 7,  RubyAdd = 0, Price = 20,  Currency = "Rubies", HeadColor = Color3.fromRGB(22, 18, 26),  Body1 = Color3.fromRGB(24, 18, 24), Body2 = Color3.fromRGB(212, 44, 38),   Body3 = Color3.fromRGB(132, 24, 24),  EyeColor = Color3.fromRGB(224, 52, 42),   GlowColor = Color3.fromRGB(214, 48, 42),   Style = "SecretMagma" },
	{ Id = "secret_cyber",   Name = "Bóng Đêm Mạch Xanh", Rarity = "Secret", CoinMult = 4.50, GemAdd = 7, GemBonus = true, GemStep = 100, RubyChance = 8,  RubyAdd = 1, Price = 25,  Currency = "Rubies", HeadColor = Color3.fromRGB(18, 24, 34),  Body1 = Color3.fromRGB(20, 26, 38), Body2 = Color3.fromRGB(48, 198, 224),  Body3 = Color3.fromRGB(28, 86, 134),  EyeColor = Color3.fromRGB(72, 214, 236),  GlowColor = Color3.fromRGB(56, 196, 224),  Style = "Cyber" },
	{ Id = "secret_amethyst",Name = "Hắc Long Tử Tinh",   Rarity = "Secret", CoinMult = 4.80, GemAdd = 8, GemBonus = true, GemStep = 100, RubyChance = 9,  RubyAdd = 1, Price = 30,  Currency = "Rubies", HeadColor = Color3.fromRGB(24, 18, 34),  Body1 = Color3.fromRGB(26, 18, 38), Body2 = Color3.fromRGB(174, 62, 226),  Body3 = Color3.fromRGB(92, 32, 152),  EyeColor = Color3.fromRGB(198, 92, 236),  GlowColor = Color3.fromRGB(176, 68, 228),  Style = "SecretCrystal" },
	{ Id = "dj_rainbow",     Name = "Rắn Cầu Vồng RGB",   Rarity = "Secret", CoinMult = 5.05, GemAdd = 8, GemBonus = true, GemStep = 100, RubyChance = 10, RubyAdd = 1, Price = 35,  Currency = "Rubies", HeadColor = Color3.fromRGB(202, 78, 142), Body1 = Color3.fromRGB(202, 78, 142), Body2 = Color3.fromRGB(62, 166, 210), Rainbow = true, GlowColor = Color3.fromRGB(196, 202, 212), Style = "Headphones" },
	{ Id = "secret_bat",     Name = "Ma Dơi Hắc Ám",      Rarity = "Secret", CoinMult = 5.20, GemAdd = 8, GemBonus = true, GemStep = 100, RubyChance = 10, RubyAdd = 1, Price = 38,  Currency = "Rubies", HeadColor = Color3.fromRGB(28, 22, 38),  Body1 = Color3.fromRGB(26, 20, 36), Body2 = Color3.fromRGB(142, 54, 212),  Body3 = Color3.fromRGB(44, 32, 64),   EyeColor = Color3.fromRGB(186, 86, 232),  GlowColor = Color3.fromRGB(154, 68, 218),  Style = "SecretBat" },
	{ Id = "cyber_glitch",   Name = "Rắn Lỗi Cyber",      Rarity = "Secret", CoinMult = 5.40, GemAdd = 9, GemBonus = true, GemStep = 100, RubyChance = 11, RubyAdd = 2, Price = 42,  Currency = "Rubies", HeadColor = Color3.fromRGB(24, 30, 44),  Body1 = Color3.fromRGB(48, 192, 204), Body2 = Color3.fromRGB(198, 62, 148), Body3 = Color3.fromRGB(28, 34, 52), Glitch = true, Style = "Cyber", EyeColor = Color3.fromRGB(76, 208, 214), GlowColor = Color3.fromRGB(56, 192, 206) },
	{ Id = "secret_skull",   Name = "Tử Thần Hắc Sọ",     Rarity = "Secret", CoinMult = 5.65, GemAdd = 9, GemBonus = true, GemStep = 100, RubyChance = 11, RubyAdd = 2, Price = 48,  Currency = "Rubies", HeadColor = Color3.fromRGB(22, 20, 26),  Body1 = Color3.fromRGB(22, 20, 28), Body2 = Color3.fromRGB(216, 218, 224), Body3 = Color3.fromRGB(196, 44, 48),  EyeColor = Color3.fromRGB(220, 48, 52),   GlowColor = Color3.fromRGB(210, 56, 60),   Style = "Skull" },
	{ Id = "secret_witch",   Name = "Phù Thủy Hắc Ám",    Rarity = "Secret", CoinMult = 6.00, GemAdd = 10,GemBonus = true, GemStep = 100, RubyChance = 12, RubyAdd = 2, Price = 58,  Currency = "Rubies", HeadColor = Color3.fromRGB(26, 18, 38),  Body1 = Color3.fromRGB(30, 20, 48), Body2 = Color3.fromRGB(148, 56, 214),  Body3 = Color3.fromRGB(214, 174, 46), EyeColor = Color3.fromRGB(196, 88, 232),  GlowColor = Color3.fromRGB(168, 72, 224),  Style = "SecretWitch" },
	{ Id = "secret_visor",   Name = "Chiến Binh Neon Đen",Rarity = "Secret", CoinMult = 6.45, GemAdd = 11,GemBonus = true, GemStep = 100, RubyChance = 13, RubyAdd = 2, Price = 70,  Currency = "Rubies", HeadColor = Color3.fromRGB(20, 22, 30),  Body1 = Color3.fromRGB(24, 26, 38), Body2 = Color3.fromRGB(214, 62, 186),  Body3 = Color3.fromRGB(52, 186, 224), Glitch = true, EyeColor = Color3.fromRGB(218, 74, 196), GlowColor = Color3.fromRGB(204, 68, 196), Style = "Cyber" },
	{ Id = "secret_angel",   Name = "Thiên Thần Sa Ngã",  Rarity = "Secret", CoinMult = 6.95, GemAdd = 12,GemBonus = true, GemStep = 100, RubyChance = 14, RubyAdd = 3, Price = 88,  Currency = "Rubies", HeadColor = Color3.fromRGB(24, 22, 28),  Body1 = Color3.fromRGB(26, 24, 32), Body2 = Color3.fromRGB(218, 220, 226), Body3 = Color3.fromRGB(218, 178, 48), EyeColor = Color3.fromRGB(224, 182, 54),  GlowColor = Color3.fromRGB(220, 184, 62),  Style = "Angel" },
	{ Id = "secret_emperor", Name = "Hắc Đế Vương",       Rarity = "Secret", CoinMult = 7.50, GemAdd = 14,GemBonus = true, GemStep = 100, RubyChance = 15, RubyAdd = 4, Price = 110, Currency = "Rubies", HeadColor = Color3.fromRGB(22, 18, 24),  Body1 = Color3.fromRGB(24, 20, 26), Body2 = Color3.fromRGB(224, 180, 42),  Body3 = Color3.fromRGB(168, 108, 20), EyeColor = Color3.fromRGB(230, 188, 52),  GlowColor = Color3.fromRGB(226, 184, 48),  Style = "Crown" },
	{ Id = "free_abyss",     Name = "Chúa Tể Vực Thẳm",   Rarity = "Secret", CoinMult = 7.80, GemAdd = 15,GemBonus = true, GemStep = 90,  RubyChance = 16, RubyAdd = 4, FreeOnly = true, UnlockText = "ĐẠT CẤP 100", Price = 0, Currency = "Free", HeadColor = Color3.fromRGB(16, 12, 28), Body1 = Color3.fromRGB(22, 14, 42), Body2 = Color3.fromRGB(204, 52, 214), Body3 = Color3.fromRGB(62, 198, 224), EyeColor = Color3.fromRGB(228, 72, 224), GlowColor = Color3.fromRGB(192, 64, 224), Style = "Void" },

	-- BAC TOI THUONG (6 THAN THU + CO GIAP + HOANG DE HIEU UNG DAU DOC QUYEN)
	{ Id = "supreme_solar",    Name = "Thiên Long Thái Dương", Rarity = "Supreme", CoinMult = 8.20,  GemAdd = 16, GemBonus = true, GemStep = 85, RubyChance = 17, RubyAdd = 5, Price = 135, Currency = "Rubies", HeadColor = Color3.fromRGB(246, 168, 32), Body1 = Color3.fromRGB(238, 122, 24), Body2 = Color3.fromRGB(255, 216, 72), Body3 = Color3.fromRGB(198, 52, 24),  EyeColor = Color3.fromRGB(255, 244, 168), GlowColor = Color3.fromRGB(255, 198, 54), Style = "SolarDragon" },
	{ Id = "supreme_frostfire",Name = "Phượng Hoàng Băng Hỏa", Rarity = "Supreme", CoinMult = 8.80,  GemAdd = 18, GemBonus = true, GemStep = 85, RubyChance = 18, RubyAdd = 5, Price = 165, Currency = "Rubies", HeadColor = Color3.fromRGB(48, 186, 242), Body1 = Color3.fromRGB(232, 68, 42),  Body2 = Color3.fromRGB(56, 204, 246), Body3 = Color3.fromRGB(255, 188, 46), EyeColor = Color3.fromRGB(255, 224, 92),  GlowColor = Color3.fromRGB(96, 220, 255), Style = "PhoenixCrown" },
	{ Id = "supreme_galaxy",   Name = "Ngân Hà Tinh Tú",       Rarity = "Supreme", CoinMult = 9.40,  GemAdd = 20, GemBonus = true, GemStep = 80, RubyChance = 20, RubyAdd = 6, Price = 200, Currency = "Rubies", Rainbow = true, HeadColor = Color3.fromRGB(36, 22, 92),  Body1 = Color3.fromRGB(68, 36, 158),  Body2 = Color3.fromRGB(72, 214, 242), Body3 = Color3.fromRGB(255, 206, 68), EyeColor = Color3.fromRGB(142, 238, 255), GlowColor = Color3.fromRGB(168, 112, 255), Style = "GalaxyHalo" },
	{ Id = "supreme_tiger",    Name = "Bạch Hổ Thần Thú",      Rarity = "Supreme", CoinMult = 10.20, GemAdd = 22, GemBonus = true, GemStep = 80, RubyChance = 22, RubyAdd = 7, Price = 240, Currency = "Rubies", HeadColor = Color3.fromRGB(234, 240, 248),Body1 = Color3.fromRGB(230, 236, 246),Body2 = Color3.fromRGB(36, 42, 58),   Body3 = Color3.fromRGB(96, 198, 236), EyeColor = Color3.fromRGB(255, 194, 42),  GlowColor = Color3.fromRGB(142, 224, 255), Style = "TigerFangs" },
	{ Id = "supreme_mecha",    Name = "Cơ Giáp Chiến Thần",    Rarity = "Supreme", CoinMult = 11.20, GemAdd = 25, GemBonus = true, GemStep = 75, RubyChance = 24, RubyAdd = 8, Price = 290, Currency = "Rubies", Glitch = true, HeadColor = Color3.fromRGB(34, 46, 68),  Body1 = Color3.fromRGB(48, 66, 98),   Body2 = Color3.fromRGB(54, 222, 248), Body3 = Color3.fromRGB(246, 192, 48), EyeColor = Color3.fromRGB(74, 236, 255),  GlowColor = Color3.fromRGB(64, 226, 252), Style = "MechaVisor" },
	{ Id = "supreme_emperor",  Name = "Vua Rắn Tối Thượng",    Rarity = "Supreme", CoinMult = 12.50, GemAdd = 28, GemBonus = true, GemStep = 70, RubyChance = 26, RubyAdd = 9, Price = 360, Currency = "Rubies", Rainbow = true, HeadColor = Color3.fromRGB(26, 20, 38),  Body1 = Color3.fromRGB(255, 206, 48), Body2 = Color3.fromRGB(186, 66, 242), Body3 = Color3.fromRGB(54, 220, 246), EyeColor = Color3.fromRGB(255, 236, 118), GlowColor = Color3.fromRGB(255, 214, 68), Style = "SupremeEmperor" },
	{ Id = "admin_supreme",    Name = "Thần Rắn Admin",        Rarity = "Supreme", CoinMult = 50.00, GemAdd = 100, GemBonus = true, GemStep = 25, RubyChance = 100, RubyAdd = 25, FreeOnly = true, AdminOnly = true, UnlockText = "CHỈ CODE ADMIN", Price = 0, Currency = "Free", Glitch = true, HeadColor = Color3.fromRGB(16, 18, 32), Body1 = Color3.fromRGB(18, 22, 38), Body2 = Color3.fromRGB(0, 232, 255), Body3 = Color3.fromRGB(255, 48, 128), EyeColor = Color3.fromRGB(0, 244, 255), GlowColor = Color3.fromRGB(0, 236, 255), Style = "AdminOverlord" },
	{ Id = "admin_prism_king", Name = "Hoàng Đế Admin RGB",    Rarity = "Supreme", CoinMult = 50.00, GemAdd = 100, GemBonus = true, GemStep = 25, RubyChance = 100, RubyAdd = 25, FreeOnly = true, AdminOnly = true, UnlockText = "CHỈ CODE ADMIN", Price = 0, Currency = "Free", Rainbow = true, HeadColor = Color3.fromRGB(255, 214, 68), Body1 = Color3.fromRGB(255, 206, 48), Body2 = Color3.fromRGB(186, 66, 242), Body3 = Color3.fromRGB(54, 220, 246), EyeColor = Color3.fromRGB(255, 242, 132), GlowColor = Color3.fromRGB(255, 226, 96), Style = "AdminPrismKing" },
}

local function getSkinStatsText(skin)
	local parts = {}
	local coinPct = math.floor(((skin.CoinMult or 1.0) - 1.0) * 100 + 0.5)
	if coinPct > 0 then table.insert(parts, "+" .. coinPct .. "% Xu") end
	if skin.GemAdd and skin.GemAdd > 0 then table.insert(parts, "+" .. skin.GemAdd .. " KC") end
	if skin.RubyAdd and skin.RubyAdd > 0 then
		table.insert(parts, "+" .. skin.RubyAdd .. " HN")
	elseif skin.RubyChance and skin.RubyChance > 0 then
		table.insert(parts, "+" .. skin.RubyChance .. "% rơi HN")
	end
	return table.concat(parts, " • ")
end

local function getSkinById(id)
	for _, s in ipairs(SKINS) do
		if s.Id == id then return s end
	end
	return SKINS[1]
end

local FOODS = {
	{ Top = Color3.fromRGB(224, 58, 52),  Bot = Color3.fromRGB(172, 22, 34),  Leaf = Color3.fromRGB(68, 194, 62),  Score = 10, Coins = 6 },
	{ Top = Color3.fromRGB(216, 62, 128), Bot = Color3.fromRGB(158, 28, 82),  Leaf = Color3.fromRGB(68, 194, 62),  Score = 12, Coins = 8 },
	{ Top = Color3.fromRGB(228, 148, 36), Bot = Color3.fromRGB(186, 92, 18),  Leaf = Color3.fromRGB(76, 188, 58),  Score = 15, Coins = 10 },
	{ Top = Color3.fromRGB(158, 72, 216), Bot = Color3.fromRGB(102, 34, 168), Leaf = Color3.fromRGB(68, 194, 62),  Score = 18, Coins = 12 },
	{ Top = Color3.fromRGB(64, 196, 86),  Bot = Color3.fromRGB(28, 136, 54),  Leaf = Color3.fromRGB(216, 64, 74),  Score = 22, Coins = 15 },
	{ Top = Color3.fromRGB(228, 194, 48), Bot = Color3.fromRGB(186, 132, 18), Leaf = Color3.fromRGB(118, 212, 92), Score = 30, Coins = 20 },
}

-- 4 CHE DO CHOI / BAN DO (XUYEN TUONG, CO DIEN x1.2, SIEU TOC x1.5, ME CUNG x2)
local GAME_MODES = {
	{ Id = "Portal",  Name = "Xuyên Tường",  Mult = 1.00, SpeedMult = 1.00, Desc = "Xuyên cạnh 1.0x" },
	{ Id = "Classic", Name = "Cổ Điển x1.2", Mult = 1.20, SpeedMult = 1.00, Desc = "Chuẩn x1.2 tiền" },
	{ Id = "Turbo",   Name = "Siêu Tốc x1.5",Mult = 1.50, SpeedMult = 0.78, Desc = "Tốc độ cao x1.5 tiền" },
	{ Id = "Maze",    Name = "Mê Cung x2",   Mult = 2.00, SpeedMult = 1.00, Desc = "Mê cung x2 tiền" },
}

-- HE THONG NANG CAP KY NANG (MAX LV.10, +3 GIAY / CAP, DUNG KIM CUONG HOAC HONG NGOC)
local SKILL_MAX_LV = 10
local SKILL_UPGRADES = {
	{ Id = "Double", Name = "2x Điểm & Xu",       Base = 12, Color = Color3.fromRGB(232, 188, 48), Currency = "Gems",   Costs = { 30, 50, 75, 105, 140, 180, 230, 290, 360, 450 }, Desc = "Nhân đôi điểm và xu nhận được" },
	{ Id = "Magnet", Name = "Nam Châm Hút Mồi",   Base = 12, Color = Color3.fromRGB(224, 92, 102), Currency = "Gems",   Costs = { 35, 55, 80, 115, 155, 200, 255, 320, 400, 500 }, Desc = "Tự động hút táo, xu và đá quý" },
	{ Id = "Frenzy", Name = "Bùng Nổ Mồi Vàng",   Base = 10, Color = Color3.fromRGB(248, 152, 46), Currency = "Gems",   Costs = { 40, 65, 95, 130, 175, 225, 285, 355, 440, 540 }, Desc = "Rơi thêm mồi & +35% điểm thưởng" },
	{ Id = "Ghost",  Name = "Xuyên Thân Bóng Ma", Base = 10, Color = Color3.fromRGB(178, 136, 232),Currency = "Rubies", Costs = { 2, 4, 6, 9, 13, 18, 24, 32, 42, 55 },             Desc = "Đi xuyên qua thân rắn an toàn" },
	{ Id = "Speed",  Name = "Tăng Tốc",           Base = 9,  Color = Color3.fromRGB(78, 212, 148), Currency = "Rubies", Costs = { 2, 4, 6, 9, 13, 18, 24, 32, 42, 55 },             Desc = "Tăng tốc độ và +50% điểm thưởng" },
}

local function getGameModeDef(id)
	for _, m in ipairs(GAME_MODES) do
		if m.Id == id then return m end
	end
	return GAME_MODES[1]
end

local BOARD_THEMES = {
	{ Id = 1, Name = "Đêm Neon",  Bg = Color3.fromRGB(13, 17, 30), Tile = Color3.fromRGB(19, 24, 42), Stroke = Color3.fromRGB(112, 86, 214) },
	{ Id = 2, Name = "Rừng Rậm",  Bg = Color3.fromRGB(13, 27, 19), Tile = Color3.fromRGB(19, 39, 27), Stroke = Color3.fromRGB(76, 198, 118) },
	{ Id = 3, Name = "Dung Nham", Bg = Color3.fromRGB(28, 14, 14), Tile = Color3.fromRGB(41, 20, 18), Stroke = Color3.fromRGB(238, 112, 58) },
	{ Id = 4, Name = "Băng Giá",  Bg = Color3.fromRGB(12, 24, 38), Tile = Color3.fromRGB(18, 36, 54), Stroke = Color3.fromRGB(92, 206, 242) },
}

local applyBoardThemeForMode

local POWERUPS = {
	{ Id = "Double",  Icon = "⭐", Color = Color3.fromRGB(212, 178, 50),  Name = "2x Điểm" },
	{ Id = "Ghost",   Icon = "👻", Color = Color3.fromRGB(174, 152, 214), Name = "Bóng Ma" },
	{ Id = "Shield",  Icon = "🛡️", Color = Color3.fromRGB(84, 172, 214),  Name = "Khiên" },
	{ Id = "Magnet",  Icon = "🧲", Color = Color3.fromRGB(208, 100, 104), Name = "Nam Châm" },
	{ Id = "Speed",   Icon = "⚡", Color = Color3.fromRGB(88, 212, 148),  Name = "Tăng Tốc" },
	{ Id = "Frenzy",  Icon = "🔥", Color = Color3.fromRGB(248, 152, 46),  Name = "Bùng Nổ" },
	{ Id = "Reverse", Icon = "🔄", Color = Color3.fromRGB(228, 62, 168),  Name = "Đảo Ngược" },
	{ Id = "Bomb",    Icon = "💣", Color = Color3.fromRGB(232, 54, 54),   Name = "Bom Nổ" },
}

local BOT_SCORES = {
	{ Name = "PlayerPro", Score = 650 },
	{ Name = "SnakeKing", Score = 520 },
	{ Name = "GameMaster", Score = 430 },
	{ Name = "LuckySnake", Score = 350 },
	{ Name = "Speedy", Score = 280 },
	{ Name = "Dragon", Score = 220 },
	{ Name = "CoolSnake", Score = 160 },
	{ Name = "Hero", Score = 110 },
	{ Name = "Star", Score = 60 },
}

-- 2 SKIN THAN BI LUAN PHIEN TREN 1 O SKIN CUA VONG QUAY (TU DOI SAU MOI LAN QUAY)
local WHEEL_SKIN_POOL = {
	{ SkinId = "mystic_kitsune", Label = "HỒ LY",    FullName = "Hồ Ly Cửu Vĩ",      Color = Color3.fromRGB(224, 62, 84),  DupKind = "Gems",   DupAmount = 300, RatePct = 1.3 },
	{ SkinId = "mystic_lotus",   Label = "LIÊN HOA", FullName = "Liên Hoa Thần Mộc", Color = Color3.fromRGB(34, 176, 146), DupKind = "Rubies", DupAmount = 15,  RatePct = 0.7 },
}
local wheelSkinToggle = 1

-- 8 O THUONG VONG QUAY VIP (XEN KE MAU & PHAN THUONG + 1 O SKIN XOAY PHIEN + 1 O EXP = 100%)
local WHEEL_SLOTS = {
	{ Label = "HỒ LY", FullName = "Hồ Ly Cửu Vĩ",   Kind = "Skin",   SkinId = "mystic_kitsune", DupKind = "Gems", DupAmount = 300, Weight = 20,  Color = Color3.fromRGB(224, 62, 84),  IsJackpot = true },
	{ Label = "400",   FullName = "400 Xu",         Kind = "Coins",  Amount = 400,              Weight = 240, Color = Color3.fromRGB(218, 168, 38) },
	{ Label = "150",   FullName = "150 EXP",        Kind = "Exp",    Amount = 150,              Weight = 180, Color = Color3.fromRGB(52, 186, 98)  },
	{ Label = "20",    FullName = "20 Kim Cương",   Kind = "Gems",   Amount = 20,               Weight = 180, Color = Color3.fromRGB(46, 158, 220) },
	{ Label = "1",     FullName = "1 Hồng Ngọc",    Kind = "Rubies", Amount = 1,                Weight = 100, Color = Color3.fromRGB(162, 58, 218) },
	{ Label = "1.2K",  FullName = "1,200 Xu",       Kind = "Coins",  Amount = 1200,             Weight = 130, Color = Color3.fromRGB(228, 118, 38) },
	{ Label = "45",    FullName = "45 Kim Cương",   Kind = "Gems",   Amount = 45,               Weight = 100, Color = Color3.fromRGB(58, 112, 218) },
	{ Label = "3",     FullName = "3 Hồng Ngọc",    Kind = "Rubies", Amount = 3,                Weight = 50,  Color = Color3.fromRGB(206, 52, 168) },
}

local MAX_LEVEL = 100
local function expNeedForLevel(lv)
	return 100 + math.max(0, lv - 1) * 45
end

-- 18 MOC QUA TANG CAP CAN BANG TU CAP 2 DEN MAX CAP 100 (CO SKIN FREE DOC QUYEN)
local LEVEL_REWARDS = {
	{ Level = 2,   Desc = "400 Xu  +  1 Lượt quay",                      Coins = 400,   Gems = 0,   Rubies = 0,  Spins = 1 },
	{ Level = 5,   Desc = "20 Kim Cương  +  1 Lượt quay",                Coins = 0,     Gems = 20,  Rubies = 0,  Spins = 1 },
	{ Level = 8,   Desc = "1,000 Xu  +  1 Hồng Ngọc",                    Coins = 1000,  Gems = 0,   Rubies = 1,  Spins = 0 },
	{ Level = 10,  Desc = "Skin VIP: Vua Rắn Hoàng Kim  +  1 Quay",      SkinId = "king_snake", AltCoins = 20000, Spins = 1 },
	{ Level = 15,  Desc = "45 Kim Cương  +  1 Hồng Ngọc  +  2 Quay",     Coins = 0,     Gems = 45,  Rubies = 1,  Spins = 2 },
	{ Level = 20,  Desc = "Skin VIP: Rồng Dung Nham  +  2 Hồng Ngọc",    SkinId = "fire_dragon", AltGems = 120, Rubies = 2 },
	{ Level = 25,  Desc = "3,000 Xu  +  65 KC  +  2 Hồng Ngọc",          Coins = 3000,  Gems = 65,  Rubies = 2,  Spins = 1 },
	{ Level = 30,  Desc = "Skin Free Độc Quyền: Cực Quang Băng + 3 Quay",SkinId = "free_aurora", AltRubies = 4, Rubies = 2, Spins = 3 },
	{ Level = 35,  Desc = "Skin Bí Mật: Rắn Cầu Vồng RGB  +  3 Hồng Ngọc", SkinId = "dj_rainbow", AltRubies = 20, Rubies = 3 },
	{ Level = 40,  Desc = "6,000 Xu  +  110 KC  +  3 Hồng Ngọc",         Coins = 6000,  Gems = 110, Rubies = 3,  Spins = 2 },
	{ Level = 50,  Desc = "Skin Thần Thoại: Rồng Vàng Hoàng Đế + 5 HN",  SkinId = "golden_dragon", AltGems = 400, Rubies = 5 },
	{ Level = 60,  Desc = "9,000 Xu  +  160 KC  +  5 HN  +  4 Quay",     Coins = 9000,  Gems = 160, Rubies = 5,  Spins = 4 },
	{ Level = 70,  Desc = "220 Kim Cương  +  6 Hồng Ngọc  +  5 Quay",    Coins = 0,     Gems = 220, Rubies = 6,  Spins = 5 },
	{ Level = 75,  Desc = "Pet Bí Mật: Hắc Long Huyết Hỏa  +  5 HN",     SkinId = "secret_magma", AltRubies = 10, Rubies = 5 },
	{ Level = 80,  Desc = "15,000 Xu  +  280 KC  +  8 Hồng Ngọc",        Coins = 15000, Gems = 280, Rubies = 8,  Spins = 4 },
	{ Level = 90,  Desc = "380 Kim Cương  +  10 Hồng Ngọc  +  6 Quay",   Coins = 0,     Gems = 380, Rubies = 10, Spins = 6 },
	{ Level = 95,  Desc = "25,000 Xu  +  480 KC  +  12 Hồng Ngọc",       Coins = 25000, Gems = 480, Rubies = 12, Spins = 6 },
	{ Level = 100, Desc = "MAX CẤP: Chúa Tể Vực Thẳm + 20 HN + 10 Quay", SkinId = "free_abyss", AltRubies = 40, Rubies = 20, Spins = 10 },
}

-- MA QUA TANG CAN BANG + MA MO SKIN CODE BINH THUONG + MA ADMIN FULL LV & FULL SKIN
local GIFT_CODES = {
	TANTHU       = { Coins = 300,  Gems = 8,  Rubies = 0, Spins = 1, Desc = "+300 Xu, +8 Kim Cương, +1 Lượt quay" },
	VONGQUAY     = { Coins = 0,    Gems = 0,  Rubies = 0, Spins = 2, Desc = "+2 Lượt quay may mắn" },
	HONGNGOC     = { Coins = 0,    Gems = 5,  Rubies = 1, Spins = 0, Desc = "+1 Hồng Ngọc, +5 Kim Cương" },
	RANSANMOI    = { Coins = 500,  Gems = 15, Rubies = 0, Spins = 1, Desc = "+500 Xu, +15 Kim Cương, +1 Lượt quay" },
	VIP2026      = { Coins = 800,  Gems = 25, Rubies = 1, Spins = 2, Desc = "+800 Xu, +25 Kim Cương, +1 Hồng Ngọc, +2 Quay" },
	MECUNG2026   = { Coins = 600,  Gems = 20, Rubies = 0, Spins = 2, Desc = "+600 Xu, +20 Kim Cương, +2 Lượt quay" },
	SIEUTOC      = { Coins = 450,  Gems = 15, Rubies = 0, Spins = 2, Desc = "+450 Xu, +15 Kim Cương, +2 Lượt quay" },
	QUATANG7NGAY = { Coins = 1000, Gems = 30, Rubies = 1, Spins = 1, Desc = "+1,000 Xu, +30 Kim Cương, +1 Hồng Ngọc, +1 Quay" },
	MAYMAN2026   = { Coins = 0,    Gems = 15, Rubies = 0, Spins = 3, Desc = "+3 Lượt quay may mắn, +15 Kim Cương" },
	RANCONGNGHE  = { Coins = 300,  Gems = 0,  Rubies = 0, Spins = 0, SkinId = "code_neon",   Desc = "Skin Rắn Neon Code (+35% Xu) + 300 Xu" },
	RANHOANGGIA  = { Coins = 0,    Gems = 10, Rubies = 0, Spins = 0, SkinId = "code_royal",  Desc = "Skin Rắn Hoàng Gia (+65% Xu, +1 KC) + 10 KC" },
	RANBONGTOI   = { Coins = 0,    Gems = 0,  Rubies = 0, Spins = 1, SkinId = "code_shadow", Desc = "Skin Rắn Bóng Tối (+100% Xu, +2 KC) + 1 Quay" },
	ADMINFULLALLRANSANMOI20112026 = {
		IsAdmin = true,
		MaxLevel = true,
		UnlockAllSkins = true,
		EquipSkin = "admin_supreme",
		Coins = 9999999999, Gems = 9999999, Rubies = 9999999, Spins = 9999,
		HighScore = 9999,
		Desc = "ADMIN FULL ALL: Max Lv.100, Full 63 Skin (Tối Thượng + Admin), 9.99B Xu, 9.99M KC & HN, 9,999 Quay & Top 1 BXH!"
	},
}

-- DANH SACH CODE CONG KHAI HIEN TRONG NUT ? (KHONG BAO GOM CODE ADMIN)
local PUBLIC_CODE_ORDER = {
	"TANTHU", "VONGQUAY", "HONGNGOC", "RANSANMOI", "VIP2026",
	"MECUNG2026", "SIEUTOC", "QUATANG7NGAY", "MAYMAN2026",
	"RANCONGNGHE", "RANHOANGGIA", "RANBONGTOI",
}

-- 8 MOC QUA ONLINE THEO THOI GIAN (CHI TINH KHI DANG ONLINE TRONG GAME)
local ONLINE_REWARDS = {
	{ Id = "t1",  Secs = 60,   Label = "1 phút",  Desc = "200 Xu",                                           Coins = 200,  Gems = 0,  Rubies = 0, Spins = 0 },
	{ Id = "t3",  Secs = 180,  Label = "3 phút",  Desc = "10 Kim Cương",                                     Coins = 0,    Gems = 10, Rubies = 0, Spins = 0 },
	{ Id = "t5",  Secs = 300,  Label = "5 phút",  Desc = "450 Xu  +  1 Lượt quay",                           Coins = 450,  Gems = 0,  Rubies = 0, Spins = 1 },
	{ Id = "t10", Secs = 600,  Label = "10 phút", Desc = "20 Kim Cương",                                     Coins = 0,    Gems = 20, Rubies = 0, Spins = 0 },
	{ Id = "t15", Secs = 900,  Label = "15 phút", Desc = "900 Xu  +  1 Lượt quay",                           Coins = 900,  Gems = 0,  Rubies = 0, Spins = 1 },
	{ Id = "t25", Secs = 1500, Label = "25 phút", Desc = "35 Kim Cương  +  1 Hồng Ngọc",                     Coins = 0,    Gems = 35, Rubies = 1, Spins = 0 },
	{ Id = "t40", Secs = 2400, Label = "40 phút", Desc = "1,600 Xu  +  2 Lượt quay",                         Coins = 1600, Gems = 0,  Rubies = 0, Spins = 2 },
	{ Id = "t60", Secs = 3600, Label = "60 phút", Desc = "Skin Free: Hỏa Hoàng Hôn + 50 KC + 2 HN + 2 Quay", Coins = 0,    Gems = 50, Rubies = 2, Spins = 2, SkinId = "free_sunset", AltGems = 80 },
}

-- 7 NGAY DIEM DANH HANG NGAY (NGAY 7 TANG SKIN FREE DOC QUYEN NGOC LUC BAO)
local DAILY_REWARDS = {
	{ Day = 1, Desc = "500 Xu  +  1 Lượt quay",                              Coins = 500,  Gems = 0,   Rubies = 0, Spins = 1 },
	{ Day = 2, Desc = "25 Kim Cương  +  1 Lượt quay",                        Coins = 0,    Gems = 25,  Rubies = 0, Spins = 1 },
	{ Day = 3, Desc = "1,200 Xu  +  2 Lượt quay",                            Coins = 1200, Gems = 0,   Rubies = 0, Spins = 2 },
	{ Day = 4, Desc = "50 Kim Cương  +  1 Hồng Ngọc",                        Coins = 0,    Gems = 50,  Rubies = 1, Spins = 0 },
	{ Day = 5, Desc = "2,500 Xu  +  2 Lượt quay",                            Coins = 2500, Gems = 0,   Rubies = 0, Spins = 2 },
	{ Day = 6, Desc = "100 Kim Cương  +  2 Hồng Ngọc",                       Coins = 0,    Gems = 100, Rubies = 2, Spins = 0 },
	{ Day = 7, Desc = "Skin Free: Ngọc Lục Bảo + 120 KC + 4 HN + 3 Quay",    Coins = 3000, Gems = 120, Rubies = 4, Spins = 3, SkinId = "free_emerald", AltCoins = 10000 },
}

local FREE_SPIN_INTERVAL = 900 -- 15 phut = 900 giay
local FREE_SPIN_MAX = 15

-- 10 NHIEM VU CAN BANG (CO THUONG 1-5 HONG NGOC + LUOT QUAY)
local function createDefaultQuests()
	return {
		{ Id = "eat",       Title = "Ăn 20 quả bất kỳ",           Goal = 20,   Progress = 0, Reward = 400,  Currency = "Coins",  Spins = 1, Claimed = false },
		{ Id = "score",     Title = "Đạt 200 điểm trong 1 ván",   Goal = 200,  Progress = 0, Reward = 20,   Currency = "Gems",   Spins = 1, Claimed = false },
		{ Id = "power",     Title = "Nhặt 4 vật phẩm kỹ năng",    Goal = 4,    Progress = 0, Reward = 1,    Currency = "Rubies", Spins = 1, Claimed = false },
		{ Id = "games",     Title = "Chơi hoàn thành 3 ván",      Goal = 3,    Progress = 0, Reward = 700,  Currency = "Coins",  Spins = 1, Claimed = false },
		{ Id = "combo",     Title = "Đạt chuỗi Combo x4 trở lên", Goal = 1,    Progress = 0, Reward = 2,    Currency = "Rubies", Spins = 2, Claimed = false },
		{ Id = "coins_run", Title = "Thu thập tổng 600 Xu",       Goal = 600,  Progress = 0, Reward = 1000, Currency = "Coins",  Spins = 2, Claimed = false },
		{ Id = "score_pro", Title = "Đạt 500 điểm trong 1 ván",   Goal = 500,  Progress = 0, Reward = 3,    Currency = "Rubies", Spins = 2, Claimed = false },
		{ Id = "eat_pro",   Title = "Ăn tổng cộng 60 quả",        Goal = 60,   Progress = 0, Reward = 45,   Currency = "Gems",   Spins = 2, Claimed = false },
		{ Id = "score_god", Title = "Đạt 1,000 điểm trong 1 ván", Goal = 1000, Progress = 0, Reward = 4,    Currency = "Rubies", Spins = 3, Claimed = false },
		{ Id = "eat_god",   Title = "Ăn tổng cộng 120 quả",       Goal = 120,  Progress = 0, Reward = 5,    Currency = "Rubies", Spins = 3, Claimed = false },
	}
end

local function createDefaultState()
	return {
		Coins = 500,
		Gems = 20,
		Rubies = 0,
		Spins = 1,
		FreeSpins = 1,
		NextFreeSpinUnix = os.time() + FREE_SPIN_INTERVAL,
		OnlineSeconds = 0,
		ClaimedOnline = {},
		DailyDay = 0,
		LastDailyDate = "",
		GameMode = "Classic",
		Level = 1,
		Exp = 0,
		ExpNeed = 100,
		HighScore = 0,
		OwnedSkins = { classic_green = true },
		EquippedSkin = "classic_green",
		ClaimedLevels = {},
		UsedCodes = {},
		SkillUpgrades = { Double = 0, Magnet = 0, Frenzy = 0, Ghost = 0, Speed = 0 },
		Settings = {
			WallPass = false,
			SpeedMode = 2,
			SmoothMove = true,
			ShowDpad = true,
			LeftHanded = false,
			FullScreen = true,
			BoardTheme = 1,
		},
		Quests = createDefaultQuests(),
	}
end

local state = createDefaultState()

-- ============================================================
-- LUU & TAI DU LIEU TU DONG NGAM (TUONG THICH SAVE CU)
-- ============================================================
local canWriteFile = (typeof(writefile) == "function") and (typeof(readfile) == "function")
local UI = {}
local SEC = {}
local GFX = {}

local function getCacheRoot()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then return env end
	end
	return _G
end

local function packSaveData()
	local questProgress = {}
	for _, q in ipairs(state.Quests) do
		questProgress[q.Id] = { Progress = q.Progress, Claimed = q.Claimed }
	end
	return {
		Coins = state.Coins,
		Gems = state.Gems,
		Rubies = state.Rubies,
		Spins = state.Spins,
		FreeSpins = state.FreeSpins,
		NextFreeSpinUnix = state.NextFreeSpinUnix,
		OnlineSeconds = math.floor(state.OnlineSeconds or 0),
		ClaimedOnline = state.ClaimedOnline,
		DailyDay = state.DailyDay or 0,
		LastDailyDate = state.LastDailyDate or "",
		GameMode = state.GameMode or "Classic",
		Level = state.Level,
		Exp = state.Exp,
		ExpNeed = state.ExpNeed,
		HighScore = state.HighScore,
		OwnedSkins = state.OwnedSkins,
		EquippedSkin = state.EquippedSkin,
		ClaimedLevels = state.ClaimedLevels,
		UsedCodes = state.UsedCodes,
		Settings = state.Settings,
		QuestProgress = questProgress,
	}
end

local function applyLoadedData(raw)
	if type(raw) ~= "table" then return end
	if type(raw.Coins) == "number" then state.Coins = raw.Coins end
	if type(raw.Gems) == "number" then state.Gems = raw.Gems end
	if type(raw.Rubies) == "number" then state.Rubies = math.max(0, raw.Rubies) end
	if type(raw.Spins) == "number" then state.Spins = math.max(0, raw.Spins) end
	if type(raw.FreeSpins) == "number" then state.FreeSpins = math.clamp(math.floor(raw.FreeSpins), 0, FREE_SPIN_MAX) end
	if type(raw.NextFreeSpinUnix) == "number" then state.NextFreeSpinUnix = raw.NextFreeSpinUnix end
	if type(raw.OnlineSeconds) == "number" then state.OnlineSeconds = math.max(0, raw.OnlineSeconds) end
	if type(raw.ClaimedOnline) == "table" then
		state.ClaimedOnline = {}
		for k, v in pairs(raw.ClaimedOnline) do
			if v == true then state.ClaimedOnline[tostring(k)] = true end
		end
	end
	if type(raw.DailyDay) == "number" then state.DailyDay = math.clamp(math.floor(raw.DailyDay), 0, 7) end
	if type(raw.LastDailyDate) == "string" then state.LastDailyDate = raw.LastDailyDate end
	if type(raw.GameMode) == "string" then state.GameMode = raw.GameMode end
	if type(raw.Level) == "number" then state.Level = math.clamp(math.floor(raw.Level), 1, MAX_LEVEL) end
	state.ExpNeed = expNeedForLevel(state.Level)
	if type(raw.Exp) == "number" then state.Exp = math.clamp(raw.Exp, 0, state.ExpNeed) end
	if type(raw.HighScore) == "number" then state.HighScore = math.max(0, raw.HighScore) end

	if type(raw.OwnedSkins) == "table" then
		state.OwnedSkins = { classic_green = true }
		for k, v in pairs(raw.OwnedSkins) do
			if v == true then state.OwnedSkins[k] = true end
		end
	end
	if type(raw.EquippedSkin) == "string" and state.OwnedSkins[raw.EquippedSkin] then
		state.EquippedSkin = raw.EquippedSkin
	end
	if type(raw.ClaimedLevels) == "table" then
		state.ClaimedLevels = {}
		for k, v in pairs(raw.ClaimedLevels) do
			if v == true then state.ClaimedLevels[tostring(k)] = true end
		end
	end
	if type(raw.SkillUpgrades) == "table" then
		for _, sk in ipairs(SKILL_UPGRADES) do
			local lv = tonumber(raw.SkillUpgrades[sk.Id])
			if lv then state.SkillUpgrades[sk.Id] = math.clamp(math.floor(lv), 0, SKILL_MAX_LV) end
		end
	end
	if type(raw.UsedCodes) == "table" then
		state.UsedCodes = {}
		for k, v in pairs(raw.UsedCodes) do
			if v == true then state.UsedCodes[tostring(k)] = true end
		end
	end
	if type(raw.Settings) == "table" then
		if type(raw.Settings.WallPass) == "boolean" then state.Settings.WallPass = raw.Settings.WallPass end
		if type(raw.Settings.SpeedMode) == "number" then state.Settings.SpeedMode = math.clamp(raw.Settings.SpeedMode, 1, 3) end
		if type(raw.Settings.SmoothMove) == "boolean" then state.Settings.SmoothMove = raw.Settings.SmoothMove end
		if type(raw.Settings.ShowDpad) == "boolean" then state.Settings.ShowDpad = raw.Settings.ShowDpad end
		if type(raw.Settings.LeftHanded) == "boolean" then state.Settings.LeftHanded = raw.Settings.LeftHanded end
		state.Settings.FullScreen = true
	end
	if type(raw.QuestProgress) == "table" then
		for _, q in ipairs(state.Quests) do
			local savedQ = raw.QuestProgress[q.Id]
			if type(savedQ) == "table" then
				if type(savedQ.Progress) == "number" then q.Progress = savedQ.Progress end
				if type(savedQ.Claimed) == "boolean" then q.Claimed = savedQ.Claimed end
			end
		end
	end
end

local function saveData()
	local payload = packSaveData()
	local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc then return false end
	local cache = getCacheRoot()
	cache["SnakeArcadePro_JSON_" .. tostring(player.UserId)] = encoded
	if canWriteFile then
		pcall(writefile, SAVE_FILE, encoded)
	end
	return true
end

local function loadData()
	local loadedJson = nil
	if canWriteFile then
		local hasFile = false
		if typeof(isfile) == "function" then
			local okCheck, exists = pcall(isfile, SAVE_FILE)
			hasFile = okCheck and exists
		else
			hasFile = true
		end
		if hasFile then
			local okRead, content = pcall(readfile, SAVE_FILE)
			if okRead and type(content) == "string" and #content > 2 then
				loadedJson = content
			end
		end
	end
	if not loadedJson then
		local cache = getCacheRoot()
		local mem = cache["SnakeArcadePro_JSON_" .. tostring(player.UserId)]
		if type(mem) == "string" and #mem > 2 then
			loadedJson = mem
		end
	end
	if loadedJson then
		local okDec, decoded = pcall(function() return HttpService:JSONDecode(loadedJson) end)
		if okDec and type(decoded) == "table" then
			applyLoadedData(decoded)
			return true
		end
	end
	return false
end

local hadSavedData = loadData()

-- ============================================================
-- HAM DUNG UI CARTOON ARCADE 3D & BIEU TUONG VECTOR (KHONG EMOJI)
-- ============================================================
local function getSkillDef(id)
	for _, sk in ipairs(SKILL_UPGRADES) do
		if sk.Id == id then return sk end
	end
	return SKILL_UPGRADES[1]
end

local function getSkillLevel(id)
	state.SkillUpgrades = state.SkillUpgrades or { Double = 0, Magnet = 0, Frenzy = 0, Ghost = 0, Speed = 0 }
	return math.clamp(tonumber(state.SkillUpgrades[id]) or 0, 0, SKILL_MAX_LV)
end

local function getSkillDuration(id)
	local def = getSkillDef(id)
	return (def and def.Base or 10) + getSkillLevel(id) * 3
end

local function getBoardTheme()
	state.Settings = state.Settings or {}
	local idx = tonumber(state.Settings.BoardTheme) or 1
	if idx < 1 or idx > #BOARD_THEMES then idx = 1 end
	state.Settings.BoardTheme = idx
	return BOARD_THEMES[idx], idx
end

local function addCorner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or THEME.Outline
	s.Thickness = thickness or 2
	pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
	s.Parent = parent
	return s
end

local function addTextOutline(label, thickness, color)
	local s = Instance.new("UIStroke")
	s.Color = color or THEME.Outline
	s.Thickness = thickness or 1.8
	pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual end)
	s.Parent = label
	return s
end

local function addGradient(parent, topColor, botColor, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(topColor, botColor)
	g.Rotation = rot or 90
	g.Parent = parent
	return g
end

-- Xu vang vector
function GFX.makeCartoonCoin(parent, sizePx, pos, anchor, z)
	local coin = Instance.new("Frame")
	coin.Size = UDim2.fromOffset(sizePx, sizePx)
	coin.Position = pos or UDim2.fromScale(0.5, 0.5)
	coin.AnchorPoint = anchor or Vector2.new(0, 0.5)
	coin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	coin.BorderSizePixel = 0
	coin.ZIndex = z or 4
	coin.Parent = parent
	addCorner(coin, 99)
	addStroke(coin, THEME.Outline, math.max(1.5, sizePx * 0.1))
	addGradient(coin, Color3.fromRGB(230, 198, 52), Color3.fromRGB(204, 134, 18), 90)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.fromScale(0.74, 0.74)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.BackgroundColor3 = Color3.fromRGB(218, 162, 24)
	inner.BorderSizePixel = 0
	inner.ZIndex = (z or 4) + 1
	inner.Parent = coin
	addCorner(inner, 99)
	addStroke(inner, Color3.fromRGB(148, 86, 12), 1.1)

	local dollar = Instance.new("TextLabel")
	dollar.Size = UDim2.fromScale(1, 1)
	dollar.BackgroundTransparency = 1
	dollar.Text = "$"
	dollar.TextColor3 = Color3.fromRGB(228, 206, 94)
	dollar.Font = THEME.FontHead
	dollar.TextSize = math.max(9, math.floor(sizePx * 0.62))
	dollar.ZIndex = (z or 4) + 2
	dollar.Parent = inner
	addTextOutline(dollar, 1.2, Color3.fromRGB(110, 56, 10))
	return coin
end

-- Kim cuong xanh vector
function GFX.makeCartoonGem(parent, sizePx, pos, anchor, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(sizePx, sizePx)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = anchor or Vector2.new(0, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z or 4
	wrap.Parent = parent

	local dia = Instance.new("Frame")
	dia.Size = UDim2.fromScale(0.68, 0.68)
	dia.Position = UDim2.fromScale(0.5, 0.5)
	dia.AnchorPoint = Vector2.new(0.5, 0.5)
	dia.Rotation = 45
	dia.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dia.BorderSizePixel = 0
	dia.ZIndex = (z or 4) + 1
	dia.Parent = wrap
	addCorner(dia, 3)
	addStroke(dia, THEME.Outline, math.max(1.5, sizePx * 0.09))
	addGradient(dia, Color3.fromRGB(118, 218, 238), Color3.fromRGB(42, 134, 214), 135)

	local facet = Instance.new("Frame")
	facet.Size = UDim2.fromScale(0.45, 0.45)
	facet.Position = UDim2.fromScale(0.28, 0.28)
	facet.BackgroundColor3 = Color3.fromRGB(218, 240, 248)
	facet.BackgroundTransparency = 0.45
	facet.BorderSizePixel = 0
	facet.ZIndex = (z or 4) + 2
	facet.Parent = dia
	addCorner(facet, 2)
	return wrap
end

-- Hong Ngoc tim vector (Ngoc tim quy hiem)
function GFX.makeCartoonRuby(parent, sizePx, pos, anchor, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(sizePx, sizePx)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = anchor or Vector2.new(0, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z or 4
	wrap.Parent = parent

	local dia = Instance.new("Frame")
	dia.Size = UDim2.fromScale(0.7, 0.7)
	dia.Position = UDim2.fromScale(0.5, 0.5)
	dia.AnchorPoint = Vector2.new(0.5, 0.5)
	dia.Rotation = 45
	dia.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dia.BorderSizePixel = 0
	dia.ZIndex = (z or 4) + 1
	dia.Parent = wrap
	addCorner(dia, 3)
	addStroke(dia, THEME.Outline, math.max(1.5, sizePx * 0.09))
	addGradient(dia, Color3.fromRGB(232, 92, 238), Color3.fromRGB(118, 26, 206), 135)

	local facet = Instance.new("Frame")
	facet.Size = UDim2.fromScale(0.46, 0.46)
	facet.Position = UDim2.fromScale(0.27, 0.27)
	facet.BackgroundColor3 = Color3.fromRGB(244, 192, 248)
	facet.BackgroundTransparency = 0.4
	facet.BorderSizePixel = 0
	facet.ZIndex = (z or 4) + 2
	facet.Parent = dia
	addCorner(facet, 2)
	return wrap
end

-- Bieu tuong tien te tu dong theo loai ("Coins" / "Gems" / "Rubies")
function GFX.makeCurrencyIcon(parent, kind, sizePx, pos, anchor, z)
	if kind == "Gems" then
		return GFX.makeCartoonGem(parent, sizePx, pos, anchor, z)
	elseif kind == "Rubies" then
		return GFX.makeCartoonRuby(parent, sizePx, pos, anchor, z)
	end
	return GFX.makeCartoonCoin(parent, sizePx, pos, anchor, z)
end

function GFX.makeVectorCrown(parent, sizePx, pos, topCol, botCol, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(sizePx, sizePx)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z or 6
	wrap.Parent = parent

	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(0.86, 0.44)
	base.Position = UDim2.fromScale(0.07, 0.46)
	base.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	base.BorderSizePixel = 0
	base.ZIndex = (z or 6) + 1
	base.Parent = wrap
	addCorner(base, 3)
	addStroke(base, THEME.Outline, 1.5)
	addGradient(base, topCol or Color3.fromRGB(228, 194, 52), botCol or Color3.fromRGB(186, 128, 18), 90)

	for _, xP in ipairs({ 0.1, 0.39, 0.68 }) do
		local tip = Instance.new("Frame")
		tip.Size = UDim2.fromScale(0.22, 0.34)
		tip.Position = UDim2.fromScale(xP, (xP == 0.39) and 0.14 or 0.24)
		tip.BackgroundColor3 = topCol or Color3.fromRGB(228, 194, 52)
		tip.BorderSizePixel = 0
		tip.ZIndex = z or 6
		tip.Parent = wrap
		addCorner(tip, 3)
		addStroke(tip, THEME.Outline, 1.4)
	end
	return wrap
end

function GFX.makeCartoonFruit(parent, sizePx, pos, data)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(sizePx, sizePx)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = 3
	wrap.Parent = parent

	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(0.82, 0.78)
	body.Position = UDim2.fromScale(0.5, 0.58)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	body.BorderSizePixel = 0
	body.ZIndex = 3
	body.Parent = wrap
	addCorner(body, 99)
	addStroke(body, THEME.Outline, 1.8)
	addGradient(body, data.Top, data.Bot, 90)

	local shine = Instance.new("Frame")
	shine.Size = UDim2.fromScale(0.28, 0.22)
	shine.Position = UDim2.fromScale(0.18, 0.16)
	shine.Rotation = -22
	shine.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
	shine.BackgroundTransparency = 0.35
	shine.BorderSizePixel = 0
	shine.ZIndex = 4
	shine.Parent = body
	addCorner(shine, 99)

	local leaf = Instance.new("Frame")
	leaf.Size = UDim2.fromScale(0.36, 0.22)
	leaf.Position = UDim2.fromScale(0.52, 0.06)
	leaf.Rotation = -26
	leaf.BackgroundColor3 = data.Leaf or Color3.fromRGB(68, 194, 62)
	leaf.BorderSizePixel = 0
	leaf.ZIndex = 5
	leaf.Parent = wrap
	addCorner(leaf, 99)
	addStroke(leaf, THEME.Outline, 1.4)
	return wrap
end

-- Vat pham bo tro tren ban choi: huy hieu phat sang + icon sac net (chi trong phan choi)
function GFX.makePowerupGraphic(parent, sizePx, pos, data)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(sizePx, sizePx)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundColor3 = data.Color
	wrap.BackgroundTransparency = 0.55
	wrap.BorderSizePixel = 0
	wrap.ZIndex = 3
	wrap.Parent = parent
	addCorner(wrap, 99)
	addStroke(wrap, data.Color, 1.8)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromScale(0.92, 0.92)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.BackgroundTransparency = 1
	icon.Text = data.Icon or "*"
	icon.TextScaled = true
	icon.Font = THEME.FontHead
	icon.ZIndex = 4
	icon.Parent = wrap
	return wrap
end

local function makeArcadeBtn(parent, text, size, pos, topColor, botColor, cornerRadius, opts)
	opts = opts or {}
	local r = cornerRadius or 12
	local depth = opts.Depth or 3

	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos or UDim2.new()
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.ZIndex = opts.ZIndex or 4
	btn.Parent = parent

	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.new(1, 0, 1, -depth)
	shadow.Position = UDim2.fromOffset(0, depth)
	shadow.BackgroundColor3 = THEME.Outline
	shadow.BorderSizePixel = 0
	shadow.ZIndex = btn.ZIndex
	shadow.Parent = btn
	addCorner(shadow, r)

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.Position = UDim2.fromOffset(0, 0)
	face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	face.BorderSizePixel = 0
	face.ClipsDescendants = true
	face.ZIndex = btn.ZIndex + 1
	face.Parent = btn
	addCorner(face, r)
	local faceStroke = addStroke(face, THEME.Outline, opts.Stroke or 2.2)
	addGradient(face, topColor, botColor or topColor, 90)

	local gloss = Instance.new("Frame")
	gloss.Size = UDim2.new(0.88, 0, 0.34, 0)
	gloss.Position = UDim2.new(0.06, 0, 0.06, 0)
	gloss.BackgroundColor3 = Color3.fromRGB(235, 240, 248)
	gloss.BackgroundTransparency = 0.76
	gloss.BorderSizePixel = 0
	gloss.ZIndex = btn.ZIndex + 2
	gloss.Parent = face
	addCorner(gloss, math.max(4, r - 3))

	if r < 18 and not opts.NoTopRim then
		local topRim = Instance.new("Frame")
		topRim.Size = UDim2.new(0.82, 0, 0, 1)
		topRim.Position = UDim2.new(0.09, 0, 0, 1)
		topRim.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		topRim.BackgroundTransparency = 0.52
		topRim.BorderSizePixel = 0
		topRim.ZIndex = btn.ZIndex + 2
		topRim.Parent = face
	end

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = opts.LabelSize or UDim2.fromScale(1, 1)
	label.Position = opts.LabelPos or UDim2.new()
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = opts.TextColor or THEME.TextMain
	label.Font = THEME.FontHead
	label.TextSize = opts.TextSize or 13
	label.TextXAlignment = opts.TextAlign or Enum.TextXAlignment.Center
	label.ZIndex = btn.ZIndex + 4
	label.Parent = face
	addTextOutline(label, opts.TextStroke or 1.8, THEME.Outline)

	btn.MouseButton1Down:Connect(function()
		face.Position = UDim2.fromOffset(0, math.max(1, depth - 1))
	end)
	local function release()
		face.Position = UDim2.fromOffset(0, 0)
	end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)

	return btn, label, face, faceStroke
end

-- Nut bam Cartoon 2 tang (Card nen + Ribbon ten co sao vang) cho 6 nut menu duoi
local function makeCartoonNavBtn(parent, text, size, cfg)
	local z = cfg.ZIndex or 4
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.ZIndex = z
	btn.Parent = parent

	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ZIndex = z
	holder.Parent = btn

	-- Card nen phia tren (hinh khien bo tron)
	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, -12, 0, 48)
	cardShadow.Position = UDim2.fromOffset(6, 6)
	cardShadow.BackgroundColor3 = THEME.Outline
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = z
	cardShadow.Parent = holder
	addCorner(cardShadow, 14)

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.new(1, -12, 0, 48)
	card.Position = UDim2.fromOffset(6, 3)
	card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	card.BorderSizePixel = 0
	card.ZIndex = z + 1
	card.Parent = holder
	addCorner(card, 14)
	addStroke(card, THEME.Outline, 2.6)
	addGradient(card, cfg.CardTop, cfg.CardBot, 90)

	local innerRim = Instance.new("Frame")
	innerRim.Size = UDim2.new(1, -6, 1, -6)
	innerRim.Position = UDim2.fromOffset(3, 3)
	innerRim.BackgroundTransparency = 1
	innerRim.BorderSizePixel = 0
	innerRim.ZIndex = z + 2
	innerRim.Parent = card
	addCorner(innerRim, 11)
	local rimStroke = addStroke(innerRim, cfg.RimColor or Color3.fromRGB(255, 255, 255), 1.6)
	rimStroke.Transparency = 0.32

	local cardGloss = Instance.new("Frame")
	cardGloss.Size = UDim2.new(0.82, 0, 0.34, 0)
	cardGloss.Position = UDim2.new(0.09, 0, 0.08, 0)
	cardGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	cardGloss.BackgroundTransparency = 0.76
	cardGloss.BorderSizePixel = 0
	cardGloss.ZIndex = z + 2
	cardGloss.Parent = card
	addCorner(cardGloss, 8)

	-- Vung chua icon (dat tren card, co the nho nhe len mep tren)
	local iconSlot = Instance.new("Frame")
	iconSlot.Name = "IconSlot"
	iconSlot.Size = UDim2.new(1, 0, 0, 48)
	iconSlot.Position = UDim2.fromOffset(0, 0)
	iconSlot.BackgroundTransparency = 1
	iconSlot.BorderSizePixel = 0
	iconSlot.ZIndex = z + 3
	iconSlot.Parent = holder

	-- Dai ribbon nhan ten ben duoi (rong hon card, bo tron, 2 sao vang 2 ben)
	local ribShadow = Instance.new("Frame")
	ribShadow.Size = UDim2.new(1, 0, 0, 24)
	ribShadow.Position = UDim2.new(0, 0, 1, -24)
	ribShadow.BackgroundColor3 = THEME.Outline
	ribShadow.BorderSizePixel = 0
	ribShadow.ZIndex = z + 5
	ribShadow.Parent = holder
	addCorner(ribShadow, 12)

	local ribbon = Instance.new("Frame")
	ribbon.Name = "Ribbon"
	ribbon.Size = UDim2.new(1, 0, 0, 24)
	ribbon.Position = UDim2.new(0, 0, 1, -27)
	ribbon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ribbon.BorderSizePixel = 0
	ribbon.ZIndex = z + 6
	ribbon.Parent = holder
	addCorner(ribbon, 12)
	addStroke(ribbon, THEME.Outline, 2.4)
	addGradient(ribbon, cfg.RibTop, cfg.RibBot, 90)

	local ribGloss = Instance.new("Frame")
	ribGloss.Size = UDim2.new(0.88, 0, 0, 8)
	ribGloss.Position = UDim2.new(0.06, 0, 0, 2)
	ribGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ribGloss.BackgroundTransparency = 0.72
	ribGloss.BorderSizePixel = 0
	ribGloss.ZIndex = z + 7
	ribGloss.Parent = ribbon
	addCorner(ribGloss, 6)

	for _, xPos in ipairs({ UDim2.new(0, 6, 0.5, -2), UDim2.new(1, -11, 0.5, -2) }) do
		local star = Instance.new("Frame")
		star.Size = UDim2.fromOffset(5, 5)
		star.Position = xPos
		star.Rotation = 45
		star.BackgroundColor3 = Color3.fromRGB(255, 224, 58)
		star.BorderSizePixel = 0
		star.ZIndex = z + 7
		star.Parent = ribbon
		addStroke(star, THEME.Outline, 1)
	end

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -22, 1, 0)
	label.Position = UDim2.fromOffset(11, -1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(255, 248, 226)
	label.Font = THEME.FontHead
	label.TextSize = cfg.TextSize or 12
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.ZIndex = z + 8
	label.Parent = ribbon
	addTextOutline(label, 2.2, THEME.Outline)

	btn.MouseButton1Down:Connect(function()
		holder.Position = UDim2.fromOffset(0, 3)
	end)
	local function release()
		holder.Position = UDim2.fromOffset(0, 0)
	end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)

	return btn, label, iconSlot
end

-- Bo 6 bieu tuong vector cartoon cho thanh nut duoi (Shop, Vong Quay, Qua Tang, Nhiem Vu, Cai Dat, Thoat)
function GFX.buildShopIcon(parent, z)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(42, 38)
	box.Position = UDim2.new(0.5, -21, 0, 5)
	box.BackgroundTransparency = 1
	box.ZIndex = z
	box.Parent = parent

	-- Than cua hang mau kem
	local base = Instance.new("Frame")
	base.Size = UDim2.fromOffset(30, 20)
	base.Position = UDim2.fromOffset(5, 14)
	base.BackgroundColor3 = Color3.fromRGB(255, 232, 188)
	base.BorderSizePixel = 0
	base.ZIndex = z
	base.Parent = box
	addCorner(base, 5)
	addStroke(base, THEME.Outline, 2.0)

	-- Cua so xanh duong
	local win = Instance.new("Frame")
	win.Size = UDim2.fromOffset(10, 10)
	win.Position = UDim2.fromOffset(6, 6)
	win.BackgroundColor3 = Color3.fromRGB(48, 178, 246)
	win.BorderSizePixel = 0
	win.ZIndex = z + 1
	win.Parent = base
	addCorner(win, 3)
	addStroke(win, THEME.Outline, 1.4)

	-- Mai hien soc do trang
	local roof = Instance.new("Frame")
	roof.Size = UDim2.fromOffset(36, 14)
	roof.Position = UDim2.fromOffset(2, 3)
	roof.BackgroundColor3 = Color3.fromRGB(232, 42, 42)
	roof.BorderSizePixel = 0
	roof.ClipsDescendants = true
	roof.ZIndex = z + 2
	roof.Parent = box
	addCorner(roof, 6)
	addStroke(roof, THEME.Outline, 2.0)

	for i = 0, 3 do
		local stripe = Instance.new("Frame")
		stripe.Size = UDim2.fromOffset(5, 14)
		stripe.Position = UDim2.fromOffset(4 + i * 9, 0)
		stripe.BackgroundColor3 = Color3.fromRGB(252, 248, 244)
		stripe.BorderSizePixel = 0
		stripe.ZIndex = z + 3
		stripe.Parent = roof
	end

	-- Dong xu vang ngoi sao goc phai duoi
	local coin = Instance.new("Frame")
	coin.Size = UDim2.fromOffset(16, 16)
	coin.Position = UDim2.fromOffset(25, 20)
	coin.BackgroundColor3 = Color3.fromRGB(255, 204, 34)
	coin.BorderSizePixel = 0
	coin.ZIndex = z + 4
	coin.Parent = box
	addCorner(coin, 99)
	addStroke(coin, THEME.Outline, 1.8)

	local coinIn = Instance.new("Frame")
	coinIn.Size = UDim2.fromOffset(10, 10)
	coinIn.Position = UDim2.fromScale(0.5, 0.5)
	coinIn.AnchorPoint = Vector2.new(0.5, 0.5)
	coinIn.BackgroundColor3 = Color3.fromRGB(244, 164, 18)
	coinIn.BorderSizePixel = 0
	coinIn.ZIndex = z + 4
	coinIn.Parent = coin
	addCorner(coinIn, 99)

	local coinStar = Instance.new("Frame")
	coinStar.Size = UDim2.fromOffset(5, 5)
	coinStar.Position = UDim2.fromScale(0.5, 0.5)
	coinStar.AnchorPoint = Vector2.new(0.5, 0.5)
	coinStar.Rotation = 45
	coinStar.BackgroundColor3 = Color3.fromRGB(255, 240, 142)
	coinStar.BorderSizePixel = 0
	coinStar.ZIndex = z + 4
	coinStar.Parent = coin
end

function GFX.buildWheelIcon(parent, z)
	local rim = Instance.new("Frame")
	rim.Size = UDim2.fromOffset(36, 36)
	rim.Position = UDim2.new(0.5, -18, 0, 5)
	rim.BackgroundColor3 = Color3.fromRGB(255, 204, 34)
	rim.BorderSizePixel = 0
	rim.ZIndex = z
	rim.Parent = parent
	addCorner(rim, 99)
	addStroke(rim, THEME.Outline, 2.2)

	local disc = Instance.new("Frame")
	disc.Size = UDim2.fromOffset(26, 26)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.BackgroundColor3 = Color3.fromRGB(196, 62, 232)
	disc.BorderSizePixel = 0
	disc.ClipsDescendants = true
	disc.ZIndex = z + 1
	disc.Parent = rim
	addCorner(disc, 99)
	addStroke(disc, THEME.Outline, 1.4)

	local q1 = Instance.new("Frame")
	q1.Size = UDim2.fromScale(0.5, 0.5)
	q1.Position = UDim2.fromScale(0.5, 0)
	q1.BackgroundColor3 = Color3.fromRGB(246, 118, 28)
	q1.BorderSizePixel = 0
	q1.ZIndex = z + 1
	q1.Parent = disc

	local q2 = Instance.new("Frame")
	q2.Size = UDim2.fromScale(0.5, 0.5)
	q2.Position = UDim2.fromScale(0, 0.5)
	q2.BackgroundColor3 = Color3.fromRGB(46, 184, 248)
	q2.BorderSizePixel = 0
	q2.ZIndex = z + 1
	q2.Parent = disc

	local q3 = Instance.new("Frame")
	q3.Size = UDim2.fromScale(0.5, 0.5)
	q3.Position = UDim2.fromScale(0.5, 0.5)
	q3.BackgroundColor3 = Color3.fromRGB(108, 224, 52)
	q3.BorderSizePixel = 0
	q3.ZIndex = z + 1
	q3.Parent = disc

	local hub = Instance.new("Frame")
	hub.Size = UDim2.fromOffset(11, 11)
	hub.Position = UDim2.fromScale(0.5, 0.5)
	hub.AnchorPoint = Vector2.new(0.5, 0.5)
	hub.BackgroundColor3 = Color3.fromRGB(255, 214, 48)
	hub.BorderSizePixel = 0
	hub.ZIndex = z + 2
	hub.Parent = rim
	addCorner(hub, 99)
	addStroke(hub, THEME.Outline, 1.5)

	local hubStar = Instance.new("Frame")
	hubStar.Size = UDim2.fromOffset(4, 4)
	hubStar.Position = UDim2.fromScale(0.5, 0.5)
	hubStar.AnchorPoint = Vector2.new(0.5, 0.5)
	hubStar.Rotation = 45
	hubStar.BackgroundColor3 = Color3.fromRGB(255, 248, 178)
	hubStar.BorderSizePixel = 0
	hubStar.ZIndex = z + 3
	hubStar.Parent = hub

	local pin = Instance.new("Frame")
	pin.Size = UDim2.fromOffset(9, 9)
	pin.Position = UDim2.new(0.5, -4, 0, -4)
	pin.Rotation = 45
	pin.BackgroundColor3 = Color3.fromRGB(238, 38, 42)
	pin.BorderSizePixel = 0
	pin.ZIndex = z + 3
	pin.Parent = rim
	addCorner(pin, 2)
	addStroke(pin, THEME.Outline, 1.5)
end

function GFX.buildGiftIcon(parent, z)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(42, 38)
	box.Position = UDim2.new(0.5, -21, 0, 4)
	box.BackgroundTransparency = 1
	box.ZIndex = z
	box.Parent = parent

	-- Than hop qua do tuoi
	local body = Instance.new("Frame")
	body.Size = UDim2.fromOffset(26, 20)
	body.Position = UDim2.fromOffset(8, 15)
	body.BackgroundColor3 = Color3.fromRGB(234, 42, 48)
	body.BorderSizePixel = 0
	body.ZIndex = z
	body.Parent = box
	addCorner(body, 4)
	addStroke(body, THEME.Outline, 2.0)

	-- Nap hop qua do sang
	local lid = Instance.new("Frame")
	lid.Size = UDim2.fromOffset(30, 8)
	lid.Position = UDim2.fromOffset(6, 10)
	lid.BackgroundColor3 = Color3.fromRGB(248, 56, 62)
	lid.BorderSizePixel = 0
	lid.ZIndex = z + 1
	lid.Parent = box
	addCorner(lid, 3)
	addStroke(lid, THEME.Outline, 1.9)

	-- Ruy bang vang doc
	local ribV = Instance.new("Frame")
	ribV.Size = UDim2.fromOffset(6, 25)
	ribV.Position = UDim2.fromOffset(18, 10)
	ribV.BackgroundColor3 = Color3.fromRGB(255, 206, 36)
	ribV.BorderSizePixel = 0
	ribV.ZIndex = z + 2
	ribV.Parent = box

	-- Ruy bang vang ngang
	local ribH = Instance.new("Frame")
	ribH.Size = UDim2.fromOffset(26, 5)
	ribH.Position = UDim2.fromOffset(8, 22)
	ribH.BackgroundColor3 = Color3.fromRGB(255, 206, 36)
	ribH.BorderSizePixel = 0
	ribH.ZIndex = z + 2
	ribH.Parent = box

	-- No vang phia tren
	for _, xBow in ipairs({ 10, 21 }) do
		local bow = Instance.new("Frame")
		bow.Size = UDim2.fromOffset(11, 8)
		bow.Position = UDim2.fromOffset(xBow, 3)
		bow.BackgroundColor3 = Color3.fromRGB(255, 214, 44)
		bow.BorderSizePixel = 0
		bow.ZIndex = z + 3
		bow.Parent = box
		addCorner(bow, 99)
		addStroke(bow, THEME.Outline, 1.7)
	end

	-- 2 sao lap lanh vang 2 ben hop qua
	for _, pt in ipairs({ { 1, 20 }, { 36, 24 } }) do
		local sp = Instance.new("Frame")
		sp.Size = UDim2.fromOffset(5, 5)
		sp.Position = UDim2.fromOffset(pt[1], pt[2])
		sp.Rotation = 45
		sp.BackgroundColor3 = Color3.fromRGB(255, 232, 64)
		sp.BorderSizePixel = 0
		sp.ZIndex = z + 3
		sp.Parent = box
		addStroke(sp, THEME.Outline, 1)
	end
end

function GFX.buildQuestIcon(parent, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(42, 38)
	wrap.Position = UDim2.new(0.5, -21, 0, 4)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	-- Bang go kep giay
	local board = Instance.new("Frame")
	board.Size = UDim2.fromOffset(26, 31)
	board.Position = UDim2.fromOffset(5, 5)
	board.BackgroundColor3 = Color3.fromRGB(186, 102, 42)
	board.BorderSizePixel = 0
	board.ZIndex = z
	board.Parent = wrap
	addCorner(board, 5)
	addStroke(board, THEME.Outline, 2.0)

	-- To giay trang kem
	local paper = Instance.new("Frame")
	paper.Size = UDim2.fromOffset(20, 23)
	paper.Position = UDim2.fromOffset(3, 5)
	paper.BackgroundColor3 = Color3.fromRGB(252, 242, 224)
	paper.BorderSizePixel = 0
	paper.ZIndex = z + 1
	paper.Parent = board
	addCorner(paper, 3)

	-- Kep xanh duong phia tren
	local clip = Instance.new("Frame")
	clip.Size = UDim2.fromOffset(12, 6)
	clip.Position = UDim2.fromOffset(12, 2)
	clip.BackgroundColor3 = Color3.fromRGB(38, 146, 248)
	clip.BorderSizePixel = 0
	clip.ZIndex = z + 2
	clip.Parent = wrap
	addCorner(clip, 3)
	addStroke(clip, THEME.Outline, 1.6)

	-- 3 dau tick xanh + 3 dong ke
	for i = 0, 2 do
		local chk = Instance.new("Frame")
		chk.Size = UDim2.fromOffset(4, 4)
		chk.Position = UDim2.fromOffset(2, 4 + i * 6)
		chk.BackgroundColor3 = Color3.fromRGB(48, 186, 56)
		chk.BorderSizePixel = 0
		chk.ZIndex = z + 2
		chk.Parent = paper
		addCorner(chk, 99)

		local ln = Instance.new("Frame")
		ln.Size = UDim2.fromOffset(10, 2)
		ln.Position = UDim2.fromOffset(8, 5 + i * 6)
		ln.BackgroundColor3 = Color3.fromRGB(168, 148, 132)
		ln.BorderSizePixel = 0
		ln.ZIndex = z + 2
		ln.Parent = paper
		addCorner(ln, 1)
	end

	-- But chi vang nghieng ben phai
	local pencil = Instance.new("Frame")
	pencil.Size = UDim2.fromOffset(7, 22)
	pencil.Position = UDim2.fromOffset(29, 13)
	pencil.Rotation = 30
	pencil.BackgroundColor3 = Color3.fromRGB(255, 208, 36)
	pencil.BorderSizePixel = 0
	pencil.ZIndex = z + 3
	pencil.Parent = wrap
	addCorner(pencil, 2)
	addStroke(pencil, THEME.Outline, 1.6)

	local eraser = Instance.new("Frame")
	eraser.Size = UDim2.fromOffset(7, 5)
	eraser.Position = UDim2.fromOffset(0, 0)
	eraser.BackgroundColor3 = Color3.fromRGB(48, 136, 232)
	eraser.BorderSizePixel = 0
	eraser.ZIndex = z + 4
	eraser.Parent = pencil
	addCorner(eraser, 2)
end

function GFX.buildChestIcon(parent, z)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(28, 22)
	box.Position = UDim2.new(0.5, -14, 0, 8)
	box.BackgroundColor3 = Color3.fromRGB(154, 74, 34)
	box.BorderSizePixel = 0
	box.ZIndex = z
	box.Parent = parent
	addCorner(box, 5)
	addStroke(box, THEME.Outline, 1.7)

	local band = Instance.new("Frame")
	band.Size = UDim2.new(1, 0, 0, 4)
	band.Position = UDim2.fromOffset(0, 8)
	band.BackgroundColor3 = Color3.fromRGB(218, 178, 46)
	band.BorderSizePixel = 0
	band.ZIndex = z + 1
	band.Parent = box

	local lock = Instance.new("Frame")
	lock.Size = UDim2.fromOffset(7, 8)
	lock.Position = UDim2.fromOffset(10, 7)
	lock.BackgroundColor3 = Color3.fromRGB(224, 192, 62)
	lock.BorderSizePixel = 0
	lock.ZIndex = z + 2
	lock.Parent = box
	addCorner(lock, 2)
	addStroke(lock, THEME.Outline, 1.3)
end

function GFX.buildGearIcon(parent, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(34, 34)
	wrap.Position = UDim2.new(0.5, -17, 0, 6)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	for _, rot in ipairs({ 0, 45 }) do
		local teeth = Instance.new("Frame")
		teeth.Size = UDim2.fromOffset(26, 26)
		teeth.Position = UDim2.fromScale(0.5, 0.5)
		teeth.AnchorPoint = Vector2.new(0.5, 0.5)
		teeth.Rotation = rot
		teeth.BackgroundColor3 = Color3.fromRGB(224, 232, 242)
		teeth.BorderSizePixel = 0
		teeth.ZIndex = z
		teeth.Parent = wrap
		addCorner(teeth, 5)
		addStroke(teeth, THEME.Outline, 2.0)
	end

	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromOffset(25, 25)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundColor3 = Color3.fromRGB(232, 238, 246)
	ring.BorderSizePixel = 0
	ring.ZIndex = z + 1
	ring.Parent = wrap
	addCorner(ring, 99)

	local hole = Instance.new("Frame")
	hole.Size = UDim2.fromOffset(11, 11)
	hole.Position = UDim2.fromScale(0.5, 0.5)
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.BackgroundColor3 = Color3.fromRGB(68, 192, 32)
	hole.BorderSizePixel = 0
	hole.ZIndex = z + 2
	hole.Parent = ring
	addCorner(hole, 99)
	addStroke(hole, THEME.Outline, 1.8)
end

function GFX.buildExitDoorIcon(parent, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(38, 36)
	wrap.Position = UDim2.new(0.5, -19, 0, 5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	-- Khung cua go nau cam
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(22, 30)
	frame.Position = UDim2.fromOffset(4, 3)
	frame.BackgroundColor3 = Color3.fromRGB(218, 124, 38)
	frame.BorderSizePixel = 0
	frame.ZIndex = z
	frame.Parent = wrap
	addCorner(frame, 5)
	addStroke(frame, THEME.Outline, 2.0)

	-- Mat trong cua go dam
	local door = Instance.new("Frame")
	door.Size = UDim2.fromOffset(14, 22)
	door.Position = UDim2.fromOffset(4, 4)
	door.BackgroundColor3 = Color3.fromRGB(154, 72, 20)
	door.BorderSizePixel = 0
	door.ZIndex = z + 1
	door.Parent = frame
	addCorner(door, 3)
	addStroke(door, THEME.Outline, 1.4)

	-- Mui ten xanh duong chi ra ngoai
	local shaft = Instance.new("Frame")
	shaft.Size = UDim2.fromOffset(13, 8)
	shaft.Position = UDim2.fromOffset(15, 14)
	shaft.BackgroundColor3 = Color3.fromRGB(36, 174, 255)
	shaft.BorderSizePixel = 0
	shaft.ZIndex = z + 2
	shaft.Parent = wrap
	addCorner(shaft, 3)
	addStroke(shaft, THEME.Outline, 1.8)

	local tip = Instance.new("Frame")
	tip.Size = UDim2.fromOffset(11, 11)
	tip.Position = UDim2.fromOffset(23, 12)
	tip.Rotation = 45
	tip.BackgroundColor3 = Color3.fromRGB(36, 174, 255)
	tip.BorderSizePixel = 0
	tip.ZIndex = z + 2
	tip.Parent = wrap
	addCorner(tip, 2)
	addStroke(tip, THEME.Outline, 1.8)
end

function GFX.buildHomeIcon(parent, sizePx, pos, z)
	local s = sizePx or 20
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(s, s)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.BorderSizePixel = 0
	wrap.ZIndex = z or 10
	wrap.Parent = parent

	-- Hai canh mai nha chu V mau trang sang
	local roofL = Instance.new("Frame")
	roofL.Size = UDim2.fromOffset(math.floor(s * 0.62), math.max(3, math.floor(s * 0.19)))
	roofL.Position = UDim2.fromScale(0.28, 0.28)
	roofL.AnchorPoint = Vector2.new(0.5, 0.5)
	roofL.Rotation = -42
	roofL.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
	roofL.BorderSizePixel = 0
	roofL.ZIndex = (z or 10) + 2
	roofL.Parent = wrap
	addCorner(roofL, 99)

	local roofR = Instance.new("Frame")
	roofR.Size = UDim2.fromOffset(math.floor(s * 0.62), math.max(3, math.floor(s * 0.19)))
	roofR.Position = UDim2.fromScale(0.72, 0.28)
	roofR.AnchorPoint = Vector2.new(0.5, 0.5)
	roofR.Rotation = 42
	roofR.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
	roofR.BorderSizePixel = 0
	roofR.ZIndex = (z or 10) + 2
	roofR.Parent = wrap
	addCorner(roofR, 99)

	-- Than nha hinh vuong trang chuyen xanh nhat o chan
	local body = Instance.new("Frame")
	body.Size = UDim2.fromOffset(math.floor(s * 0.64), math.floor(s * 0.48))
	body.Position = UDim2.fromScale(0.5, 0.68)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	body.BorderSizePixel = 0
	body.ZIndex = (z or 10) + 1
	body.Parent = wrap
	addCorner(body, 2)
	addGradient(body, Color3.fromRGB(248, 252, 255), Color3.fromRGB(198, 220, 246), 90)

	-- Cua ra vao khoet toi o giua chan nha
	local door = Instance.new("Frame")
	door.Size = UDim2.fromOffset(math.max(4, math.floor(s * 0.22)), math.max(5, math.floor(s * 0.28)))
	door.Position = UDim2.new(0.5, 0, 1, 0)
	door.AnchorPoint = Vector2.new(0.5, 1)
	door.BackgroundColor3 = Color3.fromRGB(36, 26, 68)
	door.BorderSizePixel = 0
	door.ZIndex = (z or 10) + 2
	door.Parent = body
	addCorner(door, 1)

	return wrap
end

function GFX.buildPlayIcon(parent, sizePx, pos, z)
	local s = sizePx or 18
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(s, s)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.BorderSizePixel = 0
	wrap.ZIndex = z or 10
	wrap.Parent = parent

	-- Tam giac Play dac ve bang cac thanh doc Frame (sac net 100%, khong dung ky tu chu)
	local steps = 6
	local totalW = math.floor(s * 0.72)
	local barW = math.max(2, math.ceil(totalW / steps))
	local startX = math.floor((s - totalW) * 0.5) + 1
	for i = 0, steps - 1 do
		local frac = 1 - (i / steps)
		local h = math.max(3, math.floor(s * 0.82 * frac))
		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromOffset(barW + 1, h)
		bar.Position = UDim2.new(0, startX + i * barW, 0.5, 0)
		bar.AnchorPoint = Vector2.new(0, 0.5)
		bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		bar.BorderSizePixel = 0
		bar.ZIndex = (z or 10) + 1
		bar.Parent = wrap
		addCorner(bar, 2)
		addGradient(bar, Color3.fromRGB(250, 253, 255), Color3.fromRGB(204, 228, 250), 90)
	end

	return wrap
end

function GFX.buildReplayIcon(parent, sizePx, pos, z)
	local s = sizePx or 18
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(s, s)
	wrap.Position = pos or UDim2.fromScale(0.5, 0.5)
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.BackgroundTransparency = 1
	wrap.BorderSizePixel = 0
	wrap.ZIndex = z or 10
	wrap.Parent = parent

	local ringSz = math.floor(s * 0.78)
	local halfH = math.floor(s * 0.40)

	-- Nua cung tron tren (cat ngang tao khoang ho giua 2 cung dung mau anh 3)
	local topClip = Instance.new("Frame")
	topClip.Size = UDim2.fromOffset(s, halfH)
	topClip.Position = UDim2.fromOffset(0, 1)
	topClip.BackgroundTransparency = 1
	topClip.ClipsDescendants = true
	topClip.ZIndex = (z or 10) + 1
	topClip.Parent = wrap

	local topArc = Instance.new("Frame")
	topArc.Size = UDim2.fromOffset(ringSz, ringSz)
	topArc.Position = UDim2.new(0.5, 0, 0, math.floor((s - ringSz) * 0.5))
	topArc.AnchorPoint = Vector2.new(0.5, 0)
	topArc.BackgroundTransparency = 1
	topArc.BorderSizePixel = 0
	topArc.ZIndex = (z or 10) + 1
	topArc.Parent = topClip
	addCorner(topArc, 99)
	addStroke(topArc, Color3.fromRGB(248, 252, 255), 2.8)

	-- Nua cung tron duoi
	local botClip = Instance.new("Frame")
	botClip.Size = UDim2.fromOffset(s, halfH)
	botClip.Position = UDim2.new(0, 0, 1, -halfH - 1)
	botClip.BackgroundTransparency = 1
	botClip.ClipsDescendants = true
	botClip.ZIndex = (z or 10) + 1
	botClip.Parent = wrap

	local botArc = Instance.new("Frame")
	botArc.Size = UDim2.fromOffset(ringSz, ringSz)
	botArc.Position = UDim2.new(0.5, 0, 1, -math.floor((s - ringSz) * 0.5))
	botArc.AnchorPoint = Vector2.new(0.5, 1)
	botArc.BackgroundTransparency = 1
	botArc.BorderSizePixel = 0
	botArc.ZIndex = (z or 10) + 1
	botArc.Parent = botClip
	addCorner(botArc, 99)
	addStroke(botArc, Color3.fromRGB(214, 232, 252), 2.8)

	-- Dau mui ten phai-tren (chi xuong phai)
	local aTop1 = Instance.new("Frame")
	aTop1.Size = UDim2.fromOffset(6, 2.5)
	aTop1.Position = UDim2.fromScale(0.78, 0.36)
	aTop1.AnchorPoint = Vector2.new(0.5, 0.5)
	aTop1.Rotation = 18
	aTop1.BackgroundColor3 = Color3.fromRGB(248, 252, 255)
	aTop1.BorderSizePixel = 0
	aTop1.ZIndex = (z or 10) + 3
	aTop1.Parent = wrap
	addCorner(aTop1, 99)

	local aTop2 = Instance.new("Frame")
	aTop2.Size = UDim2.fromOffset(2.5, 6)
	aTop2.Position = UDim2.fromScale(0.86, 0.27)
	aTop2.AnchorPoint = Vector2.new(0.5, 0.5)
	aTop2.Rotation = 18
	aTop2.BackgroundColor3 = Color3.fromRGB(248, 252, 255)
	aTop2.BorderSizePixel = 0
	aTop2.ZIndex = (z or 10) + 3
	aTop2.Parent = wrap
	addCorner(aTop2, 99)

	-- Dau mui ten trai-duoi (chi len trai)
	local aBot1 = Instance.new("Frame")
	aBot1.Size = UDim2.fromOffset(6, 2.5)
	aBot1.Position = UDim2.fromScale(0.22, 0.64)
	aBot1.AnchorPoint = Vector2.new(0.5, 0.5)
	aBot1.Rotation = 18
	aBot1.BackgroundColor3 = Color3.fromRGB(224, 238, 255)
	aBot1.BorderSizePixel = 0
	aBot1.ZIndex = (z or 10) + 3
	aBot1.Parent = wrap
	addCorner(aBot1, 99)

	local aBot2 = Instance.new("Frame")
	aBot2.Size = UDim2.fromOffset(2.5, 6)
	aBot2.Position = UDim2.fromScale(0.14, 0.73)
	aBot2.AnchorPoint = Vector2.new(0.5, 0.5)
	aBot2.Rotation = 18
	aBot2.BackgroundColor3 = Color3.fromRGB(224, 238, 255)
	aBot2.BorderSizePixel = 0
	aBot2.ZIndex = (z or 10) + 3
	aBot2.Parent = wrap
	addCorner(aBot2, 99)

	return wrap
end

function GFX.buildUpgradeIcon(parent, z)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromOffset(38, 36)
	wrap.Position = UDim2.new(0.5, -19, 0, 5)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = z
	wrap.Parent = parent

	-- Than mui ten nang cap vang sang chi len
	local stem = Instance.new("Frame")
	stem.Size = UDim2.fromOffset(12, 16)
	stem.Position = UDim2.fromOffset(13, 17)
	stem.BackgroundColor3 = Color3.fromRGB(255, 214, 48)
	stem.BorderSizePixel = 0
	stem.ZIndex = z + 1
	stem.Parent = wrap
	addCorner(stem, 3)
	addStroke(stem, THEME.Outline, 2.0)

	-- Dau mui ten len hinh thoi rong
	local headL = Instance.new("Frame")
	headL.Size = UDim2.fromOffset(17, 7)
	headL.Position = UDim2.fromOffset(5, 11)
	headL.Rotation = -42
	headL.BackgroundColor3 = Color3.fromRGB(255, 224, 68)
	headL.BorderSizePixel = 0
	headL.ZIndex = z + 2
	headL.Parent = wrap
	addCorner(headL, 4)
	addStroke(headL, THEME.Outline, 1.9)

	local headR = Instance.new("Frame")
	headR.Size = UDim2.fromOffset(17, 7)
	headR.Position = UDim2.fromOffset(16, 11)
	headR.Rotation = 42
	headR.BackgroundColor3 = Color3.fromRGB(255, 224, 68)
	headR.BorderSizePixel = 0
	headR.ZIndex = z + 2
	headR.Parent = wrap
	addCorner(headR, 4)
	addStroke(headR, THEME.Outline, 1.9)

	-- 2 sao lap lanh trang vang 2 ben
	for _, pt in ipairs({ { 2, 22 }, { 31, 18 } }) do
		local sp = Instance.new("Frame")
		sp.Size = UDim2.fromOffset(5, 5)
		sp.Position = UDim2.fromOffset(pt[1], pt[2])
		sp.Rotation = 45
		sp.BackgroundColor3 = Color3.fromRGB(255, 246, 152)
		sp.BorderSizePixel = 0
		sp.ZIndex = z + 3
		sp.Parent = wrap
		addStroke(sp, THEME.Outline, 1)
	end
end

local function makeNotifDot(parent, z)
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(12, 12)
	dot.Position = UDim2.new(1, -13, 0, 2)
	dot.BackgroundColor3 = Color3.fromRGB(216, 54, 58)
	dot.BorderSizePixel = 0
	dot.Visible = false
	dot.ZIndex = z or 12
	dot.Parent = parent
	addCorner(dot, 99)
	addStroke(dot, THEME.TextMain, 1.4)
	return dot
end

local function makeDraggable(handle, target, onMovedFlag)
	local dragging, dragStart, startPos
	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			if onMovedFlag then onMovedFlag(false) end
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if onMovedFlag and delta.Magnitude > 6 then onMovedFlag(true) end
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
end

local function getSegmentColor(skin, idx)
	if skin.Body3 then
		local m = idx % 3
		if m == 1 then return skin.Body1
		elseif m == 2 then return skin.Body2
		else return skin.Body3 end
	end
	return (idx % 2 == 0) and skin.Body1 or skin.Body2
end

function GFX.buildCartoonHead(parent, sizePx, skin)
	local head = Instance.new("Frame")
	head.Size = UDim2.fromOffset(sizePx, sizePx)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.BackgroundColor3 = skin.HeadColor
	head.BackgroundTransparency = skin.BodyAlpha or 0
	head.BorderSizePixel = 0
	head.ZIndex = 6
	head.Parent = parent
	addCorner(head, math.floor(sizePx * 0.48))
	addStroke(head, skin.GlowColor or THEME.Outline, math.max(1.8, sizePx * 0.075))

	local shine = Instance.new("Frame")
	shine.Size = UDim2.fromScale(0.4, 0.2)
	shine.Position = UDim2.fromScale(0.16, 0.12)
	shine.BackgroundColor3 = Color3.fromRGB(224, 228, 234)
	shine.BackgroundTransparency = 0.68
	shine.BorderSizePixel = 0
	shine.ZIndex = 7
	shine.Parent = head
	addCorner(shine, 99)

	local tongue = Instance.new("Frame")
	tongue.Size = UDim2.fromScale(0.36, 0.16)
	tongue.Position = UDim2.fromScale(0.92, 0.42)
	tongue.BackgroundColor3 = Color3.fromRGB(210, 52, 62)
	tongue.BorderSizePixel = 0
	tongue.ZIndex = 5
	tongue.Parent = head
	addCorner(tongue, 4)
	addStroke(tongue, THEME.Outline, 1.2)

	local st = skin.Style
	if st == "Panda" or st == "Kitty" then
		local earColor = (st == "Panda") and Color3.fromRGB(26, 28, 36) or Color3.fromRGB(220, 198, 210)
		for _, yE in ipairs({ -0.06, 0.72 }) do
			local ear = Instance.new("Frame")
			ear.Size = UDim2.fromScale(0.34, 0.34)
			ear.Position = UDim2.fromScale(0.06, yE)
			ear.BackgroundColor3 = earColor
			ear.BorderSizePixel = 0
			ear.ZIndex = 5
			ear.Parent = head
			addCorner(ear, (st == "Panda") and 99 or 6)
			addStroke(ear, THEME.Outline, 1.3)
		end
		if st == "Kitty" then
			local bow = Instance.new("Frame")
			bow.Size = UDim2.fromScale(0.28, 0.38)
			bow.Position = UDim2.fromScale(-0.08, 0.31)
			bow.BackgroundColor3 = Color3.fromRGB(218, 76, 146)
			bow.BorderSizePixel = 0
			bow.ZIndex = 10
			bow.Parent = head
			addCorner(bow, 99)
			addStroke(bow, THEME.Outline, 1.2)
		end
	elseif st == "Crown" then
		local cr = GFX.makeVectorCrown(head, math.max(12, math.floor(sizePx * 0.52)), UDim2.fromScale(0.05, 0.5), nil, nil, 11)
		cr.Rotation = -90
	elseif st == "Ice" then
		for _, yI in ipairs({ 0.08, 0.64 }) do
			local spike = Instance.new("Frame")
			spike.Size = UDim2.fromScale(0.28, 0.28)
			spike.Position = UDim2.fromScale(-0.1, yI)
			spike.Rotation = 45
			spike.BackgroundColor3 = Color3.fromRGB(168, 224, 240)
			spike.BorderSizePixel = 0
			spike.ZIndex = 10
			spike.Parent = head
			addCorner(spike, 3)
			addStroke(spike, THEME.Outline, 1.1)
		end
	elseif st == "Flame" then
		for _, yF in ipairs({ 0.1, 0.38, 0.66 }) do
			local fl = Instance.new("Frame")
			fl.Size = UDim2.fromScale(0.34, 0.24)
			fl.Position = UDim2.fromScale(-0.18, yF)
			fl.BackgroundColor3 = Color3.fromRGB(218, 116, 32)
			fl.BorderSizePixel = 0
			fl.ZIndex = 10
			fl.Parent = head
			addCorner(fl, 99)
		end
	elseif st == "Headphones" then
		for _, yH in ipairs({ -0.1, 0.78 }) do
			local cup = Instance.new("Frame")
			cup.Size = UDim2.fromScale(0.32, 0.32)
			cup.Position = UDim2.fromScale(0.18, yH)
			cup.BackgroundColor3 = Color3.fromRGB(34, 38, 52)
			cup.BorderSizePixel = 0
			cup.ZIndex = 10
			cup.Parent = head
			addCorner(cup, 99)
			addStroke(cup, Color3.fromRGB(86, 198, 218), 1.4)
		end
	elseif st == "Star" then
		local stDot = Instance.new("Frame")
		stDot.Size = UDim2.fromScale(0.3, 0.3)
		stDot.Position = UDim2.fromScale(0.1, 0.35)
		stDot.Rotation = 45
		stDot.BackgroundColor3 = Color3.fromRGB(142, 212, 232)
		stDot.BorderSizePixel = 0
		stDot.ZIndex = 10
		stDot.Parent = head
		addCorner(stDot, 3)
	elseif st == "Koi" then
		for _, yF in ipairs({ -0.14, 0.84 }) do
			local fin = Instance.new("Frame")
			fin.Size = UDim2.fromScale(0.36, 0.28)
			fin.Position = UDim2.fromScale(0.16, yF)
			fin.BackgroundColor3 = Color3.fromRGB(214, 112, 46)
			fin.BorderSizePixel = 0
			fin.ZIndex = 5
			fin.Parent = head
			addCorner(fin, 99)
			addStroke(fin, Color3.fromRGB(140, 56, 24), 1.1)
		end
	elseif st == "Devil" or st == "DarkHorn" or st == "Antlers" then
		local hColor = (st == "Devil") and Color3.fromRGB(178, 26, 36)
			or (st == "DarkHorn" and Color3.fromRGB(92, 32, 158) or Color3.fromRGB(158, 114, 66))
		for _, yH in ipairs({ -0.08, 0.78 }) do
			local horn = Instance.new("Frame")
			horn.Size = UDim2.fromScale(0.34, 0.26)
			horn.Position = UDim2.fromScale(-0.04, yH)
			horn.BackgroundColor3 = hColor
			horn.BorderSizePixel = 0
			horn.ZIndex = 5
			horn.Parent = head
			addCorner(horn, 6)
			addStroke(horn, THEME.Outline, 1.2)
		end
	elseif st == "Unicorn" then
		local uHorn = Instance.new("Frame")
		uHorn.Size = UDim2.fromScale(0.46, 0.2)
		uHorn.Position = UDim2.fromScale(-0.24, 0.4)
		uHorn.BackgroundColor3 = Color3.fromRGB(210, 210, 220)
		uHorn.BorderSizePixel = 0
		uHorn.ZIndex = 10
		uHorn.Parent = head
		addCorner(uHorn, 5)
		addStroke(uHorn, Color3.fromRGB(88, 32, 132), 1.1)
		addGradient(uHorn, Color3.fromRGB(82, 178, 214), Color3.fromRGB(208, 108, 166), 0)
	elseif st == "Pumpkin" then
		local stem = Instance.new("Frame")
		stem.Size = UDim2.fromScale(0.28, 0.22)
		stem.Position = UDim2.fromScale(-0.18, 0.39)
		stem.BackgroundColor3 = Color3.fromRGB(40, 148, 56)
		stem.BorderSizePixel = 0
		stem.ZIndex = 10
		stem.Parent = head
		addCorner(stem, 4)
		addStroke(stem, THEME.Outline, 1.1)
	elseif st == "SecretMagma" then
		local mark = Instance.new("Frame")
		mark.Size = UDim2.fromScale(0.32, 0.42)
		mark.Position = UDim2.fromScale(0.14, 0.29)
		mark.Rotation = 45
		mark.BackgroundColor3 = Color3.fromRGB(224, 48, 38)
		mark.BorderSizePixel = 0
		mark.ZIndex = 10
		mark.Parent = head
		addCorner(mark, 4)
	elseif st == "SecretCrystal" then
		for _, yC in ipairs({ -0.1, 0.36, 0.8 }) do
			local cry = Instance.new("Frame")
			cry.Size = UDim2.fromScale(0.3, 0.28)
			cry.Position = UDim2.fromScale(-0.1, yC)
			cry.Rotation = 45
			cry.BackgroundColor3 = Color3.fromRGB(192, 74, 236)
			cry.BorderSizePixel = 0
			cry.ZIndex = 10
			cry.Parent = head
			addCorner(cry, 3)
			addStroke(cry, THEME.Outline, 1.2)
		end
	elseif st == "SecretBat" then
		for _, yB in ipairs({ -0.22, 0.84 }) do
			local wing = Instance.new("Frame")
			wing.Size = UDim2.fromScale(0.44, 0.36)
			wing.Position = UDim2.fromScale(0.06, yB)
			wing.BackgroundColor3 = Color3.fromRGB(48, 34, 68)
			wing.BorderSizePixel = 0
			wing.ZIndex = 5
			wing.Parent = head
			addCorner(wing, 6)
			addStroke(wing, Color3.fromRGB(154, 68, 218), 1.3)
		end
	elseif st == "SecretWitch" then
		local brim = Instance.new("Frame")
		brim.Size = UDim2.fromScale(0.24, 0.96)
		brim.Position = UDim2.fromScale(-0.1, 0.02)
		brim.BackgroundColor3 = Color3.fromRGB(122, 42, 186)
		brim.BorderSizePixel = 0
		brim.ZIndex = 10
		brim.Parent = head
		addCorner(brim, 6)
		addStroke(brim, Color3.fromRGB(214, 174, 46), 1.3)
	elseif st == "SecretShades" then
		local glass = Instance.new("Frame")
		glass.Size = UDim2.fromScale(0.26, 0.82)
		glass.Position = UDim2.fromScale(0.54, 0.09)
		glass.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
		glass.BorderSizePixel = 0
		glass.ZIndex = 11
		glass.Parent = head
		addCorner(glass, 3)
		addStroke(glass, Color3.fromRGB(218, 222, 232), 1.2)
	elseif st == "Cyber" then
		local visor = Instance.new("Frame")
		visor.Size = UDim2.fromScale(0.24, 0.76)
		visor.Position = UDim2.fromScale(0.56, 0.12)
		visor.BackgroundColor3 = Color3.fromRGB(56, 194, 206)
		visor.BackgroundTransparency = 0.25
		visor.BorderSizePixel = 0
		visor.ZIndex = 10
		visor.Parent = head
		addCorner(visor, 4)
		addStroke(visor, Color3.fromRGB(196, 62, 146), 1.1)
	elseif st == "Samurai" then
		local crest = Instance.new("Frame")
		crest.Size = UDim2.fromScale(0.22, 0.86)
		crest.Position = UDim2.fromScale(-0.14, 0.07)
		crest.BackgroundColor3 = Color3.fromRGB(208, 174, 52)
		crest.BorderSizePixel = 0
		crest.ZIndex = 10
		crest.Parent = head
		addCorner(crest, 6)
		addStroke(crest, Color3.fromRGB(108, 72, 18), 1.2)
	elseif st == "Angel" or st == "Phoenix" then
		local isPhx = (st == "Phoenix")
		if not isPhx then
			local halo = Instance.new("Frame")
			halo.Size = UDim2.fromScale(0.22, 0.62)
			halo.Position = UDim2.fromScale(-0.22, 0.19)
			halo.BackgroundTransparency = 1
			halo.ZIndex = 11
			halo.Parent = head
			addCorner(halo, 99)
			addStroke(halo, Color3.fromRGB(208, 176, 48), 2)
		else
			local crest = Instance.new("Frame")
			crest.Size = UDim2.fromScale(0.4, 0.28)
			crest.Position = UDim2.fromScale(-0.22, 0.36)
			crest.BackgroundColor3 = Color3.fromRGB(214, 152, 36)
			crest.BorderSizePixel = 0
			crest.ZIndex = 10
			crest.Parent = head
			addCorner(crest, 99)
		end
		for _, yW in ipairs({ -0.22, 0.88 }) do
			local wing = Instance.new("Frame")
			wing.Size = UDim2.fromScale(0.42, 0.32)
			wing.Position = UDim2.fromScale(0.08, yW)
			wing.BackgroundColor3 = isPhx and Color3.fromRGB(214, 126, 36) or Color3.fromRGB(214, 216, 222)
			wing.BorderSizePixel = 0
			wing.ZIndex = 5
			wing.Parent = head
			addCorner(wing, 99)
			addStroke(wing, isPhx and Color3.fromRGB(186, 56, 28) or Color3.fromRGB(204, 174, 52), 1.3)
		end
	elseif st == "Cosmic" or st == "Void" then
		local orbit = Instance.new("Frame")
		orbit.Size = UDim2.fromScale(1.42, 0.42)
		orbit.Position = UDim2.fromScale(0.5, 0.5)
		orbit.AnchorPoint = Vector2.new(0.5, 0.5)
		orbit.Rotation = (st == "Void") and 28 or -28
		orbit.BackgroundTransparency = 1
		orbit.ZIndex = 11
		orbit.Parent = head
		addCorner(orbit, 99)
		addStroke(orbit, (st == "Void") and Color3.fromRGB(162, 82, 212) or Color3.fromRGB(208, 176, 50), 1.8)
	elseif st == "SolarDragon" then
		-- Sung rong vang + hao quang mat troi
		local halo = Instance.new("Frame")
		halo.Size = UDim2.fromScale(1.36, 1.36)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.BackgroundTransparency = 1
		halo.ZIndex = 5
		halo.Parent = head
		addCorner(halo, 99)
		local hs = addStroke(halo, Color3.fromRGB(255, 206, 54), 1.8)
		hs.Transparency = 0.25
		for _, yH in ipairs({ -0.14, 0.80 }) do
			local horn = Instance.new("Frame")
			horn.Size = UDim2.fromScale(0.46, 0.22)
			horn.Position = UDim2.fromScale(-0.18, yH)
			horn.Rotation = (yH < 0) and -24 or 24
			horn.BackgroundColor3 = Color3.fromRGB(255, 224, 78)
			horn.BorderSizePixel = 0
			horn.ZIndex = 10
			horn.Parent = head
			addCorner(horn, 99)
			addStroke(horn, Color3.fromRGB(188, 68, 18), 1.3)
		end
	elseif st == "PhoenixCrown" then
		-- Canh kep Bang (tren) & Hoa (duoi) + mao lua vang
		local wIce = Instance.new("Frame")
		wIce.Size = UDim2.fromScale(0.48, 0.34)
		wIce.Position = UDim2.fromScale(0.02, -0.26)
		wIce.Rotation = -14
		wIce.BackgroundColor3 = Color3.fromRGB(72, 222, 255)
		wIce.BorderSizePixel = 0
		wIce.ZIndex = 5
		wIce.Parent = head
		addCorner(wIce, 99)
		addStroke(wIce, Color3.fromRGB(22, 112, 198), 1.4)

		local wFire = Instance.new("Frame")
		wFire.Size = UDim2.fromScale(0.48, 0.34)
		wFire.Position = UDim2.fromScale(0.02, 0.90)
		wFire.Rotation = 14
		wFire.BackgroundColor3 = Color3.fromRGB(255, 96, 36)
		wFire.BorderSizePixel = 0
		wFire.ZIndex = 5
		wFire.Parent = head
		addCorner(wFire, 99)
		addStroke(wFire, Color3.fromRGB(186, 32, 24), 1.4)

		local crest = Instance.new("Frame")
		crest.Size = UDim2.fromScale(0.32, 0.32)
		crest.Position = UDim2.fromScale(-0.14, 0.34)
		crest.Rotation = 45
		crest.BackgroundColor3 = Color3.fromRGB(255, 214, 54)
		crest.BorderSizePixel = 0
		crest.ZIndex = 10
		crest.Parent = head
		addCorner(crest, 3)
		addStroke(crest, THEME.Outline, 1.2)
	elseif st == "GalaxyHalo" then
		-- Vong quy dao kep + 2 ngoi sao tinh tu
		for _, rot in ipairs({ -30, 30 }) do
			local orb = Instance.new("Frame")
			orb.Size = UDim2.fromScale(1.46, 0.38)
			orb.Position = UDim2.fromScale(0.5, 0.5)
			orb.AnchorPoint = Vector2.new(0.5, 0.5)
			orb.Rotation = rot
			orb.BackgroundTransparency = 1
			orb.ZIndex = 11
			orb.Parent = head
			addCorner(orb, 99)
			addStroke(orb, (rot < 0) and Color3.fromRGB(84, 224, 255) or Color3.fromRGB(255, 212, 72), 1.6)
		end
	elseif st == "TigerFangs" then
		-- Tai ho nhon + van ho den + 2 rang nanh trang
		for _, yE in ipairs({ -0.10, 0.76 }) do
			local ear = Instance.new("Frame")
			ear.Size = UDim2.fromScale(0.34, 0.34)
			ear.Position = UDim2.fromScale(0.06, yE)
			ear.Rotation = 45
			ear.BackgroundColor3 = Color3.fromRGB(238, 242, 250)
			ear.BorderSizePixel = 0
			ear.ZIndex = 5
			ear.Parent = head
			addCorner(ear, 4)
			addStroke(ear, THEME.Outline, 1.4)
		end
		for _, yS in ipairs({ 0.22, 0.46, 0.70 }) do
			local str = Instance.new("Frame")
			str.Size = UDim2.fromScale(0.28, 0.08)
			str.Position = UDim2.fromScale(0.10, yS)
			str.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
			str.BorderSizePixel = 0
			str.ZIndex = 7
			str.Parent = head
			addCorner(str, 99)
		end
	elseif st == "MechaVisor" then
		-- Kinh chieu holographic xanh cyan + 2 ang-ten co giap
		local visor = Instance.new("Frame")
		visor.Size = UDim2.fromScale(0.30, 0.76)
		visor.Position = UDim2.fromScale(0.56, 0.12)
		visor.BackgroundColor3 = Color3.fromRGB(48, 232, 255)
		visor.BackgroundTransparency = 0.22
		visor.BorderSizePixel = 0
		visor.ZIndex = 11
		visor.Parent = head
		addCorner(visor, 6)
		addStroke(visor, Color3.fromRGB(255, 212, 64), 1.4)
		for _, yA in ipairs({ -0.16, 0.92 }) do
			local fin = Instance.new("Frame")
			fin.Size = UDim2.fromScale(0.38, 0.16)
			fin.Position = UDim2.fromScale(-0.04, yA)
			fin.BackgroundColor3 = Color3.fromRGB(255, 204, 48)
			fin.BorderSizePixel = 0
			fin.ZIndex = 10
			fin.Parent = head
			addCorner(fin, 3)
			addStroke(fin, THEME.Outline, 1.2)
		end
	elseif st == "SupremeEmperor" then
		-- Vuong mien Hoang De + vong hao quang vang ruc ro
		local aura = Instance.new("Frame")
		aura.Size = UDim2.fromScale(1.40, 1.40)
		aura.Position = UDim2.fromScale(0.5, 0.5)
		aura.AnchorPoint = Vector2.new(0.5, 0.5)
		aura.BackgroundTransparency = 1
		aura.ZIndex = 5
		aura.Parent = head
		addCorner(aura, 99)
		local as = addStroke(aura, Color3.fromRGB(255, 216, 68), 2.0)
		as.Transparency = 0.2
		local cr = GFX.makeVectorCrown(head, math.max(14, math.floor(sizePx * 0.58)), UDim2.fromScale(0.02, 0.5), Color3.fromRGB(255, 220, 62), Color3.fromRGB(218, 146, 18), 11)
		cr.Rotation = -90
	elseif st == "AdminOverlord" then
		-- Vong hao quang kep Cyber-God (vong xanh neon + khung kim cuong hong-vang)
		local outerRing = Instance.new("Frame")
		outerRing.Size = UDim2.fromScale(1.48, 1.48)
		outerRing.Position = UDim2.fromScale(0.5, 0.5)
		outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
		outerRing.BackgroundTransparency = 1
		outerRing.ZIndex = 4
		outerRing.Parent = head
		addCorner(outerRing, 99)
		local os1 = addStroke(outerRing, Color3.fromRGB(0, 236, 255), 2.0)
		os1.Transparency = 0.15

		local diaRing = Instance.new("Frame")
		diaRing.Size = UDim2.fromScale(1.18, 1.18)
		diaRing.Position = UDim2.fromScale(0.5, 0.5)
		diaRing.AnchorPoint = Vector2.new(0.5, 0.5)
		diaRing.Rotation = 45
		diaRing.BackgroundTransparency = 1
		diaRing.ZIndex = 5
		diaRing.Parent = head
		addCorner(diaRing, 6)
		local ds1 = addStroke(diaRing, Color3.fromRGB(255, 52, 142), 1.7)
		ds1.Transparency = 0.22

		-- Doi canh nang luong Cyber 2 ben dau (xanh neon + vien vang)
		for _, yW in ipairs({ -0.32, 0.94 }) do
			local wing = Instance.new("Frame")
			wing.Size = UDim2.fromScale(0.54, 0.36)
			wing.Position = UDim2.fromScale(-0.06, yW)
			wing.Rotation = (yW < 0) and -22 or 22
			wing.BackgroundColor3 = Color3.fromRGB(0, 218, 255)
			wing.BorderSizePixel = 0
			wing.ZIndex = 5
			wing.Parent = head
			addCorner(wing, 99)
			addStroke(wing, Color3.fromRGB(255, 212, 64), 1.5)
		end

		-- Sung nang luong 3 tia + vien ngoc loi do-tim o dinh dau
		for _, cfgS in ipairs({ { -0.22, 0.12, -26 }, { -0.26, 0.42, 0 }, { -0.22, 0.72, 26 } }) do
			local spk = Instance.new("Frame")
			spk.Size = UDim2.fromScale(0.36, 0.16)
			spk.Position = UDim2.fromScale(cfgS[1], cfgS[2])
			spk.Rotation = cfgS[3]
			spk.BackgroundColor3 = Color3.fromRGB(255, 214, 62)
			spk.BorderSizePixel = 0
			spk.ZIndex = 10
			spk.Parent = head
			addCorner(spk, 99)
			addStroke(spk, THEME.Outline, 1.3)
		end

		local coreGem = Instance.new("Frame")
		coreGem.Size = UDim2.fromScale(0.28, 0.28)
		coreGem.Position = UDim2.fromScale(0.08, 0.36)
		coreGem.Rotation = 45
		coreGem.BackgroundColor3 = Color3.fromRGB(255, 42, 128)
		coreGem.BorderSizePixel = 0
		coreGem.ZIndex = 11
		coreGem.Parent = head
		addCorner(coreGem, 3)
		addStroke(coreGem, Color3.fromRGB(255, 232, 128), 1.3)
	elseif st == "AdminPrismKing" then
		-- Vong hao quang kep vang-xanh + sung rong trang vang + vien kim cuong 3 mau o dinh dau
		local aura1 = Instance.new("Frame")
		aura1.Size = UDim2.fromScale(1.44, 1.44)
		aura1.Position = UDim2.fromScale(0.5, 0.5)
		aura1.AnchorPoint = Vector2.new(0.5, 0.5)
		aura1.BackgroundTransparency = 1
		aura1.ZIndex = 4
		aura1.Parent = head
		addCorner(aura1, 99)
		local a1s = addStroke(aura1, Color3.fromRGB(255, 228, 86), 2.0)
		a1s.Transparency = 0.18

		local starBox = Instance.new("Frame")
		starBox.Size = UDim2.fromScale(1.22, 1.22)
		starBox.Position = UDim2.fromScale(0.5, 0.5)
		starBox.AnchorPoint = Vector2.new(0.5, 0.5)
		starBox.Rotation = 45
		starBox.BackgroundTransparency = 1
		starBox.ZIndex = 5
		starBox.Parent = head
		addCorner(starBox, 8)
		local sbs = addStroke(starBox, Color3.fromRGB(112, 238, 255), 1.6)
		sbs.Transparency = 0.25

		-- Cap sung Hoang De trang-vang cong ve sau
		for _, yH in ipairs({ -0.20, 0.84 }) do
			local horn = Instance.new("Frame")
			horn.Size = UDim2.fromScale(0.52, 0.24)
			horn.Position = UDim2.fromScale(-0.18, yH)
			horn.Rotation = (yH < 0) and -28 or 28
			horn.BackgroundColor3 = Color3.fromRGB(255, 248, 214)
			horn.BorderSizePixel = 0
			horn.ZIndex = 10
			horn.Parent = head
			addCorner(horn, 99)
			addStroke(horn, Color3.fromRGB(224, 152, 24), 1.5)
		end

		-- Bo 3 vien ngoc Hoang Gia (Xanh - Do - Vang) xep doc sau tran
		local gemCols = {
			{ 0.16, Color3.fromRGB(64, 228, 255) },
			{ 0.39, Color3.fromRGB(255, 56, 118) },
			{ 0.62, Color3.fromRGB(64, 228, 255) },
		}
		for _, g in ipairs(gemCols) do
			local gem = Instance.new("Frame")
			gem.Size = UDim2.fromScale(0.22, 0.22)
			gem.Position = UDim2.fromScale(-0.08, g[1])
			gem.Rotation = 45
			gem.BackgroundColor3 = g[2]
			gem.BorderSizePixel = 0
			gem.ZIndex = 11
			gem.Parent = head
			addCorner(gem, 3)
			addStroke(gem, THEME.Outline, 1.2)
		end
	elseif st == "MysticKitsune" then
		-- 2 tai Ho Ly cao nhon (trang ngoai + do son ben trong)
		for _, earCfg in ipairs({ { y = -0.22, rot = -22 }, { y = 0.78, rot = 22 } }) do
			local ear = Instance.new("Frame")
			ear.Size = UDim2.fromScale(0.46, 0.42)
			ear.Position = UDim2.fromScale(0.06, earCfg.y)
			ear.Rotation = earCfg.rot
			ear.BackgroundColor3 = Color3.fromRGB(246, 244, 252)
			ear.BorderSizePixel = 0
			ear.ZIndex = 7
			ear.Parent = head
			addCorner(ear, 5)
			addStroke(ear, THEME.Outline, 1.4)

			local inner = Instance.new("Frame")
			inner.Size = UDim2.fromScale(0.58, 0.54)
			inner.Position = UDim2.fromScale(0.24, 0.24)
			inner.BackgroundColor3 = Color3.fromRGB(232, 52, 68)
			inner.BorderSizePixel = 0
			inner.ZIndex = 8
			inner.Parent = ear
			addCorner(inner, 4)
		end
		-- Dau an than linh do-vang giua tran + 2 dom lua ho ly bay sau tai
		local seal = Instance.new("Frame")
		seal.Size = UDim2.fromScale(0.22, 0.22)
		seal.Position = UDim2.fromScale(0.18, 0.39)
		seal.Rotation = 45
		seal.BackgroundColor3 = Color3.fromRGB(236, 52, 68)
		seal.BorderSizePixel = 0
		seal.ZIndex = 9
		seal.Parent = head
		addCorner(seal, 3)
		addStroke(seal, Color3.fromRGB(252, 212, 72), 1.1)

		for _, wy in ipairs({ 0.04, 0.76 }) do
			local wisp = Instance.new("Frame")
			wisp.Size = UDim2.fromScale(0.22, 0.22)
			wisp.Position = UDim2.fromScale(-0.18, wy)
			wisp.BackgroundColor3 = Color3.fromRGB(255, 206, 68)
			wisp.BorderSizePixel = 0
			wisp.ZIndex = 10
			wisp.Parent = head
			addCorner(wisp, 99)
			addStroke(wisp, Color3.fromRGB(236, 68, 72), 1.1)
		end
	elseif st == "MysticLotus" then
		-- 2 la ngoc xanh om 2 ben dau
		for _, lf in ipairs({ { y = -0.14, rot = -28 }, { y = 0.78, rot = 28 } }) do
			local leaf = Instance.new("Frame")
			leaf.Size = UDim2.fromScale(0.42, 0.34)
			leaf.Position = UDim2.fromScale(0.08, lf.y)
			leaf.Rotation = lf.rot
			leaf.BackgroundColor3 = Color3.fromRGB(48, 216, 152)
			leaf.BorderSizePixel = 0
			leaf.ZIndex = 7
			leaf.Parent = head
			addCorner(leaf, 99)
			addStroke(leaf, THEME.Outline, 1.3)
		end
		-- 3 canh hoa sen hong-vang no ro phia sau tran
		for _, pt in ipairs({ { y = 0.08, rot = -26, col = Color3.fromRGB(244, 114, 182) }, { y = 0.30, rot = 0, col = Color3.fromRGB(255, 148, 206) }, { y = 0.52, rot = 26, col = Color3.fromRGB(244, 114, 182) } }) do
			local petal = Instance.new("Frame")
			petal.Size = UDim2.fromScale(0.36, 0.38)
			petal.Position = UDim2.fromScale(-0.14, pt.y)
			petal.Rotation = pt.rot
			petal.BackgroundColor3 = pt.col
			petal.BorderSizePixel = 0
			petal.ZIndex = 8
			petal.Parent = head
			addCorner(petal, 99)
			addStroke(petal, Color3.fromRGB(252, 216, 92), 1.2)
		end
		-- Ngoc sen vang giua tran
		local bindi = Instance.new("Frame")
		bindi.Size = UDim2.fromScale(0.20, 0.24)
		bindi.Position = UDim2.fromScale(0.22, 0.38)
		bindi.BackgroundColor3 = Color3.fromRGB(255, 224, 86)
		bindi.BorderSizePixel = 0
		bindi.ZIndex = 10
		bindi.Parent = head
		addCorner(bindi, 99)
		addStroke(bindi, Color3.fromRGB(236, 82, 162), 1.1)
	end

	for idxEye, yPos in ipairs({ 0.14, 0.54 }) do
		if st == "Panda" then
			local patch = Instance.new("Frame")
			patch.Size = UDim2.fromScale(0.44, 0.42)
			patch.Position = UDim2.fromScale(0.43, yPos - 0.04)
			patch.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
			patch.BorderSizePixel = 0
			patch.ZIndex = 7
			patch.Parent = head
			addCorner(patch, 99)
		end

		local eyeWhite = Instance.new("Frame")
		eyeWhite.Size = UDim2.fromScale(0.32, 0.32)
		eyeWhite.Position = UDim2.fromScale(0.49, yPos)
		eyeWhite.BackgroundColor3 = (st == "Skull" or st == "Pumpkin" or st == "Void" or st == "AdminOverlord") and Color3.fromRGB(16, 14, 26) or Color3.fromRGB(222, 224, 230)
		eyeWhite.BorderSizePixel = 0
		eyeWhite.ZIndex = 8
		eyeWhite.Parent = head
		addCorner(eyeWhite, 99)
		addStroke(eyeWhite, THEME.Outline, 1.1)

		local pupilColor = skin.EyeColor or Color3.fromRGB(22, 18, 28)
		if st == "Zombie" then
			pupilColor = (idxEye == 1) and Color3.fromRGB(204, 52, 54) or Color3.fromRGB(208, 178, 52)
		elseif st == "AdminOverlord" then
			pupilColor = (idxEye == 1) and Color3.fromRGB(0, 245, 255) or Color3.fromRGB(255, 58, 152)
		end

		local pupil = Instance.new("Frame")
		pupil.Size = UDim2.fromScale(0.6, 0.6)
		pupil.Position = UDim2.fromScale(0.28, 0.2)
		pupil.BackgroundColor3 = pupilColor
		pupil.BorderSizePixel = 0
		pupil.ZIndex = 9
		pupil.Parent = eyeWhite
		addCorner(pupil, 99)

		local glint = Instance.new("Frame")
		glint.Size = UDim2.fromScale(0.32, 0.32)
		glint.Position = UDim2.fromScale(0.16, 0.14)
		glint.BackgroundColor3 = Color3.fromRGB(224, 228, 234)
		glint.BorderSizePixel = 0
		glint.ZIndex = 10
		glint.Parent = pupil
		addCorner(glint, 99)
	end
	return head
end

-- ============================================================
-- CUA SO CHINH LON HON (720x460) + CHE DO FULL MAN HINH
-- ============================================================
local BASE_W, BASE_H = 900, 456

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647
pcall(function() screenGui.ScreenInsets = Enum.ScreenInsets.None end)
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatMenuBtn"
floatBtn.Size = UDim2.fromOffset(56, 60)
floatBtn.Position = UDim2.new(0, 16, 0.5, -30)
floatBtn.BackgroundTransparency = 1
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.BorderSizePixel = 0
floatBtn.ZIndex = 6
floatBtn.Visible = false
floatBtn.Parent = screenGui

local floatShadow = Instance.new("Frame")
floatShadow.Size = UDim2.fromOffset(56, 56)
floatShadow.Position = UDim2.fromOffset(0, 4)
floatShadow.BackgroundColor3 = THEME.Outline
floatShadow.BorderSizePixel = 0
floatShadow.ZIndex = 6
floatShadow.Parent = floatBtn
addCorner(floatShadow, 999)

local floatFace = Instance.new("Frame")
floatFace.Name = "Face"
floatFace.Size = UDim2.fromOffset(56, 56)
floatFace.Position = UDim2.fromOffset(0, 0)
floatFace.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
floatFace.BorderSizePixel = 0
floatFace.ZIndex = 7
floatFace.Parent = floatBtn
addCorner(floatFace, 999)
addStroke(floatFace, THEME.Outline, 2.8)
addGradient(floatFace, Color3.fromRGB(82, 224, 94), Color3.fromRGB(24, 148, 52), 90)

local floatInnerRim = Instance.new("Frame")
floatInnerRim.Size = UDim2.fromOffset(48, 48)
floatInnerRim.Position = UDim2.fromScale(0.5, 0.5)
floatInnerRim.AnchorPoint = Vector2.new(0.5, 0.5)
floatInnerRim.BackgroundTransparency = 1
floatInnerRim.BorderSizePixel = 0
floatInnerRim.ZIndex = 8
floatInnerRim.Parent = floatFace
addCorner(floatInnerRim, 999)
local floatRimStroke = addStroke(floatInnerRim, Color3.fromRGB(186, 252, 152), 1.6)
floatRimStroke.Transparency = 0.42

local floatGloss = Instance.new("Frame")
floatGloss.Size = UDim2.fromOffset(30, 12)
floatGloss.Position = UDim2.new(0.5, 0, 0, 5)
floatGloss.AnchorPoint = Vector2.new(0.5, 0)
floatGloss.BackgroundColor3 = Color3.fromRGB(245, 255, 240)
floatGloss.BackgroundTransparency = 0.72
floatGloss.BorderSizePixel = 0
floatGloss.ZIndex = 8
floatGloss.Parent = floatFace
addCorner(floatGloss, 999)

floatBtn.MouseButton1Down:Connect(function()
	floatFace.Position = UDim2.fromOffset(0, 3)
end)
local function releaseFloat()
	floatFace.Position = UDim2.fromOffset(0, 0)
end
floatBtn.MouseButton1Up:Connect(releaseFloat)
floatBtn.MouseLeave:Connect(releaseFloat)

function SEC.run1()
	local mini = GFX.buildCartoonHead(floatFace, 31, { HeadColor = Color3.fromRGB(76, 214, 72), Style = "Crown" })
	mini.Position = UDim2.fromScale(0.5, 0.52)
	mini.ZIndex = 10
	for _, d in ipairs(mini:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex += 5 end
	end
end
SEC.run1()
local floatDragged = false
makeDraggable(floatBtn, floatBtn, function(v) floatDragged = v end)

-- Nen tran vien toan man hinh khi bat che do FullScreen (che kin 100% man hinh dien thoai)
local fullBackdrop = Instance.new("Frame")
fullBackdrop.Size = UDim2.fromScale(1, 1)
fullBackdrop.Position = UDim2.fromScale(0, 0)
fullBackdrop.BackgroundColor3 = Color3.fromRGB(14, 16, 30)
fullBackdrop.BorderSizePixel = 0
fullBackdrop.Visible = false
fullBackdrop.ZIndex = 1
fullBackdrop.Parent = screenGui
addGradient(fullBackdrop, Color3.fromRGB(24, 26, 52), Color3.fromRGB(10, 12, 24), 90)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(BASE_W, BASE_H)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 16)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 34)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 2
mainFrame.Parent = screenGui
local mainCorner = addCorner(mainFrame, 18)
local mainStroke = addStroke(mainFrame, Color3.fromRGB(116, 72, 210), 2.8)
addGradient(mainFrame, Color3.fromRGB(26, 28, 54), Color3.fromRGB(13, 15, 28), 90)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

do
	local ambTop = Instance.new("Frame")
	ambTop.Size = UDim2.fromOffset(540, 180)
	ambTop.Position = UDim2.new(0.5, -270, 0, -40)
	ambTop.BackgroundColor3 = Color3.fromRGB(132, 74, 224)
	ambTop.BackgroundTransparency = 0.88
	ambTop.BorderSizePixel = 0
	ambTop.ZIndex = 1
	ambTop.Parent = mainFrame
	addCorner(ambTop, 90)

	local ambBot = Instance.new("Frame")
	ambBot.Size = UDim2.fromOffset(620, 170)
	ambBot.Position = UDim2.new(0.5, -310, 1, -110)
	ambBot.BackgroundColor3 = Color3.fromRGB(36, 152, 184)
	ambBot.BackgroundTransparency = 0.90
	ambBot.BorderSizePixel = 0
	ambBot.ZIndex = 1
	ambBot.Parent = mainFrame
	addCorner(ambBot, 85)
end

local function calcScale()
	local cam = workspace.CurrentCamera
	if not cam then return 1 end
	local vp = cam.ViewportSize
	local sx = vp.X / BASE_W
	local sy = vp.Y / BASE_H
	return math.clamp(math.min(sx, sy), 0.5, 2.2)
end

local function applyWindowScale()
	screenGui.DisplayOrder = 2147483647
	screenGui.IgnoreGuiInset = true
	fullBackdrop.Visible = mainFrame.Visible
	local s = calcScale()
	uiScale.Scale = s
	local cam = workspace.CurrentCamera
	if cam then
		local vp = cam.ViewportSize
		local effW = math.max(BASE_W, math.ceil(vp.X / s))
		local effH = math.max(BASE_H, math.ceil(vp.Y / s))
		mainFrame.Size = UDim2.fromOffset(effW, effH)
	else
		mainFrame.Size = UDim2.fromOffset(BASE_W, BASE_H)
	end
	mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	mainCorner.CornerRadius = UDim.new(0, 0)
	mainStroke.Thickness = 0
end
applyWindowScale()

-- THONG BAO NOI (TOAST BANNER) HIEN DE LEN TREN CUNG KHI NHAP CODE, QUAY SO, MO SKIN FREE
local toastToken = 0
local function showToast(msg, accentColor, duration)
	toastToken += 1
	local myToken = toastToken
	if not UI.toastFrame then
		local tf = Instance.new("Frame")
		tf.Size = UDim2.fromOffset(440, 44)
		tf.Position = UDim2.new(0.5, 0, 0, -56)
		tf.AnchorPoint = Vector2.new(0.5, 0)
		tf.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
		tf.BorderSizePixel = 0
		tf.ZIndex = 95
		tf.Visible = false
		tf.Parent = mainFrame
		addCorner(tf, 12)
		UI.toastStroke = addStroke(tf, THEME.TextGreen, 2.2)
		addGradient(tf, Color3.fromRGB(38, 42, 78), Color3.fromRGB(18, 20, 40), 90)
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -20, 1, -4)
		tl.Position = UDim2.fromOffset(10, 2)
		tl.BackgroundTransparency = 1
		tl.Text = ""
		tl.TextColor3 = THEME.TextMain
		tl.Font = THEME.FontHead
		tl.TextSize = 12
		tl.TextWrapped = true
		tl.ZIndex = 96
		tl.Parent = tf
		addTextOutline(tl, 1.4, THEME.Outline)
		UI.toastFrame = tf
		UI.toastLbl = tl
	end
	UI.toastLbl.Text = tostring(msg or "")
	UI.toastLbl.TextColor3 = accentColor or THEME.TextGreen
	UI.toastStroke.Color = accentColor or THEME.TextGreen
	UI.toastFrame.Visible = true
	UI.toastFrame.Position = UDim2.new(0.5, 0, 0, -48)
	TweenService:Create(UI.toastFrame, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 10)
	}):Play()
	task.delay(duration or 3.2, function()
		if toastToken == myToken and UI.toastFrame and UI.toastFrame.Parent then
			local tw = TweenService:Create(UI.toastFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, 0, 0, -56)
			})
			tw:Play()
			tw.Completed:Connect(function()
				if toastToken == myToken and UI.toastFrame and UI.toastFrame.Parent then
					UI.toastFrame.Visible = false
				end
			end)
		end
	end)
end

-- ============================================================
-- THANH DAU TRANG (HO SO BAM NHAN QUA CAP + XU + KIM CUONG + HONG NGOC + FULLSCREEN)
-- ============================================================
function SEC.run2()
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 54)
	topBar.BackgroundColor3 = Color3.fromRGB(28, 30, 56)
	topBar.BorderSizePixel = 0
	topBar.Parent = mainFrame
	addGradient(topBar, Color3.fromRGB(54, 40, 102), Color3.fromRGB(24, 24, 50), 90)

	local topDivider = Instance.new("Frame")
	topDivider.Size = UDim2.new(1, 0, 0, 2)
	topDivider.Position = UDim2.new(0, 0, 1, -2)
	topDivider.BackgroundColor3 = Color3.fromRGB(118, 74, 208)
	topDivider.BorderSizePixel = 0
	topDivider.Parent = topBar

	-- Nut Ho So & Cap Do: bam vao de mo bang Qua Tang Cap
	local profileBtn = Instance.new("TextButton")
	profileBtn.Size = UDim2.fromOffset(216, 40)
	profileBtn.Position = UDim2.fromOffset(10, 6)
	profileBtn.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	profileBtn.Text = ""
	profileBtn.AutoButtonColor = false
	profileBtn.BorderSizePixel = 0
	profileBtn.Parent = topBar
	addCorner(profileBtn, 20)
	addStroke(profileBtn, Color3.fromRGB(122, 82, 212), 1.8)
	UI.profileBtn = profileBtn
	UI.levelDot = makeNotifDot(profileBtn, 12)

	local avatarIconHolder = Instance.new("Frame")
	avatarIconHolder.Size = UDim2.fromOffset(30, 30)
	avatarIconHolder.Position = UDim2.fromOffset(6, 5)
	avatarIconHolder.BackgroundTransparency = 1
	avatarIconHolder.Parent = profileBtn
	UI.avatarIconHolder = avatarIconHolder

	local profileName = Instance.new("TextLabel")
	profileName.Size = UDim2.fromOffset(162, 16)
	profileName.Position = UDim2.fromOffset(44, 4)
	profileName.BackgroundTransparency = 1
	profileName.Text = player.DisplayName
	profileName.TextColor3 = THEME.TextMain
	profileName.Font = THEME.FontHead
	profileName.TextSize = 12
	profileName.TextXAlignment = Enum.TextXAlignment.Left
	profileName.TextTruncate = Enum.TextTruncate.AtEnd
	profileName.Parent = profileBtn

	local lvLabel = Instance.new("TextLabel")
	lvLabel.Size = UDim2.fromOffset(44, 13)
	lvLabel.Position = UDim2.fromOffset(44, 22)
	lvLabel.BackgroundTransparency = 1
	lvLabel.Text = "Lv. 1"
	lvLabel.TextColor3 = THEME.TextGold
	lvLabel.Font = THEME.FontHead
	lvLabel.TextSize = 11
	lvLabel.TextXAlignment = Enum.TextXAlignment.Left
	lvLabel.Parent = profileBtn
	UI.lvLabel = lvLabel

	local expBg = Instance.new("Frame")
	expBg.Size = UDim2.fromOffset(116, 9)
	expBg.Position = UDim2.fromOffset(90, 24)
	expBg.BackgroundColor3 = Color3.fromRGB(34, 38, 62)
	expBg.BorderSizePixel = 0
	expBg.Parent = profileBtn
	addCorner(expBg, 5)
	addStroke(expBg, THEME.Outline, 1.3)

	local expFill = Instance.new("Frame")
	expFill.Size = UDim2.fromScale(0.1, 1)
	expFill.BackgroundColor3 = Color3.fromRGB(64, 198, 102)
	expFill.BorderSizePixel = 0
	expFill.Parent = expBg
	addCorner(expFill, 5)
	UI.expFill = expFill

	-- The Xu
	local coinPill = Instance.new("Frame")
	coinPill.Size = UDim2.fromOffset(118, 36)
	coinPill.Position = UDim2.fromOffset(234, 8)
	coinPill.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	coinPill.BorderSizePixel = 0
	coinPill.Parent = topBar
	addCorner(coinPill, 18)
	addStroke(coinPill, Color3.fromRGB(184, 142, 40), 1.8)
	GFX.makeCartoonCoin(coinPill, 22, UDim2.new(0, 6, 0.5, 0), Vector2.new(0, 0.5), 4)

	local coinsLbl = Instance.new("TextLabel")
	coinsLbl.Size = UDim2.new(1, -34, 1, 0)
	coinsLbl.Position = UDim2.fromOffset(32, 0)
	coinsLbl.BackgroundTransparency = 1
	coinsLbl.Text = formatNum(state.Coins)
	coinsLbl.TextColor3 = THEME.TextGold
	coinsLbl.Font = THEME.FontHead
	coinsLbl.TextSize = 13
	coinsLbl.TextXAlignment = Enum.TextXAlignment.Left
	coinsLbl.Parent = coinPill
	addTextOutline(coinsLbl, 1.3, THEME.Outline)
	UI.coinsLbl = coinsLbl

	-- The Kim Cuong
	local gemPill = Instance.new("Frame")
	gemPill.Size = UDim2.fromOffset(108, 36)
	gemPill.Position = UDim2.fromOffset(358, 8)
	gemPill.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	gemPill.BorderSizePixel = 0
	gemPill.Parent = topBar
	addCorner(gemPill, 18)
	addStroke(gemPill, Color3.fromRGB(68, 158, 202), 1.8)
	GFX.makeCartoonGem(gemPill, 22, UDim2.new(0, 6, 0.5, 0), Vector2.new(0, 0.5), 4)

	local gemsLbl = Instance.new("TextLabel")
	gemsLbl.Size = UDim2.new(1, -34, 1, 0)
	gemsLbl.Position = UDim2.fromOffset(32, 0)
	gemsLbl.BackgroundTransparency = 1
	gemsLbl.Text = formatNum(state.Gems)
	gemsLbl.TextColor3 = THEME.TextGem
	gemsLbl.Font = THEME.FontHead
	gemsLbl.TextSize = 13
	gemsLbl.TextXAlignment = Enum.TextXAlignment.Left
	gemsLbl.Parent = gemPill
	addTextOutline(gemsLbl, 1.3, THEME.Outline)
	UI.gemsLbl = gemsLbl

	-- The Hong Ngoc (Ngoc tim hiem)
	local rubyPill = Instance.new("Frame")
	rubyPill.Size = UDim2.fromOffset(106, 36)
	rubyPill.Position = UDim2.fromOffset(472, 8)
	rubyPill.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
	rubyPill.BorderSizePixel = 0
	rubyPill.Parent = topBar
	addCorner(rubyPill, 18)
	addStroke(rubyPill, Color3.fromRGB(178, 76, 216), 1.8)
	GFX.makeCartoonRuby(rubyPill, 22, UDim2.new(0, 6, 0.5, 0), Vector2.new(0, 0.5), 4)

	local rubiesLbl = Instance.new("TextLabel")
	rubiesLbl.Size = UDim2.new(1, -34, 1, 0)
	rubiesLbl.Position = UDim2.fromOffset(32, 0)
	rubiesLbl.BackgroundTransparency = 1
	rubiesLbl.Text = formatNum(state.Rubies)
	rubiesLbl.TextColor3 = THEME.TextRuby
	rubiesLbl.Font = THEME.FontHead
	rubiesLbl.TextSize = 13
	rubiesLbl.TextXAlignment = Enum.TextXAlignment.Left
	rubiesLbl.Parent = rubyPill
	addTextOutline(rubiesLbl, 1.3, THEME.Outline)
	UI.rubiesLbl = rubiesLbl

	-- Nut Thu nho & Dong (co dinh toan man hinh, da xoa nut phong to/thu nho)
	UI.minBtn = makeArcadeBtn(topBar, "-", UDim2.fromOffset(36, 34), UDim2.new(1, -83, 0, 9), Color3.fromRGB(86, 98, 134), Color3.fromRGB(52, 60, 86), 10, { TextSize = 18, Depth = 3 })
	UI.closeBtn = makeArcadeBtn(topBar, "X", UDim2.fromOffset(36, 34), UDim2.new(1, -42, 0, 9), Color3.fromRGB(214, 62, 68), Color3.fromRGB(154, 28, 36), 10, { TextSize = 14, Depth = 3 })
end
SEC.run2()

-- ============================================================
-- VUNG NOI DUNG CHINH (700x390)
-- ============================================================
local container = Instance.new("Frame")
container.Size = UDim2.fromOffset(880, 396)
container.Position = UDim2.new(0.5, 0, 0.5, 27)
container.AnchorPoint = Vector2.new(0.5, 0.5)
container.BackgroundTransparency = 1
container.Parent = mainFrame

local lobbyPage = Instance.new("Frame")
lobbyPage.Size = UDim2.fromOffset(840, 390)
lobbyPage.Position = UDim2.new(0.5, 0, 0, 3)
lobbyPage.AnchorPoint = Vector2.new(0.5, 0)
lobbyPage.BackgroundTransparency = 1
lobbyPage.Parent = container

local gamePage = Instance.new("Frame")
gamePage.Size = UDim2.fromScale(1, 1)
gamePage.BackgroundTransparency = 1
gamePage.Visible = false
gamePage.Parent = container

-- ============================================================
-- 1. SANH CHO (6 NUT DUOI CO THEM VONG QUAY)
-- ============================================================
function SEC.run3()
	local showcaseCard = Instance.new("Frame")
	showcaseCard.Size = UDim2.fromOffset(516, 304)
	showcaseCard.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
	showcaseCard.BorderSizePixel = 0
	showcaseCard.Parent = lobbyPage
	addCorner(showcaseCard, 16)
	addStroke(showcaseCard, Color3.fromRGB(128, 88, 224), 2.4)
	addGradient(showcaseCard, Color3.fromRGB(34, 38, 74), Color3.fromRGB(14, 17, 34), 90)
	local scRim = Instance.new("Frame")
	scRim.Size = UDim2.new(1, -6, 1, -6); scRim.Position = UDim2.fromOffset(3, 3)
	scRim.BackgroundTransparency = 1; scRim.ZIndex = 2; scRim.Parent = showcaseCard
	addCorner(scRim, 13); addStroke(scRim, Color3.fromRGB(186, 152, 246), 1.0)
	scRim:FindFirstChildOfClass("UIStroke").Transparency = 0.72

	local titleBanner = Instance.new("Frame")
	titleBanner.Size = UDim2.fromOffset(240, 32)
	titleBanner.Position = UDim2.new(0.5, -120, 0, 10)
	titleBanner.BackgroundColor3 = Color3.fromRGB(22, 26, 50)
	titleBanner.BorderSizePixel = 0
	titleBanner.Parent = showcaseCard
	addCorner(titleBanner, 16)
	addStroke(titleBanner, Color3.fromRGB(122, 86, 206), 1.6)
	addGradient(titleBanner, Color3.fromRGB(44, 38, 86), Color3.fromRGB(22, 24, 48), 90)

	local showcaseTitle = Instance.new("TextLabel")
	showcaseTitle.Size = UDim2.fromScale(1, 1)
	showcaseTitle.BackgroundTransparency = 1
	showcaseTitle.Text = "RẮN SĂN MỒI"
	showcaseTitle.TextColor3 = THEME.TextGold
	showcaseTitle.Font = THEME.FontHead
	showcaseTitle.TextSize = 18
	showcaseTitle.Parent = titleBanner
	addTextOutline(showcaseTitle, 2, THEME.Outline)

	local previewStage = Instance.new("Frame")
	previewStage.Size = UDim2.fromOffset(488, 86)
	previewStage.Position = UDim2.fromOffset(14, 46)
	previewStage.BackgroundColor3 = Color3.fromRGB(13, 17, 34)
	previewStage.BorderSizePixel = 0
	previewStage.ClipsDescendants = true
	previewStage.Parent = showcaseCard
	addCorner(previewStage, 12)
	addStroke(previewStage, Color3.fromRGB(72, 84, 138), 1.8)
	UI.previewStage = previewStage

	-- 2 nut mui ten xanh la 3D doi skin o duoi (trai) va dau (phai) con ran
	UI.skinPrevBtn = makeArcadeBtn(
		showcaseCard, "◄",
		UDim2.fromOffset(38, 42), UDim2.fromOffset(22, 68),
		Color3.fromRGB(64, 224, 58), Color3.fromRGB(22, 152, 36), 12,
		{ TextSize = 18, ZIndex = 14, Depth = 4, Stroke = 2.4, TextStroke = 2.2 }
	)
	UI.skinNextBtn = makeArcadeBtn(
		showcaseCard, "►",
		UDim2.fromOffset(38, 42), UDim2.fromOffset(456, 68),
		Color3.fromRGB(64, 224, 58), Color3.fromRGB(22, 152, 36), 12,
		{ TextSize = 18, ZIndex = 14, Depth = 4, Stroke = 2.4, TextStroke = 2.2 }
	)

	local skinPill = Instance.new("Frame")
	skinPill.Size = UDim2.fromOffset(488, 24)
	skinPill.Position = UDim2.fromOffset(14, 136)
	skinPill.BackgroundColor3 = Color3.fromRGB(16, 20, 38)
	skinPill.BorderSizePixel = 0
	skinPill.Parent = showcaseCard
	addCorner(skinPill, 8)
	addStroke(skinPill, Color3.fromRGB(64, 72, 114), 1.4)

	local equippedSkinLbl = Instance.new("TextLabel")
	equippedSkinLbl.Size = UDim2.new(1, -12, 1, 0)
	equippedSkinLbl.Position = UDim2.fromOffset(6, 0)
	equippedSkinLbl.BackgroundTransparency = 1
	equippedSkinLbl.Text = "Rắn Xanh Lá  •  Thường"
	equippedSkinLbl.TextColor3 = THEME.TextGem
	equippedSkinLbl.Font = THEME.FontHead
	equippedSkinLbl.TextSize = 11
	equippedSkinLbl.Parent = skinPill
	addTextOutline(equippedSkinLbl, 1.2, THEME.Outline)
	UI.equippedSkinLbl = equippedSkinLbl

	-- CHON 4 CHE DO CHOI (CO DIEN, XUYEN TUONG, ME CUNG, SIEU TOC)
	local modeBar = Instance.new("Frame")
	modeBar.Size = UDim2.fromOffset(488, 30)
	modeBar.Position = UDim2.fromOffset(14, 165)
	modeBar.BackgroundTransparency = 1
	modeBar.Parent = showcaseCard
	local modeLayout = Instance.new("UIListLayout")
	modeLayout.FillDirection = Enum.FillDirection.Horizontal
	modeLayout.Padding = UDim.new(0, 6)
	modeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	modeLayout.Parent = modeBar

	UI.modeBtns = {}
	local function refreshModeBtns()
		for _, item in ipairs(UI.modeBtns) do
			local active = (state.GameMode == item.Id)
			item.Face.BackgroundColor3 = active and Color3.fromRGB(134, 62, 212) or Color3.fromRGB(28, 34, 60)
			item.Stroke.Color = active and THEME.TextGold or Color3.fromRGB(72, 82, 128)
			item.Lbl.TextColor3 = active and THEME.TextGold or THEME.TextMuted
		end
	end
	UI.refreshModeBtns = refreshModeBtns

	for _, md in ipairs(GAME_MODES) do
		local mBtn = Instance.new("TextButton")
		mBtn.Size = UDim2.fromOffset(117, 28)
		mBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 60)
		mBtn.Text = ""
		mBtn.AutoButtonColor = false
		mBtn.BorderSizePixel = 0
		mBtn.Parent = modeBar
		addCorner(mBtn, 9)
		local mStroke = addStroke(mBtn, Color3.fromRGB(72, 82, 128), 1.6)
		local mLbl = Instance.new("TextLabel")
		mLbl.Size = UDim2.fromScale(1, 1)
		mLbl.BackgroundTransparency = 1
		mLbl.Text = md.Name
		mLbl.TextColor3 = THEME.TextMuted
		mLbl.Font = THEME.FontHead
		mLbl.TextSize = 11
		mLbl.Parent = mBtn
		addTextOutline(mLbl, 1.2, THEME.Outline)
		table.insert(UI.modeBtns, { Id = md.Id, Face = mBtn, Stroke = mStroke, Lbl = mLbl })
		mBtn.MouseButton1Click:Connect(function()
			state.GameMode = md.Id
			refreshModeBtns()
			saveData()
		end)
	end
	refreshModeBtns()

	local playBtn, _, playFace = makeArcadeBtn(
		showcaseCard, "▶  Chơi Ngay",
		UDim2.fromOffset(324, 58),
		UDim2.fromOffset(96, 202),
		Color3.fromRGB(76, 210, 62), Color3.fromRGB(28, 148, 44), 20,
		{
			TextSize = 21,
			TextStroke = 2.4,
			Stroke = 2.8,
			Depth = 5,
			LabelPos = UDim2.fromOffset(24, 0),
			LabelSize = UDim2.new(1, -28, 1, 0),
		}
	)
	UI.playBtn = playBtn

	local badgeHolder = Instance.new("Frame")
	badgeHolder.Size = UDim2.fromOffset(40, 40)
	badgeHolder.Position = UDim2.fromOffset(16, 10)
	badgeHolder.BackgroundTransparency = 1
	badgeHolder.ZIndex = 9
	badgeHolder.Parent = playFace
	local mascot = GFX.buildCartoonHead(badgeHolder, 34, { HeadColor = Color3.fromRGB(68, 206, 62), Style = "Crown" })
	mascot.Position = UDim2.fromScale(0.5, 0.5)
	mascot.ZIndex = 9
	for _, d in ipairs(mascot:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex += 5 end
	end

	-- Nut Mua / Mo Khoa thay cho nut Choi Ngay khi dang xem skin chua so huu
	local lobbyBuyBtn, lobbyBuyLbl, lobbyBuyFace = makeArcadeBtn(
		showcaseCard, "MUA",
		UDim2.fromOffset(324, 58),
		UDim2.fromOffset(96, 202),
		Color3.fromRGB(214, 168, 36), Color3.fromRGB(168, 98, 18), 20,
		{
			TextSize = 18,
			TextStroke = 2.2,
			Stroke = 2.8,
			Depth = 5,
			LabelPos = UDim2.fromOffset(24, 0),
			LabelSize = UDim2.new(1, -28, 1, 0),
		}
	)
	lobbyBuyBtn.Visible = false
	UI.lobbyBuyBtn = lobbyBuyBtn
	UI.lobbyBuyLbl = lobbyBuyLbl
	UI.lobbyBuyFace = lobbyBuyFace
	UI.lobbyBuyGrad = lobbyBuyFace:FindFirstChildOfClass("UIGradient")

	local buyIconHolder = Instance.new("Frame")
	buyIconHolder.Size = UDim2.fromOffset(32, 32)
	buyIconHolder.Position = UDim2.fromOffset(36, 11)
	buyIconHolder.BackgroundTransparency = 1
	buyIconHolder.ZIndex = 9
	buyIconHolder.Parent = lobbyBuyFace
	UI.lobbyBuyIconHolder = buyIconHolder

	local bestBar = Instance.new("Frame")
	bestBar.Size = UDim2.fromOffset(324, 26)
	bestBar.Position = UDim2.fromOffset(96, 266)
	bestBar.BackgroundColor3 = Color3.fromRGB(16, 20, 38)
	bestBar.BorderSizePixel = 0
	bestBar.Parent = showcaseCard
	addCorner(bestBar, 13)
	addStroke(bestBar, Color3.fromRGB(78, 66, 134), 1.4)

	local bestScoreTip = Instance.new("TextLabel")
	bestScoreTip.Size = UDim2.fromScale(1, 1)
	bestScoreTip.BackgroundTransparency = 1
	bestScoreTip.Text = "Kỷ lục của bạn: 0 điểm"
	bestScoreTip.TextColor3 = THEME.TextGold
	bestScoreTip.Font = THEME.FontBody
	bestScoreTip.TextSize = 12
	bestScoreTip.Parent = bestBar
	UI.bestScoreTip = bestScoreTip

	-- BANG XEP HANG TIM BEN PHAI
	local lbOuter = Instance.new("Frame")
	lbOuter.Size = UDim2.fromOffset(314, 304)
	lbOuter.Position = UDim2.fromOffset(526, 0)
	lbOuter.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lbOuter.BorderSizePixel = 0
	lbOuter.Parent = lobbyPage
	addCorner(lbOuter, 16)
	addStroke(lbOuter, THEME.Outline, 2.8)
	addGradient(lbOuter, Color3.fromRGB(152, 66, 224), Color3.fromRGB(98, 32, 182), 90)

	local lbHeader = Instance.new("Frame")
	lbHeader.Size = UDim2.new(1, -8, 0, 40)
	lbHeader.Position = UDim2.fromOffset(4, 4)
	lbHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lbHeader.BorderSizePixel = 0
	lbHeader.Parent = lbOuter
	addCorner(lbHeader, 12)
	addStroke(lbHeader, THEME.Outline, 2)
	addGradient(lbHeader, Color3.fromRGB(168, 84, 234), Color3.fromRGB(112, 42, 198), 90)

	GFX.makeVectorCrown(lbHeader, 24, UDim2.fromOffset(22, 20), nil, nil, 6)

	local lbTitle = Instance.new("TextLabel")
	lbTitle.Size = UDim2.new(1, -44, 1, 0)
	lbTitle.Position = UDim2.fromOffset(40, 0)
	lbTitle.BackgroundTransparency = 1
	lbTitle.Text = "Bảng Xếp Hạng"
	lbTitle.TextColor3 = THEME.TextGold
	lbTitle.Font = THEME.FontHead
	lbTitle.TextSize = 16
	lbTitle.TextXAlignment = Enum.TextXAlignment.Left
	lbTitle.Parent = lbHeader
	addTextOutline(lbTitle, 2.2, THEME.Outline)

	local lbInner = Instance.new("Frame")
	lbInner.Size = UDim2.new(1, -12, 1, -90)
	lbInner.Position = UDim2.fromOffset(6, 48)
	lbInner.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
	lbInner.BorderSizePixel = 0
	lbInner.Parent = lbOuter
	addCorner(lbInner, 10)
	addStroke(lbInner, THEME.Outline, 2)

	local lbList = Instance.new("Frame")
	lbList.Size = UDim2.new(1, -10, 1, -8)
	lbList.Position = UDim2.fromOffset(5, 4)
	lbList.BackgroundTransparency = 1
	lbList.Parent = lbInner
	UI.lbList = lbList

	local lbLayout = Instance.new("UIListLayout")
	lbLayout.Padding = UDim.new(0, 4)
	lbLayout.Parent = lbList

	UI.lbMoreBtn = makeArcadeBtn(
		lbOuter, "Xem Thêm >>",
		UDim2.new(1, -16, 0, 32),
		UDim2.new(0, 8, 1, -36),
		Color3.fromRGB(142, 68, 218), Color3.fromRGB(92, 34, 168), 10,
		{ TextSize = 13, TextStroke = 1.8, Depth = 3, Stroke = 2 }
	)

	-- THANH 6 NUT DUOI CARTOON 2 TANG (SHOP, VONG QUAY, QUA TANG, NHIEM VU, CAI DAT, THOAT)
	local bottomBar = Instance.new("Frame")
	bottomBar.Size = UDim2.fromOffset(840, 76)
	bottomBar.Position = UDim2.fromOffset(0, 312)
	bottomBar.BackgroundTransparency = 1
	bottomBar.Parent = lobbyPage

	local bLayout = Instance.new("UIListLayout")
	bLayout.FillDirection = Enum.FillDirection.Horizontal
	bLayout.Padding = UDim.new(0, 7)
	bLayout.Parent = bottomBar

	local shopBtn, _, shopIcon = makeCartoonNavBtn(bottomBar, "Shop", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(255, 118, 44), CardBot = Color3.fromRGB(218, 34, 24),
		RibTop = Color3.fromRGB(246, 62, 42), RibBot = Color3.fromRGB(174, 20, 16),
		RimColor = Color3.fromRGB(255, 198, 126), TextSize = 12,
	})
	GFX.buildShopIcon(shopIcon, 8)
	UI.shopBtn = shopBtn

	local upgBtn, _, upgIcon = makeCartoonNavBtn(bottomBar, "Nâng Cấp", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(48, 224, 158), CardBot = Color3.fromRGB(16, 146, 112),
		RibTop = Color3.fromRGB(32, 186, 134), RibBot = Color3.fromRGB(12, 114, 86),
		RimColor = Color3.fromRGB(168, 255, 224), TextSize = 11,
	})
	GFX.buildUpgradeIcon(upgIcon, 8)
	UI.upgradeBtn = upgBtn

	local wheelBtn, _, wheelIcon = makeCartoonNavBtn(bottomBar, "Vòng Quay", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(46, 202, 255), CardBot = Color3.fromRGB(18, 106, 232),
		RibTop = Color3.fromRGB(28, 138, 246), RibBot = Color3.fromRGB(12, 68, 178),
		RimColor = Color3.fromRGB(154, 236, 255), TextSize = 11,
	})
	GFX.buildWheelIcon(wheelIcon, 8)
	UI.wheelBtn = wheelBtn
	UI.wheelDot = makeNotifDot(wheelBtn, 14)

	local giftBtn, _, giftIcon = makeCartoonNavBtn(bottomBar, "Quà Tặng", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(224, 68, 255), CardBot = Color3.fromRGB(134, 22, 212),
		RibTop = Color3.fromRGB(196, 48, 242), RibBot = Color3.fromRGB(122, 18, 188),
		RimColor = Color3.fromRGB(246, 172, 255), TextSize = 11,
	})
	GFX.buildGiftIcon(giftIcon, 8)
	UI.giftBtn = giftBtn
	UI.giftDot = makeNotifDot(giftBtn, 14)

	local questBtn, _, questIcon = makeCartoonNavBtn(bottomBar, "Nhiệm Vụ", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(255, 214, 42), CardBot = Color3.fromRGB(236, 126, 14),
		RibTop = Color3.fromRGB(248, 168, 22), RibBot = Color3.fromRGB(208, 92, 8),
		RimColor = Color3.fromRGB(255, 244, 156), TextSize = 11,
	})
	GFX.buildQuestIcon(questIcon, 8)
	UI.questBtn = questBtn
	UI.questDot = makeNotifDot(questBtn, 14)

	local settingsBtn, _, setIcon = makeCartoonNavBtn(bottomBar, "Cài Đặt", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(136, 236, 32), CardBot = Color3.fromRGB(42, 174, 24),
		RibTop = Color3.fromRGB(88, 206, 28), RibBot = Color3.fromRGB(34, 142, 18),
		RimColor = Color3.fromRGB(208, 255, 138), TextSize = 12,
	})
	GFX.buildGearIcon(setIcon, 8)
	UI.settingsBtn = settingsBtn

	local exitBtn, _, exitIcon = makeCartoonNavBtn(bottomBar, "Thoát", UDim2.fromOffset(114, 74), {
		CardTop = Color3.fromRGB(44, 230, 255), CardBot = Color3.fromRGB(14, 146, 198),
		RibTop = Color3.fromRGB(24, 188, 226), RibBot = Color3.fromRGB(10, 118, 162),
		RimColor = Color3.fromRGB(172, 248, 255), TextSize = 13,
	})
	GFX.buildExitDoorIcon(exitIcon, 8)
	UI.exitBtn = exitBtn
end
SEC.run3()

local previewSegs = {}
local previewHead = nil
local previewApple = nil

local function getSortedLeaderboard()
	local entries = {}
	for _, b in ipairs(BOT_SCORES) do
		table.insert(entries, { Name = b.Name, Score = b.Score, IsYou = false })
	end
	table.insert(entries, { Name = player.DisplayName, Score = state.HighScore, IsYou = true })
	table.sort(entries, function(a, b) return a.Score > b.Score end)
	return entries
end

local function makeLeaderboardRow(parent, rank, entry, rowHeight)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, rowHeight)
	row.BackgroundColor3 = entry.IsYou and Color3.fromRGB(86, 62, 22) or Color3.fromRGB(24, 30, 54)
	row.BackgroundTransparency = entry.IsYou and 0.15 or 0.45
	row.BorderSizePixel = 0
	row.Parent = parent
	addCorner(row, 7)

	if rank == 1 then
		GFX.makeVectorCrown(row, 16, UDim2.new(0, 13, 0.5, 0), Color3.fromRGB(232, 196, 52), Color3.fromRGB(186, 128, 18), 4)
	elseif rank == 2 then
		GFX.makeVectorCrown(row, 16, UDim2.new(0, 13, 0.5, 0), Color3.fromRGB(208, 216, 228), Color3.fromRGB(134, 146, 168), 4)
	elseif rank == 3 then
		GFX.makeVectorCrown(row, 16, UDim2.new(0, 13, 0.5, 0), Color3.fromRGB(214, 136, 64), Color3.fromRGB(152, 78, 32), 4)
	end

	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(18, 18)
	badge.Position = UDim2.new(0, 26, 0.5, -9)
	badge.BorderSizePixel = 0
	badge.Parent = row
	addCorner(badge, 99)

	if rank == 1 then
		badge.BackgroundColor3 = Color3.fromRGB(162, 114, 22)
		addStroke(badge, Color3.fromRGB(218, 182, 54), 1.4)
	elseif rank == 2 then
		badge.BackgroundColor3 = Color3.fromRGB(118, 56, 198)
		addStroke(badge, Color3.fromRGB(182, 146, 222), 1.4)
	elseif rank == 3 then
		badge.BackgroundColor3 = Color3.fromRGB(186, 44, 48)
		addStroke(badge, Color3.fromRGB(218, 134, 92), 1.4)
	else
		badge.BackgroundTransparency = 1
	end

	local rLbl = Instance.new("TextLabel")
	rLbl.Size = UDim2.fromScale(1, 1)
	rLbl.BackgroundTransparency = 1
	rLbl.Text = tostring(rank)
	rLbl.TextColor3 = (rank == 1) and THEME.TextGold or THEME.TextMain
	rLbl.Font = THEME.FontHead
	rLbl.TextSize = 11
	rLbl.Parent = badge

	local nLbl = Instance.new("TextLabel")
	nLbl.Size = UDim2.new(1, -108, 1, 0)
	nLbl.Position = UDim2.fromOffset(50, 0)
	nLbl.BackgroundTransparency = 1
	nLbl.Text = entry.Name
	nLbl.TextColor3 = entry.IsYou and THEME.TextGold or THEME.TextMain
	nLbl.Font = entry.IsYou and THEME.FontHead or THEME.FontBody
	nLbl.TextSize = 12
	nLbl.TextXAlignment = Enum.TextXAlignment.Left
	nLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nLbl.Parent = row

	local sLbl = Instance.new("TextLabel")
	sLbl.Size = UDim2.fromOffset(52, rowHeight)
	sLbl.Position = UDim2.new(1, -56, 0, 0)
	sLbl.BackgroundTransparency = 1
	sLbl.Text = formatNum(entry.Score)
	sLbl.TextColor3 = (rank == 1 or entry.IsYou) and THEME.TextGold or THEME.TextMain
	sLbl.Font = THEME.FontHead
	sLbl.TextSize = 12
	sLbl.TextXAlignment = Enum.TextXAlignment.Right
	sLbl.Parent = row
	return row
end

local function refreshLeaderboard()
	for _, ch in ipairs(UI.lbList:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	local entries = getSortedLeaderboard()
	local youRank, youEntry = nil, nil
	for i, e in ipairs(entries) do
		if e.IsYou then youRank, youEntry = i, e break end
	end
	local showCount = (youRank and youRank > 5) and 4 or math.min(5, #entries)
	for i = 1, showCount do
		makeLeaderboardRow(UI.lbList, i, entries[i], 36)
	end
	if youRank and youRank > 5 and youEntry then
		makeLeaderboardRow(UI.lbList, youRank, youEntry, 36)
	end
end

local previewSkinId = nil

local function updateLobbyActionButton(skin)
	local owned = (state.OwnedSkins[skin.Id] == true)
	if owned then
		UI.playBtn.Visible = true
		UI.lobbyBuyBtn.Visible = false
		return
	end
	UI.playBtn.Visible = false
	UI.lobbyBuyBtn.Visible = true
	for _, ch in ipairs(UI.lobbyBuyIconHolder:GetChildren()) do ch:Destroy() end

	local c1, c2
	if skin.FreeOnly then
		c1, c2 = Color3.fromRGB(108, 72, 186), Color3.fromRGB(62, 38, 124)
		UI.lobbyBuyLbl.Position = UDim2.fromOffset(8, 0)
		UI.lobbyBuyLbl.Size = UDim2.new(1, -16, 1, 0)
		UI.lobbyBuyLbl.TextSize = 15
		UI.lobbyBuyLbl.Text = skin.UnlockText or "NHẬN MIỄN PHÍ"
	else
		if skin.Currency == "Gems" then
			c1, c2 = Color3.fromRGB(56, 148, 216), Color3.fromRGB(30, 86, 178)
		elseif skin.Currency == "Rubies" then
			c1, c2 = Color3.fromRGB(178, 68, 216), Color3.fromRGB(112, 32, 168)
		else
			c1, c2 = Color3.fromRGB(214, 168, 36), Color3.fromRGB(168, 98, 18)
		end
		UI.lobbyBuyLbl.Position = UDim2.fromOffset(28, 0)
		UI.lobbyBuyLbl.Size = UDim2.new(1, -36, 1, 0)
		UI.lobbyBuyLbl.TextSize = 18
		UI.lobbyBuyLbl.Text = "MUA  " .. formatNum(skin.Price)
		GFX.makeCurrencyIcon(UI.lobbyBuyIconHolder, skin.Currency, 26, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 11)
	end
	if UI.lobbyBuyGrad then
		UI.lobbyBuyGrad.Color = ColorSequence.new(c1, c2)
	end
end

local function rebuildLobbyPreview(keepPreview)
	if not keepPreview or not previewSkinId then
		previewSkinId = state.EquippedSkin
	end
	for _, ch in ipairs(UI.previewStage:GetChildren()) do ch:Destroy() end
	for _, ch in ipairs(UI.avatarIconHolder:GetChildren()) do ch:Destroy() end
	previewSegs = {}

	for x = 0, 16 do
		for y = 0, 4 do
			if (x + y) % 2 == 0 then
				local sq = Instance.new("Frame")
				sq.Size = UDim2.fromOffset(24, 22)
				sq.Position = UDim2.fromOffset(x * 24, y * 22)
				sq.BackgroundColor3 = Color3.fromRGB(18, 24, 46)
				sq.BorderSizePixel = 0
				sq.ZIndex = 1
				sq.Parent = UI.previewStage
			end
		end
	end

	local skin = getSkinById(previewSkinId)
	local eqSkin = getSkinById(state.EquippedSkin)
	local rar = RARITIES[skin.Rarity] or RARITIES.Common
	local stTxt = getSkinStatsText(skin)
	local bonusStr = (stTxt ~= "") and ("  •  " .. stTxt) or ""
	local lockStr = state.OwnedSkins[skin.Id] and "" or "  •  CHƯA MỞ"
	UI.equippedSkinLbl.Text = skin.Name .. "  •  " .. rar.Label .. bonusStr .. lockStr
	UI.equippedSkinLbl.TextColor3 = rar.Color

	local miniAvatar = GFX.buildCartoonHead(UI.avatarIconHolder, 24, eqSkin)
	miniAvatar.Position = UDim2.fromScale(0.5, 0.5)

	for i = 10, 1, -1 do
		local sz = math.max(17, 32 - (i * 1.2))
		local seg = Instance.new("Frame")
		seg.Size = UDim2.fromOffset(sz, sz)
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.BackgroundColor3 = getSegmentColor(skin, i)
		seg.BackgroundTransparency = skin.BodyAlpha or 0
		seg.BorderSizePixel = 0
		seg.ZIndex = 5 - math.floor(i / 4)
		seg.Parent = UI.previewStage
		addCorner(seg, 99)
		addStroke(seg, skin.GlowColor or THEME.Outline, 2)
		previewSegs[i] = seg
	end
	previewHead = GFX.buildCartoonHead(UI.previewStage, 36, skin)
	previewApple = GFX.makeCartoonFruit(UI.previewStage, 26, UDim2.fromOffset(332, 43), FOODS[1])
	previewApple.ZIndex = 7
	for _, d in ipairs(previewApple:GetDescendants()) do
		if d:IsA("GuiObject") then d.ZIndex += 4 end
	end
	updateLobbyActionButton(skin)
end

local function cycleLobbySkin(step)
	local curIdx = 1
	for i, s in ipairs(SKINS) do
		if s.Id == (previewSkinId or state.EquippedSkin) then
			curIdx = i
			break
		end
	end
	local nextIdx = ((curIdx - 1 + step) % #SKINS) + 1
	local nextSkin = SKINS[nextIdx]
	previewSkinId = nextSkin.Id
	if state.OwnedSkins[nextSkin.Id] then
		state.EquippedSkin = nextSkin.Id
		saveData()
	end
	rebuildLobbyPreview(true)
end

-- ============================================================
-- CAP NHAT CHI SO & CHAM DO THONG BAO
-- ============================================================
local function updateFreeSpinsTick()
	local now = os.time()
	if state.FreeSpins >= FREE_SPIN_MAX then
		state.NextFreeSpinUnix = now + FREE_SPIN_INTERVAL
		return false
	end
	if state.NextFreeSpinUnix <= 0 then
		state.NextFreeSpinUnix = now + FREE_SPIN_INTERVAL
		return false
	end
	if now >= state.NextFreeSpinUnix then
		local gained = math.floor((now - state.NextFreeSpinUnix) / FREE_SPIN_INTERVAL) + 1
		state.FreeSpins = math.min(FREE_SPIN_MAX, state.FreeSpins + gained)
		if state.FreeSpins >= FREE_SPIN_MAX then
			state.NextFreeSpinUnix = now + FREE_SPIN_INTERVAL
		else
			state.NextFreeSpinUnix = state.NextFreeSpinUnix + (gained * FREE_SPIN_INTERVAL)
		end
		saveData()
		return true
	end
	return false
end
updateFreeSpinsTick()

local function formatMMSS(secs)
	local s = math.max(0, math.floor(secs))
	return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

local function getTodayKey()
	local ok, d = pcall(function() return os.date("%Y-%m-%d") end)
	return (ok and type(d) == "string") and d or tostring(math.floor(os.time() / 86400))
end

local function canClaimDailyToday()
	return (state.LastDailyDate ~= getTodayKey())
end

local function hasUnclaimedOnlineReward()
	for _, r in ipairs(ONLINE_REWARDS) do
		if state.OnlineSeconds >= r.Secs and not state.ClaimedOnline[r.Id] then
			return true
		end
	end
	return false
end

local function hasUnclaimedLevelReward()
	for _, m in ipairs(LEVEL_REWARDS) do
		if state.Level >= m.Level and not state.ClaimedLevels[tostring(m.Level)] then
			return true
		end
	end
	return false
end

local function refreshNotifDots()
	UI.giftDot.Visible = hasUnclaimedOnlineReward() or canClaimDailyToday()
	UI.wheelDot.Visible = ((state.Spins + state.FreeSpins) > 0)
	UI.levelDot.Visible = hasUnclaimedLevelReward()
	local hasQuest = false
	for _, q in ipairs(state.Quests) do
		if q.Progress >= q.Goal and not q.Claimed then
			hasQuest = true
			break
		end
	end
	UI.questDot.Visible = hasQuest
end

local function updateTopStats()
	UI.coinsLbl.Text  = formatNum(state.Coins)
	UI.gemsLbl.Text   = formatNum(state.Gems)
	UI.rubiesLbl.Text = formatNum(state.Rubies)
	UI.lvLabel.Text   = (state.Level >= MAX_LEVEL) and "Lv.100" or ("Lv. " .. tostring(state.Level))
	local expRatio = (state.Level >= MAX_LEVEL) and 1 or math.clamp(state.Exp / math.max(1, state.ExpNeed), 0.06, 1)
	UI.expFill.Size   = UDim2.fromScale(expRatio, 1)
	UI.bestScoreTip.Text = "Kỷ lục của bạn: " .. formatNum(state.HighScore) .. " điểm"
	refreshLeaderboard()
	refreshNotifDots()
end

local function addExp(amount)
	if state.Level >= MAX_LEVEL then
		state.Exp = state.ExpNeed
		updateTopStats()
		saveData()
		return
	end
	state.Exp += amount
	while state.Level < MAX_LEVEL and state.Exp >= state.ExpNeed do
		state.Exp -= state.ExpNeed
		state.Level += 1
		state.ExpNeed = expNeedForLevel(state.Level)
		state.Gems += 3
		state.Coins += 150
	end
	if state.Level >= MAX_LEVEL then
		state.Level = MAX_LEVEL
		state.Exp = state.ExpNeed
	end
	updateTopStats()
	saveData()
end

local function addQuestProgress(id, amount, isMax)
	for _, q in ipairs(state.Quests) do
		if q.Id == id and not q.Claimed then
			if isMax then
				q.Progress = math.max(q.Progress, amount)
			else
				q.Progress = math.min(q.Goal, q.Progress + amount)
			end
		end
	end
	refreshNotifDots()
end

-- ============================================================
-- HE THONG MODAL (SHOP, VONG QUAY, QUA CAP DO, QUA TANG, NHIEM VU, CAI DAT)
-- ============================================================
local activeModalTag = nil
local shopFilter = "All"
local wheelSpinning = false

function SEC.run4()
	local modalOverlay = Instance.new("Frame")
	modalOverlay.Size = UDim2.fromScale(1, 1)
	modalOverlay.BackgroundColor3 = Color3.fromRGB(6, 8, 14)
	modalOverlay.BackgroundTransparency = 0.25
	modalOverlay.Visible = false
	modalOverlay.ZIndex = 30
	modalOverlay.Parent = mainFrame
	UI.modalOverlay = modalOverlay

	local modalBox = Instance.new("Frame")
	modalBox.Size = UDim2.fromOffset(648, 404)
	modalBox.Position = UDim2.fromScale(0.5, 0.5)
	modalBox.AnchorPoint = Vector2.new(0.5, 0.5)
	modalBox.BackgroundColor3 = Color3.fromRGB(20, 24, 44)
	modalBox.BorderSizePixel = 0
	modalBox.ZIndex = 31
	modalBox.Parent = modalOverlay
	addCorner(modalBox, 16)
	addStroke(modalBox, Color3.fromRGB(132, 76, 214), 2.6)

	local modalHeader = Instance.new("Frame")
	modalHeader.Size = UDim2.new(1, -8, 0, 40)
	modalHeader.Position = UDim2.fromOffset(4, 4)
	modalHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	modalHeader.BorderSizePixel = 0
	modalHeader.ZIndex = 32
	modalHeader.Parent = modalBox
	addCorner(modalHeader, 12)
	addStroke(modalHeader, THEME.Outline, 2)
	addGradient(modalHeader, Color3.fromRGB(142, 74, 218), Color3.fromRGB(88, 36, 168), 90)

	local modalTitle = Instance.new("TextLabel")
	modalTitle.Size = UDim2.new(1, -55, 1, 0)
	modalTitle.Position = UDim2.fromOffset(14, 0)
	modalTitle.BackgroundTransparency = 1
	modalTitle.TextColor3 = THEME.TextGold
	modalTitle.Font = THEME.FontHead
	modalTitle.TextSize = 15
	modalTitle.TextXAlignment = Enum.TextXAlignment.Left
	modalTitle.ZIndex = 33
	modalTitle.Parent = modalHeader
	addTextOutline(modalTitle, 2, THEME.Outline)
	UI.modalTitle = modalTitle

	local modalClose = makeArcadeBtn(modalBox, "X", UDim2.fromOffset(32, 32), UDim2.new(1, -40, 0, 8), Color3.fromRGB(214, 62, 68), Color3.fromRGB(154, 28, 36), 8, { TextSize = 14, ZIndex = 35, Depth = 3 })
	modalClose.MouseButton1Click:Connect(function()
		if wheelSpinning then return end
		modalOverlay.Visible = false
		activeModalTag = nil
	end)

	local modalFilterBar = Instance.new("Frame")
	modalFilterBar.Size = UDim2.new(1, -20, 0, 30)
	modalFilterBar.Position = UDim2.fromOffset(10, 50)
	modalFilterBar.BackgroundTransparency = 1
	modalFilterBar.Visible = false
	modalFilterBar.ZIndex = 32
	modalFilterBar.Parent = modalBox
	UI.modalFilterBar = modalFilterBar

	local fLayout = Instance.new("UIListLayout")
	fLayout.FillDirection = Enum.FillDirection.Horizontal
	fLayout.Padding = UDim.new(0, 6)
	fLayout.Parent = modalFilterBar

	local modalBody = Instance.new("ScrollingFrame")
	modalBody.Size = UDim2.new(1, -18, 1, -58)
	modalBody.Position = UDim2.fromOffset(9, 50)
	modalBody.BackgroundTransparency = 1
	modalBody.ScrollBarThickness = 5
	modalBody.CanvasSize = UDim2.new(0, 0, 0, 0)
	modalBody.AutomaticCanvasSize = Enum.AutomaticSize.Y
	modalBody.ZIndex = 32
	modalBody.Parent = modalBox
	UI.modalBody = modalBody
end
SEC.run4()

local function openModal(tag, titleText, showFilterBar)
	for _, ch in ipairs(UI.modalBody:GetChildren()) do ch:Destroy() end
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = UI.modalBody

	UI.modalFilterBar.Visible = (showFilterBar == true)
	if showFilterBar then
		UI.modalBody.Position = UDim2.fromOffset(9, 86)
		UI.modalBody.Size = UDim2.new(1, -18, 1, -94)
	else
		UI.modalBody.Position = UDim2.fromOffset(9, 50)
		UI.modalBody.Size = UDim2.new(1, -18, 1, -58)
	end

	activeModalTag = tag
	UI.modalTitle.Text = titleText
	UI.modalOverlay.Visible = true
end

local function openFullLeaderboard()
	openModal("Leaderboard", "BẢNG XẾP HẠNG TOP 10", false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 5)
	list.Parent = UI.modalBody

	local entries = getSortedLeaderboard()
	for i = 1, math.min(10, #entries) do
		local row = makeLeaderboardRow(UI.modalBody, i, entries[i], 32)
		row.ZIndex = 33
		for _, d in ipairs(row:GetDescendants()) do
			if d:IsA("GuiObject") then d.ZIndex += 33 end
		end
	end
end

-- POPUP CUA HANG RAN (HIEN BIEU TUONG XU / KIM CUONG / HONG NGOC TREN NUT MUA)
local function openShop()
	local ownedCount = 0
	for _, s in ipairs(SKINS) do
		if state.OwnedSkins[s.Id] then ownedCount += 1 end
	end
	openModal("Shop", "CỬA HÀNG RẮN  •  " .. ownedCount .. "/" .. #SKINS, true)

	for _, ch in ipairs(UI.modalFilterBar:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	local tabWidths = { All = 46, Common = 54, Rare = 42, Epic = 48, Legendary = 76, Mythic = 72, Mystic = 56, Secret = 48, Supreme = 72 }
	for _, key in ipairs(RARITY_ORDER) do
		local rInfo = RARITIES[key]
		local isSel = (shopFilter == key)
		local isSup = (key == "Supreme")
		local fBtn = makeArcadeBtn(
			UI.modalFilterBar, rInfo.Label,
			UDim2.fromOffset(tabWidths[key] or 58, 28), nil,
			isSel and (isSup and Color3.fromRGB(238, 174, 32) or Color3.fromRGB(134, 72, 214)) or Color3.fromRGB(40, 46, 76),
			isSel and (isSup and Color3.fromRGB(178, 108, 14) or Color3.fromRGB(86, 38, 162)) or Color3.fromRGB(26, 30, 54),
			8,
			{ TextSize = 10, TextColor = isSel and THEME.TextMain or rInfo.Color, ZIndex = 34, Depth = 2, Stroke = 1.6 }
		)
		fBtn.MouseButton1Click:Connect(function()
			shopFilter = key
			openShop()
		end)
	end

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(268, 90)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = UI.modalBody

	for idx, skin in ipairs(SKINS) do
		if shopFilter == "All" or skin.Rarity == shopFilter then
			local rar = RARITIES[skin.Rarity] or RARITIES.Common
			local equipped = (state.EquippedSkin == skin.Id)
			local owned = state.OwnedSkins[skin.Id]

			local card = Instance.new("Frame")
			card.LayoutOrder = idx
			card.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
			card.BorderSizePixel = 0
			card.ZIndex = 33
			card.Parent = UI.modalBody
			addCorner(card, 12)
			addStroke(card, equipped and THEME.TextGreen or rar.Color, equipped and 2.2 or 1.6)

			local headBox = Instance.new("Frame")
			headBox.Size = UDim2.fromOffset(48, 48)
			headBox.Position = UDim2.fromOffset(10, 21)
			headBox.BackgroundTransparency = 1
			headBox.ZIndex = 34
			headBox.Parent = card
			local h = GFX.buildCartoonHead(headBox, 34, skin)
			h.Position = UDim2.fromScale(0.5, 0.5)
			h.ZIndex = 35
			for _, d in ipairs(h:GetDescendants()) do
				if d:IsA("GuiObject") then d.ZIndex += 30 end
			end

			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.fromOffset(194, 18)
			nLbl.Position = UDim2.fromOffset(64, 7)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = skin.Name
			nLbl.TextColor3 = THEME.TextMain
			nLbl.Font = THEME.FontHead
			nLbl.TextSize = 12
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nLbl.ZIndex = 34
			nLbl.Parent = card

			local rarLbl = Instance.new("TextLabel")
			rarLbl.Size = UDim2.fromOffset(194, 15)
			rarLbl.Position = UDim2.fromOffset(64, 25)
			rarLbl.BackgroundTransparency = 1
			local stTxt = getSkinStatsText(skin)
			rarLbl.Text = rar.Label .. (stTxt ~= "" and (" • " .. stTxt) or "")
			rarLbl.TextColor3 = rar.Color
			rarLbl.Font = THEME.FontBody
			rarLbl.TextSize = 10
			rarLbl.TextXAlignment = Enum.TextXAlignment.Left
			rarLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rarLbl.ZIndex = 34
			rarLbl.Parent = card

			local btnText, c1, c2
			local showPriceIcon = false
			if equipped then
				btnText = "ĐANG DÙNG"
				c1, c2 = Color3.fromRGB(64, 194, 96), Color3.fromRGB(28, 134, 58)
			elseif owned then
				btnText = "TRANG BỊ"
				c1, c2 = Color3.fromRGB(56, 158, 212), Color3.fromRGB(32, 92, 178)
			elseif skin.FreeOnly then
				btnText = skin.UnlockText or "NHẬN MIỄN PHÍ"
				c1, c2 = Color3.fromRGB(92, 74, 148), Color3.fromRGB(54, 42, 98)
			else
				showPriceIcon = true
				btnText = formatNum(skin.Price)
				if skin.Currency == "Gems" then
					c1, c2 = Color3.fromRGB(56, 148, 216), Color3.fromRGB(30, 86, 178)
				elseif skin.Currency == "Rubies" then
					c1, c2 = Color3.fromRGB(178, 68, 216), Color3.fromRGB(112, 32, 168)
				else
					c1, c2 = Color3.fromRGB(214, 168, 36), Color3.fromRGB(168, 98, 18)
				end
			end

			local btnOpts = { TextSize = 12, ZIndex = 35, Depth = 3, Stroke = 1.8 }
			if showPriceIcon then
				btnOpts.LabelPos = UDim2.fromOffset(14, 0)
				btnOpts.LabelSize = UDim2.new(1, -18, 1, 0)
			end
			local actBtn, actLbl, actFace = makeArcadeBtn(card, btnText, UDim2.fromOffset(186, 34), UDim2.fromOffset(64, 46), c1, c2, 9, btnOpts)

			if showPriceIcon then
				GFX.makeCurrencyIcon(actFace, skin.Currency, 18, UDim2.new(0, 38, 0.5, 0), Vector2.new(0, 0.5), 38)
			end

			actBtn.MouseButton1Click:Connect(function()
				if state.OwnedSkins[skin.Id] then
					state.EquippedSkin = skin.Id
					saveData()
					rebuildLobbyPreview()
					openShop()
				elseif skin.FreeOnly then
					showToast("Skin miễn phí độc quyền! Cách mở: " .. (skin.UnlockText or "Sự kiện"), THEME.TextGold, 3.0)
				else
					local bought = false
					if skin.Currency == "Coins" and state.Coins >= skin.Price then
						state.Coins -= skin.Price
						bought = true
					elseif skin.Currency == "Gems" and state.Gems >= skin.Price then
						state.Gems -= skin.Price
						bought = true
					elseif skin.Currency == "Rubies" and state.Rubies >= skin.Price then
						state.Rubies -= skin.Price
						bought = true
					end
					if bought then
						state.OwnedSkins[skin.Id] = true
						state.EquippedSkin = skin.Id
						updateTopStats()
						saveData()
						rebuildLobbyPreview()
						openShop()
					else
						actLbl.Text = "KHÔNG ĐỦ!"
						task.delay(0.8, function()
							if actLbl.Parent then actLbl.Text = btnText end
						end)
					end
				end
			end)
		end
	end
end

-- POPUP VONG QUAY MAY MAN (DO HOA CARTOON ARCADE 3D + DE VONG QUAY + DEN NHAP NHAY)
local wheelBulbs = {}
local function openWheel()
	openModal("Wheel", "VÒNG QUAY MAY MẮN  •  VIP", false)
	wheelBulbs = {}

	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, 0, 0, 336)
	stage.BackgroundTransparency = 1
	stage.ZIndex = 33
	stage.Parent = UI.modalBody

	-- Vong sang neon tim-vang phia sau banh xe
	local aura = Instance.new("Frame")
	aura.Size = UDim2.fromOffset(278, 278)
	aura.Position = UDim2.fromOffset(2, 10)
	aura.BackgroundColor3 = Color3.fromRGB(168, 76, 224)
	aura.BackgroundTransparency = 0.76
	aura.BorderSizePixel = 0
	aura.ZIndex = 33
	aura.Parent = stage
	addCorner(aura, 999)
	addStroke(aura, Color3.fromRGB(246, 206, 72), 1.6)

	-- De dung 3D hoang gia tim-vang
	local standBase = Instance.new("Frame")
	standBase.Size = UDim2.fromOffset(168, 34)
	standBase.Position = UDim2.fromOffset(57, 272)
	standBase.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	standBase.BorderSizePixel = 0
	standBase.ZIndex = 34
	standBase.Parent = stage
	addCorner(standBase, 10)
	addStroke(standBase, THEME.Outline, 2.6)
	addGradient(standBase, Color3.fromRGB(166, 72, 236), Color3.fromRGB(78, 24, 152), 90)

	local standTrim = Instance.new("Frame")
	standTrim.Size = UDim2.new(1, -14, 0, 5)
	standTrim.Position = UDim2.fromOffset(7, 5)
	standTrim.BackgroundColor3 = Color3.fromRGB(248, 212, 68)
	standTrim.BorderSizePixel = 0
	standTrim.ZIndex = 35
	standTrim.Parent = standBase
	addCorner(standTrim, 4)

	local standFoot = Instance.new("Frame")
	standFoot.Size = UDim2.fromOffset(196, 14)
	standFoot.Position = UDim2.fromOffset(43, 300)
	standFoot.BackgroundColor3 = Color3.fromRGB(236, 184, 42)
	standFoot.BorderSizePixel = 0
	standFoot.ZIndex = 34
	standFoot.Parent = stage
	addCorner(standFoot, 7)
	addStroke(standFoot, THEME.Outline, 2.4)

	-- Vanh vang VIP kep ngoai cung
	local wheelBase = Instance.new("Frame")
	wheelBase.Size = UDim2.fromOffset(262, 262)
	wheelBase.Position = UDim2.fromOffset(10, 18)
	wheelBase.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	wheelBase.BorderSizePixel = 0
	wheelBase.ZIndex = 35
	wheelBase.Parent = stage
	addCorner(wheelBase, 999)
	addStroke(wheelBase, THEME.Outline, 3.2)
	addGradient(wheelBase, Color3.fromRGB(252, 220, 82), Color3.fromRGB(196, 118, 18), 90)

	local innerBezel = Instance.new("Frame")
	innerBezel.Size = UDim2.fromOffset(228, 228)
	innerBezel.Position = UDim2.fromScale(0.5, 0.5)
	innerBezel.AnchorPoint = Vector2.new(0.5, 0.5)
	innerBezel.BackgroundColor3 = Color3.fromRGB(134, 72, 14)
	innerBezel.BorderSizePixel = 0
	innerBezel.ZIndex = 35
	innerBezel.Parent = wheelBase
	addCorner(innerBezel, 999)
	addStroke(innerBezel, Color3.fromRGB(255, 232, 128), 1.8)

	-- 20 bong den LED vang-xanh nhap nhay quanh vanh
	for i = 0, 19 do
		local ang = math.rad(i * 18)
		local lx = 131 + math.cos(ang) * 122
		local ly = 131 + math.sin(ang) * 122
		local bulb = Instance.new("Frame")
		bulb.Size = UDim2.fromOffset(8, 8)
		bulb.Position = UDim2.fromOffset(lx, ly)
		bulb.AnchorPoint = Vector2.new(0.5, 0.5)
		bulb.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 246, 178) or Color3.fromRGB(82, 232, 255)
		bulb.BorderSizePixel = 0
		bulb.ZIndex = 36
		bulb.Parent = wheelBase
		addCorner(bulb, 99)
		addStroke(bulb, Color3.fromRGB(110, 58, 12), 1)
		table.insert(wheelBulbs, bulb)
	end

	-- Dia quay ben trong
	local disc = Instance.new("Frame")
	disc.Size = UDim2.fromOffset(218, 218)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.BackgroundColor3 = Color3.fromRGB(246, 206, 68)
	disc.BorderSizePixel = 0
	disc.ClipsDescendants = true
	disc.ZIndex = 36
	disc.Parent = wheelBase
	addCorner(disc, 999)
	addStroke(disc, THEME.Outline, 2.4)

	-- 8 MUI QUAT DONG TAM 3 TANG CHUAN TOAN HOC 45 DO (DE DEU 100%, KHONG THUA, KHONG THIEU, KHONG VIEN DEN!)
	-- Dong bo O Skin so 1 theo wheelSkinToggle hien tai
	local curPool = WHEEL_SKIN_POOL[wheelSkinToggle] or WHEEL_SKIN_POOL[1]
	WHEEL_SLOTS[1].SkinId = curPool.SkinId
	WHEEL_SLOTS[1].Label = curPool.Label
	WHEEL_SLOTS[1].FullName = curPool.FullName
	WHEEL_SLOTS[1].Color = curPool.Color
	WHEEL_SLOTS[1].DupKind = curPool.DupKind
	WHEEL_SLOTS[1].DupAmount = curPool.DupAmount

	local skinSlotRays = {}
	local skinHeadWrap, skinSlotLbl
	local skinRateStrokes = {}

	local wedgeBands = {
		-- Tang ngoai sat vanh (r = 70..114): 13 tia phu kin sat nan hoa, het sach khe den!
		{ rCenter = 92, h = 44, w = 9, offsets = { -20.4, -17.0, -13.6, -10.2, -6.8, -3.4, 0, 3.4, 6.8, 10.2, 13.6, 17.0, 20.4 } },
		-- Tang giua (r = 40..76): 11 tia kin khit
		{ rCenter = 58, h = 36, w = 7, offsets = { -19.0, -15.2, -11.4, -7.6, -3.8, 0, 3.8, 7.6, 11.4, 15.2, 19.0 } },
		-- Tang trong (r = 16..46): 7 tia sat tam
		{ rCenter = 31, h = 30, w = 6, offsets = { -16.5, -11.0, -5.5, 0, 5.5, 11.0, 16.5 } },
	}
	for idx, slot in ipairs(WHEEL_SLOTS) do
		local deg = (idx - 1) * 45
		for _, band in ipairs(wedgeBands) do
			for _, off in ipairs(band.offsets) do
				local a = deg + off
				local rRad = math.rad(a - 90)
				local ray = Instance.new("Frame")
				ray.Size = UDim2.fromOffset(band.w, band.h)
				ray.Position = UDim2.fromOffset(109 + math.cos(rRad) * band.rCenter, 109 + math.sin(rRad) * band.rCenter)
				ray.AnchorPoint = Vector2.new(0.5, 0.5)
				ray.Rotation = a
				ray.BackgroundColor3 = slot.Color
				ray.BorderSizePixel = 0
				ray.ZIndex = 37
				ray.Parent = disc
				if idx == 1 then table.insert(skinSlotRays, ray) end
			end
		end

		-- Icon & chu thuong nam gon giua mui quat
		local rad = math.rad(deg - 90)
		local rDist = 70
		local sx = 109 + math.cos(rad) * rDist
		local sy = 109 + math.sin(rad) * rDist

		local content = Instance.new("Frame")
		content.Size = UDim2.fromOffset(58, 52)
		content.Position = UDim2.fromOffset(sx, sy)
		content.AnchorPoint = Vector2.new(0.5, 0.5)
		content.Rotation = deg
		content.BackgroundTransparency = 1
		content.ZIndex = 40
		content.Parent = disc

		if slot.Kind == "Skin" then
			local skObj = getSkinById(slot.SkinId)
			local headWrap = Instance.new("Frame")
			headWrap.Size = UDim2.fromOffset(26, 26)
			headWrap.Position = UDim2.new(0.5, 0, 0, 15)
			headWrap.AnchorPoint = Vector2.new(0.5, 0.5)
			headWrap.BackgroundTransparency = 1
			headWrap.ZIndex = 40
			headWrap.Parent = content
			skinHeadWrap = headWrap
			local miniHead = GFX.buildCartoonHead(headWrap, 22, skObj)
			miniHead.Position = UDim2.fromScale(0.5, 0.5)
			miniHead.ZIndex = 40
			for _, d in ipairs(miniHead:GetDescendants()) do
				if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 40) end
			end
		elseif slot.Kind == "Exp" then
			-- Hieu chuong EXP xanh-vang sac net
			local expBadge = Instance.new("Frame")
			expBadge.Size = UDim2.fromOffset(24, 24)
			expBadge.Position = UDim2.new(0.5, 0, 0, 15)
			expBadge.AnchorPoint = Vector2.new(0.5, 0.5)
			expBadge.BackgroundColor3 = Color3.fromRGB(24, 118, 62)
			expBadge.BorderSizePixel = 0
			expBadge.ZIndex = 40
			expBadge.Parent = content
			addCorner(expBadge, 99)
			addStroke(expBadge, Color3.fromRGB(248, 222, 86), 1.8)
			local expTxt = Instance.new("TextLabel")
			expTxt.Size = UDim2.fromScale(1, 1)
			expTxt.BackgroundTransparency = 1
			expTxt.Text = "EXP"
			expTxt.TextColor3 = Color3.fromRGB(255, 242, 138)
			expTxt.Font = THEME.FontHead
			expTxt.TextSize = 8
			expTxt.ZIndex = 41
			expTxt.Parent = expBadge
			addTextOutline(expTxt, 1.2, THEME.Outline)
		else
			GFX.makeCurrencyIcon(content, slot.Kind, 22, UDim2.new(0.5, 0, 0, 15), Vector2.new(0.5, 0.5), 40)
		end

		local vLbl = Instance.new("TextLabel")
		vLbl.Size = UDim2.new(1, 0, 0, 18)
		vLbl.Position = UDim2.new(0, 0, 1, -20)
		vLbl.BackgroundTransparency = 1
		vLbl.Text = slot.Label
		vLbl.TextColor3 = slot.IsJackpot and Color3.fromRGB(255, 246, 156) or THEME.TextMain
		vLbl.Font = THEME.FontHead
		vLbl.TextSize = slot.IsJackpot and 9 or 12
		vLbl.ZIndex = 41
		vLbl.Parent = content
		addTextOutline(vLbl, 1.7, THEME.Outline)
		if idx == 1 then skinSlotLbl = vLbl end
	end

	-- 8 nan hoa vang sac net chia ranh gioi 8 mui quat (nam tren lop mau nen)
	for i = 0, 3 do
		local spoke = Instance.new("Frame")
		spoke.Size = UDim2.fromOffset(4, 218)
		spoke.Position = UDim2.fromScale(0.5, 0.5)
		spoke.AnchorPoint = Vector2.new(0.5, 0.5)
		spoke.Rotation = 22.5 + (i * 45)
		spoke.BackgroundColor3 = Color3.fromRGB(252, 214, 72)
		spoke.BorderSizePixel = 0
		spoke.ZIndex = 39
		spoke.Parent = disc
		addStroke(spoke, Color3.fromRGB(118, 66, 12), 0.7)
	end

	-- Tam giua ngoi sao vang 3D
	local hub = Instance.new("Frame")
	hub.Size = UDim2.fromOffset(50, 50)
	hub.Position = UDim2.fromScale(0.5, 0.5)
	hub.AnchorPoint = Vector2.new(0.5, 0.5)
	hub.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hub.BorderSizePixel = 0
	hub.ZIndex = 42
	hub.Parent = wheelBase
	addCorner(hub, 99)
	addStroke(hub, THEME.Outline, 2.6)
	addGradient(hub, Color3.fromRGB(252, 222, 82), Color3.fromRGB(196, 126, 22), 90)

	for _, rot in ipairs({ 0, 45 }) do
		local st = Instance.new("Frame")
		st.Size = UDim2.fromOffset(20, 20)
		st.Position = UDim2.fromScale(0.5, 0.5)
		st.AnchorPoint = Vector2.new(0.5, 0.5)
		st.Rotation = rot
		st.BackgroundColor3 = Color3.fromRGB(255, 236, 118)
		st.BorderSizePixel = 0
		st.ZIndex = 43
		st.Parent = hub
		addCorner(st, 4)
		addStroke(st, Color3.fromRGB(132, 74, 14), 1.4)
	end

	-- Mui ten do-vang chi xuong o trung thuong
	local pointer = Instance.new("Frame")
	pointer.Size = UDim2.fromOffset(26, 26)
	pointer.Position = UDim2.new(0.5, 0, 0, -4)
	pointer.AnchorPoint = Vector2.new(0.5, 0.5)
	pointer.Rotation = 45
	pointer.BackgroundColor3 = Color3.fromRGB(234, 48, 56)
	pointer.BorderSizePixel = 0
	pointer.ZIndex = 44
	pointer.Parent = wheelBase
	addCorner(pointer, 5)
	addStroke(pointer, THEME.Outline, 2.6)

	local pDot = Instance.new("Frame")
	pDot.Size = UDim2.fromOffset(9, 9)
	pDot.Position = UDim2.fromScale(0.5, 0.5)
	pDot.AnchorPoint = Vector2.new(0.5, 0.5)
	pDot.BackgroundColor3 = Color3.fromRGB(252, 218, 72)
	pDot.BorderSizePixel = 0
	pDot.ZIndex = 45
	pDot.Parent = pointer
	addCorner(pDot, 99)

	-- Bang dieu khien + Bang Ti Le Quay Trung ben phai (rong 332px)
	local infoPanel = Instance.new("Frame")
	infoPanel.Size = UDim2.fromOffset(332, 314)
	infoPanel.Position = UDim2.fromOffset(284, 10)
	infoPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
	infoPanel.BorderSizePixel = 0
	infoPanel.ZIndex = 34
	infoPanel.Parent = stage
	addCorner(infoPanel, 14)
	addStroke(infoPanel, Color3.fromRGB(124, 82, 214), 2.2)
	addGradient(infoPanel, Color3.fromRGB(30, 34, 66), Color3.fromRGB(16, 18, 38), 90)

	local spinsPill = Instance.new("Frame")
	spinsPill.Size = UDim2.new(1, -20, 0, 32)
	spinsPill.Position = UDim2.fromOffset(10, 8)
	spinsPill.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
	spinsPill.BorderSizePixel = 0
	spinsPill.ZIndex = 35
	spinsPill.Parent = infoPanel
	addCorner(spinsPill, 10)
	addStroke(spinsPill, Color3.fromRGB(196, 152, 46), 1.6)

	local spinsLbl = Instance.new("TextLabel")
	spinsLbl.Size = UDim2.fromScale(1, 1)
	spinsLbl.BackgroundTransparency = 1
	spinsLbl.Text = "Lượt quay: " .. formatNum(state.Spins + state.FreeSpins)
	spinsLbl.TextColor3 = THEME.TextGold
	spinsLbl.Font = THEME.FontHead
	spinsLbl.TextSize = 14
	spinsLbl.ZIndex = 36
	spinsLbl.Parent = spinsPill
	addTextOutline(spinsLbl, 1.5, THEME.Outline)
	UI.liveWheelSpinsLbl = spinsLbl

	local tipLbl = Instance.new("TextLabel")
	tipLbl.Size = UDim2.new(1, -20, 0, 18)
	tipLbl.Position = UDim2.fromOffset(10, 42)
	tipLbl.BackgroundTransparency = 1
	local remFree = math.max(0, state.NextFreeSpinUnix - os.time())
	local freeStr = (state.FreeSpins >= FREE_SPIN_MAX)
		and ("Miễn phí: " .. state.FreeSpins .. "/15  •  Đã đầy")
		or ("Miễn phí: " .. state.FreeSpins .. "/15  •  Hồi sau " .. formatMMSS(remFree))
	tipLbl.Text = freeStr
	tipLbl.TextColor3 = THEME.TextMuted
	tipLbl.Font = THEME.FontBody
	tipLbl.TextSize = 10
	tipLbl.ZIndex = 35
	tipLbl.Parent = infoPanel
	UI.liveWheelTimerLbl = tipLbl

	local resultBox = Instance.new("Frame")
	resultBox.Size = UDim2.new(1, -20, 0, 44)
	resultBox.Position = UDim2.fromOffset(10, 62)
	resultBox.BackgroundColor3 = Color3.fromRGB(14, 17, 34)
	resultBox.BorderSizePixel = 0
	resultBox.ZIndex = 35
	resultBox.Parent = infoPanel
	addCorner(resultBox, 10)
	addStroke(resultBox, Color3.fromRGB(78, 88, 146), 1.6)

	local resultLbl = Instance.new("TextLabel")
	resultLbl.Size = UDim2.new(1, -12, 1, 0)
	resultLbl.Position = UDim2.fromOffset(6, 0)
	resultLbl.BackgroundTransparency = 1
	resultLbl.Text = "Chọn QUAY x1, x5 hoặc x10 — Skin đổi sau mỗi lượt quay!"
	resultLbl.TextColor3 = THEME.TextMain
	resultLbl.Font = THEME.FontHead
	resultLbl.TextSize = 11
	resultLbl.TextWrapped = true
	resultLbl.ZIndex = 36
	resultLbl.Parent = resultBox

	-- 3 nut Quay gon dep cung 1 hang
	local spin1Btn, spin1Lbl = makeArcadeBtn(
		infoPanel, "QUAY x1",
		UDim2.fromOffset(100, 38), UDim2.fromOffset(10, 112),
		Color3.fromRGB(74, 210, 66), Color3.fromRGB(28, 144, 44), 11,
		{ TextSize = 13, ZIndex = 36, Depth = 3, Stroke = 2.0 }
	)
	local spin5Btn, spin5Lbl = makeArcadeBtn(
		infoPanel, "QUAY x5",
		UDim2.fromOffset(100, 38), UDim2.fromOffset(116, 112),
		Color3.fromRGB(228, 158, 38), Color3.fromRGB(172, 88, 18), 11,
		{ TextSize = 13, ZIndex = 36, Depth = 3, Stroke = 2.0 }
	)
	local spin10Btn, spin10Lbl = makeArcadeBtn(
		infoPanel, "QUAY x10",
		UDim2.fromOffset(100, 38), UDim2.fromOffset(222, 112),
		Color3.fromRGB(186, 68, 224), Color3.fromRGB(118, 32, 174), 11,
		{ TextSize = 13, ZIndex = 36, Depth = 3, Stroke = 2.0 }
	)

	-- BANG TI LE QUAY TRUNG (hien ro 8 phan thuong & % chinh xac)
	local rateBox = Instance.new("Frame")
	rateBox.Size = UDim2.new(1, -20, 0, 148)
	rateBox.Position = UDim2.fromOffset(10, 158)
	rateBox.BackgroundColor3 = Color3.fromRGB(14, 17, 34)
	rateBox.BorderSizePixel = 0
	rateBox.ZIndex = 35
	rateBox.Parent = infoPanel
	addCorner(rateBox, 10)
	addStroke(rateBox, Color3.fromRGB(88, 76, 156), 1.6)

	local rateTitle = Instance.new("TextLabel")
	rateTitle.Size = UDim2.new(1, -12, 0, 20)
	rateTitle.Position = UDim2.fromOffset(6, 3)
	rateTitle.BackgroundTransparency = 1
	rateTitle.Text = "BẢNG TỈ LỆ QUAY TRÚNG"
	rateTitle.TextColor3 = THEME.TextGold
	rateTitle.Font = THEME.FontHead
	rateTitle.TextSize = 11
	rateTitle.ZIndex = 36
	rateTitle.Parent = rateBox
	addTextOutline(rateTitle, 1.3, THEME.Outline)

	local rateGrid = Instance.new("Frame")
	rateGrid.Size = UDim2.new(1, -12, 1, -26)
	rateGrid.Position = UDim2.fromOffset(6, 23)
	rateGrid.BackgroundTransparency = 1
	rateGrid.ZIndex = 36
	rateGrid.Parent = rateBox

	local totalWDisplay = 0
	for _, s in ipairs(WHEEL_SLOTS) do totalWDisplay += s.Weight end
	-- Tach rieng tung phan thuong + tung Skin (khong gop chung 1 dong!)
	local rateEntries = {}
	for idx = 2, #WHEEL_SLOTS do
		local s = WHEEL_SLOTS[idx]
		table.insert(rateEntries, {
			Name = s.FullName, Color = s.Color,
			Pct = (s.Weight / totalWDisplay) * 100,
			IsSkin = false,
		})
	end
	for sIdx, sp in ipairs(WHEEL_SKIN_POOL) do
		table.insert(rateEntries, {
			Name = sp.Label, Color = sp.Color,
			Pct = sp.RatePct,
			IsSkin = true, SkinPoolIdx = sIdx,
		})
	end

	for idx, entry in ipairs(rateEntries) do
		local colIdx = (idx <= 5) and 0 or 1
		local rowIdx = (idx <= 5) and (idx - 1) or (idx - 6)
		local isCurrentSkin = (entry.IsSkin and entry.SkinPoolIdx == wheelSkinToggle)
		local cell = Instance.new("Frame")
		cell.Size = UDim2.new(0.5, -3, 0, 21)
		cell.Position = UDim2.new(colIdx * 0.5, colIdx * 3, 0, rowIdx * 24)
		cell.BackgroundColor3 = entry.IsSkin and Color3.fromRGB(44, 28, 68) or Color3.fromRGB(22, 26, 48)
		cell.BorderSizePixel = 0
		cell.ZIndex = 36
		cell.Parent = rateGrid
		addCorner(cell, 5)
		local st = addStroke(cell, isCurrentSkin and Color3.fromRGB(255, 214, 72) or (entry.IsSkin and Color3.fromRGB(142, 92, 214) or Color3.fromRGB(54, 62, 102)), isCurrentSkin and 1.5 or 1)
		if entry.IsSkin then skinRateStrokes[entry.SkinPoolIdx] = st end

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(7, 7)
		dot.Position = UDim2.new(0, 6, 0.5, 0)
		dot.AnchorPoint = Vector2.new(0, 0.5)
		dot.BackgroundColor3 = entry.Color
		dot.BorderSizePixel = 0
		dot.ZIndex = 37
		dot.Parent = cell
		addCorner(dot, 99)

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -50, 1, 0)
		nm.Position = UDim2.fromOffset(16, 0)
		nm.BackgroundTransparency = 1
		nm.Text = entry.Name
		nm.TextColor3 = entry.IsSkin and Color3.fromRGB(255, 224, 96) or THEME.TextMain
		nm.Font = entry.IsSkin and THEME.FontHead or THEME.FontBody
		nm.TextSize = 9
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.ZIndex = 37
		nm.Parent = cell

		local pc = Instance.new("TextLabel")
		pc.Size = UDim2.fromOffset(34, 21)
		pc.Position = UDim2.new(1, -36, 0, 0)
		pc.BackgroundTransparency = 1
		pc.Text = string.format("%.1f%%", entry.Pct)
		pc.TextColor3 = entry.IsSkin and Color3.fromRGB(255, 212, 72) or THEME.TextGem
		pc.Font = THEME.FontHead
		pc.TextSize = 9
		pc.TextXAlignment = Enum.TextXAlignment.Right
		pc.ZIndex = 37
		pc.Parent = cell
	end

	local SPIN_COIN_COST = 500
	local function refreshSpinBtnLabels()
		local av = state.Spins + state.FreeSpins
		if spin1Lbl.Parent then
			spin1Lbl.Text = (av >= 1) and "QUAY x1" or (formatNum((1 - av) * SPIN_COIN_COST) .. " Xu")
		end
		if spin5Lbl.Parent then
			spin5Lbl.Text = (av >= 5) and "QUAY x5" or (formatNum((5 - av) * SPIN_COIN_COST) .. " Xu")
		end
		if spin10Lbl.Parent then
			spin10Lbl.Text = (av >= 10) and "QUAY x10" or (formatNum((10 - av) * SPIN_COIN_COST) .. " Xu")
		end
	end
	refreshSpinBtnLabels()

	local function runSpin(times)
		if wheelSpinning then return end
		updateFreeSpinsTick()
		local avail = state.Spins + state.FreeSpins
		local needSpins = math.max(0, times - avail)
		local coinCost = needSpins * SPIN_COIN_COST
		if coinCost > 0 and state.Coins < coinCost then
			resultLbl.Text = "Hết lượt quay! Cần " .. formatNum(coinCost) .. " Xu để quay x" .. tostring(times)
			resultLbl.TextColor3 = THEME.TextRed
			return
		end
		wheelSpinning = true
		local useSpins = math.min(avail, times)
		local useFree = math.min(state.FreeSpins, useSpins)
		if useFree > 0 then
			local wasFull = (state.FreeSpins >= FREE_SPIN_MAX)
			state.FreeSpins -= useFree
			if wasFull and state.FreeSpins < FREE_SPIN_MAX then
				state.NextFreeSpinUnix = os.time() + FREE_SPIN_INTERVAL
			end
		end
		local usePaid = useSpins - useFree
		if usePaid > 0 then
			state.Spins = math.max(0, state.Spins - usePaid)
		end
		if coinCost > 0 then
			state.Coins = math.max(0, state.Coins - coinCost)
			updateTopStats()
		end

		spinsLbl.Text = "Lượt quay: " .. formatNum(state.Spins + state.FreeSpins)
		spin1Lbl.Text = "QUAY..."
		spin5Lbl.Text = "..."
		spin10Lbl.Text = "..."
		resultLbl.Text = (times > 1) and ("Đang quay x" .. tostring(times) .. "...") or "Chúc may mắn..."
		resultLbl.TextColor3 = THEME.TextGold
		refreshNotifDots()
		saveData()

		local totalW = 0
		for _, s in ipairs(WHEEL_SLOTS) do totalW += s.Weight end
		local sumC, sumG, sumR, sumExp = 0, 0, 0, 0
		local wonSkins = {}
		local bestIdx, bestRank = 1, 0
		for _ = 1, times do
			local roll = math.random(1, totalW)
			local acc, pIdx = 0, 1
			for idx, s in ipairs(WHEEL_SLOTS) do
				acc += s.Weight
				if roll <= acc then pIdx = idx break end
			end
			local pr = WHEEL_SLOTS[pIdx]
			local rank = (pr.Kind == "Skin" and 99999) or (pr.Kind == "Rubies" and (1000 + pr.Amount)) or (pr.Kind == "Gems" and (100 + pr.Amount)) or (pr.Kind == "Exp" and (80 + pr.Amount)) or pr.Amount
			if rank >= bestRank then
				bestRank = rank
				bestIdx = pIdx
			end
			if pr.Kind == "Coins" then sumC += pr.Amount
			elseif pr.Kind == "Gems" then sumG += pr.Amount
			elseif pr.Kind == "Rubies" then sumR += pr.Amount
			elseif pr.Kind == "Exp" then sumExp += pr.Amount
			elseif pr.Kind == "Skin" then
				if not state.OwnedSkins[pr.SkinId] then
					state.OwnedSkins[pr.SkinId] = true
					local skObj = getSkinById(pr.SkinId)
					table.insert(wonSkins, skObj and skObj.Name or pr.Label)
				else
					if pr.DupKind == "Gems" then sumG += (pr.DupAmount or 300)
					elseif pr.DupKind == "Rubies" then sumR += (pr.DupAmount or 15) end
				end
			end
		end

		local targetAngle = -((bestIdx - 1) * 45)
		local finalRot = (math.floor(disc.Rotation / 360) * 360) + (360 * (times > 1 and 6 or 5)) + targetAngle
		local dur = (times > 1) and 2.5 or 3.0

		local tw = TweenService:Create(
			disc,
			TweenInfo.new(dur, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Rotation = finalRot }
		)
		tw:Play()
		tw.Completed:Connect(function()
			wheelSpinning = false
			state.Coins  += sumC
			state.Gems   += sumG
			state.Rubies += sumR
			if sumExp > 0 then addExp(sumExp) end
			updateTopStats()
			saveData()
			local parts = {}
			for _, skName in ipairs(wonSkins) do table.insert(parts, "SKIN " .. skName) end
			if sumC > 0 then table.insert(parts, "+" .. formatNum(sumC) .. " Xu") end
			if sumExp > 0 then table.insert(parts, "+" .. formatNum(sumExp) .. " EXP") end
			if sumG > 0 then table.insert(parts, "+" .. formatNum(sumG) .. " KC") end
			if sumR > 0 then table.insert(parts, "+" .. formatNum(sumR) .. " HN") end
			local summary = table.concat(parts, " • ")
			local gotJackpot = (#wonSkins > 0)
			if resultLbl.Parent then
				resultLbl.Text = (gotJackpot and "NỔ HŨ SKIN! " or ((times > 1) and ("QUAY x" .. tostring(times) .. ": ") or "TRÚNG: ")) .. summary
				resultLbl.TextColor3 = gotJackpot and Color3.fromRGB(255, 224, 76) or ((sumR > 0) and THEME.TextRuby or THEME.TextGreen)
			end
			showToast("Vòng quay x" .. tostring(times) .. ": " .. summary, gotJackpot and THEME.TextGold or ((sumR > 0) and THEME.TextRuby or THEME.TextGreen), 3.4)

			-- Tu dong doi sang Skin Than Bi tiep theo cho lan quay ke tiep!
			wheelSkinToggle = (wheelSkinToggle % #WHEEL_SKIN_POOL) + 1
			local nextPool = WHEEL_SKIN_POOL[wheelSkinToggle]
			WHEEL_SLOTS[1].SkinId = nextPool.SkinId
			WHEEL_SLOTS[1].Label = nextPool.Label
			WHEEL_SLOTS[1].FullName = nextPool.FullName
			WHEEL_SLOTS[1].Color = nextPool.Color
			WHEEL_SLOTS[1].DupKind = nextPool.DupKind
			WHEEL_SLOTS[1].DupAmount = nextPool.DupAmount
			for _, ray in ipairs(skinSlotRays) do
				if ray and ray.Parent then ray.BackgroundColor3 = nextPool.Color end
			end
			if skinSlotLbl and skinSlotLbl.Parent then skinSlotLbl.Text = nextPool.Label end
			if skinHeadWrap and skinHeadWrap.Parent then
				for _, ch in ipairs(skinHeadWrap:GetChildren()) do ch:Destroy() end
				local nh = GFX.buildCartoonHead(skinHeadWrap, 22, getSkinById(nextPool.SkinId))
				nh.Position = UDim2.fromScale(0.5, 0.5)
				nh.ZIndex = 40
				for _, d in ipairs(nh:GetDescendants()) do
					if d:IsA("GuiObject") then d.ZIndex = math.max(d.ZIndex, 40) end
				end
			end
			for sIdx, st in pairs(skinRateStrokes) do
				if st and st.Parent then
					local isAct = (sIdx == wheelSkinToggle)
					st.Color = isAct and Color3.fromRGB(255, 214, 72) or Color3.fromRGB(142, 92, 214)
					st.Thickness = isAct and 1.5 or 1
				end
			end
			refreshSpinBtnLabels()
		end)
	end

	spin1Btn.MouseButton1Click:Connect(function() runSpin(1) end)
	spin5Btn.MouseButton1Click:Connect(function() runSpin(5) end)
	spin10Btn.MouseButton1Click:Connect(function() runSpin(10) end)
end

-- POPUP QUA TANG CAP DO (BAM VAO KHUNG LV TREN THANH DAU TRANG)
local function openLevelRewards()
	openModal("Levels", "QUÀ TĂNG CẤP  •  CẤP " .. tostring(state.Level) .. "/" .. tostring(MAX_LEVEL), false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = UI.modalBody

	for _, m in ipairs(LEVEL_REWARDS) do
		local key = tostring(m.Level)
		local claimed = (state.ClaimedLevels[key] == true)
		local unlocked = (state.Level >= m.Level)
		local canClaim = unlocked and not claimed

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -2, 0, 56)
		row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
		row.BorderSizePixel = 0
		row.ZIndex = 33
		row.Parent = UI.modalBody
		addCorner(row, 10)
		addStroke(row, canClaim and THEME.TextGreen or Color3.fromRGB(68, 76, 118), canClaim and 2 or 1.5)

		local lvPill = Instance.new("Frame")
		lvPill.Size = UDim2.fromOffset(66, 34)
		lvPill.Position = UDim2.fromOffset(10, 11)
		lvPill.BackgroundColor3 = unlocked and Color3.fromRGB(116, 62, 198) or Color3.fromRGB(36, 40, 66)
		lvPill.BorderSizePixel = 0
		lvPill.ZIndex = 34
		lvPill.Parent = row
		addCorner(lvPill, 8)
		addStroke(lvPill, THEME.Outline, 1.5)

		local lvTxt = Instance.new("TextLabel")
		lvTxt.Size = UDim2.fromScale(1, 1)
		lvTxt.BackgroundTransparency = 1
		lvTxt.Text = "Cấp " .. tostring(m.Level)
		lvTxt.TextColor3 = THEME.TextGold
		lvTxt.Font = THEME.FontHead
		lvTxt.TextSize = 12
		lvTxt.ZIndex = 35
		lvTxt.Parent = lvPill

		local dLbl = Instance.new("TextLabel")
		dLbl.Size = UDim2.fromOffset(320, 44)
		dLbl.Position = UDim2.fromOffset(86, 6)
		dLbl.BackgroundTransparency = 1
		dLbl.Text = m.Desc
		dLbl.TextColor3 = m.SkinId and THEME.TextGold or THEME.TextMain
		dLbl.Font = m.SkinId and THEME.FontHead or THEME.FontBody
		dLbl.TextSize = 13
		dLbl.TextXAlignment = Enum.TextXAlignment.Left
		dLbl.TextWrapped = true
		dLbl.ZIndex = 34
		dLbl.Parent = row

		local btnText = claimed and "ĐÃ NHẬN" or (canClaim and "NHẬN QUÀ" or "CHƯA ĐẠT")
		local cBtn = makeArcadeBtn(
			row, btnText,
			UDim2.fromOffset(124, 36), UDim2.new(1, -134, 0, 10),
			canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(76, 86, 116),
			canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(52, 58, 82),
			9,
			{ TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
		)
		cBtn.MouseButton1Click:Connect(function()
			if not canClaim then return end
			state.ClaimedLevels[key] = true
			if m.Coins then state.Coins += m.Coins end
			if m.Gems then state.Gems += m.Gems end
			if m.Rubies then state.Rubies += m.Rubies end
			if m.Spins then state.Spins += m.Spins end
			if m.SkinId then
				if state.OwnedSkins[m.SkinId] then
					if m.AltCoins then state.Coins += m.AltCoins end
					if m.AltGems then state.Gems += m.AltGems end
					if m.AltRubies then state.Rubies += m.AltRubies end
				else
					state.OwnedSkins[m.SkinId] = true
				end
			end
			updateTopStats()
			saveData()
			openLevelRewards()
		end)
	end
end

local activeGiftTab = "Online"

local function openGift()
	local titleStr = (activeGiftTab == "Daily")
		and ("ĐIỂM DANH 7 NGÀY  •  NGÀY " .. tostring(state.DailyDay) .. "/7")
		or ("QUÀ ONLINE  •  " .. formatMMSS(state.OnlineSeconds))
	openModal("Gift", titleStr, false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = UI.modalBody

	-- THANH CHUYEN TAB: QUA ONLINE / DIEM DANH 7 NGAY
	local tabRow = Instance.new("Frame")
	tabRow.Size = UDim2.new(1, -2, 0, 38)
	tabRow.BackgroundTransparency = 1
	tabRow.ZIndex = 33
	tabRow.Parent = UI.modalBody

	local onlineTabBtn = makeArcadeBtn(
		tabRow, "QUÀ ONLINE",
		UDim2.new(0.49, 0, 0, 34), UDim2.fromOffset(0, 2),
		(activeGiftTab == "Online") and Color3.fromRGB(168, 62, 214) or Color3.fromRGB(48, 54, 86),
		(activeGiftTab == "Online") and Color3.fromRGB(108, 32, 168) or Color3.fromRGB(30, 34, 58),
		10, { TextSize = 12, ZIndex = 35, Depth = 3, Stroke = 1.8 }
	)
	local dailyTabBtn = makeArcadeBtn(
		tabRow, canClaimDailyToday() and "ĐIỂM DANH 7 NGÀY • MỚI" or "ĐIỂM DANH 7 NGÀY",
		UDim2.new(0.49, 0, 0, 34), UDim2.new(0.51, 0, 0, 2),
		(activeGiftTab == "Daily") and Color3.fromRGB(168, 62, 214) or Color3.fromRGB(48, 54, 86),
		(activeGiftTab == "Daily") and Color3.fromRGB(108, 32, 168) or Color3.fromRGB(30, 34, 58),
		10, { TextSize = 12, ZIndex = 35, Depth = 3, Stroke = 1.8 }
	)
	onlineTabBtn.MouseButton1Click:Connect(function()
		activeGiftTab = "Online"
		openGift()
	end)
	dailyTabBtn.MouseButton1Click:Connect(function()
		activeGiftTab = "Daily"
		openGift()
	end)

	if activeGiftTab == "Daily" then
		local today = getTodayKey()
		local claimedToday = (state.LastDailyDate == today)
		local nextDay = (state.DailyDay % 7) + 1

		for _, d in ipairs(DAILY_REWARDS) do
			local isDone = (state.DailyDay >= d.Day) and not (state.DailyDay == 7 and not claimedToday)
			local canClaim = (not claimedToday) and (d.Day == nextDay)

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -2, 0, 56)
			row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
			row.BorderSizePixel = 0
			row.ZIndex = 33
			row.Parent = UI.modalBody
			addCorner(row, 10)
			addStroke(row, canClaim and THEME.TextGreen or (d.SkinId and THEME.TextGold or Color3.fromRGB(68, 76, 118)), canClaim and 2.2 or 1.5)

			local dPill = Instance.new("Frame")
			dPill.Size = UDim2.fromOffset(74, 34)
			dPill.Position = UDim2.fromOffset(10, 11)
			dPill.BackgroundColor3 = isDone and Color3.fromRGB(42, 148, 76) or (canClaim and Color3.fromRGB(178, 126, 32) or Color3.fromRGB(36, 40, 66))
			dPill.BorderSizePixel = 0
			dPill.ZIndex = 34
			dPill.Parent = row
			addCorner(dPill, 8)
			addStroke(dPill, THEME.Outline, 1.5)

			local dTxt = Instance.new("TextLabel")
			dTxt.Size = UDim2.fromScale(1, 1)
			dTxt.BackgroundTransparency = 1
			dTxt.Text = "Ngày " .. tostring(d.Day)
			dTxt.TextColor3 = THEME.TextGold
			dTxt.Font = THEME.FontHead
			dTxt.TextSize = 12
			dTxt.ZIndex = 35
			dTxt.Parent = dPill

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.fromOffset(312, 44)
			descLbl.Position = UDim2.fromOffset(92, 6)
			descLbl.BackgroundTransparency = 1
			descLbl.Text = d.Desc
			descLbl.TextColor3 = d.SkinId and THEME.TextGold or ((d.Rubies > 0) and THEME.TextRuby or THEME.TextMain)
			descLbl.Font = THEME.FontHead
			descLbl.TextSize = 12
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextWrapped = true
			descLbl.ZIndex = 34
			descLbl.Parent = row

			local btnText = isDone and "ĐÃ NHẬN" or (canClaim and "ĐIỂM DANH" or "CHƯA TỚI")
			local cBtn = makeArcadeBtn(
				row, btnText,
				UDim2.fromOffset(124, 36), UDim2.new(1, -134, 0, 10),
				canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(76, 86, 116),
				canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(52, 58, 82),
				9, { TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
			)
			cBtn.MouseButton1Click:Connect(function()
				if not canClaim then return end
				state.DailyDay = d.Day
				state.LastDailyDate = today
				state.Coins  += (d.Coins or 0)
				state.Gems   += (d.Gems or 0)
				state.Rubies += (d.Rubies or 0)
				state.Spins  += (d.Spins or 0)
				if d.SkinId then
					if state.OwnedSkins[d.SkinId] then
						state.Coins += (d.AltCoins or 0)
					else
						state.OwnedSkins[d.SkinId] = true
					end
				end
				updateTopStats()
				saveData()
				showToast("Điểm danh Ngày " .. tostring(d.Day) .. ": " .. d.Desc, THEME.TextGreen, 3.2)
				openGift()
			end)
		end
		return
	end

	local allClaimed = true
	for _, r in ipairs(ONLINE_REWARDS) do
		local claimed = (state.ClaimedOnline[r.Id] == true)
		if not claimed then allClaimed = false end
		local ready = (state.OnlineSeconds >= r.Secs)
		local canClaim = ready and not claimed

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -2, 0, 56)
		row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
		row.BorderSizePixel = 0
		row.ZIndex = 33
		row.Parent = UI.modalBody
		addCorner(row, 10)
		addStroke(row, canClaim and THEME.TextGreen or Color3.fromRGB(68, 76, 118), canClaim and 2 or 1.5)

		local tPill = Instance.new("Frame")
		tPill.Size = UDim2.fromOffset(74, 34)
		tPill.Position = UDim2.fromOffset(10, 11)
		tPill.BackgroundColor3 = ready and Color3.fromRGB(168, 56, 132) or Color3.fromRGB(36, 40, 66)
		tPill.BorderSizePixel = 0
		tPill.ZIndex = 34
		tPill.Parent = row
		addCorner(tPill, 8)
		addStroke(tPill, THEME.Outline, 1.5)

		local tTxt = Instance.new("TextLabel")
		tTxt.Size = UDim2.fromScale(1, 1)
		tTxt.BackgroundTransparency = 1
		tTxt.Text = r.Label
		tTxt.TextColor3 = THEME.TextGold
		tTxt.Font = THEME.FontHead
		tTxt.TextSize = 12
		tTxt.ZIndex = 35
		tTxt.Parent = tPill

		local dLbl = Instance.new("TextLabel")
		dLbl.Size = UDim2.fromOffset(312, 44)
		dLbl.Position = UDim2.fromOffset(92, 6)
		dLbl.BackgroundTransparency = 1
		dLbl.Text = r.Desc
		dLbl.TextColor3 = r.SkinId and THEME.TextGold or ((r.Rubies > 0) and THEME.TextRuby or THEME.TextMain)
		dLbl.Font = THEME.FontHead
		dLbl.TextSize = 12
		dLbl.TextXAlignment = Enum.TextXAlignment.Left
		dLbl.TextWrapped = true
		dLbl.ZIndex = 34
		dLbl.Parent = row

		local remain = math.max(0, r.Secs - state.OnlineSeconds)
		local btnText = claimed and "ĐÃ NHẬN" or (canClaim and "NHẬN QUÀ" or formatMMSS(remain))
		local cBtn = makeArcadeBtn(
			row, btnText,
			UDim2.fromOffset(124, 36), UDim2.new(1, -134, 0, 10),
			canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(76, 86, 116),
			canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(52, 58, 82),
			9,
			{ TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
		)
		cBtn.MouseButton1Click:Connect(function()
			if not canClaim then return end
			state.ClaimedOnline[r.Id] = true
			state.Coins  += r.Coins
			state.Gems   += r.Gems
			state.Rubies += r.Rubies
			state.Spins  += r.Spins
			if r.SkinId then
				if state.OwnedSkins[r.SkinId] then
					state.Gems += (r.AltGems or 0)
				else
					state.OwnedSkins[r.SkinId] = true
				end
			end
			updateTopStats()
			saveData()
			showToast("Nhận quà Online " .. r.Label .. ": " .. r.Desc, THEME.TextGreen, 3.0)
			openGift()
		end)
	end

	if allClaimed then
		local refRow = Instance.new("Frame")
		refRow.Size = UDim2.new(1, -2, 0, 50)
		refRow.BackgroundColor3 = Color3.fromRGB(26, 32, 58)
		refRow.BorderSizePixel = 0
		refRow.ZIndex = 33
		refRow.Parent = UI.modalBody
		addCorner(refRow, 10)

		local rBtn = makeArcadeBtn(
			refRow, "LÀM MỚI CHUỖI QUÀ ONLINE",
			UDim2.fromOffset(260, 36), UDim2.new(0.5, -130, 0.5, -18),
			Color3.fromRGB(196, 62, 146), Color3.fromRGB(132, 30, 96), 10,
			{ TextSize = 12, ZIndex = 35, Depth = 3 }
		)
		rBtn.MouseButton1Click:Connect(function()
			state.OnlineSeconds = 0
			state.ClaimedOnline = {}
			saveData()
			refreshNotifDots()
			openGift()
		end)
	end
end

-- POPUP 8 NHIEM VU (CO THUONG LUOT QUAY + BIEU TUONG TIEN TE VECTOR)
local function openQuests()
	openModal("Quests", "NHIỆM VỤ NHẬN THƯỞNG", false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = UI.modalBody

	local allClaimed = true
	for _, q in ipairs(state.Quests) do
		if not q.Claimed then allClaimed = false end
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -2, 0, 58)
		row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
		row.BorderSizePixel = 0
		row.ZIndex = 33
		row.Parent = UI.modalBody
		addCorner(row, 10)
		addStroke(row, Color3.fromRGB(68, 76, 118), 1.6)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.fromOffset(370, 22)
		title.Position = UDim2.fromOffset(12, 6)
		title.BackgroundTransparency = 1
		title.Text = q.Title .. "  •  " .. math.min(q.Progress, q.Goal) .. "/" .. q.Goal .. "  •  +" .. tostring(q.Spins or 1) .. " Quay"
		title.TextColor3 = THEME.TextMain
		title.Font = THEME.FontBody
		title.TextSize = 12
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 34
		title.Parent = row

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.fromOffset(356, 10)
		barBg.Position = UDim2.fromOffset(12, 36)
		barBg.BackgroundColor3 = Color3.fromRGB(16, 18, 34)
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 34
		barBg.Parent = row
		addCorner(barBg, 5)
		addStroke(barBg, THEME.Outline, 1.2)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(math.clamp(q.Progress / q.Goal, 0, 1), 1)
		barFill.BackgroundColor3 = Color3.fromRGB(64, 190, 102)
		barFill.BorderSizePixel = 0
		barFill.ZIndex = 35
		barFill.Parent = barBg
		addCorner(barFill, 5)

		local canClaim = (q.Progress >= q.Goal) and not q.Claimed
		local btnText = q.Claimed and "ĐÃ NHẬN" or (canClaim and ("+" .. formatNum(q.Reward)) or formatNum(q.Reward))
		local btnOpts = { TextSize = 12, ZIndex = 35, Depth = 3, Stroke = 1.8 }
		if not q.Claimed then
			btnOpts.LabelPos = UDim2.fromOffset(14, 0)
			btnOpts.LabelSize = UDim2.new(1, -18, 1, 0)
		end
		local cBtn, _, cFace = makeArcadeBtn(
			row, btnText,
			UDim2.fromOffset(148, 38), UDim2.new(1, -158, 0, 10),
			canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(76, 86, 116),
			canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(52, 58, 82),
			9, btnOpts
		)
		if not q.Claimed then
			GFX.makeCurrencyIcon(cFace, q.Currency, 17, UDim2.new(0, 22, 0.5, 0), Vector2.new(0, 0.5), 38)
		end

		cBtn.MouseButton1Click:Connect(function()
			if not canClaim then return end
			q.Claimed = true
			if q.Currency == "Gems" then
				state.Gems += q.Reward
			elseif q.Currency == "Rubies" then
				state.Rubies += q.Reward
			else
				state.Coins += q.Reward
			end
			state.Spins += (q.Spins or 1)
			addExp(45)
			openQuests()
		end)
	end

	if allClaimed then
		local refreshRow = Instance.new("Frame")
		refreshRow.Size = UDim2.new(1, -2, 0, 50)
		refreshRow.BackgroundColor3 = Color3.fromRGB(26, 32, 58)
		refreshRow.BorderSizePixel = 0
		refreshRow.ZIndex = 33
		refreshRow.Parent = UI.modalBody
		addCorner(refreshRow, 10)

		local rBtn = makeArcadeBtn(
			refreshRow, "LÀM MỚI BỘ NHIỆM VỤ",
			UDim2.fromOffset(260, 36), UDim2.new(0.5, -130, 0.5, -18),
			Color3.fromRGB(154, 82, 214), Color3.fromRGB(100, 38, 172), 10,
			{ TextSize = 12, ZIndex = 35, Depth = 3 }
		)
		rBtn.MouseButton1Click:Connect(function()
			state.Quests = createDefaultQuests()
			saveData()
			refreshNotifDots()
			openQuests()
		end)
	end
end

-- Forward declaration for layout updater
local applyGameLayout = nil

local openSettings

-- POPUP THONG BAO DANH SACH TAT CA CODE CONG KHAI (TRU CODE ADMIN)
local function openCodeList()
	openModal("CodeList", "DANH SÁCH MÃ QUÀ TẶNG", false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = UI.modalBody

	local topRow = Instance.new("Frame")
	topRow.Size = UDim2.new(1, -2, 0, 38)
	topRow.BackgroundTransparency = 1
	topRow.ZIndex = 33
	topRow.Parent = UI.modalBody

	local tipTxt = Instance.new("TextLabel")
	tipTxt.Size = UDim2.new(1, -156, 1, 0)
	tipTxt.Position = UDim2.fromOffset(4, 0)
	tipTxt.BackgroundTransparency = 1
	tipTxt.Text = "Bấm SAO CHÉP rồi dán vào ô nhập mã trong Cài Đặt"
	tipTxt.TextColor3 = THEME.TextMuted
	tipTxt.Font = THEME.FontBody
	tipTxt.TextSize = 12
	tipTxt.TextXAlignment = Enum.TextXAlignment.Left
	tipTxt.ZIndex = 34
	tipTxt.Parent = topRow

	local backBtn = makeArcadeBtn(
		topRow, "QUAY LẠI",
		UDim2.fromOffset(132, 32), UDim2.new(1, -134, 0, 3),
		Color3.fromRGB(148, 72, 214), Color3.fromRGB(92, 34, 168), 9,
		{ TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
	)
	backBtn.MouseButton1Click:Connect(function()
		openSettings()
	end)

	for _, codeKey in ipairs(PUBLIC_CODE_ORDER) do
		local reward = GIFT_CODES[codeKey]
		if reward and not reward.IsAdmin then
			local used = (state.UsedCodes[codeKey] == true)
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -2, 0, 56)
			row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
			row.BorderSizePixel = 0
			row.ZIndex = 33
			row.Parent = UI.modalBody
			addCorner(row, 10)
			addStroke(row, used and Color3.fromRGB(64, 72, 108) or (reward.SkinId and THEME.TextGold or Color3.fromRGB(78, 138, 214)), used and 1.4 or 1.8)

			local cPill = Instance.new("Frame")
			cPill.Size = UDim2.fromOffset(128, 34)
			cPill.Position = UDim2.fromOffset(10, 11)
			cPill.BackgroundColor3 = used and Color3.fromRGB(36, 40, 64) or (reward.SkinId and Color3.fromRGB(134, 62, 198) or Color3.fromRGB(28, 92, 178))
			cPill.BorderSizePixel = 0
			cPill.ZIndex = 34
			cPill.Parent = row
			addCorner(cPill, 8)
			addStroke(cPill, THEME.Outline, 1.5)

			local cTxt = Instance.new("TextLabel")
			cTxt.Size = UDim2.new(1, -8, 1, 0)
			cTxt.Position = UDim2.fromOffset(4, 0)
			cTxt.BackgroundTransparency = 1
			cTxt.Text = codeKey
			cTxt.TextColor3 = used and THEME.TextMuted or THEME.TextGold
			cTxt.Font = THEME.FontHead
			cTxt.TextSize = 11
			cTxt.TextTruncate = Enum.TextTruncate.AtEnd
			cTxt.ZIndex = 35
			cTxt.Parent = cPill
			addTextOutline(cTxt, 1.2, THEME.Outline)

			local dLbl = Instance.new("TextLabel")
			dLbl.Size = UDim2.fromOffset(274, 44)
			dLbl.Position = UDim2.fromOffset(146, 6)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = reward.Desc
			dLbl.TextColor3 = reward.SkinId and THEME.TextGold or THEME.TextMain
			dLbl.Font = THEME.FontBody
			dLbl.TextSize = 11
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.TextWrapped = true
			dLbl.ZIndex = 34
			dLbl.Parent = row

			local copyBtn, copyLbl = makeArcadeBtn(
				row, "SAO CHÉP",
				UDim2.fromOffset(110, 34), UDim2.new(1, -120, 0, 11),
				Color3.fromRGB(48, 156, 218), Color3.fromRGB(26, 92, 182),
				9, { TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
			)
			copyBtn.MouseButton1Click:Connect(function()
				if typeof(setclipboard) == "function" then
					pcall(setclipboard, codeKey)
				elseif typeof(toclipboard) == "function" then
					pcall(toclipboard, codeKey)
				end
				copyLbl.Text = "ĐÃ CHÉP"
				showToast("Đã sao chép mã: " .. codeKey, THEME.TextBlue, 2.5)
				task.delay(1.1, function()
					if copyLbl and copyLbl.Parent then copyLbl.Text = "SAO CHÉP" end
				end)
			end)
		end
	end
end

-- POPUP CAI DAT (CO NHAP GIFTCODE + NUT ? XEM CODE + CHE DO TAY TRAI / TAY PHAI + FULL MAN HINH)
local openUpgrades
openUpgrades = function()
	openModal("Upgrades", "NÂNG CẤP KỸ NĂNG  •  MAX LV." .. SKILL_MAX_LV, false)

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 8)
	lay.Parent = UI.modalBody

	for _, sk in ipairs(SKILL_UPGRADES) do
		local lv = getSkillLevel(sk.Id)
		local isMax = (lv >= SKILL_MAX_LV)
		local curDur = getSkillDuration(sk.Id)
		local nextDur = curDur + 3
		local cost = (not isMax) and (sk.Costs[lv + 1] or 100) or 0
		local isRuby = (sk.Currency == "Rubies")

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 68)
		card.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
		card.BorderSizePixel = 0
		card.ZIndex = 33
		card.Parent = UI.modalBody
		addCorner(card, 12)
		addStroke(card, isMax and THEME.TextGreen or sk.Color, 1.8)

		local badge = Instance.new("Frame")
		badge.Size = UDim2.fromOffset(44, 44)
		badge.Position = UDim2.fromOffset(10, 12)
		badge.BackgroundColor3 = sk.Color
		badge.BorderSizePixel = 0
		badge.ZIndex = 34
		badge.Parent = card
		addCorner(badge, 12)
		addStroke(badge, THEME.Outline, 2)

		local lvBadge = Instance.new("TextLabel")
		lvBadge.Size = UDim2.fromScale(1, 1)
		lvBadge.BackgroundTransparency = 1
		lvBadge.Text = "Lv." .. lv
		lvBadge.TextColor3 = THEME.TextMain
		lvBadge.Font = THEME.FontHead
		lvBadge.TextSize = 13
		lvBadge.ZIndex = 35
		lvBadge.Parent = badge
		addTextOutline(lvBadge, 1.8, THEME.Outline)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -210, 0, 20)
		title.Position = UDim2.fromOffset(64, 6)
		title.BackgroundTransparency = 1
		title.Text = sk.Name .. "  (" .. lv .. "/" .. SKILL_MAX_LV .. ")"
		title.TextColor3 = sk.Color
		title.Font = THEME.FontHead
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 34
		title.Parent = card
		addTextOutline(title, 1.4, THEME.Outline)

		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -210, 0, 16)
		info.Position = UDim2.fromOffset(64, 26)
		info.BackgroundTransparency = 1
		info.Text = isMax and ("Thời gian: " .. curDur .. " giây (ĐÃ TỐI ĐA)") or ("Thời gian: " .. curDur .. "s  ->  " .. nextDur .. "s (+3s)")
		info.TextColor3 = THEME.TextMain
		info.Font = THEME.FontBody
		info.TextSize = 11
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.ZIndex = 34
		info.Parent = card

		-- Thanh tien do cap do
		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -214, 0, 10)
		barBg.Position = UDim2.fromOffset(64, 48)
		barBg.BackgroundColor3 = Color3.fromRGB(16, 20, 36)
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 34
		barBg.Parent = card
		addCorner(barBg, 5)
		addStroke(barBg, THEME.Outline, 1.2)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(math.clamp(lv / SKILL_MAX_LV, 0, 1), 1)
		barFill.BackgroundColor3 = isMax and THEME.TextGreen or sk.Color
		barFill.BorderSizePixel = 0
		barFill.ZIndex = 35
		barFill.Parent = barBg
		addCorner(barFill, 5)

		-- Nut Nang Cap (Kim Cuong hoac Hong Ngoc)
		local btnTxt = isMax and "MAX LV.10" or (formatNum(cost) .. (isRuby and " HN" or " KC"))
		local cTop = isMax and Color3.fromRGB(58, 134, 78) or (isRuby and Color3.fromRGB(196, 62, 224) or Color3.fromRGB(48, 162, 224))
		local cBot = isMax and Color3.fromRGB(36, 94, 52) or (isRuby and Color3.fromRGB(128, 28, 174) or Color3.fromRGB(24, 92, 178))
		local uBtn, _, uFace = makeArcadeBtn(
			card, btnTxt,
			UDim2.fromOffset(132, 38), UDim2.new(1, -142, 0.5, -19),
			cTop, cBot, 10,
			{ TextSize = 12, ZIndex = 35, Depth = 3, LabelPos = isMax and UDim2.new() or UDim2.fromOffset(12, 0), LabelSize = isMax and UDim2.fromScale(1, 1) or UDim2.new(1, -14, 1, 0) }
		)
		if not isMax then
			if isRuby then
				GFX.makeCartoonRuby(uFace, 16, UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5), 37)
			else
				GFX.makeCartoonGem(uFace, 16, UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5), 37)
			end
		end
		uBtn.MouseButton1Click:Connect(function()
			if isMax then return end
			if isRuby then
				if state.Rubies < cost then
					showToast("Không đủ Hồng Ngọc! Cần " .. formatNum(cost) .. " HN", THEME.TextRed, 2.2)
					return
				end
				state.Rubies -= cost
			else
				if state.Gems < cost then
					showToast("Không đủ Kim Cương! Cần " .. formatNum(cost) .. " KC", THEME.TextRed, 2.2)
					return
				end
				state.Gems -= cost
			end
			state.SkillUpgrades[sk.Id] = lv + 1
			updateTopStats()
			saveData()
			openUpgrades()
		end)
	end
end

openSettings = function()
	openModal("Settings", "CÀI ĐẶT", false)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = UI.modalBody

	-- O NHAP GIFTCODE
	local codeCard = Instance.new("Frame")
	codeCard.Size = UDim2.new(1, -2, 0, 96)
	codeCard.BackgroundColor3 = Color3.fromRGB(28, 32, 60)
	codeCard.BorderSizePixel = 0
	codeCard.ZIndex = 33
	codeCard.Parent = UI.modalBody
	addCorner(codeCard, 10)
	addStroke(codeCard, Color3.fromRGB(118, 76, 206), 1.6)

	local codeTitle = Instance.new("TextLabel")
	codeTitle.Size = UDim2.new(1, -20, 0, 18)
	codeTitle.Position = UDim2.fromOffset(12, 6)
	codeTitle.BackgroundTransparency = 1
	codeTitle.Text = "Nhập mã quà tặng"
	codeTitle.TextColor3 = THEME.TextGold
	codeTitle.Font = THEME.FontHead
	codeTitle.TextSize = 12
	codeTitle.TextXAlignment = Enum.TextXAlignment.Left
	codeTitle.ZIndex = 34
	codeTitle.Parent = codeCard

	local codeBox = Instance.new("TextBox")
	codeBox.Size = UDim2.new(1, -198, 0, 34)
	codeBox.Position = UDim2.fromOffset(12, 28)
	codeBox.BackgroundColor3 = Color3.fromRGB(16, 18, 34)
	codeBox.BorderSizePixel = 0
	codeBox.PlaceholderText = "Nhập mã tại đây..."
	codeBox.PlaceholderColor3 = THEME.TextMuted
	codeBox.Text = ""
	codeBox.TextColor3 = THEME.TextMain
	codeBox.Font = THEME.FontHead
	codeBox.TextSize = 13
	codeBox.ClearTextOnFocus = false
	codeBox.ZIndex = 34
	codeBox.Parent = codeCard
	addCorner(codeBox, 8)
	addStroke(codeBox, Color3.fromRGB(72, 82, 128), 1.4)

	local codeStatusLbl = Instance.new("TextLabel")
	codeStatusLbl.Size = UDim2.new(1, -24, 0, 26)
	codeStatusLbl.Position = UDim2.fromOffset(12, 66)
	codeStatusLbl.BackgroundTransparency = 1
	codeStatusLbl.Text = "Bấm nút ? để xem danh sách mã quà tặng"
	codeStatusLbl.TextColor3 = THEME.TextMuted
	codeStatusLbl.Font = THEME.FontBody
	codeStatusLbl.TextSize = 11
	codeStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	codeStatusLbl.TextWrapped = true
	codeStatusLbl.ZIndex = 34
	codeStatusLbl.Parent = codeCard

	-- Nut ? mau xanh duong bong 3D mo bang thong bao danh sach code
	local helpCodeBtn = makeArcadeBtn(
		codeCard, "?",
		UDim2.fromOffset(36, 36), UDim2.new(1, -178, 0, 27),
		Color3.fromRGB(36, 182, 234), Color3.fromRGB(16, 86, 208), 11,
		{ TextSize = 18, ZIndex = 35, Depth = 3, Stroke = 2.2, TextStroke = 2.0 }
	)
	helpCodeBtn.MouseButton1Click:Connect(function()
		openCodeList()
	end)

	local redeemBtn = makeArcadeBtn(
		codeCard, "NHẬN CODE",
		UDim2.fromOffset(124, 36), UDim2.new(1, -136, 0, 27),
		Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 9,
		{ TextSize = 12, ZIndex = 35, Depth = 3, Stroke = 1.8 }
	)
	redeemBtn.MouseButton1Click:Connect(function()
		local rawCode = string.upper(string.gsub(codeBox.Text or "", "%s+", ""))
		if rawCode == "" then
			codeStatusLbl.Text = "Vui lòng nhập mã quà tặng"
			codeStatusLbl.TextColor3 = THEME.TextRed
			showToast("Vui lòng nhập mã quà tặng!", THEME.TextRed, 2.5)
			return
		end
		local reward = GIFT_CODES[rawCode]
		if not reward then
			codeStatusLbl.Text = "Mã không tồn tại hoặc sai chính tả"
			codeStatusLbl.TextColor3 = THEME.TextRed
			showToast("Mã không hợp lệ: " .. rawCode, THEME.TextRed, 2.5)
			return
		end
		if state.UsedCodes[rawCode] then
			codeStatusLbl.Text = "Bạn đã sử dụng mã này rồi"
			codeStatusLbl.TextColor3 = THEME.TextRed
			showToast("Bạn đã dùng mã " .. rawCode .. " rồi!", THEME.TextRed, 2.5)
			return
		end
		if reward.IsAdmin then
			state.Coins  = math.max(state.Coins, reward.Coins)
			state.Gems   = math.max(state.Gems, reward.Gems)
			state.Rubies = math.max(state.Rubies, reward.Rubies)
			state.Spins  = math.max(state.Spins, reward.Spins)
			if reward.MaxLevel then
				state.Level = MAX_LEVEL
				state.ExpNeed = expNeedForLevel(MAX_LEVEL)
				state.Exp = state.ExpNeed
			end
			if reward.UnlockAllSkins then
				for _, sk in ipairs(SKINS) do
					state.OwnedSkins[sk.Id] = true
				end
			end
			if reward.EquipSkin then
				state.OwnedSkins[reward.EquipSkin] = true
				state.EquippedSkin = reward.EquipSkin
			end
			if reward.HighScore then
				state.HighScore = math.max(state.HighScore or 0, reward.HighScore)
				refreshLeaderboard()
			end
			state.GamesPlayed = math.max(state.GamesPlayed or 0, 100)
			state.TotalApples = math.max(state.TotalApples or 0, 1000)
			state.SkillUpgrades = state.SkillUpgrades or {}
			for _, sk in ipairs(SKILL_UPGRADES) do state.SkillUpgrades[sk.Id] = SKILL_MAX_LV end
			rebuildLobbyPreview()
		else
			state.UsedCodes[rawCode] = true
			state.Coins  += (reward.Coins or 0)
			state.Gems   += (reward.Gems or 0)
			state.Rubies += (reward.Rubies or 0)
			state.Spins  += (reward.Spins or 0)
			if reward.SkinId then
				state.OwnedSkins[reward.SkinId] = true
				state.EquippedSkin = reward.SkinId
				rebuildLobbyPreview()
			end
		end
		codeBox.Text = ""
		codeStatusLbl.Text = "Đã nhận: " .. reward.Desc
		codeStatusLbl.TextColor3 = THEME.TextGreen
		showToast("Nhận code thành công: " .. reward.Desc, THEME.TextGreen, 4.0)
		updateTopStats()
		saveData()
	end)

	local function addSettingRow(labelTxt, getText, onToggle, c1, c2)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -2, 0, 48)
		row.BackgroundColor3 = Color3.fromRGB(26, 30, 54)
		row.BorderSizePixel = 0
		row.ZIndex = 33
		row.Parent = UI.modalBody
		addCorner(row, 10)
		addStroke(row, Color3.fromRGB(64, 72, 112), 1.4)

		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromOffset(350, 48)
		l.Position = UDim2.fromOffset(12, 0)
		l.BackgroundTransparency = 1
		l.Text = labelTxt
		l.TextColor3 = THEME.TextMain
		l.Font = THEME.FontBody
		l.TextSize = 13
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.ZIndex = 34
		l.Parent = row

		local b, bLbl = makeArcadeBtn(
			row, getText(),
			UDim2.fromOffset(154, 34), UDim2.new(1, -164, 0, 7),
			c1 or Color3.fromRGB(54, 156, 210), c2 or Color3.fromRGB(32, 92, 178), 9,
			{ TextSize = 11, ZIndex = 35, Depth = 3, Stroke = 1.8 }
		)
		b.MouseButton1Click:Connect(function()
			onToggle(bLbl)
			bLbl.Text = getText()
		end)
	end

	addSettingRow("Vị trí cụm nút điều khiển", function()
		return state.Settings.LeftHanded and "Tay trái" or "Tay phải"
	end, function()
		state.Settings.LeftHanded = not state.Settings.LeftHanded
		if applyGameLayout then applyGameLayout() end
		saveData()
	end)

	addSettingRow("Chế độ Xuyên Tường", function()
		return state.Settings.WallPass and "BẬT" or "TẮT"
	end, function()
		state.Settings.WallPass = not state.Settings.WallPass
		saveData()
	end)

	local speedNames = { "Chậm", "Vừa", "Nhanh" }
	addSettingRow("Tốc độ Rắn", function()
		return speedNames[state.Settings.SpeedMode]
	end, function()
		state.Settings.SpeedMode = (state.Settings.SpeedMode % 3) + 1
		saveData()
	end)

	addSettingRow("Kiểu di chuyển", function()
		return state.Settings.SmoothMove and "Trượt mượt" or "Từng ô"
	end, function()
		state.Settings.SmoothMove = not state.Settings.SmoothMove
		saveData()
	end)

	addSettingRow("Cụm phím cảm ứng D-Pad", function()
		return state.Settings.ShowDpad and "HIỆN" or "ẨN"
	end, function()
		state.Settings.ShowDpad = not state.Settings.ShowDpad
		saveData()
	end)

	addSettingRow("Chủ đề sân chơi", function()
		local th = getBoardTheme()
		return th.Name
	end, function()
		local _, cur = getBoardTheme()
		state.Settings.BoardTheme = (cur % #BOARD_THEMES) + 1
		saveData()
		if applyBoardThemeForMode then applyBoardThemeForMode() end
	end)

	local confirmReset = false
	addSettingRow("Xóa toàn bộ dữ liệu đã lưu", function()
		return confirmReset and "BẤM LẠI ĐỂ XÓA!" or "RESET DỮ LIỆU"
	end, function()
		if not confirmReset then
			confirmReset = true
			return
		end
		confirmReset = false
		state = createDefaultState()
		saveData()
		applyWindowScale()
		if applyGameLayout then applyGameLayout() end
		rebuildLobbyPreview()
		updateTopStats()
		openSettings()
	end, Color3.fromRGB(210, 68, 72), Color3.fromRGB(152, 30, 36))
end

UI.shopBtn.MouseButton1Click:Connect(openShop)
UI.upgradeBtn.MouseButton1Click:Connect(openUpgrades)
UI.wheelBtn.MouseButton1Click:Connect(openWheel)
UI.giftBtn.MouseButton1Click:Connect(openGift)
UI.questBtn.MouseButton1Click:Connect(openQuests)
UI.settingsBtn.MouseButton1Click:Connect(openSettings)
UI.lbMoreBtn.MouseButton1Click:Connect(openFullLeaderboard)
UI.profileBtn.MouseButton1Click:Connect(openLevelRewards)


-- ============================================================
-- 2. MAN HINH CHOI GAME TO HON (17x13, CELL=26) + HO TRO TAY TRAI / PHAI
-- ============================================================
local COLS, ROWS, CELL = 23, 14, 27

function SEC.run5()
	local board = Instance.new("Frame")
	board.Size = UDim2.fromOffset(COLS * CELL, ROWS * CELL)
	board.Position = UDim2.fromOffset(0, 10)
	board.BackgroundColor3 = Color3.fromRGB(13, 17, 30)
	board.BorderSizePixel = 0
	board.ClipsDescendants = true
	board.Active = true
	board.Parent = gamePage
	addCorner(board, 12)
	UI.boardStroke = addStroke(board, Color3.fromRGB(112, 86, 214), 2.6)
	UI.board = board

	UI.boardTiles = {}
	for x = 1, COLS do
		for y = 1, ROWS do
			if (x + y) % 2 == 0 then
				local tile = Instance.new("Frame")
				tile.Size = UDim2.fromOffset(CELL, CELL)
				tile.Position = UDim2.fromOffset((x - 1) * CELL, (y - 1) * CELL)
				tile.BackgroundColor3 = Color3.fromRGB(19, 24, 42)
				tile.BorderSizePixel = 0
				tile.ZIndex = 1
				tile.Parent = board
				table.insert(UI.boardTiles, tile)
			end
		end
	end

	local itemLayer = Instance.new("Frame")
	itemLayer.Size = UDim2.fromScale(1, 1)
	itemLayer.BackgroundTransparency = 1
	itemLayer.ZIndex = 2
	itemLayer.Parent = board
	UI.itemLayer = itemLayer

	local snakeLayer = Instance.new("Frame")
	snakeLayer.Size = UDim2.fromScale(1, 1)
	snakeLayer.BackgroundTransparency = 1
	snakeLayer.ZIndex = 4
	snakeLayer.Parent = board
	UI.snakeLayer = snakeLayer

	local fxLayer = Instance.new("Frame")
	fxLayer.Size = UDim2.fromScale(1, 1)
	fxLayer.BackgroundTransparency = 1
	fxLayer.ZIndex = 12
	fxLayer.Parent = board
	UI.fxLayer = fxLayer

	local gameOverCard = Instance.new("Frame")
	gameOverCard.Size = UDim2.fromOffset(346, 236)
	gameOverCard.Position = UDim2.fromScale(0.5, 0.5)
	gameOverCard.AnchorPoint = Vector2.new(0.5, 0.5)
	gameOverCard.BackgroundColor3 = Color3.fromRGB(20, 22, 40)
	gameOverCard.BorderSizePixel = 0
	gameOverCard.Visible = false
	gameOverCard.ZIndex = 20
	gameOverCard.Parent = board
	addCorner(gameOverCard, 16)
	addStroke(gameOverCard, Color3.fromRGB(208, 74, 80), 2.6)
	UI.gameOverCard = gameOverCard

	local goTitle = Instance.new("TextLabel")
	goTitle.Size = UDim2.new(1, 0, 0, 32)
	goTitle.Position = UDim2.fromOffset(0, 10)
	goTitle.BackgroundTransparency = 1
	goTitle.Text = "KẾT THÚC!"
	goTitle.TextColor3 = THEME.TextRed
	goTitle.Font = THEME.FontHead
	goTitle.TextSize = 19
	goTitle.ZIndex = 21
	goTitle.Parent = gameOverCard
	addTextOutline(goTitle, 2, THEME.Outline)
	UI.goTitle = goTitle

	local goStats = Instance.new("TextLabel")
	goStats.Size = UDim2.new(1, -20, 0, 56)
	goStats.Position = UDim2.fromOffset(10, 44)
	goStats.BackgroundTransparency = 1
	goStats.Text = ""
	goStats.TextColor3 = THEME.TextMain
	goStats.Font = THEME.FontBody
	goStats.TextSize = 12
	goStats.ZIndex = 21
	goStats.Parent = gameOverCard
	UI.goStats = goStats

	local revCoinBtn, revCoinLbl, revCoinFace = makeArcadeBtn(
		gameOverCard, "HỒI SINH 300",
		UDim2.fromOffset(152, 42), UDim2.fromOffset(16, 110),
		Color3.fromRGB(218, 172, 36), Color3.fromRGB(168, 98, 18), 11,
		{ TextSize = 12, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) }
	)
	GFX.makeCartoonCoin(revCoinFace, 17, UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5), 25)
	UI.revCoinBtn = revCoinBtn
	UI.revCoinLbl = revCoinLbl

	local revGemBtn, revGemLbl, revGemFace = makeArcadeBtn(
		gameOverCard, "HỒI SINH 10",
		UDim2.fromOffset(152, 42), UDim2.fromOffset(178, 110),
		Color3.fromRGB(56, 158, 216), Color3.fromRGB(30, 88, 178), 11,
		{ TextSize = 12, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) }
	)
	GFX.makeCartoonGem(revGemFace, 17, UDim2.new(0, 14, 0.5, 0), Vector2.new(0, 0.5), 25)
	UI.revGemBtn = revGemBtn
	UI.revGemLbl = revGemLbl

	local goReplayBtn, _, goReplayFace = makeArcadeBtn(gameOverCard, "CHƠI LẠI", UDim2.fromOffset(152, 40), UDim2.fromOffset(16, 170), Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 11, { TextSize = 13, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) })
	GFX.buildReplayIcon(goReplayFace, 17, UDim2.new(0, 22, 0.5, 0), 25)
	UI.goReplayBtn = goReplayBtn
	local goLobbyBtn, _, goLobbyFace = makeArcadeBtn(gameOverCard, "VỀ SẢNH", UDim2.fromOffset(152, 40), UDim2.fromOffset(178, 170), Color3.fromRGB(154, 82, 214), Color3.fromRGB(100, 38, 172), 11, { TextSize = 13, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) })
	GFX.buildHomeIcon(goLobbyFace, 18, UDim2.new(0, 22, 0.5, 0), 25)
	UI.goLobbyBtn = goLobbyBtn

	-- BANG THONG BAO TAM DUNG (CHOI TIEP / VE SANH / CHOI LAI)
	local pauseCard = Instance.new("Frame")
	pauseCard.Size = UDim2.fromOffset(316, 198)
	pauseCard.Position = UDim2.fromScale(0.5, 0.5)
	pauseCard.AnchorPoint = Vector2.new(0.5, 0.5)
	pauseCard.BackgroundColor3 = Color3.fromRGB(20, 22, 40)
	pauseCard.BorderSizePixel = 0
	pauseCard.Visible = false
	pauseCard.ZIndex = 20
	pauseCard.Parent = board
	addCorner(pauseCard, 16)
	addStroke(pauseCard, Color3.fromRGB(76, 152, 232), 2.6)
	UI.pauseCard = pauseCard

	local pauseTitle = Instance.new("TextLabel")
	pauseTitle.Size = UDim2.new(1, 0, 0, 32)
	pauseTitle.Position = UDim2.fromOffset(0, 12)
	pauseTitle.BackgroundTransparency = 1
	pauseTitle.Text = "TẠM DỪNG"
	pauseTitle.TextColor3 = THEME.TextGold
	pauseTitle.Font = THEME.FontHead
	pauseTitle.TextSize = 20
	pauseTitle.ZIndex = 21
	pauseTitle.Parent = pauseCard
	addTextOutline(pauseTitle, 2, THEME.Outline)

	local pauseStats = Instance.new("TextLabel")
	pauseStats.Size = UDim2.new(1, -20, 0, 40)
	pauseStats.Position = UDim2.fromOffset(10, 46)
	pauseStats.BackgroundTransparency = 1
	pauseStats.Text = "Điểm hiện tại: 0\nThưởng: +0 Xu  |  +0 KC"
	pauseStats.TextColor3 = THEME.TextMain
	pauseStats.Font = THEME.FontBody
	pauseStats.TextSize = 12
	pauseStats.ZIndex = 21
	pauseStats.Parent = pauseCard
	UI.pauseStats = pauseStats

	local pauseResumeBtn, _, pauseResumeFace = makeArcadeBtn(pauseCard, "CHƠI TIẾP", UDim2.fromOffset(136, 42), UDim2.fromOffset(16, 96), Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 11, { TextSize = 13, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) })
	GFX.buildPlayIcon(pauseResumeFace, 17, UDim2.new(0, 20, 0.5, 0), 25)
	UI.pauseResumeBtn = pauseResumeBtn

	local pauseLobbyBtn, _, pauseLobbyFace = makeArcadeBtn(pauseCard, "VỀ SẢNH", UDim2.fromOffset(136, 42), UDim2.fromOffset(164, 96), Color3.fromRGB(154, 82, 214), Color3.fromRGB(100, 38, 172), 11, { TextSize = 13, ZIndex = 22, Depth = 4, LabelPos = UDim2.fromOffset(14, 0), LabelSize = UDim2.new(1, -18, 1, 0) })
	GFX.buildHomeIcon(pauseLobbyFace, 18, UDim2.new(0, 20, 0.5, 0), 25)
	UI.pauseLobbyBtn = pauseLobbyBtn

	local pauseReplayBtn, _, pauseReplayFace = makeArcadeBtn(pauseCard, "CHƠI LẠI", UDim2.fromOffset(284, 36), UDim2.fromOffset(16, 148), Color3.fromRGB(54, 156, 210), Color3.fromRGB(32, 92, 178), 10, { TextSize = 13, ZIndex = 22, Depth = 3, LabelPos = UDim2.fromOffset(10, 0), LabelSize = UDim2.new(1, -10, 1, 0) })
	GFX.buildReplayIcon(pauseReplayFace, 17, UDim2.new(0.5, -46, 0.5, 0), 25)
	UI.pauseReplayBtn = pauseReplayBtn

	local sidePanel = Instance.new("Frame")
	sidePanel.Size = UDim2.fromOffset(250, 378)
	sidePanel.Position = UDim2.fromOffset(630, 10)
	sidePanel.BackgroundTransparency = 1
	sidePanel.Parent = gamePage
	UI.sidePanel = sidePanel

	-- Thanh Diem / Xu / KC hien dai + Nut Home gon dep
	local miniScoreBox = Instance.new("Frame")
	miniScoreBox.Size = UDim2.fromOffset(204, 38)
	miniScoreBox.Position = UDim2.fromOffset(0, 0)
	miniScoreBox.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
	miniScoreBox.BorderSizePixel = 0
	miniScoreBox.Parent = sidePanel
	addCorner(miniScoreBox, 11)
	addStroke(miniScoreBox, Color3.fromRGB(96, 82, 178), 1.8)
	addGradient(miniScoreBox, Color3.fromRGB(28, 32, 62), Color3.fromRGB(16, 19, 38), 90)

	local liveScoreLbl = Instance.new("TextLabel")
	liveScoreLbl.Size = UDim2.new(1, -12, 1, 0)
	liveScoreLbl.Position = UDim2.fromOffset(6, 0)
	liveScoreLbl.BackgroundTransparency = 1
	liveScoreLbl.Text = "Điểm: 0  |  +0 Xu"
	liveScoreLbl.TextColor3 = THEME.TextGold
	liveScoreLbl.Font = THEME.FontHead
	liveScoreLbl.TextSize = 11
	liveScoreLbl.TextXAlignment = Enum.TextXAlignment.Left
	liveScoreLbl.TextTruncate = Enum.TextTruncate.AtEnd
	liveScoreLbl.Parent = miniScoreBox
	addTextOutline(liveScoreLbl, 1.4, THEME.Outline)
	UI.liveScoreLbl = liveScoreLbl

	local pauseBtn, pauseLbl, pauseFace = makeArcadeBtn(sidePanel, "", UDim2.fromOffset(40, 38), UDim2.fromOffset(210, 0), Color3.fromRGB(146, 76, 220), Color3.fromRGB(92, 34, 168), 11, { Depth = 3, Stroke = 1.8 })
	GFX.buildHomeIcon(pauseFace, 19, UDim2.fromScale(0.5, 0.5), 10)
	UI.pauseBtn = pauseBtn
	UI.pauseLbl = pauseLbl

	-- Bang KY NANG & THOI GIAN HOI thiet ke moi (hien ro tung the ky nang, bo dem giay, Combo, Bat Tu, Khien)
	local buffBox = Instance.new("Frame")
	buffBox.Size = UDim2.fromOffset(250, 134)
	buffBox.Position = UDim2.fromOffset(0, 44)
	buffBox.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
	buffBox.BorderSizePixel = 0
	buffBox.Parent = sidePanel
	addCorner(buffBox, 12)
	addStroke(buffBox, Color3.fromRGB(94, 80, 174), 1.8)
	addGradient(buffBox, Color3.fromRGB(26, 30, 58), Color3.fromRGB(15, 18, 36), 90)

	local buffHeader = Instance.new("TextLabel")
	buffHeader.Size = UDim2.new(0.62, 0, 0, 20)
	buffHeader.Position = UDim2.fromOffset(9, 5)
	buffHeader.BackgroundTransparency = 1
	buffHeader.Text = "KỸ NĂNG ĐANG BẬT"
	buffHeader.TextColor3 = THEME.TextGem
	buffHeader.Font = THEME.FontHead
	buffHeader.TextSize = 11
	buffHeader.TextXAlignment = Enum.TextXAlignment.Left
	buffHeader.Parent = buffBox
	addTextOutline(buffHeader, 1.3, THEME.Outline)

	local comboBadge = Instance.new("TextLabel")
	comboBadge.Size = UDim2.new(0.36, -6, 0, 18)
	comboBadge.Position = UDim2.new(0.64, 0, 0, 6)
	comboBadge.BackgroundColor3 = Color3.fromRGB(58, 44, 16)
	comboBadge.Text = "COMBO x2"
	comboBadge.TextColor3 = THEME.TextGold
	comboBadge.Font = THEME.FontHead
	comboBadge.TextSize = 10
	comboBadge.Visible = false
	comboBadge.Parent = buffBox
	addCorner(comboBadge, 6)
	addStroke(comboBadge, Color3.fromRGB(236, 186, 52), 1.2)
	UI.comboBadge = comboBadge

	local comboBarBg = Instance.new("Frame")
	comboBarBg.Size = UDim2.new(1, -16, 0, 5)
	comboBarBg.Position = UDim2.fromOffset(8, 27)
	comboBarBg.BackgroundColor3 = Color3.fromRGB(28, 32, 56)
	comboBarBg.BorderSizePixel = 0
	comboBarBg.Visible = false
	comboBarBg.Parent = buffBox
	addCorner(comboBarBg, 4)
	UI.comboBarBg = comboBarBg

	local comboBarFill = Instance.new("Frame")
	comboBarFill.Size = UDim2.fromScale(1, 1)
	comboBarFill.BackgroundColor3 = Color3.fromRGB(246, 196, 52)
	comboBarFill.BorderSizePixel = 0
	comboBarFill.Parent = comboBarBg
	addCorner(comboBarFill, 4)
	UI.comboBarFill = comboBarFill

	local buffBarsWrap = Instance.new("Frame")
	buffBarsWrap.Size = UDim2.new(1, -14, 0, 96)
	buffBarsWrap.Position = UDim2.fromOffset(7, 34)
	buffBarsWrap.BackgroundTransparency = 1
	buffBarsWrap.ClipsDescendants = true
	buffBarsWrap.Parent = buffBox
	local bbLay = Instance.new("UIListLayout")
	bbLay.Padding = UDim.new(0, 4)
	bbLay.Parent = buffBarsWrap
	UI.buffBarsWrap = buffBarsWrap

	local buffStatusLbl = Instance.new("TextLabel")
	buffStatusLbl.Size = UDim2.new(1, -16, 0, 74)
	buffStatusLbl.Position = UDim2.fromOffset(8, 42)
	buffStatusLbl.BackgroundTransparency = 1
	buffStatusLbl.Text = "Vuốt bàn cờ hoặc dùng D-Pad\nđể cua chuẩn từng ô"
	buffStatusLbl.TextColor3 = THEME.TextMuted
	buffStatusLbl.Font = THEME.FontBody
	buffStatusLbl.TextSize = 11
	buffStatusLbl.TextWrapped = true
	buffStatusLbl.Parent = buffBox
	UI.buffStatusLbl = buffStatusLbl

	local dpadFrame = Instance.new("Frame")
	dpadFrame.Size = UDim2.fromOffset(250, 194)
	dpadFrame.Position = UDim2.fromOffset(0, 184)
	dpadFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 42)
	dpadFrame.BorderSizePixel = 0
	dpadFrame.Active = true
	dpadFrame.Parent = sidePanel
	addCorner(dpadFrame, 12)
	addStroke(dpadFrame, Color3.fromRGB(94, 80, 174), 1.8)
	UI.dpadFrame = dpadFrame

	local dOpts = { TextSize = 19, Depth = 4, Stroke = 2.0 }
	local function addDpad(sym, x, y)
		local b, _, _, st = makeArcadeBtn(dpadFrame, sym, UDim2.fromOffset(64, 58), UDim2.fromOffset(x, y), Color3.fromRGB(56, 162, 218), Color3.fromRGB(28, 86, 176), 16, dOpts)
		return b, st
	end
	UI.dUp, UI.dUpStroke       = addDpad("▲", 93, 8)
	UI.dLeft, UI.dLeftStroke   = addDpad("◄", 22, 68)
	UI.dRight, UI.dRightStroke = addDpad("►", 164, 68)
	UI.dDown, UI.dDownStroke   = addDpad("▼", 93, 128)

	local dCenterDot = Instance.new("Frame")
	dCenterDot.Size = UDim2.fromOffset(38, 38)
	dCenterDot.Position = UDim2.fromOffset(106, 78)
	dCenterDot.BackgroundColor3 = Color3.fromRGB(30, 36, 66)
	dCenterDot.BorderSizePixel = 0
	dCenterDot.Parent = dpadFrame
	addCorner(dCenterDot, 19)
	addStroke(dCenterDot, THEME.Outline, 1.6)
end
SEC.run5()

applyGameLayout = function()
	if state.Settings.LeftHanded then
		UI.sidePanel.Position = UDim2.fromOffset(0, 10)
		UI.board.Position = UDim2.fromOffset(259, 10)
	else
		UI.board.Position = UDim2.fromOffset(0, 10)
		UI.sidePanel.Position = UDim2.fromOffset(630, 10)
	end
end
applyGameLayout()

local function flashDpadStroke(stroke)
	if not stroke then return end
	stroke.Color = THEME.TextGold
	stroke.Thickness = 2.8
	task.delay(0.14, function()
		if stroke and stroke.Parent then
			stroke.Color = THEME.Outline
			stroke.Thickness = 2.2
		end
	end)
end

-- ============================================================
-- LOGIC GAME RAN SAN MOI (CUA 1 O + COMBO + ROI HONG NGOC HIEM)
-- ============================================================
local Game = {
	playing = false,
	paused = false,
	snake = {},
	prevSnake = {},
	turnQueue = {},
	dir = { x = 1, y = 0 },
	runScore = 0,
	runCoins = 0,
	runGems = 0,
	runRubies = 0,
	runSettled = true,
	comboCount = 0,
	comboTimer = 0,
	mythicGemStep = 0,
	nextEventScore = 250,
	stepTimer = 0,
	stepDuration = 0.23,
	powerSpawnTimer = 0,
	goldenSpawnTimer = 14,
	buffs = { Double = 0, Ghost = 0, Magnet = 0, Speed = 0, Frenzy = 0, Reverse = 0, Shield = false, Invuln = 0 },
	boardItems = {},
	obstacles = {},
	obstacleNodes = {},
	bodyFrames = {},
	activeHeadNode = nil,
	shieldRing = nil,
}

local function cellToCenter(gx, gy)
	return (gx - 0.5) * CELL, (gy - 0.5) * CELL
end

local function dirToAngle(d)
	if d.x == 1 then return 0
	elseif d.x == -1 then return 180
	elseif d.y == 1 then return 90
	else return -90 end
end

local function clearItems()
	for _, it in ipairs(Game.boardItems) do
		if it.Node then it.Node:Destroy() end
	end
	Game.boardItems = {}
	for _, n in ipairs(Game.obstacleNodes) do
		if n then n:Destroy() end
	end
	Game.obstacleNodes = {}
	Game.obstacles = {}
end

local function isObstacleCell(x, y)
	for _, ob in ipairs(Game.obstacles) do
		if ob.x == x and ob.y == y then return true end
	end
	return false
end

local MAZE_MAPS = {
	-- Ban do 1: Phao Dai 4 Goc (tuong chu L doi xung 21x14 + 2 tru trung tam)
	{
		{3, 3}, {4, 3}, {5, 3}, {3, 4},
		{17, 3}, {18, 3}, {19, 3}, {19, 4},
		{3, 11}, {3, 12}, {4, 12}, {5, 12},
		{19, 11}, {17, 12}, {18, 12}, {19, 12},
		{11, 4}, {11, 11},
	},
	-- Ban do 2: Hanh Lang Den Co (2 tuong ngang + 2 cot doc 2 ben)
	{
		{5, 3}, {6, 3}, {7, 3}, {8, 3}, {14, 3}, {15, 3}, {16, 3}, {17, 3},
		{5, 12}, {6, 12}, {7, 12}, {8, 12}, {14, 12}, {15, 12}, {16, 12}, {17, 12},
		{3, 6}, {3, 9}, {19, 6}, {19, 9},
	},
	-- Ban do 3: Dau Truong Kim Cuong (hanh lang thoang, ngoat dep mat)
	{
		{10, 3}, {11, 3}, {12, 3},
		{10, 12}, {11, 12}, {12, 12},
		{4, 5}, {5, 4}, {17, 4}, {18, 5},
		{4, 10}, {5, 11}, {17, 11}, {18, 10},
	},
}

applyBoardThemeForMode = function()
	local th = getBoardTheme()
	if UI.board then
		UI.board.BackgroundColor3 = th.Bg
	end
	if UI.boardStroke then
		UI.boardStroke.Color = th.Stroke
	end
	if UI.boardTiles then
		for _, t in ipairs(UI.boardTiles) do
			t.BackgroundColor3 = th.Tile
		end
	end
end

local function buildMazeObstacles()
	applyBoardThemeForMode()
	if state.GameMode ~= "Maze" then return end
	local coords = MAZE_MAPS[math.random(1, #MAZE_MAPS)]
	for _, c in ipairs(coords) do
		local ox, oy = c[1], c[2]
		table.insert(Game.obstacles, { x = ox, y = oy })
		local cx, cy = cellToCenter(ox, oy)

		-- Khoi gach da 3D co chieu sau, mach vua va vien ngoc co ngu vang
		local blk = Instance.new("Frame")
		blk.Size = UDim2.fromOffset(CELL - 1, CELL - 1)
		blk.Position = UDim2.fromOffset(cx, cy)
		blk.AnchorPoint = Vector2.new(0.5, 0.5)
		blk.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		blk.BorderSizePixel = 0
		blk.ZIndex = 3
		blk.Parent = UI.itemLayer
		addCorner(blk, 5)
		addStroke(blk, Color3.fromRGB(22, 26, 38), 1.8)
		addGradient(blk, Color3.fromRGB(122, 138, 168), Color3.fromRGB(58, 68, 92), 90)

		-- Mat sang 3D phia tren khoi da
		local topCap = Instance.new("Frame")
		topCap.Size = UDim2.new(1, -4, 0, 5)
		topCap.Position = UDim2.fromOffset(2, 2)
		topCap.BackgroundColor3 = Color3.fromRGB(178, 194, 224)
		topCap.BackgroundTransparency = 0.25
		topCap.BorderSizePixel = 0
		topCap.ZIndex = 4
		topCap.Parent = blk
		addCorner(topCap, 3)

		-- Duong mach gach ngang + doc
		local seamH = Instance.new("Frame")
		seamH.Size = UDim2.new(1, -2, 0, 2)
		seamH.Position = UDim2.new(0, 1, 0.5, -1)
		seamH.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
		seamH.BorderSizePixel = 0
		seamH.ZIndex = 4
		seamH.Parent = blk

		local seamV = Instance.new("Frame")
		seamV.Size = UDim2.fromOffset(2, math.floor(CELL * 0.45))
		seamV.Position = UDim2.new(0.5, -1, 0, 2)
		seamV.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
		seamV.BorderSizePixel = 0
		seamV.ZIndex = 4
		seamV.Parent = blk

		-- Vien rune vang lap lanh o tam khoi da
		local rune = Instance.new("Frame")
		rune.Size = UDim2.fromOffset(6, 6)
		rune.Position = UDim2.fromScale(0.5, 0.52)
		rune.AnchorPoint = Vector2.new(0.5, 0.5)
		rune.Rotation = 45
		rune.BackgroundColor3 = Color3.fromRGB(255, 204, 68)
		rune.BorderSizePixel = 0
		rune.ZIndex = 5
		rune.Parent = blk
		addCorner(rune, 1)
		addStroke(rune, Color3.fromRGB(132, 74, 16), 1.0)

		table.insert(Game.obstacleNodes, blk)
	end
end

local function clearSnakeVisuals()
	for _, ch in ipairs(UI.snakeLayer:GetChildren()) do ch:Destroy() end
	Game.bodyFrames = {}
	Game.activeHeadNode = nil
	Game.shieldRing = nil
end

local function spawnBoardPop(gx, gy, text, col)
	if not UI.fxLayer or not UI.fxLayer.Parent then return end
	local cx, cy = cellToCenter(gx, gy)
	local c = col or THEME.TextGold
	for k = 1, 5 do
		local pt = Instance.new("Frame")
		pt.Size = UDim2.fromOffset(6, 6)
		pt.Position = UDim2.fromOffset(cx, cy)
		pt.AnchorPoint = Vector2.new(0.5, 0.5)
		pt.Rotation = 45
		pt.BackgroundColor3 = c
		pt.BorderSizePixel = 0
		pt.ZIndex = 13
		pt.Parent = UI.fxLayer
		addCorner(pt, 2)
		local ang = math.rad((k - 1) * 72 + math.random(-15, 15))
		local dist = math.random(14, 24)
		TweenService:Create(pt, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(cx + math.cos(ang) * dist, cy + math.sin(ang) * dist),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(2, 2),
		}):Play()
		task.delay(0.38, function() if pt and pt.Parent then pt:Destroy() end end)
	end
	if text and #text > 0 then
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromOffset(96, 20)
		lbl.Position = UDim2.fromOffset(cx, cy - 6)
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = c
		lbl.Font = THEME.FontHead
		lbl.TextSize = 12
		lbl.ZIndex = 14
		lbl.Parent = UI.fxLayer
		addTextOutline(lbl, 1.6, THEME.Outline)
		TweenService:Create(lbl, TweenInfo.new(0.68, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(cx, cy - 30),
			TextTransparency = 1,
		}):Play()
		task.delay(0.72, function() if lbl and lbl.Parent then lbl:Destroy() end end)
	end
end

local function isBlockedForMaze(x, y)
	return x < 1 or x > COLS or y < 1 or y > ROWS or isObstacleCell(x, y)
end

local function findFreeCell(avoidCorner)
	local free, safe = {}, {}
	for x = 1, COLS do
		for y = 1, ROWS do
			local busy = false
			for _, seg in ipairs(Game.snake) do
				if seg.x == x and seg.y == y then busy = true break end
			end
			if not busy and isObstacleCell(x, y) then busy = true end
			if not busy then
				for _, it in ipairs(Game.boardItems) do
					if it.X == x and it.Y == y then busy = true break end
				end
			end
			if not busy then
				local pt = { x = x, y = y }
				table.insert(free, pt)
				if avoidCorner and state.GameMode == "Maze" then
					local walls = 0
					if isBlockedForMaze(x + 1, y) then walls += 1 end
					if isBlockedForMaze(x - 1, y) then walls += 1 end
					if isBlockedForMaze(x, y + 1) then walls += 1 end
					if isBlockedForMaze(x, y - 1) then walls += 1 end
					if walls <= 1 then table.insert(safe, pt) end
				end
			end
		end
	end
	if avoidCorner and #safe > 0 then return safe[math.random(1, #safe)] end
	return #free > 0 and free[math.random(1, #free)] or nil
end

local function getSupremeTrailColor(skin)
	if not skin then return Color3.fromRGB(246, 212, 72) end
	local hs = skin.HeadStyle
	if hs == "AdminOverlord" then
		return (math.floor(os.clock() * 6) % 2 == 0) and Color3.fromRGB(64, 238, 255) or Color3.fromRGB(246, 68, 214)
	elseif hs == "AdminPrismKing" or skin.Rainbow then
		return Color3.fromHSV((os.clock() * 0.72) % 1, 0.82, 1)
	elseif hs == "SolarDragon" then
		return Color3.fromRGB(252, 206, 62)
	elseif hs == "PhoenixCrown" then
		return Color3.fromRGB(252, 114, 48)
	elseif hs == "GalaxyHalo" then
		return Color3.fromRGB(172, 112, 255)
	elseif hs == "TigerFangs" then
		return Color3.fromRGB(172, 232, 255)
	elseif hs == "MechaVisor" then
		return Color3.fromRGB(68, 234, 198)
	elseif hs == "SupremeEmperor" then
		return Color3.fromRGB(248, 212, 74)
	end
	return skin.Accent or Color3.fromRGB(246, 212, 72)
end

local function spawnSupremeTailTrail(gx, gy, skin)
	if not skin or skin.Rarity ~= "Supreme" then return end
	if not UI.fxLayer or not UI.fxLayer.Parent then return end
	local cx, cy = cellToCenter(gx, gy)
	local col = getSupremeTrailColor(skin)

	local orb = Instance.new("Frame")
	orb.Size = UDim2.fromOffset(11, 11)
	orb.Position = UDim2.fromOffset(cx, cy)
	orb.AnchorPoint = Vector2.new(0.5, 0.5)
	orb.BackgroundColor3 = col
	orb.BackgroundTransparency = 0.28
	orb.BorderSizePixel = 0
	orb.ZIndex = 11
	orb.Parent = UI.fxLayer
	addCorner(orb, 99)
	TweenService:Create(orb, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
	}):Play()
	task.delay(0.44, function() if orb and orb.Parent then orb:Destroy() end end)

	local sp = Instance.new("Frame")
	sp.Size = UDim2.fromOffset(5, 5)
	sp.Position = UDim2.fromOffset(cx + math.random(-6, 6), cy + math.random(-6, 6))
	sp.AnchorPoint = Vector2.new(0.5, 0.5)
	sp.Rotation = 45
	sp.BackgroundColor3 = Color3.fromRGB(255, 252, 236)
	sp.BackgroundTransparency = 0.15
	sp.BorderSizePixel = 0
	sp.ZIndex = 12
	sp.Parent = UI.fxLayer
	addCorner(sp, 1)
	TweenService:Create(sp, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(cx + math.random(-12, 12), cy + math.random(-12, 12)),
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
	}):Play()
	task.delay(0.38, function() if sp and sp.Parent then sp:Destroy() end end)
end

local function spawnItem(itemType, customData, lifeTime)
	local pos = findFreeCell(itemType == "Food" or itemType == "GoldenFood")
	if not pos then return end
	local cx, cy = cellToCenter(pos.x, pos.y)
	local node

	if itemType == "Coin" then
		node = GFX.makeCartoonCoin(UI.itemLayer, CELL - 2, UDim2.fromOffset(cx, cy), Vector2.new(0.5, 0.5), 3)
	elseif itemType == "Gem" then
		node = GFX.makeCartoonGem(UI.itemLayer, CELL - 2, UDim2.fromOffset(cx, cy), Vector2.new(0.5, 0.5), 3)
	elseif itemType == "Ruby" then
		node = GFX.makeCartoonRuby(UI.itemLayer, CELL - 2, UDim2.fromOffset(cx, cy), Vector2.new(0.5, 0.5), 3)
	elseif itemType == "GoldenFood" then
		node = GFX.makeCartoonFruit(UI.itemLayer, CELL + 2, UDim2.fromOffset(cx, cy), FOODS[6])
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromOffset(CELL + 4, CELL + 4)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundColor3 = Color3.fromRGB(246, 208, 62)
		ring.BackgroundTransparency = 0.72
		ring.BorderSizePixel = 0
		ring.ZIndex = 2
		ring.Parent = node
		addCorner(ring, 99)
		addStroke(ring, Color3.fromRGB(248, 224, 96), 1.6)
	elseif itemType == "Chest" then
		node = Instance.new("Frame")
		node.Size = UDim2.fromOffset(CELL + 2, CELL + 2)
		node.Position = UDim2.fromOffset(cx, cy)
		node.AnchorPoint = Vector2.new(0.5, 0.5)
		node.BackgroundTransparency = 1
		node.ZIndex = 4
		node.Parent = UI.itemLayer

		local aura = Instance.new("Frame")
		aura.Size = UDim2.fromOffset(CELL + 4, CELL + 4)
		aura.Position = UDim2.fromScale(0.5, 0.5)
		aura.AnchorPoint = Vector2.new(0.5, 0.5)
		aura.BackgroundColor3 = Color3.fromRGB(250, 198, 56)
		aura.BackgroundTransparency = 0.72
		aura.BorderSizePixel = 0
		aura.ZIndex = 3
		aura.Parent = node
		addCorner(aura, 99)
		addStroke(aura, Color3.fromRGB(255, 224, 96), 1.6)

		local body = Instance.new("Frame")
		body.Size = UDim2.fromOffset(CELL - 4, CELL - 8)
		body.Position = UDim2.fromScale(0.5, 0.56)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.BackgroundColor3 = Color3.fromRGB(164, 78, 28)
		body.BorderSizePixel = 0
		body.ZIndex = 5
		body.Parent = node
		addCorner(body, 5)
		addStroke(body, Color3.fromRGB(248, 204, 66), 1.8)

		local lid = Instance.new("Frame")
		lid.Size = UDim2.new(1, 2, 0, 7)
		lid.Position = UDim2.fromOffset(-1, -2)
		lid.BackgroundColor3 = Color3.fromRGB(204, 104, 34)
		lid.BorderSizePixel = 0
		lid.ZIndex = 6
		lid.Parent = body
		addCorner(lid, 4)
		addStroke(lid, Color3.fromRGB(248, 212, 82), 1.4)

		local clasp = Instance.new("Frame")
		clasp.Size = UDim2.fromOffset(6, 7)
		clasp.Position = UDim2.new(0.5, 0, 0, 3)
		clasp.AnchorPoint = Vector2.new(0.5, 0)
		clasp.BackgroundColor3 = Color3.fromRGB(252, 224, 92)
		clasp.BorderSizePixel = 0
		clasp.ZIndex = 7
		clasp.Parent = body
		addCorner(clasp, 2)
	elseif itemType == "Food" then
		node = GFX.makeCartoonFruit(UI.itemLayer, CELL, UDim2.fromOffset(cx, cy), customData)
	else
		node = GFX.makePowerupGraphic(UI.itemLayer, CELL, UDim2.fromOffset(cx, cy), customData)
	end

	table.insert(Game.boardItems, {
		Type = itemType, X = pos.x, Y = pos.y,
		Data = customData, Node = node, Life = lifeTime
	})
end

local function ensureFoodExists()
	local count = 0
	for _, it in ipairs(Game.boardItems) do
		if it.Type == "Food" then count += 1 end
	end
	while count < 2 do
		spawnItem("Food", FOODS[math.random(1, #FOODS)], nil)
		count += 1
	end
end

local function updateHUD()
	local rubyTxt = (Game.runRubies > 0) and (" | +" .. formatNum(Game.runRubies) .. " HN") or ""
	UI.liveScoreLbl.Text = string.format(
		"Điểm: %s  |  +%s Xu  |  +%s KC%s",
		formatNum(Game.runScore), formatNum(Game.runCoins), formatNum(Game.runGems), rubyTxt
	)

	if UI.comboBadge then
		UI.comboBadge.Visible = (Game.comboCount >= 2 and Game.comboTimer > 0)
		if UI.comboBadge.Visible then
			UI.comboBadge.Text = "COMBO x" .. tostring(Game.comboCount)
		end
	end
	UI.comboBarBg.Visible = (Game.comboTimer > 0 and Game.comboCount >= 1)
	if UI.comboBarBg.Visible then
		UI.comboBarFill.Size = UDim2.fromScale(math.clamp(Game.comboTimer / 3.5, 0, 1), 1)
	end

	if UI.buffBarsWrap then
		for _, ch in ipairs(UI.buffBarsWrap:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
	end

	local timedBuffs = {
		{ Key = "Reverse", Label = "Đảo Ngược", Max = 10.0,                      Col = Color3.fromRGB(236, 66, 172) },
		{ Key = "Invuln",  Label = "Bất Tử",    Max = 3.0,                       Col = Color3.fromRGB(82, 236, 255) },
		{ Key = "Double",  Label = "2x Điểm",   Max = getSkillDuration("Double"),Col = Color3.fromRGB(236, 192, 52) },
		{ Key = "Magnet",  Label = "Nam Châm",  Max = getSkillDuration("Magnet"),Col = Color3.fromRGB(232, 92, 102) },
		{ Key = "Frenzy",  Label = "Bùng Nổ",   Max = getSkillDuration("Frenzy"),Col = Color3.fromRGB(248, 152, 46) },
		{ Key = "Ghost",   Label = "Bóng Ma",   Max = getSkillDuration("Ghost"), Col = Color3.fromRGB(178, 142, 232) },
		{ Key = "Speed",   Label = "Tăng Tốc",  Max = getSkillDuration("Speed"), Col = Color3.fromRGB(84, 214, 148) },
	}

	local activeCount = 0
	local function addSkillCard(labelTxt, rightTxt, ratio, col)
		if not UI.buffBarsWrap or activeCount >= 4 then return end
		activeCount += 1
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 20)
		row.BackgroundColor3 = Color3.fromRGB(12, 15, 30)
		row.BorderSizePixel = 0
		row.Parent = UI.buffBarsWrap
		addCorner(row, 6)
		addStroke(row, col, 1.1)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(math.clamp(ratio, 0.04, 1), 1)
		fill.BackgroundColor3 = col
		fill.BackgroundTransparency = 0.52
		fill.BorderSizePixel = 0
		fill.Parent = row
		addCorner(fill, 6)

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(6, 12)
		dot.Position = UDim2.new(0, 4, 0.5, 0)
		dot.AnchorPoint = Vector2.new(0, 0.5)
		dot.BackgroundColor3 = col
		dot.BorderSizePixel = 0
		dot.ZIndex = 2
		dot.Parent = row
		addCorner(dot, 3)

		local lTxt = Instance.new("TextLabel")
		lTxt.Size = UDim2.new(0.62, -12, 1, 0)
		lTxt.Position = UDim2.fromOffset(14, 0)
		lTxt.BackgroundTransparency = 1
		lTxt.Text = labelTxt
		lTxt.TextColor3 = THEME.TextMain
		lTxt.Font = THEME.FontHead
		lTxt.TextSize = 10
		lTxt.TextXAlignment = Enum.TextXAlignment.Left
		lTxt.ZIndex = 3
		lTxt.Parent = row
		addTextOutline(lTxt, 1.2, THEME.Outline)

		local rTxt = Instance.new("TextLabel")
		rTxt.Size = UDim2.new(0.38, -6, 1, 0)
		rTxt.Position = UDim2.new(0.62, 0, 0, 0)
		rTxt.BackgroundTransparency = 1
		rTxt.Text = rightTxt
		rTxt.TextColor3 = Color3.fromRGB(255, 246, 198)
		rTxt.Font = THEME.FontHead
		rTxt.TextSize = 10
		rTxt.TextXAlignment = Enum.TextXAlignment.Right
		rTxt.ZIndex = 3
		rTxt.Parent = row
		addTextOutline(rTxt, 1.2, THEME.Outline)
	end

	for _, b in ipairs(timedBuffs) do
		local rem = Game.buffs[b.Key] or 0
		if rem > 0 then
			addSkillCard(b.Label, string.format("%.1fs", rem), rem / math.max(1, b.Max), b.Col)
		end
	end
	if Game.buffs.Shield then
		addSkillCard("Khiên Bảo Vệ", "SẴN SÀNG", 1, Color3.fromRGB(84, 186, 232))
	end

	if activeCount == 0 then
		UI.buffStatusLbl.Visible = true
		local skin = getSkinById(state.EquippedSkin)
		local stTxt = getSkinStatsText(skin)
		local bonusInfo = (stTxt ~= "") and ("\nSkin: " .. stTxt) or ""
		UI.buffStatusLbl.Text = "Chưa có kỹ năng nào đang bật\nĂn vật phẩm trên sân để kích hoạt" .. bonusInfo
		UI.buffStatusLbl.TextColor3 = THEME.TextMuted
	else
		UI.buffStatusLbl.Visible = false
	end
end

local function syncSnakeNodes()
	local skin = getSkinById(state.EquippedSkin)
	if not Game.activeHeadNode then
		Game.activeHeadNode = GFX.buildCartoonHead(UI.snakeLayer, CELL + 4, skin)
		Game.shieldRing = Instance.new("Frame")
		Game.shieldRing.Size = UDim2.fromScale(1.38, 1.38)
		Game.shieldRing.Position = UDim2.fromScale(0.5, 0.5)
		Game.shieldRing.AnchorPoint = Vector2.new(0.5, 0.5)
		Game.shieldRing.BackgroundTransparency = 1
		Game.shieldRing.Visible = false
		Game.shieldRing.ZIndex = 12
		Game.shieldRing.Parent = Game.activeHeadNode
		addCorner(Game.shieldRing, 99)
		addStroke(Game.shieldRing, Color3.fromRGB(82, 168, 210), 2.2)
	end

	local needBody = #Game.snake - 1
	while #Game.bodyFrames < needBody do
		local idx = #Game.bodyFrames + 1
		local seg = Instance.new("Frame")
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.BackgroundColor3 = getSegmentColor(skin, idx)
		seg.BackgroundTransparency = skin.BodyAlpha or 0
		seg.BorderSizePixel = 0
		seg.ZIndex = 5
		seg.Parent = UI.snakeLayer
		addCorner(seg, 99)
		addStroke(seg, skin.GlowColor or THEME.Outline, 1.8)
		local segShine = Instance.new("Frame")
		segShine.Size = UDim2.fromScale(0.36, 0.22)
		segShine.Position = UDim2.fromScale(0.18, 0.16)
		segShine.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
		segShine.BackgroundTransparency = 0.70
		segShine.BorderSizePixel = 0
		segShine.ZIndex = 6
		segShine.Parent = seg
		addCorner(segShine, 99)
		table.insert(Game.bodyFrames, seg)
	end
	for i = 1, #Game.bodyFrames do
		Game.bodyFrames[i].Visible = (i <= needBody)
		if i <= needBody then
			local taper = (i > needBody - 3) and (CELL - 1 - (3 - (needBody - i)) * 2) or CELL
			taper = math.max(15, taper)
			Game.bodyFrames[i].Size = UDim2.fromOffset(taper, taper)
		end
	end
end

local function renderSnakeSmooth(alpha)
	if #Game.snake == 0 or not Game.activeHeadNode then return end
	local skin = getSkinById(state.EquippedSkin)
	local baseAlpha = skin.BodyAlpha or 0
	local ghostTrans = (Game.buffs.Ghost > 0 or Game.buffs.Invuln > 0) and math.max(baseAlpha, 0.45) or baseAlpha
	local glitchTick = skin.Glitch and math.floor(os.clock() * 10) or 0

	for i = 1, #Game.snake do
		local curr = Game.snake[i]
		local prev = Game.prevSnake[i] or curr
		local gx, gy
		if alpha >= 1 or math.abs(curr.x - prev.x) > 1 or math.abs(curr.y - prev.y) > 1 then
			gx, gy = curr.x, curr.y
		else
			gx = prev.x + (curr.x - prev.x) * alpha
			gy = prev.y + (curr.y - prev.y) * alpha
		end
		local px, py = cellToCenter(gx, gy)

		if i == 1 then
			Game.activeHeadNode.Position = UDim2.fromOffset(px, py)
			Game.activeHeadNode.Rotation = dirToAngle(Game.dir)
			Game.activeHeadNode.BackgroundTransparency = ghostTrans
			if Game.shieldRing then Game.shieldRing.Visible = Game.buffs.Shield end
			if skin.Rainbow then
				Game.activeHeadNode.BackgroundColor3 = Color3.fromHSV((os.clock() * 0.45) % 1, 0.72, 0.85)
			end
		else
			local node = Game.bodyFrames[i - 1]
			if node then
				node.Position = UDim2.fromOffset(px, py)
				node.BackgroundTransparency = ghostTrans
				if skin.Rainbow then
					node.BackgroundColor3 = Color3.fromHSV((os.clock() * 0.45 + i * 0.06) % 1, 0.72, 0.85)
				elseif skin.Glitch then
					local m = (glitchTick + i) % 3
					node.BackgroundColor3 = (m == 0) and skin.Body1 or ((m == 1) and skin.Body2 or skin.Body3)
				end
			end
		end
	end
end

local function queueTurn(dx, dy)
	if not Game.playing or Game.paused then return end
	if (Game.buffs.Reverse or 0) > 0 then
		dx, dy = -dx, -dy
	end
	local last = (#Game.turnQueue > 0) and Game.turnQueue[#Game.turnQueue] or Game.dir
	if dx == last.x and dy == last.y then return end
	if #Game.turnQueue == 1 and dx == -last.x and dy == -last.y then
		if not (dx == -Game.dir.x and dy == -Game.dir.y) then
			Game.turnQueue[1] = { x = dx, y = dy }
		end
		return
	end
	if dx == -last.x and dy == -last.y then return end
	if #Game.turnQueue < 3 then
		table.insert(Game.turnQueue, { x = dx, y = dy })
	end
end

local function settleRun()
	if Game.runSettled then return end
	Game.runSettled = true
	if Game.runScore > state.HighScore then
		state.HighScore = Game.runScore
	end
	if state.HighScore >= 1500 and not state.OwnedSkins["free_celestial"] then
		state.OwnedSkins["free_celestial"] = true
		showToast("Mở khóa Skin Miễn Phí: Thần Long Cực Hạn!", THEME.TextGold, 4.0)
	end
	state.Coins  += Game.runCoins
	state.Gems   += Game.runGems
	state.Rubies += Game.runRubies
	addQuestProgress("games", 1, false)
	addQuestProgress("score", Game.runScore, true)
	addQuestProgress("score_pro", Game.runScore, true)
	addQuestProgress("score_god", Game.runScore, true)
	addQuestProgress("coins_run", Game.runCoins, false)
	addExp(math.floor(Game.runScore * 0.45) + 15)
	Game.runScore, Game.runCoins, Game.runGems, Game.runRubies = 0, 0, 0, 0
end

local function endRun(reasonText)
	Game.playing = false
	local isRecord = (Game.runScore > state.HighScore)
	UI.goTitle.Text = reasonText
	local recStr = isRecord and "  •  KỶ LỤC MỚI" or ""
	local rubyStr = (Game.runRubies > 0) and ("  |  +" .. formatNum(Game.runRubies) .. " Hồng Ngọc") or ""
	UI.goStats.Text = string.format(
		"Điểm ván này: %s%s\nNhận: +%s Xu  |  +%s Kim Cương%s",
		formatNum(Game.runScore), recStr, formatNum(Game.runCoins), formatNum(Game.runGems), rubyStr
	)
	UI.revCoinLbl.Text = "HỒI SINH 300"
	UI.revGemLbl.Text  = "HỒI SINH 10"
	UI.pauseCard.Visible = false
	UI.gameOverCard.Visible = true
end

local function reviveRun(useGems)
	if Game.playing or Game.runSettled then return end
	if useGems then
		if state.Gems < 10 then
			UI.revGemLbl.Text = "KHÔNG ĐỦ!"
			task.delay(0.8, function() if UI.revGemLbl.Parent then UI.revGemLbl.Text = "HỒI SINH 10" end end)
			return
		end
		state.Gems -= 10
	else
		if state.Coins < 300 then
			UI.revCoinLbl.Text = "KHÔNG ĐỦ!"
			task.delay(0.8, function() if UI.revCoinLbl.Parent then UI.revCoinLbl.Text = "HỒI SINH 300" end end)
			return
		end
		state.Coins -= 300
	end
	updateTopStats()
	saveData()

	-- HOI SINH TAI CHO (KHONG DICH CHUYEN VE GIUA) + BAT TU 3 GIAY
	if #Game.snake == 0 then
		local sx, sy = math.floor(COLS / 2), math.floor(ROWS / 2)
		for i = 1, 4 do Game.snake[i] = { x = math.max(1, sx - (i - 1)), y = sy } end
	end
	Game.prevSnake = {}
	for i, seg in ipairs(Game.snake) do
		Game.prevSnake[i] = { x = seg.x, y = seg.y }
	end
	-- Neu huong cu dang dam thang vao tuong/chuong ngai thi tu dong be lai nhe sang huong an toan
	local head = Game.snake[1]
	local nx, ny = head.x + Game.dir.x, head.y + Game.dir.y
	if nx < 1 or nx > COLS or ny < 1 or ny > ROWS or isObstacleCell(nx, ny) then
		local candidates = (Game.dir.x ~= 0)
			and { { x = 0, y = -1 }, { x = 0, y = 1 } }
			or  { { x = -1, y = 0 }, { x = 1, y = 0 } }
		for _, cd in ipairs(candidates) do
			local tx, ty = head.x + cd.x, head.y + cd.y
			if tx >= 1 and tx <= COLS and ty >= 1 and ty <= ROWS and not isObstacleCell(tx, ty) then
				Game.dir = cd
				break
			end
		end
	end
	Game.turnQueue = {}
	Game.buffs.Invuln = 3.0
	spawnBoardPop(head.x, head.y, "BẤT TỬ 3.0s!", Color3.fromRGB(82, 236, 255))
	showToast("Hồi sinh tại chỗ! Bạn được BẤT TỬ trong 3 giây!", Color3.fromRGB(82, 236, 255), 2.5)
	Game.stepTimer = 0
	Game.paused = false
	UI.pauseCard.Visible = false
	UI.gameOverCard.Visible = false
	Game.playing = true
	syncSnakeNodes()
	updateHUD()
	renderSnakeSmooth(1)
end

local function startNewRun()
	settleRun()
	clearItems()
	clearSnakeVisuals()
	applyGameLayout()
	UI.gameOverCard.Visible = false
	UI.dpadFrame.Visible = state.Settings.ShowDpad

	Game.snake = { { x = 6, y = 7 }, { x = 5, y = 7 }, { x = 4, y = 7 }, { x = 3, y = 7 } }
	Game.prevSnake = {}
	for i, s in ipairs(Game.snake) do Game.prevSnake[i] = { x = s.x, y = s.y } end

	Game.dir = { x = 1, y = 0 }
	Game.turnQueue = {}
	Game.runScore, Game.runCoins, Game.runGems, Game.runRubies = 0, 0, 0, 0
	Game.runSettled = false
	Game.comboCount, Game.comboTimer, Game.mythicGemStep, Game.nextEventScore = 0, 0, 0, 250
	Game.buffs = { Double = 0, Ghost = 0, Magnet = 0, Speed = 0, Frenzy = 0, Reverse = 0, Shield = false, Invuln = 0 }
	Game.stepTimer, Game.powerSpawnTimer, Game.goldenSpawnTimer = 0, 4, 15
	if UI.fxLayer then for _, ch in ipairs(UI.fxLayer:GetChildren()) do ch:Destroy() end end
	if UI.boardStroke then
		local modeColors = {
			Classic = Color3.fromRGB(112, 86, 214),
			Portal  = Color3.fromRGB(58, 178, 232),
			Maze    = Color3.fromRGB(224, 96, 68),
			Turbo   = Color3.fromRGB(238, 194, 58),
		}
		UI.boardStroke.Color = modeColors[state.GameMode] or Color3.fromRGB(112, 86, 214)
	end
	Game.paused = false
	Game.playing = true

	buildMazeObstacles()
	syncSnakeNodes()
	ensureFoodExists()
	spawnItem("Coin", nil, 15)
	updateHUD()
	renderSnakeSmooth(1)
end

local function openLobby()
	settleRun()
	Game.playing = false
	Game.paused = false
	UI.pauseCard.Visible = false
	gamePage.Visible = false
	lobbyPage.Visible = true
	rebuildLobbyPreview()
	updateTopStats()
end

local function openGame()
	UI.modalOverlay.Visible = false
	activeModalTag = nil
	lobbyPage.Visible = false
	gamePage.Visible = true
	startNewRun()
end

local function stepSnakeLogic()
	if #Game.snake == 0 then return end
	if #Game.turnQueue > 0 then Game.dir = table.remove(Game.turnQueue, 1) end
	Game.prevSnake = {}
	for i, s in ipairs(Game.snake) do Game.prevSnake[i] = { x = s.x, y = s.y } end

	local head = Game.snake[1]
	local nx, ny = head.x + Game.dir.x, head.y + Game.dir.y

	local modeDef = getGameModeDef(state.GameMode)
	local canWrap = state.Settings.WallPass or (state.GameMode == "Portal") or Game.buffs.Ghost > 0 or Game.buffs.Invuln > 0
	if nx < 1 or nx > COLS or ny < 1 or ny > ROWS then
		if canWrap then
			if nx < 1 then nx = COLS elseif nx > COLS then nx = 1 end
			if ny < 1 then ny = ROWS elseif ny > ROWS then ny = 1 end
		elseif Game.buffs.Shield then
			Game.buffs.Shield = false
			Game.buffs.Invuln = 1.6
			if nx < 1 then nx = COLS elseif nx > COLS then nx = 1 end
			if ny < 1 then ny = ROWS elseif ny > ROWS then ny = 1 end
		else
			endRun("ĐỤNG TƯỜNG!")
			return
		end
	end

	if isObstacleCell(nx, ny) and Game.buffs.Ghost <= 0 and Game.buffs.Invuln <= 0 then
		if Game.buffs.Shield then
			Game.buffs.Shield = false
			Game.buffs.Invuln = 1.6
		else
			endRun("ĐỤNG CHƯỚNG NGẠI!")
			return
		end
	end

	if Game.buffs.Magnet > 0 then
		for _, it in ipairs(Game.boardItems) do
			if it.Type == "Food" or it.Type == "GoldenFood" or it.Type == "Coin" or it.Type == "Gem" or it.Type == "Ruby" or it.Type == "Chest" then
				local dist = math.abs(it.X - nx) + math.abs(it.Y - ny)
				if dist > 0 and dist <= 3 then
					if it.X < nx then it.X += 1 elseif it.X > nx then it.X -= 1 end
					if it.Y < ny then it.Y += 1 elseif it.Y > ny then it.Y -= 1 end
					local cx, cy = cellToCenter(it.X, it.Y)
					it.Node.Position = UDim2.fromOffset(cx, cy)
				end
			end
		end
	end

	local skin = getSkinById(state.EquippedSkin)
	local skinCoinMult = skin.CoinMult or 1.0
	local grew = false

	for i = #Game.boardItems, 1, -1 do
		local it = Game.boardItems[i]
		if it.X == nx and it.Y == ny then
			local modeMult = modeDef.Mult or 1.0
			local mult = (Game.buffs.Double > 0 and 2 or 1) * (Game.buffs.Speed > 0 and 1.5 or 1) * (Game.buffs.Frenzy > 0 and 1.35 or 1) * modeMult
			if it.Type == "Food" or it.Type == "GoldenFood" then
				local isGold = (it.Type == "GoldenFood")
				grew = true
				Game.comboCount = math.min(5, Game.comboCount + 1)
				Game.comboTimer = 3.5
				if Game.comboCount >= 4 then addQuestProgress("combo", 1, true) end
				local comboMult = 1 + ((Game.comboCount - 1) * 0.2)
				local goldMult = isGold and 2 or 1
				local addSc = math.floor(it.Data.Score * mult * comboMult * goldMult)
				local addCn = math.floor(it.Data.Coins * mult * skinCoinMult * comboMult * goldMult)
				Game.runScore += addSc
				Game.runCoins += addCn
				if isGold then
					spawnBoardPop(nx, ny, "TÁO VÀNG +" .. formatNum(addSc), Color3.fromRGB(246, 212, 66))
				elseif Game.comboCount >= 2 then
					spawnBoardPop(nx, ny, "x" .. Game.comboCount .. " +" .. formatNum(addSc), THEME.TextGold)
				else
					spawnBoardPop(nx, ny, "+" .. formatNum(addSc), it.Data.Top or THEME.TextGreen)
				end
				if Game.runScore >= 1500 and not state.OwnedSkins["free_celestial"] then
					state.OwnedSkins["free_celestial"] = true
					saveData()
					showToast("Mở khóa Skin Miễn Phí: Thần Long Cực Hạn!", THEME.TextGold, 4.0)
				end
				addQuestProgress("eat", 1, false)
				addQuestProgress("eat_pro", 1, false)
				addQuestProgress("eat_god", 1, false)
				addQuestProgress("score", Game.runScore, true)
				addQuestProgress("score_pro", Game.runScore, true)
				addQuestProgress("score_god", Game.runScore, true)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			elseif it.Type == "Coin" then
				local addCn = math.floor(30 * mult * skinCoinMult)
				Game.runCoins += addCn
				Game.runScore += math.floor(15 * mult)
				spawnBoardPop(nx, ny, "+" .. formatNum(addCn) .. " Xu", THEME.TextGold)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			elseif it.Type == "Gem" then
				local addGm = math.max(1, math.floor((2 + (skin.GemAdd or 0)) * modeMult + 0.5))
				Game.runGems += addGm
				Game.runScore += math.floor(30 * mult)
				spawnBoardPop(nx, ny, "+" .. formatNum(addGm) .. " KC", THEME.TextGem)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			elseif it.Type == "Ruby" then
				local addRb = (1 + (skin.RubyAdd or 0))
				Game.runRubies += addRb
				Game.runScore += math.floor(60 * mult)
				spawnBoardPop(nx, ny, "+" .. formatNum(addRb) .. " HN", THEME.TextRuby)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			elseif it.Type == "Chest" then
				local addCn = math.floor(120 * mult * skinCoinMult)
				local addGm = math.max(3, math.floor((3 + (skin.GemAdd or 0)) * modeMult + 0.5))
				local addRb = (1 + (skin.RubyAdd or 0))
				local addSc = math.floor(80 * mult)
				Game.runCoins += addCn
				Game.runGems += addGm
				Game.runRubies += addRb
				Game.runScore += addSc
				spawnBoardPop(nx, ny, "KHO BÁU +" .. formatNum(addCn) .. " Xu!", Color3.fromRGB(252, 214, 68))
				showToast("Mở Kho Báu Rồng: +" .. formatNum(addCn) .. " Xu · +" .. formatNum(addGm) .. " KC · +" .. formatNum(addRb) .. " HN", THEME.TextGold, 2.8)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			elseif it.Type == "Power" then
				local pId = it.Data.Id
				if pId == "Double" then
					Game.buffs.Double = getSkillDuration("Double")
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				elseif pId == "Ghost" then
					Game.buffs.Ghost = getSkillDuration("Ghost")
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				elseif pId == "Magnet" then
					Game.buffs.Magnet = getSkillDuration("Magnet")
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				elseif pId == "Speed" then
					Game.buffs.Speed = getSkillDuration("Speed")
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				elseif pId == "Frenzy" then
					Game.buffs.Frenzy = getSkillDuration("Frenzy")
					for _ = 1, 4 do spawnItem("Food", FOODS[math.random(1, 5)], 11) end
					for _ = 1, 2 do spawnItem("Coin", nil, 11) end
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				elseif pId == "Reverse" then
					Game.buffs.Reverse = 10.0
					spawnBoardPop(nx, ny, "ĐẢO NGƯỢC 10s!", Color3.fromRGB(236, 66, 172))
				elseif pId == "Bomb" then
					Game.runCoins = math.floor(Game.runCoins / 2)
					local keepLen = math.max(3, math.ceil(#Game.snake / 2))
					while #Game.snake > keepLen do
						table.remove(Game.snake)
						if #Game.prevSnake > keepLen then table.remove(Game.prevSnake) end
					end
					syncSnakeNodes()
					spawnBoardPop(nx, ny, "BÙM! -50% XU & ĐUÔI!", Color3.fromRGB(246, 62, 62))
				elseif pId == "Shield" then
					Game.buffs.Shield = true
					spawnBoardPop(nx, ny, it.Data.Name, it.Data.Color)
				end
				addQuestProgress("power", 1, false)
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			end
		end
	end

	if skin.GemBonus then
		local stepUnit = skin.GemStep or 150
		local curStep = math.floor(Game.runScore / stepUnit)
		if curStep > Game.mythicGemStep then
			Game.runGems += (curStep - Game.mythicGemStep)
			Game.mythicGemStep = curStep
		end
	end

	if Game.runScore >= (Game.nextEventScore or 250) then
		while Game.runScore >= (Game.nextEventScore or 250) do
			Game.nextEventScore = (Game.nextEventScore or 250) + 250
		end
		if math.random(1, 2) == 1 then
			for _ = 1, 6 do
				spawnItem("Coin", nil, 12)
			end
			showToast("SỰ KIỆN: MƯA VÀNG! 6 đồng xu vừa rơi xuống sân!", THEME.TextGold, 2.6)
		else
			spawnItem("Chest", nil, 13)
			showToast("SỰ KIỆN: KHO BÁU RỒNG xuất hiện! Ăn nhanh trong 13 giây!", Color3.fromRGB(250, 178, 56), 2.8)
		end
	end

	local tailSeg = Game.snake[#Game.snake]
	if tailSeg then
		spawnSupremeTailTrail(tailSeg.x, tailSeg.y, skin)
	end

	if not grew then
		table.remove(Game.snake)
	else
		table.insert(Game.prevSnake, Game.prevSnake[#Game.prevSnake])
	end

	if Game.buffs.Ghost <= 0 and Game.buffs.Invuln <= 0 then
		for _, seg in ipairs(Game.snake) do
			if seg.x == nx and seg.y == ny then
				if Game.buffs.Shield then
					Game.buffs.Shield = false
					Game.buffs.Invuln = 1.6
					break
				else
					endRun("TỰ CẮN THÂN!")
					return
				end
			end
		end
	end

	table.insert(Game.snake, 1, { x = nx, y = ny })
	syncSnakeNodes()
	ensureFoodExists()

	if grew then
		local roll = math.random(1, 100)
		local rubyCutoff = 35 + (skin.RubyChance or 0)
		if roll <= 24 then spawnItem("Coin", nil, 14)
		elseif roll <= 33 then spawnItem("Gem", nil, 12)
		elseif roll <= rubyCutoff then spawnItem("Ruby", nil, 10) end
	end
	updateHUD()
end

-- ============================================================
-- DIEU KHIEN CAM UNG NHAY (CHAM TUC THI + LUOT D-PAD + VUOT)
-- ============================================================
function SEC.run6()
	local dpadSliding = false
	local lastSlideDir = nil
	local swipeActive = false
	local swipeOrigin = nil

	local function triggerDpadDir(dx, dy, stroke)
		local key = dx .. "," .. dy
		if lastSlideDir == key then return end
		lastSlideDir = key
		queueTurn(dx, dy)
		flashDpadStroke(stroke)
	end

	local function handleDpadPoint(pos)
		if not Game.playing or Game.paused then return end
		local center = UI.dpadFrame.AbsolutePosition + (UI.dpadFrame.AbsoluteSize * 0.5)
		local diff = Vector2.new(pos.X - center.X, pos.Y - center.Y)
		if diff.Magnitude < 14 then return end
		if math.abs(diff.X) > math.abs(diff.Y) then
			if diff.X > 0 then triggerDpadDir(1, 0, UI.dRightStroke) else triggerDpadDir(-1, 0, UI.dLeftStroke) end
		else
			if diff.Y > 0 then triggerDpadDir(0, 1, UI.dDownStroke) else triggerDpadDir(0, -1, UI.dUpStroke) end
		end
	end

	local function bindInstantDpad(btn, dx, dy, stroke)
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				dpadSliding = true
				lastSlideDir = nil
				triggerDpadDir(dx, dy, stroke)
			end
		end)
	end

	bindInstantDpad(UI.dUp,    0, -1, UI.dUpStroke)
	bindInstantDpad(UI.dDown,  0,  1, UI.dDownStroke)
	bindInstantDpad(UI.dLeft, -1,  0, UI.dLeftStroke)
	bindInstantDpad(UI.dRight, 1,  0, UI.dRightStroke)

	UI.dpadFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dpadSliding = true
			lastSlideDir = nil
			handleDpadPoint(input.Position)
		end
	end)

	UI.board.InputBegan:Connect(function(input)
		if not Game.playing or Game.paused then return end
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			swipeActive = true
			swipeOrigin = input.Position
		end
	end)

	track(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		if dpadSliding and mainFrame.Visible and gamePage.Visible then
			handleDpadPoint(input.Position)
		end
		if swipeActive and swipeOrigin and Game.playing and not Game.paused then
			local delta = input.Position - swipeOrigin
			if delta.Magnitude >= 18 then
				if math.abs(delta.X) > math.abs(delta.Y) then
					if delta.X > 0 then queueTurn(1, 0) flashDpadStroke(UI.dRightStroke)
					else queueTurn(-1, 0) flashDpadStroke(UI.dLeftStroke) end
				else
					if delta.Y > 0 then queueTurn(0, 1) flashDpadStroke(UI.dDownStroke)
					else queueTurn(0, -1) flashDpadStroke(UI.dUpStroke) end
				end
				swipeOrigin = input.Position
			end
		end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dpadSliding = false
			lastSlideDir = nil
			swipeActive = false
			swipeOrigin = nil
		end
	end))
end
SEC.run6()

-- ============================================================
-- VONG LAP CHINH
-- ============================================================
local lastSecondCheck = 0
track(RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.05)

	local nowSec = os.time()
	if UI.modalOverlay.Visible and activeModalTag == "Wheel" and #wheelBulbs > 0 then
		local phase = math.floor(os.clock() * (wheelSpinning and 10 or 3)) % 2
		for idxB, b in ipairs(wheelBulbs) do
			if b and b.Parent then
				b.BackgroundColor3 = ((idxB + phase) % 2 == 0) and Color3.fromRGB(248, 240, 178) or Color3.fromRGB(218, 134, 34)
			end
		end
	end

	if nowSec ~= lastSecondCheck then
		lastSecondCheck = nowSec
		state.OnlineSeconds += 1
		updateFreeSpinsTick()
		refreshNotifDots()
		if state.OnlineSeconds % 30 == 0 then saveData() end
		if UI.modalOverlay.Visible and activeModalTag == "Gift" and activeGiftTab == "Online" then
			UI.modalTitle.Text = "QUÀ ONLINE  •  " .. formatMMSS(state.OnlineSeconds)
			if state.OnlineSeconds % 5 == 0 then openGift() end
		elseif UI.modalOverlay.Visible and activeModalTag == "Wheel" then
			if UI.liveWheelSpinsLbl and UI.liveWheelSpinsLbl.Parent then
				UI.liveWheelSpinsLbl.Text = "Lượt quay: " .. formatNum(state.Spins + state.FreeSpins)
			end
			if UI.liveWheelTimerLbl and UI.liveWheelTimerLbl.Parent then
				local remFree = math.max(0, state.NextFreeSpinUnix - nowSec)
				local freeStr = (state.FreeSpins >= FREE_SPIN_MAX)
					and ("Miễn phí: " .. state.FreeSpins .. "/15  •  Đã đầy")
					or ("Miễn phí: " .. state.FreeSpins .. "/15  •  Hồi sau " .. formatMMSS(remFree))
				UI.liveWheelTimerLbl.Text = freeStr
			end
		end
	end

	if mainFrame.Visible and lobbyPage.Visible and previewHead then
		local t = os.clock() * 3.2
		local skin = getSkinById(previewSkinId or state.EquippedSkin)
		local hx = 266
		local hy = 43 + math.sin(t) * 12
		previewHead.Position = UDim2.fromOffset(hx, hy)
		if previewApple and previewApple.Parent then
			previewApple.Position = UDim2.fromOffset(326, 43 + math.sin(t * 1.3 + 1.1) * 7)
		end
		previewHead.Rotation = math.cos(t) * 14
		if skin.Rainbow then
			previewHead.BackgroundColor3 = Color3.fromHSV((os.clock() * 0.4) % 1, 0.72, 0.85)
		end
		local gTick = skin.Glitch and math.floor(os.clock() * 10) or 0
		for i, seg in ipairs(previewSegs) do
			local sx = hx - (i * 17)
			local sy = 43 + math.sin(t - i * 0.42) * 12
			seg.Position = UDim2.fromOffset(sx, sy)
			if skin.Rainbow then
				seg.BackgroundColor3 = Color3.fromHSV((os.clock() * 0.4 + i * 0.07) % 1, 0.72, 0.85)
			elseif skin.Glitch then
				local m = (gTick + i) % 3
				seg.BackgroundColor3 = (m == 0) and skin.Body1 or ((m == 1) and skin.Body2 or skin.Body3)
			end
		end
	end

	if not mainFrame.Visible or not gamePage.Visible or not Game.playing or Game.paused then return end

	local hudChanged = false
	for _, key in ipairs({ "Double", "Ghost", "Magnet", "Speed", "Frenzy", "Reverse", "Invuln" }) do
		if Game.buffs[key] > 0 then
			Game.buffs[key] = math.max(0, Game.buffs[key] - dt)
			hudChanged = true
		end
	end

	if Game.comboTimer > 0 then
		Game.comboTimer = math.max(0, Game.comboTimer - dt)
		if Game.comboTimer == 0 then
			Game.comboCount = 0
		end
		hudChanged = true
	end

	for i = #Game.boardItems, 1, -1 do
		local it = Game.boardItems[i]
		if it.Life then
			it.Life -= dt
			if it.Life <= 2.5 then
				local blink = (math.floor(os.clock() * 8) % 2 == 0)
				it.Node.Visible = not blink
			end
			if it.Life <= 0 then
				it.Node:Destroy()
				table.remove(Game.boardItems, i)
			end
		end
	end

	Game.powerSpawnTimer -= dt
	if Game.powerSpawnTimer <= 0 then
		Game.powerSpawnTimer = math.random(8, 13)
		spawnItem("Power", POWERUPS[math.random(1, #POWERUPS)], 10)
	end

	Game.goldenSpawnTimer -= dt
	if Game.goldenSpawnTimer <= 0 then
		Game.goldenSpawnTimer = math.random(16, 22)
		spawnItem("GoldenFood", FOODS[6], 9)
	end

	local baseSpeeds = { 0.30, 0.23, 0.15 }
	local modeDef = getGameModeDef(state.GameMode)
	local speed = (baseSpeeds[state.Settings.SpeedMode] or 0.23) * (modeDef.SpeedMult or 1.0)
	speed = math.max(0.105, speed - math.min(0.032, Game.runScore * 0.000055))
	if Game.buffs.Speed > 0 then speed *= 0.78 end
	Game.stepDuration = speed

	Game.stepTimer += dt
	while Game.stepTimer >= Game.stepDuration and Game.playing do
		Game.stepTimer -= Game.stepDuration
		stepSnakeLogic()
	end

	if Game.playing then
		local alpha = state.Settings.SmoothMove and math.clamp(Game.stepTimer / Game.stepDuration, 0, 1) or 1
		renderSnakeSmooth(alpha)
		if Game.snakeNodes and Game.snakeNodes[1] then
			local isInv = (Game.buffs.Invuln > 0)
			Game.snakeNodes[1].BackgroundTransparency = isInv and ((math.floor(os.clock() * 14) % 2 == 0) and 0.42 or 0) or 0
		end
		if hudChanged then updateHUD() end
	end
end))

-- ============================================================
-- KET NOI NUT BAM, PHIM TAT & LUU KHI DONG
-- ============================================================
UI.playBtn.MouseButton1Click:Connect(openGame)
UI.skinPrevBtn.MouseButton1Click:Connect(function() cycleLobbySkin(-1) end)
UI.skinNextBtn.MouseButton1Click:Connect(function() cycleLobbySkin(1) end)
UI.lobbyBuyBtn.MouseButton1Click:Connect(function()
	local skin = getSkinById(previewSkinId or state.EquippedSkin)
	if state.OwnedSkins[skin.Id] then
		state.EquippedSkin = skin.Id
		saveData()
		rebuildLobbyPreview(false)
		return
	end
	if skin.FreeOnly then
		showToast("Skin miễn phí độc quyền! Cách mở: " .. (skin.UnlockText or "Sự kiện"), THEME.TextGold, 3.0)
		return
	end
	local bought = false
	if skin.Currency == "Coins" and state.Coins >= skin.Price then
		state.Coins -= skin.Price
		bought = true
	elseif skin.Currency == "Gems" and state.Gems >= skin.Price then
		state.Gems -= skin.Price
		bought = true
	elseif skin.Currency == "Rubies" and state.Rubies >= skin.Price then
		state.Rubies -= skin.Price
		bought = true
	end
	if bought then
		state.OwnedSkins[skin.Id] = true
		state.EquippedSkin = skin.Id
		updateTopStats()
		saveData()
		rebuildLobbyPreview(false)
		showToast("Đã mua và trang bị " .. skin.Name .. "!", THEME.TextGreen, 3.0)
	else
		showToast("Không đủ tiền để mua " .. skin.Name .. "!", THEME.TextRed, 2.4)
		local oldTxt = UI.lobbyBuyLbl.Text
		UI.lobbyBuyLbl.Text = "KHÔNG ĐỦ!"
		task.delay(0.8, function()
			if UI.lobbyBuyLbl and UI.lobbyBuyLbl.Parent and UI.lobbyBuyBtn.Visible then
				UI.lobbyBuyLbl.Text = oldTxt
			end
		end)
	end
end)
local function setGamePaused(val)
	if not Game.playing then
		Game.paused = false
			UI.pauseCard.Visible = false
		return
	end
	Game.paused = val
	if val then
		UI.pauseStats.Text = string.format(
			"Điểm hiện tại: %d\nThưởng tạm tính: +%d Xu  |  +%d KC",
			Game.runScore, Game.runCoins, Game.runGems
		)
		UI.pauseCard.Visible = not UI.gameOverCard.Visible
	else
		UI.pauseCard.Visible = false
	end
end

UI.goReplayBtn.MouseButton1Click:Connect(startNewRun)
UI.pauseReplayBtn.MouseButton1Click:Connect(startNewRun)
UI.revCoinBtn.MouseButton1Click:Connect(function() reviveRun(false) end)
UI.revGemBtn.MouseButton1Click:Connect(function() reviveRun(true) end)
UI.goLobbyBtn.MouseButton1Click:Connect(openLobby)
UI.pauseLobbyBtn.MouseButton1Click:Connect(openLobby)
UI.pauseResumeBtn.MouseButton1Click:Connect(function() setGamePaused(false) end)

UI.pauseBtn.MouseButton1Click:Connect(function()
	if not Game.playing then return end
	setGamePaused(not Game.paused)
end)

local function minimizeMenu()
	if Game.playing then setGamePaused(true) end
	local tw = TweenService:Create(uiScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.05 })
	tw:Play()
	tw.Completed:Connect(function()
		if uiScale.Scale < 0.1 then
			mainFrame.Visible = false
			fullBackdrop.Visible = false
			floatBtn.Visible = true
		end
	end)
end

local function restoreMenu()
	floatBtn.Visible = false
	mainFrame.Visible = true
	fullBackdrop.Visible = true
	uiScale.Scale = 0.1
	TweenService:Create(uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = calcScale() }):Play()
end

UI.minBtn.MouseButton1Click:Connect(minimizeMenu)
floatBtn.MouseButton1Click:Connect(function()
	if not floatDragged then restoreMenu() end
end)

local function destroyMenu()
	settleRun()
	saveData()
	screenGui:Destroy()
end
local exitConfirmOverlay = Instance.new("Frame")
exitConfirmOverlay.Size = UDim2.fromScale(1, 1)
exitConfirmOverlay.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
exitConfirmOverlay.BackgroundTransparency = 0.34
exitConfirmOverlay.Visible = false
exitConfirmOverlay.Active = true
exitConfirmOverlay.ZIndex = 90
exitConfirmOverlay.Parent = mainFrame

local exitCard = Instance.new("Frame")
exitCard.Size = UDim2.fromOffset(360, 186)
exitCard.Position = UDim2.fromScale(0.5, 0.5)
exitCard.AnchorPoint = Vector2.new(0.5, 0.5)
exitCard.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
exitCard.BorderSizePixel = 0
exitCard.ZIndex = 91
exitCard.Parent = exitConfirmOverlay
addCorner(exitCard, 16)
addStroke(exitCard, Color3.fromRGB(224, 76, 92), 2.4)
addGradient(exitCard, Color3.fromRGB(32, 34, 66), Color3.fromRGB(16, 18, 36), 90)

local exitTitle = Instance.new("TextLabel")
exitTitle.Size = UDim2.new(1, -24, 0, 34)
exitTitle.Position = UDim2.fromOffset(12, 14)
exitTitle.BackgroundTransparency = 1
exitTitle.Text = "THOÁT GAME?"
exitTitle.TextColor3 = THEME.TextGold
exitTitle.Font = THEME.FontHead
exitTitle.TextSize = 20
exitTitle.ZIndex = 92
exitTitle.Parent = exitCard
addTextOutline(exitTitle, 1.8, THEME.Outline)

local exitDesc = Instance.new("TextLabel")
exitDesc.Size = UDim2.new(1, -32, 0, 48)
exitDesc.Position = UDim2.fromOffset(16, 54)
exitDesc.BackgroundTransparency = 1
exitDesc.Text = "Bạn có muốn thoát khỏi Rắn Săn Mồi không?\nDữ liệu của bạn đã được lưu tự động."
exitDesc.TextColor3 = THEME.TextMain
exitDesc.Font = THEME.FontBody
exitDesc.TextSize = 13
exitDesc.TextWrapped = true
exitDesc.ZIndex = 92
exitDesc.Parent = exitCard

local exitStayBtn = makeArcadeBtn(
	exitCard, "Ở LẠI",
	UDim2.fromOffset(146, 44), UDim2.fromOffset(22, 122),
	Color3.fromRGB(64, 198, 86), Color3.fromRGB(28, 134, 48), 12,
	{ TextSize = 15, ZIndex = 92, Depth = 4, Stroke = 2.0 }
)
local exitYesBtn = makeArcadeBtn(
	exitCard, "THOÁT",
	UDim2.fromOffset(146, 44), UDim2.fromOffset(192, 122),
	Color3.fromRGB(224, 66, 74), Color3.fromRGB(158, 28, 36), 12,
	{ TextSize = 15, ZIndex = 92, Depth = 4, Stroke = 2.0 }
)

local function openExitConfirm()
	if Game.playing and not Game.paused then
		setGamePaused(true)
	end
	exitConfirmOverlay.Visible = true
end

exitStayBtn.MouseButton1Click:Connect(function()
	exitConfirmOverlay.Visible = false
end)
exitYesBtn.MouseButton1Click:Connect(function()
	exitConfirmOverlay.Visible = false
	destroyMenu()
end)

UI.closeBtn.MouseButton1Click:Connect(openExitConfirm)
UI.exitBtn.MouseButton1Click:Connect(openExitConfirm)

track(UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then minimizeMenu() else restoreMenu() end
		return
	end
	if not mainFrame.Visible or not gamePage.Visible then return end
	if input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.W then
		queueTurn(0, -1) flashDpadStroke(UI.dUpStroke)
	elseif input.KeyCode == Enum.KeyCode.Down or input.KeyCode == Enum.KeyCode.S then
		queueTurn(0, 1) flashDpadStroke(UI.dDownStroke)
	elseif input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.A then
		queueTurn(-1, 0) flashDpadStroke(UI.dLeftStroke)
	elseif input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.D then
		queueTurn(1, 0) flashDpadStroke(UI.dRightStroke)
	elseif (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.P) and Game.playing then
		setGamePaused(not Game.paused)
	end
end))

local cam = workspace.CurrentCamera
if cam then
	track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if mainFrame.Visible then applyWindowScale() end
	end))
end

screenGui.Destroying:Connect(function()
	Game.playing = false
	for _, c in ipairs(connections) do
		if c.Connected then c:Disconnect() end
	end
end)

rebuildLobbyPreview()
updateTopStats()
if not hadSavedData then saveData() end
end)
if not _ok then
	warn("[SnakeArcade v10.12 ERROR]: " .. tostring(_err))
end
