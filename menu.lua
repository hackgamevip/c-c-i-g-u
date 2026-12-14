-- ============================================================
-- THU THANH 2D (TOWER DEFENSE) v12.14 - KHO DO + NUT TRON 3D + HOI MAU THANH + 3 SAO MAP + TOGGLE + XAC NHAN THOAT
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
local GUI_NAME = "ThuThanh2D_Standalone"
local SAVE_FILE = "ThuThanh2D_Save_" .. tostring(player.UserId) .. ".json"

local THEME = {
	Outline    = Color3.fromRGB(10, 12, 20),
	TextMain   = Color3.fromRGB(214, 218, 224),
	TextMuted  = Color3.fromRGB(154, 164, 184),
	TextGold   = Color3.fromRGB(214, 180, 64),
	TextCyan   = Color3.fromRGB(98, 192, 212),
	TextGreen  = Color3.fromRGB(104, 198, 134),
	TextRed    = Color3.fromRGB(212, 98, 104),
	TextPurple = Color3.fromRGB(182, 132, 216),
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
if oldGui then pcall(function() oldGui:Destroy() end) end

local connections = {}
local FN = {}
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
-- CAU HINH BAN DO, THAP THU & QUAI VAT
-- ============================================================
local COLS, ROWS, CELL = 14, 9, 40
local BASE_W, BASE_H = 740, 464

local MAPS = {
	{
		Id = "meadow", Name = "Thảo Nguyên Xanh", Diff = "Dễ", Waves = 12, StartGold = 240, StartLives = 20,
		Grass1 = Color3.fromRGB(36, 98, 56), Grass2 = Color3.fromRGB(32, 88, 50),
		PathCol = Color3.fromRGB(164, 134, 88), PathBorder = Color3.fromRGB(118, 92, 58),
		Waypoints = {
			{1, 2}, {4, 2}, {4, 7}, {8, 7}, {8, 2}, {12, 2}, {12, 6}, {14, 6}
		},
	},
	{
		Id = "desert", Name = "Sa Mạc Lửa", Diff = "Trung Bình", Waves = 15, StartGold = 260, StartLives = 18,
		Grass1 = Color3.fromRGB(132, 98, 56), Grass2 = Color3.fromRGB(120, 88, 48),
		PathCol = Color3.fromRGB(88, 66, 48), PathBorder = Color3.fromRGB(62, 44, 34),
		Waypoints = {
			{1, 5}, {3, 5}, {3, 2}, {7, 2}, {7, 8}, {11, 8}, {11, 3}, {14, 3}
		},
	},
	{
		Id = "citadel", Name = "Thành Trì Hắc Ám", Diff = "Khó", Waves = 18, StartGold = 300, StartLives = 15,
		Grass1 = Color3.fromRGB(34, 32, 56), Grass2 = Color3.fromRGB(28, 26, 48),
		PathCol = Color3.fromRGB(64, 52, 88), PathBorder = Color3.fromRGB(44, 34, 66),
		Waypoints = {
			{1, 1}, {13, 1}, {13, 4}, {3, 4}, {3, 8}, {11, 8}, {11, 6}, {14, 6}
		},
	},
	{
		Id = "heroic_boss", Name = "Đấu Trường Cuối Cùng", Diff = "Siêu Khó", Waves = 10, StartGold = 520, StartLives = 15,
		BossArena = true,
		Grass1 = Color3.fromRGB(58, 22, 36), Grass2 = Color3.fromRGB(48, 18, 30),
		PathCol = Color3.fromRGB(102, 44, 54), PathBorder = Color3.fromRGB(192, 138, 46),
		Waypoints = {
			{1, 2}, {12, 2}, {12, 5}, {2, 5}, {2, 8}, {13, 8}, {13, 6}, {14, 6}
		},
	},
	{
		Id = "endless", Name = "Vô Tận", Diff = "Vô Hạn", Waves = 999, StartGold = 320, StartLives = 20,
		Endless = true,
		Grass1 = Color3.fromRGB(26, 48, 66), Grass2 = Color3.fromRGB(22, 40, 56),
		PathCol = Color3.fromRGB(72, 82, 108), PathBorder = Color3.fromRGB(98, 186, 214),
		Waypoints = {
			{1, 3}, {5, 3}, {5, 7}, {9, 7}, {9, 2}, {13, 2}, {13, 6}, {14, 6}
		},
	},
}

local STAGE_PATH_VARIANTS = {
	{ {1, 2}, {12, 2}, {12, 5}, {3, 5}, {3, 8}, {14, 8} },
	{ {1, 7}, {3, 7}, {3, 2}, {6, 2}, {6, 7}, {9, 7}, {9, 2}, {12, 2}, {12, 6}, {14, 6} },
	{ {1, 8}, {11, 8}, {11, 5}, {2, 5}, {2, 2}, {14, 2} },
	{ {1, 2}, {3, 2}, {3, 8}, {6, 8}, {6, 3}, {10, 3}, {10, 8}, {13, 8}, {13, 4}, {14, 4} },
	{ {1, 2}, {6, 2}, {6, 5}, {2, 5}, {2, 8}, {9, 8}, {9, 2}, {14, 2} },
	{ {1, 4}, {3, 4}, {3, 1}, {7, 1}, {7, 6}, {4, 6}, {4, 9}, {11, 9}, {11, 3}, {14, 3} },
	{ {1, 5}, {4, 5}, {4, 8}, {11, 8}, {11, 5}, {7, 5}, {7, 2}, {14, 2} },
	{ {1, 1}, {5, 1}, {5, 4}, {9, 4}, {9, 8}, {13, 8}, {13, 3}, {14, 3} },
}

local TOWERS = {
	{
		Id = "archer", Name = "Cung Thủ", Cost = 70, UpgradeCost = 65,
		Damage = 18, Range = 136, FireRate = 0.60, ProjSpeed = 450,
		Kind = "Arrow", BaseCol = Color3.fromRGB(64, 176, 92), TopCol = Color3.fromRGB(168, 118, 56),
		Accent = Color3.fromRGB(214, 186, 86), Desc = "Bắn nhanh, tầm rộng, mở trận ổn định"
	},
	{
		Id = "frost", Name = "Băng Giá", Cost = 100, UpgradeCost = 90,
		Damage = 14, Range = 130, FireRate = 0.88, ProjSpeed = 360, Slow = 0.40, SlowDur = 2.4,
		Kind = "Frost", BaseCol = Color3.fromRGB(54, 152, 212), TopCol = Color3.fromRGB(132, 206, 224),
		Accent = Color3.fromRGB(182, 222, 232), Desc = "Làm chậm quái 40% giữ nhịp phòng thủ"
	},
	{
		Id = "cannon", Name = "Đại Bác", Cost = 140, UpgradeCost = 120,
		Damage = 46, Range = 124, FireRate = 1.35, ProjSpeed = 300, Splash = 60,
		Kind = "Bomb", BaseCol = Color3.fromRGB(196, 82, 54), TopCol = Color3.fromRGB(58, 62, 76),
		Accent = Color3.fromRGB(218, 128, 48), Desc = "Nổ diện rộng dọn đàn quái đông"
	},
	{
		Id = "poison", Name = "Tháp Độc", Cost = 160, UpgradeCost = 135,
		Damage = 18, Range = 134, FireRate = 0.86, ProjSpeed = 370, PoisonDps = 16, PoisonDur = 3.6,
		Kind = "Poison", BaseCol = Color3.fromRGB(48, 168, 72), TopCol = Color3.fromRGB(32, 92, 46),
		Accent = Color3.fromRGB(118, 224, 72), Desc = "Độc rút máu bền bỉ khắc chế quái trâu"
	},
	{
		Id = "barracks", Name = "Bộ Binh", Cost = 180, UpgradeCost = 150,
		Damage = 28, Range = 140, FireRate = 0.98,
		Kind = "Barracks", BaseCol = Color3.fromRGB(78, 118, 184), TopCol = Color3.fromRGB(214, 178, 66),
		Accent = Color3.fromRGB(112, 206, 238), Desc = "Triệu hồi 2 bộ binh chạy ra từ tháp, tự hồi máu & chặn quái"
	},
	{
		Id = "buff", Name = "Tháp Buff", Cost = 210, UpgradeCost = 175,
		Damage = 0, Range = 136, FireRate = 1.0, BuffDmg = 0.22, BuffRate = 0.15,
		Kind = "Buff", BaseCol = Color3.fromRGB(204, 156, 38), TopCol = Color3.fromRGB(226, 204, 102),
		Accent = Color3.fromRGB(232, 212, 84), Desc = "Tăng +22% ST hoặc Tầm cho tháp quanh nó"
	},
	{
		Id = "sniper", Name = "Bắn Tỉa", Cost = 240, UpgradeCost = 195,
		Damage = 180, Range = 320, FireRate = 3.50, CritChance = 0.45,
		Kind = "Sniper", BaseCol = Color3.fromRGB(56, 72, 92), TopCol = Color3.fromRGB(196, 204, 214),
		Accent = Color3.fromRGB(232, 72, 62), Desc = "Tầm xa 320, 180 ST, 45% Headshot x3 sát thương & xuyên giáp"
	},
	{
		Id = "tesla", Name = "Lôi Điện", Cost = 270, UpgradeCost = 220,
		Damage = 40, Range = 142, FireRate = 0.90, Chain = 3,
		Kind = "Lightning", BaseCol = Color3.fromRGB(142, 72, 212), TopCol = Color3.fromRGB(214, 192, 62),
		Accent = Color3.fromRGB(112, 204, 228), Desc = "Sét chuỗi giật lan 3 mục tiêu liên tiếp"
	},
	{
		Id = "flame", Name = "Tháp Lửa", Cost = 300, UpgradeCost = 240,
		Damage = 33, Range = 72, FireRate = 0.10, Splash = 46, BurnDps = 18, BurnDur = 3.2,
		Kind = "Flame", BaseCol = Color3.fromRGB(218, 72, 34), TopCol = Color3.fromRGB(244, 172, 42),
		Accent = Color3.fromRGB(252, 212, 64), Desc = "Tầm ngắn, phun hàng lửa siêu tốc 0.1s & thiêu đốt theo giây"
	},
	{
		Id = "laser", Name = "Laze Thần", Cost = 2000, UpgradeCost = 1200,
		Damage = 139, Range = 172, FireRate = 1.00,
		Kind = "Laser", BaseCol = Color3.fromRGB(204, 58, 118), TopCol = Color3.fromRGB(224, 184, 54),
		Accent = Color3.fromRGB(228, 92, 168), Desc = "C1-3 bắn thường (1.0s); lên C4+ bắn siêu tốc liên tục đa tia"
	},
}

-- 2 LOAI BAY DAT TREN DUONG DI
local TRAPS = {
	spike = { Id = "spike", Name = "Bẫy Gai", Cost = 45, Damage = 115, Uses = 7, Slow = 0.38, Color = Color3.fromRGB(168, 178, 196) },
	mine  = { Id = "mine",  Name = "Mìn Nổ",  Cost = 75, Damage = 420, Uses = 1, Splash = 82, Color = Color3.fromRGB(224, 68, 56) },
}

-- CUA HANG HIEU UNG THAP & VU NO (MUA BANG SAO)
local TD_SKINS = {
	{ Id = "default", Name = "Mặc Định",        Cost = 0,  Desc = "Hiệu ứng nguyên bản",               Aura = nil },
	{ Id = "golden",  Name = "Hoàng Kim Rực Rỡ", Cost = 15, Desc = "Hào quang & sóng nổ vàng kim rực rỡ", Aura = Color3.fromRGB(232, 196, 56) },
	{ Id = "cyber",   Name = "Cyber Neon",       Cost = 25, Desc = "Hiệu ứng năng lượng xanh lam Neon",   Aura = Color3.fromRGB(72, 218, 232) },
	{ Id = "void",    Name = "Hư Không Huyền Bí",Cost = 35, Desc = "Hào quang & sóng nổ tím Hư Không",    Aura = Color3.fromRGB(192, 82, 236) },
}

local function getTdSkin(id)
	for _, s in ipairs(TD_SKINS) do
		if s.Id == id then return s end
	end
	return TD_SKINS[1]
end

local DIFFICULTIES = {
	{ Id = "easy",   Name = "Dễ",          Lives = 25, HpMult = 0.85, SpdMult = 0.95, GoldBonus = 0,   StarMult = 1.00, Color = Color3.fromRGB(82, 206, 108),  Top = Color3.fromRGB(64, 196, 92),  Bot = Color3.fromRGB(28, 134, 54) },
	{ Id = "normal", Name = "Bình Thường", Lives = 20, HpMult = 1.25, SpdMult = 1.04, GoldBonus = 60,  StarMult = 1.65, Color = Color3.fromRGB(84, 178, 228),  Top = Color3.fromRGB(54, 152, 214), Bot = Color3.fromRGB(28, 92, 164) },
	{ Id = "hard",   Name = "Khó",         Lives = 15, HpMult = 1.70, SpdMult = 1.10, GoldBonus = 130, StarMult = 2.50, Color = Color3.fromRGB(228, 148, 56),  Top = Color3.fromRGB(218, 94, 52),  Bot = Color3.fromRGB(154, 42, 32) },
}

local function getDiffDef(id)
	for _, d in ipairs(DIFFICULTIES) do
		if d.Id == id then return d end
	end
	return DIFFICULTIES[2]
end

local ENEMIES = {
	slime            = { Name = "Slime Xanh",        HP = 105,   Speed = 56, Reward = 12,  Size = 22, Color = Color3.fromRGB(72, 198, 96),   Eye = Color3.fromRGB(20, 26, 22),   Damage = 1 },
	goblin           = { Name = "Yêu Tinh Nhanh",    HP = 78,    Speed = 90, Reward = 14,  Size = 20, Color = Color3.fromRGB(214, 156, 48),  Eye = Color3.fromRGB(196, 46, 46),  Damage = 1 },
	spider           = { Name = "Nhện Bóng Đêm",     HP = 115,   Speed = 84, Reward = 16,  Size = 22, Color = Color3.fromRGB(46, 38, 56),    Eye = Color3.fromRGB(228, 48, 54),  Damage = 1 },
	bat              = { Name = "Dơi Ma Tím",        HP = 95,    Speed = 96, Reward = 16,  Size = 21, Color = Color3.fromRGB(118, 54, 178),  Eye = Color3.fromRGB(232, 92, 134), Damage = 1 },
	skeleton         = { Name = "Xương Khô",         HP = 175,   Speed = 60, Reward = 18,  Size = 23, Color = Color3.fromRGB(208, 212, 220), Eye = Color3.fromRGB(22, 24, 34),   Damage = 1 },
	knight           = { Name = "Hiệp Sĩ Giáp",      HP = 310,   Speed = 44, Reward = 23,  Size = 26, Color = Color3.fromRGB(122, 136, 162), Eye = Color3.fromRGB(76, 188, 216), Damage = 2 },
	scorpion         = { Name = "Bọ Cạp Sa Mạc",     HP = 350,   Speed = 55, Reward = 25,  Size = 26, Color = Color3.fromRGB(186, 128, 54),  Eye = Color3.fromRGB(64, 212, 86),  Damage = 2 },
	wraith           = { Name = "Ma Bóng Đêm",       HP = 210,   Speed = 76, Reward = 22,  Size = 24, Color = Color3.fromRGB(148, 86, 212),  Eye = Color3.fromRGB(220, 212, 228),Alpha = 0.25, Damage = 2 },
	orc              = { Name = "Chằn Tinh Orc",     HP = 520,   Speed = 42, Reward = 32,  Size = 28, Color = Color3.fromRGB(74, 132, 54),   Eye = Color3.fromRGB(224, 68, 48),  Damage = 2 },
	golem            = { Name = "Khổng Lồ Đá",       HP = 740,   Speed = 34, Reward = 42,  Size = 30, Color = Color3.fromRGB(156, 88, 62),   Eye = Color3.fromRGB(224, 182, 52), Damage = 3 },
	shielder         = { Name = "Quái Khiên",        HP = 460,   Speed = 48, Reward = 34,  Size = 27, Color = Color3.fromRGB(58, 122, 208),  Eye = Color3.fromRGB(238, 246, 255), Shielded = true, Damage = 2 },
	healer           = { Name = "Quái Hồi Máu",      HP = 320,   Speed = 54, Reward = 36,  Size = 25, Color = Color3.fromRGB(58, 188, 128),  Eye = Color3.fromRGB(255, 246, 178), Healer = true, Damage = 2 },
	boss             = { Name = "Rồng Hắc Ám",       HP = 2400,  Speed = 36, Reward = 150, Size = 36, Color = Color3.fromRGB(198, 42, 66),   Eye = Color3.fromRGB(232, 196, 56), Boss = true, Damage = 5 },
	cerberus         = { Name = "Chó Địa Ngục 3 Đầu",HP = 3600,  Speed = 40, Reward = 205, Size = 38, Color = Color3.fromRGB(178, 36, 42),   Eye = Color3.fromRGB(234, 186, 48), Boss = true, Damage = 5 },
	lich_boss        = { Name = "Pháp Sư Xương",     HP = 4400,  Speed = 34, Reward = 235, Size = 38, Color = Color3.fromRGB(54, 34, 78),    Eye = Color3.fromRGB(118, 232, 134),Boss = true, HeroBoss = true, Damage = 6 },
	titan_boss       = { Name = "Chúa Quỷ Dung Nham",HP = 5400,  Speed = 32, Reward = 270, Size = 39, Color = Color3.fromRGB(142, 34, 28),   Eye = Color3.fromRGB(236, 152, 44), Boss = true, Damage = 6 },
	dark_knight_boss = { Name = "Hắc Kỵ Sĩ Đen",     HP = 6800,  Speed = 36, Reward = 325, Size = 40, Color = Color3.fromRGB(36, 32, 46),    Eye = Color3.fromRGB(224, 48, 72),  Boss = true, Damage = 7 },
	phoenix_boss     = { Name = "Phượng Hoàng Lửa",  HP = 8400,  Speed = 38, Reward = 400, Size = 41, Color = Color3.fromRGB(218, 86, 36),   Eye = Color3.fromRGB(238, 214, 72), Boss = true, HeroBoss = true, Damage = 8 },
	hero_boss        = { Name = "Đế Vương Hư Không", HP = 11500, Speed = 30, Reward = 490, Size = 42, Color = Color3.fromRGB(48, 22, 88),    Eye = Color3.fromRGB(236, 196, 64), Boss = true, HeroBoss = true, Damage = 10 },
}

-- ============================================================
-- LUU & TAI KY LUC TU DONG
-- ============================================================
local canWriteFile = (typeof(writefile) == "function") and (typeof(readfile) == "function")
local saveState = {
	BestWave = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 },
	Wins = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 },
	TotalKills = 0,
	Stars = 15,
	Upgrades = { dmg = 0, gold = 0, lives = 0, skill = 0 },
	TowerUpgrades = { archer = 0, frost = 0, cannon = 0, poison = 0, buff = 0, tesla = 0, laser = 0, sniper = 0, barracks = 0, flame = 0 },
	SkillUpgrades = { meteor = 0, bliz = 0, void = 0, spike = 0, mine = 0, goldbag = 0 },
	StarMilestones = {},
	LowFx = false,
	HideDmgNum = false,
	Hide3D = false,
	LastFreeSpinDay = "",
	LoginStreak = 0,
	LastClaimDay = "",
	FreeTowers = {},
	MapStars = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 },
	StageUnlocked = { meadow = 1, desert = 1, citadel = 1, heroic_boss = 1, endless = 1 },
	StageStars = {},
	StageDiffUnlocked = {},
	SelectedStage = 1,
	Bag = { goldbag = 2 },
	SkillStock = { meteor = 3, bliz = 3, void = 2, spike = 4, mine = 3 },
	SelectedMap = 1,
	Difficulty = "normal",
	OwnedSkins = { default = true },
	EquippedSkin = "default",
	UsedCodes = {},
	FirstCleared = {},
	Perfect3Star = {},
	Quests = nil,
}

local function createDefaultQuests()
	return {
		{ Id = "kills",   Track = "kills", Title = "Tiêu diệt 50 quái vật",          Goal = 50,   Progress = 0, Reward = 18, Claimed = false },
		{ Id = "boss",    Track = "boss",  Title = "Hạ gục 2 Boss bất kỳ",           Goal = 2,    Progress = 0, Reward = 22, Claimed = false },
		{ Id = "skill",   Track = "skill", Title = "Dùng kỹ năng hoặc bẫy 5 lần",    Goal = 5,    Progress = 0, Reward = 15, Claimed = false },
		{ Id = "build",   Track = "build", Title = "Xây dựng 12 tòa tháp",           Goal = 12,   Progress = 0, Reward = 15, Claimed = false },
		{ Id = "tier3",   Track = "tier3", Title = "Nâng 3 tháp lên Cấp 3",          Goal = 3,    Progress = 0, Reward = 18, Claimed = false },
		{ Id = "wave",    Track = "wave",  Title = "Vượt qua 10 đợt quái",           Goal = 10,   Progress = 0, Reward = 22, Claimed = false },
		{ Id = "win",     Track = "win",   Title = "Chiến thắng 2 ải bất kỳ",        Goal = 2,    Progress = 0, Reward = 30, Claimed = false },
		{ Id = "kills2",  Track = "kills", Title = "Tiêu diệt 250 quái vật",         Goal = 250,  Progress = 0, Reward = 42, Claimed = false },
		{ Id = "kills3",  Track = "kills", Title = "Tiêu diệt 1,000 quái vật",       Goal = 1000, Progress = 0, Reward = 95, Claimed = false },
		{ Id = "boss2",   Track = "boss",  Title = "Hạ gục 10 Boss bất kỳ",          Goal = 10,   Progress = 0, Reward = 58, Claimed = false },
		{ Id = "skill2",  Track = "skill", Title = "Dùng kỹ năng hoặc bẫy 25 lần",   Goal = 25,   Progress = 0, Reward = 36, Claimed = false },
		{ Id = "build2",  Track = "build", Title = "Xây dựng 50 tòa tháp",           Goal = 50,   Progress = 0, Reward = 40, Claimed = false },
		{ Id = "tier3_2", Track = "tier3", Title = "Nâng 15 tháp lên Cấp 3",         Goal = 15,   Progress = 0, Reward = 48, Claimed = false },
		{ Id = "wave2",   Track = "wave",  Title = "Vượt qua 50 đợt quái",           Goal = 50,   Progress = 0, Reward = 65, Claimed = false },
		{ Id = "win2",    Track = "win",   Title = "Chiến thắng 10 ải bất kỳ",       Goal = 10,   Progress = 0, Reward = 90, Claimed = false },
	}
end
saveState.Quests = createDefaultQuests()

local SHOP_SKILLS = {
	{ Id = "meteor",  Kind = "skill", Name = "Thiên Thạch",    Cost = 4, Img = "sk_meteor",  Desc = "Mưa thiên thạch giáng xuống toàn bản đồ", Color = Color3.fromRGB(224, 96, 46) },
	{ Id = "bliz",    Kind = "skill", Name = "Bão Tuyết",      Cost = 4, Img = "sk_bliz",    Desc = "Đóng băng toàn bộ quái trong 4 giây",     Color = Color3.fromRGB(54, 178, 228) },
	{ Id = "void",    Kind = "skill", Name = "Hố Đen",         Cost = 5, Img = "sk_void",    Desc = "Hút và nghiền nát quái trong 3.2 giây",   Color = Color3.fromRGB(168, 56, 224) },
	{ Id = "spike",   Kind = "skill", Name = "Bẫy Gai",        Cost = 3, Img = "icon_spike", Desc = "Đặt trên đường đi làm chậm & gây ST",     Color = Color3.fromRGB(142, 62, 212) },
	{ Id = "mine",    Kind = "skill", Name = "Mìn Nổ",         Cost = 4, Img = "icon_mine",  Desc = "Nổ lớn khi quái giẫm lên trên đường",     Color = Color3.fromRGB(214, 72, 46) },
	{ Id = "goldbag", Kind = "bag",   Name = "Túi Vàng Khẩn",  Cost = 5, Img = "icon_goldbag",  Desc = "Dùng trong trận nhận ngay +1,000 Vàng",     Color = Color3.fromRGB(232, 186, 46) },
}

local PERM_UPGRADES = {
	{ Key = "dmg",   Name = "Sát Thương Tháp",   Desc = "+8% sát thương mọi tháp mỗi cấp",   Max = 5, BaseCost = 10 },
	{ Key = "gold",  Name = "Kho Bạc Khởi Đầu",  Desc = "+40 Vàng đầu trận mỗi cấp",         Max = 5, BaseCost = 10 },
	{ Key = "lives", Name = "Gia Cố Thành Trì",  Desc = "+3 Máu Thành mỗi cấp",              Max = 5, BaseCost = 10 },
	{ Key = "skill", Name = "Thiên Thạch Nhanh", Desc = "-2 giây hồi chiêu mỗi cấp",         Max = 5, BaseCost = 12 },
}

local function getCacheRoot()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then return env end
	end
	return _G
end

local function saveData()
	local okEnc, encoded = pcall(function() return HttpService:JSONEncode(saveState) end)
	if not okEnc then return end
	getCacheRoot()["ThuThanh2D_JSON_" .. tostring(player.UserId)] = encoded
	if canWriteFile then pcall(writefile, SAVE_FILE, encoded) end
end

local function loadData()
	local rawJson = nil
	if canWriteFile then
		local okRead, content = pcall(readfile, SAVE_FILE)
		if okRead and type(content) == "string" and #content > 2 then rawJson = content end
	end
	if not rawJson then
		local mem = getCacheRoot()["ThuThanh2D_JSON_" .. tostring(player.UserId)]
		if type(mem) == "string" and #mem > 2 then rawJson = mem end
	end
	if rawJson then
		local okDec, tbl = pcall(function() return HttpService:JSONDecode(rawJson) end)
		if okDec and type(tbl) == "table" then
			if type(tbl.BestWave) == "table" then
				for k, v in pairs(tbl.BestWave) do
					if type(v) == "number" then saveState.BestWave[k] = v end
				end
			end
			if type(tbl.Wins) == "table" then
				for k, v in pairs(tbl.Wins) do
					if type(v) == "number" then saveState.Wins[k] = v end
				end
			end
			if type(tbl.TotalKills) == "number" then saveState.TotalKills = tbl.TotalKills end
			if type(tbl.Stars) == "number" then saveState.Stars = math.max(0, math.floor(tbl.Stars)) end
			if type(tbl.LowFx) == "boolean" then saveState.LowFx = tbl.LowFx end
			if type(tbl.HideDmgNum) == "boolean" then saveState.HideDmgNum = tbl.HideDmgNum end
			if type(tbl.Hide3D) == "boolean" then saveState.Hide3D = tbl.Hide3D end
			if type(tbl.LastFreeSpinDay) == "string" then saveState.LastFreeSpinDay = tbl.LastFreeSpinDay end
			if type(tbl.LoginStreak) == "number" then saveState.LoginStreak = math.clamp(math.floor(tbl.LoginStreak), 0, 7) end
			if type(tbl.LastClaimDay) == "string" then saveState.LastClaimDay = tbl.LastClaimDay end
			if type(tbl.FreeTowers) == "table" then for k, v in pairs(tbl.FreeTowers) do saveState.FreeTowers[tostring(k)] = math.max(0, math.floor(tonumber(v) or 0)) end end
			if type(tbl.StageUnlocked) == "table" then for k, v in pairs(tbl.StageUnlocked) do saveState.StageUnlocked[k] = math.clamp(tonumber(v) or 1, 1, 7) end end
			if type(tbl.StageStars) == "table" then for k, v in pairs(tbl.StageStars) do saveState.StageStars[k] = math.clamp(tonumber(v) or 0, 0, 3) end end
			if type(tbl.StageDiffUnlocked) == "table" then for k, v in pairs(tbl.StageDiffUnlocked) do saveState.StageDiffUnlocked[k] = math.clamp(tonumber(v) or 1, 1, 3) end end
			if type(tbl.SkillStock) == "table" then for k, v in pairs(tbl.SkillStock) do saveState.SkillStock[k] = math.max(0, math.floor(tonumber(v) or 0)) end end
			if type(tbl.UsedCodes) == "table" then for k, v in pairs(tbl.UsedCodes) do if v == true then saveState.UsedCodes[k] = true end end end
			if type(tbl.FirstCleared) == "table" then for k, v in pairs(tbl.FirstCleared) do if v == true then saveState.FirstCleared[k] = true end end end
			if type(tbl.Perfect3Star) == "table" then for k, v in pairs(tbl.Perfect3Star) do if v == true then saveState.Perfect3Star[k] = true end end end
			if type(tbl.StarMilestones) == "table" then for k, v in pairs(tbl.StarMilestones) do if v == true then saveState.StarMilestones[tostring(k)] = true end end end
			if saveState.Difficulty == "insane" or saveState.Difficulty == "hell" then saveState.Difficulty = "hard" end
			if type(tbl.MapStars) == "table" then
				for k, v in pairs(tbl.MapStars) do if type(v) == "number" then saveState.MapStars[k] = math.clamp(math.floor(v), 0, 3) end end
			end
			if type(tbl.Bag) == "table" then
				for k, v in pairs(tbl.Bag) do if type(v) == "number" and saveState.Bag[k] ~= nil then saveState.Bag[k] = math.max(0, math.floor(v)) end end
			end
			if type(tbl.TowerUpgrades) == "table" then
				for k, v in pairs(tbl.TowerUpgrades) do
					if type(v) == "number" and saveState.TowerUpgrades[k] ~= nil then saveState.TowerUpgrades[k] = math.clamp(math.floor(v), 0, 100) end
				end
			end
			if type(tbl.SkillUpgrades) == "table" then
				for k, v in pairs(tbl.SkillUpgrades) do
					if type(v) == "number" and saveState.SkillUpgrades[k] ~= nil then saveState.SkillUpgrades[k] = math.clamp(math.floor(v), 0, 100) end
				end
			end
			if type(tbl.Upgrades) == "table" then
				for k, v in pairs(tbl.Upgrades) do
					if type(v) == "number" and saveState.Upgrades[k] ~= nil then saveState.Upgrades[k] = math.clamp(math.floor(v), 0, 5) end
				end
			end
			if type(tbl.SelectedMap) == "number" then saveState.SelectedMap = math.clamp(tbl.SelectedMap, 1, #MAPS) end
			if type(tbl.Difficulty) == "string" then saveState.Difficulty = tbl.Difficulty end
			if type(tbl.OwnedSkins) == "table" then
				saveState.OwnedSkins = { default = true }
				for k, v in pairs(tbl.OwnedSkins) do if v == true then saveState.OwnedSkins[tostring(k)] = true end end
			end
			if type(tbl.EquippedSkin) == "string" and saveState.OwnedSkins[tbl.EquippedSkin] then saveState.EquippedSkin = tbl.EquippedSkin end
			if type(tbl.Quests) == "table" then
				for _, q in ipairs(saveState.Quests) do
					for _, sq in ipairs(tbl.Quests) do
						if type(sq) == "table" and sq.Id == q.Id then
							if type(sq.Progress) == "number" then q.Progress = sq.Progress end
							if type(sq.Claimed) == "boolean" then q.Claimed = sq.Claimed end
						end
					end
				end
			end
		end
	end
end
loadData()

-- ============================================================
-- TIEN ICH GIAO DIEN 2D CARTOON ARCADE
-- ============================================================
local UI = {}
local SEC = {}
local getMapImageAsset
local GFX = {}

local function addCorner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = obj
	return c
end

local function addStroke(obj, col, thick)
	local s = Instance.new("UIStroke")
	s.Color = col or THEME.Outline
	s.Thickness = thick or 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function addTextOutline(lbl, thick, col)
	local s = Instance.new("UIStroke")
	s.Color = col or THEME.Outline
	s.Thickness = thick or 1.6
	s.Parent = lbl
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
	return Color3.new(
		math.clamp(col.R * factor, 0, 1),
		math.clamp(col.G * factor, 0, 1),
		math.clamp(col.B * factor, 0, 1)
	)
end

local function lightenCol(col, amt)
	return Color3.new(
		math.clamp(col.R + (1 - col.R) * amt, 0, 1),
		math.clamp(col.G + (1 - col.G) * amt, 0, 1),
		math.clamp(col.B + (1 - col.B) * amt, 0, 1)
	)
end

local function add3DGloss(parent, radius, z, alpha)
	local gl = Instance.new("Frame")
	gl.Size = UDim2.new(1, -6, 0, math.min(20, math.max(8, (radius or 10))))
	gl.Position = UDim2.fromOffset(3, 2)
	gl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	gl.BackgroundTransparency = alpha or 0.84
	gl.BorderSizePixel = 0
	gl.ZIndex = z
	gl.Parent = parent
	addCorner(gl, math.max(4, (radius or 10) - 2))
	local gr = Instance.new("UIGradient")
	gr.Rotation = 90
	gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	gr.Parent = gl
	return gl
end

function FN.getStageStar(mapId, stageIdx, diffId)
	local dId = diffId or (saveState and saveState.Difficulty) or "easy"
	local baseKey = tostring(mapId) .. "_" .. tostring(stageIdx)
	local dKey = baseKey .. "_" .. tostring(dId)
	local v = saveState and saveState.StageStars and saveState.StageStars[dKey]
	if v ~= nil then return tonumber(v) or 0 end
	if dId == "easy" and saveState and saveState.StageStars then
		return tonumber(saveState.StageStars[baseKey]) or 0
	end
	return 0
end

function FN.getStepUpgradeCost(t, lv)
	if lv >= 3 then return 260 + (lv - 2) * 210 end
	return math.floor((t.Def.UpgradeCost or 100) * lv)
end

function FN.getMultiUpgradeCost(t, count)
	local total = 0
	for k = 0, (count or 1) - 1 do
		total += FN.getStepUpgradeCost(t, (t.Level or 1) + k)
	end
	return total
end

function FN.setBtnAfford(btn, face, afford, c1Ok, c2Ok)
	if not (btn and face) then return end
	pcall(function()
		local c1 = afford and (c1Ok or Color3.fromRGB(54, 206, 92)) or Color3.fromRGB(186, 46, 54)
		local c2 = afford and (c2Ok or Color3.fromRGB(22, 138, 54)) or Color3.fromRGB(118, 22, 30)
		btn.BackgroundColor3 = darkenCol(c2, 0.56)
		local g = face:FindFirstChildOfClass("UIGradient")
		if g then
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, lightenCol(c1, 0.12)), ColorSequenceKeypoint.new(1, c2) })
		else
			face.BackgroundColor3 = c1
		end
	end)
end

local function makeArcadeBtn(parent, text, size, pos, c1, c2, radius, opts)
	opts = opts or {}
	local depth = opts.Depth or 4
	local z = opts.ZIndex or 4

	local btn = Instance.new("TextButton")
	btn.Size = size
	if pos then btn.Position = pos end
	-- Khoi de 3D dam mau theo sac nut (extruded 3D plinth)
	btn.BackgroundColor3 = darkenCol(c2, 0.56)
	btn.BackgroundTransparency = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.ZIndex = z
	btn.Parent = parent
	addCorner(btn, radius or 10)
	local outerStroke = addStroke(btn, THEME.Outline, opts.Stroke or 2.2)

	local face = Instance.new("Frame")
	face.Size = UDim2.new(1, 0, 1, -depth)
	face.Position = UDim2.fromOffset(0, 0)
	face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	face.BorderSizePixel = 0
	face.ZIndex = z + 1
	face.Parent = btn
	addCorner(face, radius or 10)
	addGradient(face, lightenCol(c1, 0.12), c2, 90)

	-- Anh sang phan chieu kinh 3D phia tren
	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(1, -8, 0.42, 0)
	shine.Position = UDim2.fromOffset(4, 2)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.72
	shine.BorderSizePixel = 0
	shine.ZIndex = z + 2
	shine.Parent = face
	addCorner(shine, math.max(4, (radius or 10) - 2))
	local sGrad = Instance.new("UIGradient")
	sGrad.Rotation = 90
	sGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	sGrad.Parent = shine

	-- Vien phan quang duoi mat nut 3D
	local rim = Instance.new("Frame")
	rim.Size = UDim2.new(1, -12, 0, 2)
	rim.Position = UDim2.new(0, 6, 1, -3)
	rim.BackgroundColor3 = lightenCol(c1, 0.35)
	rim.BackgroundTransparency = 0.55
	rim.BorderSizePixel = 0
	rim.ZIndex = z + 2
	rim.Parent = face
	addCorner(rim, 2)

	local lbl = Instance.new("TextLabel")
	lbl.Size = opts.LabelSize or UDim2.fromScale(1, 1)
	lbl.Position = opts.LabelPos or UDim2.fromOffset(0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = opts.TextColor or THEME.TextMain
	lbl.Font = THEME.FontHead
	lbl.TextSize = opts.TextSize or 13
	lbl.ZIndex = z + 3
	lbl.Parent = face
	addTextOutline(lbl, opts.TextStroke or 1.6, THEME.Outline)

	btn.MouseButton1Down:Connect(function()
		face.Position = UDim2.fromOffset(0, math.max(1, depth - 1))
	end)
	local function resetPress()
		face.Position = UDim2.fromOffset(0, 0)
	end
	btn.MouseButton1Up:Connect(resetPress)
	btn.MouseLeave:Connect(resetPress)

	return btn, lbl, face, outerStroke
end

local function makeDraggable(handle, target, onDragFlag)
	local dragging, dragStart, startPos, moved = false, nil, nil, false
	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = inp.Position
			startPos = target.Position
			if onDragFlag then onDragFlag(false) end
		end
	end)
	track(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = inp.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
				if onDragFlag then onDragFlag(true) end
			end
			if moved then
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end))
	track(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- ============================================================
-- DO HOA VECTOR 2D CHO THAP, QUAI & HIEU UNG
-- ============================================================
function GFX.buildTowerSprite(parent, towerDef, size, zBase)
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(size, size)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = zBase
	root.Parent = parent

	-- Bong do 3D mem 2 lop duoi chan thap
	local shad = Instance.new("Frame")
	shad.Size = UDim2.fromScale(1.04, 0.76)
	shad.Position = UDim2.fromScale(0.52, 0.74)
	shad.AnchorPoint = Vector2.new(0.5, 0.5)
	shad.BackgroundColor3 = Color3.fromRGB(4, 6, 14)
	shad.BackgroundTransparency = 0.40
	shad.BorderSizePixel = 0
	shad.ZIndex = zBase
	shad.Parent = root
	addCorner(shad, 99)

	-- Khoi de noi 3D (extruded pedestal) tao chieu sau ro net
	local bRad = (towerDef.Id == "tesla" or towerDef.Id == "frost" or towerDef.Id == "buff") and 13 or 8
	local plinth = Instance.new("Frame")
	plinth.Size = UDim2.fromScale(0.88, 0.84)
	plinth.Position = UDim2.fromScale(0.5, 0.58)
	plinth.AnchorPoint = Vector2.new(0.5, 0.5)
	plinth.BackgroundColor3 = darkenCol(towerDef.BaseCol, 0.42)
	plinth.BorderSizePixel = 0
	plinth.ZIndex = zBase + 1
	plinth.Parent = root
	addCorner(plinth, bRad)
	addStroke(plinth, THEME.Outline, 1.4)

	-- Mat tren de thap 3D co anh sang noi khoi & vien sang ben trong
	local base = Instance.new("Frame")
	base.Size = UDim2.fromScale(0.86, 0.80)
	base.Position = UDim2.fromScale(0.5, 0.45)
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.BackgroundColor3 = towerDef.BaseCol
	base.BorderSizePixel = 0
	base.ZIndex = zBase + 1
	base.Parent = root
	addCorner(base, bRad)
	addStroke(base, THEME.Outline, 1.9)

	local innerRim = Instance.new("Frame")
	innerRim.Size = UDim2.fromScale(0.90, 0.88)
	innerRim.Position = UDim2.fromScale(0.5, 0.5)
	innerRim.AnchorPoint = Vector2.new(0.5, 0.5)
	innerRim.BackgroundTransparency = 1
	innerRim.ZIndex = zBase + 2
	innerRim.Parent = base
	addCorner(innerRim, math.max(4, bRad - 2))
	addStroke(innerRim, lightenCol(towerDef.BaseCol, 0.36), 1.0)

	local bGloss = Instance.new("Frame")
	bGloss.Size = UDim2.fromScale(0.76, 0.28)
	bGloss.Position = UDim2.fromScale(0.5, 0.17)
	bGloss.AnchorPoint = Vector2.new(0.5, 0.5)
	bGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bGloss.BackgroundTransparency = 0.74
	bGloss.BorderSizePixel = 0
	bGloss.ZIndex = zBase + 2
	bGloss.Parent = base
	addCorner(bGloss, 99)

	-- Chi tiet kien truc rieng cho tung loai trong 10 thap
	if towerDef.Id == "archer" then
		-- Thap canh go-da + mai vang + 4 goc go gia co
		addGradient(base, Color3.fromRGB(178, 130, 68), Color3.fromRGB(102, 68, 32), 90)
		local roof = Instance.new("Frame")
		roof.Size = UDim2.fromScale(0.74, 0.74)
		roof.Position = UDim2.fromScale(0.5, 0.5)
		roof.AnchorPoint = Vector2.new(0.5, 0.5)
		roof.BackgroundColor3 = Color3.fromRGB(224, 188, 68)
		roof.BorderSizePixel = 0
		roof.ZIndex = zBase + 2
		roof.Parent = base
		addCorner(roof, 8)
		addStroke(roof, THEME.Outline, 1.4)
		addGradient(roof, Color3.fromRGB(242, 208, 92), Color3.fromRGB(168, 124, 34), 135)
		for _, p in ipairs({{0.14,0.14},{0.86,0.14},{0.14,0.86},{0.86,0.86}}) do
			local post = Instance.new("Frame")
			post.Size = UDim2.fromScale(0.18, 0.18)
			post.Position = UDim2.fromScale(p[1], p[2])
			post.AnchorPoint = Vector2.new(0.5, 0.5)
			post.BackgroundColor3 = Color3.fromRGB(132, 84, 38)
			post.BorderSizePixel = 0
			post.ZIndex = zBase + 3
			post.Parent = base
			addCorner(post, 3)
			addStroke(post, THEME.Outline, 1.0)
		end
	elseif towerDef.Id == "cannon" then
		-- Phao dai thep duc + 4 dinh tan dong cam + vong xoay gia co
		addGradient(base, Color3.fromRGB(92, 98, 120), Color3.fromRGB(42, 46, 62), 90)
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(0.74, 0.74)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.BackgroundColor3 = Color3.fromRGB(56, 62, 78)
		ring.BorderSizePixel = 0
		ring.ZIndex = zBase + 2
		ring.Parent = base
		addCorner(ring, 99)
		addStroke(ring, Color3.fromRGB(232, 132, 48), 1.4)
		for _, pos in ipairs({{0.13,0.13},{0.87,0.13},{0.13,0.87},{0.87,0.87}}) do
			local bolt = Instance.new("Frame")
			bolt.Size = UDim2.fromScale(0.22, 0.22)
			bolt.Position = UDim2.fromScale(pos[1], pos[2])
			bolt.AnchorPoint = Vector2.new(0.5, 0.5)
			bolt.BackgroundColor3 = Color3.fromRGB(232, 126, 42)
			bolt.BorderSizePixel = 0
			bolt.ZIndex = zBase + 3
			bolt.Parent = base
			addCorner(bolt, 99)
			addStroke(bolt, THEME.Outline, 1.1)
		end
	elseif towerDef.Id == "frost" then
		-- Be tinh the bang 3 khoi pha le phat sang xanh ngoc
		addGradient(base, Color3.fromRGB(108, 224, 246), Color3.fromRGB(32, 118, 198), 90)
		for _, sh in ipairs({{-34, 0.20, 0.44, 0.30, 0.62}, {34, 0.80, 0.44, 0.30, 0.62}, {0, 0.50, 0.14, 0.28, 0.46}}) do
			local shard = Instance.new("Frame")
			shard.Size = UDim2.fromScale(sh[4], sh[5])
			shard.Position = UDim2.fromScale(sh[2], sh[3])
			shard.AnchorPoint = Vector2.new(0.5, 0.5)
			shard.Rotation = sh[1]
			shard.BackgroundColor3 = Color3.fromRGB(186, 240, 255)
			shard.BorderSizePixel = 0
			shard.ZIndex = zBase + 2
			shard.Parent = base
			addCorner(shard, 4)
			addStroke(shard, Color3.fromRGB(48, 146, 214), 1.3)
			addGradient(shard, Color3.fromRGB(232, 252, 255), Color3.fromRGB(82, 196, 238), 135)
		end
	elseif towerDef.Id == "tesla" then
		-- Be cao the tim + 2 cuon day dong co vong dien xanh
		addGradient(base, Color3.fromRGB(162, 78, 228), Color3.fromRGB(78, 28, 148), 90)
		for _, ox in ipairs({0.16, 0.84}) do
			local coil = Instance.new("Frame")
			coil.Size = UDim2.fromScale(0.24, 0.60)
			coil.Position = UDim2.fromScale(ox, 0.48)
			coil.AnchorPoint = Vector2.new(0.5, 0.5)
			coil.BackgroundColor3 = Color3.fromRGB(218, 138, 56)
			coil.BorderSizePixel = 0
			coil.ZIndex = zBase + 2
			coil.Parent = base
			addCorner(coil, 5)
			addStroke(coil, THEME.Outline, 1.3)
			local arc = Instance.new("Frame")
			arc.Size = UDim2.fromScale(1.15, 0.24)
			arc.Position = UDim2.fromScale(0.5, 0.28)
			arc.AnchorPoint = Vector2.new(0.5, 0.5)
			arc.BackgroundColor3 = Color3.fromRGB(116, 238, 255)
			arc.BorderSizePixel = 0
			arc.ZIndex = zBase + 3
			arc.Parent = coil
			addCorner(arc, 99)
		end
	elseif towerDef.Id == "poison" then
		-- Vac doc gia kim + ho axit soi + 3 bong bong doc phat sang
		addGradient(base, Color3.fromRGB(52, 168, 76), Color3.fromRGB(22, 82, 38), 90)
		local vat = Instance.new("Frame")
		vat.Size = UDim2.fromScale(0.76, 0.76)
		vat.Position = UDim2.fromScale(0.5, 0.5)
		vat.AnchorPoint = Vector2.new(0.5, 0.5)
		vat.BackgroundColor3 = Color3.fromRGB(108, 228, 66)
		vat.BorderSizePixel = 0
		vat.ZIndex = zBase + 2
		vat.Parent = base
		addCorner(vat, 99)
		addStroke(vat, Color3.fromRGB(28, 62, 36), 1.6)
		addGradient(vat, Color3.fromRGB(156, 248, 86), Color3.fromRGB(52, 174, 56), 135)
		for _, pos in ipairs({{0.26,0.28,0.24},{0.74,0.30,0.20},{0.50,0.74,0.22}}) do
			local bub = Instance.new("Frame")
			bub.Size = UDim2.fromScale(pos[3], pos[3])
			bub.Position = UDim2.fromScale(pos[1], pos[2])
			bub.AnchorPoint = Vector2.new(0.5, 0.5)
			bub.BackgroundColor3 = Color3.fromRGB(192, 255, 118)
			bub.BorderSizePixel = 0
			bub.ZIndex = zBase + 3
			bub.Parent = base
			addCorner(bub, 99)
			addStroke(bub, Color3.fromRGB(38, 118, 42), 1.0)
		end
	elseif towerDef.Id == "buff" then
		-- Dai te vang hoang kim + 2 vong hao quang toa sang
		addGradient(base, Color3.fromRGB(238, 196, 58), Color3.fromRGB(148, 96, 18), 90)
		local halo = Instance.new("Frame")
		halo.Size = UDim2.fromScale(0.96, 0.96)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.BackgroundTransparency = 1
		halo.ZIndex = zBase + 2
		halo.Parent = base
		addCorner(halo, 99)
		addStroke(halo, Color3.fromRGB(255, 236, 128), 2.0)
		local star = Instance.new("Frame")
		star.Size = UDim2.fromScale(0.56, 0.56)
		star.Position = UDim2.fromScale(0.5, 0.5)
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Rotation = 45
		star.BackgroundColor3 = Color3.fromRGB(255, 224, 96)
		star.BorderSizePixel = 0
		star.ZIndex = zBase + 2
		star.Parent = base
		addCorner(star, 4)
		addStroke(star, Color3.fromRGB(178, 116, 22), 1.3)
	elseif towerDef.Id == "laser" then
		-- Thanh dien Laze Than: 2 lop canh thien than vien vang + hao quang sao
		addGradient(base, Color3.fromRGB(228, 78, 162), Color3.fromRGB(124, 28, 102), 90)
		for _, side in ipairs({-1, 1}) do
			local wing = Instance.new("Frame")
			wing.Size = UDim2.fromScale(0.38, 0.72)
			wing.Position = UDim2.fromScale(side < 0 and 0.02 or 0.98, 0.42)
			wing.AnchorPoint = Vector2.new(0.5, 0.5)
			wing.Rotation = side * 24
			wing.BackgroundColor3 = Color3.fromRGB(242, 134, 206)
			wing.BorderSizePixel = 0
			wing.ZIndex = zBase + 2
			wing.Parent = base
			addCorner(wing, 7)
			addStroke(wing, Color3.fromRGB(246, 206, 72), 1.7)
			addGradient(wing, Color3.fromRGB(255, 192, 236), Color3.fromRGB(196, 68, 152), 90)
		end
		local halo = Instance.new("Frame")
		halo.Size = UDim2.fromScale(0.84, 0.84)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.BackgroundTransparency = 1
		halo.ZIndex = zBase + 2
		halo.Parent = base
		addCorner(halo, 99)
		addStroke(halo, Color3.fromRGB(255, 224, 108), 1.5)
	elseif towerDef.Id == "sniper" then
		-- Boong-ke chien thuat thep toi + kinh ngam do laser + gia do thep
		addGradient(base, Color3.fromRGB(84, 104, 132), Color3.fromRGB(30, 38, 54), 90)
		local plate = Instance.new("Frame")
		plate.Size = UDim2.fromScale(0.72, 0.72)
		plate.Position = UDim2.fromScale(0.5, 0.5)
		plate.AnchorPoint = Vector2.new(0.5, 0.5)
		plate.Rotation = 45
		plate.BackgroundColor3 = Color3.fromRGB(48, 58, 76)
		plate.BorderSizePixel = 0
		plate.ZIndex = zBase + 2
		plate.Parent = base
		addCorner(plate, 5)
		addStroke(plate, Color3.fromRGB(142, 168, 198), 1.2)
		local scope = Instance.new("Frame")
		scope.Size = UDim2.fromScale(0.32, 0.32)
		scope.Position = UDim2.fromScale(0.22, 0.22)
		scope.AnchorPoint = Vector2.new(0.5, 0.5)
		scope.BackgroundColor3 = Color3.fromRGB(248, 58, 58)
		scope.BorderSizePixel = 0
		scope.ZIndex = zBase + 3
		scope.Parent = base
		addCorner(scope, 99)
		addStroke(scope, Color3.fromRGB(252, 228, 118), 1.5)
	elseif towerDef.Id == "barracks" then
		-- Thanh trai Bo Binh: tuong da xanh hoang gia + khien vang & co hieu do
		addGradient(base, Color3.fromRGB(92, 148, 226), Color3.fromRGB(34, 62, 128), 90)
		for _, m in ipairs({0.20, 0.50, 0.80}) do
			local merlon = Instance.new("Frame")
			merlon.Size = UDim2.fromScale(0.20, 0.16)
			merlon.Position = UDim2.fromScale(m, 0.08)
			merlon.AnchorPoint = Vector2.new(0.5, 0.5)
			merlon.BackgroundColor3 = Color3.fromRGB(132, 178, 242)
			merlon.BorderSizePixel = 0
			merlon.ZIndex = zBase + 2
			merlon.Parent = base
			addCorner(merlon, 2)
			addStroke(merlon, THEME.Outline, 1.0)
		end
		local crest = Instance.new("Frame")
		crest.Size = UDim2.fromScale(0.46, 0.54)
		crest.Position = UDim2.fromScale(0.5, 0.54)
		crest.AnchorPoint = Vector2.new(0.5, 0.5)
		crest.BackgroundColor3 = Color3.fromRGB(242, 198, 58)
		crest.BorderSizePixel = 0
		crest.ZIndex = zBase + 3
		crest.Parent = base
		addCorner(crest, 6)
		addStroke(crest, THEME.Outline, 1.4)
		addGradient(crest, Color3.fromRGB(255, 224, 102), Color3.fromRGB(196, 134, 24), 90)
	elseif towerDef.Id == "flame" then
		-- Thap Lua: lo ren hac dien thach + vien dung nham ruc + loi kim cuong lua
		addGradient(base, Color3.fromRGB(68, 34, 38), Color3.fromRGB(24, 12, 16), 90)
		local lavaRim = Instance.new("Frame")
		lavaRim.Size = UDim2.fromScale(0.84, 0.84)
		lavaRim.Position = UDim2.fromScale(0.5, 0.5)
		lavaRim.AnchorPoint = Vector2.new(0.5, 0.5)
		lavaRim.BackgroundColor3 = Color3.fromRGB(198, 46, 22)
		lavaRim.BorderSizePixel = 0
		lavaRim.ZIndex = zBase + 2
		lavaRim.Parent = base
		addCorner(lavaRim, 9)
		addStroke(lavaRim, Color3.fromRGB(255, 182, 52), 1.8)
		addGradient(lavaRim, Color3.fromRGB(248, 106, 32), Color3.fromRGB(136, 22, 18), 135)
		local gem = Instance.new("Frame")
		gem.Size = UDim2.fromScale(0.38, 0.38)
		gem.Position = UDim2.fromScale(0.5, 0.5)
		gem.AnchorPoint = Vector2.new(0.5, 0.5)
		gem.Rotation = 45
		gem.BackgroundColor3 = Color3.fromRGB(255, 232, 108)
		gem.BorderSizePixel = 0
		gem.ZIndex = zBase + 3
		gem.Parent = lavaRim
		addCorner(gem, 3)
	end

	-- Khop xoay nong sung 3D (Turret pivot) co gradient noi khoi
	local turret = Instance.new("Frame")
	turret.Size = UDim2.fromScale(0.56, 0.56)
	turret.Position = UDim2.fromScale(0.5, 0.48)
	turret.AnchorPoint = Vector2.new(0.5, 0.5)
	turret.BackgroundColor3 = towerDef.TopCol
	turret.BorderSizePixel = 0
	turret.ZIndex = zBase + 4
	turret.Parent = root
	addCorner(turret, 99)
	addStroke(turret, THEME.Outline, 1.8)
	addGradient(turret, lightenCol(towerDef.TopCol, 0.24), darkenCol(towerDef.TopCol, 0.70), 90)

	-- Nong sung / vu khi chi ve ben phai (0 do) voi dau nong chi tiet
	local barrel = Instance.new("Frame")
	if towerDef.Id == "cannon" then
		barrel.Size = UDim2.fromScale(0.96, 0.56)
		barrel.BackgroundColor3 = Color3.fromRGB(52, 56, 72)
	elseif towerDef.Id == "archer" then
		barrel.Size = UDim2.fromScale(0.88, 0.22)
		barrel.BackgroundColor3 = Color3.fromRGB(232, 198, 78)
	elseif towerDef.Id == "laser" then
		barrel.Size = UDim2.fromScale(1.02, 0.30)
		barrel.BackgroundColor3 = Color3.fromRGB(242, 114, 198)
	elseif towerDef.Id == "sniper" then
		barrel.Size = UDim2.fromScale(1.24, 0.22)
		barrel.BackgroundColor3 = Color3.fromRGB(48, 58, 74)
	elseif towerDef.Id == "flame" then
		barrel.Size = UDim2.fromScale(0.94, 0.46)
		barrel.BackgroundColor3 = Color3.fromRGB(246, 134, 34)
	elseif towerDef.Id == "barracks" then
		barrel.Size = UDim2.fromScale(0.62, 0.24)
		barrel.BackgroundColor3 = Color3.fromRGB(238, 244, 252)
	else
		barrel.Size = UDim2.fromScale(0.82, 0.32)
		barrel.BackgroundColor3 = towerDef.Accent
	end
	barrel.Position = UDim2.fromScale(0.55, 0.5)
	barrel.AnchorPoint = Vector2.new(0.1, 0.5)
	barrel.BorderSizePixel = 0
	barrel.ZIndex = zBase + 3
	barrel.Parent = turret
	addCorner(barrel, 4)
	addStroke(barrel, THEME.Outline, 1.5)
	addGradient(barrel, lightenCol(barrel.BackgroundColor3, 0.20), darkenCol(barrel.BackgroundColor3, 0.68), 90)

	-- Chi tiet dau nong rieng cho tung thap
	if towerDef.Id == "archer" then
		local bow = Instance.new("Frame")
		bow.Size = UDim2.fromScale(0.28, 1.20)
		bow.Position = UDim2.fromScale(0.68, 0.5)
		bow.AnchorPoint = Vector2.new(0.5, 0.5)
		bow.BackgroundColor3 = Color3.fromRGB(164, 102, 46)
		bow.BorderSizePixel = 0
		bow.ZIndex = zBase + 4
		bow.Parent = turret
		addCorner(bow, 6)
		addStroke(bow, THEME.Outline, 1.2)
		local tip = Instance.new("Frame")
		tip.Size = UDim2.fromScale(0.24, 1.45)
		tip.Position = UDim2.fromScale(0.96, 0.5)
		tip.AnchorPoint = Vector2.new(0.5, 0.5)
		tip.Rotation = 45
		tip.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
		tip.BorderSizePixel = 0
		tip.ZIndex = zBase + 4
		tip.Parent = barrel
		addCorner(tip, 2)
	elseif towerDef.Id == "cannon" then
		local band = Instance.new("Frame")
		band.Size = UDim2.fromScale(0.24, 1.08)
		band.Position = UDim2.fromScale(0.52, 0.5)
		band.AnchorPoint = Vector2.new(0.5, 0.5)
		band.BackgroundColor3 = Color3.fromRGB(238, 128, 42)
		band.BorderSizePixel = 0
		band.ZIndex = zBase + 4
		band.Parent = barrel
		addCorner(band, 2)
		local muzzle = Instance.new("Frame")
		muzzle.Size = UDim2.fromScale(0.22, 1.18)
		muzzle.Position = UDim2.fromScale(0.96, 0.5)
		muzzle.AnchorPoint = Vector2.new(0.5, 0.5)
		muzzle.BackgroundColor3 = Color3.fromRGB(34, 38, 50)
		muzzle.BorderSizePixel = 0
		muzzle.ZIndex = zBase + 4
		muzzle.Parent = barrel
		addCorner(muzzle, 3)
		addStroke(muzzle, THEME.Outline, 1.2)
	elseif towerDef.Id == "sniper" then
		local brake = Instance.new("Frame")
		brake.Size = UDim2.fromScale(0.20, 1.55)
		brake.Position = UDim2.fromScale(0.98, 0.5)
		brake.AnchorPoint = Vector2.new(0.5, 0.5)
		brake.BackgroundColor3 = Color3.fromRGB(232, 68, 62)
		brake.BorderSizePixel = 0
		brake.ZIndex = zBase + 4
		brake.Parent = barrel
		addCorner(brake, 2)
		addStroke(brake, THEME.Outline, 1.1)
	elseif towerDef.Id == "laser" then
		local prism = Instance.new("Frame")
		prism.Size = UDim2.fromScale(0.28, 1.35)
		prism.Position = UDim2.fromScale(0.94, 0.5)
		prism.AnchorPoint = Vector2.new(0.5, 0.5)
		prism.Rotation = 45
		prism.BackgroundColor3 = Color3.fromRGB(255, 232, 122)
		prism.BorderSizePixel = 0
		prism.ZIndex = zBase + 4
		prism.Parent = barrel
		addCorner(prism, 3)
		addStroke(prism, Color3.fromRGB(224, 72, 152), 1.3)
	elseif towerDef.Id == "flame" then
		local nozzle = Instance.new("Frame")
		nozzle.Size = UDim2.fromScale(0.26, 1.22)
		nozzle.Position = UDim2.fromScale(0.94, 0.5)
		nozzle.AnchorPoint = Vector2.new(0.5, 0.5)
		nozzle.BackgroundColor3 = Color3.fromRGB(255, 214, 78)
		nozzle.BorderSizePixel = 0
		nozzle.ZIndex = zBase + 4
		nozzle.Parent = barrel
		addCorner(nozzle, 3)
		addStroke(nozzle, Color3.fromRGB(186, 42, 22), 1.3)
	end

	-- Loi nang luong phat sang + diem sang trang o dinh thap
	local core = Instance.new("Frame")
	core.Size = UDim2.fromScale(0.46, 0.46)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.BackgroundColor3 = towerDef.Accent
	core.BorderSizePixel = 0
	core.ZIndex = zBase + 5
	core.Parent = turret
	addCorner(core, 99)
	addStroke(core, THEME.Outline, 1.2)
	addGradient(core, lightenCol(towerDef.Accent, 0.35), darkenCol(towerDef.Accent, 0.72), 135)

	local glint = Instance.new("Frame")
	glint.Size = UDim2.fromScale(0.40, 0.40)
	glint.Position = UDim2.fromScale(0.36, 0.34)
	glint.AnchorPoint = Vector2.new(0.5, 0.5)
	glint.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	glint.BackgroundTransparency = 0.25
	glint.BorderSizePixel = 0
	glint.ZIndex = zBase + 6
	glint.Parent = core
	addCorner(glint, 99)

	return root, turret, barrel, base
end

function GFX.buildEnemySprite(parent, def, kind, zBase)
	local sz = def.Size
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(sz, sz)
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.ZIndex = zBase
	holder.Parent = parent

	-- Bong duoi chan
	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.fromOffset(sz * 0.88, sz * 0.34)
	shadow.Position = UDim2.new(0.5, 0, 1, -1)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = zBase
	shadow.Parent = holder
	addCorner(shadow, 99)

	-- Than quai 3D noi khoi (do bong 135 do + dom phan quang)
	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(1, 1)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.BackgroundColor3 = def.Color
	body.BackgroundTransparency = def.Alpha or 0
	body.BorderSizePixel = 0
	body.ZIndex = zBase + 2
	body.Parent = holder
	addCorner(body, (kind == "golem" or kind == "knight") and 6 or (def.Boss and 9 or 99))
	local bodyStroke = addStroke(body, def.Boss and THEME.TextGold or THEME.Outline, def.Boss and 2.4 or 1.6)
	local volGrad = Instance.new("UIGradient")
	volGrad.Rotation = 135
	volGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(224, 224, 232)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(132, 132, 152)),
	})
	volGrad.Parent = body
	local spec3d = Instance.new("Frame")
	spec3d.Size = UDim2.fromScale(0.34, 0.20)
	spec3d.Position = UDim2.fromScale(0.32, 0.22)
	spec3d.AnchorPoint = Vector2.new(0.5, 0.5)
	spec3d.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	spec3d.BackgroundTransparency = 0.68
	spec3d.BorderSizePixel = 0
	spec3d.ZIndex = zBase + 3
	spec3d.Parent = body
	addCorner(spec3d, 99)

	local wingL, wingR = nil, nil

	-- Chi tiet dac trung cho 6 loai quai (Monster Character Breakdown)
	if kind == "shielder" then
		local sh = Instance.new("Frame")
		sh.Size = UDim2.fromScale(0.46, 0.72)
		sh.Position = UDim2.fromScale(0.96, 0.52)
		sh.AnchorPoint = Vector2.new(0.5, 0.5)
		sh.BackgroundColor3 = Color3.fromRGB(108, 204, 255)
		sh.BorderSizePixel = 0
		sh.ZIndex = zBase + 5
		sh.Parent = body
		addCorner(sh, 5)
		addStroke(sh, Color3.fromRGB(235, 248, 255), 1.6)
	elseif kind == "healer" then
		for _, dims in ipairs({{0.52, 0.18}, {0.18, 0.52}}) do
			local cr = Instance.new("Frame")
			cr.Size = UDim2.fromScale(dims[1], dims[2])
			cr.Position = UDim2.fromScale(0.5, 0.5)
			cr.AnchorPoint = Vector2.new(0.5, 0.5)
			cr.BackgroundColor3 = Color3.fromRGB(232, 255, 224)
			cr.BorderSizePixel = 0
			cr.ZIndex = zBase + 5
			cr.Parent = body
			addCorner(cr, 2)
		end
	elseif kind == "slime" then
		-- Dom sang thach bong + mieng cuoi
		local gloss = Instance.new("Frame")
		gloss.Size = UDim2.fromScale(0.32, 0.22)
		gloss.Position = UDim2.fromScale(0.28, 0.24)
		gloss.AnchorPoint = Vector2.new(0.5, 0.5)
		gloss.BackgroundColor3 = Color3.fromRGB(196, 232, 186)
		gloss.BackgroundTransparency = 0.3
		gloss.BorderSizePixel = 0
		gloss.ZIndex = zBase + 3
		gloss.Parent = body
		addCorner(gloss, 99)
	elseif kind == "goblin" then
		-- Tai nhon 2 ben + dao gam bac ben phai
		for _, side in ipairs({-1, 1}) do
			local ear = Instance.new("Frame")
			ear.Size = UDim2.fromScale(0.36, 0.22)
			ear.Position = UDim2.fromScale(side < 0 and -0.06 or 1.06, 0.36)
			ear.AnchorPoint = Vector2.new(0.5, 0.5)
			ear.Rotation = side * -24
			ear.BackgroundColor3 = def.Color
			ear.BorderSizePixel = 0
			ear.ZIndex = zBase + 1
			ear.Parent = body
			addCorner(ear, 3)
			addStroke(ear, THEME.Outline, 1.3)
		end
		local dagger = Instance.new("Frame")
		dagger.Size = UDim2.fromScale(0.46, 0.16)
		dagger.Position = UDim2.fromScale(1.12, 0.68)
		dagger.AnchorPoint = Vector2.new(0.5, 0.5)
		dagger.Rotation = -28
		dagger.BackgroundColor3 = Color3.fromRGB(204, 212, 224)
		dagger.BorderSizePixel = 0
		dagger.ZIndex = zBase + 3
		dagger.Parent = body
		addCorner(dagger, 2)
		addStroke(dagger, THEME.Outline, 1.2)
	elseif kind == "knight" then
		-- Khe mu tru chu T + khien ben trai + kiem ben phai
		local visor = Instance.new("Frame")
		visor.Size = UDim2.fromScale(0.62, 0.18)
		visor.Position = UDim2.fromScale(0.5, 0.44)
		visor.AnchorPoint = Vector2.new(0.5, 0.5)
		visor.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
		visor.BorderSizePixel = 0
		visor.ZIndex = zBase + 3
		visor.Parent = body
		addCorner(visor, 2)

		local shield = Instance.new("Frame")
		shield.Size = UDim2.fromScale(0.38, 0.64)
		shield.Position = UDim2.fromScale(-0.08, 0.56)
		shield.AnchorPoint = Vector2.new(0.5, 0.5)
		shield.BackgroundColor3 = Color3.fromRGB(96, 134, 186)
		shield.BorderSizePixel = 0
		shield.ZIndex = zBase + 3
		shield.Parent = body
		addCorner(shield, 4)
		addStroke(shield, THEME.Outline, 1.4)

		local sword = Instance.new("Frame")
		sword.Size = UDim2.fromScale(0.18, 0.72)
		sword.Position = UDim2.fromScale(1.08, 0.44)
		sword.AnchorPoint = Vector2.new(0.5, 0.5)
		sword.Rotation = 16
		sword.BackgroundColor3 = Color3.fromRGB(206, 214, 224)
		sword.BorderSizePixel = 0
		sword.ZIndex = zBase + 3
		sword.Parent = body
		addCorner(sword, 2)
		addStroke(sword, THEME.Outline, 1.2)
	elseif kind == "wraith" then
		-- Mu trum bong ma + duoi ma tim lo lung
		local tail = Instance.new("Frame")
		tail.Size = UDim2.fromScale(0.66, 0.42)
		tail.Position = UDim2.fromScale(0.5, 0.94)
		tail.AnchorPoint = Vector2.new(0.5, 0.5)
		tail.BackgroundColor3 = Color3.fromRGB(164, 108, 224)
		tail.BackgroundTransparency = 0.35
		tail.BorderSizePixel = 0
		tail.ZIndex = zBase + 1
		tail.Parent = body
		addCorner(tail, 99)
	elseif kind == "golem" then
		-- 2 canh tay da to 2 ben + khe nut dung nham cam ruc
		for _, side in ipairs({-1, 1}) do
			local arm = Instance.new("Frame")
			arm.Size = UDim2.fromScale(0.34, 0.56)
			arm.Position = UDim2.fromScale(side < 0 and -0.14 or 1.14, 0.55)
			arm.AnchorPoint = Vector2.new(0.5, 0.5)
			arm.BackgroundColor3 = Color3.fromRGB(122, 68, 48)
			arm.BorderSizePixel = 0
			arm.ZIndex = zBase + 1
			arm.Parent = body
			addCorner(arm, 4)
			addStroke(arm, THEME.Outline, 1.5)
		end
		local crack = Instance.new("Frame")
		crack.Size = UDim2.fromScale(0.54, 0.16)
		crack.Position = UDim2.fromScale(0.5, 0.72)
		crack.AnchorPoint = Vector2.new(0.5, 0.5)
		crack.BackgroundColor3 = Color3.fromRGB(228, 126, 38)
		crack.BorderSizePixel = 0
		crack.ZIndex = zBase + 3
		crack.Parent = body
		addCorner(crack, 3)
	elseif kind == "spider" or kind == "scorpion" then
		-- 4 chan nhen / cang bo cap 2 ben
		for _, side in ipairs({-1, 1}) do
			for _, oy in ipairs({0.32, 0.68}) do
				local leg = Instance.new("Frame")
				leg.Size = UDim2.fromScale(0.38, 0.14)
				leg.Position = UDim2.fromScale(side < 0 and -0.14 or 1.14, oy)
				leg.AnchorPoint = Vector2.new(0.5, 0.5)
				leg.Rotation = side * (oy < 0.5 and -22 or 22)
				leg.BackgroundColor3 = def.Color
				leg.BorderSizePixel = 0
				leg.ZIndex = zBase + 1
				leg.Parent = body
				addCorner(leg, 2)
				addStroke(leg, THEME.Outline, 1.1)
			end
		end
	elseif kind == "bat" then
		wingL = Instance.new("Frame")
		wingL.Size = UDim2.fromScale(0.54, 0.34)
		wingL.Position = UDim2.fromScale(-0.22, 0.45)
		wingL.AnchorPoint = Vector2.new(0.5, 0.5)
		wingL.Rotation = -18
		wingL.BackgroundColor3 = Color3.fromRGB(92, 42, 146)
		wingL.BorderSizePixel = 0
		wingL.ZIndex = zBase + 1
		wingL.Parent = body
		addCorner(wingL, 5)
		addStroke(wingL, THEME.Outline, 1.3)
		wingR = Instance.new("Frame")
		wingR.Size = UDim2.fromScale(0.54, 0.34)
		wingR.Position = UDim2.fromScale(1.22, 0.45)
		wingR.AnchorPoint = Vector2.new(0.5, 0.5)
		wingR.Rotation = 18
		wingR.BackgroundColor3 = Color3.fromRGB(92, 42, 146)
		wingR.BorderSizePixel = 0
		wingR.ZIndex = zBase + 1
		wingR.Parent = body
		addCorner(wingR, 5)
		addStroke(wingR, THEME.Outline, 1.3)
	elseif kind == "skeleton" or kind == "orc" then
		local wep = Instance.new("Frame")
		wep.Size = UDim2.fromScale(0.22, 0.68)
		wep.Position = UDim2.fromScale(1.08, 0.48)
		wep.AnchorPoint = Vector2.new(0.5, 0.5)
		wep.Rotation = 18
		wep.BackgroundColor3 = (kind == "orc") and Color3.fromRGB(118, 78, 44) or Color3.fromRGB(204, 212, 224)
		wep.BorderSizePixel = 0
		wep.ZIndex = zBase + 3
		wep.Parent = body
		addCorner(wep, 3)
		addStroke(wep, THEME.Outline, 1.3)
	elseif def.Boss then
		-- Doi canh rong do-den dap nhip nhang + vuong mien vang
		wingL = Instance.new("Frame")
		wingL.Size = UDim2.fromScale(0.58, 0.44)
		wingL.Position = UDim2.fromScale(-0.22, 0.42)
		wingL.AnchorPoint = Vector2.new(0.5, 0.5)
		wingL.Rotation = -18
		local wCol = (kind == "hero_boss" or kind == "lich_boss") and Color3.fromRGB(132, 46, 206) or ((kind == "phoenix_boss" or kind == "titan_boss" or kind == "cerberus") and Color3.fromRGB(224, 118, 36) or ((kind == "dark_knight_boss") and Color3.fromRGB(64, 54, 82) or Color3.fromRGB(154, 28, 46)))
		wingL.BackgroundColor3 = wCol
		wingL.BorderSizePixel = 0
		wingL.ZIndex = zBase + 1
		wingL.Parent = body
		addCorner(wingL, 6)
		addStroke(wingL, THEME.Outline, 1.8)

		wingR = Instance.new("Frame")
		wingR.Size = UDim2.fromScale(0.58, 0.44)
		wingR.Position = UDim2.fromScale(1.22, 0.42)
		wingR.AnchorPoint = Vector2.new(0.5, 0.5)
		wingR.Rotation = 18
		wingR.BackgroundColor3 = wCol
		wingR.BorderSizePixel = 0
		wingR.ZIndex = zBase + 1
		wingR.Parent = body
		addCorner(wingR, 6)
		addStroke(wingR, THEME.Outline, 1.8)

		local crown = Instance.new("Frame")
		crown.Size = UDim2.fromScale(0.56, 0.24)
		crown.Position = UDim2.fromScale(0.5, -0.08)
		crown.AnchorPoint = Vector2.new(0.5, 0.5)
		crown.BackgroundColor3 = THEME.TextGold
		crown.BorderSizePixel = 0
		crown.ZIndex = zBase + 4
		crown.Parent = body
		addCorner(crown, 4)
		addStroke(crown, THEME.Outline, 1.4)
	end

	-- 2 mat gian du (hoac mat sang)
	for _, ox in ipairs({0.33, 0.67}) do
		local eye = Instance.new("Frame")
		eye.Size = UDim2.fromScale(0.20, 0.20)
		eye.Position = UDim2.fromScale(ox, 0.42)
		eye.AnchorPoint = Vector2.new(0.5, 0.5)
		eye.BackgroundColor3 = def.Eye
		eye.BorderSizePixel = 0
		eye.ZIndex = zBase + 4
		eye.Parent = body
		addCorner(eye, 99)
	end

	-- Lop phu tinh the bang khi bi lam cham (Frozen state)
	local frostCoat = Instance.new("Frame")
	frostCoat.Size = UDim2.fromScale(1.16, 1.16)
	frostCoat.Position = UDim2.fromScale(0.5, 0.5)
	frostCoat.AnchorPoint = Vector2.new(0.5, 0.5)
	frostCoat.BackgroundColor3 = Color3.fromRGB(118, 212, 236)
	frostCoat.BackgroundTransparency = 0.55
	frostCoat.BorderSizePixel = 0
	frostCoat.Visible = false
	frostCoat.ZIndex = zBase + 5
	frostCoat.Parent = body
	addCorner(frostCoat, 8)
	addStroke(frostCoat, Color3.fromRGB(186, 232, 240), 1.6)

	-- Thanh mau tren dau
	local hpBg = Instance.new("Frame")
	hpBg.Size = UDim2.fromOffset(math.max(24, sz + 6), 5)
	hpBg.Position = UDim2.new(0.5, 0, 0, -10)
	hpBg.AnchorPoint = Vector2.new(0.5, 0.5)
	hpBg.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	hpBg.BorderSizePixel = 0
	hpBg.ZIndex = zBase + 6
	hpBg.Parent = holder
	addCorner(hpBg, 3)
	addStroke(hpBg, THEME.Outline, 1)

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = def.Boss and Color3.fromRGB(216, 62, 82) or Color3.fromRGB(76, 206, 98)
	hpFill.BorderSizePixel = 0
	hpFill.ZIndex = zBase + 7
	hpFill.Parent = hpBg
	addCorner(hpFill, 3)

	-- 3 cham trang thai nho tren thanh mau (Chay / Doc / Bang)
	local stRow = Instance.new("Frame")
	stRow.Name = "StatusRow"
	stRow.Size = UDim2.fromOffset(22, 6)
	stRow.Position = UDim2.new(0.5, 0, 0, -17)
	stRow.AnchorPoint = Vector2.new(0.5, 0.5)
	stRow.BackgroundTransparency = 1
	stRow.ZIndex = zBase + 8
	stRow.Parent = holder
	local function makeDot(nm, xOff, col)
		local d = Instance.new("Frame")
		d.Name = nm
		d.Size = UDim2.fromOffset(6, 6)
		d.Position = UDim2.fromOffset(xOff, 0)
		d.BackgroundColor3 = col
		d.BorderSizePixel = 0
		d.Visible = false
		d.ZIndex = zBase + 8
		d.Parent = stRow
		addCorner(d, 99)
		addStroke(d, THEME.Outline, 0.9)
		return d
	end
	makeDot("BurnDot", 0, Color3.fromRGB(255, 132, 34))
	makeDot("PoisonDot", 8, Color3.fromRGB(118, 242, 76))
	makeDot("SlowDot", 16, Color3.fromRGB(108, 226, 255))

	return holder, body, hpFill, frostCoat, wingL, wingR, bodyStroke
end

function GFX.buildObstacleSprite(parent, kind, zBase, mapId)
	mapId = mapId or "meadow"
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(CELL - 4, CELL - 4)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = zBase
	root.Parent = parent

	-- Bong do 3D duoi chan vat can
	local obShad = Instance.new("Frame")
	obShad.Size = UDim2.fromOffset(26, 10)
	obShad.Position = UDim2.fromScale(0.54, 0.88)
	obShad.AnchorPoint = Vector2.new(0.5, 0.5)
	obShad.BackgroundColor3 = Color3.fromRGB(6, 10, 18)
	obShad.BackgroundTransparency = 0.45
	obShad.BorderSizePixel = 0
	obShad.ZIndex = zBase
	obShad.Parent = root
	addCorner(obShad, 99)

	if kind == "tree" then
		if mapId == "desert" then
			-- Sa Mac: Cay chet kho (than nau sam + canh kho tro trui, khong la)
			local trunk = Instance.new("Frame")
			trunk.Size = UDim2.fromOffset(7, 22)
			trunk.Position = UDim2.fromScale(0.5, 0.62)
			trunk.AnchorPoint = Vector2.new(0.5, 0.5)
			trunk.BackgroundColor3 = Color3.fromRGB(98, 66, 44)
			trunk.BorderSizePixel = 0
			trunk.ZIndex = zBase + 1
			trunk.Parent = root
			addCorner(trunk, 3)
			addStroke(trunk, THEME.Outline, 1.4)
			addGradient(trunk, Color3.fromRGB(128, 86, 56), Color3.fromRGB(68, 44, 28), 0)

			for _, br in ipairs({{0.32, 0.42, -38, 12}, {0.68, 0.36, 36, 13}, {0.38, 0.24, -22, 9}}) do
				local b = Instance.new("Frame")
				b.Size = UDim2.fromOffset(4, br[4])
				b.Position = UDim2.fromScale(br[1], br[2])
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Rotation = br[3]
				b.BackgroundColor3 = Color3.fromRGB(106, 72, 48)
				b.BorderSizePixel = 0
				b.ZIndex = zBase + 1
				b.Parent = root
				addCorner(b, 2)
				addStroke(b, THEME.Outline, 1.2)
			end
		elseif mapId == "citadel" then
			-- Thanh Tri Hac Am: Cay ma kho xuong xau + dom lua tim
			local trunk = Instance.new("Frame")
			trunk.Size = UDim2.fromOffset(8, 22)
			trunk.Position = UDim2.fromScale(0.5, 0.62)
			trunk.AnchorPoint = Vector2.new(0.5, 0.5)
			trunk.BackgroundColor3 = Color3.fromRGB(58, 48, 74)
			trunk.BorderSizePixel = 0
			trunk.ZIndex = zBase + 1
			trunk.Parent = root
			addCorner(trunk, 3)
			addStroke(trunk, THEME.Outline, 1.4)
			for _, br in ipairs({{0.30, 0.40, -42, 13}, {0.70, 0.38, 40, 13}}) do
				local b = Instance.new("Frame")
				b.Size = UDim2.fromOffset(4, br[4])
				b.Position = UDim2.fromScale(br[1], br[2])
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Rotation = br[3]
				b.BackgroundColor3 = Color3.fromRGB(68, 56, 88)
				b.BorderSizePixel = 0
				b.ZIndex = zBase + 1
				b.Parent = root
				addCorner(b, 2)
				addStroke(b, THEME.Outline, 1.2)
			end
			local wisp = Instance.new("Frame")
			wisp.Size = UDim2.fromOffset(7, 7)
			wisp.Position = UDim2.fromScale(0.32, 0.28)
			wisp.BackgroundColor3 = Color3.fromRGB(186, 82, 232)
			wisp.BorderSizePixel = 0
			wisp.ZIndex = zBase + 2
			wisp.Parent = root
			addCorner(wisp, 99)
		else
			-- Thao Nguyen / Dau Truong / Vo Tan: Cay 3D tan 2 tang theo mau ban do
			local c1 = (mapId == "heroic_boss") and Color3.fromRGB(214, 158, 38) or ((mapId == "endless") and Color3.fromRGB(128, 54, 198) or Color3.fromRGB(44, 148, 66))
			local c2 = (mapId == "heroic_boss") and Color3.fromRGB(238, 198, 72) or ((mapId == "endless") and Color3.fromRGB(178, 86, 232) or Color3.fromRGB(84, 196, 88))
			local trunk = Instance.new("Frame")
			trunk.Size = UDim2.fromOffset(8, 12)
			trunk.Position = UDim2.fromScale(0.5, 0.78)
			trunk.AnchorPoint = Vector2.new(0.5, 0.5)
			trunk.BackgroundColor3 = (mapId == "endless") and Color3.fromRGB(64, 52, 92) or Color3.fromRGB(118, 74, 42)
			trunk.BorderSizePixel = 0
			trunk.ZIndex = zBase
			trunk.Parent = root
			addCorner(trunk, 3)
			addStroke(trunk, THEME.Outline, 1.4)

			local leaf1 = Instance.new("Frame")
			leaf1.Size = UDim2.fromOffset(26, 22)
			leaf1.Position = UDim2.fromScale(0.5, 0.42)
			leaf1.AnchorPoint = Vector2.new(0.5, 0.5)
			leaf1.BackgroundColor3 = c1
			leaf1.BorderSizePixel = 0
			leaf1.ZIndex = zBase + 1
			leaf1.Parent = root
			addCorner(leaf1, 99)
			addStroke(leaf1, THEME.Outline, 1.6)
			addGradient(leaf1, c2, darkenCol(c1, 0.65), 135)

			local leaf2 = Instance.new("Frame")
			leaf2.Size = UDim2.fromOffset(15, 13)
			leaf2.Position = UDim2.fromScale(0.45, 0.34)
			leaf2.AnchorPoint = Vector2.new(0.5, 0.5)
			leaf2.BackgroundColor3 = c2
			leaf2.BorderSizePixel = 0
			leaf2.ZIndex = zBase + 2
			leaf2.Parent = root
			addCorner(leaf2, 99)
		end
	elseif kind == "cactus" then
		-- Xuong rong sa mac 3D
		local body = Instance.new("Frame")
		body.Size = UDim2.fromOffset(9, 24)
		body.Position = UDim2.fromScale(0.5, 0.58)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.BackgroundColor3 = Color3.fromRGB(58, 158, 62)
		body.BorderSizePixel = 0
		body.ZIndex = zBase + 1
		body.Parent = root
		addCorner(body, 5)
		addStroke(body, THEME.Outline, 1.4)
		local armL = Instance.new("Frame")
		armL.Size = UDim2.fromOffset(10, 6)
		armL.Position = UDim2.fromScale(0.28, 0.52)
		armL.AnchorPoint = Vector2.new(0.5, 0.5)
		armL.BackgroundColor3 = Color3.fromRGB(52, 146, 56)
		armL.BorderSizePixel = 0
		armL.ZIndex = zBase + 1
		armL.Parent = root
		addCorner(armL, 3)
		local armR = Instance.new("Frame")
		armR.Size = UDim2.fromOffset(10, 6)
		armR.Position = UDim2.fromScale(0.72, 0.44)
		armR.AnchorPoint = Vector2.new(0.5, 0.5)
		armR.BackgroundColor3 = Color3.fromRGB(68, 174, 72)
		armR.BorderSizePixel = 0
		armR.ZIndex = zBase + 1
		armR.Parent = root
		addCorner(armR, 3)
	elseif kind == "house" then
		local wCol = (mapId == "desert") and Color3.fromRGB(214, 174, 112) or ((mapId == "citadel") and Color3.fromRGB(78, 72, 102) or Color3.fromRGB(196, 178, 148))
		local rCol = (mapId == "desert") and Color3.fromRGB(186, 112, 46) or ((mapId == "citadel") and Color3.fromRGB(52, 36, 78) or ((mapId == "heroic_boss") and Color3.fromRGB(218, 172, 44) or Color3.fromRGB(186, 62, 56)))
		local wall = Instance.new("Frame")
		wall.Size = UDim2.fromOffset(24, 18)
		wall.Position = UDim2.fromScale(0.5, 0.66)
		wall.AnchorPoint = Vector2.new(0.5, 0.5)
		wall.BackgroundColor3 = wCol
		wall.BorderSizePixel = 0
		wall.ZIndex = zBase
		wall.Parent = root
		addCorner(wall, 3)
		addStroke(wall, THEME.Outline, 1.5)

		local roof = Instance.new("Frame")
		roof.Size = UDim2.fromOffset(30, 14)
		roof.Position = UDim2.fromScale(0.5, 0.32)
		roof.AnchorPoint = Vector2.new(0.5, 0.5)
		roof.BackgroundColor3 = rCol
		roof.BorderSizePixel = 0
		roof.ZIndex = zBase + 1
		roof.Parent = root
		addCorner(roof, 5)
		addStroke(roof, THEME.Outline, 1.6)
		addGradient(roof, lightenCol(rCol, 0.18), darkenCol(rCol, 0.72), 90)

		local win = Instance.new("Frame")
		win.Size = UDim2.fromOffset(7, 7)
		win.Position = UDim2.fromScale(0.5, 0.68)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.BackgroundColor3 = (mapId == "citadel") and Color3.fromRGB(224, 68, 72) or Color3.fromRGB(232, 202, 82)
		win.BorderSizePixel = 0
		win.ZIndex = zBase + 2
		win.Parent = root
		addCorner(win, 2)
		addStroke(win, THEME.Outline, 1.1)
	elseif kind == "crystal" then
		local cr1 = (mapId == "endless") and Color3.fromRGB(186, 72, 236) or ((mapId == "heroic_boss") and Color3.fromRGB(232, 192, 52) or Color3.fromRGB(218, 84, 52))
		local cr2 = (mapId == "endless") and Color3.fromRGB(112, 186, 236) or ((mapId == "heroic_boss") and Color3.fromRGB(244, 224, 128) or Color3.fromRGB(232, 148, 56))
		local c1 = Instance.new("Frame")
		c1.Size = UDim2.fromOffset(14, 24)
		c1.Position = UDim2.fromScale(0.5, 0.5)
		c1.AnchorPoint = Vector2.new(0.5, 0.5)
		c1.Rotation = 14
		c1.BackgroundColor3 = cr1
		c1.BorderSizePixel = 0
		c1.ZIndex = zBase + 1
		c1.Parent = root
		addCorner(c1, 4)
		addStroke(c1, THEME.Outline, 1.5)

		local c2 = Instance.new("Frame")
		c2.Size = UDim2.fromOffset(10, 18)
		c2.Position = UDim2.fromScale(0.32, 0.58)
		c2.AnchorPoint = Vector2.new(0.5, 0.5)
		c2.Rotation = -22
		c2.BackgroundColor3 = cr2
		c2.BorderSizePixel = 0
		c2.ZIndex = zBase
		c2.Parent = root
		addCorner(c2, 4)
		addStroke(c2, THEME.Outline, 1.4)
	else
		local rkCol = (mapId == "desert") and Color3.fromRGB(178, 112, 62) or ((mapId == "citadel") and Color3.fromRGB(72, 68, 96) or Color3.fromRGB(108, 114, 128))
		local r1 = Instance.new("Frame")
		r1.Size = UDim2.fromOffset(26, 20)
		r1.Position = UDim2.fromScale(0.5, 0.56)
		r1.AnchorPoint = Vector2.new(0.5, 0.5)
		r1.BackgroundColor3 = rkCol
		r1.BorderSizePixel = 0
		r1.ZIndex = zBase
		r1.Parent = root
		addCorner(r1, 8)
		addStroke(r1, THEME.Outline, 1.6)
		addGradient(r1, lightenCol(rkCol, 0.22), darkenCol(rkCol, 0.68), 135)

		local r2 = Instance.new("Frame")
		r2.Size = UDim2.fromOffset(14, 10)
		r2.Position = UDim2.fromScale(0.36, 0.42)
		r2.AnchorPoint = Vector2.new(0.5, 0.5)
		r2.BackgroundColor3 = lightenCol(rkCol, 0.30)
		r2.BorderSizePixel = 0
		r2.ZIndex = zBase + 1
		r2.Parent = root
		addCorner(r2, 6)
	end
	return root
end

function GFX.buildTrapSprite(parent, kind, zBase)
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(26, 26)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundColor3 = (kind == "mine") and Color3.fromRGB(54, 48, 56) or Color3.fromRGB(72, 78, 96)
	root.BorderSizePixel = 0
	root.ZIndex = zBase
	root.Parent = parent
	addCorner(root, (kind == "mine") and 99 or 6)
	addStroke(root, THEME.Outline, 1.8)

	if kind == "mine" then
		local core = Instance.new("Frame")
		core.Size = UDim2.fromOffset(12, 12)
		core.Position = UDim2.fromScale(0.5, 0.5)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.BackgroundColor3 = Color3.fromRGB(228, 56, 56)
		core.BorderSizePixel = 0
		core.ZIndex = zBase + 1
		core.Parent = root
		addCorner(core, 99)
	else
		for _, pos in ipairs({{0.28,0.28},{0.72,0.28},{0.28,0.72},{0.72,0.72}}) do
			local sp = Instance.new("Frame")
			sp.Size = UDim2.fromOffset(6, 6)
			sp.Position = UDim2.fromScale(pos[1], pos[2])
			sp.AnchorPoint = Vector2.new(0.5, 0.5)
			sp.Rotation = 45
			sp.BackgroundColor3 = Color3.fromRGB(212, 218, 228)
			sp.BorderSizePixel = 0
			sp.ZIndex = zBase + 1
			sp.Parent = root
			addStroke(sp, THEME.Outline, 1)
		end
	end
	return root
end

-- BO LOGO / ICON VECTOR 2D CHO TAT CA NUT BAM & CHI SO (KHONG DUNG EMOJI)
-- ============================================================
-- ANH GOC 5 BAN DO NHUNG TRUC TIEP (PNG + getcustomasset)
-- ============================================================
local MAP_IMG_B64 = {
	btn_shop_v3 = "iVBORw0KGgoAAAANSUhEUgAAAFwAAABcCAMAAADUMSJqAAADAFBMVEWcGiRiHB5lHR6hFS2nK1uOKFRkMjJfVlKiGC7YFB/c3OM7HhgiGhECKtpaUTl5Xp6pHSbQYGs0HxUAC6VQIB94D7piYhymOk2tHGCQVmCjU1OhYYHmJyHNJjjeOV3yvcD///88FBEAAFU6QrE/SsgL0f9FCkhAP65tX2F4fNN8keCQDpuPhbvSIjz5HkD/VTjdQzPGRlXhVVj/Var7pVj/kZH/v/8AAADrCAn1FhMQAACrAQP7+fYrAgL5JBzTAwaQAQb22sr549L4Nij5KSRMAwX6RjJsBAb06ujyxLrquLL7ZUiqAAD7Vjn8WkPxycQBiPr/AADVp6vaNCkBRu+7Aw8BOu0BWPAoAQEDuPpWNTZOJyv9NkwCAC18AAHWKyVIFxdoODkCd/kCqfoElvppRUUlBWxIR6+4AxCrZpcDxPrOt7f7dk6ZV5H9iFexdZHvGSpsOk7NmKv3ho0AG8Y3FRavdafUx8h0GEb4Kkb9lW6OaWzyqqpUAQF1FdTXZHf+8t0AI9EqAgKqdXf2Zmj207sAGbkwGCeJhsa6l6vWNU78iGn1p5ZvFxhtKS6NGBWHFyukaKa8zOnMmJjCzOb4SVP5dm8AWNo4BFaNJy6Zg4W1FymkWZG6hKe5p6jJFRP5Yzn3lpABZ/uOSkyLVlmNdbSwAxamZWnBBQ/J0ugLTNMvCwhVaNd2GyFrKld1VVWMaKmvBBSvCyWqV1qti4+tlZfBBRDTJRzVK0TMiJDqS2TtV2tMBwpQCSlVVK1/AH97IiN1ityaTYqcqeKnKEfIIU3FiKb/AP/8tY08JTA6OqdaRER1Y2KTAAucByubZZKWeHidpNyoHEjOGSTOd4v/AH/zVlb/aW//laQbBAMAAP85AAAoBwU6GRVXFwxMGhVbEg9XFRZPEhJFWdZzD8RmGhx4JS97arCdBRiEDaqVEpKOFLKEFMiNKUmNLGKJesiRm9WoBBOzBhivCiG0CCKpGoajSXm4srPNBxjTJDnKJ1HVV1b7cj//fpP8kFL+oXMMtUlqAAABAHRSTlPpoR6fZvxoHmLx/aHX/V79KP0F/fSwDBWMGv39DmAX/QJyA/39/f/9/f39mv2c/Qn9EkUG/QcEAPz8+/z9/Pz8/f39/Pz8/Pz9/fz8A/z8/PwB/Pz8h/z8tv39/Pz3A/z8/fz9/f39/Xj9/f38/fz9/fz9/P39/f37/Pz8/ASy/f39yP38/f39/f39/P37/Pv5/f39/fz8/fr8/fz9/f38/fz8/fz9t/17/f1r/fn7/fxO/f39/YP8/f38/dH4/QJq/f39/Zf9Afz9/f39FTP9/f39/f0CEA38zAEHlVQVSWq4y/2wk7T9Q6eVrrX8/f39O9NLj5j9/S+iM/39/P39cLmvxgAADYtJREFUeNq1mgdcG0cWh9ctsdN7b9d7L9Luana12qKVhCQQGALiKAbO2IAhYOBMuZgY+5KAMYSYOO7daY57HN/Fjs/x2U7PpV/qJZfek0uv997M7iIhgUty/+QntG9X37x58+bN7K451/9R3AjnirKKXK4s1P7b96e/5In9T2Q9cvvhwx/JSj5+8pT29vaMoqKMjIysImgw494i59zthwmH6y84//xPPvnZP0BnffDBa6+//sYbfx7UCy+cfvqrr/7ktbFnjf30N9DBw4FnuT4dw/l1P0jfuXPn9xcsWPDHVIF1wU5dHzU2PX0Y+H7X2F6dCIP6w7CCk0Qfc0E6OjeM32N7AK1fO6+3d31vb++bl1D9ydLNIDgaNw4Pev06If4xZx4y3HX0S0QgizoH5heitM7HH398RUMDOyqc3/DFFw0NDZ0zCmfMgKOQ5gf6eNcjhwg/46jbBGGRpmqam+fdbnek82+oOjzieX7+X1Hz69wozdB4v0BGHWrMjz76KCLodbKjK5nsw+JbQVfeah25ZbdXEEb96oyiQ4OfcCwR5hYWX/kQ+/lDlzJZh/LJl54MRw8X221lXysIjUfBrCs6OPyUE0ZBBlRFL4zO57W6Os3d6fGZpukxVU3F/6U2D8j0rHBrECNeW9HW1iMIp/3693RWHwR+9gnHCUKrEoh2qyCIe4Op+Hw+U1GpDGnAY5pgUCQqvrOtrU0XyPqXdp/0O5erPWt4+EXPPH0ssONKIKCEVMMwwNOox8fgBpUagp6AwdMpGbS1oGLOIpC6hDy/+1HAp4ePfvqpf+GUISTmCygBC2ZARDAsDtwwqTzWBWqXqSg9Ap1z5Lbdj6V6Ds2NvtGej2S1GQ34uoxIGGR0ephMqy1D9VmWkHVFVPHFIL/m4aQmz4+H0A/x/NEb0Wkyl1tEhJKoElCUSDgCChndFkoxwkyqYlm6jRBeYnT5FHO1QIqN7HmIf9GiO/BnLwP03Gzwax4h/Z5o1LciHKIKR2142LYELIuPNg/eB2AQSoiOvZoL9FGPUboN/xagSwAdWrGFkC0en+Izq8Oh5ehnyLRQUYsdCrdZFs+AQRsMt0BmQmBWBQYiRjZkznOPYiGz4BhtTg21dSueUqGH9jrw1YGWaaDqLpsUbfmqC01d0wZsU7C6BdU9DX7i4wTi8ygDhqoLwnOPAZ2z2aRYjSB0BSHnDAxAXdIkQwOpfCfkAuS5Yq5QDUx7SZNUBQUzK4D1B7KRVyPzNVEQPlM8vmoV6OTFi9oR3u56FkpgthECthmSiXBtYV1d3c8n2JUjBNMJFIg2QBVhUqNBqmjQTa9hJwC+DCEtlL7b1c5B5EdTNu39bIPCtRkzZrC6Bb/pVCgb4HIyPBCMtsk2nOfrREKWRaoDvgMhtRhCcSZ6/gvIE84IH/AcqA50qza8sA6cRpgcgcmKArg7EQ4mJcjap3BeFIiohsPLp3WFtXlYhLl2178hBQ2j+ssvIVcMfhDOOLIciSIH3Ez0nLVH4XYPMSyiBAMQmjbN0CAwZ3Ou8yDtqSEMSapJiZ4z+GeKA7c9z7bb606AU89xdI3QtJAKqXMUh47PUw1g05KnAXx9IWRJ4QTZzX63NxqgKN/DDnwRG8+gskNkYNldp/FeC64a1dUquH4s57pYEIrV0G8/p6VaVWXoj1Y4o1DjRDf9ofhWPQY9qkSnPGix5XFggqArgSkPsgZFGSoz/FJmqWlUh1WIOnfSZYKOTUFIMKtVtx9W/TqtbvPNb4kU9GZNTT2W8wun1NRspl7KD95fsyM4G/hTFi9mpl7oAUwdvxvqO1LCy9VlkCajMSphaInCNY0XsfT49fievg8XyfKicX1NG2tq9+2rXVzT17dn72ZR3Ly3pmnxnsW1D9d+WDNlyuK9orjo3BMJFkRd5tn6IRlhVSICB5Nzu7r8c0OzJMkiLcx3NvU19S2u2di0JFbfNAW1pB6+1Oypqenb18ZMtfWxfbXQofv7aujWSHZTAgjmsqQL3FMCkdTlYZVZ4dMti7DNEeJLltQvaWpqWjOZ6Qd3TZ78nclNtYBcsnHyLmbctWtX05La2tqmGuisV5R5CwOuq5Jf4C6mcIOaNIm6LovgfPyKWFVVLBY8cc50S3PmzDl1YzAGtrvmdEzv6EDDnFNPDNbXx+pbBcELoy9ZaHBd5Slc19TlKjOyyLgxMvH6GCr4ckdOLoh+5E5fg/DYXcyG5o6XqeV+hANbkobCeTVswbFloCP8zitiUZjkgTXTc3NQtIHpa7DOKJMRzkwdaFGCtQLxythzBy45cIjQoBj8L1fAwghl9afTc/LyVq5Efl7e8RvpPmByRx5oJX50rPHARYFa9FwbdHxYuCQxeGA2wi/PnZSZmTkJlJm58vi3Z2Id/27upEnMMinn8gR4EsTtwJPtWL0s+Mx/5mZOLcssLy+fmg+otz0I/09OWTm0WJZfXm7BZwGcHw4upYMrDF5eBiDKzsz5EaJ8N+UwNpgdOBET4bwDdyOc5weDzuCzGTwnE0HIBvjfcen23JRXnlmeP7V8GDhPYTZcMyTcUQ6BU889d+Q47PIyhPsovGwqZecnwm2fGcuBqzxTKnzmHTnlZcCetHJlZn6+A8fWkD01LxHOSzzvkFLgFp7Ct9lwcJLGpAxQP7bglA2tfQ/hPl9gHSxCbuayxeFtuDQIp3gKr2fwd3LzAV5WVpafzzyn2YIGtEy14K0OnB8RjkGDPCdbYYkEUPMNN1wDyqPKvYPm+TvHoxEN19xwNSZncBXWcj5J6eE8j6vRA82BwGwkHXPV1aCrqK5HxxXfTLRdj7r6GGoJVBXAKsRLqXDiliYkw2EZL/XRpMMIJwrvJ4aYZs7EW5h+iMswcDUV3o3rLxYSnDU+ZVA+1kCCzeeLxtYRgKcNizYMPOBLljL02GrLF+0/RzhUOCRLST/AYwHb0wSvB8mzQdQcCO4oxUQ/JDjYSc/JO2bF2oK2qoJJaoslqL5/VgVdndNni8QPiYuON12koAJUWlrKHivgwSWlBQmCU6UFcRBuGET3IcJlpB+WYCHiDxEOdK9ORpRuix7gyj8s3J1Chy1AgtiR1+sV0wm3fUPII8J5ercgev24HXHDTsbvlYcT7nD54eF86mmoMcv8hG6+dD+hUXWnFZ9OFhz2ofSBDZ9ylYjRbGyk4PjqOHESeSSqc4XjuXV9yjRtXNh8jNm88E6hsdljxgnUPffBwU7zyXDrV9YfHZHsnj9eYpqeCkwK3C57IUX80As6EH5d9y7jrcdTzGPbhVS4I1kQtnmse+eKEvhSQdNZ9NJHH4T42UAwI/MreSjsrUU6uFdAYnNp6VZzGzkNvhbE76kgyC3Z8EBrKfILNpSQilboEZGHgV82MrxREEoI/VoFXagqIWQDvXlf2ijETU/zUmbU0+SQDZdS4LzbSwjiPM0LSwQKp9pKSq1vS4UKe7lYSqzAJCeozlJRSuM51nSGNH9I4co2dF8AX81Z/TAa8QJsejV4YDYKKXOAl9wUjotfmgGFdbQ0xp7aFDRCtmwQzgU4UUzPPQJ2qjWOZwRsohRW5yGSbLiYJi4IhzzoWR0DJ7c14oAKrRhf0zQLjhO2ejwL4+gzaaSJNDTovIorDoYFN2JpBlS4e2EcJhI4vZSlYuug582W5xXChrSew6oM2xPuNvBcllJd9wvo2UcLq8DzB3Ro4W4KpzFfiENNY25+hCmlD405b6iy14KLcLuRCndShM1QCm92sqWfFNjZshpW/uQfw4ZfhK5zo2DbLsqqKqXAyRaF4qOrSEkUWhAq8DkW2QJGU9lagkNpxkxTaYWpJScHxVCXAZxwY4jgB9cNdUhgIGT63FXrametwnnes46D43Fb5sLn+nW163pguBEeL121Hk57h4ymsV2EhZJwlTqMqCiqQ+myl9YQnZV0wp6m0jcNuMThXwoX8IRfdsuJg2moIt7K+rmPof+4eBmGkUSXofpZi6/upUxaqdh3vBcXMPoI171JQZHCoTAuieA4dx5H4wL0sBN3e/3CgorrGy53MDCin31SG9Se/ugO6PbgAzQrJKGQSB3Xx3OuiTrmC0YmEtYs5+3LnSdM1iMb+xOXV3B+rk7vyp2r3LxmREIGwvwQrPs418dey3UxO1Tt4A8uPwuZnFCrJEBHtouW42O+zWW5JlpRB/2yOhTCW3Xr2UPijZKUcEdGb7PpSsRu4fCMBvFoaYlkMxDkgfc+F1eUlfEecejgfUsXtBCJWE+AUdZBxHqSa5+EO2OIgnVhJFQN/1lo3K/533dl4UPLTZh1g9ud7dlGdnqpKvtbnChVVfFP9vZlDgHYOjc6q4jD11mV/iS6La93uC3WyIJZoIv3gdcIz3oGw06OhJNGOBF08b+Dj7iLJsIMIf5vAo1Tzc/YDF7kKlrrJXSyfQNo4n3vJPaOkbPeIroqRbYRgdl3JMIR8uusQLzf7spIfCGSleV6Za3XegNKjkys5HjXvuK8eeUGX4E+uWktNk6EIxSN6oTx1NOhL6Hw9ci7lWtF7xFLXDtxkyvxhXHiGy4aqHvf3VQ5kemWW6wvlZXXXWd/A7Fzt1wHqnQMEys33etA0r4+K8r4ev+KICMja8RXllBrqPDfEmQcnooO518sfG39D6ZJY0JznBfZAAAAAElFTkSuQmCC",
	btn_wheel_v3 = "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",
	btn_gift_v3 = "iVBORw0KGgoAAAANSUhEUgAAAFwAAABcCAMAAADUMSJqAAADAFBMVEXonVtnFS6aXSygVxfml1hoGimnYU34oZ+ljxzYoh9gJSNoMCNnJFmTTzCrWV+yUpbVV2H94JYlFydqKF1rG1WdEyeGKjLVNIb0eSfrXnX91Vc3Dxl5S5qHJS2VMhymI1GZNYOcWFGyW4jkB1zKYob/ndfpttY9FiMpFEtMEk98OJJ1Qy1cQUWPOG++HW6WHoeINpWTMIePRzGWWsOxnkiekJD/Pz//f5/XiTr/xnH8/N0AAAAOAAHuGHP5J4iNATAsAwr6N5XRAgH8/PxvAib7JQ/4GgtNAxL4hwH8yQL71wayAgH6lgLzJHnpBQP6RqT85QzkDGaxBUr4RZfMBlX6pwOQAgH6twT0NhDKOG/9WKf8Zaz1HYHwaAJ5Ayj0dgLx6e3aC2TMJwF/AADrWAOqAFXTNwLuRwjYFGXXx81UAABOJSuulJm1GQFwR09LGidOFBFzVFn1VpXj19pUBSVpARGCAir/AACJaW/NFQXx2uUyExKzFFLHtbjVWAH76Cz98RH99i779o22IwOqipBVNjm4p6qRFwSPKAGOdXmahIimAjvJE1vGqrL9Ryn6iMmWB0HUSALtxtUwCyVVAFV/AH9lFjJuN0ayKmT77FOqAAC5mqPQK2/Tu8Pc09X8O6b4drH7mc39+VBVKA1vFQVmKS16ZWnaZQD/AP/7Zjf7aUL7dUn1t9j8+a4wChFaPUFxBTB4JAVxJUiJF0iNRlv7VC77hrEtCxR1BzCQJ1KHWmWpNWf9NiL4qcv01TP79XP///85AAc8GiWHAzGqI1a0OgSxeI34aJP9dcX752hNBRhKGxtSHCdNGS5GGS5RFEJ5BTB1OTl0MzZ0Vg53XmR/fwB/f3+IBDODNlGae4KugQnOQ47GmanDpi7/a8L3dJv/erHukbD+uDL9xCL7yeb//38AVVU0DhlJAC5NEhZCEB1cIyZSIVJYNxFVVVV4Ay9xKTVkJyZpLC9oKDduNimGAjGNAjOELHKWODeQNomTM4OHSDecUyiLbRObYziQdg7FD0R2AAABAHRSTlP8KSjzCqUp/Pv8aOakXPwj/P39KN0ql/z8DvxcIFv8HoxT/f39Bv2zzFNecf1n/RF0zJUR+/0ECA0J/AD8/fz8/Pz9/f38/Pz8/fz9/Pz9/Pz9/fz8/P38/P38/Pz8VP39/f0C/AP8/P39A/39/fz8+v38/f39UwH9/f36/f39/fz8/f39/f39/f39/f39/f39/fz4AwL8+vz8A/38/f39/Pz89fxu/f0B/P38/PzT/Sz8+Pz9/Pyrkfz9+/38/PwBB/zN/P39/Pz90tdXt8jr0Fms+/0CAm79/fz8/fv8/Ab8/Pz9BAOWDpmocvr6A28zr8v9j4axycNRiTht+xP80mfPsQAAD9pJREFUeNqtmQdgG8exhqEu9xIndpxeX/J6b7fALeodOogugBAKYQAkxU6GYu8iJZKiqEqqV1vNtiRLstXlGpfYseMk7nbc8tKTl/rS38zuHQiQki3JGYkHXPt29t+Z2T2cRngP+1bFgw8++JPmC535ydq1a78tvI9pLn6q7ALfpu2vvUI4AOb+/uo9P9zz+7nT6ODwf81+bs+e5+a/e4Welwnv/s01bRTtqV/OF4QpbdYJwnXzavFE2zPPFZ64ZHizMP8bbUQx+tR1U86zM1Q5s2bef16+598S5l8DgB8vvErzr89DI/QjcxX6eeEzG+DMrj++9trCHwP96bkzRuR94M3Cn34OhIU9PT13G3fankf6bAZpFmZ/A87MmdzZ47G9PWcNIf9z/nI9n/u/0OeF3TbbTcYnbJ7ulymh/zdbqCgrE2b/ElrSGO/2eDyhwFWahwi5/0+XBW8WrpYI+XO3zdNrnPR4bDbPy4TUAl0QZv8ztKO5e/K/d3p6gP7Wgh8R+v25lwEvE+bvIuT5bg+wz4GHHmvIOgfoc/7wh+uuqyX0tXM222Svx9MNJzRnfkTI1y4m+wXga4VPtJG2s+d6e1nvAREKBHYRWllbuwta/fNOG9jO3q7unm6b9fY315D75166583vzqPkjz1nrW/fPtkDqgDb4ZDV6NvlQbbNc67XE3LIcVlTTejPLuJ6Ebx53Tr8mAXDudAmy/GYHOKOOxyBOYRlFLnKFrAivOet+Pij4+m05nrUpaKs+b3h396L2y984fxnfk6AIcdTqb6hzpDNGkDP45J0+PBhqRaaCgG7K9A5NBgcTB+77UZCfqiOVvNF4HsBfcMNf3fttU//1TM1hLwccqQz4T5CP+mwhpCduSv0xE1dgbvSjlDI6rHGh4iUSlVl9x24ntCn9+z52af+g2EqLgQHPW749G++vkZN+TkBRyycCe8m5HA8FJDljLyzq6sLIkTOgufWeC0hg319qdi+/Z8kOBz0nnt+cPWsj17I871lwg2/O1LDBw2VJdQRkMNggxKVYqFAOt3DQ8dmS8etodhuIgG7ajwWi9WSvNF7fvC17xR4r1Hc/u0t6DQ9cuoVn9u37VZKdgUC8XA2Gza3BIPpwLjcM9nbg3FpldOB2GCwKoUWj8eGCLlv4sSJI+sV1+752Pkiz9cJH/r01+H4Q6fqo9HXH98x9rj7PkKuCYRiQM+GU1X2zkzAY5vc2WWFfJKzsapgKpPNpmNyAKQndLP79dejEbfv1okaxN8/qwAO7N80wjUT7khk7GBrYvVjG1AYMiQHZHAtnc2mqlIAt3XZQlZrIJ5JVWWAHHeEAvEUKkhrNnw2OhZ1u7dt05/AA/PO8zKvEfYKH/8nYNe4Hz948B2jMfFZ1j1psMVuyMpIc8ixdCpus1rhP4xtrCqTjjsCEJJyuipoDzax69uWvtO6esf2SMR3Cvbv/47i+d7v/g7YR6JjCaPR2Dr2ClxZW5WCsbTY7QbgBAIQ2bGMAz8hJuVMKuaAz1imLxgM2u0ul6VlEOoc2bCjFe4/E4280qjSNeuE34LeRyJRZJ9xb7sFqt5N+1cC/LTFZQ+mwuYMWtW4g1k8a29hY5nKPDoUDBpcFovFvHKf5jAhf78tehB6PuZ2r4cyzz3/l2tBk+jj0KzRuANP7L7txv0HDuw/ZjaDLJCfmEIgTAZkjqUzVZmYLMvYD6sNEs1sWbnvWNZsNkDQbNPpDyIkEgH6xyAiNd/9xzWE1m8H9hffORh1602kNo3eHDu276benR5mNvjvyASDVXYQAuTv7laqV0/PuassYZfLYDBQsmqb2x0d24F0H+gEMaP5+C2ETETGjMaxSCSid+tEQsERs8Xi0vQ+0Xt372SXx9NlC3T22Q0tBmb2lnHZ2u2BhO06+7bVYXCxo4Ss0kfc7oh7rHX1cfetEPAfFTR/vYascUdXt45Bu2B6L6EZM5orju6dhQZud4QNdoP59OkwO2G2GAxVnW/1noUBlh1xu0GF6xjBHTm+IKqHRLla0FxLyanIm6t38BMIJxkz6uKKdWPwWa2TssGyH4bYbGFk2GIkZaCao/i3MbiLw30AgH/H3/TpKLiueYZQX/TMmagCd/sJ6WMEV7obC7fV6okZzMdgiPch//TKlStPm10ueyqAwSM77iqE67nVL6jXP0LoHg0l693RBdtVtj5JySDrvivrsTLzxA0WJeAWLDiw0sI0RjjzXIHbCfHqfApc/9U3fHpKntIQ8khk+/GIwvb58nCL2YNZaWNwlAPsgIaPHsCrZsL1ebjvjXrdekgYQhZFtoPjcATNXSqR3eEwgwMYdfHIzHNUPGvOw6d5HkT4lNX79BMMrq9/o15pEOA6E6FNdoS5rAi3MjgPE3M2POU5lgLQvNPuMtiDENc0WQD31es3E6IhVF//1an+uPV+vNCOUW31sGjxQCgr8HDYoML7MHMdcqDTDpnVBLeIWl8hXQ/xMh3uc2u94Dsknd0OkzPKYgtMwc2GKVlkVr+qIGkNQUK9fl2erNPpfbpSBnf6puBA1+e8FEId8eOwtrDaukMGw4XgUHLS6XFAo+LUry1gAz0Pr9cXdQjgj4ZBc0PMAXOkHAq0qJ6bFTjGuQOnkfi4nQ+nlCxEI1yrwovV8lMyFGY5akP3YvGwvYUFi4XBXdipYDbGZiMV3pgsYhfCizz3JSVyGIuXK+3BuccRSuO0gCGTZQMKIwiTNizlIFwyDN5EGkuK2GAKHIdWVwDXNpLdK9HRMIuWkC0GBLudRZABQgMnoGCah3mGqSQRU8l0diFcl+f7Sk1EyvI04vkvQ9yz+GE+Yyt5eJ8K1xazC+C6IjjWdJajFl4WbQ5DC6Y/iO1CMlMmxuFVbIApEUv1ukL2DLhOhXsRjoUxxOGBFgsrlKyU80gMxhlcVuGrSovQpTPhujwcazrAAxweauGxYjGrGWq3yxxuV2YKb5HfpXm4dkorRRiIxb4wwmVWdW3WlIGXRfNUEhXC7ZcEV/BJBrfgTMdLesbAZJnyXIWzSc41DV5aWqrVaUs4XDcdXoJlF1CuNA8X24XgbDxjSg5Rv66IXQjXFtMh0GuZ52HuuS3LKzoqdSlwLcK1eXhpEV0LgR5GkVNKoKdnwKt4JHZi2YIEpckiNLM8XKudBqctGB0tXHJbHh4ugsflTuwEVHNRhefRRfBC33VQFymuA9VAj83wvIV7PsfOFrmSV5vPnelwdqi0wPcSkd0StMd4cYlPh8MsB3OF3Cmx9XMjzBTsdqf2IvACZXS6Eq+J3UaHOmG+KJii8/CAfNejtbjSl0Sv168tLZ3OVuBOtTOFdL9f5HxpqNOBiwuO53CXfbBzN3uIMw37/XBjqRb/FZkSik7nTDi05/d7RZPEnBsKqrrwycLO5ZBMXm9SW6z0xeBOXbFpSxif6yMh35x1gddB3qJJRHRpUYTMhGtVuBPwzunuq/4zfosBlyjgswhygNKYjqXvDS8wHBaVz79oYa3R1KTw2WMebRL9/mGv1jmSK0yaaZYs9hwtJzbCM7OpHQfZyentTIRh9J+yny4kMDgGG2pyTguRi3oOLK/6hC6NqF3JUVpZTYn0OYgf7vnU4zglJuif03kpsuhWwd3Vy/9taSXcmGPClOraSU2rsZ/Ccq0EqsI11dV1YNV0+Wht7ehJSrUXkCVXBC/hB9sJrezApzrjCvT9vnZQaZVIaxuMxjpCRyAtqo2KLe0wbi03LoMlotjeLopeGPpVondklcmb0+ZyyZKZcIm0bVVuXoEKUJQVDFrcAnswQS1V4f2VcGVigP3AgQqZROUrlZIlYOqA5lR4O6VL4L6O/gZjwjgAvcDBq2T0/mq4sUkiv3h1FLpRvmlTJanp76/Bc7Xw7M9TobKNwFdq0paUJEEbhJMRFS6SNngcXUJJTTl8kCXGTRS+LSUDHYlEYrSGSlC3JdoPbkM3VmxtaOgYoAMNrXWjiYY6Qio7Eg1L4XJ0PZlUPferupjIveByJbkZe19OG4wNdAN0hJQzITogNDCBlrD272THEnS5IlMl5VfB5dSbnIJ7EY4jIJE6Y6K1DcS7F+6rLIcGAL6MLC+vqwOlakjjsKTCB8r7q5cZjdXfRF7CaLzzb+GWJQ14OfGiKlo/g4sMnszB+rPamGgA4Rj8IYTfy1ypXr4Chq+SSH6Rw6EDA0uXA7wO4JsIuH8n/L2EwYTwpB/y0svhOcgygMPzSmUCR3LJiuUoiwqny5SeE6kE4P0M/k1+rA7kWYEaLV2B4VqZYHA/wkV8JiImL+Z6SQ5zBITrqN0CykPXQYnKl8CVAdh5CI4hHNxhntOtxvIB4FXX4R4M0VL4W9YGR0YpZWV4RIFz13Po1kn8QYfF+gaAYyPGZXj/nQmEN2FfmedtDcbye7cUwJfXGPnlCNc69U4vh0uiqNdjeQBd6GNqEhGMOSPItKwmwQ9tIBKOEtd8k5KoJxX4ChTeWJ7gcL1+RDQB/GaWwXpcAKDr9PotiQREewMk0WPlo9WbVleTowfL+4+WvyoxOH2xfPVRSIVXG0art6yurCyHC9iGVr9UV4fDi0s7pyiCp5ovoS7i5ogeYt1vwvQ98uL6Tcw7zH4Jlg60yYR1Fi7UQkRREwt3Kp3cwAovzFTUtJ7cvLWjGgIWco5uhmc2EdYPT2q+TFEX0RfxgTJ+PqeRmi1bfkFmGPXmcsNUqbUYIgMFJ09ynVrXk0ZfPZQy8PP7mn94EnUB+nYfzmrDbEpg/mDRQpdF3DTBd2DnRkQJD0EbMDpHCb8Ab6kdhRrR+sUXKbnP3W5Cx+knNMID3HVxURTpSb/X6+XTJMyeELFefxI3+MlqRA4vSMLYS5+/HjZ8D5NLOnH06AnUaBGywXHpwxrhQ5SpLoqP1Ef0fE7xi5Jk8mPeTtnnCnf42OON/hLWpF9S5ZHavQiDRub9u6Zs7wMqXVxUH41G8IHXmfNri6YvZ4HxMyL+/mDyq2dQLr7eYCah44KmTPjUk4TLLorDm+u3Hz8OLUR8vvpIFCyCO9G8RZjhN59zpD2nj6iGB3JeL8eIsO6VPiKUaYQy4QWJcNmZPTKxaNGpiYmJzYvexzYXXnHj529c1D6sIPBn52c/LDRrBKHsew8X0ZmZTCbxSg31Ny3GX0TxJ+5DXEDxL2HDnP0Avt3RsFdajE6kvwQe05ByNn+tUCHMeraRZd4HxPNFnyS+UPhCBJp5QF3NSqbLssbGRvUrX1fTxocPKe93Nfk3zoufVc5+IIOy9lNBmDXtJVSZ8OBPf80Xm1cMhl4//KtDU6+UNUXv2w+98OuHRdMV27xfLa4ofMmlKXpXCfa9Q4sV+wqzxVMGO18pOlh8ejETY23ZxV5Zlt3RLHwQq6hofs/3oc1lFWBr71CtooJt196xMX9o48aNFRvz+xvxeti/o2LGS9H/B3vRIyeJiKbPAAAAAElFTkSuQmCC",
	btn_bag_v3 = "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",
	btn_upgrade_v3 = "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",
	btn_quest_v3 = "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",
	btn_settings_v3 = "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",
	btn_exit_v3 = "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",
	meadow = "iVBORw0KGgoAAAANSUhEUgAAAJwAAACWCAMAAAAc/REZAAADAFBMVEUoYxrhnyZdWV8MZt4dYaNbZJug3iMjmSKdZyFgpBBgXiPk3SKhmRofLlkLpqQdmd5c4R4pWWNXoNqdn6Ocm8Zkj6Pe3FgnznAeISgmySogLJXPbBmYZVYrnVhJKKDV29xmYdVJLZteJSLbmlpX0FWvoEsd2vZSp2IZDWiYzN9iOcxj0e8VCTUky4mSapHNpqwCOctmRNao21ThKlHmUVXMuMQjElkfElvk2JVROFVjKqhLLZGtLVUAAP9nCnNVVapxcf9/AP9ePcudyqeGc9beMDdqyYyaOQj/AP9oRLv/f/////8PBy0/P78/IoSqVf/Ydo4AARHy/fP8tgKt+AMtx/z8xwKM6QX811QMt/r7qwEAAAD85VgAivwIqPuV9AUYFFEBlv0FBjH862gnuvslGWxz5QQEaFEDdlFp6v1v2QWz9v00yAf91QH98m0Eh0z8yE/R+f1Q1gRJ1/wCB0j8+tgUFS75tU0WwvxORy0EmFJ05ix0da4vtwvkmwVYOKxOxwfP+gU0KBL1p1BY5P1QQw0GhTktJlP+9jU50/2Q5vwDd2gsJXAOWDIOpywKljEGWKsQtiePiLMvqAu1VRbnm1YIp1IcFmNqVyY60gRxNioJSDIBl5F28/0GWU5sR9anmbSM2/qs6/sJdjGR9v3u/AsCh48uxlIDeIxMuAiSRSURthcFp8yIORH158wKZjEKR0oDhmuXlbPJtCgrGBSyqLLRyMZSKCb+9U8GOC0Epo4JqHE1OScrmA65rDJQOCsHmG1raq6VRBTNubUOtk2nSxJSJRcKSBJ2NBWn6QRLyvyK2ggiFllJOhE3Hog5J4tqKRXKqSQ3NRdJ10mFfLQCV+84I5E11E9q2itx1/uFPCfz17YLNxIEh6xtyQYMt3Hyly7o2MgruVJwRjTPilQIKRS8sTjLZhINWBGtVyQOZhQvhgsGR9EGaWlPZrH65boTqBP9+IsKGBFLyTH9+rATx0xoWRjoyrMKttQpGHRNLKdMqAhq51QrZQ5MhgnUx7ixHpsHAAABAHRSTlP///////7/////////+/////////////////z///+2//z0////////Ef/7/x3/////uf////9bpP//FWb/AQ8DAgK6//////8BlwIBQwRwA//+////////////AP/////+//7///7///////////////////z//v/////////////////////+//////7//////////////v/////////9///////////////////////////////////////////////////////////+/7r+////////uf////////////////////////////////////////////+3/f//////Sy8/rgAAMcdJREFUeNrFnAlAU2e690/2hYRshJ2CuGurvbZ2m+XO3Jm527eiYEAQECHBQBsWQcWkRabFCgYqULREKRpls7KVRUTKDgp1ai1WUUSRoS64FWu19arf87wnCQHBmbnLdx8hCScn5/zO/1ne5z3nGCrYzhb8Ch7+52uvv/7TT+LwmezLCcO/bMujoqJw0a5dUbvgZRRZ8DyDlckT+UP8+uuvvQg7/+0Cex7Kni04+MXXxbDqrvANGzaE/yXb9ZfeJxa16xkjb02sgStZCIHv19PCwRsLfoIjjojw+++wiIgNwPfTAgIyFW4BqBYVteG/h8wKGO4eBeq9OBXuV8GvRbmHE7S0H/miL7777vPP4Ye2L4h9990X9vYd2hffWV58Z104d+53lge7xXafstsWWZG2L0TCNCvea8H/PBnuV8Gvu0dF+EX4pfEdQn5ISloxgyVNeWvmNZ9ZJ4nYjCt9H+IsrEW8qAk6yuLTn9x3gWxpopDvf/hhEkSSdaNJzzF4d8VfWse6xZkIk5J+COGPA90u99eDfzsBR7NFRAgdAO2HH/4KNf52e75w8D7u+XuHDyx0C6xwC8Cnu8IjxkUHCRuu9A7YkSNHQkJCyCN5eMdiR4jZ/WF5FYJr44N1FevfxBxoC5nYjr19b93zERHk7S7w7Is03K+DX3OHmpnM+DAEVvr+nRAHEf8DsJNo9Avrw/PNsp51TfLKsoW/8EkhX/R5yDuoyvfvfJ4cQeJuAcItWPBiVNQ28TYGfWir+Cf/e+rIB6K3j6A0HzKSN8Do8uKvFgDcWxBw23ZsY7xNTOTq55cs4yiVSoWirk4Bxv7ov8TYbLZSYTUlRwZ6HROhOm87iGDo+wqTgloATt2xTSx6exX+E/r5iZWLMzIGMiZCtXfN32Jr15JH8mot/cezq+Abawdse4jJyMhYqBRHhO8mAhG6qBeDF1C/DhZ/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",
	desert = "iVBORw0KGgoAAAANSUhEUgAAAJwAAACWCAMAAAAc/REZAAADAFBMVEUwGGOSYlklFFxPLKCvllgiE15xXFMVEycYKQpbG3BPK5ZmNtOllIzfZR0vL7lULaybwwD/AP/btKYpJWVXM0tzPbNeYSt/f3+SPmERCTgfWwB/AP9lOsVVVf9qQdGppzPAU1XbtDDOvFbO6QP79GLdwp3///88H4hsHBhEIn9rRt5+tAGHLyS3eYP9yDT8uDP9x1H6pzH91U34mC/7tgP7d1T7xwL8uFD92AL91mcAARYBAjH8pk/RZTL7h1H8l075qgMXFlHzhi8AAAAlGWvueTD898b05cT8+pn+0jn95QiRRhPMWzRRJg6tVxRwNhKxVExWNbCIOlWwSEgoJG3TeIfxhxMCB0ezVy79+anWd3nXlgX95XL+9zHRdxDTdS2JaBbp3MX7ymr95o51Sun55bW5Y4WyXIMcFmJMOySxZRHJWEo2JItnKxTolYnx2rSkSxfDrAdyRxA4KQ7ShivzbFGvejFQNxNrlwLke3eRRiuSVg71lhVxNitJdwqIOilpZC7jiYUnJVR0NEnKaRNuWRSVeDGPtQG0ZiqHPBdUhgbRZk01FgpFGwzZh4z72IxwWyPFaoWshDPphnexdhV3ZhUsVgTmazH0x5GvWHjUlisSEzfShhP0t3KPdhGsyAL0qG5qKiwxHYQ3MxJaKTCNaSrJsQo1ZwpUVg51RSWXQ1WIqwEvRwaTVirQhnLtuY0hGVpRRw+3ZHbyl29kOM2xSzQcIlVMKqh3pAGThUbQl27pehT98hLPd0nJanZcWidQZgbPhU09cwyxdkrTpSvWpnH89lBpLEhDJ5hsQ9fSlFBPQynsyqkwJzGdgTuuhhJpiQO0ZknpqIn76ColFmtMKUp7Ue/I1wb75E+il428qQi20QLYk45gObd0dDy7c3OkvALWp4caSgKahA4SCjUAAH8pCwk6NS5GM5J2bGmyhUuxlA3WpFXauI/ie4J0VlVneAN2dEG4lSvGWhUAAFUAAP8cI2cmF240M1dVAKpcOMRVVaqsOS4oGjBGRE1ckAKs29bcAAABAHRSTlMZ/2Kl/5j/GP8VZff//wPP/wH//v8P/wL/Qf8CsgPO/////////wGD/3C2/////////////////////v7///////7/AP7////////////////+///+///+/////////////////v////7////+/////////////////////////////v////////////////////////////////7////////+//////////////////7////8///7//////////////////////36/////////////7T///////////3///////8uAv///v//////////////AwH/1v8D/AP/////HFyx0QAAKG9JREFUeNrFnAlAG9e57/GSvb3db3uXd/d73y5pGIzMIpAEAhMhDWYRMqaSLAKOBRgiyywSghiEEZupzWoMGLyBzWaMiV0cXK917Nj1kuTFTdIszdabfWmbNve2fd93zsxoJITt9+5r35eANKMzZ37z/5ZzzshMRJLEIvDXXyy/7/nko2DJ92Jiq6MazT0eEtaev2/5X+DZf7mIhxruX/680Prxxx/nfz8uGtkvaSA1DTV4I7QVe6AHSg8IQ1dSUvLFfW8lJf327XBwsHP5F8nJmty42P/nFhcXF24fb3uIaTQA+MXypKSHFsP9Kinii33Jfwyy/4NL0JSUPP9W0m9D4MCl9yUjWlzcg5WNb770xFL20ktPHDr0Evx+4qXAHmKHDh0KbXzoEN15SHgjtDsk7BH2vvRmd2UsCAN4+5Yn/VUQHLA9v08DaLEz70evfpTa008/GrCng+37YD9G+z5vQY3/r2x19JtbUL7kkvuSviGB+2XSW8nAFhdb+cRqYqT1c889B4eslhyPO4R3P/7xP/3TjwW7fZs0/Q/ao6vf30LEex6CTICDVAC2PXF7rq9eHR0dvToI6F6v+9EwdPxH92p46iEIrMeBLkKA+y36dE/uu4cQDVuIHdKTLsVzdykWNVzqUNwVTfCe+F2u5vF99xGwCGS7b19yvebZaPgY0aLfH2qs3LRpU2XAAu83Bdmzzwa/3pM9ixa8a6Zx6Iloirc6+t1cTTJkxUMI92dJy/dlZ/9aYDvUfS3uP2i5aGF2L90ef1+zRQl0j9cnJ7/1q7cB7u0HkrOzs39P2FZH2/bkauobjmT8ie1IQ70m99oQYVt9qD47ed/z4NGICHBq9rfqD5HdT2zJzf12xqp7sARqobu3oq26JwtptzXj2xrNs1EkI9/HYToi6ZcRSQ/sK8n+9RBl2xN39GbCqnuEWwS1hC2BVj07Ww2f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",
	citadel = "iVBORw0KGgoAAAANSUhEUgAAAJwAAACWCAMAAAAc/REZAAADAFBMVEWZYVvolmAjFFqZGCqfVKMpG1hnGy5wX1qZJV3qKiz1Ui/mX1P88CQlFGObXi2umRleKZalndYQCjFOLZ1uWiCnlZ01GCYnHGRmN6fEn84jLZllAGVbHmVPLZXaJE77+qHdxvw8RbZ0WtionVrEbv1iM9CXMIyeOuLaSJz/f//FjQc9PMJiRLF7Vs/UM4P/AP/GkIv///8PBzk/P788HYU/QEZ/AP9aZ6J/f/+iWd+qqv/S0k8DBSspJlQDBBYVF04rKGupibP6twG1lLpsWI5wRu38yAL+1wURFTI1NG4vJo1KKrQnGG+vd/sYI1IXGGtUNctSR4qVZfmKWPZ5Y5RRRXUAAABPN7FpOs6EaphGO2/65f2Rd6vSlvtSRq8JC0k4NY7zqwF3Zac3KLJGOY/HiPxtRtTmuf1wWa1TOeala/ttVswkG00bJWyFaqq0lcX+5AYrJDV3VfXoxf1NOxkoGzRIOyTx1/25hPrlp/2JS/A4NavIwzAtG4iVdxBnWBrHsQpNNlBFK8VVRck2M1dYU4+agrLbtPx1ZtJFKZSoiSXUpvyrisNkTI0bJIpmU3rIqghuGS5GK0iNcptaQexnViUTG4VqPOmJZc+tkywUEhuEO9FlSa9SGDCOFytQQyWPds5uCBGYgQ/8+pCTde89J8NjTHlZU67tChPSChX+/HFLKTlMBhCQCA7+8v56c7E8QoStFCn65y9KKHFTQhr660kyBApaUspmOkyJWayoWPTqBy55ZuSDWtTDmrPFpMVZUXiwWqvzFBglFWvKykbjnP46QXaXh86xlfBsFlHKFysTITxsCE2JRN2NZG6vDBmsiBPLBzPFvSbvFyoYKqlsSU+mednQp7IAAH8pF3BMG2llMbuyBy3Ee/xLQ1ZhLrqwdmvFZLT8+U0AAFUAAP8sCkwzJho4NS5QCCtxGWh7dMyJCEuYhuejTenOTKfQmgfymFVTC05VVaprJmyPag6hfai1lgvSExsJDmk/AH8pGhlVAKpJGE13EhV6dJqKGVIOyskwAAABAHRSTlP//2H//yX/////////k///8v8lm/////8c/+sC/2j/////6P//6////wL//5Wj/wH/AUIErP8C/wL/A//+//7+/v/////////+/v7+/v///v7//////wD+/v////////7//////v/+///////+///////+//////////////7///////////////7///////////////////////////////////////////////////////////////////////////+x//////////////////////////8C0////////////wMB/////////////////wP///////8E/wP/////CCLx3gAALaNJREFUeNrFnAlgG/Wd7w3hLOUq0Gvbvl57vN19e7z7mJn/387YmRnr8Mgay1bskZDHimJJDnKixLHWpMaWY9fYJgk4JjjB7Mvm2ABJCCUEEsgLj5tyLEfLWV63HAV2S7f3vd/ff0a2FCuB7vV+EN2j+czv/v1HnpqWMvnbb+LmP5554QMv+jKusHLx/SvKAw+ceSYhnF3OU7Pw8JtAO/vCF+mjQRLG6F+ZBD9YfisgLsRYkAeI72+rweHFsx/w+VhMkpTTSfV3JRLvrkxO2qjiDbrTtHLLGIbvwpaWXyyG+0XLx4AWOz3Yv44s4MZ8xqehvW+eBPfNljNdNEn5+Ia/vPi6RXKx99pXfis5eZNTfcV1P776zp8THoNx503rwX2n5UKfj+DXPF3XcFWZfBTy7W//9YL875KUXvg2BB+66p8jy0gafnwnVCMFDd/HWn6nDO47LQ/4GDT75o8bljUsKwltdscdXysngvw7kvIXCPOOO+64atk/Sxpov9dtgH2ZMXC2qzsB91+JTZOkq4HW0LBAt8w9KBCSfO1kcV++o4oSllU++y34Ln4TdAPQ3Tc9uF+0XDgQZDHtOoFWDvcvIVf9Np+Cdu4kuhdFzALud1rOHPBxlvuKy7as4XtXb7h57c1r165ds2btzXTvyc1l4r20Zu2aO+9cA1n7W4v3He6WG66+ruEq8ij8vyGmsYEHyO1qYN0zfVznw3UuWt3VOen/h7Dc5XVCcw2gy/gGzgRdDYz7osH1Yc+mV+diSDadEU+GhpKQ2VRJ0smhIdvGG51lYgxADGOAkvzAgPFPEs5ZTPZ8vuHmIEfIfqel5mcwKtezTy8TFr0zxnydTStJrq+v7+1tbg6FQv4FwbNQb29vff311690pemvXOnsnH9QIY2djR9ODOC9JVS0rE7mvoELW35W86dQnM4vd0PhrRjQSLDXEttOf7e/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",
	heroic_boss = "iVBORw0KGgoAAAANSUhEUgAAAJwAAACWCAMAAAAc/REZAAADAFBMVEUWYmOinWdgnteXqMzXoF9hX1ubbCQnYiOfmCYcKmOab1MqlWBfmSVgn6QdX5JdmlscjJ/Z39FfVxyfz9XbnR4jk9bm3JkPKSdJKaoWc9bLeBubspxQbqmS0wf57i2pz5sRBl9MdchOOiGUc5fRzmMhEWEMBjIgEVY3oCEzJpJUMqfesJ0VxflRMZVNPGJjFbHJelJlONpVVaqUyGyJW/BIHmxqav9lyWJty+IqKrhiN9GqVf8RCTw5HoY1GoYAAP9EIXh/H/9oyg1vw5T/f//HpsT///9zTMPOf52t5/zQuLD6twP92Gv5xwUDBjGP1/ru+/gVFE4EmPz05s7aw7WJeKj81goAAACT5vwAABYMpvz4qgLQ9vuy8/yUhq2KdpV1Z5Gql6u1pq5w2PwvuPzp2chzyPpOyPywl5UMC0b86S74x2n79tEmGHDjybWUhpP+5XFrWHFjO8nyuGgCivhOqBMStPvKp5H95Avs1bdSR2vVyMbxuFNruAnFq6orJA1uuPZ2datzdpGJyvUaFWRMLK/HiAvNmG8TdzVKuPtwRuYrJm+VlbA2xP2Ca5PSpnEbFBqmiZBQRlEyNTVpWi7Opg762Sv4x092WEr5xjD++G0shysrqvlva6V0xAbE6/txZXR5eSszN05W0v1wVRG6hgoSFS554/21o5b55U/71k9TM7fVtZL9/bU0lSlSWIyo2/bzty/9+pBImRVVtBGxiGxUVnJuiKnW1c83JI9RZZFsW4fSl1EHd9XRmRH+9lJxlrDvp1JpQdTUqFZFOk2Y8/4WRi3txoytmFI4lxlSd5XEm4kpJ1FPZqZyZTLmuosSaaskGxDPhi4QaTS5tLPLusQROS0GZkf05bYydstQhq1uRjWydjPsly3tmFEwHIcyZpNwhpZyt9XSlS8tKy4wRkwtWC4yaLM3iBWRlpSOprbrlw4Mdo8XhDOji6nwpi4Oh3Jpqg+RdnGyiFDz2IwRVzAxRmoyd61cOcRMpi2IyAYRKFERdrFUVFNxdnOKaHLsuiMEAAABAHRSTlP////////////7///////////////////c/////////w/8////nxhb/92i//9f/wP/5QP//ycC//8DvANNeboBTAP//wL/AaP////////+///+//////8A//7////////////////////+/////v/////+///////////////////////+/v/////+/v///////////////////////////////////v/////+//////////////////7///////////3////////////+/////////////////////////v////////////////////////////////7/////////xHG7bQAANedJREFUeNrFnAlcE/e+6LMHwi6LClhb7Xba03N61ru+d/f7XoYloUkgSpjJjAaDCYkpxRgSUgkqWCM5xBZERDm0VaSUpcgiooWKCy7Vg0vd674vdau1dXm//3+SEBTPue/dez/vJ5BkMvOf7/z2/z9jOFkj8iL8vvraK6EZCzJAFvj+YsmHf8GSjzfl+zbm57NP8/8zEvrKa6/5IPzCGcX22it5iCgjD0v6cyVvRMbe+qwEjet7yW7K8CkilAV8NRiPE4wWmr8gPX3aNN+5pv2XytgjPnXNGQvyXwHrPQ0HG16Bi2FH+MOfguR9+AHxvfC9+q+XP0xDZ07Pyw99LeufRsO9mvVqaAamnyIKiUtDkpmZif/4pcov60bJ7D8v/vfn+SQzc17m2BL36Sd/QngL8l/L+mUw3ItZL4YuALVN+yQuc968F2bPfuGFL5Gs8MsXX3zx+VNi/Hws+SJIfAf6XnwZAHyupIW8D3h5YNoXR+BezPr7UIjN9CkfgbYy2St+Cg2xGZ8V38ax0L4YORa/WvcMHGgR/gRegMxLE4Eb5n3ro+Ngtldx+IiQIcGU80BxLwSZ5gVWgnFZ+TJIAvsEqTzwAt7+S1rDcHDyuHNAB5Z91Q/36iv5wBaSGfC1lDElLSUtWEa/evrlU28Gxnhq68gTlg3+jcsDur9HugO4v8l6JT90t48tM/Mj0bj3/xAka9YEnv3hebImIL5XEO9syD89yprAk/H4yZ/GI4En748LSUFOBQRT8tYsyH/1HxAcBEN+/pIlPraPpqQ/nX1wdnnqdfp/seCct+brNNZ4yyAlvwIhy4HfV4BNxG7+GvJ26L5N77Hyznu8+fPnn4mNje2JieFt2jRx4qZnZeLE996Lh33fiQfhIUFP0OET4b2A4D3hITamDWT+/FI08pkz8Df+PfxmZGhG3jlWRXG7l+Tng9I4L2a9lr8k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",
	endless = "iVBORw0KGgoAAAANSUhEUgAAAJwAAACWCAMAAAAc/REZAAADAFBMVEVkVB4uG19gK6QiEVu0ptdmc5ojDmUeV2gQCjVeYHHXLP307U0pFWwjWZRQMZCRcyObkquoWdaspCsWIt0dTtRgUeIiIikjEqFjEtPTsAx2AHZLLJ1aVKyFNbhDOC1sRMdlkImqVf////83HoUAAP+AHdeGWp2wqEMQCzo/IYRHIF9WGp5fQqZVVf9ris3Cn9DLyyvHwc0AAKozgXpHMH9/f39LhWWGfVG9weQVFlEPB20sJXELBlMEBjIyJownGm74twL6xwWVd9H61wZVRpMYGWoAABWqhvEsGY0AAABwRvH6qQBLKK7+5g5QR66OVvhnOs4UE5E1NpEXCodJN5MuF65iSpZPN65uN/KHZa/yxvwUFTKnaftIKZBuR9OudvsYGKxRKM5wWKxRJ+ojGVkzFsztuPyXZfjUpvuOSPeYe+QuCqtuJ/JSVbM1JqsrJdBwZ9AVJG6bguYzNXVLF9GScbtRBfGON/fMmftUNcsrJ+lsB/ZRNvKOGPnBiAj31/xxFvIpJBKOJvQmCZWtV/psWM+ohRQoJFeadxRIGa9rSLCLZw5QGeuuKPw3N6muN/mIa86uRvpuKM9ZVccyRZXtqf1WR8t2VuvLN/3+6yasGPwWJFY0RqdDN3NYQvLRR/yagdkWJ4o2CcqNCPrJiP3XtPlMBtAaFRrxiP1FQ1DNV/t4dxz95f45N02jfBVrN7V8fCfuZ/1uGdD0ePz0mP39+5TRePvJKf3OaPwbHMkdIcs1MvNoKbN3YrQVNI4vGOeEWbBJGZaHR9OagxREB7eDgzEWNm/vWP2LWNCvlfAmHhCLNtPsSv2HKtapiNobIrNUU5b99v5tU5kpKTTNpwo4B+VLRHRzc9qxhSTz2yZ7d+WmedFYVFZyZ40WRWswVKxBOVdXYrS0pPEAAFUyMjYUOFMYN6ZMORNoVypiWVrRmQrWxvMAAHtDKnt1ZuvMuNj+8zH8+6IWDUwYR45+gCqVhbOpDP2tpsrZ1vD99nIpF287NsVUYsZ/P7+Vkey2lg/GK9E4AAABAHRSTlP/HO5l///o/x3///+i/1j////////u/+/4/wKqDv//tf8DAZoB////WWn/G14D/////wP/hAL////+//7+/v7+///////+/v/+AP7//v///v7//v/+///+/////v/+/v///////v///////////////////v/////////////////////////+/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wP//////////wP//////4v/////////z///BP//rxr8KAAAMLtJREFUeNrFnAdAG2ea97Hj9LJJNtl6W26vl+/K14eRZgzWoEGZFUJIlkAFSwiBkBASwgghdBAJmUAQIFENtjE1hMNhKYfJujs+l3WJneLsJZd6m3LJbrK3uylbbvd7nnckECVl9+77vsdGDCPNzG/+z/M+7/O+M5qM3FW7BX9+cgdFURzHcmDsiq0uciuWtvKzG72yxKwz9g/uuAEA/iUNKGNl6Yfwc8NNFEdJJFKpVEJeP9kkGwzOi0r+olK/yJr0D6Qb4qYMAH/xkzV4GWlsN7AsEOX8XzMp7nyTUxQ5cRlc9pM0uhTcV3JvuYmlRLRHHnzwwe99j7yQXw+mllN/P5j89dnt0z//iMgvYW/609wta+H+BWXD83ok46FnsnZ8gv1Tuu34z7OsLz+RgYBSjvtTEv0rcFtyf8JyINv3Htq+49srtnfv3h/v3Zv668c//vHtP/8HtH/7t3/7hzX285/fTj7+7c3stwDc/vAjRLyfJD2bIcbbT1iIW2nG9h1ZWTvS4fauHnFvOlw63s+B7fb/IBbRDg6dlQFBiXQ/TMGhT4HN8Ay8n5VOt7nt3buW+re2HR+LDwH1GwO0C3YL0S4DddvCsjbq6S+LbFnwa/uKPbD9t7esdEutSltNFtdvk2TL+vaXvyCVsuwtf/hDAvcXuTexNHdoe5LsNxlvfs+QskfWG1mD6w1pnzF8mq3bxyb29Nff+g3KAoDPGCD/3YTSZeT+V3CqjT4k6rZjzw8+Pfl+Ukr+D2wsffohZMva8RvMzjcAXUbuH94CWdr7mx1EtgxIieQgmWtM8v/EOMnXtxO6h6gWlsv9w9yMLbl38DT9FpHtmaclVOamtn4/vyvwmr2l7xteMzmaayGNckcG1wLS/TAjF4XzPYNwz3yB4tYyFYBtSvcpcB/3bua6v9JPH46mTdLteKaFZn+R+5WM3Bt41puBvNuJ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",
	btn_play = "iVBORw0KGgoAAAANSUhEUgAAAKgAAAA6CAMAAAATO+LOAAADAFBMVEUrWR0lZyIpVyOe6GG43JRrjGZ13F+FuFcuUx4/YmE/vz9VAFVmZmZlbXxYfIpFgz9VqlV//3+Wq56dwMX/AP/d8PQXuT2N6k9240r0+Ppp3EgDNRFU10UAAAAqyEcRdjIDShkXukAIhi8DKRAsxjw2lksOlDMzZjcRVSXj6vHP5bMGUxskeDcBGRAMKCva5e0bwkKr8VMPaCsVNzKv7WLj/qOn7VQjuzsbwT0kViqZ8FMXpjnI1tkISiMwSE22yM0puENPyE3N3ObZ/JTN929DmUtNp00qhThPtU0vp0lPZ2zh/ZuVqK860UUrh0ZM0j0smDd1ho0FGyU3U1Wz82UZqUJEV1sAJQKpucS71NhHWmNXdHfN4tkABQAXhUFGzDsJNAwbfEEnPUcSZxoiOjYupTlpeoOouLv1/M8AVQBld3puyVCKmKLEzdHD8lq51uMACQ8YOkIkTCxQkzdJpjtm3D6L2lcblkV6l6MBGAIBGQAAPAAUVSaImJqasbUIKAkONxIaSScsZzI+0D1BS1VVVVVc4U15lZpkuVGCjJCOyVj///8SRxYRSBkURBcYXSY0ZjFMYllKgzJKikpGjUiWt8LC62UGJwYDIwINNQ0KORMXRxoWSyEeVCIdZzEAfwArVSkkYxk/fz9BeTlMsTp/f3901mCWy2eiqbGs13DD45sAAAAADgAAGAAAFgAGLgcAKioAPz8ZPiAcTCMeQkEZUh0AZjMffR0Afz8Af38BiR4qKiojLz4/PwAuShomTx0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABjRehmAAAAwHRSTlMT66D//////27/BAMF///YAwL//wH////////+/wH//v7//v///v/+/v///v7///////3////////+/////v/////////+/v7//v/////+//7///////9m//////8x/P9v///+//////8D//////////////////z/U2YE0P//WLdxzv//A////v//AZW5z7Sz///S/P//NpiYy1DKbt8Dpf8E6P8C//////9Aah8tqgYEbo//0gX/BAL/Bv8EdPmPxFuQAAAN0ElEQVR42sWah3va1hbASefb+2HLF6FxLSweSNhSY4gBMRKDIYQYYzse9Ygdx2n2aGabtGlem9X1uvd8nW/v/d6/9s65kkAY7CZu+vV85ko69+jen864EkY+vin/webCN97btm1b36Zlmy1fbMbajl0n73p7EVE+8LDxvsbeQzfh6PkXXyoUhpui2MK2eNhQNvs6SbVaVarKpgUGf/GJN+eAqQPokzz/+oeFglIUjEhEdCTSImuPO4raPBvMVbV5tL6AGRqyDRNDVgqFvsfnkGoNqI8//3yhUDQ846ZVFWKoNsUdaJtqh9c9dPa3tWjVpoaptp08ibt2a2vTaexKsxHdhhETQkSjWir0vdrBo/99ATDh4vpO3X/js3s+/9nXJp9/9sn99/aJgCoXXnq8EX4HdO6uwugydJ668coOlO07mTibndtd2bp1686mbN1AWO+GFky2t8sObD45FQFUZfgNr0cf+s6v+q4VIegv3H30KOM8OnB0YHx8fGAA/gYH4Y99BgcfaMjgA+xgvKkZ9+x/gTQHGnSkyxWYCWYGhHseOCWKalX5C8+/2/To/+4bjZDIjfGjr2zfuZ2BdhJ7vEHc7RpyZWDAbkA51OWVoaGuIWfrNGtlqKurkxrnAC/tGB9ZJun5wpa5DxzQf/F3XSuqZMuZgcHtWw8c2IoubWccHBgaxLk9ozuojb1OJK5h162Kawl+7V74m5guDhMn9E/yjw2DP9/vGhjceoDjDux0ORGOte5Utz7bHZHx8Z6FoigWX1rEgvLxN+c+LCyLkTODrwDnAeR0MbuaufPVM3a3q+6+uycnk7QSnfs2gPr4pwuCKB7qGtx+AOK+E/PTm91fOeBaacmDQHaZGIW3+R/yvpv890cj4sNdXTtg7YFKsqscXHjmzJk7yGJ7rBsP7J3udsS1xGB538KoKFaj5/lHfPwiOHS5u2vAWZec2j5UhNvhCzfulJs2K0PdcYEYyp8w8k8MR8Rfdg8ySrZgMs4IRRFPndk4je4g0zqkCyvg0j4spheL4nIPlPz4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",
	btn_skill = "iVBORw0KGgoAAAANSUhEUgAAAKgAAAA6CAMAAAATO+LOAAADAFBMVEXq3CtJG1+hlSInEmfTYe7mlAwiCh5dVhtqamq9YNaQmK0fDCwSABsqKlUrDUU+E1MAAP8A//9KGmZiCp1xe6iATQ2qVaqYXbmUm8G9yeD/AP//f//Ku1Pi3Ub///+RFO2JDei3R/jIV/gQAVBTA6uuOPcAAAD5+vxHCJFxCcwuA3QIATilKPbWY/YEAQQoBkybJPIvDkT+yv6XdLLvi/eiGfdOE5JjB7vHS/j4qQTxk/g6BYj62AZ9MbcZAmT5yQV2KrL4swMOF0zp6PRXE6XR1+bmaPhmFrPsdfi9UfewuM0YI1OCM7f692r+0v6Ol7P2mAI4RG80EUiVbLFKFXNyFcuQNtP7ufz75AttdphkbZAtN2cCAAVZY4iKKM/b4vL46jL791JCS3NHVHnDydn3pfqEFNqcQegjK1kHABF5Jct5hKaXO+UAAFUlCjuGC9u7xNc/AD8iBDpaJKpRW4MwClJUOQpyNZWEja/4+JH7+80sC0w6FIorNVlSJJGkq8P8+q4YBCcVAigqGwQyJgdkGpiJQ6zDOfbmWPn88y48AHojKmVEC3JoKYqPaBOZo7mdpMXM0t0NARkbEgImCjlVAFV/AH93M8ZuVA7QmBcAAD8HED07FVI7O3ZcAcBCJgd6g5uEK7myiBjFhRXKpRnHuSjHzeL47FDy63AbBS0YBTEAAH8mCzYlCjA2F0k8FFY7NwtXInFRSRBpSQ5zbBl/f/+MQNiDVRGYhRWiO9ioS86laxCvfBegeLndgvTYtR0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAM8ngyAAAAwHRSTlP/2P/z///h/wL//yiLBnWnAQG5////A////wEC//8B//////79/wH//v/+/v////7/k//////+/v////7///7///////7///7//////v//////kv/6/v7//////y3//v////////////9M/v//A5X//wT+///Q//r///+u///+//95jv////////8E//37/////27/pgMC////BP/RBP//////////////XKwCVnhc9P/s////Av////////////+TcQLRAAANlElEQVR42s2aiX/TRhbHTa/ddu/7XtkeWcfIURxIZCcKiiM7cRInOKa2czkJ5CIJIQmEkECBAuUs0AKlpfd9n9vtff9r+95IsiXbodCD7u8T5NHMaOar9+a9kZF9gkt72PHKYsP2shoaFhcbKlVd4xJeg/9qt9Vo2W5ftb3UeqKIIHvdbD5X+VFBmNv+/lovKr61d6utOKhcLNX39lrnrNhrV9l6wbrGvrI3Xu5aHtIZy66Pb42Xmnp7L77/9C8FoTboW4C5aa1QyKf4n1YSz6fyY4X4puNFl1F9LnNevVgYi0qUGpaILVeJkHKl4Tr7gWUYlEqpsfh7c8KfK0GfEYqbevM8BR1dO/2Xe13asmWLdfzqqy3fJtbR6r1xn5rXuUr3nl7LEUKl6NjFtyst+ivhnbVCVDfqj35e19nV2DKA2jxgafN30DavXFVOh42vHZhu/PruNQqo81ufnvtojwv0GeHd02MSJdrdnYDJ1NLY0tLSeH212HKK9qf1UWp1xnGXvQM4J43lQldX3Wlq0FThPeHfZdC9wvFe4KSn686etfi6LHWWVIeyjj+GgsEgHp3TLgZQpxHKF34DZrRB9wjFNeDM3XE21jU9MD0N3p5uaexyCIPWKNZwWAx+R93MlXUIGowTmupdZLHPLFpcKwBn8I5Yy+ZEYtvA5sRmxumiCwZ7L54O3lIBajCGpPHjuBMB6M+FpwsQ7sFYcHqbCIIYanEwnau6c6qq5rp/GIRuJlaqbvOgxs4A6XxOeAxBYYFujVL6ucOZAL93dbopg8EAcgJpoGLYmKcCTwKAEOhGGNbeDYVYAIUlaGHFbvbhUWWNTRoKa4Sf/7XwIIB+JOTGdNIbi01vZpzo9orVhJw/++dJVT3lDGHXg2Klg61YYANt2LBB51gMVnV4jNKUBl737RXeiPNGLnamcQANmthmmdNltVjgoqr+9/W+Vx5Q1Xj5/q8/b6z7prg2GCRYF+NSRI8vCg/6/iFsmtfpZ2eC02jRxLbprk6vewOxuKr+51/HXh98+RFV6b3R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",
	btn_shop = "iVBORw0KGgoAAAANSUhEUgAAAKgAAAA6CAMAAAATO+LOAAADAFBMVEVPLBdxSiZXWGCfd3G4hCrFcUP34GX897XZ1tQ/Pz8AfwA8QD5hNABVMhB/AH9/fwBnb4KCDQOqVQCaYTmKf5Sgn7C/0fLbfSTQoDnQp0z4awL5thj5dQP5pw71+PoAAAD4mQpwFwH3xSb4hQjOOwVuCQCUOhZIGgvSRgp0QyUuCAL86GstGA7q6u/66K2MSCaQl7FRCQByJwamVCfWVAiQRBXR2eYrKC8OCA5tNxHiVAWxucnHydGMJwYXExX4vCPa4+xPJgqwORCFGgNnPCLR1dquRg+oSyZJR02mp7PQZhLLdBP5wB20VhL51TdveI2ZorMRFydpaG44Njg1O0eUVBJ6hJCIh5G5xNBGJyb75FayZBM1IhiwZzFxS0eTUynWhhnhSgNMNTD42ksIAAAPAAB1QwpzU1CvtLv56JaGi6dVWmVbY214iK3rmSIaJDE5Q1FaNBONk5rNLQBXVFpvc3imLAqnjI03AAAoCAE2FQUpHCFEPEXTiCQ0FAFrNQBrXWeGU06dYxGHd3q4dhemrMHbkRzTkyXuqiT89JH++8c5FwZAGghSKQFRJBBUQDR/AAC1dTH02nD//wAdBgACCyIwAgAqBAA3HAY0EgY3NwBHFgFKKg1YMhZVVQCOmMCWocCqVVWxaUKpkY+6yuTJub7ljSP///8aBgAwBgIvDAFVAABMFgpHHQ9FJgtIKQ9cOBldbIxhNxpmMzOXPCOlPSG4cUfBXy7BZi7DvsbCzub/AADhPwLoeSLivFHvy0kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB1BKBqAAAAwHRSTlOY5/////3///8EAv8/awIC//8D////////////////Af/+/////v7+//7+//7///7///7+//7////+/////f////z9/v7//v7///////7////////////////////+//v/////MUn///////////////3//////v8Er27///9MBP//////////////1XVK0/8C//8BcP9LjI6rBE+QvQP//wP+/////wGLc80DstRwstH/pwX//f/7////Af////8RrmPiAAAOBUlEQVR42s2ah3/aWLbH2b6v9yYDQgYkfHN5IBkhCZBAELDAdgwGG4gh7i3x2InX6WWyM2mTmZ2+02d3dtqWt+1tf1v/tXeuJEBgk8lnJ9ndXzxCt3/vOecewYCLdujFn5Lrlb9799xxS2NdHR8jZUU5br2Y6nawX6HhnGI1D4x2zEPaz4EUu11RNvrbz+k/+uGrhONJJxrt6ivRa2/8ePFf2u3x8YmexkkpAiJXqypiy2wcNzuQK6laJLJaF8ePktU6/iC1Fxc/884aPQT0LZpe/wmZoMAKjKUg8ycT17tVVbbQ/sJLn/nROk1fOgz6JL327GJ7nFWZIM8JiiLCtsciQ3TYpd3aiPmvWzfY+RNnUgTTTGqh3R77wVrP/x3Qb9E3xgAzF2SEuVv/+fs/rL68/d9E29vW1Sr1tH246pFo++Uv/v6/Pj+nACs7/v7YDfqf+0G/Rf9wsZ1VGUa8nl5dPXnyxInVk8dMnQTB5diADtc8IsHEXzy2mv68yDAC2168Amh9FnW1x8Hpyt1RQFxdPTH6ZxTYCPSHuyLHqL9sv+O06E/pd39RyDHCQnp09OXtZ46tnjjhQJ0aGRk66VTvbmrKvI5YSo+kiaa66lQP19SINQNhJRpdEBh1/BfvOi2qv19ggsLd9Ojq9v37JqgDBiZPH43ZVz01RcgcC/cVpkYeTlOj6fToCNAC6cgSy+TG29zaKxboN+g3iN/Z3XT65fve+9vHiOfNZS2rDM4F86SPbHikIob1+Anp+LOWRZ/8+1cjbeC8lx7d/tL9L22fNDlH/gJkkaq/jFwGY7rob9M62FPYTY+efOaZZ46dPPGXwklIfX41yH5BgaeU6xX68iKkgknPCElIpjlHP6VjPUMqPR74s/TArg7StK/EMBPvv0l/G0DPgUFFj+fEiZPmIbp3SxRFlhVv+f5YLovJvPN0y5+sbi/H0LTHXwjmfiUAKP0dYtAlz6idku4KPI9APC8sjXgevOPhS3keiQipb5IJZiPfgRh9hxjUB6Bmkrmn8PrnLl68+MHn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",
	btn_bag = "iVBORw0KGgoAAAANSUhEUgAAAKgAAAA6CAMAAAATO+LOAAADAFBMVEXaniX421eYYSBbH22qYc7j4dcfBC2fM91yTBPha1RpKpjMYCX46aMfDDSXS7b82xopB0FTIx0xCUd1gZiSLSHbq102AG40Fk14AHh2b6Q9EodqX1eOMqecosDdke8AAP85QFxEGFd7HtGiZUy2jhv///8AAD8rEjkAVVUA/wAA//9JFGNVAKpVVVW/yuP/AP/gX/j7m4KYFfLPV/i1OfcsAG/ESfipJvYAAACjGvZwBM5NCZO7Q/fz9/wOAU1SE4laC6gFATTld/QaAi/YYvZrGK6INLInAlcSAAlkC7D+yP50Ja6zlNL0pg57Mq+viM7vmAtCHFTcdfKOJwz2tw7R1+k7GU94FMo6A4QTF0jkaPjr6vfthfd0FgaJJ87UdgvSZgrriAv7uf2GFtXa4/L+0/5HIVhSF3SJGRBtdZQhBjquSQ6vVwvleQgkKFD5xxMGAA4bI0u0Zg/0l/lFFliZJOuTmrEqBQgqAjNECXVaFadqJIrRWUb61ioWACNkaYyxuMxcZYd7JMaPOAb3pvsAAAKUN9HjaFHse2MrNFhJGAWRDumsR9Glq8TWY1BYI3KDKrWRRgyzRjLJXAs4ADhVJwpNVnZUW4NsDAeEiqinKyTVhQ81FAFFTHAbAmIyOWRuKAWcpbi7w9bFy9oQFj1IC02CC9uTFyGkqLoMABg8Rm5TBgH3xygyCUtVAFWlPAimNyntgmr95jT76HIYAClnG5ZzOQacLSPDPP3BTDvrqCkAAFU5FHR8hqakKxy1chEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADl8yfiAAAAwHRSTlP////o//+a/////v//2P//Zf+s////BOIC////////Af+l////AQRvAwEBVwMD/wH///////7//wD///3////+/P//bv/8//7//f/+//////9v/////2/+/v///////f/////+//9v/P//b///////S/////7////9/v7+//9O/////v//Kf7///////7///r+////BP//////////////////////////b////84D//////+K/v//////A/////9ncQn4AAAOcElEQVR42s2aiWMS177HyR6Ny7Wt3W7b27u99+59y70XOGxDDkzMwCCXPhRSwMhW8EEKCQkKIYkxCyY1W02M2czikmgTjdW61Wpr/7X7O2cGGEjM1b6nvm8CzDlzZs5nftsMzMg0RbpI3oY2Dv3r50eOHPmfvEjjiNBzJK/PPxc+paPEJlkJEt7hs9AltMXdSbqEXvr55aENyvLuUymZrARzqL264nzPblOJJk1beya39n8GEhboYqmsW3uoSjp6zle8t/fMkEbzH9uDEmtWR4DRN+jiOKMlL6NR0pD27qTuX7CGTsNx3KAPjvX8W+0azbfbW7S6Aig5I+N2ozcjt5tO7WaMnG+Yon67DeiZCtMkx8BAxvBZJei/85IsFvR36fLzlR/79xcQGVm574PdBgLLDZtOHdL8sRgU3P7ebhPHINT1WeXR4ydPnjz7Bejw4cNfFOvwVp0QJSwVNw8/Vydym0o7yQxnQZ9U7gNWhpvsuT1UBPovmqHz4z4LgyL7jh4/Dpzw1iDRUfp2tPFooaew2HBcVEOpjhYp19VQ3Ek/GhvFfro3MNPZT/ZFANVq/a1G8zQPelHTfn58EMxpOgq2pId1kk57DPRXBagRpFDklgQpFKU9jVtXvoQkWzcQ2E/2EaOaKoZooIqurxgnbq+E9Yebm08cJqDHKaiEp3Sn205BGopfrEZFbh+NxLSVBsSETO+15y06VFEJnBFYefZEfX1zAfPYi87a+L/B217HjjUc0z9EzKDJrHmfgn6r2UvSyACcXzRTTkrZ+Aomf1lUhZ5DjM9a/W/vA+jFP2/0+AR7fnEC/E44iSm3o1SpXnAOyUBVsbZ0CJ3QnXsVNm08plCC94fPD/0ngP5JExkm8dnYcPbsYRqd1Od0ZOX4vn3jlcUT5nanUhRPtC3BL1bOqCqwoeWz25r3ZX/UVJsmGWRSNJ4k1VPAFEaN91zv5PnM9QrTvvHxAsh2SDtD6vXwr5e2S6SSrNcX06rB+daeMyRGiUEZheK4UDzz1hyvyPBLtbW1Bzr5zs7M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",
	btn_quest = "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",
	btn_settings = "iVBORw0KGgoAAAANSUhEUgAAAKgAAAA6CAMAAAATO+LOAAADAFBMVEUFW9UmmPcHY9oKRa8ypvcNduwXh/X1+fwAAAAIaeQCOawBAQgGGE7V5/gAGG8GNZIADE4BKIa31PkPJE0BBzEDJnM7s/fJ2/Jn2vaw/f5Eufbk7PUIFzUckfdtmLxOxvgsdMsqbMOqyvURRJaQuPIDSMNv5foRVLQjie8LITutt85Y1fiV9/1pm8NXZ4qYwvgNNXUAAANKV3cIFDY2R21td5CMlq4qaLbO+vy6xddzh6kYdNcnNVZamsPDydUiLVaYqMcAARB3gpYAAFUtOWMnWI4AAD0CCycXY7MEFDcsUXQXVJAjKTEjWLAviM5yoc+XobQUQ3AudrZFSlBVdqR4pukABBcOJ1MOJ01JXIbCzOMXGR0FFjgHG0wKJUsAOjoAVVVCTXZmZ2yGiY+G7PmjrMYPM1pibY+DjKilqK8GGkYBHoEZMlkAf38A//8zNTk5RVEhSYw0hLFUlr1Hptp/f/9iye988/uFruyZtde3uLoABxsACCAEFzQALqAUNl4TMmQBPcAaVHcqZJQifeA7wv1ZcZmivuX///8ADiQACywLG0IAKlUMKGYfPHgAVaode7wegNsfoO8zAAAnLmAgTq8oX8w5l8s/o99QU1lLbaBDj8JAquVe4PlgXmJrcnpyf6RkicPN0NsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB3+tehAAAAwHRSTlP+//7+/////wH//v/+//7+//7//v/+//////////////7+//7////+///////////9LP+W/////////////////1D/A//9BJT/r/////7////5/////3GW0f///8vNtAQD//////+S////l/7sAgH///v///8C//////+Ib3L/0JH/////////AUaguAaQ3gP///8F///5////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABkgE1mAAAOWElEQVR42sWah2Pbxr3HjwAncARA8iDIImnKhChqUiS1rBFZsqVI3iPxHokTZzWrSds03ekeb7/2jfbN9i/t93eHRYpO0tp57yuRBHAH4IPfuN+BIMsndI7e9paXb7/55puf3akozQaqPFVh6+xsTUptrOFPbp+tRPvKTUq1AcUnePTm7dvL3+tFOKFYYvmDfL63fH39xiR06pR8I62vh29y40idCvaJ+gf7qn2i/RJbqF940GDzetS8fnD9Ua+XHw36Iox55wDHYG1dNwx6jZIeylCvZM+wxUj0SO444mgDu0U9mTY5+dPKXtKoLObsnT+4MskMu2T9v+vdkqFrpw7u9PKvDoOey++9d2NSt0sl11+/8R8vkL7xwqL8XITk8uJVLF2lN6mTT5VsUl0+r1tyj8Vwr6sv3Fj3bdcqGWy9+/1hi76Sv3Uw2TZAeWVifnx6ekHqxELwSZIf8Wqk09GC1Iln1sL09Hzj3y5aQD118GAQVHIaJct/oTE/P/9f01LjkT75+OAC6affaIyjfXxA0wMr0+PHND9/bJ/PkTo39vgmUG22/iD/tzEo/H4wqZfcG435xvj0E3m2+flGqI8rwgzU/c/GRKMxQQo+sBB+Sk0Maoyk3hPCBjQN94yPMk6ojSvwP1v/Qf4fYovuXZ80XPebYJteUG7+9vT4fHDiKzUzlj8xcLrjDEpp/IdKLB7XWNRK+8SHBut8I2VbpfbB4W/PBaDfyv9o0ngXnGPjCydyOYQZcQaYY+muab703Z2djY2d1++btSvh8RXQV6AQdXp+LOWD9KO9wKKv5h+R3/+9MTZ94nQOOvGEMOHSj3/ykxvpK9y8X80prZrmxdTkxe7FK+mvWEBFHKbJpv/a7f2KQClAtZJ1JeZEjH4CW6avk68rXWH+XmFWc2umOXudAra2/iVOlkouD+t479TgHun0xPxEfaZkGZfPw5hMOl63Lk6kxxck5+knZM6xiVQ3CszXJefpYm4jDtaLicNGJ06pldFoX1YJszbSWc2ymE+ufzF/6zIrual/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",
	btn_exit = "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",
	btn_continue = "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",
	btn_close = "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",
	sk_meteor = "iVBORw0KGgoAAAANSUhEUgAAAEQAAABECAMAAAAPzWOAAAADAFBMVEVvAgEAAACNBAHOGAH2aAZTAgP3dwauCQDPJgTtNwPyVwXwRwTnJwH7xwb51wr4hgX5pwT5lwSOJwyyFQL6uAVrFw81AQJRFxVxJwv65RPNNgr69E3PRwb49W/56imONxErCgKwNgb8+q6yJwPPdTY3EhLHaS/694368TJ2MxHseUrJVQ2xRhGNFwYaBACwWCdLFQH++83wh004AADiHQEUAAGcakOXRRewVxa3ZCuibEXDDgHZhkZpIiWdcUrpdzHql1D3yY/PZBALAAArCQdVAABZHCTWekTrqGr95a9FDQJoHCLahDnvZy7uo1DytXL71os6EwpbJQyrRCPohTP1ynf+55IpCgVIGA2baDzKdQb/AAD58BYmCAo9FQOHOiGicUrOiA7tm2X5pSz9xio7ExRdIid/AACTSyieVQalOybCViXMaE7dmFTqVinysl7vuYj72iz927j670weAgAcAAAyDQBVVVVwMRN6OSR/fwC4YwW8eQq7fDbGjWramhHZnXTfrBHeqIXzZ0LggmDskyr/0nr+/eAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIYNNDAAAAwHRSTlP+Af////7////////////////9///+/Pv+/////////nj+////ef////////79df91//8E/1H/////////////////L6wD+v///3X+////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",
	sk_bliz = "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",
	sk_void = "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",
	sk_heal = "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",
	sk_rage = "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",
	spd_x1 = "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",
	spd_x2 = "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",
	spd_x3 = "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",
	spd_x4 = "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",
	btn_start = "iVBORw0KGgoAAAANSUhEUgAAALAAAAA2CAMAAABQgOOpAAADAFBMVEWhXxnZpBwoGaFiW9RbHqiclt9WIFbw1GNcIidiHtqXLfSYZ+AvE2GjXFvSYvOaY09iDtqgXyneo/MvK9ddUasmAaL4358hAKSbM+/dXAfZpl9tUE6THQ1hErheEtB5ZRi1ih/gJwZ9JSGcNNrNZ/br291wVTlyj/P/AADkm56aMaoxAqxxDnF6bHWlT+JUGlddEc+cMPSuS+mynFP/9/cxGC5SDa5UDayqXJ/naVnYoWjwzpk6VeaWLqYMADZaH03EcF7RbKvQeqPGjlnawy84AOR6Q2b//wAzAmyfN1OkUbCsWqjZa7DjkR4OAH06QrJqVaq/Pz+ZP2+hZWiTZk6YhrXwqCrpnnf//38jAGk5AcNXIjxyQFW+Xba/lKq60//UKv/FPv/KciPQchHifEn/f//AavHNgozfn4LonpPbgPYAAAD81QoSAZL7yAj2+fz8tgX6qQUJAFH5lwPm6/sMAXLR2vna4/tKCdHteQPMKgD0hwP95A8AAP8NADIAAH/RMwBaEQvCHQD8+TPuaAH75y8nApOvRf0rBioZAIpUB+zPY/cVBaotArDpWQH8+UwBAMwSAIb/AP9vFfT81y/7+HBNCxKOJ/huGAz6yikrBW6wt+/HyPM4Bcn7+tCzKAKrqOn7+o3QSQPYVwEsAKawOANjJpL72Ez550sZAYv99RNcJpJIZ/iJKQj7+qwTDMsyBxkjAJxmC/qJlu8ZFtQAALUsNraRNQu2xfdUVcxyJBC5HQFJFSuXpfLKV/jVaQMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAhlH6fAAAAwHRSTlP7/PX8+/z7+vv29vr6DPLzGxr4/Pye9xZS/Pr7/BidBfz8AyKo+/z8AfsNYAIDGmdelGv8AvtfkBH7Wqj8+waSJBH5Kf0epgFN/E/7pXOn/AQECmi7/JeaAh2FsnKDDPwG/zpHWgJuM1C3swD7+/v8+/v8+/z5/Pz8/Pz7+wH8Avz8+/z8/Pz9/Fr7sfv7/PwM1QH8/Pz8+vz8/Pz8+vz8/Pz8/Cf8+fz8ZPv6/Pz8/Pwq+/z8Cfz8/Pz8/Pz8/vvarRfgAAARU0lEQVR42rWah18bx7bHd1e9gOiYarCDe+9O4ji95/b2eq/SVmnVESIq6BFJJCAhIUQTJmAnYAy2KcbmX3vnzEoggXxvkuv8PpJ2NLsz850zZ87MrkRZq+rUtVOnrD9dx6xvDVh/HlHVMo8eO1ZTU/PjiY9aPzoHpfo/sl60WC5arQA9eg7xf17gU0BbX19T8+vzP63Kt6zX7l6dDvXcPW59C3CtrT+3hX9dX1P/+uv1b9fU3Bqtov6X1nXh7y2/uwh4XXfbV1q4B/TfQfpvLv7OcvHCT6U7evTosb8IfL6+/r36N974t/fernmnai2j/aP9hzVQ89HHVHruferuRa0uvdjeJvpp/cd3Lbp0iPr4TzXW/h+svZE+f6zmKOrPA58Cf/jXP/RN/+Hf3645c+Y46sKRfR2ve/JSe1zUC+mREG1ZDEVu9932CjaBej+U8tuzF3+UWa9dI+N46vx5dM36+kojHwKG2fb6G9M8P93yP59/VVs7ZDRmUEZFGaPptSMffL2nJ18/AbUOvHXtxocf3tS2RUIPQiH/A/r27d7eAifYOJHjCuabH3544x/ferJXhHySdFmy+NFaDC+j/4G84JoHiA8Cn4LL/vuNPgQ+fbq2ttZovHNHXSb3Wmao9quvXnvtta8q1N0xt0TJeiHkR3G9vb2dNCeIosDZtyVLeqmju7LAgW/71UHyP68cr2sdeO9WzdvgmghcTnwA+FzXmXduffp5ex+va2/XgZaWIpFQ6IGiUFpHaxPujOkFdOXFUJky2ggYllr1RQiwX+jtbbMJKC68Sj2wPeC0maGXymgsJkjFDaj/vXLkzK3/+qKl5Yv3APllwP2/On7mVt2V2obTLS2LK9PTcyMjoZJGRtKglRUbrVVs/W25tHQIzTk/z0VsNhvHcb5dATIgSwwuiHaf3daj/fa77777Fj8U7aVIBfC5N4p3CHXta5//Ucfzui8Q+FhV4HPnztw6fuSrhhef3daBF/P8ylx6pMgMxyVg8adXIqLI2SoFgJzdhwrPB4PeGaJnz8ghGPSgfCL3Q2TjJiba29tv37ljNDW09CFEyxuv19ecrwbcf67rQt2Rhlrjt+0tcCHYN2I7rMhKCuy2J5qmJyY4aGZxcTGV8tsEjiOW3RM9kSKamFCuK4kk0emw3EQKr4IqFtEBR6bTEdqi/ux0C5n8f3yvpjpwF/Bebnhh0LavwHXpiI2zRUA27iBxhEstLulaWuZWVlbm5mAUcADI0WI2d1wNEZ8nrvyg5E5EoUMaSUMxmChFn4MKERGNFXpAW+6cBpdofx1WsN+MVgHuP468Q2ptO5RAXMBqt1jadUuQVEa+hAzCyUjkL2YinoU1aVTRDs72Evn3VcqJWMy5aI7yK6cjIejBSJqfnp5eCfl7LLdb+t79h3du/ebMAWCI1BD4zly4XEt4p6dT4E7CUrse5pdWa9FFbAc8rap6TsgmnncZ4mb6ZcS2g2Wxj319GvaEv9SBET9MFLD33HT6Af0Jhtbj7wAvEI5eq7TwE7BvgyF6dW5uOoXemWrXqmcdjoam3CHkqiwdUbXaNKli1GqZ8r/UyJUW5zrkqGGT52dZyl85EIA+l/bTlndNtZfrfnVg4ai7cOXIlStXLtc2ZBIdaX96kcTPCS3jxFnK5w8j71Vr495/n7NhY7ScyPMadRPPG8yUjWRxHK2oiO/fJ1KOdC6haTDFt5y8SabQ+pX9TC9BMDQM1V6GLcGVI0c+/bSOAH9k/a2u5d0XKKM7qvPb0krA75G3+KLAynpAriCmezq02lwuF43mzB09NptgJrbinVusftdPd2jN5CRRroO4g0VrxsycWUvRfoCjZYODd/B5prGxUa3nyn1baWQkxZ1Qj8EKhevU6Rbdb4GY6rd+YPGPpHXvwnJjSHSEuAgxsGCj5C3Fwg54a9Q5PbUY2Q+XHWyCMahMGs3srMakZrUct2GOxp9uqZh4LmsHc5vIuYaGPMjEgv1sWlZlIlIZEvIJ6PMJVqXZgrc6Cp3I0hSoh4ZxIOCkmSVOMCeMQ7CDOa1Lj9gsl6z91ID1BgWdC40Asjuns3FwEbHwCVn1T4QXBcjfSXpLCdnWwZoc/L40rNbmG5RNTmcfn5d3OAqnX9lpWU98Zq+I08Saab9ejjIaFBMbz27kErDIRaMdMHDaDoomxJEJjooaak2nIWTCet/Z/Cf04WaLQIJVSNehjZBeFYGbNou4RWRG0l5N+QmwWdaUjM/jOZVMcTtRBahJoqGzPCmjFNVIenAAKeHEa0k+35Aw0z69UguU2PDp2QZMquQoDIFKnaOJQ0cEwaxuHxnBLYpN1Da/Q4C1dk6JOHbaz6XQiArwL8uBXUVkOoIeoQUiYqrZWcTiJ2U9LTUpfcjL+hPF00WpFGB2li/aGJhnWb2ww/YRfighmBXgJokh/WH1JWDKpwRDP+fTNh9H4G6tD03MCfYgdCuS4nRIDMBPAdjlcO0JrPN7VrbgtXoZQwjYjmW3SPOynpI0hMcBjZollTM/uYlnJre2thqlbc7WI8l4gWNLNUsomyQKulgqQZnZPAI/DUDFUJ+0A5tpoOFE+4xH2byInlzzGQS+mfPY0cCiZwFOLNlSuG4I4IdPoQFXuZwO3tVEoiwlQf3Q6rpsJpgqeSdmdqDFibklqfExwzbhFRo2HmcDGxwtRVWTSMrI7Do5IUkyXu0kaa3EIijPBBjHPjBiigtJu8ChgXflm9cwStxgKTvYWBCTOJcj/jl+zrYH7CyiFg9O3slIsJC1STK2zrvyxCm3WGkwgOaaZHhiPEkGoR/zz6WAFBjfhS4aig6mkZ4S08sw+lgWPZuRJLQsJBTgdWlQwEEXbKJABWGrB/b1UewN6wAA1zHmNk/SBx4BtovM4cZyGrwCgJ87HM4KuRybm7+EGA8OKc8Wpw82OslIMfAIF39SmkRsKQCSCPCsFMsuz9sBWF2cgpsEFIFN6PHg2S7wcvRdmCkITEy+DRaGfR/YsQ18QvQkPZSU6LKeA+AuCIud4bakx9sGTrOkQ94UWFhinjtcFbgu57rqJIPAIjqkCxrYnMxjA2AiMx5VZszm1YHswiAAu1wIHPbZIaxLzNYkTgmVClwXJsSsJOcJKlzmyMsE1OE0B9RFYPBR2P7b0ImT4UIyqZcThjqIw9au7oa+z8zaQtD7DEOJ37bELxEfPgDscuVPfv/99wwrAbAQk9d5NDgTjwOGE1pACheGE0K549MDidPpeC7H7DCFobooq4EiTlZuwq7zhNvhyGsmsUQTgMIcAXA4YjeWRbLtTi2CE3uDvQvapt+3nL55ASZdnQW2qmnd1bZCJ4l9nG0lhXENgNddrnLrAu5TlpVXfQB8HSwMuXlwxDy2hL7gdBGHBigXI7UBMDiUC4Ex6Nh3ArIGM/J90EE4MNIslMAiOJtnwYehHMwQE3ZTFdhQgHUtQPIsSV/V4bYbljrK2m0RcVWh6SQCp8AZcG0WEfhkCXgfl5VWKbjbEXaI/ZxOjQb93OV4yuBhc31dpUEcWCoA2LUPLAi7AOxS6gIiZ6NsdiBhySAMO4mXOzU4qq6mwALygvGmOW73WZimcZR82r9FYK0HahQ9vcFOXDeWyDonKsBKheW4gWzBB90Td4j9lOZhSFUQwyChioPymMMESJdcjskiMEcH5Nm9oLPeGCemdKkeNz7eIoiyUiH5yDMxChAmFuHeZ2XRvhBM+kSB8yVzNwH4EkuFIUQUqJlOjLDp4i3ZPnA57uBC2I63bcK2MuBEeWheniUDKssSq4GZ+FwF0cwwOfv8uapkYTrGajYnQc81qsaHcQlLOKAEKzN5KJs3x9cdpfFUyePzMMiLLeRWuJ0KziTtoiesh7gGPszkCm3Jhfa5nvEF2N2lF4vAPQC8ybsO4GJPsX0AduUBbF31vdI8bBFVKjawGpAg9fDhQzkgTT2G42My6QhwtPEx0cOHcagsigWgRCDArjuhGwz7WDWJJnDOvsma9R4BXSLC8ymurXOmnYI40SkzXQDcdZPNfdJ5dS7yoEcvALGuaGJY+0+enNxc//5NVQk36bPbwcDY/AZykcYfxuOyFJDRGRg5sJCVonGYmRB9Y2A8kJRVgO0xOcoSwUIY0MNZWAMfyngd1ATVSOzDx9iHxsfx3OqCXfHhFpx0Wd1cZGPmEzl69hyudF3MWvTqCN5g9YBPCNySUAJ+CnHszTcV3PGFpMeOUu7xN4Arjo1j64HVbAxXCvBwz+4qLhqB1eVklqRWB+eVEuJGoKTY4HJhZrVYIjkIAQ/rCUgyG39IzB/bDpMgAebTib7t99OwRz6RcDdjHO63tnYPUyHwXsGzO26HlUVQiMEiLLOHO5P0+Oz2ErEo7MYCktL66uD2QiG5sLyczQ4uz4v2wvL28kJh3mMPFxYWKGoeJgghFn2FjWXQxgIMb9jnKcwsZwfHs/N2qtiL7evYA1Agthwmo8Itgd1Eih4ht0/ase5T5I6j1eC+7oM1MBxezbaRAJEixFRAJiNYiYvEcIm9sJ3dJo3PJ8Nw0ufxhMNhD5yz43Menw9SPp+SQGCs0OcpCjOhRDicBHLSkQ3s2fxG9vrq6urgRsGj8OpobC674cOQRklj3VYFuDsTv+7BSSjrgwWo2y6mOKx/GQYJRmqQ4JYB20nrYQTE1pWM/TNi8YCpiodAor1S+GyLHJU+2O2ecHJ+fh76LxLzziGvmJwJUD7BRwXchuZRctf8z80GQ/w67P9ZtzTjBWK4jE5NQGgObg8OZhfAChW46BScMvUqpNw9lY7lqeLXSonKUiYc7hLBXZxrQRAx7M2yMgW8ibGps9Z+AMZZNzaWuK6XMwZ2J+gN2tG8wgSszz4cMzRhBW9xbPcG+LB8xCnI20OeEf6ZAr7yYROLPbelltIRWM3sgsfrjSXGZL2UGBvGOUeeS4yenRpbm2LdGUNCWu71ej1YhMwU8YBpUYIv6PV++eWX+P4r9ewZVBNMglmIwkXhs04BdmEwjD5vb1Z2Z9xsYm2NuQe8CAw7YiQeHh4ec7NAHPQW7JGViHDI5wiuOO/1eoMlQdK7n8Zv5V/3cvFYfmExXyngLYQ94Qp5cD8aGolw4WDvjBlsC1pL3EdeYmEgbnYj8ZhxihAH2zx0imz4DziZAC6FwhBWRePwGi+lx5X0XkZ1ZTuROlnmImQqilwk3UIng23BWNSYAdy1RHPd/sNAcOPmKQN0wzAENh5caGsD14WQTOavZxfe4d1d6PnuPDHMzLgSL1+JAqsEuTC/p6JXQNhLtgW1iUwt2NKdaO4qf9yKxAzLutfGhuD2I4aRAUKhp43wlTyuNITZmBR1/5UyGIoJdVSWCPIz7zOimaKrtIGfJDu1Kk2D0QCLQfO9yufD/dbRe2ebmzNjY8aMG+rY0VM0LFXBfWcraqZzVZLVGYN7amrqRyFOHSpAcsbGsLnxzspWoNm2ZEGvj5p43mQ0NDefrTv4QJv8/lh3KTM2PJaBaAEblECsmmAtSUAQZF+ZMEABcmy8UvpYDAwz1Mc3vDDWVf9hcWBgwPrkkjGzhshGo0GdiFaIZfGVmBoenmJfpeJQo3vfAsp2gI1G1Qajcchkqq2tQ7b+6j97Wb8GYogi4GPGjGEMhFOxXO6pBNmjvTKxcTaecO/VP1aUMQMga2uZfzFdGqj4Pf7gL6EffNANFw5PTSVwgxuvbhTz/f9DKZ/kWJbc0/379/dTyhclZz8b3r84aPB4PEE0NTW8ljFermv9S7/mf322u5tYMvES3m9+8egV/v/hXvM3VdwEeN3Da4buS60/5B8pX7eePdvMMN9UVfP9VuJUr0iwMXh0v/lwMwzDdN+41/pD/uBB/rAwWtd6r6RH+AFfWx/de9SKtNb+V2hhrKuu9VGZ7j0iTba2Wqs1Vc3CZX+yqKZX/fejlzc2UOXU/wNqJYWDAOslAgAAAABJRU5ErkJggg==",
	btn_exit_lobby = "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",
	icon_goldbag = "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",
	icon_star3d = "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",
	icon_coin3d = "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",
	btn_upgrade = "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",
	icon_upg_pedestal = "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",
	btn_replay = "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",
	btn_qmark = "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",
	tile_lock = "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",
	diff_norm_lock = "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",
	diff_hard_lock = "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",
	btn_menu3 = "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",
	icon_spike = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAADAFBMVEWwYOTcmdhjoiCg3BTZpFwZWRymmlaeXJaji83WXdplW12ULqqqlKhZJlJjZKGcXCtpZCqZNl2bZmHemJwiJx6eMOmnHvsklgxuDPZ4I9+UIvjUzuFjiWVn0AmHDfijmjIyV1hWJChmAfJxBvc4OGpkGpnCKfzJZKfehzzK4RtqD7Q4xgX///8fAL82C4N/f//hczD/xFw/AP9+g4F8gNHEenAAAACQF/BSA8oFAi+tKfdQR2z3pfpFA7h+AP50COkUB01ONnKtNfzPSftoB9cyJTNtZor4x/z79/tZVHTzt/rUZvvxhvz/f/+WJfc6Aa8xKEz41/q2VSjsd/wpGiotFhOrSi3NVfpsB++cRsusqMbylvqlQvXy5/a4ts7Kx9c3FW9dAO1kWnnmZ/gxCnOFCvSPiKgNBRSyRvfZ1+RTJRdrNpikNvvJOPsAAP93Ee90MxmoGvn8t1cAANA4NVBGO1QZFS9RRlRnXIQkB1dMJ3JtLBbPifSURSdVAP1sZXKFeZfIZCwuFlZwRZN5c5CalbGNOizwqFFLNDFwFbKLhJXTePiLKLpRSomPF9PEXCflWP0XEU1LDJB3FNCPRbSLeqmiPfWzRfqlnLOrpLPXdjXWl/UnCwtMJCpOJpJuKqJqSSuJNM+oQ0r/AP/tmkcEJxRKHA9WO4mIORqOVq6qVf+wZ8vFus0QFBYGdRA6JWhJF3RNFY9lLJVvNSVzO6tvQ6uLJ9iSaDeT4Q7/x2g3MjVpDrh7EuuYOEmWZrCqV8sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABcR9dvAAAAwHRSTlP0/Pv6/Pv7+/z8/Pz8/Pz8+/z8+/zpD/sk6Jr8+/pS/Pz8S6P8/Pz8/PsD+gEE/AL8/QT8/fwA/Pv8/Pv9+wT8+/r+/Pz8/P38+/39/AL8+/z8/Pz8/Pz9b/n8/bv8/Pz8cvz8/Pz8/Pz8/Pnb/ANv/Pv8Bfz8/Pz7/Pz8/PwG/Pz8/Pr7/Pz8/Pz8/Pz8+/z8+/z8/Py62/z8/P38/Pz6/Pz8Afz8/Pv8/AP6/Pz7/Pz8+fz8+/z8+vz8/Pj8+/qZ33avAAALaElEQVR42pWXh18a2RbHB2n23mJiettsf4VxZlDQYYYBZsmMgGRhARelumTBpYkYe48lUbO2bEzTJKb3nn/tnUHNmv28t2/3h+Awc8/3/u65B4aDKHbUUFl557u/pjuVp67vhCHb/69/rfh7unP9E8AdhaJ6f82lH/6gS5cu7TreesJrTc3+cwrFud8B179QVF5ClFqe57VavV7554IB9kl/TYOicgdw/YtTNYiWF70fJBoFpVKNf6qNwU27cvKn/RkCAK7faahZ4UUpDOtqf/jwYetHtbe2t28d/EFqDOtg7f79wioQYf01Sn4eU+cZTGwbGcJxo7GpqcloNOJNeEZNwqlP9QgbMNj9lUBAIH7/JMQfM2kZRk+q6k6D6kCn6+tUgjzw1NTX1wtnMtdUdfUaFFWrDWzFuYaziOKLf/zKIxDPQLxRCDwNgzUqDRx6VB40IxW8gbi6+vrT9arMHG9R9QBr2K+oRsBAWjvQPutgmEmYCMYJAJi1rk4jxEZwPAOAExoNIDQeleDj9Ns5bJ6tUHyNVCpq9Ag2zTJavxAqTCDMjXpUAiCChwauHo+oNBo4j2ZcoYIPEPqVmvU3KJDvFD9oN9THWVa4ANJ4PHNIWr/igSCYPTTvS5E4qlKhKk1EU4ekcZUwCgCqOQwxHIYknkW0AxePh1SCcyFXnjS/gvj1RgjCQ8fbuN74BxKFXGjwiOatclKf3lOXIdSh6vfsmS3AhTcRIb5eMyckq0mLqjwiP6wcD+VsxvloYxsuZCOEqvwrKpRH6jIEAMi3AfoL42jGfh2KQuo8k3rUs2JAjShOsrFehsZEISMOb1BP2uBRIkKO6k8LO5nMAH5BlBfeeE5ndloTQiF1EX3ak05HIKZtBdvr8HJJExQTSaKoHk+vQD6BgOLgYND0cwZgv6ABgACuQ3OMGhTHedKqj0BN2pNRJrCQjNvJJrKNRK2QApUGNkODhzT1AGj7ObME+4U5VJgeNloTmsVh6Vbeqg2FSFIfX2ICdHa8zx5qM5GRtFaLC+lEQ+BUcGDIAH4VAEL2VJq3GnR2NoRaQytabZu1ze6lGAAsTHH6NtZEhniGjOBGFU7m4HWfAt6QFTC9B32LoqTJZCVNpJ6xm1gtN8Ewe2kawWx6O2s1Mabjfj9Ots2SGqipyDbgl1/ZC+M4j8DHBjXiZOq2nTWxpjaH1q4XxQMOACSzjyZ4pd2k1ZOmFAfXZlFYrBHfDfBkM2moFjCHxZV2u1LJKnm9g9AxAYeLTtKFmIuHryLWnh03i1hTEwxNr+wCqMfRCr1d34Q3sbk6HcEr9Vot72ACmNMBgGRSl831Mg4Hr9dS+XRMb8Bxg5JHIl0d1h1AHq4S2VktSdrjLpfvrsPhcC3SOnPUsRcAuqSusNAXTbgn7k6YmUVMZCJZLStC8Y8Ak/o87J1eCybkUWYvEV3SUebytReWCYfLFXDqdLrC7HhR0doY5VtibFG31q7l9X7VpwAcj0CSePMwY1u6V14s6+zsPEm5XNsA4l9HwzdGO4soxuFdiN/leTt8OnYAX2YARpIkWX7R7GCGnb1rnSeLim6t6gJOp9NlI3RE4VShr/tWj2WRcQzlc75YvtKEo03bgLM/CQAUZ7VaFzXEOIa9dy3dgixDtrtOm3OR0BVOcYVc8Nb6mCMAZdUXfGHh8pVkaGcJAMgLNdlFfVGzzxXgvfTdXsutcHj9tXfIBoBhAMSpqanVW6v5AVeAdi+aT46WWmL22Y+ANvX5NmVvfEy2lutwBbzJvvxVwYC7jx6y2ZxeguYs5mih2fJ6r9Ploon8xHr/DclYjO3qILeWYFCfVxIWSafEshRwuvqSursJSzhopmnaDYQ+griX/9o8ddQ3sdfmdLoJus/SMnOyh7N/zAEA7MSTG/3dr3nIGu0m+hZ9QUsMAEndhG2h0JzL0L6jRy1Dw06bjSCIBerWTLOFZtW7AKZ88/LMOkxhs9E6IpY/ZrG4k2437OCwl7jncngpsyVB0322RYKI0USwuQXLhhyQmW8kAOTNKqnmZt+Sy5ZtcxNEtG/CR7ndSYjXuWkwEPDSvq0leRuJGMethi9zSnIbIDiYn9UTq8FEaa7X5gWPRGO+xUJRCUKoIcLicgSGsilzQpekaV2Mo17IXoz5OOVuB/OsKJ4refVKUpygwWPUPNYTDncLkCghGAjQhfRqkKJiOh21NvotlKnknpztevw7QLlgkbySdH47eshMUVSwO9zTMxIMFvWEg+UWVwA2T5dNdY90By+bLS8O3OjsHD0ZJPQDvwM+iMrNy8tQ7Gu9E25qHcJ7uteL+vubm5uDubC1riQBFkZ6whaq151IFB9oLnoSz+Yef6yDzSEA9H8T7nXZhoe9vbHL4WB4+RshvtkyDFvrhFSAhfWxoYWhPu+wbr2o5cm9g7sc3D4ojffP9AfdQ4tO23C2LWYJ9jQ394O6E7ZhKGgd0TjFla8lhpaWvF5dlLrVc/mmFNt2UGFQPz14H4PZLsM4t/fuBFU0KiktfhIOh4OWsUQslqA5amytaLRz9MVY/gTHRSEfAPBdyQB+AUBqX5XvWkvLZYKY6G2kqRevYEc6O28cKB8enujr88aCMskopH70xo1wzJ1YaqSCI4du3r+3DYAl5GZl+S639ADAZYslqZbl5Rujo52vinqhtqE4vWNCsGQZkgIAwhulgk9Wb1bdvPIxB73il1k+s/Q1EYUydJt7+mdmZvr7l8N9S95hr9fbRzUvz8ASW1pawpSbA1l897Je7gJcyRd/Ji6vqjpIcFRUZ+4R0j/TPBN0J4mMhE+PEN6TAVBRzldeKxbfvGLdKeXxilLJZ+Lal9Ko9GAjIQBaWoQaAIDT2QiAESEcNPLETHCc9L4UJsz6BJAnl5eKxfezag82NppHtka3HMqdalxcaGycMj/JRAsyE9G4tLbqZa04q/yxdSeJ4xWp22ll/gHxZ1VxcPDu2khJybVrLYcGp7gHjRyUwKFr10revYO/Q+YCzCcV11Zl1WbFO7YdTKrnph+k3k+me1+KpRZsADMXvCs9AYSCwY2NB9yDjY3WgmslJfKSkoJyDMOorCxx7f2q+wn1DsCkfjPOPUg9mx/MEotlpQUFBVhX16Yor2Tg2bOn8Nh4liooyRM97VJ3FchP/Fvy8uXnn0ul0g51h2FrF1h1/fTAwINUKlUgOyApE4lEJ+avvNHvfdr+6LcttbfPaycv5snhUhlk+/Oq+1Lp2Hn1swzgbAU70B4ZfzgwkCqRl5bKgKDX8lqlnWGyxx89uijoygrDp+GOqyyTQc1lZUmlxWu5z7HbwhKuK2pMHVgkkpeXd0Iul4vkEklZmUiph7szwzigARG0dagUlcnk2e/p3OIDxcXFt49hBj/80GxQHLEi2MXI9Pm8vIe3kXR2qUQmKyvLyWHtcJfn4Ubt4HnoUUymsjKZzJ0WIQsEBfG9V9WtJiP83D+nqDaafsPmItPT460POgY3UqUHxIDIAbXt0ol8mViW6Lh9+/0gR0lz3d9/5ftgPaI4hygEC5NqbDqCTl/M9CcFpbBKmVwgIE1+0grKyZHLxFlZ+wpaW1OpAe51YrDika/DZDysqEQUp85Wo5OIGnuDRtC58UfHzufJe/ft2zeEZPoVaFua/Ajy/p9wKleed/7Yo4cPHz+9amz3/cb6j8DsiNC+nUEnDa0+9cVMg4A+f74HdPU5uiOj8fnzq4KEU9PT03Pj7Rj2lLXuqW64nunavgSC1fR9K/aXdaHD2ubf0wAGtvrGc4rDe4xWg2Fz88MH5HtBW6//VR82Nw0Ggx89UinEb3eusBVn9qBNfr+/6f8KBvmNb49UKzLxO62v0MZWH/7xxzO79OP/1OFqofM9+0nzffbU3+u9zzX8oXsX+v+/rnMfu3/FfwAqXR5vVtWaWAAAAABJRU5ErkJggg==",
	icon_mine = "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",
	pm_quit = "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",
	pm_resume = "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",
	logo_banner = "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",
	pill_hp = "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",
	pill_coin = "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",
	pill_wave = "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",
}

local function b64DecodeLua(data)
	-- Uu tien ham giai ma Base64 goc cua Executor (nhanh tuc thi)
	if crypt and type(crypt.base64decode) == "function" then
		local ok, res = pcall(crypt.base64decode, data)
		if ok and type(res) == "string" and #res > 100 then return res end
	end
	if type(base64_decode) == "function" then
		local ok, res = pcall(base64_decode, data)
		if ok and type(res) == "string" and #res > 100 then return res end
	end
	-- Fallback giai ma Luau thuan bang bit32
	local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local lookup = {}
	for i = 1, #b do lookup[string.byte(b, i)] = i - 1 end
	local out = {}
	local len = #data
	local idx = 1
	while idx <= len do
		local c1 = lookup[string.byte(data, idx)] or 0
		local c2 = lookup[string.byte(data, idx + 1)] or 0
		local b3 = string.byte(data, idx + 2)
		local b4 = string.byte(data, idx + 3)
		local c3 = b3 and lookup[b3] or 0
		local c4 = b4 and lookup[b4] or 0
		local n = bit32.lshift(c1, 18) + bit32.lshift(c2, 12) + bit32.lshift(c3, 6) + c4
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

local mapAssetCache = {}
getMapImageAsset = function(mapId)
	if mapAssetCache[mapId] ~= nil then return mapAssetCache[mapId] end
	local getAsset = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
	if not getAsset or type(writefile) ~= "function" then
		mapAssetCache[mapId] = false
		return false
	end
	local b64 = MAP_IMG_B64[mapId]
	if not b64 then
		mapAssetCache[mapId] = false
		return false
	end
	local isSpd = (mapId == "spd_x1" or mapId == "spd_x2" or mapId == "spd_x3" or mapId == "spd_x4")
	local suf = (mapId == "icon_coin3d") and "_v1214.png" or (isSpd and "_v121.png" or "_v72.png")
	local fname = "ThuThanh2D_Map_" .. tostring(mapId) .. suf
	local ok, url = pcall(function()
		local exists = (type(isfile) == "function") and isfile(fname)
		if not exists then
			writefile(fname, b64DecodeLua(b64))
		end
		return getAsset(fname)
	end)
	if ok and type(url) == "string" and #url > 0 then
		mapAssetCache[mapId] = url
		return url
	end
	mapAssetCache[mapId] = false
	return false
end

-- Ve boi canh phong canh 3D chi tiet cho 5 ban do ngoai Sanh (theo anh mau)
function GFX.buildMapScene(prev, mapId, z)
	local sky = Instance.new("Frame")
	sky.Size = UDim2.fromScale(1, 1)
	sky.BorderSizePixel = 0
	sky.ZIndex = z
	sky.Parent = prev

	if mapId == "meadow" then
		-- Thao Nguyen Xanh: troi xanh may trang, nui xa, lau dai trang mai xanh co do, doi co, duong dat & hang rao go
		sky.BackgroundColor3 = Color3.fromRGB(54, 174, 232)
		addGradient(sky, Color3.fromRGB(36, 146, 224), Color3.fromRGB(168, 226, 244), 90)
		for _, cl in ipairs({{14, 8, 26, 10}, {46, 12, 22, 8}}) do
			local c = Instance.new("Frame")
			c.Size = UDim2.fromOffset(cl[3], cl[4])
			c.Position = UDim2.fromOffset(cl[1], cl[2])
			c.BackgroundColor3 = Color3.fromRGB(236, 244, 248)
			c.BackgroundTransparency = 0.15
			c.BorderSizePixel = 0
			c.ZIndex = z + 1
			c.Parent = prev
			addCorner(c, 99)
		end
		local mt = Instance.new("Frame")
		mt.Size = UDim2.fromOffset(44, 44)
		mt.Position = UDim2.fromOffset(22, 32)
		mt.Rotation = 45
		mt.BackgroundColor3 = Color3.fromRGB(72, 162, 206)
		mt.BorderSizePixel = 0
		mt.ZIndex = z + 1
		mt.Parent = prev
		addCorner(mt, 6)
		local hill1 = Instance.new("Frame")
		hill1.Size = UDim2.fromOffset(152, 76)
		hill1.Position = UDim2.fromOffset(-16, 48)
		hill1.BackgroundColor3 = Color3.fromRGB(58, 172, 68)
		hill1.BorderSizePixel = 0
		hill1.ZIndex = z + 2
		hill1.Parent = prev
		addCorner(hill1, 99)
		addGradient(hill1, Color3.fromRGB(118, 212, 76), Color3.fromRGB(32, 128, 52), 90)
		-- Duong dat vang uon luon
		local rd1 = Instance.new("Frame")
		rd1.Size = UDim2.fromOffset(22, 32)
		rd1.Position = UDim2.fromOffset(58, 48)
		rd1.Rotation = 18
		rd1.BackgroundColor3 = Color3.fromRGB(232, 198, 112)
		rd1.BorderSizePixel = 0
		rd1.ZIndex = z + 3
		rd1.Parent = prev
		addCorner(rd1, 10)
		local rd2 = Instance.new("Frame")
		rd2.Size = UDim2.fromOffset(30, 52)
		rd2.Position = UDim2.fromOffset(44, 72)
		rd2.BackgroundColor3 = Color3.fromRGB(228, 192, 104)
		rd2.BorderSizePixel = 0
		rd2.ZIndex = z + 3
		rd2.Parent = prev
		addCorner(rd2, 12)
		-- Lau dai trang mai xanh + cong go + co do
		local cas = Instance.new("Frame")
		cas.Size = UDim2.fromOffset(42, 26)
		cas.Position = UDim2.fromOffset(66, 26)
		cas.BackgroundColor3 = Color3.fromRGB(224, 228, 236)
		cas.BorderSizePixel = 0
		cas.ZIndex = z + 2
		cas.Parent = prev
		addCorner(cas, 4)
		local cDoor = Instance.new("Frame")
		cDoor.Size = UDim2.fromOffset(8, 12)
		cDoor.Position = UDim2.new(0.5, -4, 1, -12)
		cDoor.BackgroundColor3 = Color3.fromRGB(132, 78, 38)
		cDoor.BorderSizePixel = 0
		cDoor.ZIndex = z + 3
		cDoor.Parent = cas
		addCorner(cDoor, 4)
		for _, tx in ipairs({66, 82, 98}) do
			local rf = Instance.new("Frame")
			rf.Size = UDim2.fromOffset(10, 10)
			rf.Position = UDim2.fromOffset(tx, 18)
			rf.Rotation = 45
			rf.BackgroundColor3 = Color3.fromRGB(44, 124, 218)
			rf.BorderSizePixel = 0
			rf.ZIndex = z + 3
			rf.Parent = prev
		end
		-- Cay xanh to ben trai
		local trk = Instance.new("Frame")
		trk.Size = UDim2.fromOffset(12, 28)
		trk.Position = UDim2.fromOffset(6, 52)
		trk.BackgroundColor3 = Color3.fromRGB(132, 78, 38)
		trk.BorderSizePixel = 0
		trk.ZIndex = z + 3
		trk.Parent = prev
		local tr = Instance.new("Frame")
		tr.Size = UDim2.fromOffset(42, 42)
		tr.Position = UDim2.fromOffset(-10, 18)
		tr.BackgroundColor3 = Color3.fromRGB(82, 202, 54)
		tr.BorderSizePixel = 0
		tr.ZIndex = z + 4
		tr.Parent = prev
		addCorner(tr, 99)
		-- Hang rao go 2 ben
		for _, fx in ipairs({4, 86}) do
			local fn = Instance.new("Frame")
			fn.Size = UDim2.fromOffset(28, 12)
			fn.Position = UDim2.fromOffset(fx, 86)
			fn.BackgroundColor3 = Color3.fromRGB(168, 104, 48)
			fn.BorderSizePixel = 0
			fn.ZIndex = z + 4
			fn.Parent = prev
			addCorner(fn, 3)
		end
	elseif mapId == "desert" then
		-- Sa Mac Lua: hoang hon vang cam, mat troi, nui da do, xuong rong co tay, hang rao go
		sky.BackgroundColor3 = Color3.fromRGB(234, 158, 62)
		addGradient(sky, Color3.fromRGB(224, 118, 46), Color3.fromRGB(242, 212, 124), 90)
		local sun = Instance.new("Frame")
		sun.Size = UDim2.fromOffset(24, 24)
		sun.Position = UDim2.fromOffset(32, 10)
		sun.BackgroundColor3 = Color3.fromRGB(246, 232, 138)
		sun.BorderSizePixel = 0
		sun.ZIndex = z + 1
		sun.Parent = prev
		addCorner(sun, 99)
		for _, ms in ipairs({{-6, 30, 44, 38}, {72, 24, 52, 44}}) do
			local m = Instance.new("Frame")
			m.Size = UDim2.fromOffset(ms[3], ms[4])
			m.Position = UDim2.fromOffset(ms[1], ms[2])
			m.BackgroundColor3 = Color3.fromRGB(186, 86, 42)
			m.BorderSizePixel = 0
			m.ZIndex = z + 1
			m.Parent = prev
			addCorner(m, 8)
		end
		local sand = Instance.new("Frame")
		sand.Size = UDim2.fromOffset(146, 72)
		sand.Position = UDim2.fromOffset(-14, 54)
		sand.BackgroundColor3 = Color3.fromRGB(232, 178, 72)
		sand.BorderSizePixel = 0
		sand.ZIndex = z + 2
		sand.Parent = prev
		addCorner(sand, 28)
		addGradient(sand, Color3.fromRGB(240, 198, 88), Color3.fromRGB(198, 128, 46), 90)
		-- Xuong rong 2 ben co canh
		for _, cx in ipairs({10, 96}) do
			local cac = Instance.new("Frame")
			cac.Size = UDim2.fromOffset(10, 28)
			cac.Position = UDim2.fromOffset(cx, 50)
			cac.BackgroundColor3 = Color3.fromRGB(62, 174, 54)
			cac.BorderSizePixel = 0
			cac.ZIndex = z + 3
			cac.Parent = prev
			addCorner(cac, 5)
			local arm = Instance.new("Frame")
			arm.Size = UDim2.fromOffset(18, 6)
			arm.Position = UDim2.fromOffset(cx - 4, 60)
			arm.BackgroundColor3 = Color3.fromRGB(58, 166, 52)
			arm.BorderSizePixel = 0
			arm.ZIndex = z + 3
			arm.Parent = prev
			addCorner(arm, 3)
		end
		for _, fx in ipairs({4, 86}) do
			local fn = Instance.new("Frame")
			fn.Size = UDim2.fromOffset(28, 12)
			fn.Position = UDim2.fromOffset(fx, 90)
			fn.BackgroundColor3 = Color3.fromRGB(162, 96, 44)
			fn.BorderSizePixel = 0
			fn.ZIndex = z + 4
			fn.Parent = prev
			addCorner(fn, 3)
		end
	elseif mapId == "citadel" then
		-- Thanh Tri Hac Am: trang tron sang, lau dai den chop nhon + cua so do + cong ruc do + 2 co do
		sky.BackgroundColor3 = Color3.fromRGB(54, 32, 96)
		addGradient(sky, Color3.fromRGB(40, 22, 84), Color3.fromRGB(118, 72, 176), 90)
		local moon = Instance.new("Frame")
		moon.Size = UDim2.fromOffset(28, 28)
		moon.Position = UDim2.fromOffset(12, 8)
		moon.BackgroundColor3 = Color3.fromRGB(234, 224, 246)
		moon.BorderSizePixel = 0
		moon.ZIndex = z + 1
		moon.Parent = prev
		addCorner(moon, 99)
		local grd = Instance.new("Frame")
		grd.Size = UDim2.fromOffset(136, 60)
		grd.Position = UDim2.fromOffset(-8, 62)
		grd.BackgroundColor3 = Color3.fromRGB(78, 72, 108)
		grd.BorderSizePixel = 0
		grd.ZIndex = z + 1
		grd.Parent = prev
		addCorner(grd, 14)
		local dc = Instance.new("Frame")
		dc.Size = UDim2.fromOffset(58, 38)
		dc.Position = UDim2.fromOffset(42, 26)
		dc.BackgroundColor3 = Color3.fromRGB(46, 40, 74)
		dc.BorderSizePixel = 0
		dc.ZIndex = z + 2
		dc.Parent = prev
		addCorner(dc, 5)
		for _, spx in ipairs({46, 65, 84}) do
			local sp = Instance.new("Frame")
			sp.Size = UDim2.fromOffset(12, 12)
			sp.Position = UDim2.fromOffset(spx, 18)
			sp.Rotation = 45
			sp.BackgroundColor3 = Color3.fromRGB(58, 52, 92)
			sp.BorderSizePixel = 0
			sp.ZIndex = z + 2
			sp.Parent = prev
		end
		local gate = Instance.new("Frame")
		gate.Size = UDim2.fromOffset(14, 18)
		gate.Position = UDim2.new(0.5, -7, 1, -18)
		gate.BackgroundColor3 = Color3.fromRGB(228, 48, 56)
		gate.BorderSizePixel = 0
		gate.ZIndex = z + 3
		gate.Parent = dc
		addCorner(gate, 6)
		for _, bx in ipairs({8, 96}) do
			local bn = Instance.new("Frame")
			bn.Size = UDim2.fromOffset(14, 22)
			bn.Position = UDim2.fromOffset(bx, 82)
			bn.BackgroundColor3 = Color3.fromRGB(198, 36, 52)
			bn.BorderSizePixel = 0
			bn.ZIndex = z + 3
			bn.Parent = prev
			addCorner(bn, 3)
		end
	elseif mapId == "heroic_boss" then
		-- Boss Anh Hung: troi thien duong xanh sang, cung dien hoang gia chop vang, 2 tru da & san dau vang
		sky.BackgroundColor3 = Color3.fromRGB(64, 174, 232)
		addGradient(sky, Color3.fromRGB(48, 148, 228), Color3.fromRGB(188, 230, 246), 90)
		local plaza = Instance.new("Frame")
		plaza.Size = UDim2.fromOffset(140, 56)
		plaza.Position = UDim2.fromOffset(-10, 68)
		plaza.BackgroundColor3 = Color3.fromRGB(222, 204, 152)
		plaza.BorderSizePixel = 0
		plaza.ZIndex = z + 1
		plaza.Parent = prev
		addCorner(plaza, 20)
		local ringG = Instance.new("Frame")
		ringG.Size = UDim2.fromOffset(64, 20)
		ringG.Position = UDim2.new(0.5, -32, 0, 82)
		ringG.BackgroundColor3 = Color3.fromRGB(236, 196, 58)
		ringG.BorderSizePixel = 0
		ringG.ZIndex = z + 2
		ringG.Parent = prev
		addCorner(ringG, 99)
		local pal = Instance.new("Frame")
		pal.Size = UDim2.fromOffset(56, 38)
		pal.Position = UDim2.new(0.5, -28, 0, 30)
		pal.BackgroundColor3 = Color3.fromRGB(228, 230, 238)
		pal.BorderSizePixel = 0
		pal.ZIndex = z + 2
		pal.Parent = prev
		addCorner(pal, 5)
		local sp = Instance.new("Frame")
		sp.Size = UDim2.fromOffset(18, 18)
		sp.Position = UDim2.new(0.5, -9, 0, 14)
		sp.Rotation = 45
		sp.BackgroundColor3 = Color3.fromRGB(240, 198, 52)
		sp.BorderSizePixel = 0
		sp.ZIndex = z + 3
		sp.Parent = prev
		for _, px in ipairs({8, 94}) do
			local pil = Instance.new("Frame")
			pil.Size = UDim2.fromOffset(16, 34)
			pil.Position = UDim2.fromOffset(px, 56)
			pil.BackgroundColor3 = Color3.fromRGB(214, 218, 228)
			pil.BorderSizePixel = 0
			pil.ZIndex = z + 3
			pil.Parent = prev
			addCorner(pil, 3)
		end
	else
		-- Vo Tan: vu tru sao tim, dao bay 2 ben, cong xoan hu khong tim sang & cum pha le tim
		sky.BackgroundColor3 = Color3.fromRGB(24, 14, 58)
		addGradient(sky, Color3.fromRGB(16, 10, 48), Color3.fromRGB(72, 28, 126), 90)
		for _, fl in ipairs({{8, 18, 22, 12}, {88, 16, 22, 12}}) do
			local fi = Instance.new("Frame")
			fi.Size = UDim2.fromOffset(fl[3], fl[4])
			fi.Position = UDim2.fromOffset(fl[1], fl[2])
			fi.BackgroundColor3 = Color3.fromRGB(68, 54, 112)
			fi.BorderSizePixel = 0
			fi.ZIndex = z + 1
			fi.Parent = prev
			addCorner(fi, 5)
		end
		local isl = Instance.new("Frame")
		isl.Size = UDim2.fromOffset(128, 54)
		isl.Position = UDim2.fromOffset(-5, 68)
		isl.BackgroundColor3 = Color3.fromRGB(64, 54, 102)
		isl.BorderSizePixel = 0
		isl.ZIndex = z + 1
		isl.Parent = prev
		addCorner(isl, 14)
		local arch = Instance.new("Frame")
		arch.Size = UDim2.fromOffset(48, 44)
		arch.Position = UDim2.new(0.5, -24, 0, 24)
		arch.BackgroundColor3 = Color3.fromRGB(82, 74, 126)
		arch.BorderSizePixel = 0
		arch.ZIndex = z + 2
		arch.Parent = prev
		addCorner(arch, 20)
		local vort = Instance.new("Frame")
		vort.Size = UDim2.fromOffset(30, 30)
		vort.Position = UDim2.fromScale(0.5, 0.56)
		vort.AnchorPoint = Vector2.new(0.5, 0.5)
		vort.BackgroundColor3 = Color3.fromRGB(208, 72, 240)
		vort.BorderSizePixel = 0
		vort.ZIndex = z + 3
		vort.Parent = arch
		addCorner(vort, 99)
		local vCore = Instance.new("Frame")
		vCore.Size = UDim2.fromOffset(14, 14)
		vCore.Position = UDim2.fromScale(0.5, 0.5)
		vCore.AnchorPoint = Vector2.new(0.5, 0.5)
		vCore.BackgroundColor3 = Color3.fromRGB(238, 192, 246)
		vCore.BorderSizePixel = 0
		vCore.ZIndex = z + 4
		vCore.Parent = vort
		addCorner(vCore, 99)
		for _, cx in ipairs({8, 96}) do
			local cr = Instance.new("Frame")
			cr.Size = UDim2.fromOffset(14, 24)
			cr.Position = UDim2.fromOffset(cx, 82)
			cr.Rotation = (cx < 50) and -16 or 16
			cr.BackgroundColor3 = Color3.fromRGB(192, 74, 238)
			cr.BorderSizePixel = 0
			cr.ZIndex = z + 3
			cr.Parent = prev
			addCorner(cr, 4)
		end
	end
end

function GFX.makeIcon(parent, kind, size, pos, anchor, z)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(size, size)
	box.Position = pos
	box.AnchorPoint = anchor or Vector2.new(0.5, 0.5)
	box.BackgroundTransparency = 1
	box.ZIndex = z
	box.Parent = parent

	if kind == "heart" then
		local h = Instance.new("Frame")
		h.Size = UDim2.fromScale(0.68, 0.68)
		h.Position = UDim2.fromScale(0.5, 0.56)
		h.AnchorPoint = Vector2.new(0.5, 0.5)
		h.Rotation = 45
		h.BackgroundColor3 = Color3.fromRGB(224, 62, 74)
		h.BorderSizePixel = 0
		h.ZIndex = z + 1
		h.Parent = box
		addCorner(h, 3)
		addStroke(h, THEME.Outline, 1.4)
		for _, ox in ipairs({0.34, 0.66}) do
			local lobe = Instance.new("Frame")
			lobe.Size = UDim2.fromScale(0.46, 0.46)
			lobe.Position = UDim2.fromScale(ox, 0.36)
			lobe.AnchorPoint = Vector2.new(0.5, 0.5)
			lobe.BackgroundColor3 = Color3.fromRGB(224, 62, 74)
			lobe.BorderSizePixel = 0
			lobe.ZIndex = z + 2
			lobe.Parent = box
			addCorner(lobe, 99)
		end
	elseif kind == "coin" then
		local c = Instance.new("Frame")
		c.Size = UDim2.fromScale(0.86, 0.86)
		c.Position = UDim2.fromScale(0.5, 0.5)
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.BackgroundColor3 = Color3.fromRGB(224, 182, 44)
		c.BorderSizePixel = 0
		c.ZIndex = z + 1
		c.Parent = box
		addCorner(c, 99)
		addStroke(c, THEME.Outline, 1.5)
		local s = Instance.new("TextLabel")
		s.Size = UDim2.fromScale(1, 1)
		s.BackgroundTransparency = 1
		s.Text = "$"
		s.TextColor3 = Color3.fromRGB(118, 66, 14)
		s.Font = THEME.FontHead
		s.TextSize = math.max(9, math.floor(size * 0.62))
		s.ZIndex = z + 2
		s.Parent = c
	elseif kind == "wave" then
		local sh = Instance.new("Frame")
		sh.Size = UDim2.fromScale(0.76, 0.84)
		sh.Position = UDim2.fromScale(0.5, 0.5)
		sh.AnchorPoint = Vector2.new(0.5, 0.5)
		sh.BackgroundColor3 = Color3.fromRGB(68, 178, 224)
		sh.BorderSizePixel = 0
		sh.ZIndex = z + 1
		sh.Parent = box
		addCorner(sh, 5)
		addStroke(sh, THEME.Outline, 1.4)
		local stripe = Instance.new("Frame")
		stripe.Size = UDim2.fromScale(0.28, 0.66)
		stripe.Position = UDim2.fromScale(0.5, 0.5)
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.BackgroundColor3 = Color3.fromRGB(218, 228, 236)
		stripe.BorderSizePixel = 0
		stripe.ZIndex = z + 2
		stripe.Parent = sh
		addCorner(stripe, 2)
	elseif kind == "play" then
		local disc = Instance.new("Frame")
		disc.Size = UDim2.fromScale(0.88, 0.88)
		disc.Position = UDim2.fromScale(0.5, 0.5)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.BackgroundColor3 = Color3.fromRGB(224, 232, 224)
		disc.BorderSizePixel = 0
		disc.ZIndex = z + 1
		disc.Parent = box
		addCorner(disc, 99)
		addStroke(disc, THEME.Outline, 1.5)
		local tri = Instance.new("TextLabel")
		tri.Size = UDim2.fromScale(1, 1)
		tri.Position = UDim2.fromOffset(1, 0)
		tri.BackgroundTransparency = 1
		tri.Text = "▶"
		tri.TextColor3 = Color3.fromRGB(34, 154, 58)
		tri.Font = THEME.FontHead
		tri.TextSize = math.max(9, math.floor(size * 0.58))
		tri.ZIndex = z + 2
		tri.Parent = disc
	elseif kind == "star" then
		for _, rot in ipairs({0, 45}) do
			local sq = Instance.new("Frame")
			sq.Size = UDim2.fromScale(0.66, 0.66)
			sq.Position = UDim2.fromScale(0.5, 0.5)
			sq.AnchorPoint = Vector2.new(0.5, 0.5)
			sq.Rotation = rot
			sq.BackgroundColor3 = Color3.fromRGB(232, 192, 48)
			sq.BorderSizePixel = 0
			sq.ZIndex = z + 1
			sq.Parent = box
			addCorner(sq, 3)
			addStroke(sq, THEME.Outline, 1.3)
		end
	elseif kind == "quest" then
		local ch = Instance.new("Frame")
		ch.Size = UDim2.fromScale(0.84, 0.72)
		ch.Position = UDim2.fromScale(0.5, 0.54)
		ch.AnchorPoint = Vector2.new(0.5, 0.5)
		ch.BackgroundColor3 = Color3.fromRGB(168, 92, 34)
		ch.BorderSizePixel = 0
		ch.ZIndex = z + 1
		ch.Parent = box
		addCorner(ch, 4)
		addStroke(ch, THEME.Outline, 1.4)
		local band = Instance.new("Frame")
		band.Size = UDim2.fromScale(1, 0.24)
		band.Position = UDim2.fromScale(0.5, 0.44)
		band.AnchorPoint = Vector2.new(0.5, 0.5)
		band.BackgroundColor3 = Color3.fromRGB(232, 192, 52)
		band.BorderSizePixel = 0
		band.ZIndex = z + 2
		band.Parent = ch
		local lock = Instance.new("Frame")
		lock.Size = UDim2.fromScale(0.26, 0.34)
		lock.Position = UDim2.fromScale(0.5, 0.54)
		lock.AnchorPoint = Vector2.new(0.5, 0.5)
		lock.BackgroundColor3 = Color3.fromRGB(232, 192, 52)
		lock.BorderSizePixel = 0
		lock.ZIndex = z + 3
		lock.Parent = ch
		addCorner(lock, 2)
		addStroke(lock, THEME.Outline, 1.1)
	elseif kind == "gear" then
		for _, rot in ipairs({0, 45}) do
			local g = Instance.new("Frame")
			g.Size = UDim2.fromScale(0.76, 0.76)
			g.Position = UDim2.fromScale(0.5, 0.5)
			g.AnchorPoint = Vector2.new(0.5, 0.5)
			g.Rotation = rot
			g.BackgroundColor3 = Color3.fromRGB(214, 222, 232)
			g.BorderSizePixel = 0
			g.ZIndex = z + 1
			g.Parent = box
			addCorner(g, 4)
			addStroke(g, THEME.Outline, 1.3)
		end
		local hole = Instance.new("Frame")
		hole.Size = UDim2.fromScale(0.36, 0.36)
		hole.Position = UDim2.fromScale(0.5, 0.5)
		hole.AnchorPoint = Vector2.new(0.5, 0.5)
		hole.BackgroundColor3 = Color3.fromRGB(48, 62, 98)
		hole.BorderSizePixel = 0
		hole.ZIndex = z + 2
		hole.Parent = box
		addCorner(hole, 99)
		addStroke(hole, THEME.Outline, 1.2)
	elseif kind == "meteor" then
		local tail = Instance.new("Frame")
		tail.Size = UDim2.fromScale(0.76, 0.36)
		tail.Position = UDim2.fromScale(0.58, 0.38)
		tail.AnchorPoint = Vector2.new(0.5, 0.5)
		tail.Rotation = -42
		tail.BackgroundColor3 = Color3.fromRGB(232, 148, 42)
		tail.BorderSizePixel = 0
		tail.ZIndex = z + 1
		tail.Parent = box
		addCorner(tail, 99)
		local rock = Instance.new("Frame")
		rock.Size = UDim2.fromScale(0.62, 0.62)
		rock.Position = UDim2.fromScale(0.38, 0.64)
		rock.AnchorPoint = Vector2.new(0.5, 0.5)
		rock.BackgroundColor3 = Color3.fromRGB(214, 58, 42)
		rock.BorderSizePixel = 0
		rock.ZIndex = z + 2
		rock.Parent = box
		addCorner(rock, 99)
		addStroke(rock, THEME.Outline, 1.4)
	elseif kind == "snow" then
		for _, rot in ipairs({0, 60, 120}) do
			local bar = Instance.new("Frame")
			bar.Size = UDim2.fromScale(0.84, 0.20)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Rotation = rot
			bar.BackgroundColor3 = Color3.fromRGB(196, 232, 240)
			bar.BorderSizePixel = 0
			bar.ZIndex = z + 1
			bar.Parent = box
			addCorner(bar, 3)
			addStroke(bar, THEME.Outline, 1.1)
		end
	elseif kind == "castle_logo" then
		local b = Instance.new("Frame")
		b.Size = UDim2.fromScale(0.78, 0.72)
		b.Position = UDim2.fromScale(0.5, 0.62)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.BackgroundColor3 = Color3.fromRGB(142, 86, 218)
		b.BorderSizePixel = 0
		b.ZIndex = z + 1
		b.Parent = box
		addCorner(b, 4)
		addStroke(b, THEME.Outline, 1.4)
		for _, ox in ipairs({0.22, 0.5, 0.78}) do
			local t = Instance.new("Frame")
			t.Size = UDim2.fromScale(0.24, 0.34)
			t.Position = UDim2.fromScale(ox, 0.24)
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.BackgroundColor3 = Color3.fromRGB(168, 108, 232)
			t.BorderSizePixel = 0
			t.ZIndex = z + 2
			t.Parent = box
			addCorner(t, 2)
			addStroke(t, THEME.Outline, 1.2)
		end
	elseif kind == "skull" then
		-- Dau lau trang 3D giong anh mau Dot
		local head = Instance.new("Frame")
		head.Size = UDim2.fromScale(0.84, 0.72)
		head.Position = UDim2.fromScale(0.5, 0.42)
		head.AnchorPoint = Vector2.new(0.5, 0.5)
		head.BackgroundColor3 = Color3.fromRGB(238, 236, 246)
		head.BorderSizePixel = 0
		head.ZIndex = z + 1
		head.Parent = box
		addCorner(head, 99)
		addStroke(head, THEME.Outline, 1.4)
		local jaw = Instance.new("Frame")
		jaw.Size = UDim2.fromScale(0.52, 0.30)
		jaw.Position = UDim2.fromScale(0.5, 0.78)
		jaw.AnchorPoint = Vector2.new(0.5, 0.5)
		jaw.BackgroundColor3 = Color3.fromRGB(224, 218, 238)
		jaw.BorderSizePixel = 0
		jaw.ZIndex = z + 1
		jaw.Parent = box
		addCorner(jaw, 4)
		addStroke(jaw, THEME.Outline, 1.3)
		for _, ex in ipairs({0.33, 0.67}) do
			local eye = Instance.new("Frame")
			eye.Size = UDim2.fromScale(0.22, 0.24)
			eye.Position = UDim2.fromScale(ex, 0.44)
			eye.AnchorPoint = Vector2.new(0.5, 0.5)
			eye.BackgroundColor3 = Color3.fromRGB(20, 18, 42)
			eye.BorderSizePixel = 0
			eye.ZIndex = z + 2
			eye.Parent = box
			addCorner(eye, 99)
		end
		local nose = Instance.new("Frame")
		nose.Size = UDim2.fromScale(0.14, 0.14)
		nose.Position = UDim2.fromScale(0.5, 0.62)
		nose.AnchorPoint = Vector2.new(0.5, 0.5)
		nose.Rotation = 45
		nose.BackgroundColor3 = Color3.fromRGB(24, 20, 48)
		nose.BorderSizePixel = 0
		nose.ZIndex = z + 2
		nose.Parent = box
	elseif kind == "chest" then
		-- Ruong kho bau nau vien vang (Kho Do giong anh mau)
		local body = Instance.new("Frame")
		body.Size = UDim2.fromScale(0.86, 0.76)
		body.Position = UDim2.fromScale(0.5, 0.54)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.BackgroundColor3 = Color3.fromRGB(168, 86, 32)
		body.BorderSizePixel = 0
		body.ZIndex = z + 1
		body.Parent = box
		addCorner(body, 4)
		addStroke(body, THEME.Outline, 1.5)
		local band = Instance.new("Frame")
		band.Size = UDim2.new(1, 0, 0.26, 0)
		band.Position = UDim2.fromScale(0, 0.34)
		band.BackgroundColor3 = Color3.fromRGB(238, 194, 46)
		band.BorderSizePixel = 0
		band.ZIndex = z + 2
		band.Parent = body
		local lock = Instance.new("Frame")
		lock.Size = UDim2.fromScale(0.28, 0.34)
		lock.Position = UDim2.fromScale(0.5, 0.52)
		lock.AnchorPoint = Vector2.new(0.5, 0.5)
		lock.BackgroundColor3 = Color3.fromRGB(244, 212, 68)
		lock.BorderSizePixel = 0
		lock.ZIndex = z + 3
		lock.Parent = body
		addCorner(lock, 3)
		addStroke(lock, THEME.Outline, 1.2)
	elseif kind == "star5" then
		-- Ngoi sao vang 3D (Nhiem Vu giong anh mau)
		for _, rot in ipairs({0, 36, 72}) do
			local arm = Instance.new("Frame")
			arm.Size = UDim2.fromScale(0.76, 0.36)
			arm.Position = UDim2.fromScale(0.5, 0.5)
			arm.AnchorPoint = Vector2.new(0.5, 0.5)
			arm.Rotation = rot
			arm.BackgroundColor3 = Color3.fromRGB(246, 206, 48)
			arm.BorderSizePixel = 0
			arm.ZIndex = z + 1
			arm.Parent = box
			addCorner(arm, 4)
			addStroke(arm, THEME.Outline, 1.2)
		end
		local core = Instance.new("Frame")
		core.Size = UDim2.fromScale(0.46, 0.46)
		core.Position = UDim2.fromScale(0.5, 0.5)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.BackgroundColor3 = Color3.fromRGB(252, 224, 92)
		core.BorderSizePixel = 0
		core.ZIndex = z + 2
		core.Parent = box
		addCorner(core, 99)
	elseif kind == "bag" then
		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(0.78, 0.80)
		bg.Position = UDim2.fromScale(0.5, 0.56)
		bg.AnchorPoint = Vector2.new(0.5, 0.5)
		bg.BackgroundColor3 = Color3.fromRGB(196, 98, 42)
		bg.BorderSizePixel = 0
		bg.ZIndex = z + 1
		bg.Parent = box
		addCorner(bg, 6)
		addStroke(bg, THEME.Outline, 1.4)
		local flap = Instance.new("Frame")
		flap.Size = UDim2.fromScale(0.84, 0.38)
		flap.Position = UDim2.fromScale(0.5, 0.34)
		flap.AnchorPoint = Vector2.new(0.5, 0.5)
		flap.BackgroundColor3 = Color3.fromRGB(224, 152, 48)
		flap.BorderSizePixel = 0
		flap.ZIndex = z + 2
		flap.Parent = box
		addCorner(flap, 4)
		addStroke(flap, THEME.Outline, 1.2)
	elseif kind == "heal" then
		local h1 = Instance.new("Frame")
		h1.Size = UDim2.fromScale(0.76, 0.28)
		h1.Position = UDim2.fromScale(0.5, 0.5)
		h1.AnchorPoint = Vector2.new(0.5, 0.5)
		h1.BackgroundColor3 = Color3.fromRGB(218, 236, 224)
		h1.BorderSizePixel = 0
		h1.ZIndex = z + 1
		h1.Parent = box
		addCorner(h1, 3)
		addStroke(h1, THEME.Outline, 1.2)
		local h2 = Instance.new("Frame")
		h2.Size = UDim2.fromScale(0.28, 0.76)
		h2.Position = UDim2.fromScale(0.5, 0.5)
		h2.AnchorPoint = Vector2.new(0.5, 0.5)
		h2.BackgroundColor3 = Color3.fromRGB(218, 236, 224)
		h2.BorderSizePixel = 0
		h2.ZIndex = z + 2
		h2.Parent = box
		addCorner(h2, 3)
		addStroke(h2, THEME.Outline, 1.2)
	elseif kind == "trap" then
		local base = Instance.new("Frame")
		base.Size = UDim2.fromScale(0.78, 0.78)
		base.Position = UDim2.fromScale(0.5, 0.5)
		base.AnchorPoint = Vector2.new(0.5, 0.5)
		base.BackgroundColor3 = Color3.fromRGB(76, 82, 102)
		base.BorderSizePixel = 0
		base.ZIndex = z + 1
		base.Parent = box
		addCorner(base, 5)
		addStroke(base, THEME.Outline, 1.4)
		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromScale(0.42, 0.42)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = Color3.fromRGB(228, 62, 62)
		dot.BorderSizePixel = 0
		dot.ZIndex = z + 2
		dot.Parent = base
		addCorner(dot, 99)
	end
	return box
end

-- ============================================================
-- KHOI TAO SCREENGUI NOI DE LEN ROBLOX TOPBAR
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647
pcall(function() screenGui.ScreenInsets = Enum.ScreenInsets.None end)
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(12, 14, 26)
backdrop.BorderSizePixel = 0
backdrop.ZIndex = 1
backdrop.Parent = screenGui
addGradient(backdrop, Color3.fromRGB(22, 24, 48), Color3.fromRGB(10, 12, 22), 90)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(BASE_W, BASE_H)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 34)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 2
mainFrame.Parent = screenGui
addGradient(mainFrame, Color3.fromRGB(24, 28, 54), Color3.fromRGB(11, 13, 26), 110)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function applyScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local sx = vp.X / BASE_W
	local sy = vp.Y / BASE_H
	local sc = math.clamp(math.min(sx, sy), 0.45, 2.4)
	uiScale.Scale = sc
	local fullW = math.max(BASE_W, math.ceil(vp.X / sc) + 2)
	local fullH = math.max(BASE_H, math.ceil(vp.Y / sc) + 2)
	mainFrame.Size = UDim2.fromOffset(fullW, fullH)
	UI.fullW = fullW
	if FN.layoutSideHuds then FN.layoutSideHuds(fullW) end
end
applyScale()

-- Nut menu chinh thu nho thiet ke lai: Huy hieu Lau Dai 3D vien vang hien dai
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.fromOffset(56, 56)
floatBtn.Position = UDim2.new(0, 16, 0.5, -28)
floatBtn.BackgroundColor3 = Color3.fromRGB(24, 20, 56)
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.BorderSizePixel = 0
floatBtn.ZIndex = 40
floatBtn.Parent = screenGui
addCorner(floatBtn, 16)
addStroke(floatBtn, THEME.TextGold, 2.6)
addGradient(floatBtn, Color3.fromRGB(68, 44, 146), Color3.fromRGB(22, 18, 52), 135)
add3DGloss(floatBtn, 14, 41, 0.78)

local fbInner = Instance.new("Frame")
fbInner.Size = UDim2.fromOffset(44, 44)
fbInner.Position = UDim2.fromScale(0.5, 0.5)
fbInner.AnchorPoint = Vector2.new(0.5, 0.5)
fbInner.BackgroundColor3 = Color3.fromRGB(18, 16, 44)
fbInner.BackgroundTransparency = 0.25
fbInner.BorderSizePixel = 0
fbInner.ZIndex = 41
fbInner.Parent = floatBtn
addCorner(fbInner, 12)
addStroke(fbInner, Color3.fromRGB(122, 92, 224), 1.4)

GFX.makeIcon(fbInner, "castle_logo", 28, UDim2.fromScale(0.5, 0.38), Vector2.new(0.5, 0.5), 42)

local fbTag = Instance.new("TextLabel")
fbTag.Size = UDim2.fromOffset(40, 14)
fbTag.Position = UDim2.new(0.5, 0, 1, -2)
fbTag.AnchorPoint = Vector2.new(0.5, 1)
fbTag.BackgroundColor3 = Color3.fromRGB(196, 142, 28)
fbTag.BorderSizePixel = 0
fbTag.Text = "TD 2D"
fbTag.TextColor3 = Color3.fromRGB(244, 246, 252)
fbTag.Font = THEME.FontHead
fbTag.TextSize = 8
fbTag.ZIndex = 44
fbTag.Parent = floatBtn
addCorner(fbTag, 5)
addStroke(fbTag, THEME.Outline, 1.3)
floatBtn.Visible = false
local floatDragged = false
makeDraggable(floatBtn, floatBtn, function(v) floatDragged = v end)

-- Toast thong bao noi
local toastToken = 0
local function showToast(msg, col, dur)
	toastToken += 1
	local myT = toastToken
	if not UI.toast then
		local tf = Instance.new("Frame")
		tf.Size = UDim2.fromOffset(390, 38)
		tf.Position = UDim2.new(0.5, 0, 0, -48)
		tf.AnchorPoint = Vector2.new(0.5, 0)
		tf.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
		tf.BorderSizePixel = 0
		tf.ZIndex = 80
		tf.Visible = false
		tf.Parent = mainFrame
		addCorner(tf, 10)
		UI.toastStroke = addStroke(tf, THEME.TextGold, 2)
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -16, 1, 0)
		tl.Position = UDim2.fromOffset(8, 0)
		tl.BackgroundTransparency = 1
		tl.Text = ""
		tl.TextColor3 = THEME.TextMain
		tl.Font = THEME.FontHead
		tl.TextSize = 12
		tl.ZIndex = 81
		tl.Parent = tf
		addTextOutline(tl, 1.4, THEME.Outline)
		UI.toast = tf
		UI.toastLbl = tl
	end
	UI.toastLbl.Text = msg
	UI.toastLbl.TextColor3 = col or THEME.TextGold
	UI.toastStroke.Color = col or THEME.TextGold
	UI.toast.Visible = true
	UI.toast.Position = UDim2.new(0.5, 0, 0, -42)
	TweenService:Create(UI.toast, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0, 56)
	}):Play()
	task.delay(dur or 2.6, function()
		if toastToken == myT and UI.toast and UI.toast.Parent then
			local tw = TweenService:Create(UI.toast, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, 0, 0, -48)
			})
			tw:Play()
			tw.Completed:Connect(function()
				if toastToken == myT and UI.toast and UI.toast.Parent then UI.toast.Visible = false end
			end)
		end
	end)
end

-- ============================================================
-- THANH TOP BAR & CAC TRANG (SANH CHON BAN DO / MAN CHOI)
-- ============================================================
function SEC.buildTopBar()
	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 48)
	top.BackgroundColor3 = Color3.fromRGB(26, 28, 54)
	top.BorderSizePixel = 0
	top.ZIndex = 10
	top.Parent = mainFrame
	addGradient(top, Color3.fromRGB(58, 46, 112), Color3.fromRGB(20, 22, 46), 90)
	add3DGloss(top, 10, 11, 0.84)

	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, 0, 0, 2)
	div.Position = UDim2.new(0, 0, 1, -2)
	div.BackgroundColor3 = Color3.fromRGB(112, 74, 204)
	div.BorderSizePixel = 0
	div.ZIndex = 11
	div.Parent = top

	local lbUrl = getMapImageAsset("logo_banner")
	if lbUrl then
		local lbImg = Instance.new("ImageLabel")
		lbImg.Size = UDim2.fromOffset(136, 38)
		lbImg.Position = UDim2.fromOffset(6, 5)
		lbImg.BackgroundTransparency = 1
		lbImg.Image = lbUrl
		lbImg.ScaleType = Enum.ScaleType.Fit
		lbImg.ZIndex = 12
		lbImg.Parent = top
		UI.topTitle = lbImg
	else
		GFX.makeIcon(top, "castle_logo", 24, UDim2.fromOffset(20, 24), Vector2.new(0.5, 0.5), 12)
		local title = Instance.new("TextLabel")
		title.Size = UDim2.fromOffset(102, 46)
		title.Position = UDim2.fromOffset(36, 0)
		title.BackgroundTransparency = 1
		title.Text = "THỦ THÀNH 2D"
		title.TextColor3 = THEME.TextGold
		title.Font = THEME.FontHead
		title.TextSize = 16
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 12
		title.Parent = top
		addTextOutline(title, 1.8, THEME.Outline)
		UI.topTitle = title
	end

	-- Cac chi so trong tran (an khi o sanh)
	local hudGroup = Instance.new("Frame")
	hudGroup.Size = UDim2.fromOffset(346, 40)
	hudGroup.AnchorPoint = Vector2.new(0.5, 0)
	hudGroup.Position = UDim2.new(0.5, 0, 0, 4)
	hudGroup.BackgroundTransparency = 1
	hudGroup.Visible = false
	hudGroup.ZIndex = 11
	hudGroup.Parent = top
	UI.hudGroup = hudGroup

	local function makeStatPill(x, w, strokeCol, txtCol, initTxt, iconKind)
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(w, 32)
		p.Position = UDim2.fromOffset(x, 4)
		p.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
		p.BorderSizePixel = 0
		p.ZIndex = 12
		p.Parent = hudGroup
		addCorner(p, 10)
		addStroke(p, strokeCol, 1.6)
		addGradient(p, Color3.fromRGB(28, 32, 62), Color3.fromRGB(12, 14, 28), 90)
		add3DGloss(p, 8, 12, 0.82)
		GFX.makeIcon(p, iconKind, 18, UDim2.new(0, 14, 0.5, 0), Vector2.new(0.5, 0.5), 13)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -26, 1, 0)
		l.Position = UDim2.fromOffset(24, 0)
		l.BackgroundTransparency = 1
		l.Text = initTxt
		l.TextColor3 = txtCol
		l.Font = THEME.FontHead
		l.TextSize = 12
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.ZIndex = 13
		l.Parent = p
		addTextOutline(l, 1.3, THEME.Outline)
		return l
	end

	-- O Mau Thanh Tri (dung anh 3D + so nhay dong)
	local hpImgUrl = getMapImageAsset("pill_hp")
	local hpPill = Instance.new("Frame")
	hpPill.Size = UDim2.fromOffset(88, 34)
	hpPill.Position = UDim2.fromOffset(0, 3)
	hpPill.BackgroundColor3 = Color3.fromRGB(28, 16, 26)
	hpPill.BackgroundTransparency = hpImgUrl and 1 or 0
	hpPill.BorderSizePixel = 0
	hpPill.ClipsDescendants = true
	hpPill.ZIndex = 12
	hpPill.Parent = hudGroup
	if hpImgUrl then
		local hbg = Instance.new("ImageLabel")
		hbg.Size = UDim2.fromScale(1, 1)
		hbg.BackgroundTransparency = 1
		hbg.Image = hpImgUrl
		hbg.ScaleType = Enum.ScaleType.Fit
		hbg.ZIndex = 12
		hbg.Parent = hpPill
		UI.livesBarFill = nil
	else
		addCorner(hpPill, 10)
		addStroke(hpPill, Color3.fromRGB(206, 68, 76), 1.6)
		local hpBar = Instance.new("Frame")
		hpBar.Size = UDim2.fromScale(1, 1)
		hpBar.BackgroundColor3 = Color3.fromRGB(186, 44, 56)
		hpBar.BorderSizePixel = 0
		hpBar.ZIndex = 12
		hpBar.Parent = hpPill
		addCorner(hpBar, 9)
		UI.livesBarFill = hpBar
		GFX.makeIcon(hpPill, "heart", 18, UDim2.new(0, 14, 0.5, 0), Vector2.new(0.5, 0.5), 14)
	end
	local hpTxt = Instance.new("TextLabel")
	hpTxt.Size = UDim2.new(1, -30, 1, 0)
	hpTxt.Position = UDim2.fromOffset(28, 0)
	hpTxt.BackgroundTransparency = 1
	hpTxt.Text = "30/30"
	hpTxt.TextColor3 = THEME.TextMain
	hpTxt.Font = THEME.FontHead
	hpTxt.TextSize = 11
	hpTxt.ZIndex = 15
	hpTxt.Parent = hpPill
	addTextOutline(hpTxt, 1.5, THEME.Outline)
	UI.livesLbl = hpTxt

	-- O Vang (dong tien vang ngoi sao 3D + so vang nhay dong)
	local cp = Instance.new("Frame")
	cp.Size = UDim2.fromOffset(96, 30)
	cp.Position = UDim2.fromOffset(90, 5)
	cp.BackgroundColor3 = Color3.fromRGB(24, 22, 42)
	cp.BorderSizePixel = 0
	cp.ZIndex = 12
	cp.Parent = hudGroup
	addCorner(cp, 15)
	addStroke(cp, Color3.fromRGB(244, 186, 44), 1.8)
	addGradient(cp, Color3.fromRGB(58, 44, 18), Color3.fromRGB(22, 18, 34), 90)
	add3DGloss(cp, 14, 13, 0.84)
	local cIc = Instance.new("ImageLabel")
	cIc.Size = UDim2.fromOffset(22, 22)
	cIc.Position = UDim2.fromOffset(5, 4)
	cIc.BackgroundTransparency = 1
	cIc.Image = getMapImageAsset("icon_coin3d") or ""
	cIc.ScaleType = Enum.ScaleType.Fit
	cIc.ZIndex = 14
	cIc.Parent = cp
	local cl = Instance.new("TextLabel")
	cl.Size = UDim2.new(1, -32, 1, 0)
	cl.Position = UDim2.fromOffset(29, 0)
	cl.BackgroundTransparency = 1
	cl.Text = "240"
	cl.TextColor3 = THEME.TextGold
	cl.Font = Enum.Font.GothamBlack
	cl.TextSize = 12
	cl.TextXAlignment = Enum.TextXAlignment.Center
	cl.ZIndex = 14
	cl.Parent = cp
	addTextOutline(cl, 1.5, THEME.Outline)
	UI.goldLbl = cl

	-- O Dot Quai 3D (dung anh dau lau 3D + chu Dot X/Y nhay dong)
	local wImgUrl = getMapImageAsset("pill_wave")
	if wImgUrl then
		local wp = Instance.new("ImageLabel")
		wp.Size = UDim2.fromOffset(108, 34)
		wp.Position = UDim2.fromOffset(188, 3)
		wp.BackgroundTransparency = 1
		wp.Image = wImgUrl
		wp.ScaleType = Enum.ScaleType.Fit
		wp.ZIndex = 12
		wp.Parent = hudGroup
		local wLbl = Instance.new("TextLabel")
		wLbl.Size = UDim2.new(1, -36, 1, 0)
		wLbl.Position = UDim2.fromOffset(32, 0)
		wLbl.BackgroundTransparency = 1
		wLbl.RichText = true
		wLbl.Text = '<font color="#F0D23C">Đợt 0</font><font color="#E2E8F4">/12</font>'
		wLbl.TextColor3 = THEME.TextMain
		wLbl.Font = THEME.FontHead
		wLbl.TextSize = 11
		wLbl.ZIndex = 14
		wLbl.Parent = wp
		addTextOutline(wLbl, 1.4, THEME.Outline)
		UI.waveLbl = wLbl
	else
		local wavePill = Instance.new("Frame")
		wavePill.Size = UDim2.fromOffset(106, 32)
		wavePill.Position = UDim2.fromOffset(190, 4)
		wavePill.BackgroundColor3 = Color3.fromRGB(28, 26, 78)
		wavePill.BorderSizePixel = 0
		wavePill.ZIndex = 12
		wavePill.Parent = hudGroup
		addCorner(wavePill, 14)
		addStroke(wavePill, Color3.fromRGB(108, 98, 224), 2.0)
		GFX.makeIcon(wavePill, "skull", 20, UDim2.new(0, 15, 0.5, 0), Vector2.new(0.5, 0.5), 13)
		local wLbl = Instance.new("TextLabel")
		wLbl.Size = UDim2.new(1, -30, 1, 0)
		wLbl.Position = UDim2.fromOffset(26, 0)
		wLbl.BackgroundTransparency = 1
		wLbl.RichText = true
		wLbl.Text = '<font color="#F0D23C">Đợt 0</font><font color="#E2E8F4">/12</font>'
		wLbl.TextColor3 = THEME.TextMain
		wLbl.Font = THEME.FontHead
		wLbl.TextSize = 11
		wLbl.ZIndex = 14
		wLbl.Parent = wavePill
		UI.waveLbl = wLbl
	end

	local spdUrl = getMapImageAsset("spd_x1")
	if spdUrl then
		local sb = Instance.new("ImageButton")
		sb.Size = UDim2.fromOffset(36, 36)
		sb.Position = UDim2.fromOffset(302, 2)
		sb.BackgroundTransparency = 1
		sb.Image = spdUrl
		sb.ScaleType = Enum.ScaleType.Fit
		sb.AutoButtonColor = false
		sb.BorderSizePixel = 0
		sb.ZIndex = 12
		sb.Parent = hudGroup
		UI.spdBtn = sb
		UI.spdIsImg = true
		UI.spdLbl = { Text = "1x" }
	else
		local spdBtn, spdLbl = makeArcadeBtn(
			hudGroup, "1x",
			UDim2.fromOffset(44, 32), UDim2.fromOffset(298, 4),
			Color3.fromRGB(56, 148, 212), Color3.fromRGB(32, 86, 174), 9,
			{ TextSize = 12, ZIndex = 12, Depth = 3, Stroke = 1.6 }
		)
		UI.spdBtn = spdBtn
		UI.spdLbl = spdLbl
		UI.spdIsImg = false
	end


	UI.sfxLbl = { Text = "" }
	local m3Url = getMapImageAsset("btn_menu3")
	if m3Url then
		local mb = Instance.new("ImageButton")
		mb.Size = UDim2.fromOffset(46, 44)
		mb.Position = UDim2.new(1, -138, 0, 2)
		mb.BackgroundTransparency = 1
		mb.Image = m3Url
		mb.ScaleType = Enum.ScaleType.Fit
		mb.AutoButtonColor = false
		mb.BorderSizePixel = 0
		mb.Visible = false
		mb.ZIndex = 12
		mb.Parent = top
		UI.pauseBtn = mb
		UI.pauseLbl = { Text = "II" }
	else
		local pauseBtn, pauseLbl = makeArcadeBtn(
			top, "≡",
			UDim2.fromOffset(36, 32), UDim2.new(1, -124, 0, 8),
			Color3.fromRGB(48, 148, 232), Color3.fromRGB(24, 86, 182), 9,
			{ TextSize = 14, ZIndex = 12, Depth = 3, Stroke = 1.6 }
		)
		pauseBtn.Visible = false
		UI.pauseBtn = pauseBtn
		UI.pauseLbl = pauseLbl
	end
	UI.homeBtn = makeArcadeBtn(top, "Sảnh", UDim2.fromOffset(52, 32), UDim2.new(1, -138, 0, 8), Color3.fromRGB(142, 72, 208), Color3.fromRGB(88, 36, 162), 9, { TextSize = 11, ZIndex = 12, Depth = 3, Stroke = 1.6 })
	UI.homeBtn.Visible = false
	UI.minBtn   = makeArcadeBtn(top, "-", UDim2.fromOffset(36, 32), UDim2.new(1, -80, 0, 8), Color3.fromRGB(82, 94, 128), Color3.fromRGB(48, 56, 82), 9, { TextSize = 18, ZIndex = 12, Depth = 3, Stroke = 1.6 })
	UI.closeBtn = makeArcadeBtn(top, "X", UDim2.fromOffset(36, 32), UDim2.new(1, -40, 0, 8), Color3.fromRGB(212, 62, 68), Color3.fromRGB(152, 28, 36), 9, { TextSize = 13, ZIndex = 12, Depth = 3, Stroke = 1.6 })
end
SEC.buildTopBar()

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -16, 1, -56)
contentArea.Position = UDim2.fromOffset(8, 52)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 3
contentArea.Parent = mainFrame

-- TRANG SANH CHON BAN DO
local lobbyPage = Instance.new("Frame")
lobbyPage.Size = UDim2.fromScale(1, 1)
lobbyPage.BackgroundTransparency = 1
lobbyPage.ZIndex = 3
lobbyPage.Parent = contentArea

-- TRANG CHOI GAME
local gamePage = Instance.new("Frame")
gamePage.Size = UDim2.fromScale(1, 1)
gamePage.BackgroundTransparency = 1
gamePage.Visible = false
gamePage.ZIndex = 3
gamePage.Parent = contentArea

-- ============================================================
-- XAY DUNG SANH CHON 3 BAN DO
-- ============================================================
local mapCards = {}
function SEC.buildLobby()
	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 30)
	header.Position = UDim2.fromOffset(0, 6)
	header.BackgroundTransparency = 1
	header.Text = "CHỌN CHIẾN TRƯỜNG ĐỂ BẮT ĐẦU PHÒNG THỦ"
	header.TextColor3 = THEME.TextMain
	header.Font = THEME.FontHead
	header.TextSize = 15
	header.ZIndex = 5
	header.Parent = lobbyPage
	addTextOutline(header, 1.6, THEME.Outline)

	-- Thanh hien thi Sao Ai & Vang Sanh bang icon 3D (thay the dong chu vang cu)
	local curRow = Instance.new("Frame")
	curRow.Size = UDim2.fromOffset(296, 28)
	curRow.Position = UDim2.new(0.5, -148, 0, 33)
	curRow.BackgroundTransparency = 1
	curRow.ZIndex = 5
	curRow.Parent = lobbyPage

	local function makeCurPill(xOff, iconKey, strokeCol, clickable)
		local p = Instance.new(clickable and "TextButton" or "Frame")
		if clickable then p.Text = "" p.AutoButtonColor = false end
		p.Size = UDim2.fromOffset(140, 26)
		p.Position = UDim2.fromOffset(xOff, 1)
		p.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
		p.BorderSizePixel = 0
		p.ZIndex = 6
		p.Parent = curRow
		addCorner(p, 13)
		addStroke(p, strokeCol, 1.8)
		addGradient(p, Color3.fromRGB(38, 42, 82), Color3.fromRGB(16, 18, 38), 90)
		local u = getMapImageAsset(iconKey)
		if u then
			local ic = Instance.new("ImageLabel")
			ic.Size = UDim2.fromOffset(22, 22)
			ic.Position = UDim2.fromOffset(6, 2)
			ic.BackgroundTransparency = 1
			ic.Image = u
			ic.ScaleType = Enum.ScaleType.Fit
			ic.ZIndex = 7
			ic.Parent = p
		end
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -34, 1, 0)
		lbl.Position = UDim2.fromOffset(30, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "0"
		lbl.TextColor3 = THEME.TextGold
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 7
		lbl.Parent = p
		addTextOutline(lbl, 1.4, THEME.Outline)
		return lbl, p
	end
	local starVal, starPill = makeCurPill(0, "icon_star3d", Color3.fromRGB(238, 194, 52), true)
	UI.lobbyStarVal = starVal
	UI.lobbyStarBtn = starPill
	local smDot = Instance.new("Frame")
	smDot.Size = UDim2.fromOffset(10, 10)
	smDot.Position = UDim2.new(1, -6, 0, -2)
	smDot.BackgroundColor3 = Color3.fromRGB(232, 58, 66)
	smDot.BorderSizePixel = 0
	smDot.Visible = false
	smDot.ZIndex = 9
	smDot.Parent = starPill
	addCorner(smDot, 99)
	addStroke(smDot, THEME.Outline, 1.2)
	UI.starMilestoneDot = smDot
	UI.lobbyGoldVal = makeCurPill(156, "icon_coin3d", Color3.fromRGB(238, 168, 42), false)

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -16, 1, -158)
	row.Position = UDim2.fromOffset(8, 62)
	row.BackgroundTransparency = 1
	row.ZIndex = 4
	row.Parent = lobbyPage

	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.Padding = UDim.new(0, 8)
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Parent = row

	for idx, mp in ipairs(MAPS) do
		local card = Instance.new("TextButton")
		card.Size = UDim2.new(0.19, 0, 0, 234)
		addGradient(card, mp.BossArena and Color3.fromRGB(58, 24, 52) or Color3.fromRGB(34, 40, 74), Color3.fromRGB(18, 20, 40), 90)
		card.BackgroundColor3 = mp.BossArena and Color3.fromRGB(36, 20, 44) or Color3.fromRGB(24, 28, 52)
		card.Text = ""
		card.AutoButtonColor = false
		card.BorderSizePixel = 0
		card.ZIndex = 5
		card.Parent = row
		addCorner(card, 14)
		local st = addStroke(card, mp.BossArena and Color3.fromRGB(196, 72, 92) or Color3.fromRGB(86, 98, 156), 2.2)
		add3DGloss(card, 12, 6, 0.82)

		-- Boi canh anh goc PNG 5 ban do (tu dong fallback ve vector neu Executor khong ho tro getcustomasset)
		local prev = Instance.new("Frame")
		prev.Size = UDim2.new(1, -14, 0, 138)
		prev.Position = UDim2.fromOffset(7, 8)
		prev.BackgroundTransparency = 1
		prev.BorderSizePixel = 0
		prev.ClipsDescendants = true
		prev.ZIndex = 6
		prev.Parent = card

		local imgUrl = getMapImageAsset(mp.Id)
		if imgUrl then
			local pic = Instance.new("ImageLabel")
			pic.Size = UDim2.fromScale(1, 1)
			pic.BackgroundTransparency = 1
			pic.Image = imgUrl
			pic.ScaleType = Enum.ScaleType.Fit
			pic.ZIndex = 7
			pic.Parent = prev
		else
			prev.BackgroundTransparency = 0
			prev.BackgroundColor3 = mp.Grass1
			addCorner(prev, 12)
			addStroke(prev, THEME.TextGold, 2.4)
			GFX.buildMapScene(prev, mp.Id, 6)
			add3DGloss(prev, 10, 11, 0.80)
		end

		local nLbl = Instance.new("TextLabel")
		nLbl.Size = UDim2.new(1, -12, 0, 22)
		nLbl.Position = UDim2.fromOffset(6, 150)
		nLbl.BackgroundTransparency = 1
		nLbl.Text = mp.Name
		nLbl.TextColor3 = THEME.TextMain
		nLbl.Font = THEME.FontHead
		nLbl.TextSize = 13
		nLbl.ZIndex = 6
		nLbl.Parent = card

		local recLbl = Instance.new("TextLabel")
		recLbl.Size = UDim2.new(1, -12, 0, 16)
		recLbl.Position = UDim2.fromOffset(6, 174)
		recLbl.BackgroundTransparency = 1
		recLbl.Text = mp.Endless and "Chế độ Vô Tận" or "Ải 1/7"
		recLbl.TextColor3 = Color3.fromRGB(168, 186, 226)
		recLbl.Font = THEME.FontBody
		recLbl.TextSize = 11
		recLbl.ZIndex = 6
		recLbl.Parent = card

		local playPill = Instance.new("Frame")
		playPill.Size = UDim2.new(1, -24, 0, 24)
		playPill.Position = UDim2.fromOffset(12, 199)
		playPill.BackgroundColor3 = Color3.fromRGB(36, 54, 108)
		playPill.BorderSizePixel = 0
		playPill.ZIndex = 6
		playPill.Parent = card
		addCorner(playPill, 8)
		local playPillSt = addStroke(playPill, Color3.fromRGB(92, 138, 224), 1.4)
		local playPillTxt = Instance.new("TextLabel")
		playPillTxt.Size = UDim2.fromScale(1, 1)
		playPillTxt.BackgroundTransparency = 1
		playPillTxt.Text = mp.Endless and "CHƠI VÔ TẬN" or "CHỌN ẢI"
		playPillTxt.TextColor3 = THEME.TextGold
		playPillTxt.Font = THEME.FontHead
		playPillTxt.TextSize = 10
		playPillTxt.ZIndex = 7
		playPillTxt.Parent = playPill
		addTextOutline(playPillTxt, 1.2, THEME.Outline)

		mapCards[idx] = { Card = card, Stroke = st, RecLbl = recLbl, Pill = playPill, PillStroke = playPillSt, PillTxt = playPillTxt, Map = mp }
		card.MouseButton1Click:Connect(function()
			saveState.SelectedMap = idx
			saveData()
			if FN.updateMapCardSelection then FN.updateMapCardSelection(idx) end
			if UI.openDiffModal then UI.openDiffModal(mp) end
		end)
	end

	-- Nut Sanh dung anh goc 3D PNG (tu dong fallback ve nut vector neu khong ho tro getcustomasset)
	local function makeLobbyImgBtn(imgKey, fallbackTxt, size, pos, c1, c2, iconKind, badgeColor)
		local url = getMapImageAsset(imgKey)
		if url then
			local ib = Instance.new("ImageButton")
			ib.Size = size
			ib.Position = pos
			ib.BackgroundTransparency = 1
			ib.Image = url
			ib.ScaleType = Enum.ScaleType.Fit
			ib.AutoButtonColor = false
			ib.BorderSizePixel = 0
			ib.ZIndex = 6
			ib.Parent = lobbyPage
			local baseY = pos.Y.Offset
			ib.MouseButton1Down:Connect(function()
				ib.Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, baseY + 2)
			end)
			local function up()
				ib.Position = pos
			end
			ib.MouseButton1Up:Connect(up)
			ib.MouseLeave:Connect(up)

			local badge = nil
			if badgeColor then
				badge = Instance.new("TextLabel")
				badge.Size = UDim2.fromOffset(34, 18)
				badge.Position = UDim2.new(1, -30, 0, -4)
				badge.BackgroundColor3 = badgeColor
				badge.BorderSizePixel = 0
				badge.Text = ""
				badge.TextColor3 = Color3.fromRGB(246, 248, 252)
				badge.Font = THEME.FontHead
				badge.TextSize = 10
				badge.Visible = false
				badge.ZIndex = 9
				badge.Parent = ib
				addCorner(badge, 9)
				addStroke(badge, THEME.Outline, 1.5)
			end
			return ib, badge, true
		else
			local b, lbl, face = makeArcadeBtn(
				lobbyPage, fallbackTxt, size, pos, c1, c2, 14,
				{ TextSize = 11, ZIndex = 6, Depth = 5, Stroke = 2.4, LabelPos = UDim2.fromOffset(16, 0), LabelSize = UDim2.new(1, -20, 1, 0) }
			)
			GFX.makeIcon(face, iconKind, 19, UDim2.new(0, 18, 0.5, 0), Vector2.new(0.5, 0.5), 9)
			return b, lbl, false
		end
	end

	-- 8 Nut Sanh 3D moi: Shop | Vong Quay | Qua Tang | Kho Do | Nang Cap | Nhiem Vu | Cai Dat | Thoat
	local btnW, btnH, btnGap = 74, 72, 6
	local totalW = 8 * btnW + 7 * btnGap
	local startX = -math.floor(totalW * 0.5)
	local function bx(i) return UDim2.new(0.5, startX + (i - 1) * (btnW + btnGap), 1, -78) end

	local shopBtn = makeLobbyImgBtn("btn_shop_v3", "SHOP", UDim2.fromOffset(btnW, btnH), bx(1), Color3.fromRGB(228, 54, 54), Color3.fromRGB(164, 24, 28), "chest", nil)
	UI.shopBtn = shopBtn

	local wheelBtn, wheelBadge = makeLobbyImgBtn("btn_wheel_v3", "VÒNG QUAY", UDim2.fromOffset(btnW, btnH), bx(2), Color3.fromRGB(42, 146, 238), Color3.fromRGB(20, 82, 186), "star5", Color3.fromRGB(232, 48, 56))
	UI.wheelBtn = wheelBtn
	UI.wheelBadge = wheelBadge

	local giftBtn, giftBadge = makeLobbyImgBtn("btn_gift_v3", "QUÀ TẶNG", UDim2.fromOffset(btnW, btnH), bx(3), Color3.fromRGB(238, 54, 134), Color3.fromRGB(172, 22, 82), "chest", Color3.fromRGB(232, 48, 56))
	UI.giftBtn = giftBtn
	UI.giftBadge = giftBadge

	local bagBtn, bagLbl = makeLobbyImgBtn("btn_bag_v3", "KHO ĐỒ", UDim2.fromOffset(btnW, btnH), bx(4), Color3.fromRGB(244, 168, 28), Color3.fromRGB(188, 102, 14), "chest", nil)
	UI.bagBtn = bagBtn
	UI.bagLbl = bagLbl

	local upgLobbyBtn = makeLobbyImgBtn("btn_upgrade_v3", "NÂNG CẤP", UDim2.fromOffset(btnW, btnH), bx(5), Color3.fromRGB(64, 206, 62), Color3.fromRGB(28, 142, 32), "star5", nil)
	UI.upgLobbyBtn = upgLobbyBtn

	local qBtn, qLbl, qIsImg = makeLobbyImgBtn("btn_quest_v3", "NHIỆM VỤ", UDim2.fromOffset(btnW, btnH), bx(6), Color3.fromRGB(166, 62, 236), Color3.fromRGB(102, 24, 178), "star5", Color3.fromRGB(224, 52, 58))
	UI.questBtn = qBtn
	UI.questLbl = qLbl
	UI.qIsImg   = qIsImg

	local setBtn = makeLobbyImgBtn("btn_settings_v3", "CÀI ĐẶT", UDim2.fromOffset(btnW, btnH), bx(7), Color3.fromRGB(36, 176, 242), Color3.fromRGB(18, 102, 188), "gear", nil)
	UI.settingsBtn = setBtn

	local lobbyExitBtn = makeLobbyImgBtn("btn_exit_v3", "THOÁT", UDim2.fromOffset(btnW, btnH), bx(8), Color3.fromRGB(72, 202, 58), Color3.fromRGB(32, 138, 28), "close", nil)
	UI.lobbyExitBtn = lobbyExitBtn

	-- Modal Cay Ky Nang Vinh Vien ngoai sanh
	local pmOverlay = Instance.new("TextButton")
	pmOverlay.Size = UDim2.fromScale(1, 1)
	pmOverlay.BackgroundColor3 = Color3.fromRGB(6, 8, 16)
	pmOverlay.BackgroundTransparency = 0.35
	pmOverlay.Text = ""
	pmOverlay.AutoButtonColor = false
	pmOverlay.Active = true
	pmOverlay.Modal = true
	pmOverlay.Visible = false
	pmOverlay.ZIndex = 50
	pmOverlay.Parent = mainFrame
	UI.pmOverlay = pmOverlay

	local pmBox = Instance.new("TextButton")
	pmBox.Size = UDim2.fromOffset(480, 326)
	pmBox.Position = UDim2.fromScale(0.5, 0.5)
	pmBox.AnchorPoint = Vector2.new(0.5, 0.5)
	pmBox.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
	pmBox.Text = ""
	pmBox.AutoButtonColor = false
	pmBox.Active = true
	pmBox.BorderSizePixel = 0
	pmBox.ZIndex = 51
	pmBox.Parent = pmOverlay
	addCorner(pmBox, 14)
	addStroke(pmBox, THEME.TextGold, 2.4)
	addGradient(pmBox, Color3.fromRGB(32, 36, 72), Color3.fromRGB(14, 16, 34), 95)
	add3DGloss(pmBox, 12, 52, 0.84)
	UI.pmBox = pmBox

	local pmTitle = Instance.new("TextLabel")
	pmTitle.Size = UDim2.new(1, -56, 0, 34)
	pmTitle.Position = UDim2.fromOffset(14, 8)
	pmTitle.BackgroundTransparency = 1
	pmTitle.Text = "CÂY KỸ NĂNG VĨNH VIỄN"
	pmTitle.TextColor3 = THEME.TextGold
	pmTitle.Font = THEME.FontHead
	pmTitle.TextSize = 15
	pmTitle.TextXAlignment = Enum.TextXAlignment.Left
	pmTitle.ZIndex = 52
	pmTitle.Parent = pmBox
	UI.pmTitle = pmTitle

	local pmGoldPill = Instance.new("Frame")
	pmGoldPill.AutomaticSize = Enum.AutomaticSize.X
	pmGoldPill.Size = UDim2.fromOffset(0, 28)
	pmGoldPill.Position = UDim2.new(1, -48, 0, 9)
	pmGoldPill.AnchorPoint = Vector2.new(1, 0)
	pmGoldPill.BackgroundColor3 = Color3.fromRGB(30, 24, 48)
	pmGoldPill.BorderSizePixel = 0
	pmGoldPill.Visible = false
	pmGoldPill.ZIndex = 52
	pmGoldPill.Parent = pmBox
	addCorner(pmGoldPill, 14)
	addStroke(pmGoldPill, Color3.fromRGB(246, 188, 46), 1.8)
	addGradient(pmGoldPill, Color3.fromRGB(62, 46, 20), Color3.fromRGB(22, 18, 38), 90)
	local pmGoldPad = Instance.new("UIPadding")
	pmGoldPad.PaddingLeft = UDim.new(0, 7)
	pmGoldPad.PaddingRight = UDim.new(0, 11)
	pmGoldPad.Parent = pmGoldPill
	local pmGoldLay = Instance.new("UIListLayout")
	pmGoldLay.FillDirection = Enum.FillDirection.Horizontal
	pmGoldLay.SortOrder = Enum.SortOrder.LayoutOrder
	pmGoldLay.VerticalAlignment = Enum.VerticalAlignment.Center
	pmGoldLay.Padding = UDim.new(0, 5)
	pmGoldLay.Parent = pmGoldPill
	local pmGoldIc = Instance.new("ImageLabel")
	pmGoldIc.LayoutOrder = 1
	pmGoldIc.Size = UDim2.fromOffset(20, 20)
	pmGoldIc.BackgroundTransparency = 1
	pmGoldIc.Image = getMapImageAsset("icon_coin3d") or ""
	pmGoldIc.ScaleType = Enum.ScaleType.Fit
	pmGoldIc.ZIndex = 53
	pmGoldIc.Parent = pmGoldPill
	local pmGoldVal = Instance.new("TextLabel")
	pmGoldVal.LayoutOrder = 2
	pmGoldVal.AutomaticSize = Enum.AutomaticSize.X
	pmGoldVal.Size = UDim2.new(0, 0, 1, 0)
	pmGoldVal.BackgroundTransparency = 1
	pmGoldVal.Text = "0"
	pmGoldVal.TextColor3 = THEME.TextGold
	pmGoldVal.Font = Enum.Font.GothamBlack
	pmGoldVal.TextSize = 12
	pmGoldVal.ZIndex = 53
	pmGoldVal.Parent = pmGoldPill
	addTextOutline(pmGoldVal, 1.3, THEME.Outline)
	UI.pmGoldPill = pmGoldPill
	UI.pmGoldVal = pmGoldVal

	function FN.setModalTitle(txt, showGold)
		if UI.pmTitle then
			UI.pmTitle.Text = txt
			UI.pmTitle.Size = showGold and UDim2.new(1, -172, 0, 34) or UDim2.new(1, -56, 0, 34)
		end
		if UI.pmGoldPill then UI.pmGoldPill.Visible = (showGold == true) end
		if UI.pmGoldVal then UI.pmGoldVal.Text = formatNum(saveState.Stars) end
	end

	-- Helper gan icon dong tien vang 3D + so tien vao trong mot nut/khung (dung thu tu LayoutOrder)
	function FN.setCoinInline(parent, textVal, zIdx, opts)
		opts = opts or {}
		local old = parent:FindFirstChild("CoinInlineRow")
		if old then old:Destroy() end
		local row = Instance.new("Frame")
		row.Name = "CoinInlineRow"
		row.Size = opts.Size or UDim2.fromScale(1, 1)
		row.Position = opts.Pos or UDim2.fromOffset(0, 0)
		row.BackgroundTransparency = 1
		row.ZIndex = zIdx
		row.Parent = parent
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.HorizontalAlignment = opts.Align or Enum.HorizontalAlignment.Center
		lay.VerticalAlignment = Enum.VerticalAlignment.Center
		lay.Padding = UDim.new(0, opts.Gap or 3)
		lay.Parent = row
		if opts.Prefix and opts.Prefix ~= "" then
			local pre = Instance.new("TextLabel")
			pre.LayoutOrder = 1
			pre.AutomaticSize = Enum.AutomaticSize.X
			pre.Size = UDim2.new(0, 0, 1, 0)
			pre.BackgroundTransparency = 1
			pre.Text = opts.Prefix
			pre.TextColor3 = opts.Color or Color3.fromRGB(255, 255, 255)
			pre.Font = opts.Font or Enum.Font.GothamBlack
			pre.TextSize = opts.TextSize or 10
			pre.ZIndex = zIdx
			pre.Parent = row
			addTextOutline(pre, 1.1, THEME.Outline)
		end
		local icSz = opts.IconSize or 14
		local ic = Instance.new("ImageLabel")
		ic.LayoutOrder = 2
		ic.Size = UDim2.fromOffset(icSz, icSz)
		ic.BackgroundTransparency = 1
		ic.Image = getMapImageAsset("icon_coin3d") or ""
		ic.ScaleType = Enum.ScaleType.Fit
		ic.ZIndex = zIdx
		ic.Parent = row
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = 3
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Size = UDim2.new(0, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(textVal)
		lbl.TextColor3 = opts.NumColor or opts.Color or THEME.TextGold
		lbl.Font = opts.Font or Enum.Font.GothamBlack
		lbl.TextSize = opts.TextSize or 10
		lbl.ZIndex = zIdx
		lbl.Parent = row
		addTextOutline(lbl, 1.1, THEME.Outline)
		if opts.Suffix and opts.Suffix ~= "" then
			local suf = Instance.new("TextLabel")
			suf.LayoutOrder = 4
			suf.AutomaticSize = Enum.AutomaticSize.X
			suf.Size = UDim2.new(0, 0, 1, 0)
			suf.BackgroundTransparency = 1
			suf.Text = opts.Suffix
			suf.TextColor3 = opts.SuffixColor or Color3.fromRGB(255, 255, 255)
			suf.Font = opts.Font or Enum.Font.GothamBlack
			suf.TextSize = opts.TextSize or 10
			suf.ZIndex = zIdx
			suf.Parent = row
			addTextOutline(suf, 1.1, THEME.Outline)
		end
		return row, lbl
	end

	-- Helper nut nang cap 2 dong (+1 / [icon tien] 20)
	function FN.setUpgBtnCoin(face, baseLbl, isMax, stepTxt, costNum, zIdx)
		local oldBox = face:FindFirstChild("UpgCoinBox")
		if oldBox then oldBox:Destroy() end
		if isMax then
			if baseLbl then baseLbl.Text = "MAX" end
			return
		end
		if baseLbl then baseLbl.Text = "" end
		local box = Instance.new("Frame")
		box.Name = "UpgCoinBox"
		box.Size = UDim2.fromScale(1, 1)
		box.BackgroundTransparency = 1
		box.ZIndex = zIdx
		box.Parent = face
		local topL = Instance.new("TextLabel")
		topL.Size = UDim2.new(1, 0, 0, 14)
		topL.Position = UDim2.fromOffset(0, 2)
		topL.BackgroundTransparency = 1
		topL.Text = stepTxt
		topL.TextColor3 = Color3.fromRGB(255, 255, 255)
		topL.Font = Enum.Font.GothamBlack
		topL.TextSize = 10
		topL.ZIndex = zIdx
		topL.Parent = box
		addTextOutline(topL, 1.1, THEME.Outline)
		FN.setCoinInline(box, formatCompact(costNum), zIdx, {
			Size = UDim2.new(1, 0, 0, 16),
			Pos = UDim2.fromOffset(0, 15),
			IconSize = 12,
			TextSize = 10,
			NumColor = Color3.fromRGB(255, 238, 112),
			Gap = 2,
		})
	end

	UI.pmClose = makeArcadeBtn(pmBox, "X", UDim2.fromOffset(32, 30), UDim2.new(1, -40, 0, 8), Color3.fromRGB(208, 62, 68), Color3.fromRGB(148, 28, 36), 8, { TextSize = 12, ZIndex = 52, Depth = 3 })

	local pmList = Instance.new("Frame")
	pmList.Size = UDim2.new(1, -24, 1, -54)
	pmList.Position = UDim2.fromOffset(12, 46)
	pmList.BackgroundTransparency = 1
	pmList.ZIndex = 52
	pmList.Parent = pmBox
	local pmLay = Instance.new("UIListLayout")
	pmLay.Padding = UDim.new(0, 6)
	pmLay.Parent = pmList
	UI.pmList = pmList
end
SEC.buildLobby()

local function refreshLobbyStats()
	local totalStageStars = 0
	for _, stv in pairs(saveState.StageStars) do totalStageStars += (tonumber(stv) or 0) end
	if UI.lobbyStarVal then UI.lobbyStarVal.Text = tostring(totalStageStars) .. " / 84" end
	if UI.starMilestoneDot then
		local anyReady = false
		for _, goal in ipairs({15, 30, 50, 70, 84}) do
			if totalStageStars >= goal and not saveState.StarMilestones[tostring(goal)] then anyReady = true break end
		end
		UI.starMilestoneDot.Visible = anyReady
	end
	if UI.lobbyGoldVal then UI.lobbyGoldVal.Text = formatNum(saveState.Stars) end
	if UI.pmGoldVal then UI.pmGoldVal.Text = formatNum(saveState.Stars) end
	if UI.permUpgLbl then
		if UI.permIsImg then
			UI.permUpgLbl.Text = formatNum(saveState.Stars)
			UI.permUpgLbl.Visible = (saveState.Stars > 0)
		else
			UI.permUpgLbl.Text = "KỸ NĂNG (" .. formatNum(saveState.Stars) .. ")"
		end
	end
	if UI.questLbl then
		local readyQ = 0
		for _, q in ipairs(saveState.Quests) do if q.Progress >= q.Goal and not q.Claimed then readyQ += 1 end end
		if UI.qIsImg then
			UI.questLbl.Text = tostring(readyQ)
			UI.questLbl.Visible = (readyQ > 0)
		else
			UI.questLbl.Text = (readyQ > 0) and ("NHIỆM VỤ (" .. readyQ .. ")") or "NHIỆM VỤ"
		end
	end
	local todayKey = os.date("%Y-%m-%d")
	if UI.wheelBadge and UI.wheelBadge:IsA("TextLabel") then
		local freeReady = (saveState.LastFreeSpinDay ~= todayKey)
		UI.wheelBadge.Text = "FREE"
		UI.wheelBadge.Visible = freeReady
	end
	if UI.giftBadge and UI.giftBadge:IsA("TextLabel") then
		local giftReady = 0
		if saveState.LastClaimDay ~= todayKey then giftReady += 1 end
		local mins = math.floor((os.clock() - (UI.sessionStartTime or os.clock())) / 60)
		local oc = UI.onlineClaimed or {}
		if mins >= 5 and not oc[1] then giftReady += 1 end
		if mins >= 15 and not oc[2] then giftReady += 1 end
		if mins >= 30 and not oc[3] then giftReady += 1 end
		UI.giftBadge.Text = tostring(giftReady)
		UI.giftBadge.Visible = (giftReady > 0)
	end
	for j, mc in ipairs(mapCards) do
		local id = mc.Map.Id
		local uSt = math.clamp(saveState.StageUnlocked[id] or 1, 1, 7)
		mc.RecLbl.Text = mc.Map.Endless and "Chế độ Vô Tận" or ("Mở khóa: Ải " .. tostring(uSt) .. "/7")
		local ms = saveState.MapStars[id] or 0
		if mc.Stars then for si = 1, 3 do mc.Stars[si].BackgroundColor3 = (si <= ms) and THEME.TextGold or Color3.fromRGB(64, 70, 96) end end
	end
	if FN.updateMapCardSelection then FN.updateMapCardSelection(saveState.SelectedMap or 1) end
end

UI.sessionStartTime = os.clock()
UI.onlineClaimed = {}

function FN.updateMapCardSelection(selIdx)
	local idx = selIdx or saveState.SelectedMap or 1
	for j, mc in ipairs(mapCards) do
		local isSel = (j == idx)
		mc.Stroke.Color = isSel and THEME.TextGold or Color3.fromRGB(76, 86, 134)
		mc.Stroke.Thickness = isSel and 3.2 or 2.0
		if mc.Pill then
			mc.Pill.BackgroundColor3 = isSel and Color3.fromRGB(234, 170, 32) or Color3.fromRGB(36, 54, 108)
		end
		if mc.PillStroke then
			mc.PillStroke.Color = isSel and Color3.fromRGB(255, 238, 138) or Color3.fromRGB(92, 138, 224)
			mc.PillStroke.Thickness = isSel and 2.0 or 1.4
		end
		if mc.PillTxt then
			mc.PillTxt.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or THEME.TextGold
		end
	end
end
refreshLobbyStats()

-- ============================================================
-- XAY DUNG MAN CHOI (BAN CO 14x9 + BANG CHON 5 THAP + NANG CAP)
-- ============================================================
local popupBuildBtns = {}
function SEC.buildGameUI()
	-- Ban co 560x360 can giua full man hinh
	local board = Instance.new("Frame")
	board.Size = UDim2.fromOffset(COLS * CELL, ROWS * CELL)
	board.AnchorPoint = Vector2.new(0.5, 0.5)
	board.Position = UDim2.new(0.5, 0, 0.5, -20)
	board.BackgroundColor3 = Color3.fromRGB(24, 32, 48)
	board.BorderSizePixel = 0
	board.ClipsDescendants = true
	board.ZIndex = 4
	board.Parent = gamePage
	addCorner(board, 10)
	addStroke(board, Color3.fromRGB(92, 74, 168), 2.2)
	UI.board = board

	-- Bang Ky Nang ben trai ban co (tu dong gian day canh trai full man hinh)
	local leftHud = Instance.new("Frame")
	leftHud.Size = UDim2.new(0.5, -286, 0, 360)
	leftHud.AnchorPoint = Vector2.new(0, 0.5)
	leftHud.Position = UDim2.new(0, 0, 0.5, -20)
	leftHud.BackgroundColor3 = Color3.fromRGB(20, 24, 44)
	leftHud.BorderSizePixel = 0
	leftHud.ZIndex = 5
	leftHud.Parent = gamePage
	addCorner(leftHud, 10)
	addStroke(leftHud, Color3.fromRGB(78, 72, 146), 1.6)
	addGradient(leftHud, Color3.fromRGB(36, 42, 80), Color3.fromRGB(14, 16, 34), 90)
	add3DGloss(leftHud, 8, 6, 0.84)

	local lhTitle = Instance.new("TextLabel")
	lhTitle.Size = UDim2.new(1, 0, 0, 24)
	lhTitle.Position = UDim2.fromOffset(0, 6)
	lhTitle.BackgroundTransparency = 1
	lhTitle.Text = "KỸ NĂNG"
	lhTitle.TextColor3 = THEME.TextGold
	lhTitle.Font = Enum.Font.GothamBlack
	lhTitle.TextSize = 11
	addTextOutline(lhTitle, 1.4, THEME.Outline)
	lhTitle.ZIndex = 6
	lhTitle.Parent = leftHud

	-- 6 O Ky Nang & Vat Pham (tu dong chia luoi 2x3 to ro tren man hinh rong, 1x6 tren man hep)
	UI.skillSlots = {}
	local function makeSkillSlot(idx, labelTxt, priceTxt, imgKey, c1, c2)
		local yPos = 26 + (idx - 1) * 55
		local url = getMapImageAsset(imgKey)
		local btn
		if url then
			btn = Instance.new("ImageButton")
			btn.Size = UDim2.fromOffset(38, 38)
			btn.AnchorPoint = Vector2.new(0.5, 0)
			btn.Position = UDim2.new(0.5, 0, 0, yPos)
			btn.BackgroundTransparency = 1
			btn.Image = url
			btn.ScaleType = Enum.ScaleType.Fit
			btn.AutoButtonColor = false
			btn.BorderSizePixel = 0
			btn.ZIndex = 7
			btn.Parent = leftHud
		else
			btn = makeArcadeBtn(leftHud, "", UDim2.fromOffset(38, 38), UDim2.new(0.5, 0, 0, yPos), c1, c2, 8, { ZIndex = 7, Depth = 2, Stroke = 1.4 })
			btn.AnchorPoint = Vector2.new(0.5, 0)
		end
		local st = addStroke(btn, Color3.fromRGB(72, 78, 118), 1.5)
		addCorner(btn, 8)

		local costTag = Instance.new("TextLabel")
		costTag.Size = UDim2.fromOffset(30, 12)
		costTag.Position = UDim2.new(0.5, 0, 1, 0)
		costTag.AnchorPoint = Vector2.new(0.5, 1)
		costTag.BackgroundColor3 = Color3.fromRGB(14, 16, 30)
		costTag.BackgroundTransparency = 0.14
		costTag.BorderSizePixel = 0
		costTag.Text = priceTxt
		costTag.TextColor3 = THEME.TextGold
		costTag.Font = THEME.FontHead
		costTag.TextSize = 8
		costTag.ZIndex = 8
		costTag.Parent = btn
		addCorner(costTag, 4)

		local cdMask = Instance.new("TextLabel")
		cdMask.Size = UDim2.fromScale(1, 1)
		cdMask.BackgroundColor3 = Color3.fromRGB(8, 10, 22)
		cdMask.BackgroundTransparency = 0.35
		cdMask.BorderSizePixel = 0
		cdMask.Text = ""
		cdMask.TextColor3 = THEME.TextGold
		cdMask.Font = THEME.FontHead
		cdMask.TextSize = 12
		cdMask.Visible = false
		cdMask.ZIndex = 9
		cdMask.Parent = btn
		addCorner(cdMask, 8)

		local cap = Instance.new("TextLabel")
		cap.Size = UDim2.new(1, -4, 0, 14)
		cap.AnchorPoint = Vector2.new(0.5, 0)
		cap.Position = UDim2.new(0.5, 0, 0, yPos + 39)
		cap.BackgroundTransparency = 1
		cap.Text = labelTxt
		cap.TextColor3 = THEME.TextMain
		cap.Font = Enum.Font.GothamBlack
		cap.TextSize = 8
		cap.ZIndex = 7
		cap.Parent = leftHud
		addTextOutline(cap, 1.3, THEME.Outline)
		table.insert(UI.skillSlots, { idx = idx, btn = btn, cap = cap })
		return btn, cdMask, st, costTag
	end

	UI.skillBtn,   UI.skillLbl,   UI.skillSt,    UI.skillQtyLbl   = makeSkillSlot(1, "Thiên Thạch", "x0", "sk_meteor",    Color3.fromRGB(224, 96, 46),  Color3.fromRGB(154, 34, 32))
	UI.blizBtn,    UI.blizLbl,    UI.blizSt,     UI.blizQtyLbl    = makeSkillSlot(2, "Bão Tuyết",   "x0", "sk_bliz",      Color3.fromRGB(54, 178, 228), Color3.fromRGB(28, 96, 178))
	UI.voidBtn,    UI.voidLbl,    UI.voidSt,     UI.voidQtyLbl    = makeSkillSlot(3, "Hố Đen",      "x0", "sk_void",      Color3.fromRGB(168, 56, 224), Color3.fromRGB(88, 22, 148))
	local _u
	UI.spikeBtn,   _u,            UI.spikeStroke,UI.spikeQtyLbl   = makeSkillSlot(4, "Bẫy Gai",     "x0", "icon_spike",   Color3.fromRGB(142, 62, 212), Color3.fromRGB(82, 32, 148))
	UI.mineBtn,    _u,            UI.mineStroke, UI.mineQtyLbl    = makeSkillSlot(5, "Mìn Nổ",      "x0", "icon_mine",    Color3.fromRGB(214, 72, 46),  Color3.fromRGB(146, 36, 28))
	UI.goldBagBtn, _u,            UI.goldBagSt,  UI.goldBagLbl    = makeSkillSlot(6, "Túi Vàng",    "x0", "icon_goldbag", Color3.fromRGB(236, 184, 38), Color3.fromRGB(178, 108, 16))

	-- Bang Thong Ke Sat Thuong ben phai ban co (tu dong gian day canh phai full man hinh)
	local rightHud = Instance.new("Frame")
	rightHud.Size = UDim2.new(0.5, -286, 0, 360)
	rightHud.AnchorPoint = Vector2.new(1, 0.5)
	rightHud.Position = UDim2.new(1, 0, 0.5, -20)
	rightHud.BackgroundColor3 = Color3.fromRGB(20, 24, 44)
	rightHud.BorderSizePixel = 0
	rightHud.ZIndex = 5
	rightHud.Parent = gamePage
	addCorner(rightHud, 10)
	addStroke(rightHud, Color3.fromRGB(78, 72, 146), 1.6)
	addGradient(rightHud, Color3.fromRGB(36, 42, 80), Color3.fromRGB(14, 16, 34), 90)
	add3DGloss(rightHud, 8, 6, 0.84)

	local rhTitle = Instance.new("TextLabel")
	rhTitle.Size = UDim2.new(1, 0, 0, 24)
	rhTitle.Position = UDim2.fromOffset(0, 6)
	rhTitle.BackgroundTransparency = 1
	rhTitle.Text = "SÁT THƯƠNG"
	rhTitle.TextColor3 = THEME.TextCyan
	rhTitle.Font = Enum.Font.GothamBlack
	rhTitle.TextSize = 11
	rhTitle.ZIndex = 6
	rhTitle.Parent = rightHud
	addTextOutline(rhTitle, 1.3, THEME.Outline)

	local rhLine = Instance.new("Frame")
	rhLine.Size = UDim2.new(1, -16, 0, 1)
	rhLine.Position = UDim2.fromOffset(8, 30)
	rhLine.BackgroundColor3 = Color3.fromRGB(78, 86, 152)
	rhLine.BackgroundTransparency = 0.35
	rhLine.BorderSizePixel = 0
	rhLine.ZIndex = 6
	rhLine.Parent = rightHud

	local dmgListLbl = Instance.new("TextLabel")
	dmgListLbl.Size = UDim2.new(1, -12, 0, 44)
	dmgListLbl.Position = UDim2.fromOffset(6, 42)
	dmgListLbl.BackgroundTransparency = 1
	dmgListLbl.Text = "Chưa có sát thương"
	dmgListLbl.TextColor3 = THEME.TextMuted
	dmgListLbl.Font = THEME.FontBody
	dmgListLbl.TextSize = 10
	dmgListLbl.TextYAlignment = Enum.TextYAlignment.Top
	dmgListLbl.TextWrapped = true
	dmgListLbl.ZIndex = 6
	dmgListLbl.Parent = rightHud
	UI.dmgListLbl = dmgListLbl

	UI.dmgRows = {}
	local barCols = {
		Color3.fromRGB(242, 194, 52),
		Color3.fromRGB(78, 206, 238),
		Color3.fromRGB(162, 112, 246),
		Color3.fromRGB(78, 212, 122),
		Color3.fromRGB(236, 122, 82),
	}
	for rIdx = 1, 5 do
		local rBox = Instance.new("Frame")
		rBox.Size = UDim2.new(1, -12, 0, 36)
		rBox.Position = UDim2.fromOffset(6, 36 + (rIdx - 1) * 40)
		rBox.BackgroundColor3 = Color3.fromRGB(26, 32, 58)
		rBox.BackgroundTransparency = 0.25
		rBox.BorderSizePixel = 0
		rBox.Visible = false
		rBox.ZIndex = 6
		rBox.Parent = rightHud
		addCorner(rBox, 7)

		local rName = Instance.new("TextLabel")
		rName.Size = UDim2.new(0.62, -4, 0, 16)
		rName.Position = UDim2.fromOffset(6, 3)
		rName.BackgroundTransparency = 1
		rName.Text = ""
		rName.TextColor3 = THEME.TextMain
		rName.Font = THEME.FontHead
		rName.TextSize = 10
		rName.TextXAlignment = Enum.TextXAlignment.Left
		rName.TextTruncate = Enum.TextTruncate.AtEnd
		rName.ZIndex = 7
		rName.Parent = rBox

		local rVal = Instance.new("TextLabel")
		rVal.Size = UDim2.new(0.38, -6, 0, 16)
		rVal.Position = UDim2.new(0.62, 0, 0, 3)
		rVal.BackgroundTransparency = 1
		rVal.Text = "0"
		rVal.TextColor3 = barCols[rIdx]
		rVal.Font = THEME.FontHead
		rVal.TextSize = 10
		rVal.TextXAlignment = Enum.TextXAlignment.Right
		rVal.ZIndex = 7
		rVal.Parent = rBox

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -12, 0, 7)
		barBg.Position = UDim2.fromOffset(6, 23)
		barBg.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 7
		barBg.Parent = rBox
		addCorner(barBg, 4)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(0, 1)
		barFill.BackgroundColor3 = barCols[rIdx]
		barFill.BorderSizePixel = 0
		barFill.ZIndex = 8
		barFill.Parent = barBg
		addCorner(barFill, 4)

		UI.dmgRows[rIdx] = { Box = rBox, Name = rName, Val = rVal, Fill = barFill }
	end

	-- Hop Xem Truoc Dot Tiep Theo o day rightHud
	local nwBox = Instance.new("Frame")
	nwBox.Size = UDim2.new(1, -12, 0, 96)
	nwBox.Position = UDim2.new(0, 6, 1, -102)
	nwBox.BackgroundColor3 = Color3.fromRGB(18, 22, 44)
	nwBox.BorderSizePixel = 0
	nwBox.ZIndex = 6
	nwBox.Parent = rightHud
	addCorner(nwBox, 8)
	addStroke(nwBox, Color3.fromRGB(84, 78, 152), 1.3)

	local nwTitle = Instance.new("TextLabel")
	nwTitle.Size = UDim2.new(1, -8, 0, 18)
	nwTitle.Position = UDim2.fromOffset(4, 5)
	nwTitle.BackgroundTransparency = 1
	nwTitle.Text = "ĐỢT TIẾP THEO"
	nwTitle.TextColor3 = THEME.TextGold
	nwTitle.Font = Enum.Font.GothamBlack
	nwTitle.TextSize = 9
	nwTitle.ZIndex = 7
	nwTitle.Parent = nwBox

	local nwBody = Instance.new("TextLabel")
	nwBody.Size = UDim2.new(1, -10, 1, -26)
	nwBody.Position = UDim2.fromOffset(5, 24)
	nwBody.BackgroundTransparency = 1
	nwBody.Text = "Sẵn sàng..."
	nwBody.TextColor3 = Color3.fromRGB(196, 210, 238)
	nwBody.Font = THEME.FontBody
	nwBody.TextSize = 9
	nwBody.TextYAlignment = Enum.TextYAlignment.Top
	nwBody.TextWrapped = true
	nwBody.ZIndex = 7
	nwBody.Parent = nwBox
	UI.rightNextWaveLbl = nwBody

	function FN.layoutSideHuds(fW)
		local w = fW or UI.fullW or BASE_W
		local sideW = math.floor(w * 0.5) - 286
		if not UI.skillSlots then return end
		if sideW >= 124 then
			-- 2 cot x 3 hang can doi, icon 48x48 de bam
			for _, sl in ipairs(UI.skillSlots) do
				local col = (sl.idx - 1) % 2
				local row = math.floor((sl.idx - 1) / 2)
				local xScale = (col == 0) and 0.27 or 0.73
				local yPos = 38 + row * 104
				sl.btn.Size = UDim2.fromOffset(50, 50)
				sl.btn.Position = UDim2.new(xScale, 0, 0, yPos)
				sl.cap.Size = UDim2.new(0.48, 0, 0, 16)
				sl.cap.Position = UDim2.new(xScale, 0, 0, yPos + 53)
				sl.cap.TextSize = 9
			end
		else
			-- 1 cot x 6 hang gon cho man hep
			for _, sl in ipairs(UI.skillSlots) do
				local yPos = 26 + (sl.idx - 1) * 55
				sl.btn.Size = UDim2.fromOffset(38, 38)
				sl.btn.Position = UDim2.new(0.5, 0, 0, yPos)
				sl.cap.Size = UDim2.new(1, -4, 0, 13)
				sl.cap.Position = UDim2.new(0.5, 0, 0, yPos + 39)
				sl.cap.TextSize = 7
			end
		end
	end
	FN.layoutSideHuds(UI.fullW)

	local tileLayer = Instance.new("Frame")
	tileLayer.Size = UDim2.fromScale(1, 1)
	tileLayer.BackgroundTransparency = 1
	tileLayer.ZIndex = 5
	tileLayer.Parent = board
	UI.tileLayer = tileLayer

	local trapLayer = Instance.new("Frame")
	trapLayer.Size = UDim2.fromScale(1, 1)
	trapLayer.BackgroundTransparency = 1
	trapLayer.ZIndex = 8
	trapLayer.Parent = board
	UI.trapLayer = trapLayer

	-- Khung vien vang danh dau o dat dang chon de xay thap
	local tileMarker = Instance.new("Frame")
	tileMarker.Size = UDim2.fromOffset(CELL - 2, CELL - 2)
	tileMarker.AnchorPoint = Vector2.new(0.5, 0.5)
	tileMarker.BackgroundColor3 = THEME.TextGold
	tileMarker.BackgroundTransparency = 0.78
	tileMarker.BorderSizePixel = 0
	tileMarker.Visible = false
	tileMarker.ZIndex = 9
	tileMarker.Parent = board
	addCorner(tileMarker, 6)
	addStroke(tileMarker, THEME.TextGold, 2.2)
	UI.tileMarker = tileMarker

	local rangeRing = Instance.new("Frame")
	rangeRing.AnchorPoint = Vector2.new(0.5, 0.5)
	rangeRing.BackgroundColor3 = Color3.fromRGB(96, 192, 224)
	rangeRing.BackgroundTransparency = 0.84
	rangeRing.BorderSizePixel = 0
	rangeRing.Visible = false
	rangeRing.ZIndex = 8
	rangeRing.Parent = board
	addCorner(rangeRing, 999)
	UI.rangeStroke = addStroke(rangeRing, Color3.fromRGB(118, 212, 232), 1.6)
	UI.rangeRing = rangeRing

	local towerLayer = Instance.new("Frame")
	towerLayer.Size = UDim2.fromScale(1, 1)
	towerLayer.BackgroundTransparency = 1
	towerLayer.ZIndex = 10
	towerLayer.Parent = board
	UI.towerLayer = towerLayer

	local enemyLayer = Instance.new("Frame")
	enemyLayer.Size = UDim2.fromScale(1, 1)
	enemyLayer.BackgroundTransparency = 1
	enemyLayer.ZIndex = 14
	enemyLayer.Parent = board
	UI.enemyLayer = enemyLayer

	local fxLayer = Instance.new("Frame")
	fxLayer.Size = UDim2.fromScale(1, 1)
	fxLayer.BackgroundTransparency = 1
	fxLayer.ZIndex = 22
	fxLayer.Parent = board
	UI.fxLayer = fxLayer

	-- POPUP CHON 5 TOA THAP KHI BAM VAO VUNG DAT TRONG
	local buildPopup = Instance.new("Frame")
	buildPopup.Size = UDim2.fromOffset(312, 148)
	buildPopup.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
	buildPopup.BorderSizePixel = 0
	buildPopup.Visible = false
	buildPopup.ZIndex = 34
	buildPopup.Parent = board
	addCorner(buildPopup, 12)
	addStroke(buildPopup, THEME.TextGold, 2.2)
	addGradient(buildPopup, Color3.fromRGB(34, 38, 72), Color3.fromRGB(18, 20, 40), 90)
	UI.buildPopup = buildPopup

	local bpTitle = Instance.new("TextLabel")
	bpTitle.Size = UDim2.new(1, -28, 0, 16)
	bpTitle.Position = UDim2.fromOffset(8, 3)
	bpTitle.BackgroundTransparency = 1
	bpTitle.Text = "CHỌN THÁP ĐỂ XÂY"
	bpTitle.TextColor3 = THEME.TextGold
	bpTitle.Font = THEME.FontHead
	bpTitle.TextSize = 10
	bpTitle.TextXAlignment = Enum.TextXAlignment.Left
	bpTitle.ZIndex = 35
	bpTitle.Parent = buildPopup
	UI.bpTitle = bpTitle

	local bpClose = makeArcadeBtn(
		buildPopup, "X",
		UDim2.fromOffset(20, 18), UDim2.new(1, -24, 0, 2),
		Color3.fromRGB(204, 62, 68), Color3.fromRGB(142, 28, 36), 6,
		{ TextSize = 10, ZIndex = 35, Depth = 2, Stroke = 1.4 }
	)
	UI.bpClose = bpClose

	for i, td in ipairs(TOWERS) do
		local bCol = (i - 1) % 5
		local bRow = math.floor((i - 1) / 5)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(56, 58)
		b.Position = UDim2.fromOffset(8 + bCol * 60, 22 + bRow * 62)
		b.BackgroundColor3 = Color3.fromRGB(28, 34, 62)
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.ZIndex = 35
		b.Parent = buildPopup
		addCorner(b, 8)
		local st = addStroke(b, Color3.fromRGB(78, 92, 146), 1.6)

		local iconBox = Instance.new("Frame")
		iconBox.Size = UDim2.fromOffset(30, 30)
		iconBox.Position = UDim2.new(0.5, 0, 0, 17)
		iconBox.AnchorPoint = Vector2.new(0.5, 0.5)
		iconBox.BackgroundTransparency = 1
		iconBox.ZIndex = 36
		iconBox.Parent = b
		GFX.buildTowerSprite(iconBox, td, 26, 36)

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -2, 0, 13)
		nm.Position = UDim2.fromOffset(1, 32)
		nm.BackgroundTransparency = 1
		nm.Text = td.Name
		nm.TextColor3 = THEME.TextMain
		nm.Font = THEME.FontHead
		nm.TextSize = 8
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.ZIndex = 36
		nm.Parent = b

		local pr = Instance.new("TextLabel")
		pr.Size = UDim2.new(1, -2, 0, 13)
		pr.Position = UDim2.fromOffset(1, 45)
		pr.BackgroundTransparency = 1
		pr.Text = tostring(td.Cost)
		pr.TextColor3 = THEME.TextGold
		pr.Font = THEME.FontHead
		pr.TextSize = 10
		pr.ZIndex = 36
		pr.Parent = b

		popupBuildBtns[i] = { Btn = b, Stroke = st, PriceLbl = pr, Def = td }
	end

	-- POPUP NANG CAP + NHANH TIEN HOA CAP 3 + MUC TIEU + BAN THAP
	local upgradePopup = Instance.new("Frame")
	upgradePopup.Size = UDim2.fromOffset(308, 134)
	upgradePopup.BackgroundColor3 = Color3.fromRGB(20, 24, 46)
	upgradePopup.BorderSizePixel = 0
	upgradePopup.Visible = false
	upgradePopup.ZIndex = 34
	upgradePopup.Parent = board
	addCorner(upgradePopup, 12)
	addStroke(upgradePopup, THEME.TextCyan, 2.2)
	addGradient(upgradePopup, Color3.fromRGB(34, 38, 72), Color3.fromRGB(18, 20, 40), 90)
	UI.upgradePopup = upgradePopup

	local upTitle = Instance.new("TextLabel")
	upTitle.Size = UDim2.new(1, -30, 0, 18)
	upTitle.Position = UDim2.fromOffset(8, 4)
	upTitle.BackgroundTransparency = 1
	upTitle.Text = "Cung Thủ Cấp 1"
	upTitle.TextColor3 = THEME.TextGold
	upTitle.Font = THEME.FontHead
	upTitle.TextSize = 11
	upTitle.TextXAlignment = Enum.TextXAlignment.Left
	upTitle.ZIndex = 35
	upTitle.Parent = upgradePopup
	UI.upTitle = upTitle

	local upStats = Instance.new("TextLabel")
	upStats.Size = UDim2.new(1, -16, 0, 14)
	upStats.Position = UDim2.fromOffset(8, 21)
	upStats.BackgroundTransparency = 1
	upStats.Text = "ST: 22  •  Tầm: 128"
	upStats.TextColor3 = THEME.TextMuted
	upStats.Font = THEME.FontBody
	upStats.TextSize = 10
	upStats.TextXAlignment = Enum.TextXAlignment.Left
	upStats.ZIndex = 35
	upStats.Parent = upgradePopup
	UI.upStats = upStats

	local upPreview = Instance.new("TextLabel")
	upPreview.Size = UDim2.new(1, -16, 0, 14)
	upPreview.Position = UDim2.fromOffset(8, 35)
	upPreview.BackgroundTransparency = 1
	upPreview.Text = ""
	upPreview.TextColor3 = THEME.TextCyan
	upPreview.Font = THEME.FontHead
	upPreview.TextSize = 9
	upPreview.TextXAlignment = Enum.TextXAlignment.Left
	upPreview.ZIndex = 35
	upPreview.Parent = upgradePopup
	UI.upPreview = upPreview

	local upClose = makeArcadeBtn(
		upgradePopup, "X",
		UDim2.fromOffset(20, 18), UDim2.new(1, -24, 0, 3),
		Color3.fromRGB(204, 62, 68), Color3.fromRGB(142, 28, 36), 6,
		{ TextSize = 10, ZIndex = 35, Depth = 2, Stroke = 1.4 }
	)
	UI.upClose = upClose

	-- Nut cam co linh gon dep ngay duoi nut X (chi hien khi chon Thap Goi Linh)
	local rallyBtn, rallyLbl = makeArcadeBtn(
		upgradePopup, "CỜ LÍNH",
		UDim2.fromOffset(58, 19), UDim2.new(1, -62, 0, 23),
		Color3.fromRGB(224, 64, 58), Color3.fromRGB(154, 28, 34), 6,
		{ TextSize = 9, ZIndex = 36, Depth = 2, Stroke = 1.3 }
	)
	rallyBtn.Visible = false
	UI.rallyBtn = rallyBtn
	UI.rallyLbl = rallyLbl

	local upgBtn, upgLbl, upgFace = makeArcadeBtn(
		upgradePopup, "NÂNG CẤP",
		UDim2.fromOffset(292, 34), UDim2.fromOffset(8, 52),
		Color3.fromRGB(64, 188, 96), Color3.fromRGB(28, 132, 58), 8,
		{ TextSize = 9, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	UI.upgBtn = upgBtn
	UI.upgLbl = upgLbl
	UI.upgFace = upgFace

	local upg5Btn, upg5Lbl, upg5Face = makeArcadeBtn(
		upgradePopup, "x5",
		UDim2.fromOffset(70, 34), UDim2.fromOffset(82, 52),
		Color3.fromRGB(58, 198, 94), Color3.fromRGB(24, 134, 56), 8,
		{ TextSize = 9, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 35, Depth = 3, Stroke = 1.4 }
	)
	upg5Btn.Visible = false
	UI.upg5Btn = upg5Btn
	UI.upg5Lbl = upg5Lbl
	UI.upg5Face = upg5Face

	local upg10Btn, upg10Lbl, upg10Face = makeArcadeBtn(
		upgradePopup, "x10",
		UDim2.fromOffset(70, 34), UDim2.fromOffset(156, 52),
		Color3.fromRGB(58, 198, 94), Color3.fromRGB(24, 134, 56), 8,
		{ TextSize = 9, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 35, Depth = 3, Stroke = 1.4 }
	)
	upg10Btn.Visible = false
	UI.upg10Btn = upg10Btn
	UI.upg10Lbl = upg10Lbl
	UI.upg10Face = upg10Face

	local upgMaxBtn, upgMaxLbl, upgMaxFace = makeArcadeBtn(
		upgradePopup, "MAX",
		UDim2.fromOffset(70, 34), UDim2.fromOffset(230, 52),
		Color3.fromRGB(234, 166, 36), Color3.fromRGB(168, 102, 18), 8,
		{ TextSize = 9, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 35, Depth = 3, Stroke = 1.4 }
	)
	upgMaxBtn.Visible = false
	UI.upgMaxBtn = upgMaxBtn
	UI.upgMaxLbl = upgMaxLbl
	UI.upgMaxFace = upgMaxFace

	-- 2 nhanh tien hoa khi nang tu Cap 2 len Cap 3
	local evoABtn, evoALbl, evoAFace = makeArcadeBtn(
		upgradePopup, "HỦY DIỆT",
		UDim2.fromOffset(142, 34), UDim2.fromOffset(8, 52),
		Color3.fromRGB(214, 96, 48), Color3.fromRGB(154, 42, 32), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	evoABtn.Visible = false
	UI.evoABtn = evoABtn
	UI.evoALbl = evoALbl
	UI.evoAFace = evoAFace

	local evoBBtn, evoBLbl, evoBFace = makeArcadeBtn(
		upgradePopup, "SIÊU TỐC",
		UDim2.fromOffset(142, 34), UDim2.fromOffset(158, 52),
		Color3.fromRGB(54, 152, 218), Color3.fromRGB(30, 88, 174), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	evoBBtn.Visible = false
	UI.evoBBtn = evoBBtn
	UI.evoBLbl = evoBLbl
	UI.evoBFace = evoBFace

	local targetBtn, targetLbl = makeArcadeBtn(
		upgradePopup, "Mục tiêu: Xa nhất",
		UDim2.fromOffset(168, 30), UDim2.fromOffset(8, 94),
		Color3.fromRGB(108, 74, 186), Color3.fromRGB(66, 38, 134), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	UI.targetBtn = targetBtn
	UI.targetLbl = targetLbl

	local sellBtn, sellLbl = makeArcadeBtn(
		upgradePopup, "BÁN",
		UDim2.fromOffset(118, 30), UDim2.fromOffset(182, 94),
		Color3.fromRGB(206, 72, 76), Color3.fromRGB(146, 34, 42), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	UI.sellBtn = sellBtn
	UI.sellLbl = sellLbl

	-- Thanh mau Boss lon tren cung ban co (hien khi Boss xuat hien)
	local bossBarBg = Instance.new("Frame")
	bossBarBg.Size = UDim2.fromOffset(320, 26)
	bossBarBg.Position = UDim2.new(0.5, 0, 0, 8)
	bossBarBg.AnchorPoint = Vector2.new(0.5, 0)
	bossBarBg.BackgroundColor3 = Color3.fromRGB(22, 16, 34)
	bossBarBg.BorderSizePixel = 0
	bossBarBg.Visible = false
	bossBarBg.ZIndex = 36
	bossBarBg.Parent = board
	addCorner(bossBarBg, 8)
	addStroke(bossBarBg, THEME.TextGold, 2)
	UI.bossBarBg = bossBarBg

	local bossBarFill = Instance.new("Frame")
	bossBarFill.Size = UDim2.fromScale(1, 1)
	bossBarFill.BackgroundColor3 = Color3.fromRGB(204, 46, 74)
	bossBarFill.BorderSizePixel = 0
	bossBarFill.ZIndex = 37
	bossBarFill.Parent = bossBarBg
	addCorner(bossBarFill, 8)
	addGradient(bossBarFill, Color3.fromRGB(228, 62, 92), Color3.fromRGB(142, 22, 54), 90)
	UI.bossBarFill = bossBarFill

	local bossBarLbl = Instance.new("TextLabel")
	bossBarLbl.Size = UDim2.fromScale(1, 1)
	bossBarLbl.BackgroundTransparency = 1
	bossBarLbl.Text = "BOSS"
	bossBarLbl.TextColor3 = THEME.TextMain
	bossBarLbl.Font = THEME.FontHead
	bossBarLbl.TextSize = 11
	bossBarLbl.ZIndex = 38
	bossBarLbl.Parent = bossBarBg
	addTextOutline(bossBarLbl, 1.5, THEME.Outline)
	UI.bossBarLbl = bossBarLbl

	-- Thanh duoi full chieu ngang: Huong dan + Tu goi + Goi Dot
	local botBar = Instance.new("Frame")
	botBar.Size = UDim2.new(1, 0, 0, 38)
	botBar.Position = UDim2.new(0, 0, 1, -40)
	botBar.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
	botBar.BorderSizePixel = 0
	botBar.ZIndex = 6
	botBar.Parent = gamePage
	addCorner(botBar, 10)
	addStroke(botBar, Color3.fromRGB(92, 82, 168), 1.8)
	addGradient(botBar, Color3.fromRGB(34, 38, 72), Color3.fromRGB(16, 18, 36), 90)
	add3DGloss(botBar, 8, 7, 0.84)

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, -568, 0, 36)
	infoLbl.Position = UDim2.fromOffset(190, 1)
	infoLbl.BackgroundTransparency = 1
	infoLbl.Text = "Chạm ô cỏ để xây tháp  •  Chạm tháp để nâng cấp"
	infoLbl.TextColor3 = Color3.fromRGB(188, 208, 240)
	infoLbl.Font = THEME.FontBody
	infoLbl.TextSize = 11
	infoLbl.TextXAlignment = Enum.TextXAlignment.Center
	infoLbl.TextTruncate = Enum.TextTruncate.AtEnd
	infoLbl.ZIndex = 7
	infoLbl.Visible = true
	infoLbl.Parent = botBar
	UI.botInfoLbl = infoLbl
	UI.trapLbl = { Text = "BẪY: TẮT" }

	local quickBuildBtn, quickBuildLbl, quickBuildFace = makeArcadeBtn(
		botBar, "XÂY NHANH: TẮT",
		UDim2.fromOffset(176, 30), UDim2.fromOffset(6, 4),
		Color3.fromRGB(64, 74, 114), Color3.fromRGB(40, 46, 76), 8,
		{ TextSize = 10, ZIndex = 8, Depth = 3, Stroke = 1.5 }
	)
	UI.quickBuildBtn = quickBuildBtn
	UI.quickBuildLbl = quickBuildLbl
	UI.quickBuildFace = quickBuildFace

	local nextWarnTag = Instance.new("TextLabel")
	nextWarnTag.Size = UDim2.fromOffset(84, 24)
	nextWarnTag.Position = UDim2.new(1, -372, 0, 7)
	nextWarnTag.BackgroundColor3 = Color3.fromRGB(186, 38, 52)
	nextWarnTag.BorderSizePixel = 0
	nextWarnTag.Text = "BOSS!"
	nextWarnTag.TextColor3 = THEME.TextGold
	nextWarnTag.Font = Enum.Font.GothamBlack
	nextWarnTag.TextSize = 10
	nextWarnTag.Visible = false
	nextWarnTag.ZIndex = 8
	nextWarnTag.Parent = botBar
	addCorner(nextWarnTag, 7)
	addStroke(nextWarnTag, THEME.TextGold, 1.4)
	UI.nextWarnTag = nextWarnTag

	local autoBtn, autoLbl = makeArcadeBtn(
		botBar, "TỰ GỌI: TẮT",
		UDim2.fromOffset(132, 30), UDim2.new(1, -280, 0, 4),
		Color3.fromRGB(78, 86, 122), Color3.fromRGB(48, 54, 82), 8,
		{ TextSize = 10, ZIndex = 8, Depth = 3, Stroke = 1.5 }
	)
	UI.autoBtn = autoBtn
	UI.autoLbl = autoLbl

	local waveBtn, waveBtnLbl, waveFace = makeArcadeBtn(
		botBar, "GỌI ĐỢT 1",
		UDim2.fromOffset(136, 30), UDim2.new(1, -142, 0, 4),
		Color3.fromRGB(64, 194, 88), Color3.fromRGB(28, 134, 54), 8,
		{ TextSize = 11, ZIndex = 8, Depth = 3, Stroke = 1.5, LabelPos = UDim2.fromOffset(10, 0), LabelSize = UDim2.new(1, -14, 1, 0) }
	)
	GFX.makeIcon(waveFace, "play", 16, UDim2.new(0, 15, 0.5, 0), Vector2.new(0.5, 0.5), 11)
	UI.waveBtn = waveBtn
	UI.waveBtnLbl = waveBtnLbl
	UI.waveFace = waveFace

	-- Bieu ngu canh bao Boss xuat hien
	local bossWarn = Instance.new("Frame")
	bossWarn.Size = UDim2.fromOffset(420, 34)
	bossWarn.Position = UDim2.new(0.5, 0, 0, 42)
	bossWarn.AnchorPoint = Vector2.new(0.5, 0)
	bossWarn.BackgroundColor3 = Color3.fromRGB(148, 24, 42)
	bossWarn.BorderSizePixel = 0
	bossWarn.Visible = false
	bossWarn.ZIndex = 39
	bossWarn.Parent = board
	addCorner(bossWarn, 9)
	addStroke(bossWarn, THEME.TextGold, 2.2)
	addGradient(bossWarn, Color3.fromRGB(196, 36, 58), Color3.fromRGB(112, 16, 32), 90)
	UI.bossWarn = bossWarn

	local bossWarnLbl = Instance.new("TextLabel")
	bossWarnLbl.Size = UDim2.fromScale(1, 1)
	bossWarnLbl.BackgroundTransparency = 1
	bossWarnLbl.Text = "CẢNH BÁO BOSS ĐANG TIẾN VÀO!"
	bossWarnLbl.TextColor3 = THEME.TextGold
	bossWarnLbl.Font = THEME.FontHead
	bossWarnLbl.TextSize = 13
	bossWarnLbl.ZIndex = 40
	bossWarnLbl.Parent = bossWarn
	addTextOutline(bossWarnLbl, 1.8, THEME.Outline)
	UI.bossWarnLbl = bossWarnLbl

	-- Bang Ket Thuc (Thang / Thua) co bieu do sat thuong + nut Choi Lai Ngay
	local endCard = Instance.new("Frame")
	endCard.Size = UDim2.fromOffset(376, 286)
	endCard.Position = UDim2.fromScale(0.5, 0.5)
	endCard.AnchorPoint = Vector2.new(0.5, 0.5)
	endCard.BackgroundColor3 = Color3.fromRGB(20, 24, 44)
	endCard.BorderSizePixel = 0
	endCard.Visible = false
	endCard.ZIndex = 45
	endCard.Parent = board
	addCorner(endCard, 14)
	UI.endStroke = addStroke(endCard, THEME.TextGold, 2.6)
	addGradient(endCard, Color3.fromRGB(32, 38, 72), Color3.fromRGB(14, 16, 34), 95)
	add3DGloss(endCard, 12, 46, 0.84)
	UI.endCard = endCard

	local endTitle = Instance.new("TextLabel")
	endTitle.Size = UDim2.new(1, 0, 0, 30)
	endTitle.Position = UDim2.fromOffset(0, 10)
	endTitle.BackgroundTransparency = 1
	endTitle.Text = "CHIẾN THẮNG!"
	endTitle.TextColor3 = THEME.TextGold
	endTitle.Font = THEME.FontHead
	endTitle.TextSize = 19
	endTitle.ZIndex = 46
	endTitle.Parent = endCard
	addTextOutline(endTitle, 2, THEME.Outline)
	UI.endTitle = endTitle

	local endDesc = Instance.new("TextLabel")
	endDesc.Size = UDim2.new(1, -24, 0, 38)
	endDesc.Position = UDim2.fromOffset(12, 42)
	endDesc.BackgroundTransparency = 1
	endDesc.Text = ""
	endDesc.TextColor3 = THEME.TextMain
	endDesc.Font = THEME.FontBody
	endDesc.TextSize = 12
	endDesc.TextWrapped = true
	endDesc.ZIndex = 46
	endDesc.Parent = endCard
	UI.endDesc = endDesc

	local endChartBox = Instance.new("Frame")
	endChartBox.Size = UDim2.new(1, -28, 0, 134)
	endChartBox.Position = UDim2.fromOffset(14, 86)
	endChartBox.BackgroundColor3 = Color3.fromRGB(14, 18, 34)
	endChartBox.BorderSizePixel = 0
	endChartBox.ZIndex = 46
	endChartBox.Parent = endCard
	addCorner(endChartBox, 9)
	addStroke(endChartBox, Color3.fromRGB(64, 72, 118), 1.4)
	UI.endChartBox = endChartBox

	local rb, rlbl = makeArcadeBtn(endCard, "CHƠI LẠI", UDim2.fromOffset(162, 40), UDim2.fromOffset(18, 233), Color3.fromRGB(42, 168, 238), Color3.fromRGB(18, 92, 196), 10, { TextSize = 14, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 47, Depth = 4 })
	UI.endReplayBtn = rb
	UI.endReplayLbl = rlbl
	UI.endReplayIsImg = false
	UI.endHomeBtn = makeArcadeBtn(endCard, "THOÁT", UDim2.fromOffset(162, 40), UDim2.fromOffset(196, 233), Color3.fromRGB(224, 58, 66), Color3.fromRGB(158, 24, 34), 10, { TextSize = 14, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 47, Depth = 4 })
end
SEC.buildGameUI()

-- ============================================================
-- LOGIC GAME THU THANH 2D + HOAT ANH CHIEN DAU
-- ============================================================
local TD = {
	active = false,
	paused = false,
	over = false,
	speedMult = 1,
	map = MAPS[1],
	gold = 240,
	lives = 20,
	maxLives = 20,
	wave = 0,
	kills = 0,
	waveSpawning = false,
	spawnQueue = {},
	spawnTimer = 0,
	skillCd = 0,
	blizCd = 0,
	healCd = 0,
	dmgByTower = {},
	pendingCell = nil,
	selectedTower = nil,
	pathCells = {},
	pathPoints = {},
	towers = {},
	enemies = {},
	projectiles = {},
	obstacles = {},
	traps = {},
	trapMode = "none",
	autoWave = false,
	autoTimer = 0,
	shakeTime = 0,
	quickBuildOn = false,
	lastTowerIdx = 1,
	lastWaveCallAt = 0,
}

local function addQuestProg(qId, amt)
	for _, q in ipairs(saveState.Quests) do
		if (q.Track or q.Id) == qId and not q.Claimed then
			q.Progress = math.min(q.Goal, q.Progress + amt)
		end
	end
end

local function cellCenter(gx, gy)
	return (gx - 0.5) * CELL, (gy - 0.5) * CELL
end

local function canSpawnFx(priority)
	local cap = saveState.LowFx and 4 or 14
	if (TD.speedMult or 1) >= 4 or #TD.enemies >= 22 then
		cap = math.min(cap, saveState.LowFx and 3 or 6)
	end
	if priority then cap += 3 end
	if (TD.fxCount or 0) >= cap then return false end
	TD.fxCount = (TD.fxCount or 0) + 1
	return true
end

local function releaseFx(inst)
	TD.fxCount = math.max(0, (TD.fxCount or 1) - 1)
	if inst and inst.Parent then inst:Destroy() end
end

local function spawnFloatingText(x, y, text, col)
	if saveState.LowFx or not canSpawnFx(true) then return end
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromOffset(80, 18)
	lbl.Position = UDim2.fromOffset(x, y - 10)
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = col or THEME.TextGold
	lbl.TextStrokeTransparency = 0.25
	lbl.TextStrokeColor3 = THEME.Outline
	lbl.Font = THEME.FontHead
	lbl.TextSize = 11
	lbl.ZIndex = 28
	lbl.Parent = UI.fxLayer
	local tw = TweenService:Create(lbl, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(x, y - 30),
		TextTransparency = 1,
		TextStrokeTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(lbl) end)
end

local function spawnDmgNumber(x, y, dmg, isCrit)
	if saveState.LowFx or saveState.HideDmgNum or not canSpawnFx(isCrit) then return end
	local jx = math.random(-10, 10)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromOffset(isCrit and 74 or 52, 16)
	lbl.Position = UDim2.fromOffset(x + jx, y - 10)
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = isCrit and ("CRIT -" .. formatNum(dmg)) or ("-" .. formatNum(dmg))
	lbl.TextColor3 = isCrit and Color3.fromRGB(238, 198, 54) or Color3.fromRGB(218, 224, 236)
	lbl.TextStrokeTransparency = 0.25
	lbl.TextStrokeColor3 = THEME.Outline
	lbl.Font = THEME.FontHead
	lbl.TextSize = isCrit and 12 or 10
	lbl.ZIndex = 29
	lbl.Parent = UI.fxLayer
	local tw = TweenService:Create(lbl, TweenInfo.new(isCrit and 0.52 or 0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(x + jx, y - (isCrit and 30 or 22)),
		TextTransparency = 1,
		TextStrokeTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(lbl) end)
end

local function spawnWeatherParticle(mp)
	if saveState.LowFx or not mp or not canSpawnFx(false) then return end
	local p = Instance.new("Frame")
	local boardW, boardH = COLS * CELL, ROWS * CELL
	local sx, sy, ex, ey, col, sz, dur
	if mp.Id == "desert" then
		sx, sy = math.random(12, boardW - 12), boardH - 6
		ex, ey = sx + math.random(-34, 34), sy - math.random(90, 160)
		col, sz, dur = Color3.fromRGB(232, 128, 48), math.random(3, 5), 2.0
	elseif mp.Id == "citadel" then
		sx, sy = math.random(12, boardW - 12), math.random(12, boardH - 12)
		ex, ey = sx + math.random(-40, 40), sy - math.random(24, 54)
		col, sz, dur = Color3.fromRGB(168, 112, 226), math.random(4, 6), 2.4
	elseif mp.BossArena then
		sx, sy = math.random(12, boardW - 12), boardH - 6
		ex, ey = sx + math.random(-44, 44), sy - math.random(100, 180)
		col, sz, dur = Color3.fromRGB(224, 68, 62), math.random(3, 5), 1.9
	elseif mp.Endless then
		sx, sy = math.random(12, boardW - 12), 6
		ex, ey = sx + math.random(-28, 28), sy + math.random(90, 160)
		col, sz, dur = Color3.fromRGB(112, 206, 232), math.random(3, 5), 2.2
	else
		sx, sy = math.random(12, boardW - 12), 6
		ex, ey = sx + math.random(28, 66), sy + math.random(90, 150)
		col, sz, dur = Color3.fromRGB(108, 198, 92), math.random(4, 6), 2.3
	end
	p.Size = UDim2.fromOffset(sz, sz)
	p.Position = UDim2.fromOffset(sx, sy)
	p.BackgroundColor3 = col
	p.BackgroundTransparency = 0.28
	p.BorderSizePixel = 0
	p.ZIndex = 23
	p.Parent = UI.fxLayer
	addCorner(p, 99)
	local tw = TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(ex, ey),
		BackgroundTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(p) end)
end

local function spawnCastleSmoke(x, y)
	if saveState.LowFx or not canSpawnFx(false) then return end
	local s = Instance.new("Frame")
	s.Size = UDim2.fromOffset(8, 8)
	s.Position = UDim2.fromOffset(x + math.random(-10, 10), y + math.random(-8, 4))
	s.AnchorPoint = Vector2.new(0.5, 0.5)
	s.BackgroundColor3 = (math.random(1, 3) == 1) and Color3.fromRGB(218, 88, 44) or Color3.fromRGB(82, 86, 102)
	s.BackgroundTransparency = 0.25
	s.BorderSizePixel = 0
	s.ZIndex = 25
	s.Parent = UI.fxLayer
	addCorner(s, 99)
	local tw = TweenService:Create(s, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(x + math.random(-16, 16), y - 28),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(s) end)
end

local function showBossWarning(bossName)
	if not UI.bossWarn then return end
	UI.bossWarnLbl.Text = "CẢNH BÁO BOSS: " .. tostring(bossName) .. " ĐANG TIẾN VÀO!"
	UI.bossWarn.Visible = true
	UI.bossWarn.BackgroundTransparency = 0.1
	TD.bossWarnSeq = (TD.bossWarnSeq or 0) + 1
	local seq = TD.bossWarnSeq
	task.delay(2.5, function()
		if TD.bossWarnSeq == seq and UI.bossWarn then
			UI.bossWarn.Visible = false
		end
	end)
end

local function updateTowerVisual(t)
	if not t or not t.Node or not t.Node.Parent then return end
	if not t.EvoRing then
		local er = Instance.new("Frame")
		er.Size = UDim2.fromOffset(CELL - 2, CELL - 2)
		er.Position = UDim2.fromScale(0.5, 0.5)
		er.AnchorPoint = Vector2.new(0.5, 0.5)
		er.BackgroundTransparency = 1
		er.ZIndex = 10
		er.Parent = t.Node
		addCorner(er, 99)
		t.EvoStroke = addStroke(er, THEME.TextGold, 1.8)
		t.EvoRing = er
	end
	if t.Level == 2 then
		t.EvoRing.Visible = true
		t.EvoStroke.Color = Color3.fromRGB(162, 186, 218)
		t.EvoStroke.Thickness = 1.8
		t.LvTag.TextColor3 = Color3.fromRGB(204, 216, 232)
	elseif t.Level == 3 then
		t.EvoRing.Visible = true
		if t.Branch == "Hủy Diệt" or t.Branch == "Chiến Binh" then
			t.EvoStroke.Color = Color3.fromRGB(224, 82, 58)
			t.EvoStroke.Thickness = 2.4
			t.LvTag.TextColor3 = Color3.fromRGB(232, 108, 76)
			if t.Barrel then t.Barrel.BackgroundColor3 = Color3.fromRGB(224, 96, 56) end
		elseif t.Branch == "Siêu Tốc" or t.Branch == "Bảo Vệ" then
			t.EvoStroke.Color = THEME.TextCyan
			t.EvoStroke.Thickness = 2.4
			t.LvTag.TextColor3 = THEME.TextCyan
			if t.Barrel then t.Barrel.BackgroundColor3 = Color3.fromRGB(82, 206, 232) end
		else
			t.EvoStroke.Color = THEME.TextGold
			t.EvoStroke.Thickness = 2.2
		end
	elseif t.Level >= 4 then
		t.EvoRing.Visible = true
		if t.Branch == "Hủy Diệt" then
			t.EvoRing.BackgroundColor3 = Color3.fromRGB(236, 58, 52)
			t.EvoRing.BackgroundTransparency = 0.78
			t.EvoStroke.Color = Color3.fromRGB(242, 74, 62)
			t.EvoStroke.Thickness = 2.8
			t.LvTag.TextColor3 = Color3.fromRGB(246, 118, 86)
			if t.Barrel then t.Barrel.BackgroundColor3 = Color3.fromRGB(224, 82, 52) end
		elseif t.Branch == "Siêu Tốc" then
			t.EvoRing.BackgroundColor3 = Color3.fromRGB(52, 214, 242)
			t.EvoRing.BackgroundTransparency = 0.78
			t.EvoStroke.Color = THEME.TextCyan
			t.EvoStroke.Thickness = 2.8
			t.LvTag.TextColor3 = THEME.TextCyan
			if t.Barrel then t.Barrel.BackgroundColor3 = Color3.fromRGB(82, 214, 242) end
		else
			t.EvoStroke.Color = (t.Level >= 6) and Color3.fromRGB(214, 92, 232) or THEME.TextGold
			t.EvoStroke.Thickness = 2.8
			t.LvTag.TextColor3 = THEME.TextGold
		end
		if not t.CrownDot then
			local cr = Instance.new("Frame")
			cr.Size = UDim2.fromOffset(8, 8)
			cr.Position = UDim2.new(0.5, 0, 0, 2)
			cr.AnchorPoint = Vector2.new(0.5, 0)
			cr.BackgroundColor3 = THEME.TextGold
			cr.BorderSizePixel = 0
			cr.ZIndex = 17
			cr.Parent = t.Node
			addCorner(cr, 99)
			addStroke(cr, THEME.Outline, 1.2)
			t.CrownDot = cr
		end
		t.CrownDot.BackgroundColor3 = (t.Level >= 6) and Color3.fromRGB(214, 92, 232) or THEME.TextGold
	end
	-- Bien hinh ngoai hinh rieng cho tung loai thap khi dat Cap 3+
	if t.Level >= 3 and not t.EvoModelAdded and t.Turret and t.Turret.Parent then
		t.EvoModelAdded = true
		local id = t.Def.Id
		if id == "cannon" and t.Barrel then
			-- Dai Bac len nong doi 2 ong song song
			t.Barrel.Size = UDim2.fromScale(0.96, 0.34)
			t.Barrel.Position = UDim2.fromScale(0.55, 0.30)
			local b2 = t.Barrel:Clone()
			b2.Position = UDim2.fromScale(0.55, 0.70)
			b2.Parent = t.Turret
		elseif id == "archer" then
			-- Cung Thu len canh cung vang kep (ban 2 mui ten)
			local wing = Instance.new("Frame")
			wing.Size = UDim2.fromScale(0.30, 1.38)
			wing.Position = UDim2.fromScale(0.76, 0.5)
			wing.AnchorPoint = Vector2.new(0.5, 0.5)
			wing.BackgroundColor3 = Color3.fromRGB(252, 214, 78)
			wing.BorderSizePixel = 0
			wing.ZIndex = 16
			wing.Parent = t.Turret
			addCorner(wing, 6)
			addStroke(wing, THEME.Outline, 1.2)
		elseif id == "sniper" and t.Barrel then
			-- Ban Tia them tia ngam laser do keo dai tu dau nong
			local sight = Instance.new("Frame")
			sight.Size = UDim2.fromScale(0.95, 0.22)
			sight.Position = UDim2.fromScale(1.0, 0.5)
			sight.AnchorPoint = Vector2.new(0, 0.5)
			sight.BackgroundColor3 = Color3.fromRGB(255, 58, 58)
			sight.BackgroundTransparency = 0.32
			sight.BorderSizePixel = 0
			sight.ZIndex = 15
			sight.Parent = t.Barrel
			addCorner(sight, 99)
		elseif id == "tesla" then
			-- Loi Dien them vong plasma phat sang tren dinh
			local orb = Instance.new("Frame")
			orb.Size = UDim2.fromScale(0.86, 0.86)
			orb.Position = UDim2.fromScale(0.5, 0.5)
			orb.AnchorPoint = Vector2.new(0.5, 0.5)
			orb.BackgroundTransparency = 1
			orb.ZIndex = 17
			orb.Parent = t.Turret
			addCorner(orb, 99)
			addStroke(orb, Color3.fromRGB(112, 242, 255), 2.0)
		else
			-- Cac thap khac nhan vien vang/nang luong tinh hoa o thap phao
			local trim = Instance.new("Frame")
			trim.Size = UDim2.fromScale(0.82, 0.82)
			trim.Position = UDim2.fromScale(0.5, 0.5)
			trim.AnchorPoint = Vector2.new(0.5, 0.5)
			trim.BackgroundTransparency = 1
			trim.ZIndex = 17
			trim.Parent = t.Turret
			addCorner(trim, 99)
			addStroke(trim, Color3.fromRGB(255, 224, 112), 1.5)
		end
	end
end

function FN.refreshAllBuffHalos()
	for _, t in ipairs(TD.towers) do
		if t.Def.Kind ~= "Buff" and t.Node and t.Node.Parent then
			local buffModeFound = nil
			for _, ob in ipairs(TD.towers) do
				if ob.Def.Kind == "Buff" and math.sqrt((ob.X - t.X)^2 + (ob.Y - t.Y)^2) <= ob.Range then
					buffModeFound = ob.BuffMode or "dmg"
					break
				end
			end
			if buffModeFound then
				if not (t.BuffHalo and t.BuffHalo.Parent) then
					local h = Instance.new("Frame")
					h.Size = UDim2.fromOffset(CELL - 2, CELL - 2)
					h.Position = UDim2.fromScale(0.5, 0.5)
					h.AnchorPoint = Vector2.new(0.5, 0.5)
					h.BackgroundTransparency = 1
					h.ZIndex = 10
					h.Parent = t.Node
					addCorner(h, 99)
					t.BuffHaloStroke = addStroke(h, THEME.TextGold, 1.8)
					t.BuffHalo = h
				end
				t.BuffHalo.Visible = true
				if t.BuffHaloStroke then
					t.BuffHaloStroke.Color = (buffModeFound == "range") and THEME.TextCyan or THEME.TextGold
				end
			elseif t.BuffHalo and t.BuffHalo.Parent then
				t.BuffHalo.Visible = false
			end
		end
	end
end

function FN.spawnExplosionRing(x, y, radius, col)
	if (saveState.LowFx and radius < 40) or not canSpawnFx(radius >= 40) then return end
	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromOffset(10, 10)
	ring.Position = UDim2.fromOffset(x, y)
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundColor3 = col
	ring.BackgroundTransparency = 0.52
	ring.BorderSizePixel = 0
	ring.ZIndex = 24
	ring.Parent = UI.fxLayer
	addCorner(ring, 999)
	local st = addStroke(ring, lightenCol(col, 0.45), (radius >= 45) and 2.6 or 1.8)
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(0.55, 0.55)
	flash.Position = UDim2.fromScale(0.5, 0.5)
	flash.AnchorPoint = Vector2.new(0.5, 0.5)
	flash.BackgroundColor3 = Color3.fromRGB(255, 252, 232)
	flash.BackgroundTransparency = 0.15
	flash.BorderSizePixel = 0
	flash.ZIndex = 25
	flash.Parent = ring
	addCorner(flash, 999)
	TweenService:Create(flash, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.95, 0.95)
	}):Play()
	TweenService:Create(st, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
	local tw = TweenService:Create(ring, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(radius * 2, radius * 2),
		BackgroundTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(ring) end)
end

function FN.spawnMuzzleFlash(x, y, col, sz)
	if saveState.LowFx or not canSpawnFx(false) then return end
	local s = sz or 12
	local mf = Instance.new("Frame")
	mf.Size = UDim2.fromOffset(s, s)
	mf.Position = UDim2.fromOffset(x, y)
	mf.AnchorPoint = Vector2.new(0.5, 0.5)
	mf.Rotation = math.random(0, 89)
	mf.BackgroundColor3 = lightenCol(col, 0.35)
	mf.BackgroundTransparency = 0.12
	mf.BorderSizePixel = 0
	mf.ZIndex = 25
	mf.Parent = UI.fxLayer
	addCorner(mf, 3)
	local core = Instance.new("Frame")
	core.Size = UDim2.fromScale(0.52, 0.52)
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.BackgroundColor3 = Color3.fromRGB(255, 255, 240)
	core.BorderSizePixel = 0
	core.ZIndex = 26
	core.Parent = mf
	addCorner(core, 99)
	local tw = TweenService:Create(mf, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(s * 1.7, s * 1.7),
		BackgroundTransparency = 1
	})
	tw:Play()
	tw.Completed:Connect(function() releaseFx(mf) end)
end

function FN.spawnHitSparks(x, y, col, count)
	if saveState.LowFx then return end
	local n = count or 3
	for _ = 1, n do
		if not canSpawnFx(false) then break end
		local sp = Instance.new("Frame")
		sp.Size = UDim2.fromOffset(5, 5)
		sp.Position = UDim2.fromOffset(x, y)
		sp.AnchorPoint = Vector2.new(0.5, 0.5)
		sp.Rotation = 45
		sp.BackgroundColor3 = lightenCol(col, 0.35)
		sp.BorderSizePixel = 0
		sp.ZIndex = 26
		sp.Parent = UI.fxLayer
		addCorner(sp, 2)
		local a = math.rad(math.random(0, 359))
		local d = math.random(10, 22)
		local tw = TweenService:Create(sp, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(x + math.cos(a) * d, y + math.sin(a) * d),
			Size = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1
		})
		tw:Play()
		tw.Completed:Connect(function() releaseFx(sp) end)
	end
end

function FN.spawnBeamLine(x1, y1, x2, y2, col, thick, dur)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 2 then return end
	local th = thick or 4
	local beam = Instance.new("Frame")
	beam.Size = UDim2.fromOffset(len, th + 2)
	beam.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
	beam.AnchorPoint = Vector2.new(0.5, 0.5)
	beam.Rotation = math.deg(math.atan2(dy, dx))
	beam.BackgroundColor3 = col
	beam.BackgroundTransparency = 0.22
	beam.BorderSizePixel = 0
	beam.ZIndex = 25
	beam.Parent = UI.fxLayer
	addCorner(beam, 99)
	local core = Instance.new("Frame")
	core.Size = UDim2.new(1, 0, 0, math.max(1, math.floor(th * 0.5)))
	core.Position = UDim2.fromScale(0.5, 0.5)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.BackgroundColor3 = Color3.fromRGB(255, 252, 240)
	core.BorderSizePixel = 0
	core.ZIndex = 26
	core.Parent = beam
	addCorner(core, 99)
	local d = dur or 0.16
	TweenService:Create(core, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	local tw = TweenService:Create(beam, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(len, 1)
	})
	tw:Play()
	tw.Completed:Connect(function() if beam.Parent then beam:Destroy() end end)
end

function FN.spawnLightningBolt(x1, y1, x2, y2, col)
	local dx, dy = x2 - x1, y2 - y1
	local dist = math.sqrt(dx * dx + dy * dy)
	if dist < 4 then return end
	if saveState.LowFx then
		FN.spawnBeamLine(x1, y1, x2, y2, col, 3.5, 0.16)
		return
	end
	local segs = math.clamp(math.floor(dist / 26), 2, 4)
	local nx, ny = -dy / dist, dx / dist
	local px, py = x1, y1
	for i = 1, segs do
		local tFrac = i / segs
		local jitter = (i < segs) and math.random(-9, 9) or 0
		local qx = x1 + dx * tFrac + nx * jitter
		local qy = y1 + dy * tFrac + ny * jitter
		FN.spawnBeamLine(px, py, qx, qy, col, 3.2, 0.18)
		px, py = qx, qy
	end
end

function FN.spawnStormCloud(t)
	TD.stormClouds = TD.stormClouds or {}
	-- Gioi han 6 dam may hien thi/thap de giu FPS muot tren dien thoai; vuot 6 se cong don +20% ST cho cac may hien co
	local ownClouds = {}
	for _, cl in ipairs(TD.stormClouds) do
		if cl.Tower == t then table.insert(ownClouds, cl) end
	end
	if #ownClouds >= 6 then
		for _, cl in ipairs(ownClouds) do
			cl.PowerMult = (cl.PowerMult or 1) + 0.20
			if cl.Node and cl.Node.Parent then
				cl.Node.BackgroundColor3 = Color3.fromRGB(96, 46, 156)
				local st = cl.Node:FindFirstChildOfClass("UIStroke")
				if st then st.Color = THEME.TextGold st.Thickness = 2.0 end
				for _, ch in ipairs(cl.Node:GetChildren()) do
					if ch:IsA("Frame") then
						ch.BackgroundColor3 = (ch.ZIndex == 24) and THEME.TextGold or Color3.fromRGB(128, 66, 198)
					end
				end
			end
		end
		spawnFloatingText(t.X, t.Y - 16, "MÂY SÉT +20%!", THEME.TextGold)
		return
	end
	local cloud = Instance.new("Frame")
	cloud.Size = UDim2.fromOffset(34, 18)
	cloud.Position = UDim2.fromOffset(t.X, t.Y - 22)
	cloud.AnchorPoint = Vector2.new(0.5, 0.5)
	cloud.BackgroundColor3 = Color3.fromRGB(48, 56, 88)
	cloud.BorderSizePixel = 0
	cloud.ZIndex = 23
	cloud.Parent = UI.fxLayer
	addCorner(cloud, 99)
	addStroke(cloud, Color3.fromRGB(108, 232, 255), 1.6)
	for _, pf in ipairs({{0.26, 0.22, 16, 14}, {0.54, 0.08, 18, 16}, {0.78, 0.28, 14, 12}}) do
		local puff = Instance.new("Frame")
		puff.Size = UDim2.fromOffset(pf[3], pf[4])
		puff.Position = UDim2.fromScale(pf[1], pf[2])
		puff.AnchorPoint = Vector2.new(0.5, 0.5)
		puff.BackgroundColor3 = Color3.fromRGB(64, 76, 118)
		puff.BorderSizePixel = 0
		puff.ZIndex = 23
		puff.Parent = cloud
		addCorner(puff, 99)
	end
	local spark = Instance.new("Frame")
	spark.Size = UDim2.fromOffset(10, 4)
	spark.Position = UDim2.fromScale(0.5, 0.84)
	spark.AnchorPoint = Vector2.new(0.5, 0.5)
	spark.BackgroundColor3 = Color3.fromRGB(142, 246, 255)
	spark.BorderSizePixel = 0
	spark.ZIndex = 24
	spark.Parent = cloud
	addCorner(spark, 99)
	table.insert(TD.stormClouds, {
		Tower = t, X = t.X, Y = t.Y - 22, StrikeCd = 0.25, PowerMult = 1.0, Node = cloud
	})
	FN.spawnExplosionRing(t.X, t.Y - 18, 22, THEME.TextCyan)
	spawnFloatingText(t.X, t.Y - 18, "TRIỆU HỒI MÂY SÉT!", THEME.TextCyan)
end

function FN.spawnDeathParticles(x, y, col)
	if saveState.LowFx then return end
	for _ = 1, 5 do
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(6, 6)
		p.Position = UDim2.fromOffset(x, y)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.BackgroundColor3 = col
		p.BorderSizePixel = 0
		p.ZIndex = 26
		p.Parent = UI.fxLayer
		addCorner(p, 99)
		local ang = math.rad(math.random(0, 359))
		local dist = math.random(14, 28)
		local tw = TweenService:Create(p, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(x + math.cos(ang) * dist, y + math.sin(ang) * dist),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(2, 2)
		})
		tw:Play()
		tw.Completed:Connect(function() if p.Parent then p:Destroy() end end)
	end
end

local function positionPopupNear(popup, cx, cy, pw, ph)
	local boardW, boardH = COLS * CELL, ROWS * CELL
	local px = math.clamp(cx - pw * 0.5, 6, boardW - pw - 6)
	local py = cy - ph - 26
	if py < 6 then
		py = cy + 26
	end
	py = math.clamp(py, 6, boardH - ph - 6)
	popup.Position = UDim2.fromOffset(px, py)
end

local function closeBoardPopups()
	if TD.selectedTower then TD.selectedTower.PendingMulti = nil end
	TD.pendingCell = nil
	TD.selectedTower = nil
	TD.previewTowerIdx = nil
	UI.buildPopup.Visible = false
	UI.upgradePopup.Visible = false
	UI.tileMarker.Visible = false
	UI.rangeRing.Visible = false
end

local function getNextWavePreviewText()
	if not TD.map then return "" end
	local cacheKey = tostring(TD.map.Id) .. "_" .. tostring(TD.wave)
	if TD.previewCacheKey == cacheKey and TD.previewCacheTxt then
		return TD.previewCacheTxt
	end
	if (not TD.map.Endless) and TD.wave >= TD.map.Waves then
		return "Đã hoàn thành tất cả đợt quái!"
	end
	local nw = TD.wave + 1
	local q = UI.buildWaveQueueFn and UI.buildWaveQueueFn(nw) or nil
	if not q or #q == 0 then return "Chạm ô cỏ để xây tháp  •  Chạm tháp để nâng cấp" end
	local counts, order = {}, {}
	for _, k in ipairs(q) do
		if not counts[k] then
			counts[k] = 0
			table.insert(order, k)
		end
		counts[k] += 1
	end
	local parts = {}
	for idx = 1, math.min(4, #order) do
		local k = order[idx]
		local ed = ENEMIES[k]
		local nm = ed and ed.Name or k
		table.insert(parts, (ed and ed.Boss) and ("BOSS " .. nm) or (tostring(counts[k]) .. " " .. nm))
	end
	if #order > 4 then table.insert(parts, "...") end
	local res = "Đợt " .. tostring(nw) .. " tới: " .. table.concat(parts, " • ")
	TD.previewCacheKey = cacheKey
	TD.previewCacheTxt = res
	return res
end

local function formatCompact(n)
	local v = math.floor(tonumber(n) or 0)
	if v >= 1000000 then
		return string.format("%.1fM", v / 1000000)
	elseif v >= 10000 then
		return string.format("%.1fK", v / 1000)
	end
	return formatNum(v)
end

local function isFullRefundTower(t)
	if not t then return false end
	if (t.Level or 1) ~= 1 then return false end
	if t.HasFired or (t.TotalDmg or 0) > 0 then return false end
	if t.Def and (t.Def.Kind == "Buff" or t.Def.Kind == "Barracks") then
		return (os.clock() - (t.PlacedAt or 0)) <= 10
	end
	return true
end

local function getEarlyWaveBonus()
	if not TD.active or TD.over or TD.paused then return 0 end
	if (TD.wave or 0) <= 0 then return 0 end
	if (not TD.map.Endless) and TD.wave >= TD.map.Waves then return 0 end
	if not (TD.waveSpawning or #TD.enemies > 0) then return 0 end
	if (os.clock() - (TD.lastWaveCallAt or 0)) < 3.0 then return 0 end
	local rem = #TD.enemies + #TD.spawnQueue
	return math.clamp(math.floor(15 + rem * 3 + TD.wave * 2), 15, 160)
end

function FN.getMaxAffordableUpgrades(t)
	if not t then return 0, 0 end
	local curLv = t.Level or 1
	local spent, steps = 0, 0
	for k = 1, 50 do
		local lv = curLv + k - 1
		local c = (lv >= 3) and (260 + (lv - 2) * 210) or math.floor(t.Def.UpgradeCost * lv)
		if spent + c <= TD.gold then
			spent += c
			steps = k
		else
			break
		end
	end
	return steps, spent
end

local getTowerBuffMults
local function updateHUD()
	local curL, maxL = math.max(0, TD.lives), math.max(1, TD.maxLives)
	UI.livesLbl.Text = tostring(curL) .. "/" .. tostring(maxL)
	if UI.livesBarFill then UI.livesBarFill.Size = UDim2.fromScale(math.clamp(curL / maxL, 0, 1), 1) end
	UI.goldLbl.Text  = formatNum(TD.gold)
	local bestEnd = saveState.BestWave and saveState.BestWave.endless or 0
	UI.waveLbl.Text  = TD.map.Endless and ('<font color="#F0D23C">Đợt ' .. tostring(TD.wave) .. '</font><font color="#9ED8F8"> (KL:' .. tostring(math.max(bestEnd, TD.wave)) .. ')</font>') or ('<font color="#F0D23C">Đợt ' .. tostring(TD.wave) .. '</font><font color="#E2E8F4">/' .. tostring(TD.map.Waves) .. '</font>')
	if UI.spdIsImg then
		local su = getMapImageAsset("spd_x" .. tostring(TD.speedMult))
		if su then UI.spdBtn.Image = su end
	else
		UI.spdLbl.Text = tostring(TD.speedMult) .. "x"
	end
	for _, tw in ipairs(TD.towers) do
		if tw.Node and tw.Node.Parent then
			local cNeed = (tw.Level >= 3) and (260 + (tw.Level - 2) * 210) or math.floor(tw.Def.UpgradeCost * tw.Level)
			local canUp = (TD.gold >= cNeed)
			if canUp then
				if not (tw.UpReadyTag and tw.UpReadyTag.Parent) then
					local ur = Instance.new("TextLabel")
					ur.Size = UDim2.fromOffset(12, 12)
					ur.Position = UDim2.new(1, -12, 0, 0)
					ur.BackgroundColor3 = Color3.fromRGB(36, 198, 86)
					ur.BorderSizePixel = 0
					ur.Text = "^"
					ur.TextColor3 = Color3.fromRGB(255, 255, 255)
					ur.Font = THEME.FontHead
					ur.TextSize = 10
					ur.ZIndex = 17
					ur.Parent = tw.Node
					addCorner(ur, 99)
					addStroke(ur, THEME.Outline, 1.0)
					tw.UpReadyTag = ur
				end
				tw.UpReadyTag.Visible = true
			elseif tw.UpReadyTag and tw.UpReadyTag.Parent then
				tw.UpReadyTag.Visible = false
			end
		end
	end

	if TD.pendingCell then
		local cx, cy = cellCenter(TD.pendingCell.gx, TD.pendingCell.gy)
		UI.tileMarker.Visible = true
		UI.tileMarker.Position = UDim2.fromOffset(cx, cy)
		UI.buildPopup.Visible = true
		positionPopupNear(UI.buildPopup, cx, cy, 312, 148)
		for idx, pb in ipairs(popupBuildBtns) do
			local freeCnt = (saveState.FreeTowers and saveState.FreeTowers[pb.Def.Id]) or 0
			local afford = (freeCnt > 0) or (TD.gold >= pb.Def.Cost)
			local isPrev = (TD.previewTowerIdx == idx)
			pb.Stroke.Color = isPrev and THEME.TextCyan or ((freeCnt > 0) and THEME.TextGreen or (afford and THEME.TextGold or Color3.fromRGB(118, 52, 58)))
			pb.Stroke.Thickness = (isPrev or freeCnt > 0) and 2.4 or 1.6
			pb.PriceLbl.Text = (freeCnt > 0) and ("FREE x" .. tostring(freeCnt)) or tostring(pb.Def.Cost)
			pb.PriceLbl.TextColor3 = (freeCnt > 0) and THEME.TextGreen or (afford and THEME.TextGold or THEME.TextRed)
		end
		if TD.previewTowerIdx and TOWERS[TD.previewTowerIdx] then
			local pDef = TOWERS[TD.previewTowerIdx]
			UI.rangeRing.Visible = true
			UI.rangeRing.Position = UDim2.fromOffset(cx, cy)
			UI.rangeRing.Size = UDim2.fromOffset(pDef.Range * 2, pDef.Range * 2)
			UI.rangeRing.BackgroundColor3 = pDef.Accent or Color3.fromRGB(96, 192, 224)
			if UI.rangeStroke then UI.rangeStroke.Color = lightenCol(pDef.Accent or Color3.fromRGB(118, 212, 232), 0.18) end
			if UI.bpTitle then UI.bpTitle.Text = pDef.Name .. " (Tầm " .. tostring(pDef.Range) .. ") — CHẠM LẠI ĐỂ XÂY" end
		else
			if UI.bpTitle then UI.bpTitle.Text = "CHỌN THÁP ĐỂ XÂY (Chạm 1 lần xem tầm)" end
		end
	else
		UI.tileMarker.Visible = false
		UI.buildPopup.Visible = false
	end

	if TD.selectedTower then
		local t = TD.selectedTower
		local upCost = (t.Level >= 3) and (260 + (t.Level - 2) * 210) or math.floor(t.Def.UpgradeCost * t.Level)
		local isUndo = isFullRefundTower(t)
		local sellVal = isUndo and t.Invested or math.floor(t.Invested * 0.7)
		UI.upgradePopup.Visible = true
		positionPopupNear(UI.upgradePopup, t.X, t.Y, 308, 134)
		local brTxt = t.Branch and (" • " .. t.Branch) or ""
		local extraTxt = ""
		if t.Def.Kind == "Lightning" and (t.Level or 1) >= 4 then
			extraTxt = string.format(" • Mây %d/10", t.StormShots or 0)
		elseif t.Def.Kind ~= "Buff" then
			extraTxt = " • Đã gây: " .. formatNum(math.floor(t.TotalDmg or 0))
		end
		UI.upTitle.Text = string.format("%s • C%d%s%s", t.Def.Name, t.Level, brTxt, extraTxt)
		local isEvoChoice = (t.Level == 3 and not t.Branch)
		if t.Def.Kind == "Buff" then
			local isRng = (t.BuffMode == "range")
			local curPct = math.floor((isRng and (t.BuffRange or 0.24) or (t.BuffDmg or 0.28)) * 100)
			UI.upStats.Text = isRng
				and string.format("Buff Tầm: +%d%% • Phủ: %d", curPct, math.floor(t.Range))
				or string.format("Buff ST: +%d%% • Tốc +%d%% • Phủ: %d", curPct, math.floor((t.BuffRate or 0.20)*100), math.floor(t.Range))
			if isEvoChoice then
				UI.upPreview.Text = "Hủy Diệt: Buff +10% | Siêu Tốc: Phủ +16% & Tốc +8%"
			elseif t.Level < 3 then
				local nPct = curPct + 6
				local nRng = math.floor(t.Range * 1.08)
				UI.upPreview.Text = string.format("Nâng: %s +%d%%→+%d%% | Phủ: %d→%d", isRng and "Tầm" or "ST", curPct, nPct, math.floor(t.Range), nRng)
			else
				local nPct = math.min(65, curPct + 4)
				local nRng = math.min(230, math.floor(t.Range + 3))
				UI.upPreview.Text = string.format("Cường hóa: +%d%%→+%d%% | Phủ: %d→%d", curPct, nPct, math.floor(t.Range), nRng)
			end
		else
			local bD, bR, bRg = 1, 1, 1
			if getTowerBuffMults then bD, bR, bRg = getTowerBuffMults(t) end
			local curD = math.floor(t.Damage * bD)
			local curRg = math.floor(t.Range * bRg)
			local effRate = math.max(0.08, t.FireRate * bR)
			local beamMult = (t.Def.Kind == "Laser") and ((t.Level >= 5 and t.Branch == "Siêu Tốc") and 4 or ((t.Level >= 5) and 3 or ((t.Level >= 4) and 2 or 1))) or ((t.Def.Kind == "Arrow" and t.Level >= 3) and 1.65 or 1)
			local curDps = math.floor((curD * beamMult) / effRate + 0.5)
			UI.upStats.Text = string.format("ST: %d • Tầm: %d • %.2fs • %d/s", curD, curRg, effRate, curDps)
			if isEvoChoice then
				if t.Def.Kind == "Barracks" then
					UI.upPreview.Text = "+1 Lính (3) • Chiến Binh: Chém lan | Bảo Vệ: Phản ST 35%"
				else
					local dA = math.floor(t.Damage * 1.50)
					local rB = math.floor(t.Range * 1.16)
					local fB = math.max(0.14, t.FireRate * 0.74)
					UI.upPreview.Text = string.format("Hủy Diệt: ST→%d | Siêu Tốc: Tầm→%d, Tốc→%.2fs", dA, rB, fB)
				end
			elseif t.Level < 3 then
				local nD = math.floor(t.Damage * 1.35)
				local nRg = math.floor(t.Range * 1.08)
				local nFr = math.max((t.Def.FireRate <= 0.15) and 0.08 or 0.16, t.FireRate * 0.92)
				UI.upPreview.Text = string.format("Nâng: ST %d→%d | Tầm %d→%d | Tốc %.2f→%.2fs", math.floor(t.Damage), nD, math.floor(t.Range), nRg, t.FireRate, nFr)
			else
				local nD = math.floor(t.Damage * 1.18)
				local nRg = math.min(230, math.floor(t.Range + 3))
				UI.upPreview.Text = string.format("Cường hóa: ST %d→%d | Tầm %d→%d", math.floor(t.Damage), nD, math.floor(t.Range), nRg)
			end
		end
		if isEvoChoice then
			UI.upgBtn.Visible = false
			if UI.upg5Btn then UI.upg5Btn.Visible = false end
			if UI.upg10Btn then UI.upg10Btn.Visible = false end
			if UI.upgMaxBtn then UI.upgMaxBtn.Visible = false end
			UI.evoABtn.Visible = true
			UI.evoBBtn.Visible = true
			local pSteps = (t.PendingMulti and t.PendingMulti > 1) and t.PendingMulti or 1
			local showEvoCost = (pSteps > 1) and FN.getMultiUpgradeCost(t, pSteps) or upCost
			local canEvo = (TD.gold >= showEvoCost)
			FN.setBtnAfford(UI.evoABtn, UI.evoAFace, canEvo, Color3.fromRGB(238, 102, 42), Color3.fromRGB(172, 42, 28))
			FN.setBtnAfford(UI.evoBBtn, UI.evoBFace, canEvo, Color3.fromRGB(48, 174, 242), Color3.fromRGB(24, 92, 188))
			local stepTag = (pSteps > 1) and (" +" .. tostring(pSteps)) or ""
			if t.Def.Kind == "Barracks" then
				UI.evoALbl.Text = "CHIẾN BINH" .. stepTag .. " (" .. formatNum(showEvoCost) .. ")"
				UI.evoBLbl.Text = "BẢO VỆ" .. stepTag .. " (" .. formatNum(showEvoCost) .. ")"
			else
				UI.evoALbl.Text = "HỦY DIỆT" .. stepTag .. " (" .. formatNum(showEvoCost) .. ")"
				UI.evoBLbl.Text = "SIÊU TỐC" .. stepTag .. " (" .. formatNum(showEvoCost) .. ")"
			end
		else
			UI.upgBtn.Visible = true
			UI.evoABtn.Visible = false
			UI.evoBBtn.Visible = false
			local cost5 = FN.getMultiUpgradeCost(t, 5)
			local cost10 = FN.getMultiUpgradeCost(t, 10)
			if UI.upg5Btn and UI.upg10Btn and UI.upgMaxBtn then
				UI.upg5Btn.Visible = true
				UI.upg10Btn.Visible = true
				UI.upgMaxBtn.Visible = true
				UI.upgBtn.Size = UDim2.fromOffset(70, 34)
				UI.upgLbl.TextSize = 9
				local maxN = FN.getMaxAffordableUpgrades(t)
				UI.upgLbl.Text = "x1\n" .. formatCompact(upCost)
				UI.upg5Lbl.Text = "x5\n" .. formatCompact(cost5)
				UI.upg10Lbl.Text = "x10\n" .. formatCompact(cost10)
				UI.upgMaxLbl.Text = (maxN > 0) and ("MAX\n+" .. tostring(maxN) .. " cấp") or "MAX\n—"
				FN.setBtnAfford(UI.upgBtn, UI.upgFace, TD.gold >= upCost)
				FN.setBtnAfford(UI.upg5Btn, UI.upg5Face, TD.gold >= cost5)
				FN.setBtnAfford(UI.upg10Btn, UI.upg10Face, TD.gold >= cost10)
				FN.setBtnAfford(UI.upgMaxBtn, UI.upgMaxFace, maxN > 0, Color3.fromRGB(234, 166, 36), Color3.fromRGB(168, 102, 18))
			else
				UI.upgBtn.Size = UDim2.fromOffset(292, 34)
				UI.upgLbl.Text = "NÂNG C" .. tostring(t.Level + 1) .. " (" .. formatNum(upCost) .. ")"
				FN.setBtnAfford(UI.upgBtn, UI.upgFace, TD.gold >= upCost)
			end
		end
		if t.Def.Kind == "Buff" then
			UI.targetLbl.Text = (t.BuffMode == "range") and "Chế độ: Buff Tầm" or "Chế độ: Buff Sức Mạnh"
		elseif t.Def.Kind == "Barracks" then
			local aliveCnt = 0
			if t.Soldiers then for _, s in ipairs(t.Soldiers) do if s.Alive then aliveCnt += 1 end end end
			local totS = t.Soldiers and #t.Soldiers or 2
			UI.targetLbl.Text = "Lính: " .. tostring(aliveCnt) .. "/" .. tostring(totS)
		else
			local mNames = { First = "Xa nhất", Strong = "Máu cao", Weak = "Máu thấp" }
			UI.targetLbl.Text = "Mục tiêu: " .. (mNames[t.TargetMode or "First"] or "Xa nhất")
		end
		if UI.rallyBtn then UI.rallyBtn.Visible = (t.Def.Kind == "Barracks") end
		UI.sellLbl.Text = isUndo and ("HOÀN (+" .. formatNum(sellVal) .. ")") or ("BÁN (+" .. formatNum(sellVal) .. ")")
		UI.rangeRing.Visible = true
		UI.rangeRing.BackgroundColor3 = Color3.fromRGB(96, 192, 224)
		if UI.rangeStroke then UI.rangeStroke.Color = Color3.fromRGB(118, 212, 232) end
		UI.rangeRing.Position = UDim2.fromOffset(t.X, t.Y)
		local _, _, ringMult = 1, 1, 1
		if t.Def.Kind ~= "Buff" and getTowerBuffMults then _, _, ringMult = getTowerBuffMults(t) end
		local showR = t.Range * (ringMult or 1)
		UI.rangeRing.Size = UDim2.fromOffset(showR * 2, showR * 2)
		
	else
		UI.upgradePopup.Visible = false
		if TD.rallyTower then
			UI.rangeRing.Visible = true
			UI.rangeRing.Position = UDim2.fromOffset(TD.rallyTower.X, TD.rallyTower.Y)
			UI.rangeRing.Size = UDim2.fromOffset(TD.rallyTower.Range * 2, TD.rallyTower.Range * 2)
		elseif not (TD.pendingCell and TD.previewTowerIdx) then
			UI.rangeRing.Visible = false
		end
		if TD.pendingCell then
			
		else
			
		end
	end

	local function setCdMask(mask, cd)
		if not mask then return end
		if (cd or 0) > 0 then
			mask.Visible = true
			mask.Text = tostring(math.ceil(cd)) .. "s"
		else
			mask.Visible = false
		end
	end
	setCdMask(UI.skillLbl,   TD.skillCd)
	setCdMask(UI.blizLbl,    TD.blizCd)
	setCdMask(UI.voidLbl,    TD.voidCd)
	if UI.skillQtyLbl then UI.skillQtyLbl.Text = "x" .. tostring(saveState.SkillStock.meteor or 0) end
	if UI.blizQtyLbl  then UI.blizQtyLbl.Text  = "x" .. tostring(saveState.SkillStock.bliz or 0) end
	if UI.voidQtyLbl  then UI.voidQtyLbl.Text  = "x" .. tostring(saveState.SkillStock.void or 0) end
	if UI.spikeQtyLbl then UI.spikeQtyLbl.Text = "x" .. tostring(saveState.SkillStock.spike or 0) end
	if UI.mineQtyLbl  then UI.mineQtyLbl.Text  = "x" .. tostring(saveState.SkillStock.mine or 0) end
	if UI.goldBagLbl  then UI.goldBagLbl.Text  = "x" .. tostring(saveState.Bag.goldbag or 0) end
	local nowT = os.clock()
	if (not TD.lastDmgUi) or (nowT - TD.lastDmgUi >= 0.45) or TD.over or TD.wave == 0 then
		TD.lastDmgUi = nowT
		local ranked = {}
		for k, v in pairs(TD.dmgByTower) do
			if v > 0 then table.insert(ranked, { Name = k, Dmg = math.floor(v) }) end
		end
		table.sort(ranked, function(a, b) return a.Dmg > b.Dmg end)
		if #ranked > 0 then
			UI.dmgListLbl.Visible = false
			local topD = math.max(1, ranked[1].Dmg)
			for i = 1, 5 do
				local row = UI.dmgRows and UI.dmgRows[i]
				if row then
					if ranked[i] then
						row.Box.Visible = true
						row.Name.Text = tostring(i) .. ". " .. ranked[i].Name
						row.Val.Text = formatCompact(ranked[i].Dmg)
						row.Fill.Size = UDim2.fromScale(math.clamp(ranked[i].Dmg / topD, 0.08, 1), 1)
					else
						row.Box.Visible = false
					end
				end
			end
		else
			UI.dmgListLbl.Visible = true
			UI.dmgListLbl.Text = "Chưa có sát thương"
			if UI.dmgRows then
				for i = 1, 5 do UI.dmgRows[i].Box.Visible = false end
			end
		end
		local prevTxt = getNextWavePreviewText()
		if UI.rightNextWaveLbl then UI.rightNextWaveLbl.Text = prevTxt end
		if UI.botInfoLbl then UI.botInfoLbl.Text = prevTxt end
	end

	if UI.nextWarnTag then
		local nxtW = (TD.wave or 0) + 1
		if TD.active and not TD.over and (TD.map.Endless or nxtW <= TD.map.Waves) then
			local isNxtBoss = (TD.map.BossArena or (TD.map.Endless and nxtW % 3 == 0) or (not TD.map.Endless and (nxtW % 5 == 0 or nxtW == TD.map.Waves)))
			if isNxtBoss then
				UI.nextWarnTag.Visible = true
				UI.nextWarnTag.Text = "ĐỢT BOSS!"
				UI.nextWarnTag.BackgroundColor3 = Color3.fromRGB(186, 38, 52)
				UI.nextWarnTag.TextColor3 = THEME.TextGold
			elseif nxtW >= 6 then
				UI.nextWarnTag.Visible = true
				UI.nextWarnTag.Text = "TINH ANH"
				UI.nextWarnTag.BackgroundColor3 = Color3.fromRGB(118, 42, 178)
				UI.nextWarnTag.TextColor3 = Color3.fromRGB(238, 224, 255)
			else
				UI.nextWarnTag.Visible = false
			end
		else
			UI.nextWarnTag.Visible = false
		end
	end
	if UI.quickBuildBtn and UI.quickBuildLbl and UI.quickBuildFace then
		local qbDef = TOWERS[TD.lastTowerIdx or 1] or TOWERS[1]
		if TD.quickBuildOn then
			UI.quickBuildLbl.Text = "XÂY NHANH: " .. qbDef.Name
			UI.quickBuildFace.BackgroundColor3 = Color3.fromRGB(46, 168, 212)
		else
			UI.quickBuildLbl.Text = "XÂY NHANH: TẮT"
			UI.quickBuildFace.BackgroundColor3 = Color3.fromRGB(64, 74, 114)
		end
	end
	if TD.waveSpawning or #TD.enemies > 0 then
		local eb = getEarlyWaveBonus()
		if eb > 0 then
			UI.waveBtnLbl.Text = "GỌI SỚM +" .. tostring(eb)
			if UI.waveFace then UI.waveFace.BackgroundColor3 = Color3.fromRGB(234, 158, 34) end
		else
			UI.waveBtnLbl.Text = "ĐANG CHIẾN..."
			if UI.waveFace then UI.waveFace.BackgroundColor3 = Color3.fromRGB(64, 194, 88) end
		end
	elseif (not TD.map.Endless) and TD.wave >= TD.map.Waves then
		UI.waveBtnLbl.Text = "HOÀN THÀNH"
		if UI.waveFace then UI.waveFace.BackgroundColor3 = Color3.fromRGB(64, 194, 88) end
	else
		local nw = TD.wave + 1
		local nextBoss = TD.map.BossArena or (TD.map.Endless and nw % 3 == 0) or ((not TD.map.Endless) and (nw % 5 == 0 or nw == TD.map.Waves))
		UI.waveBtnLbl.Text = nextBoss and ("ĐỢT " .. tostring(nw) .. " (BOSS)") or ("GỌI ĐỢT " .. tostring(nw))
		if UI.waveFace then UI.waveFace.BackgroundColor3 = Color3.fromRGB(64, 194, 88) end
	end
end

local function clearMatchLayers(asyncMode)
	TD.boardToken = (TD.boardToken or 0) + 1
	local myTok = TD.boardToken
	TD.towers = {}
	TD.enemies = {}
	TD.projectiles = {}
	TD.stormClouds = {}
	TD.drops = {}
	TD.obstacles = {}
	TD.traps = {}
	TD.fxCount = 0
	TD.quickBuildOn = false
	TD.lastWaveCallAt = 0
	closeBoardPopups()
	local layers = { UI.fxLayer, UI.enemyLayer, UI.trapLayer, UI.towerLayer, UI.tileLayer }
	if asyncMode then
		task.spawn(function()
			for _, ly in ipairs(layers) do
				if TD.boardToken ~= myTok then return end
				if ly and ly.Parent then ly:ClearAllChildren() end
				task.wait()
			end
		end)
	else
		for _, ly in ipairs(layers) do
			if ly and ly.Parent then ly:ClearAllChildren() end
		end
	end
end

local function finishMatch(won)
	if saveState.SavedMatch ~= nil then saveState.SavedMatch = nil end
	TD.over = true
	TD.active = false
	local mid = TD.map.Id
	if TD.wave > (saveState.BestWave[mid] or 0) then
		saveState.BestWave[mid] = TD.wave
	end
	local diffMult = (getDiffDef(saveState.Difficulty).StarMult or 1)
	local matchStars = 0
	local earnedStageStars = 0
	local starNote = ""
	local stKey = mid .. "_" .. tostring(TD.stage or 1)
	if won then
		saveState.Wins[mid] = (saveState.Wins[mid] or 0) + 1
		-- Co che tinh Sao cho moi Ai:
		-- Khong lot con nao = 3 Sao | Lot >=1 con (con >50% tim) = -1 Sao (2 Sao) | Mat >=50% so tim = -2 Sao (1 Sao)
		if TD.lives <= TD.maxLives * 0.5 then
			earnedStageStars = 1
			starNote = "1/3 Sao (-2 Sao do mất >=50% tim)"
		elseif (TD.leaks or 0) >= 1 or TD.lives < TD.maxLives then
			earnedStageStars = 2
			starNote = "2/3 Sao (-1 Sao do lọt quái)"
		else
			earnedStageStars = 3
			starNote = "3/3 Sao (Toàn thắng không lọt quái!)"
		end
		local diffStKey = stKey .. "_" .. tostring(saveState.Difficulty or "easy")
		if earnedStageStars > FN.getStageStar(mid, TD.stage or 1, saveState.Difficulty) then
			saveState.StageStars[diffStKey] = earnedStageStars
			if saveState.Difficulty == "easy" then saveState.StageStars[stKey] = nil end
		end
		if earnedStageStars > (saveState.MapStars[mid] or 0) then
			saveState.MapStars[mid] = earnedStageStars
		end
		-- Mo khoa cap do tiep theo cho Ai nay (De -> Binh Thuong -> Kho)
		local curDiffIdx = (saveState.Difficulty == "hard") and 3 or ((saveState.Difficulty == "normal") and 2 or 1)
		local nextDiffLv = math.min(3, curDiffIdx + 1)
		if nextDiffLv > (saveState.StageDiffUnlocked[stKey] or 1) then
			saveState.StageDiffUnlocked[stKey] = nextDiffLv
		end
		-- Can bang thuong theo Do Kho (De/BT/Kho), so Ai (1..7) va cap ban do
		local mapTier = (mid == "heroic_boss") and 4 or ((mid == "citadel") and 3 or ((mid == "desert") and 2 or 1))
		local stNum = TD.stage or 1
		matchStars = math.floor((12 + stNum * 5 + (mapTier - 1) * 8 + earnedStageStars * 5) * diffMult + 0.5)
		if not TD.map.Endless then
			local fcKey = stKey .. "_" .. tostring(saveState.Difficulty)
			if not saveState.FirstCleared[fcKey] then
				saveState.FirstCleared[fcKey] = true
				local fcBase = (saveState.Difficulty == "hard") and 80 or ((saveState.Difficulty == "normal") and 45 or 20)
				local fcBonus = fcBase + (stNum - 1) * 5 + (mapTier - 1) * 6
				matchStars += fcBonus
				starNote = starNote .. " | Lần đầu +" .. tostring(fcBonus)
			end
			if earnedStageStars == 3 and not saveState.Perfect3Star[fcKey] then
				saveState.Perfect3Star[fcKey] = true
				local p3Bonus = (saveState.Difficulty == "hard") and 60 or ((saveState.Difficulty == "normal") and 35 or 15)
				matchStars += p3Bonus
				saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + 1
				starNote = starNote .. " | Trọn 3★ +" .. tostring(p3Bonus) .. " & +1 Túi Vàng"
			end
		end
		saveState.Stars += matchStars
		TD.shakeTime = 0.16
		if (not TD.map.Endless) and (TD.stage or 1) < 7 then
			local nextSt = (TD.stage or 1) + 1
			if nextSt > (saveState.StageUnlocked[mid] or 1) then
				saveState.StageUnlocked[mid] = nextSt
			end
			saveState.SelectedStage = nextSt
		end
		addQuestProg("win", 1)
	elseif TD.wave > 0 then
		-- Che do Vo Tan: dat Dot 10 mo Binh Thuong, Dot 20 mo Kho
		if TD.map.Endless then
			if TD.wave >= 20 and (saveState.StageDiffUnlocked[stKey] or 1) < 3 then saveState.StageDiffUnlocked[stKey] = 3
			elseif TD.wave >= 10 and (saveState.StageDiffUnlocked[stKey] or 1) < 2 then saveState.StageDiffUnlocked[stKey] = 2 end
		end
		matchStars = math.max(2, math.floor(TD.wave * 2 * diffMult + 0.5))
		saveState.Stars += matchStars
		starNote = "Thưởng nỗ lực: +" .. tostring(matchStars) .. " Vàng"
	end
	saveData()
	UI.endTitle.Text = won and (TD.map.Endless and "CHIẾN THẮNG!" or ("VƯỢT ẢI " .. tostring(TD.stage or 1) .. "/7!")) or "THẤT THỦ!"
	if UI.endReplayIsImg and UI.endReplayBtn then
		local uPick = won and (getMapImageAsset("btn_continue") or getMapImageAsset("btn_replay")) or (getMapImageAsset("btn_replay") or getMapImageAsset("btn_continue"))
		if uPick then UI.endReplayBtn.Image = uPick end
	elseif UI.endReplayLbl then
		UI.endReplayLbl.Text = won and "TIẾP TỤC" or "CHƠI LẠI"
	end
	UI.endTitle.TextColor3 = won and THEME.TextGold or THEME.TextRed
	UI.endStroke.Color = won and THEME.TextGold or THEME.TextRed
	local mvpName, mvpDmg = "Chưa có", 0
	for k, v in pairs(TD.dmgByTower) do if v > mvpDmg then mvpDmg = math.floor(v) mvpName = k end end
	local dfName = getDiffDef(saveState.Difficulty).Name
	local stTag = TD.map.Endless and "" or (" • Ải " .. tostring(TD.stage or 1) .. "/7")
	UI.endDesc.Text = string.format("%s%s (%s) • +%d Vàng\n%s • MVP: %s (%s ST)", TD.map.Name, stTag, dfName, matchStars, starNote, mvpName, formatNum(mvpDmg))
	if UI.endChartBox then
		for _, ch in ipairs(UI.endChartBox:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
		end
		local cTitle = Instance.new("TextLabel")
		cTitle.Size = UDim2.new(1, -12, 0, 18)
		cTitle.Position = UDim2.fromOffset(8, 4)
		cTitle.BackgroundTransparency = 1
		cTitle.Text = "BIỂU ĐỒ TỈ LỆ SÁT THƯƠNG (TOP 5)"
		cTitle.TextColor3 = THEME.TextGold
		cTitle.Font = THEME.FontHead
		cTitle.TextSize = 10
		cTitle.TextXAlignment = Enum.TextXAlignment.Left
		cTitle.ZIndex = 47
		cTitle.Parent = UI.endChartBox

		local list, totalDmg = {}, 0
		for k, v in pairs(TD.dmgByTower) do
			if v > 0 then
				table.insert(list, { Name = k, Dmg = math.floor(v) })
				totalDmg += v
			end
		end
		table.sort(list, function(a, b) return a.Dmg > b.Dmg end)
		local barCols = { Color3.fromRGB(224, 174, 52), Color3.fromRGB(82, 198, 224), Color3.fromRGB(168, 92, 226), Color3.fromRGB(92, 198, 102), Color3.fromRGB(218, 92, 86) }
		if #list == 0 then
			local emptyL = Instance.new("TextLabel")
			emptyL.Size = UDim2.new(1, -16, 0, 40)
			emptyL.Position = UDim2.fromOffset(8, 48)
			emptyL.BackgroundTransparency = 1
			emptyL.Text = "Chưa ghi nhận sát thương trong trận này."
			emptyL.TextColor3 = THEME.TextMuted
			emptyL.Font = THEME.FontBody
			emptyL.TextSize = 11
			emptyL.ZIndex = 47
			emptyL.Parent = UI.endChartBox
		else
			for idx = 1, math.min(5, #list) do
				local it = list[idx]
				local pct = math.floor((it.Dmg / math.max(1, totalDmg)) * 100 + 0.5)
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -16, 0, 20)
				row.Position = UDim2.fromOffset(8, 24 + (idx - 1) * 21)
				row.BackgroundTransparency = 1
				row.ZIndex = 47
				row.Parent = UI.endChartBox

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.fromOffset(90, 20)
				nm.BackgroundTransparency = 1
				nm.Text = it.Name
				nm.TextColor3 = THEME.TextMain
				nm.Font = THEME.FontHead
				nm.TextSize = 10
				nm.TextXAlignment = Enum.TextXAlignment.Left
				nm.TextTruncate = Enum.TextTruncate.AtEnd
				nm.ZIndex = 48
				nm.Parent = row

				local bg = Instance.new("Frame")
				bg.Size = UDim2.new(1, -172, 0, 12)
				bg.Position = UDim2.fromOffset(92, 4)
				bg.BackgroundColor3 = Color3.fromRGB(28, 34, 60)
				bg.BorderSizePixel = 0
				bg.ZIndex = 48
				bg.Parent = row
				addCorner(bg, 6)

				local fl = Instance.new("Frame")
				fl.Size = UDim2.fromScale(math.clamp(it.Dmg / math.max(1, totalDmg), 0.04, 1), 1)
				fl.BackgroundColor3 = barCols[idx] or THEME.TextCyan
				fl.BorderSizePixel = 0
				fl.ZIndex = 49
				fl.Parent = bg
				addCorner(fl, 6)

				local vl = Instance.new("TextLabel")
				vl.Size = UDim2.fromOffset(76, 20)
				vl.Position = UDim2.new(1, -76, 0, 0)
				vl.BackgroundTransparency = 1
				vl.Text = formatNum(it.Dmg) .. " (" .. tostring(pct) .. "%)"
				vl.TextColor3 = THEME.TextMuted
				vl.Font = THEME.FontBody
				vl.TextSize = 9
				vl.TextXAlignment = Enum.TextXAlignment.Right
				vl.ZIndex = 48
				vl.Parent = row
			end
		end
	end
	UI.endCard.Visible = true
	updateHUD()
end

local function getTowerAt(gx, gy)
	for _, t in ipairs(TD.towers) do
		if t.GX == gx and t.GY == gy then return t end
	end
	return nil
end

local function buildTowerAt(gx, gy, towerIdx, isRestore)
	if not isRestore and (TD.over or TD.paused) then return end
	if TD.pathCells[gx .. "_" .. gy] then return end
	if getTowerAt(gx, gy) then return end
	local def = TOWERS[towerIdx]
	if not def then return end
	local usedFreeTower = false
	if not isRestore then
		local freeCnt = (saveState.FreeTowers and saveState.FreeTowers[def.Id]) or 0
		if freeCnt > 0 then
			saveState.FreeTowers[def.Id] = freeCnt - 1
			usedFreeTower = true
			saveData()
		else
			if TD.gold < def.Cost then
				showToast("Không đủ vàng để xây " .. def.Name .. " (" .. def.Cost .. ")!", THEME.TextRed, 2.0)
				return
			end
			TD.gold -= def.Cost
		end
		TD.lastTowerIdx = towerIdx
	end
	local cx, cy = cellCenter(gx, gy)
	local holder = Instance.new("TextButton")
	holder.Size = UDim2.fromOffset(CELL, CELL)
	holder.Position = UDim2.fromOffset(cx, cy)
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.Text = ""
	holder.ZIndex = 11
	holder.Parent = UI.towerLayer

	local sprite, turret, barrel = GFX.buildTowerSprite(holder, def, CELL - 4, 11)
	local lvTag = Instance.new("TextLabel")
	lvTag.Size = UDim2.fromOffset(22, 12)
	lvTag.Position = UDim2.new(1, -22, 1, -12)
	lvTag.BackgroundColor3 = Color3.fromRGB(16, 18, 34)
	lvTag.BorderSizePixel = 0
	lvTag.Text = "C1"
	lvTag.TextColor3 = THEME.TextGold
	lvTag.Font = THEME.FontHead
	lvTag.TextSize = 9
	lvTag.ZIndex = 16
	lvTag.Parent = holder
	addCorner(lvTag, 4)

	-- Hoat anh dat thap nay len
	sprite.Size = UDim2.fromOffset(10, 10)
	TweenService:Create(sprite, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(CELL - 4, CELL - 4)
	}):Play()

	local twPermLv = (saveState.TowerUpgrades and saveState.TowerUpgrades[def.Id]) or 0
	local dmgMult = (1 + (saveState.Upgrades.dmg or 0) * 0.08) * (1 + twPermLv * 0.08)
	local buffPermBonus = (def.Kind == "Buff") and (twPermLv * 0.03) or 0
	local tObj = {
		GX = gx, GY = gy, X = cx, Y = cy,
		Def = def, Level = 1, Branch = nil, TargetMode = "First", Invested = usedFreeTower and 0 or def.Cost,
		Damage = def.Damage * dmgMult, Range = def.Range, FireRate = def.FireRate,
		BuffDmg = (def.BuffDmg or 0) + buffPermBonus, BuffRate = def.BuffRate or 0, BuffRange = (def.Kind == "Buff") and (0.18 + buffPermBonus) or 0, BuffMode = "dmg",
		Cooldown = 0, StunTimer = 0, FreezeTimer = 0, TotalDmg = 0, StormShots = 0, PlacedAt = os.clock(), HasFired = (isRestore == true), Node = holder, Turret = turret, Barrel = barrel, LvTag = lvTag,
	}
	local stBadge = Instance.new("TextLabel")
	stBadge.Size = UDim2.fromOffset(30, 12)
	stBadge.Position = UDim2.new(0.5, 0, 0, -2)
	stBadge.AnchorPoint = Vector2.new(0.5, 0)
	stBadge.BackgroundColor3 = Color3.fromRGB(132, 42, 186)
	stBadge.BorderSizePixel = 0
	stBadge.Text = "CHOÁNG"
	stBadge.TextColor3 = THEME.TextGold
	stBadge.Font = THEME.FontHead
	stBadge.TextSize = 7
	stBadge.Visible = false
	stBadge.ZIndex = 18
	stBadge.Parent = holder
	addCorner(stBadge, 4)
	tObj.StunBadge = stBadge
	if not isRestore then
		FN.spawnExplosionRing(cx, cy, 24, usedFreeTower and THEME.TextGreen or def.Accent)
		FN.spawnHitSparks(cx, cy, usedFreeTower and THEME.TextGreen or def.Accent, 4)
		if usedFreeTower then spawnFloatingText(cx, cy - 12, "ĐẶT FREE!", THEME.TextGreen) end
		TD.shakeTime = math.max(TD.shakeTime or 0, 0.08)
	end

	if def.Kind == "Barracks" then
		local bestRX, bestRY, bestD = cx, cy, 9999
		for cellKey, _ in pairs(TD.pathCells) do
			local px, py = string.match(cellKey, "(%d+)_(%d+)")
			if px and py then
				local wx, wy = cellCenter(tonumber(px), tonumber(py))
				local dd = math.sqrt((wx - cx)^2 + (wy - cy)^2)
				if dd < bestD then bestD = dd bestRX = wx bestRY = wy end
			end
		end
		tObj.RallyX, tObj.RallyY = bestRX, bestRY
		-- La co tap ket 3D (Rally Flag) tren duong di
		local flag = Instance.new("Frame")
		flag.Size = UDim2.fromOffset(20, 24)
		flag.AnchorPoint = Vector2.new(0.5, 0.85)
		flag.Position = UDim2.fromOffset(bestRX, bestRY)
		flag.BackgroundTransparency = 1
		flag.ZIndex = 15
		flag.Parent = UI.towerLayer
		local fBase = Instance.new("Frame")
		fBase.Size = UDim2.fromOffset(14, 6)
		fBase.Position = UDim2.new(0.5, 0, 1, -2)
		fBase.AnchorPoint = Vector2.new(0.5, 0.5)
		fBase.BackgroundColor3 = Color3.fromRGB(242, 198, 58)
		fBase.BackgroundTransparency = 0.25
		fBase.BorderSizePixel = 0
		fBase.ZIndex = 15
		fBase.Parent = flag
		addCorner(fBase, 99)
		local fPole = Instance.new("Frame")
		fPole.Size = UDim2.fromOffset(3, 20)
		fPole.Position = UDim2.new(0.5, -1, 0, 2)
		fPole.BackgroundColor3 = Color3.fromRGB(224, 188, 92)
		fPole.BorderSizePixel = 0
		fPole.ZIndex = 16
		fPole.Parent = flag
		addStroke(fPole, THEME.Outline, 1.0)
		local fCloth = Instance.new("Frame")
		fCloth.Size = UDim2.fromOffset(12, 9)
		fCloth.Position = UDim2.new(0.5, 1, 0, 2)
		fCloth.BackgroundColor3 = Color3.fromRGB(232, 54, 62)
		fCloth.BorderSizePixel = 0
		fCloth.ZIndex = 17
		fCloth.Parent = flag
		addCorner(fCloth, 2)
		addStroke(fCloth, THEME.TextGold, 1.2)
		tObj.FlagNode = flag
		tObj.Soldiers = {}
		local function spawnOneSoldier(ox, oy)
			local sn = Instance.new("Frame")
			sn.Size = UDim2.fromOffset(18, 18)
			sn.AnchorPoint = Vector2.new(0.5, 0.5)
			sn.Position = UDim2.fromOffset(tObj.X, tObj.Y)
			sn.BackgroundColor3 = Color3.fromRGB(64, 134, 218)
			sn.BorderSizePixel = 0
			sn.ZIndex = 16
			sn.Parent = UI.towerLayer
			addCorner(sn, 99)
			addStroke(sn, THEME.Outline, 1.5)
			addGradient(sn, Color3.fromRGB(118, 186, 246), Color3.fromRGB(36, 82, 164), 90)
			local plume = Instance.new("Frame")
			plume.Size = UDim2.fromOffset(8, 5)
			plume.Position = UDim2.new(0.5, 0, 0, -2)
			plume.AnchorPoint = Vector2.new(0.5, 0.5)
			plume.BackgroundColor3 = Color3.fromRGB(232, 62, 68)
			plume.BorderSizePixel = 0
			plume.ZIndex = 17
			plume.Parent = sn
			addCorner(plume, 3)
			local shield = Instance.new("Frame")
			shield.Size = UDim2.fromOffset(7, 10)
			shield.Position = UDim2.fromOffset(-3, 5)
			shield.BackgroundColor3 = Color3.fromRGB(242, 198, 58)
			shield.BorderSizePixel = 0
			shield.ZIndex = 18
			shield.Parent = sn
			addCorner(shield, 3)
			addStroke(shield, THEME.Outline, 1.1)
			local sword = Instance.new("Frame")
			sword.Size = UDim2.fromOffset(4, 13)
			sword.Position = UDim2.fromOffset(16, 1)
			sword.Rotation = 18
			sword.BackgroundColor3 = Color3.fromRGB(228, 236, 246)
			sword.BorderSizePixel = 0
			sword.ZIndex = 18
			sword.Parent = sn
			addCorner(sword, 2)
			addStroke(sword, THEME.Outline, 1.0)
			local sh = Instance.new("Frame")
			sh.Size = UDim2.fromOffset(18, 3)
			sh.Position = UDim2.fromOffset(0, -6)
			sh.BackgroundColor3 = Color3.fromRGB(72, 212, 108)
			sh.BorderSizePixel = 0
			sh.ZIndex = 18
			sh.Parent = sn
			addCorner(sh, 2)
			local hpMult = (tObj.Branch == "Bảo Vệ") and 2.15 or ((tObj.Branch == "Chiến Binh") and 1.25 or 1.0)
			local maxSHp = math.floor((120 + (tObj.Level or 1) * 55 + twPermLv * 20) * hpMult)
			table.insert(tObj.Soldiers, {
				X = tObj.X, Y = tObj.Y, TX = (tObj.RallyX or bestRX) + ox, TY = (tObj.RallyY or bestRY) + oy, OX = ox, OY = oy,
				HP = maxSHp, MaxHP = maxSHp, OutCombat = 0,
				AtkCd = 0, RespawnCd = 0, Alive = true, Node = sn, HpBar = sh, Shield = shield, Plume = plume
			})
		end
		tObj.AddSoldierFn = spawnOneSoldier
		spawnOneSoldier(-8, -4)
		spawnOneSoldier(8, 6)
	end
	addQuestProg("build", 1)
	table.insert(TD.towers, tObj)
	if not isRestore then
		FN.refreshAllBuffHalos()
		if UI.saveActiveMatchFn then UI.saveActiveMatchFn() end
	end
	holder.MouseButton1Click:Connect(function()
		TD.rallyTower = nil
		TD.pendingCell = nil
		TD.selectedTower = tObj
		updateHUD()
	end)
	closeBoardPopups()
	updateHUD()
	return tObj
end

local function getStageWaypoints(mp, stageNum)
	local st = math.clamp(tonumber(stageNum) or 1, 1, 7)
	if mp.Endless then
		local roll = math.random(0, #STAGE_PATH_VARIANTS)
		return (roll == 0) and mp.Waypoints or STAGE_PATH_VARIANTS[roll]
	end
	if st == 1 then return mp.Waypoints end
	local mapOff = 0
	for idx, m in ipairs(MAPS) do if m.Id == mp.Id then mapOff = idx - 1 break end end
	local vIdx = ((st - 2 + mapOff) % #STAGE_PATH_VARIANTS) + 1
	return STAGE_PATH_VARIANTS[vIdx]
end

local function buildMapBoard(mp)
	clearMatchLayers()
	TD.pathCells = {}
	TD.pathPoints = {}
	local activeWps = getStageWaypoints(mp, TD.stage or 1)
	for _, wp in ipairs(activeWps) do
		local cx, cy = cellCenter(wp[1], wp[2])
		table.insert(TD.pathPoints, { x = cx, y = cy })
	end
	local orderedMain = {}
	for w = 1, #activeWps - 1 do
		local a, b = activeWps[w], activeWps[w + 1]
		local dx = (b[1] > a[1]) and 1 or ((b[1] < a[1]) and -1 or 0)
		local dy = (b[2] > a[2]) and 1 or ((b[2] < a[2]) and -1 or 0)
		local cx, cy = a[1], a[2]
		while true do
			TD.pathCells[cx .. "_" .. cy] = true
			table.insert(orderedMain, { gx = cx, gy = cy, wpIdx = w + 1 })
			if cx == b[1] and cy == b[2] then break end
			cx += dx
			cy += dy
		end
	end
	-- So cong theo Do Kho: De = 1 cong | Binh Thuong = 2 cong | Kho = 3 cong (dat gon doc mep trai x=1)
	local pStart0 = TD.pathPoints[1]
	TD.portals = { { x = pStart0.x, y = pStart0.y, gx = activeWps[1][1], gy = activeWps[1][2], wpIdx = 2, prog = 0, customPath = nil, rim = Color3.fromRGB(238, 78, 102), core = Color3.fromRGB(228, 46, 78) } }
	local sideNeeded = (saveState.Difficulty == "hard") and 2 or ((saveState.Difficulty == "normal") and 1 or 0)
	if sideNeeded > 0 then
		local gy1 = activeWps[1][2]
		local freeRows = {}
		for r = 1, ROWS do
			if not TD.pathCells["1_" .. r] and math.abs(r - gy1) >= 2 then
				table.insert(freeRows, r)
			end
		end
		if #freeRows < sideNeeded then
			freeRows = {}
			for r = 1, ROWS do
				if not TD.pathCells["1_" .. r] then table.insert(freeRows, r) end
			end
		end
		local pickRows = {}
		if sideNeeded == 1 and #freeRows >= 1 then
			-- Chon o xa cong chinh nhat cho cong 2
			local bestR, bestDistR = freeRows[1], -1
			for _, r in ipairs(freeRows) do
				local dr = math.abs(r - gy1)
				if dr > bestDistR then bestDistR = dr bestR = r end
			end
			table.insert(pickRows, bestR)
		elseif sideNeeded >= 2 and #freeRows >= 2 then
			table.insert(pickRows, freeRows[1])
			table.insert(pickRows, freeRows[#freeRows])
		elseif #freeRows >= 1 then
			table.insert(pickRows, freeRows[1])
		end
		local sideStyles = {
			{ rim = Color3.fromRGB(196, 82, 246), core = Color3.fromRGB(148, 42, 224) },
			{ rim = Color3.fromRGB(246, 148, 48), core = Color3.fromRGB(224, 92, 28) },
		}
		for idxP, py in ipairs(pickRows) do
			-- Tim o duong di chinh gan nhat o nua dau ban do de noi nhanh vao
			local bestJoin, bestDist = nil, 999
			local maxSearch = math.max(4, math.floor(#orderedMain * 0.45))
			for oi = 2, maxSearch do
				local mc = orderedMain[oi]
				local md = math.abs(mc.gx - 1) + math.abs(mc.gy - py)
				if md < bestDist then bestDist = md bestJoin = mc end
			end
			if bestJoin then
				-- Danh dau nhanh noi tu (1, py) -> (bestJoin.gx, py) -> (bestJoin.gx, bestJoin.gy)
				local sx, sy = 1, py
				TD.pathCells[sx .. "_" .. sy] = true
				local stepX = (bestJoin.gx >= sx) and 1 or -1
				while sx ~= bestJoin.gx do
					sx += stepX
					TD.pathCells[sx .. "_" .. sy] = true
				end
				local stepY = (bestJoin.gy >= sy) and 1 or -1
				while sy ~= bestJoin.gy do
					sy += stepY
					TD.pathCells[sx .. "_" .. sy] = true
				end
				-- Xay dung duong di rieng cho cong nay: tu cong -> goc noi -> diem nhap -> phan con lai cua duong chinh
				local px0, py0 = cellCenter(1, py)
				local cxCorner, cyCorner = cellCenter(bestJoin.gx, py)
				local jx, jy = cellCenter(bestJoin.gx, bestJoin.gy)
				local cPath = { { x = px0, y = py0 } }
				if bestJoin.gx ~= 1 then table.insert(cPath, { x = cxCorner, y = cyCorner }) end
				if bestJoin.gy ~= py then table.insert(cPath, { x = jx, y = jy }) end
				for wi = bestJoin.wpIdx, #TD.pathPoints do
					table.insert(cPath, TD.pathPoints[wi])
				end
				local st = sideStyles[idxP] or sideStyles[1]
				table.insert(TD.portals, { x = px0, y = py0, gx = 1, gy = py, wpIdx = 2, prog = 0, customPath = cPath, rim = st.rim, core = st.core })
			end
		end
	end

	for x = 1, COLS do
		for y = 1, ROWS do
			local isPath = (TD.pathCells[x .. "_" .. y] == true)
			local tile = Instance.new("TextButton")
			tile.Size = UDim2.fromOffset(CELL, CELL)
			tile.Position = UDim2.fromOffset((x - 1) * CELL, (y - 1) * CELL)
			tile.Text = ""
			tile.AutoButtonColor = false
			tile.BorderSizePixel = 0
			tile.ZIndex = 5
			if isPath then
				tile.BackgroundColor3 = mp.PathCol
				tile.BorderSizePixel = 1
				tile.BorderColor3 = mp.PathBorder
				local bevel = Instance.new("Frame")
				bevel.Size = UDim2.new(1, 0, 0, 3)
				bevel.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
				bevel.BackgroundTransparency = 0.84
				bevel.BorderSizePixel = 0
				bevel.ZIndex = 6
				bevel.Parent = tile
				addGradient(tile, lightenCol(mp.PathCol, 0.08), darkenCol(mp.PathCol, 0.88), 90)
				local stPos = ((x + y) % 2 == 0) and {{0.30, 0.36, 11, 6}, {0.72, 0.68, 9, 5}} or {{0.68, 0.34, 10, 5}, {0.32, 0.68, 8, 5}}
				for _, sp in ipairs(stPos) do
					local stone = Instance.new("Frame")
					stone.Size = UDim2.fromOffset(sp[3], sp[4])
					stone.Position = UDim2.fromScale(sp[1], sp[2])
					stone.AnchorPoint = Vector2.new(0.5, 0.5)
					stone.BackgroundColor3 = mp.PathBorder
					stone.BackgroundTransparency = 0.45
					stone.BorderSizePixel = 0
					stone.ZIndex = 6
					stone.Parent = tile
					addCorner(stone, 3)
				end
				tile.MouseButton1Click:Connect(function()
					closeBoardPopups()
					if not TD.over and not TD.paused then
						local tx, ty = cellCenter(x, y)
						if TD.rallyTower then
							local rt = TD.rallyTower
							local dd = math.sqrt((tx - rt.X)^2 + (ty - rt.Y)^2)
							if dd <= rt.Range + 12 then
								rt.RallyX, rt.RallyY = tx, ty
								if rt.FlagNode and rt.FlagNode.Parent then
									rt.FlagNode.Position = UDim2.fromOffset(tx, ty)
								end
								if rt.Soldiers then
									for _, s in ipairs(rt.Soldiers) do
										s.TX = tx + (s.OX or 0)
										s.TY = ty + (s.OY or 0)
									end
								end
								TD.rallyTower = nil
								FN.spawnExplosionRing(tx, ty, 20, THEME.TextGold)
								showToast("Đã dời cờ tập kết lính!", THEME.TextGreen, 1.8)
							else
								showToast("Ô đường này nằm ngoài tầm Tháp Gọi Lính!", THEME.TextRed, 1.8)
							end
							updateHUD()
							return
						end
						if TD.trapMode == "spike" or TD.trapMode == "mine" then
							local trDef = TRAPS[TD.trapMode]
							local tStk = saveState.SkillStock[TD.trapMode] or 0
							if tStk > 0 then
								saveState.SkillStock[TD.trapMode] = tStk - 1
								addQuestProg("skill", 1)
								saveData()
								local trNode = GFX.buildTrapSprite(UI.trapLayer, trDef.Id, 8)
								trNode.Position = UDim2.fromOffset(tx, ty)
								table.insert(TD.traps, {
									Def = trDef, X = tx, Y = ty, Uses = trDef.Uses, Cd = 0, Node = trNode
								})
								FN.spawnExplosionRing(tx, ty, 18, trDef.Color)
							else
								showToast("Hết " .. trDef.Name .. "! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0)
							end
						end
					end
					updateHUD()
				end)
			else
				tile.BackgroundColor3 = ((x + y) % 2 == 0) and mp.Grass1 or mp.Grass2
				if (x * 7 + y * 13) % 4 == 0 then
					local dCol = mp.BossArena and Color3.fromRGB(228, 102, 52) or (mp.Endless and Color3.fromRGB(108, 212, 242) or Color3.fromRGB(108, 194, 96))
					local deco = Instance.new("Frame")
					deco.Size = UDim2.fromOffset(7, 4)
					deco.Position = UDim2.fromOffset(7 + ((x * 5) % 18), 8 + ((y * 7) % 18))
					deco.Rotation = ((x + y) % 2 == 0) and -18 or 18
					deco.BackgroundColor3 = dCol
					deco.BackgroundTransparency = 0.45
					deco.BorderSizePixel = 0
					deco.ZIndex = 6
					deco.Parent = tile
					addCorner(deco, 99)
					local deco2 = Instance.new("Frame")
					deco2.Size = UDim2.fromOffset(5, 3)
					deco2.Position = UDim2.fromOffset(11 + ((x * 5) % 18), 11 + ((y * 7) % 18))
					deco2.Rotation = -deco.Rotation
					deco2.BackgroundColor3 = lightenCol(dCol, 0.25)
					deco2.BackgroundTransparency = 0.50
					deco2.BorderSizePixel = 0
					deco2.ZIndex = 6
					deco2.Parent = tile
					addCorner(deco2, 99)
				end
				tile.MouseButton1Click:Connect(function()
					if TD.over or TD.paused then return end
					if TD.rallyTower then TD.rallyTower = nil end
					local obKey = x .. "_" .. y
					local ob = TD.obstacles[obKey]
					if ob then
						closeBoardPopups()
						updateHUD()
						showToast("Vật cản thiên nhiên — không thể phá hoặc xây lên!", THEME.TextMuted, 1.8)
						return
					end
					local existing = getTowerAt(x, y)
					if existing then
						TD.pendingCell = nil
						TD.selectedTower = existing
					else
						TD.selectedTower = nil
						TD.previewTowerIdx = nil
						if TD.quickBuildOn then
							buildTowerAt(x, y, TD.lastTowerIdx or 1)
							return
						end
						TD.pendingCell = { gx = x, gy = y }
					end
					updateHUD()
				end)
			end
			tile.Parent = UI.tileLayer
		end
	end

	-- Sinh chuong ngai vat (cay coi, hon da, nha nho, tinh the) tren cac o co trong
	local freeGrass = {}
	for gx = 1, COLS do
		for gy = 1, ROWS do
			if not TD.pathCells[gx .. "_" .. gy] then
				table.insert(freeGrass, { gx, gy })
			end
		end
	end
	local kinds = mp.BossArena and {"rock", "crystal", "tree", "house"} or (mp.Id == "desert" and {"tree", "cactus", "rock", "house"} or (mp.Id == "endless" and {"crystal", "tree", "rock", "crystal"} or {"tree", "tree", "rock", "house"}))
	for k = 1, math.min(14, #freeGrass) do
		local pick = table.remove(freeGrass, math.random(1, #freeGrass))
		local ox, oy = pick[1], pick[2]
		local oKind = kinds[((k - 1) % #kinds) + 1]
		local ocx, ocy = cellCenter(ox, oy)
		local obNode = Instance.new("Frame")
		obNode.Size = UDim2.fromOffset(CELL, CELL)
		obNode.Position = UDim2.fromOffset(ocx, ocy)
		obNode.AnchorPoint = Vector2.new(0.5, 0.5)
		obNode.BackgroundTransparency = 1
		obNode.ZIndex = 9
		obNode.Parent = UI.towerLayer
		GFX.buildObstacleSprite(obNode, oKind, 9, mp.Id)
		TD.obstacles[ox .. "_" .. oy] = { GX = ox, GY = oy, Kind = oKind, Node = obNode }
	end

	-- Cong xoan do xuat phat & Thanh tri xanh-vang chi tiet
	local pStart = TD.pathPoints[1]
	local pEnd = TD.pathPoints[#TD.pathPoints]
	-- Ve toan bo cong spawn da dat san o mep trai (TD.portals)
	TD.portalRoll = 0
	UI.portalVortices = {}
	for pIdx, pt in ipairs(TD.portals) do
		local gate = Instance.new("Frame")
		gate.Size = UDim2.fromOffset(pIdx == 1 and 36 or 32, pIdx == 1 and 36 or 32)
		gate.Position = UDim2.fromOffset(pt.x, pt.y)
		gate.AnchorPoint = Vector2.new(0.5, 0.5)
		gate.BackgroundColor3 = Color3.fromRGB(46, 36, 62)
		gate.BorderSizePixel = 0
		gate.ZIndex = 7
		gate.Parent = UI.tileLayer
		addCorner(gate, 11)
		addStroke(gate, pt.rim, 2.2)
		addGradient(gate, Color3.fromRGB(72, 46, 88), Color3.fromRGB(28, 18, 42), 135)
		for _, rp in ipairs({{0.14,0.14},{0.86,0.14},{0.14,0.86},{0.86,0.86}}) do
			local rune = Instance.new("Frame")
			rune.Size = UDim2.fromOffset(4, 4)
			rune.Position = UDim2.fromScale(rp[1], rp[2])
			rune.AnchorPoint = Vector2.new(0.5, 0.5)
			rune.BackgroundColor3 = Color3.fromRGB(255, 168, 88)
			rune.BorderSizePixel = 0
			rune.ZIndex = 8
			rune.Parent = gate
			addCorner(rune, 99)
		end
		local vortex = Instance.new("Frame")
		vortex.Size = UDim2.fromOffset(pIdx == 1 and 24 or 20, pIdx == 1 and 24 or 20)
		vortex.Position = UDim2.fromScale(0.5, 0.5)
		vortex.AnchorPoint = Vector2.new(0.5, 0.5)
		vortex.BackgroundColor3 = pt.core
		vortex.BorderSizePixel = 0
		vortex.ZIndex = 8
		vortex.Parent = gate
		addCorner(vortex, 8)
		addStroke(vortex, Color3.fromRGB(255, 188, 132), 1.6)
		addGradient(vortex, lightenCol(pt.core, 0.25), darkenCol(pt.core, 0.45), 45)
		local vCore = Instance.new("Frame")
		vCore.Size = UDim2.fromOffset(9, 9)
		vCore.Position = UDim2.fromScale(0.5, 0.5)
		vCore.AnchorPoint = Vector2.new(0.5, 0.5)
		vCore.Rotation = 45
		vCore.BackgroundColor3 = Color3.fromRGB(255, 224, 142)
		vCore.BorderSizePixel = 0
		vCore.ZIndex = 9
		vCore.Parent = vortex
		addCorner(vCore, 3)
		table.insert(UI.portalVortices, vortex)
		if pIdx == 1 then UI.portalVortex = vortex end
	end

	-- Thanh Tri 3D theo tung che do choi
	local cWallCol = (mp.Id == "desert") and Color3.fromRGB(204, 152, 82) or ((mp.Id == "citadel") and Color3.fromRGB(64, 58, 92) or ((mp.Id == "heroic_boss") and Color3.fromRGB(218, 214, 206) or ((mp.Id == "endless") and Color3.fromRGB(58, 44, 98) or Color3.fromRGB(168, 148, 122))))
	local cRoofCol = (mp.Id == "desert") and Color3.fromRGB(224, 126, 42) or ((mp.Id == "citadel") and Color3.fromRGB(178, 38, 62) or ((mp.Id == "heroic_boss") and Color3.fromRGB(236, 188, 48) or ((mp.Id == "endless") and Color3.fromRGB(186, 72, 236) or Color3.fromRGB(48, 142, 218))))
	local cGateCol = (mp.Id == "citadel") and Color3.fromRGB(224, 46, 58) or ((mp.Id == "endless") and Color3.fromRGB(196, 82, 242) or Color3.fromRGB(88, 52, 28))

	local castle = Instance.new("Frame")
	castle.Size = UDim2.fromOffset(38, 38)
	castle.Position = UDim2.fromOffset(pEnd.x, pEnd.y)
	castle.AnchorPoint = Vector2.new(0.5, 0.5)
	castle.BackgroundColor3 = cWallCol
	castle.BorderSizePixel = 0
	castle.ZIndex = 7
	castle.Parent = UI.tileLayer
	addCorner(castle, 8)
	addStroke(castle, THEME.TextGold, 2.2)
	addGradient(castle, lightenCol(cWallCol, 0.16), darkenCol(cWallCol, 0.68), 90)

	-- Thap canh 2 ben + thap giua cao
	for _, spInfo in ipairs({{0.18, 0.12, 10, 14}, {0.82, 0.12, 10, 14}, {0.5, 0.04, 12, 16}}) do
		local spire = Instance.new("Frame")
		spire.Size = UDim2.fromOffset(spInfo[3], spInfo[4])
		spire.Position = UDim2.fromScale(spInfo[1], spInfo[2])
		spire.AnchorPoint = Vector2.new(0.5, 0.5)
		spire.BackgroundColor3 = cRoofCol
		spire.BorderSizePixel = 0
		spire.ZIndex = 8
		spire.Parent = castle
		addCorner(spire, 4)
		addStroke(spire, THEME.Outline, 1.3)
		addGradient(spire, lightenCol(cRoofCol, 0.22), darkenCol(cRoofCol, 0.65), 90)
	end
	-- Co hieu vang tren dinh thap giua & 2 cua so sang
	local cFlag = Instance.new("Frame")
	cFlag.Size = UDim2.fromOffset(8, 5)
	cFlag.Position = UDim2.fromScale(0.62, -0.14)
	cFlag.AnchorPoint = Vector2.new(0.5, 0.5)
	cFlag.BackgroundColor3 = Color3.fromRGB(255, 212, 68)
	cFlag.BorderSizePixel = 0
	cFlag.ZIndex = 9
	cFlag.Parent = castle
	addCorner(cFlag, 2)
	for _, wx in ipairs({0.26, 0.74}) do
		local win = Instance.new("Frame")
		win.Size = UDim2.fromOffset(5, 7)
		win.Position = UDim2.fromScale(wx, 0.44)
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.BackgroundColor3 = Color3.fromRGB(255, 232, 136)
		win.BorderSizePixel = 0
		win.ZIndex = 8
		win.Parent = castle
		addCorner(win, 2)
	end
	local cGate = Instance.new("Frame")
	cGate.Size = UDim2.fromOffset(15, 16)
	cGate.Position = UDim2.fromScale(0.5, 0.74)
	cGate.AnchorPoint = Vector2.new(0.5, 0.5)
	cGate.BackgroundColor3 = cGateCol
	cGate.BorderSizePixel = 0
	cGate.ZIndex = 8
	cGate.Parent = castle
	addCorner(cGate, 6)
	addStroke(cGate, Color3.fromRGB(242, 198, 72), 1.4)
end

local function buildWaveQueue(waveNum)
	local q = {}
	local bossPool = { "boss", "cerberus", "lich_boss", "titan_boss", "dark_knight_boss", "phoenix_boss", "hero_boss" }
	if TD.map.Endless then
		local cnt = 7 + math.min(28, waveNum * 2)
		for i = 1, cnt do
			local k = "slime"
			if waveNum >= 2 and i % 4 == 0 then k = "spider"
			elseif waveNum >= 2 and i % 3 == 0 then k = "bat"
			elseif waveNum >= 3 and i % 5 == 0 then k = "skeleton"
			elseif waveNum >= 4 and i % 4 == 1 then k = "scorpion"
			elseif waveNum >= 5 and i % 6 == 0 then k = "orc"
			elseif waveNum >= 4 and i % 8 == 0 then k = "shielder"
			elseif waveNum >= 6 and i % 9 == 0 then k = "healer"
			elseif waveNum >= 7 and i % 7 == 0 then k = "golem" end
			table.insert(q, k)
		end
		if waveNum % 3 == 0 then
			local bIdx = math.min(#bossPool, math.floor(waveNum / 3))
			table.insert(q, bossPool[bIdx])
			table.insert(q, bossPool[math.max(1, bIdx - 1)])
		end
		return q
	end
	if TD.map.BossArena then
		local escorts = 4 + waveNum
		for i = 1, escorts do
			local k = (i % 4 == 0) and "orc" or ((i % 3 == 0) and "golem" or ((i % 2 == 0) and "scorpion" or "spider"))
			table.insert(q, k)
		end
		if waveNum == TD.map.Waves then
			table.insert(q, "phoenix_boss")
			table.insert(q, "hero_boss")
		elseif waveNum >= 8 then
			table.insert(q, "dark_knight_boss")
			table.insert(q, "phoenix_boss")
		elseif waveNum >= 6 then
			table.insert(q, "lich_boss")
			table.insert(q, "titan_boss")
		elseif waveNum >= 3 then
			table.insert(q, "cerberus")
			if (TD.stage or 1) >= 3 then table.insert(q, "boss") end
		else
			table.insert(q, "boss")
			if (TD.stage or 1) >= 3 then table.insert(q, "cerberus") end
		end
		return q
	end
	local count = 6 + waveNum * 2
	for i = 1, count do
		local kind = "slime"
		if waveNum >= 2 and i % 3 == 0 then kind = (i % 2 == 0) and "goblin" or "spider" end
		if waveNum >= 3 and i % 4 == 0 then kind = (i % 2 == 0) and "bat" or "skeleton" end
		if waveNum >= 5 and i % 5 == 0 then kind = (i % 2 == 0) and "knight" or "scorpion" end
		if waveNum >= 7 and i % 6 == 0 then kind = (i % 2 == 0) and "wraith" or "orc" end
		if waveNum >= 9 and i % 7 == 0 then kind = "golem" end
		table.insert(q, kind)
	end
	if waveNum % 5 == 0 or waveNum == TD.map.Waves then
		local bIdx = math.clamp(math.floor(waveNum / 4) + 1, 1, #bossPool)
		if waveNum == TD.map.Waves then bIdx = math.min(#bossPool, bIdx + 1) end
		table.insert(q, bossPool[bIdx])
		if (TD.stage or 1) >= 3 then
			table.insert(q, bossPool[math.max(1, bIdx - 1)])
		end
	end
	return q
end

UI.buildWaveQueueFn = buildWaveQueue

local function startNextWave(isAuto)
	if TD.over or TD.paused then return end
	if (not TD.map.Endless) and TD.wave >= TD.map.Waves then return end
	if TD.waveSpawning or #TD.enemies > 0 then
		if isAuto then return end
		local bonus = getEarlyWaveBonus()
		if bonus <= 0 then
			showToast("Chờ 3 giây sau khi gọi đợt để gọi sớm!", THEME.TextMuted, 1.4)
			return
		end
		TD.gold += bonus
		TD.wave += 1
		TD.lastWaveCallAt = os.clock()
		local nextQ = buildWaveQueue(TD.wave)
		for _, ek in ipairs(nextQ) do table.insert(TD.spawnQueue, ek) end
		TD.waveSpawning = true
		TD.spawnTimer = math.min(TD.spawnTimer or 0.2, 0.2)
		spawnFloatingText(COLS * CELL * 0.5, 46, "+" .. formatNum(bonus) .. " GỌI SỚM!", THEME.TextGold)
		showToast("Gọi sớm Đợt " .. TD.wave .. "! Thưởng +" .. formatNum(bonus) .. " Vàng!", THEME.TextGold, 2.2)
		updateHUD()
		return
	end
	TD.wave += 1
	TD.lastWaveCallAt = os.clock()
	TD.spawnQueue = buildWaveQueue(TD.wave)
	TD.waveSpawning = true
	TD.spawnTimer = 0.2
	local isBoss = (TD.wave % 5 == 0 or TD.wave == TD.map.Waves)
	showToast(isBoss and ("CẢNH BÁO BOSS ĐỢT " .. TD.wave .. "!") or ("Đợt quái " .. TD.wave .. " đang tiến vào!"), isBoss and THEME.TextRed or THEME.TextCyan, 2.2)
	updateHUD()
end

local function spawnEnemy(kind)
	local def = ENEMIES[kind] or ENEMIES.slime
	local stKeyInit = TD.map.Id .. "_" .. tostring(TD.stage)
	local maxDiffLv = math.clamp(saveState.StageDiffUnlocked[stKeyInit] or 1, 1, 3)
	local curDiffLv = (saveState.Difficulty == "hard") and 3 or ((saveState.Difficulty == "normal") and 2 or 1)
	if curDiffLv > maxDiffLv then
		saveState.Difficulty = DIFFICULTIES[maxDiffLv].Id
	end
	local diffDef = getDiffDef(saveState.Difficulty)
	local stageMult = 1 + ((TD.stage or 1) - 1) * 0.22
	local w0 = math.max(0, (TD.wave or 1) - 1)
	local scaleHP = (1 + w0 * 0.28 + (w0 * w0) * 0.014) * stageMult * (diffDef.HpMult or 1.0)
	local isElite = (TD.wave >= 6 and not def.Boss and math.random(1, 5) == 1)
	local maxHp = math.max(15, math.floor(def.HP * scaleHP * (isElite and 1.75 or 1.0)))
	local pList = (TD.portals and #TD.portals > 0) and TD.portals or { { x = TD.pathPoints[1].x, y = TD.pathPoints[1].y, wpIdx = 2, prog = 0 } }
	TD.portalRoll = ((TD.portalRoll or 0) % #pList) + 1
	local p0 = pList[TD.portalRoll]
	local node, body, hpFill, frostCoat, wingL, wingR, bodyStroke = GFX.buildEnemySprite(UI.enemyLayer, def, kind, 15)
	if isElite and bodyStroke then bodyStroke.Color = Color3.fromRGB(224, 92, 224) bodyStroke.Thickness = 2.4 end
	node.Position = UDim2.fromOffset(p0.x, p0.y)
	local eObj = {
		Kind = kind, Def = def, Elite = isElite, HP = maxHp, MaxHP = maxHp,
		X = p0.x, Y = p0.y, Path = p0.customPath, WpIdx = p0.wpIdx or 2, Progress = p0.prog or 0,
		SlowTimer = 0, SlowFactor = 1, PoisonTimer = 0, PoisonDps = 0, SprintTimer = 0, HitFlash = 0, BobPhase = math.random() * 6, SkillCd = 6.2,
		Node = node, Body = body, HpFill = hpFill, FrostCoat = frostCoat,
		WingL = wingL, WingR = wingR, Dead = false
	}
	table.insert(TD.enemies, eObj)
	if def.Boss then
		showBossWarning(def.Name)
		TD.shakeTime = math.max(TD.shakeTime or 0, 0.45)
	end
	return eObj
end

local function damageEnemy(e, dmg, slowFrac, slowDur, poisonDps, poisonDur, srcName, srcTower)
	if e.Dead then return end
	-- Quai Khien: giam 45% ST thuong; khac che boi Ban Tia, Laze Than, Loi Dien (xuyen khien)
	if e.Def.Shielded then
		if srcName == "Bắn Tỉa" or srcName == "Laze Thần" or srcName == "Lôi Điện" then
			if srcName == "Bắn Tỉa" and math.random(1, 3) == 1 then
				spawnFloatingText(e.X, e.Y - 14, "PHÁ KHIÊN!", THEME.TextCyan)
			end
		else
			dmg = dmg * 0.55
		end
	end
	-- Thap Lua phoi hop: quai dang bi thieu dot nhan them +15% sat thuong tu moi thap khac
	if (e.BurnTimer or 0) > 0 and srcName and srcName ~= "Tháp Lửa" then
		dmg = dmg * 1.15
	end
	local isCrit = false
	if srcName and dmg >= 8 and math.random(1, 100) <= 14 then
		isCrit = true
		dmg = math.floor(dmg * 1.65)
	end
	local actual = math.min(e.HP, dmg)
	if srcName and actual > 0 then
		TD.dmgByTower[srcName] = (TD.dmgByTower[srcName] or 0) + actual
		if srcTower then srcTower.TotalDmg = (srcTower.TotalDmg or 0) + actual; srcTower.HasFired = true end
		spawnDmgNumber(e.X, e.Y, math.max(1, math.floor(actual + 0.5)), isCrit)
	end
	e.HP -= dmg
	e.HitFlash = 0.10
	if slowFrac and slowDur and not e.Elite then
		e.SlowFactor = math.min(e.SlowFactor, 1 - slowFrac)
		e.SlowTimer = math.max(e.SlowTimer, slowDur)
		if srcName == "Băng Giá" then
			e.FrostHits = (e.FrostHits or 0) + 1
			if e.FrostHits >= 4 then
				e.FrostHits = 0
				e.SlowFactor = 0.02
				e.SlowTimer = math.max(e.SlowTimer, 1.15)
				FN.spawnExplosionRing(e.X, e.Y, 24, Color3.fromRGB(168, 246, 255))
				spawnFloatingText(e.X, e.Y - 14, "ĐÓNG BĂNG!", THEME.TextCyan)
			end
		end
	end
	if poisonDps and poisonDur then
		e.PoisonDps = math.max(e.PoisonDps, poisonDps)
		e.PoisonTimer = math.max(e.PoisonTimer, poisonDur)
	end
	if e.HP <= 0 then
		e.Dead = true
		TD.gold += e.Def.Reward
		TD.kills += 1
		saveState.TotalKills += 1
		addQuestProg("kills", 1)
		if e.Def.Boss then
			local bStars = math.max(5, math.floor(5 * (getDiffDef(saveState.Difficulty).StarMult or 1) + 0.5))
			saveState.Stars += bStars
			addQuestProg("boss", 1)
			spawnFloatingText(e.X, e.Y - 14, "+" .. bStars .. " Sao", THEME.TextPurple)
			if math.random(1, 100) <= 45 and FN.spawnLootDrop then FN.spawnLootDrop(e.X, e.Y, true) end
		elseif e.Elite and math.random(1, 100) <= 14 then
			if FN.spawnLootDrop then FN.spawnLootDrop(e.X, e.Y, false) end
		end
		-- Thap Doc: Quai chet khi dang dinh doc se no vung axit lan xung quanh
		if (e.PoisonTimer or 0) > 0 and not e._acidExploded then
			e._acidExploded = true
			local acidDmg = math.min(e.Def.Boss and 280 or 160, math.max(18, math.floor(e.MaxHP * 0.18)))
			FN.spawnExplosionRing(e.X, e.Y, 54, THEME.TextGreen)
			FN.spawnHitSparks(e.X, e.Y, Color3.fromRGB(142, 252, 86), 5)
			spawnFloatingText(e.X, e.Y - 14, "NỔ AXIT!", THEME.TextGreen)
			for _, oe in ipairs(TD.enemies) do
				if oe ~= e and not oe.Dead and math.sqrt((oe.X - e.X)^2 + (oe.Y - e.Y)^2) <= 58 then
					damageEnemy(oe, acidDmg, nil, nil, math.max(12, e.PoisonDps or 14), 3.5, "Tháp Độc")
				end
			end
		end
		FN.spawnDeathParticles(e.X, e.Y, e.Def.Color)
		spawnFloatingText(e.X, e.Y, "+" .. tostring(e.Def.Reward), THEME.TextGold)
		if e.Node and e.Node.Parent then e.Node:Destroy() end
		updateHUD()
	else
		e.HpFill.Size = UDim2.fromScale(math.clamp(e.HP / e.MaxHP, 0, 1), 1)
	end
end

getTowerBuffMults = function(t)
	local dmgBonus, rateBonus, rangeBonus = 0, 0, 0
	for _, other in ipairs(TD.towers) do
		if other.Def.Kind == "Buff" and other ~= t then
			local d = math.sqrt((other.X - t.X)^2 + (other.Y - t.Y)^2)
			if d <= other.Range then
				if other.BuffMode == "range" then
					rangeBonus = math.max(rangeBonus, other.BuffRange or 0.24)
					rateBonus = math.max(rateBonus, (other.BuffRate or 0.18) * 0.65)
				else
					dmgBonus = math.max(dmgBonus, other.BuffDmg or 0.28)
					rateBonus = math.max(rateBonus, other.BuffRate or 0.20)
				end
			end
		end
	end
	return 1 + dmgBonus, math.max(0.45, 1 - rateBonus), 1 + rangeBonus
end

local function fireTower(t, target, effDmg)
	local dmg = effDmg or t.Damage
	if not saveState.LowFx then
		for _, ob in ipairs(TD.towers) do
			if ob.Def.Kind == "Buff" and math.sqrt((ob.X - t.X)^2 + (ob.Y - t.Y)^2) <= ob.Range then
				FN.spawnBeamLine(ob.X, ob.Y, t.X, t.Y, (ob.BuffMode == "range") and THEME.TextCyan or THEME.TextGold, 1.5, 0.10)
				break
			end
		end
	end
	local radAng = math.atan2(target.Y - t.Y, target.X - t.X)
	local ang = math.deg(radAng)
	local mx, my = t.X + math.cos(radAng) * 15, t.Y + math.sin(radAng) * 15
	t.Turret.Rotation = ang
	-- Hoat anh giat nong sung (Recoil) + chop nong ruc ro
	t.Barrel.Position = UDim2.fromScale(0.38, 0.5)
	TweenService:Create(t.Barrel, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.55, 0.5)
	}):Play()
	FN.spawnMuzzleFlash(mx, my, t.Def.Accent, (t.Def.Kind == "Cannon" or t.Def.Kind == "Flame") and 15 or 11)

	if t.Def.Kind == "Lightning" then
		local hitSet = {}
		local curX, curY = mx, my
		local curTarget = target
		for _ = 1, (t.Def.Chain or 3) do
			if not curTarget or curTarget.Dead then break end
			hitSet[curTarget] = true
			FN.spawnLightningBolt(curX, curY, curTarget.X, curTarget.Y, Color3.fromRGB(96, 228, 255))
			FN.spawnHitSparks(curTarget.X, curTarget.Y, THEME.TextCyan, 3)
			local hitDmg = dmg
			if (curTarget.SlowTimer or 0) > 0 then
				hitDmg = dmg * 1.35
				FN.spawnExplosionRing(curTarget.X, curTarget.Y, 22, Color3.fromRGB(132, 224, 248))
				spawnFloatingText(curTarget.X, curTarget.Y - 12, "SIÊU DẪN!", THEME.TextCyan)
			end
			damageEnemy(curTarget, hitDmg, nil, nil, nil, nil, t.Def.Name, t)
			curX, curY = curTarget.X, curTarget.Y
			local nextBest, bestD = nil, 110
			for _, other in ipairs(TD.enemies) do
				if not other.Dead and not hitSet[other] then
					local d = math.sqrt((other.X - curX)^2 + (other.Y - curY)^2)
					if d < bestD then bestD = d nextBest = other end
				end
			end
			curTarget = nextBest
		end
		if (t.Level or 1) >= 4 then
			t.StormShots = (t.StormShots or 0) + 1
			if t.StormShots >= 10 then
				t.StormShots = 0
				FN.spawnStormCloud(t)
			end
			if not (t.StormBadge and t.StormBadge.Parent) and t.Node then
				local sb = Instance.new("TextLabel")
				sb.Size = UDim2.fromOffset(22, 11)
				sb.Position = UDim2.fromOffset(0, 0)
				sb.BackgroundColor3 = Color3.fromRGB(16, 32, 56)
				sb.BorderSizePixel = 0
				sb.TextColor3 = THEME.TextCyan
				sb.Font = THEME.FontHead
				sb.TextSize = 8
				sb.ZIndex = 17
				sb.Parent = t.Node
				addCorner(sb, 4)
				t.StormBadge = sb
			end
			if t.StormBadge then t.StormBadge.Text = tostring(t.StormShots) .. "/10" end
		end
	elseif t.Def.Kind == "Laser" then
		FN.spawnBeamLine(t.X, t.Y, target.X, target.Y, t.Def.Accent, 5, 0.22)
		FN.spawnExplosionRing(target.X, target.Y, 16, t.Def.Accent)
		local hitDmg = dmg
		if (target.PoisonTimer or 0) > 0 then
			hitDmg = dmg * 1.25
			FN.spawnExplosionRing(target.X, target.Y, 24, THEME.TextGreen)
			spawnFloatingText(target.X, target.Y - 12, "BÙNG ĐỘC!", THEME.TextGreen)
		end
		damageEnemy(target, hitDmg, nil, nil, nil, nil, t.Def.Name, t)
	elseif t.Def.Kind == "Sniper" then
		local isCrit = (math.random() < (t.Def.CritChance or 0.45))
		local armorPierce = (target.Def.Boss or (target.MaxHP or 0) >= 220) and 1.25 or 1.0
		local sDmg = (isCrit and (dmg * 3.0) or dmg) * armorPierce
		local sCol = isCrit and Color3.fromRGB(255, 58, 58) or Color3.fromRGB(255, 214, 92)
		FN.spawnBeamLine(mx, my, target.X, target.Y, sCol, isCrit and 5.0 or 2.8, 0.20)
		FN.spawnHitSparks(target.X, target.Y, sCol, isCrit and 6 or 3)
		if isCrit then
			FN.spawnExplosionRing(target.X, target.Y, 30, THEME.TextRed)
			spawnFloatingText(target.X, target.Y - 12, "HEADSHOT x3!", THEME.TextRed)
		else
			FN.spawnExplosionRing(target.X, target.Y, 13, THEME.TextGold)
		end
		damageEnemy(target, sDmg, nil, nil, nil, nil, t.Def.Name, t)
		-- Ban Tia Cap 3+: Dan xuyen them 1 muc tieu gan do (65% ST)
		if (t.Level or 1) >= 3 then
			local best2, bd2 = nil, 95
			for _, oe in ipairs(TD.enemies) do
				if oe ~= target and not oe.Dead then
					local d2 = math.sqrt((oe.X - target.X)^2 + (oe.Y - target.Y)^2)
					if d2 < bd2 then bd2 = d2 best2 = oe end
				end
			end
			if best2 then
				FN.spawnBeamLine(target.X, target.Y, best2.X, best2.Y, sCol, 2.2, 0.15)
				FN.spawnHitSparks(best2.X, best2.Y, sCol, 2)
				damageEnemy(best2, sDmg * 0.65, nil, nil, nil, nil, t.Def.Name, t)
			end
		end
	elseif t.Def.Kind == "Flame" then
		-- Phun hang lua chay ruc duoi mat duong di moi 0.5s + thieu dot vua phai
		local rad = t.Range + 14
		-- Tim cac o duong nam trong tam de trai hang lua duoi mat duong
		local fireSpots = {}
		for cellKey, _ in pairs(TD.pathCells) do
			local px, py = string.match(cellKey, "(%d+)_(%d+)")
			if px and py then
				local wx, wy = cellCenter(tonumber(px), tonumber(py))
				if math.sqrt((wx - t.X)^2 + (wy - t.Y)^2) <= rad then
					table.insert(fireSpots, { x = wx, y = wy })
				end
			end
		end
		if #fireSpots == 0 then
			table.insert(fireSpots, { x = target.X, y = target.Y })
		end
		-- Ve hang lua phu deu 100% moi o duong trong tam (lam muot chu ky VFX 0.38s de toc do 0.1s khong gay lag may)
		local nowVfx = os.clock()
		if (not t.LastFlameVfx) or (nowVfx - t.LastFlameVfx >= 0.38) then
			t.LastFlameVfx = nowVfx
		for _, sp in ipairs(fireSpots) do
			local patch = Instance.new("Frame")
			patch.Size = UDim2.fromOffset(CELL - 2, CELL - 2)
			patch.Position = UDim2.fromOffset(sp.x, sp.y)
			patch.AnchorPoint = Vector2.new(0.5, 0.5)
			patch.BackgroundColor3 = Color3.fromRGB(224, 58, 18)
			patch.BackgroundTransparency = 0.34
			patch.BorderSizePixel = 0
			patch.ZIndex = 9
			patch.Parent = UI.trapLayer
			addCorner(patch, 6)
			-- 3 ngon lua hinh thoi 3 tang mau (do cam -> vang cam -> loi trang vang)
			local fDefs = {
				{ ox = 0.26, oy = 0.56, sz = 14, col = Color3.fromRGB(246, 108, 22) },
				{ ox = 0.72, oy = 0.58, sz = 13, col = Color3.fromRGB(252, 152, 34) },
				{ ox = 0.50, oy = 0.44, sz = 16, col = Color3.fromRGB(255, 212, 68) },
			}
			for _, fd in ipairs(fDefs) do
				local fl = Instance.new("Frame")
				fl.Size = UDim2.fromOffset(fd.sz, fd.sz)
				fl.Position = UDim2.new(fd.ox, math.random(-2, 2), fd.oy, math.random(-3, 2))
				fl.AnchorPoint = Vector2.new(0.5, 0.5)
				fl.Rotation = 45 + math.random(-8, 8)
				fl.BackgroundColor3 = fd.col
				fl.BackgroundTransparency = 0.08
				fl.BorderSizePixel = 0
				fl.ZIndex = 10
				fl.Parent = patch
				addCorner(fl, 3)
			end
			local core = Instance.new("Frame")
			core.Size = UDim2.fromOffset(8, 8)
			core.Position = UDim2.fromScale(0.5, 0.54)
			core.AnchorPoint = Vector2.new(0.5, 0.5)
			core.Rotation = 45
			core.BackgroundColor3 = Color3.fromRGB(255, 246, 184)
			core.BorderSizePixel = 0
			core.ZIndex = 11
			core.Parent = patch
			addCorner(core, 2)
			TweenService:Create(patch, TweenInfo.new(0.54), { BackgroundTransparency = 0.92 }):Play()
			task.delay(0.55, function()
				if patch and patch.Parent then patch:Destroy() end
			end)
		end
		end
		local burnDps = math.floor(dmg * 0.45 + (t.Level or 1) * 8)
		for _, oe in ipairs(TD.enemies) do
			if not oe.Dead and math.sqrt((oe.X - t.X)^2 + (oe.Y - t.Y)^2) <= rad then
				local fDmg = dmg
				if (oe.SlowTimer or 0) > 0 then
					fDmg = dmg * 1.40
					if math.random(1, 3) == 1 then
						spawnFloatingText(oe.X, oe.Y - 12, "TAN CHẢY!", Color3.fromRGB(252, 168, 54))
					end
				end
				oe.BurnTimer = math.max(oe.BurnTimer or 0, t.Def.BurnDur or 3.6)
				oe.BurnDps = math.max(oe.BurnDps or 0, burnDps)
				oe.BurnSrc = t.Def.Name
				damageEnemy(oe, fDmg, nil, nil, nil, nil, t.Def.Name, t)
			end
		end
	else
		local pNode = Instance.new("Frame")
		pNode.Position = UDim2.fromOffset(mx, my)
		pNode.AnchorPoint = Vector2.new(0.5, 0.5)
		pNode.BorderSizePixel = 0
		pNode.ZIndex = 20
		pNode.Parent = UI.fxLayer
		if t.Def.Kind == "Arrow" then
			-- Mui ten vang co dau bac sac & duoi sang
			pNode.Size = UDim2.fromOffset(18, 4)
			pNode.Rotation = ang
			pNode.BackgroundColor3 = Color3.fromRGB(246, 208, 86)
			addCorner(pNode, 2)
			addStroke(pNode, THEME.Outline, 1.1)
			local head = Instance.new("Frame")
			head.Size = UDim2.fromOffset(6, 6)
			head.Position = UDim2.fromScale(0.95, 0.5)
			head.AnchorPoint = Vector2.new(0.5, 0.5)
			head.Rotation = 45
			head.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
			head.BorderSizePixel = 0
			head.ZIndex = 21
			head.Parent = pNode
			addCorner(head, 1)
		elseif t.Def.Kind == "Frost" then
			-- Mui bang pha le phat sang xanh ngoc
			pNode.Size = UDim2.fromOffset(16, 7)
			pNode.Rotation = ang
			pNode.BackgroundColor3 = Color3.fromRGB(102, 224, 255)
			addCorner(pNode, 4)
			addStroke(pNode, Color3.fromRGB(218, 250, 255), 1.2)
			local fCore = Instance.new("Frame")
			fCore.Size = UDim2.fromOffset(10, 3)
			fCore.Position = UDim2.fromScale(0.55, 0.5)
			fCore.AnchorPoint = Vector2.new(0.5, 0.5)
			fCore.BackgroundColor3 = Color3.fromRGB(242, 254, 255)
			fCore.BorderSizePixel = 0
			fCore.ZIndex = 21
			fCore.Parent = pNode
			addCorner(fCore, 99)
		elseif t.Def.Kind == "Cannon" then
			-- Dan phao sat ruc lua cam co duoi khoi lua
			pNode.Size = UDim2.fromOffset(14, 14)
			pNode.Rotation = ang
			pNode.BackgroundColor3 = Color3.fromRGB(48, 52, 64)
			addCorner(pNode, 99)
			addStroke(pNode, Color3.fromRGB(255, 142, 46), 1.8)
			local glow = Instance.new("Frame")
			glow.Size = UDim2.fromOffset(6, 6)
			glow.Position = UDim2.fromScale(0.32, 0.34)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.BackgroundColor3 = Color3.fromRGB(255, 224, 118)
			glow.BorderSizePixel = 0
			glow.ZIndex = 21
			glow.Parent = pNode
			addCorner(glow, 99)
		else
			-- Cau doc / nang luong phat sang 2 lop
			pNode.Size = UDim2.fromOffset(12, 12)
			pNode.BackgroundColor3 = t.Def.Accent
			addCorner(pNode, 99)
			addStroke(pNode, lightenCol(t.Def.Accent, 0.40), 1.5)
			local orb = Instance.new("Frame")
			orb.Size = UDim2.fromOffset(5, 5)
			orb.Position = UDim2.fromScale(0.4, 0.38)
			orb.AnchorPoint = Vector2.new(0.5, 0.5)
			orb.BackgroundColor3 = Color3.fromRGB(235, 255, 220)
			orb.BorderSizePixel = 0
			orb.ZIndex = 21
			orb.Parent = pNode
			addCorner(orb, 99)
		end
		table.insert(TD.projectiles, {
			X = mx, Y = my, Target = target, TX = target.X, TY = target.Y,
			Speed = t.Def.ProjSpeed or 320, Damage = dmg,
			Splash = t.Def.Splash, Slow = t.Def.Slow, SlowDur = t.Def.SlowDur,
			PoisonDps = t.Def.PoisonDps and (t.Def.PoisonDps * t.Level) or nil, PoisonDur = t.Def.PoisonDur,
			SrcName = t.Def.Name, SrcTower = t, Color = t.Def.Accent, Node = pNode
		})
		-- Cung Thu Cap 3+: Ban them mui ten thu 2 (65% ST); Nhanh Sieu Toc C4+: ban them mui thu 3 (55% ST)
		if t.Def.Kind == "Arrow" and (t.Level or 1) >= 3 then
			local extraCount = ((t.Level or 1) >= 4 and t.Branch == "Siêu Tốc") and 2 or 1
			local used = { [target] = true }
			for ai = 1, extraCount do
				local tgtExtra = target
				for _, oe in ipairs(TD.enemies) do
					if not used[oe] and not oe.Dead and math.sqrt((oe.X - t.X)^2 + (oe.Y - t.Y)^2) <= t.Range then
						tgtExtra = oe
						used[oe] = true
						break
					end
				end
				local pExtra = pNode:Clone()
				pExtra.Position = UDim2.fromOffset(mx + math.random(-5, 5), my + math.random(-5, 5))
				pExtra.Parent = UI.fxLayer
				table.insert(TD.projectiles, {
					X = mx, Y = my, Target = tgtExtra, TX = tgtExtra.X, TY = tgtExtra.Y,
					Speed = (t.Def.ProjSpeed or 320) * (1.04 + ai * 0.04), Damage = dmg * ((ai == 1) and 0.65 or 0.55),
					SrcName = t.Def.Name, SrcTower = t, Color = t.Def.Accent, Node = pExtra
				})
			end
		end
	end
end

function FN.saveActiveMatch()
	if not (TD.active and not TD.over and TD.map) then return end
	local tList = {}
	for _, t in ipairs(TD.towers) do
		table.insert(tList, {
			gx = t.GX, gy = t.GY, id = t.Def.Id, lv = t.Level, br = t.Branch,
			tm = t.TargetMode, bm = t.BuffMode, inv = t.Invested,
			dmg = t.Damage, rng = t.Range, fr = t.FireRate,
			bd = t.BuffDmg, brt = t.BuffRate, brg = t.BuffRange,
			rx = t.RallyX, ry = t.RallyY, tdmg = math.floor(t.TotalDmg or 0),
		})
	end
	local trList = {}
	for _, tr in ipairs(TD.traps) do
		table.insert(trList, { id = tr.Def.Id, x = tr.X, y = tr.Y, uses = tr.Uses })
	end
	saveState.SavedMatch = {
		mapIdx = saveState.SelectedMap,
		mapId = TD.map.Id,
		stage = TD.stage or 1,
		diff = saveState.Difficulty,
		wave = TD.wave or 0,
		gold = math.floor(TD.gold or 0),
		lives = TD.lives or 20,
		maxLives = TD.maxLives or 20,
		kills = TD.kills or 0,
		speedMult = TD.speedMult or 1,
		autoWave = TD.autoWave and true or false,
		towers = tList,
		traps = trList,
	}
	saveData()
end
UI.saveActiveMatchFn = FN.saveActiveMatch

function FN.clearSavedMatch()
	if saveState.SavedMatch ~= nil then
		saveState.SavedMatch = nil
		saveData()
	end
end

function FN.startNewMatch(keepSaved)
	if not keepSaved then FN.clearSavedMatch() end
	TD.map = MAPS[saveState.SelectedMap] or MAPS[1]
	local maxU = math.clamp(saveState.StageUnlocked[TD.map.Id] or 1, 1, 7)
	TD.stage = TD.map.Endless and 1 or math.clamp(saveState.SelectedStage or 1, 1, maxU)
	local diffDef = getDiffDef(saveState.Difficulty)
	TD.gold = TD.map.StartGold + (diffDef.GoldBonus or 0) + (TD.stage - 1) * 35 + (saveState.Upgrades.gold or 0) * 40
	TD.lives = (diffDef.Id == "hell") and 1 or (diffDef.Lives + (saveState.Upgrades.lives or 0) * 2)
	TD.maxLives = TD.lives
	TD.leaks = 0
	TD.healCd = 0
	TD.speedMult = 1
	TD.wave = 0
	TD.waveCleared = 0
	TD.kills = 0
	TD.waveSpawning = false
	TD.spawnQueue = {}
	TD.skillCd = 0
	TD.over = false
	TD.paused = false
	TD.active = true
	closeBoardPopups()
	UI.pauseLbl.Text = "II"
	UI.endCard.Visible = false
	UI.bossBarBg.Visible = false
	if UI.bossWarn then UI.bossWarn.Visible = false end
	TD.weatherTimer = 0.7
	TD.smokeTimer = 0.7
	TD.fxCount = 0
	TD.previewCacheKey = nil
	TD.lastDmgUi = 0
	UI.hudGroup.Visible = true
	UI.homeBtn.Visible = false
	UI.pauseBtn.Visible = true
	lobbyPage.Visible = false
	gamePage.Visible = true
	buildMapBoard(TD.map)
	TD.blizCd = 0
	TD.voidCd = 0
	TD.rageCd = 0
	TD.rageTimer = 0
	TD.voidHole = nil
	TD.dmgByTower = {}
	TD.trapMode = "none"
	UI.trapLbl.Text = "BẪY: TẮT"
	updateHUD()
end

function FN.resumeSavedMatch(sm)
	if not sm then FN.startNewMatch() return end
	if sm.mapIdx and MAPS[sm.mapIdx] then saveState.SelectedMap = sm.mapIdx end
	if sm.stage then saveState.SelectedStage = sm.stage end
	if sm.diff then saveState.Difficulty = sm.diff end
	FN.startNewMatch(true)
	TD.gold = sm.gold or TD.gold
	TD.lives = sm.lives or TD.lives
	TD.maxLives = sm.maxLives or TD.maxLives
	TD.wave = sm.wave or 0
	TD.kills = sm.kills or 0
	TD.speedMult = 1
	TD.autoWave = sm.autoWave and true or false
	if type(sm.towers) == "table" then
		for _, st in ipairs(sm.towers) do
			local tIdx = nil
			for idx, td in ipairs(TOWERS) do
				if td.Id == st.id then tIdx = idx break end
			end
			if tIdx then
				local t = buildTowerAt(st.gx, st.gy, tIdx, true)
				if t then
					t.Level = st.lv or 1
					t.Branch = st.br
					t.TargetMode = st.tm or "First"
					t.BuffMode = st.bm or "dmg"
					t.Invested = st.inv or t.Invested
					t.Damage = st.dmg or t.Damage
					t.Range = st.rng or t.Range
					t.FireRate = st.fr or t.FireRate
					t.BuffDmg = st.bd or t.BuffDmg
					t.BuffRate = st.brt or t.BuffRate
					t.BuffRange = st.brg or t.BuffRange
					t.TotalDmg = st.tdmg or 0
					if t.Def.Kind == "Barracks" and (t.Level or 1) >= 4 and t.Soldiers and #t.Soldiers < 3 and t.AddSoldierFn then t.AddSoldierFn(0, 10) end
					if t.LvTag then
						if t.Level == 4 and (t.Branch == "Hủy Diệt" or t.Branch == "Chiến Binh") then t.LvTag.Text = "C4A"
						elseif t.Level == 4 and (t.Branch == "Siêu Tốc" or t.Branch == "Bảo Vệ") then t.LvTag.Text = "C4B"
						else t.LvTag.Text = "C" .. tostring(t.Level) end
					end
					if t.BuffAura then t.BuffAura.Size = UDim2.fromOffset(t.Range * 2, t.Range * 2) end
					if st.rx and st.ry then
						t.RallyX, t.RallyY = st.rx, st.ry
						if t.FlagNode and t.FlagNode.Parent then t.FlagNode.Position = UDim2.fromOffset(st.rx, st.ry) end
						if t.Soldiers then
							local hpMult = (t.Branch == "Bảo Vệ") and 2.15 or ((t.Branch == "Chiến Binh") and 1.25 or 1.0)
							for _, s in ipairs(t.Soldiers) do
								s.MaxHP = math.floor((120 + t.Level * 55) * hpMult)
								s.HP = s.MaxHP
								s.TX = st.rx + (s.OX or 0)
								s.TY = st.ry + (s.OY or 0)
								if s.Shield and t.Branch == "Bảo Vệ" then s.Shield.Size = UDim2.fromOffset(9, 12) s.Shield.BackgroundColor3 = Color3.fromRGB(82, 218, 246) end
								if s.Plume and t.Branch == "Chiến Binh" then s.Plume.BackgroundColor3 = Color3.fromRGB(254, 198, 48) end
							end
						end
					end
					updateTowerVisual(t)
				end
			end
		end
	end
	if type(sm.traps) == "table" then
		for _, trd in ipairs(sm.traps) do
			local trDef = TRAPS[trd.id]
			if trDef and trd.x and trd.y then
				local trNode = GFX.buildTrapSprite(UI.trapLayer, trDef.Id, 8)
				trNode.Position = UDim2.fromOffset(trd.x, trd.y)
				table.insert(TD.traps, { Def = trDef, X = trd.x, Y = trd.y, Uses = trd.uses or trDef.Uses, Cd = 0, Node = trNode })
			end
		end
	end
	FN.refreshAllBuffHalos()
	updateHUD()
	showToast("Đã tiếp tục trận từ Đợt " .. tostring(TD.wave) .. "!", THEME.TextGreen, 2.2)
end

function FN.promptResumeOrRestart(sm)
	if UI.resumeOverlay and UI.resumeOverlay.Parent then UI.resumeOverlay:Destroy() end
	local ov = Instance.new("TextButton")
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
	ov.BackgroundTransparency = 0.40
	ov.Text = ""
	ov.AutoButtonColor = false
	ov.Active = true
	ov.Modal = true
	ov.BorderSizePixel = 0
	ov.ZIndex = 62
	ov.Parent = mainFrame

	local box = Instance.new("TextButton")
	box.Size = UDim2.fromOffset(416, 178)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
	box.Text = ""
	box.AutoButtonColor = false
	box.Active = true
	box.Modal = true
	box.BorderSizePixel = 0
	box.ZIndex = 63
	box.Parent = ov
	addCorner(box, 14)
	addStroke(box, THEME.TextGold, 2.2)

	local ttl = Instance.new("TextLabel")
	ttl.Size = UDim2.new(1, -24, 0, 26)
	ttl.Position = UDim2.fromOffset(12, 14)
	ttl.BackgroundTransparency = 1
	ttl.Text = "TIẾP TỤC TRẬN ĐANG CHƠI?"
	ttl.TextColor3 = THEME.TextGold
	ttl.Font = THEME.FontHead
	ttl.TextSize = 15
	ttl.ZIndex = 64
	ttl.Parent = box

	local mpName = (MAPS[sm.mapIdx] and MAPS[sm.mapIdx].Name) or "Bản đồ"
	local stTxt = (MAPS[sm.mapIdx] and MAPS[sm.mapIdx].Endless) and "Vô Tận" or ("Ải " .. tostring(sm.stage or 1))
	local tCnt = (type(sm.towers) == "table") and #sm.towers or 0
	local info = Instance.new("TextLabel")
	info.Size = UDim2.new(1, -28, 0, 56)
	info.Position = UDim2.fromOffset(14, 46)
	info.BackgroundTransparency = 1
	info.Text = string.format("%s (%s) • Đợt %d\nMáu: %d/%d • Vàng: %s • Tháp: %d", mpName, stTxt, sm.wave or 0, sm.lives or 20, sm.maxLives or 20, formatNum(sm.gold or 0), tCnt)
	info.TextColor3 = THEME.TextMain
	info.Font = THEME.FontBody
	info.TextSize = 12
	info.TextWrapped = true
	info.ZIndex = 64
	info.Parent = box

	local contB = makeArcadeBtn(box, "TIẾP TỤC", UDim2.fromOffset(180, 40), UDim2.fromOffset(18, 118), Color3.fromRGB(54, 214, 88), Color3.fromRGB(22, 146, 52), 10, { TextSize = 13, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 64, Depth = 4 })
	local newB  = makeArcadeBtn(box, "CHƠI LẠI TỪ ĐẦU", UDim2.fromOffset(180, 40), UDim2.fromOffset(218, 118), Color3.fromRGB(42, 172, 242), Color3.fromRGB(18, 92, 198), 10, { TextSize = 13, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 64, Depth = 4 })

	contB.MouseButton1Click:Connect(function()
		ov:Destroy()
		UI.resumeOverlay = nil
		FN.resumeSavedMatch(sm)
	end)
	newB.MouseButton1Click:Connect(function()
		ov:Destroy()
		UI.resumeOverlay = nil
		FN.startNewMatch()
	end)
	ov.MouseButton1Click:Connect(function()
		ov:Destroy()
		UI.resumeOverlay = nil
	end)
	UI.resumeOverlay = ov
end

function FN.goLobby()
	if TD.active and not TD.over then FN.saveActiveMatch() end
	TD.active = false
	TD.paused = false
	TD.rallyTower = nil
	TD.over = false
	if UI.pauseOverlay then UI.pauseOverlay.Visible = false end
	UI.hudGroup.Visible = false
	UI.homeBtn.Visible = false
	UI.pauseBtn.Visible = false
	gamePage.Visible = false
	lobbyPage.Visible = true
	refreshLobbyStats()
	clearMatchLayers(true)
end

-- ============================================================
-- KET NOI NUT BAM & VONG LAP CHINH (RENDERSTEPPED)
-- ============================================================
for i, pb in ipairs(popupBuildBtns) do
	pb.Btn.MouseEnter:Connect(function()
		if TD.pendingCell then
			local cx, cy = cellCenter(TD.pendingCell.gx, TD.pendingCell.gy)
			UI.rangeRing.Visible = true
			UI.rangeRing.Position = UDim2.fromOffset(cx, cy)
			UI.rangeRing.Size = UDim2.fromOffset(pb.Def.Range * 2, pb.Def.Range * 2)
		end
	end)
	pb.Btn.MouseButton1Click:Connect(function()
		if not TD.pendingCell then return end
		if TD.previewTowerIdx == i then
			buildTowerAt(TD.pendingCell.gx, TD.pendingCell.gy, i)
		else
			TD.previewTowerIdx = i
			updateHUD()
		end
	end)
end
UI.bpClose.MouseButton1Click:Connect(function()
	closeBoardPopups()
	updateHUD()
end)
UI.upClose.MouseButton1Click:Connect(function()
	closeBoardPopups()
	updateHUD()
end)

function FN.applyTowerUpgrade(branchName)
	local t = TD.selectedTower
	if not t then return end
	local cost = (t.Level >= 3) and (260 + (t.Level - 2) * 210) or math.floor(t.Def.UpgradeCost * t.Level)
	if TD.gold < cost then
		showToast("Cần " .. formatNum(cost) .. " Vàng để nâng cấp!", THEME.TextRed, 2.0)
		return
	end
	TD.gold -= cost
	t.Invested += cost
	local wasLv3Evo = (t.Level == 3 and not t.Branch and branchName ~= nil)
	t.Level += 1
	if wasLv3Evo and branchName == "Chiến Binh" then
		t.Branch = "Chiến Binh"
		t.Damage = t.Damage * 1.65
		t.FireRate = math.max(0.45, t.FireRate * 0.78)
		t.LvTag.Text = "C4A"
	elseif wasLv3Evo and branchName == "Bảo Vệ" then
		t.Branch = "Bảo Vệ"
		t.Damage = t.Damage * 1.20
		t.Range = t.Range * 1.12
		t.LvTag.Text = "C4B"
	elseif wasLv3Evo and branchName == "Hủy Diệt" then
		t.Branch = "Hủy Diệt"
		t.Damage = t.Damage * 1.50
		t.Range = t.Range * 1.08
		if t.Def.Kind == "Laser" then t.FireRate = math.min(t.FireRate, 0.28) end
		if t.Def.Kind == "Buff" then
			t.BuffDmg = math.min(0.65, (t.BuffDmg or 0.20) + 0.10)
			t.BuffRange = math.min(0.60, (t.BuffRange or 0.18) + 0.10)
		end
		t.LvTag.Text = "C4A"
	elseif wasLv3Evo and branchName == "Siêu Tốc" then
		t.Branch = "Siêu Tốc"
		t.Damage = t.Damage * 1.18
		t.Range = t.Range * 1.16
		t.FireRate = math.max(0.14, t.FireRate * 0.74)
		if t.Def.Kind == "Laser" then t.FireRate = math.min(t.FireRate, 0.22) end
		if t.Def.Kind == "Buff" then
			t.BuffRate = math.min(0.42, (t.BuffRate or 0.14) + 0.08)
			t.BuffRange = math.min(0.60, (t.BuffRange or 0.18) + 0.08)
		end
		t.LvTag.Text = "C4B"
	elseif t.Level > 3 then
		t.Damage = t.Damage * 1.18
		t.Range = math.min(math.max(230, (t.Def.Range or 150) + 80), t.Range + 3)
		if t.Def.Kind == "Buff" then
			t.BuffDmg = math.min(0.65, (t.BuffDmg or 0.20) + 0.04)
			t.BuffRange = math.min(0.60, (t.BuffRange or 0.18) + 0.04)
		end
		t.LvTag.Text = "C" .. tostring(t.Level)
	else
		t.Damage = t.Damage * 1.35
		t.Range = t.Range * 1.08
		t.FireRate = math.max((t.Def.FireRate <= 0.15) and 0.08 or 0.16, t.FireRate * 0.92)
		if t.Def.Kind == "Buff" then
			t.BuffDmg = (t.BuffDmg or 0.20) + 0.06
			t.BuffRange = (t.BuffRange or 0.18) + 0.06
			t.BuffRate = (t.BuffRate or 0.14) + 0.04
		end
		t.LvTag.Text = "C" .. tostring(t.Level)
	end
	if t.Level >= 3 then addQuestProg("tier3", 1) end
	if t.BuffAura then t.BuffAura.Size = UDim2.fromOffset(t.Range * 2, t.Range * 2) end
	if t.Soldiers then
		if (t.Level or 1) >= 4 and #t.Soldiers < 3 and t.AddSoldierFn then t.AddSoldierFn(0, 10) end
		local hpMult = (t.Branch == "Bảo Vệ") and 2.15 or ((t.Branch == "Chiến Binh") and 1.25 or 1.0)
		for _, s in ipairs(t.Soldiers) do
			s.MaxHP = math.floor((120 + t.Level * 55) * hpMult)
			if s.Shield and t.Branch == "Bảo Vệ" then s.Shield.Size = UDim2.fromOffset(9, 12) s.Shield.BackgroundColor3 = Color3.fromRGB(82, 218, 246) end
			if s.Plume and t.Branch == "Chiến Binh" then s.Plume.BackgroundColor3 = Color3.fromRGB(254, 198, 48) end
			if s.Alive then
				s.HP = s.MaxHP
				if s.HpBar then s.HpBar.Size = UDim2.fromOffset(18, 3) end
			end
		end
	end
	updateTowerVisual(t)
	FN.spawnExplosionRing(t.X, t.Y, 30, THEME.TextGold)
	FN.spawnHitSparks(t.X, t.Y, THEME.TextGold, 5)
	FN.refreshAllBuffHalos()
	local rem = (t.PendingMulti and t.PendingMulti > 1) and (t.PendingMulti - 1) or 0
	t.PendingMulti = nil
	if rem > 0 then
		FN.applyTowerUpgradeMulti(rem)
		return
	end
	FN.saveActiveMatch()
	showToast("Đã nâng " .. t.Def.Name .. " lên Cấp " .. t.Level .. (branchName and (" (" .. branchName .. ")") or "") .. "!", THEME.TextGreen, 2.0)
	updateHUD()
end

function FN.applyTowerUpgradeMulti(count)
	local n = count or 5
	local t = TD.selectedTower
	if not t then return end
	local totalCost = FN.getMultiUpgradeCost(t, n)
	if TD.gold < totalCost then
		showToast("Cần " .. formatNum(totalCost) .. " Vàng để nâng nhanh x" .. tostring(n) .. "!", THEME.TextRed, 2.0)
		return
	end
	-- Neu chua chon nhanh tien hoa (Cap 1..3) ma nang vuot qua Cap 3 -> dung o Cap 3 de hien nut HUY DIET / SIEU TOC truoc
	if (t.Level or 1) <= 3 and not t.Branch and ((t.Level or 1) + n) >= 4 then
		local preSteps = 3 - (t.Level or 1)
		if preSteps > 0 then
			local preCost = FN.getMultiUpgradeCost(t, preSteps)
			TD.gold -= preCost
			t.Invested += preCost
			for _ = 1, preSteps do
				t.Level += 1
				t.Damage = t.Damage * 1.35
				t.Range = t.Range * 1.08
				t.FireRate = math.max((t.Def.FireRate <= 0.15) and 0.08 or 0.16, t.FireRate * 0.92)
				if t.Def.Kind == "Buff" then
					t.BuffDmg = (t.BuffDmg or 0.20) + 0.06
					t.BuffRange = (t.BuffRange or 0.18) + 0.06
					t.BuffRate = (t.BuffRate or 0.14) + 0.04
				end
			end
			t.LvTag.Text = "C3"
			if t.BuffAura then t.BuffAura.Size = UDim2.fromOffset(t.Range * 2, t.Range * 2) end
			updateTowerVisual(t)
			FN.refreshAllBuffHalos()
		end
		t.PendingMulti = n - preSteps
		FN.spawnExplosionRing(t.X, t.Y, 28, THEME.TextGold)
		showToast("Hãy chọn nhánh tiến hóa để hoàn tất x" .. tostring(n) .. "!", THEME.TextGold, 2.2)
		updateHUD()
		return
	end
	TD.gold -= totalCost
	t.Invested += totalCost
	for _ = 1, n do
		local wasEvo = (t.Level == 3 and not t.Branch)
		t.Level += 1
		if wasEvo then
			t.Branch = (t.Def.Kind == "Barracks") and "Chiến Binh" or "Hủy Diệt"
			t.Damage = t.Damage * ((t.Def.Kind == "Barracks") and 1.65 or 1.50)
			t.Range = t.Range * 1.08
			if t.Def.Kind == "Laser" then t.FireRate = math.min(t.FireRate, 0.28) end
			if t.Def.Kind == "Barracks" then t.FireRate = math.max(0.45, t.FireRate * 0.78) end
			if t.Def.Kind == "Buff" then
				t.BuffDmg = math.min(0.65, (t.BuffDmg or 0.20) + 0.10)
				t.BuffRange = math.min(0.60, (t.BuffRange or 0.18) + 0.10)
			end
		elseif t.Level <= 3 then
			t.Damage = t.Damage * 1.35
			t.Range = t.Range * 1.08
			t.FireRate = math.max((t.Def.FireRate <= 0.15) and 0.08 or 0.16, t.FireRate * 0.92)
			if t.Def.Kind == "Buff" then
				t.BuffDmg = (t.BuffDmg or 0.20) + 0.06
				t.BuffRange = (t.BuffRange or 0.18) + 0.06
				t.BuffRate = (t.BuffRate or 0.14) + 0.04
			end
		else
			t.Damage = t.Damage * 1.18
			t.Range = math.min(math.max(230, (t.Def.Range or 150) + 80), t.Range + 3)
			if t.Def.Kind == "Buff" then
				t.BuffDmg = math.min(0.65, (t.BuffDmg or 0.20) + 0.04)
				t.BuffRange = math.min(0.60, (t.BuffRange or 0.18) + 0.04)
			end
		end
		if t.Level >= 4 and t.Def.Kind == "Barracks" and t.Soldiers and #t.Soldiers < 3 and t.AddSoldierFn then
			t.AddSoldierFn(0, 10)
		end
	end
	if t.Level >= 3 then addQuestProg("tier3", 1) end
	t.LvTag.Text = "C" .. tostring(t.Level)
	if t.BuffAura then t.BuffAura.Size = UDim2.fromOffset(t.Range * 2, t.Range * 2) end
	if t.Soldiers then
		local hpMult = (t.Branch == "Bảo Vệ") and 2.15 or ((t.Branch == "Chiến Binh") and 1.25 or 1.0)
		for _, s in ipairs(t.Soldiers) do
			s.MaxHP = math.floor((120 + t.Level * 55) * hpMult)
			if s.Alive then s.HP = s.MaxHP if s.HpBar then s.HpBar.Size = UDim2.fromOffset(18, 3) end end
		end
	end
	updateTowerVisual(t)
	FN.spawnExplosionRing(t.X, t.Y, (n >= 10) and 42 or 36, THEME.TextGold)
	FN.spawnHitSparks(t.X, t.Y, THEME.TextGold, (n >= 10) and 8 or 6)
	FN.refreshAllBuffHalos()
	FN.saveActiveMatch()
	showToast("Nâng nhanh " .. t.Def.Name .. " x" .. tostring(n) .. " → C" .. tostring(t.Level) .. "!", THEME.TextGold, 2.0)
	updateHUD()
end

function FN.spawnLootDrop(x, y, isBoss)
	TD.drops = TD.drops or {}
	local nowT = os.clock()
	if #TD.drops >= 3 then return end
	if (not isBoss) and TD.lastDropAt and (nowT - TD.lastDropAt < 8.0) then return end
	TD.lastDropAt = nowT
	local isSkill = isBoss and (math.random(1, 100) <= 38) or (math.random(1, 100) <= 18)

	-- Hop Qua 3D co nap, day ruy-bang chu thap, no dinh & hao quang lap lanh
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(30, 30)
	btn.Position = UDim2.fromOffset(x, y)
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 28
	btn.Parent = UI.fxLayer

	-- Bong do mem & vong hao quang duoi hop qua
	local halo = Instance.new("Frame")
	halo.Size = UDim2.fromOffset(32, 16)
	halo.Position = UDim2.new(0.5, 0, 0.86, 0)
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.BackgroundColor3 = isSkill and Color3.fromRGB(178, 86, 255) or Color3.fromRGB(255, 208, 64)
	halo.BackgroundTransparency = 0.55
	halo.BorderSizePixel = 0
	halo.ZIndex = 27
	halo.Parent = btn
	addCorner(halo, 99)

	-- Than hop qua 3D
	local bodyCol1 = isSkill and Color3.fromRGB(158, 62, 232) or Color3.fromRGB(224, 54, 62)
	local bodyCol2 = isSkill and Color3.fromRGB(92, 28, 162) or Color3.fromRGB(152, 24, 34)
	local ribCol   = isSkill and Color3.fromRGB(108, 242, 255) or Color3.fromRGB(255, 214, 68)
	local boxBody = Instance.new("Frame")
	boxBody.Size = UDim2.fromOffset(22, 17)
	boxBody.Position = UDim2.new(0.5, 0, 0.62, 0)
	boxBody.AnchorPoint = Vector2.new(0.5, 0.5)
	boxBody.BackgroundColor3 = bodyCol1
	boxBody.BorderSizePixel = 0
	boxBody.ZIndex = 28
	boxBody.Parent = btn
	addCorner(boxBody, 4)
	addStroke(boxBody, THEME.Outline, 1.5)
	addGradient(boxBody, bodyCol1, bodyCol2, 90)

	-- Ruy-bang doc & ngang tren than hop
	local ribV = Instance.new("Frame")
	ribV.Size = UDim2.new(0, 5, 1, 0)
	ribV.Position = UDim2.fromScale(0.5, 0.5)
	ribV.AnchorPoint = Vector2.new(0.5, 0.5)
	ribV.BackgroundColor3 = ribCol
	ribV.BorderSizePixel = 0
	ribV.ZIndex = 29
	ribV.Parent = boxBody

	local ribH = Instance.new("Frame")
	ribH.Size = UDim2.new(1, 0, 0, 4)
	ribH.Position = UDim2.fromScale(0.5, 0.52)
	ribH.AnchorPoint = Vector2.new(0.5, 0.5)
	ribH.BackgroundColor3 = ribCol
	ribH.BorderSizePixel = 0
	ribH.ZIndex = 29
	ribH.Parent = boxBody

	-- Nap hop qua noi khoi phia tren
	local lid = Instance.new("Frame")
	lid.Size = UDim2.fromOffset(25, 7)
	lid.Position = UDim2.new(0.5, 0, 0.28, 0)
	lid.AnchorPoint = Vector2.new(0.5, 0.5)
	lid.BackgroundColor3 = lightenCol(bodyCol1, 0.14)
	lid.BorderSizePixel = 0
	lid.ZIndex = 30
	lid.Parent = btn
	addCorner(lid, 3)
	addStroke(lid, THEME.Outline, 1.4)
	local lidRib = Instance.new("Frame")
	lidRib.Size = UDim2.new(0, 5, 1, 0)
	lidRib.Position = UDim2.fromScale(0.5, 0.5)
	lidRib.AnchorPoint = Vector2.new(0.5, 0.5)
	lidRib.BackgroundColor3 = ribCol
	lidRib.BorderSizePixel = 0
	lidRib.ZIndex = 31
	lidRib.Parent = lid

	-- No doi ruy-bang tren dinh nap
	for _, side in ipairs({-1, 1}) do
		local bow = Instance.new("Frame")
		bow.Size = UDim2.fromOffset(8, 5)
		bow.Position = UDim2.new(0.5, side * 4, 0.11, 0)
		bow.AnchorPoint = Vector2.new(0.5, 0.5)
		bow.Rotation = side * -22
		bow.BackgroundColor3 = ribCol
		bow.BorderSizePixel = 0
		bow.ZIndex = 31
		bow.Parent = btn
		addCorner(bow, 99)
		addStroke(bow, THEME.Outline, 1.0)
	end

	local dropObj = { Node = btn, Life = 9.0, IsSkill = isSkill, IsBoss = isBoss, X = x, Y = y, Collected = false }
	table.insert(TD.drops, dropObj)
	btn.MouseButton1Click:Connect(function()
		if dropObj.Collected or not TD.active then return end
		dropObj.Collected = true
		FN.spawnExplosionRing(x, y, 28, isSkill and THEME.TextPurple or THEME.TextGold)
		FN.spawnHitSparks(x, y, ribCol, 6)
		if isSkill then
			local pool = { {k="meteor", n="Thiên Thạch"}, {k="bliz", n="Bão Tuyết"}, {k="void", n="Hố Đen"} }
			local pick = pool[math.random(1, #pool)]
			saveState.SkillStock[pick.k] = (saveState.SkillStock[pick.k] or 0) + 1
			saveData()
			spawnFloatingText(x, y - 10, "+1 " .. pick.n .. "!", THEME.TextPurple)
		else
			local gVal = (isBoss and 130 or 65) + (TD.wave or 1) * 10
			TD.gold += gVal
			spawnFloatingText(x, y - 10, "+" .. formatNum(gVal) .. "!", THEME.TextGold)
		end
		if btn and btn.Parent then btn:Destroy() end
		updateHUD()
	end)
end

UI.upgBtn.MouseButton1Click:Connect(function() FN.applyTowerUpgrade(nil) end)
if UI.upg5Btn then UI.upg5Btn.MouseButton1Click:Connect(function() FN.applyTowerUpgradeMulti(5) end) end
if UI.upg10Btn then UI.upg10Btn.MouseButton1Click:Connect(function() FN.applyTowerUpgradeMulti(10) end) end
if UI.upgMaxBtn then
	UI.upgMaxBtn.MouseButton1Click:Connect(function()
		local t = TD.selectedTower
		if not t then return end
		local steps = FN.getMaxAffordableUpgrades(t)
		if steps > 0 then
			FN.applyTowerUpgradeMulti(steps)
		else
			showToast("Không đủ vàng để nâng cấp!", THEME.TextRed, 1.8)
		end
	end)
end
if UI.quickBuildBtn then
	UI.quickBuildBtn.MouseButton1Click:Connect(function()
		TD.quickBuildOn = not TD.quickBuildOn
		local qbDef = TOWERS[TD.lastTowerIdx or 1] or TOWERS[1]
		if TD.quickBuildOn then
			closeBoardPopups()
			showToast("Bật Xây Nhanh: chạm ô cỏ để đặt " .. qbDef.Name .. " ngay!", THEME.TextCyan, 2.0)
		else
			showToast("Đã tắt chế độ Xây Nhanh", THEME.TextMuted, 1.5)
		end
		updateHUD()
	end)
end
UI.evoABtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	FN.applyTowerUpgrade((t and t.Def.Kind == "Barracks") and "Chiến Binh" or "Hủy Diệt")
end)
UI.evoBBtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	FN.applyTowerUpgrade((t and t.Def.Kind == "Barracks") and "Bảo Vệ" or "Siêu Tốc")
end)

UI.rallyBtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	if not t or t.Def.Kind ~= "Barracks" then return end
	TD.rallyTower = t
	TD.selectedTower = nil
	TD.pendingCell = nil
	UI.upgradePopup.Visible = false
	showToast("Chạm vào ô ĐƯỜNG ĐI trong vòng tầm để cắm cờ lính!", THEME.TextGold, 2.4)
	updateHUD()
end)

UI.targetBtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	if not t or t.Def.Kind == "Barracks" then return end
	if t.Def.Kind == "Buff" then
		t.BuffMode = (t.BuffMode == "range") and "dmg" or "range"
		FN.refreshAllBuffHalos()
		if t.BuffAura then
			t.BuffAura.BackgroundColor3 = (t.BuffMode == "range") and Color3.fromRGB(64, 198, 232) or Color3.fromRGB(232, 196, 64)
		end
		showToast(t.BuffMode == "range" and "Tháp Buff chuyển sang: BUFF TẦM ĐÁNH!" or "Tháp Buff chuyển sang: BUFF SỨC MẠNH!", t.BuffMode == "range" and THEME.TextCyan or THEME.TextGold, 1.8)
		updateHUD()
		return
	end
	local order = { First = "Strong", Strong = "Weak", Weak = "First" }
	t.TargetMode = order[t.TargetMode or "First"] or "First"
	updateHUD()
end)

UI.autoBtn.MouseButton1Click:Connect(function()
	TD.autoWave = not TD.autoWave
	UI.autoLbl.Text = TD.autoWave and "TỰ GỌI: BẬT" or "TỰ GỌI: TẮT"
	showToast(TD.autoWave and "Đã bật tự động gọi đợt kế tiếp!" or "Đã tắt tự động gọi đợt.", THEME.TextCyan, 1.8)
end)


function FN.openPermUpgrades()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle("CÂY KỸ NĂNG", true)
	local tabRow = Instance.new("Frame")
	tabRow.Size = UDim2.new(1, 0, 0, 32)
	tabRow.BackgroundTransparency = 1
	tabRow.ZIndex = 53
	tabRow.Parent = UI.pmList
	local function openStarShop()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		FN.setModalTitle("CỬA HÀNG", true)

		local sc = Instance.new("ScrollingFrame")
		sc.Size = UDim2.new(1, 0, 0, 260)
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ScrollBarThickness = 5
		sc.ScrollBarImageColor3 = THEME.TextGold
		sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sc.CanvasSize = UDim2.new(0, 0, 0, 0)
		sc.ZIndex = 53
		sc.Parent = UI.pmList
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 6)
		lay.Parent = sc

		for _, it in ipairs(SHOP_SKILLS) do
			local qty = (it.Kind == "bag") and (saveState.Bag[it.Id] or 0) or (saveState.SkillStock[it.Id] or 0)
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 52)
			row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
			row.BorderSizePixel = 0
			row.ZIndex = 53
			row.Parent = sc
			addCorner(row, 9)
			addStroke(row, it.Color, 1.6)

			local u = getMapImageAsset(it.Img)
			if u then
				local ic = Instance.new("ImageLabel")
				ic.Size = UDim2.fromOffset(36, 36)
				ic.Position = UDim2.fromOffset(8, 8)
				ic.BackgroundTransparency = 1
				ic.Image = u
				ic.ScaleType = Enum.ScaleType.Fit
				ic.ZIndex = 54
				ic.Parent = row
			end

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.fromOffset(250, 20)
			nm.Position = UDim2.fromOffset(52, 5)
			nm.BackgroundTransparency = 1
			nm.Text = it.Name .. "  •  Đang có: x" .. tostring(qty)
			nm.TextColor3 = THEME.TextGold
			nm.Font = THEME.FontHead
			nm.TextSize = 11
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.ZIndex = 54
			nm.Parent = row

			local ds = Instance.new("TextLabel")
			ds.Size = UDim2.fromOffset(250, 20)
			ds.Position = UDim2.fromOffset(52, 26)
			ds.BackgroundTransparency = 1
			ds.Text = it.Desc
			ds.TextColor3 = THEME.TextMuted
			ds.Font = THEME.FontBody
			ds.TextSize = 10
			ds.TextXAlignment = Enum.TextXAlignment.Left
			ds.ZIndex = 54
			ds.Parent = row

			local buyB, _, buyFace = makeArcadeBtn(row, "", UDim2.fromOffset(118, 34), UDim2.new(1, -126, 0, 9),
				Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 8, { TextSize = 10, ZIndex = 54, Depth = 3 })
			FN.setCoinInline(buyFace or buyB, tostring(it.Cost), 56, { Prefix = "MUA", IconSize = 14, TextSize = 11, Color = Color3.fromRGB(255, 255, 255), NumColor = Color3.fromRGB(255, 240, 120), Gap = 4 })
			buyB.MouseButton1Click:Connect(function()
				if saveState.Stars < it.Cost then
					showToast("Cần " .. tostring(it.Cost) .. " Vàng để mua " .. it.Name .. "!", THEME.TextRed, 1.8)
					return
				end
				saveState.Stars -= it.Cost
				if it.Kind == "bag" then
					saveState.Bag[it.Id] = (saveState.Bag[it.Id] or 0) + 1
				else
					saveState.SkillStock[it.Id] = (saveState.SkillStock[it.Id] or 0) + 1
				end
				saveData()
				refreshLobbyStats()
				local newQty = (it.Kind == "bag") and (saveState.Bag[it.Id] or 0) or (saveState.SkillStock[it.Id] or 0)
				nm.Text = it.Name .. "  •  Đang có: x" .. tostring(newQty)
				FN.setModalTitle("CỬA HÀNG", true)
			end)
		end
		UI.pmOverlay.Visible = true
	end
	UI.openStarShop = openStarShop
	local tSkinBtn = makeArcadeBtn(tabRow, "MỞ CỬA HÀNG HIỆU ỨNG SAO", UDim2.fromOffset(290, 28), UDim2.new(0.5, -145, 0, 2), Color3.fromRGB(186, 68, 214), Color3.fromRGB(118, 32, 168), 8, { TextSize = 11, ZIndex = 54, Depth = 3 })
	tSkinBtn.MouseButton1Click:Connect(function()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		FN.setModalTitle("CỬA HÀNG SKIN", true)
		local backR = Instance.new("Frame")
		backR.Size = UDim2.new(1, 0, 0, 32)
		backR.BackgroundTransparency = 1
		backR.ZIndex = 53
		backR.Parent = UI.pmList
		local bkBtn = makeArcadeBtn(backR, "QUAY LẠI CÂY KỸ NĂNG", UDim2.fromOffset(220, 28), UDim2.new(0.5, -110, 0, 2), Color3.fromRGB(54, 148, 212), Color3.fromRGB(30, 86, 174), 8, { TextSize = 11, ZIndex = 54, Depth = 3 })
		bkBtn.MouseButton1Click:Connect(FN.openPermUpgrades)
		for _, sk in ipairs(TD_SKINS) do
			local owned = (saveState.OwnedSkins[sk.Id] == true)
			local eq = (saveState.EquippedSkin == sk.Id)
			local sRow = Instance.new("Frame")
			sRow.Size = UDim2.new(1, 0, 0, 48)
			sRow.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
			sRow.BorderSizePixel = 0
			sRow.ZIndex = 53
			sRow.Parent = UI.pmList
			addCorner(sRow, 9)
			addStroke(sRow, eq and THEME.TextGreen or (sk.Aura or Color3.fromRGB(78, 86, 134)), eq and 2 or 1.5)
			local sn = Instance.new("TextLabel")
			sn.Size = UDim2.fromOffset(296, 20)
			sn.Position = UDim2.fromOffset(10, 4)
			sn.BackgroundTransparency = 1
			sn.Text = sk.Name
			sn.TextColor3 = sk.Aura or THEME.TextMain
			sn.Font = THEME.FontHead
			sn.TextSize = 12
			sn.TextXAlignment = Enum.TextXAlignment.Left
			sn.ZIndex = 54
			sn.Parent = sRow
			local sd = Instance.new("TextLabel")
			sd.Size = UDim2.fromOffset(296, 18)
			sd.Position = UDim2.fromOffset(10, 24)
			sd.BackgroundTransparency = 1
			sd.Text = sk.Desc
			sd.TextColor3 = THEME.TextMuted
			sd.Font = THEME.FontBody
			sd.TextSize = 10
			sd.TextXAlignment = Enum.TextXAlignment.Left
			sd.ZIndex = 54
			sd.Parent = sRow
			local sBtn = makeArcadeBtn(
				sRow, eq and "ĐANG DÙNG" or (owned and "TRANG BỊ" or (tostring(sk.Cost) .. " Sao")),
				UDim2.fromOffset(112, 32), UDim2.new(1, -120, 0, 8),
				eq and Color3.fromRGB(64, 194, 92) or (owned and Color3.fromRGB(54, 148, 212) or Color3.fromRGB(214, 152, 42)),
				eq and Color3.fromRGB(28, 134, 58) or (owned and Color3.fromRGB(30, 86, 174) or Color3.fromRGB(162, 92, 18)),
				8, { TextSize = 10, ZIndex = 54, Depth = 3 }
			)
			sBtn.MouseButton1Click:Connect(function()
				if owned then
					saveState.EquippedSkin = sk.Id
					saveData()
					showToast("Đã trang bị Skin: " .. sk.Name, THEME.TextGreen, 2.0)
					FN.openPermUpgrades()
				elseif saveState.Stars >= sk.Cost then
					saveState.Stars -= sk.Cost
					saveState.OwnedSkins[sk.Id] = true
					saveState.EquippedSkin = sk.Id
					saveData()
					refreshLobbyStats()
					showToast("Đã mở khóa Skin: " .. sk.Name .. "!", THEME.TextGold, 2.5)
					FN.openPermUpgrades()
				else
					showToast("Cần " .. sk.Cost .. " Sao để mở Skin này!", THEME.TextRed, 2.0)
				end
			end)
		end
	end)
	for _, u in ipairs(PERM_UPGRADES) do
		local lv = saveState.Upgrades[u.Key] or 0
		local cost = u.BaseCost + lv * 10
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 48)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
		row.BorderSizePixel = 0
		row.ZIndex = 53
		row.Parent = UI.pmList
		addCorner(row, 10)
		addStroke(row, Color3.fromRGB(92, 106, 168), 1.8)
		addGradient(row, Color3.fromRGB(38, 44, 82), Color3.fromRGB(20, 24, 46), 90)

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.fromOffset(290, 20)
		nm.Position = UDim2.fromOffset(10, 6)
		nm.BackgroundTransparency = 1
		nm.Text = u.Name .. "  •  Cấp " .. tostring(lv) .. "/" .. tostring(u.Max)
		nm.TextColor3 = THEME.TextGold
		nm.Font = THEME.FontHead
		nm.TextSize = 12
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.ZIndex = 54
		nm.Parent = row

		local ds = Instance.new("TextLabel")
		ds.Size = UDim2.fromOffset(290, 22)
		ds.Position = UDim2.fromOffset(10, 28)
		ds.BackgroundTransparency = 1
		ds.Text = u.Desc
		ds.TextColor3 = THEME.TextMuted
		ds.Font = THEME.FontBody
		ds.TextSize = 11
		ds.TextXAlignment = Enum.TextXAlignment.Left
		ds.ZIndex = 54
		ds.Parent = row

		local isMax = (lv >= u.Max)
		local b = makeArcadeBtn(
			row, isMax and "MAX" or (tostring(cost) .. " Sao"),
			UDim2.fromOffset(118, 34), UDim2.new(1, -126, 0, 11),
			isMax and Color3.fromRGB(72, 82, 112) or Color3.fromRGB(64, 194, 92),
			isMax and Color3.fromRGB(48, 54, 78) or Color3.fromRGB(28, 134, 58),
			9, { TextSize = 11, ZIndex = 54, Depth = 3 }
		)
		b.MouseButton1Click:Connect(function()
			if isMax then return end
			if saveState.Stars < cost then
				showToast("Không đủ Sao! Chơi qua đợt để kiếm thêm Sao.", THEME.TextRed, 2.2)
				return
			end
			saveState.Stars -= cost
			saveState.Upgrades[u.Key] = lv + 1
			saveData()
			refreshLobbyStats()
			FN.openPermUpgrades()
		end)
	end
	UI.pmOverlay.Visible = true
end

-- Modal Nang Cap Sat Thuong Vinh Vien cho tung Thap (co do hoa thap dung tren be nang cap 3D)
function FN.openTowerUpgradeModal(tabName)
	local activeTab = (tabName == "skill") and "skill" or "tower"
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle(((activeTab == "tower") and "NÂNG CẤP THÁP" or "NÂNG CẤP KỸ NĂNG") .. " (C100)", true)

	-- Thanh 2 Tab chuyen doi qua lai: NANG CAP THAP | NANG CAP KY NANG
	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 32)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 53
	tabBar.Parent = UI.pmList

	local tTabBtn = makeArcadeBtn(
		tabBar, "NÂNG CẤP THÁP (C100)",
		UDim2.new(0.49, 0, 0, 28), UDim2.fromOffset(0, 2),
		(activeTab == "tower") and Color3.fromRGB(56, 178, 232) or Color3.fromRGB(46, 52, 82),
		(activeTab == "tower") and Color3.fromRGB(28, 108, 186) or Color3.fromRGB(28, 32, 54),
		8, { TextSize = 11, ZIndex = 54, Depth = 3, Stroke = (activeTab == "tower") and 2.0 or 1.3 }
	)
	local sTabBtn = makeArcadeBtn(
		tabBar, "NÂNG CẤP KỸ NĂNG (C100)",
		UDim2.new(0.49, 0, 0, 28), UDim2.new(0.51, 0, 0, 2),
		(activeTab == "skill") and Color3.fromRGB(168, 72, 232) or Color3.fromRGB(46, 52, 82),
		(activeTab == "skill") and Color3.fromRGB(108, 36, 178) or Color3.fromRGB(28, 32, 54),
		8, { TextSize = 11, ZIndex = 54, Depth = 3, Stroke = (activeTab == "skill") and 2.0 or 1.3 }
	)
	tTabBtn.MouseButton1Click:Connect(function() FN.openTowerUpgradeModal("tower") end)
	sTabBtn.MouseButton1Click:Connect(function() FN.openTowerUpgradeModal("skill") end)

	local sc = Instance.new("ScrollingFrame")
	sc.Size = UDim2.new(1, 0, 0, 222)
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 5
	sc.ScrollBarImageColor3 = THEME.TextGold
	sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	sc.ZIndex = 53
	sc.Parent = UI.pmList
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.Parent = sc

	local function calcPermCost(lv)
		return 20 + lv * 10
	end
	local function calcPermCostN(lv, n)
		local tot, steps = 0, math.min(n, 100 - lv)
		for k = 0, steps - 1 do tot += calcPermCost(lv + k) end
		return tot, steps
	end

	if activeTab == "tower" then
		local pedUrl = getMapImageAsset("icon_upg_pedestal")
		for _, tw in ipairs(TOWERS) do
			local lv = (saveState.TowerUpgrades and saveState.TowerUpgrades[tw.Id]) or 0
			local isBuff = (tw.Kind == "Buff")

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 62)
			row.BackgroundColor3 = Color3.fromRGB(26, 30, 56)
			row.BorderSizePixel = 0
			row.ZIndex = 53
			row.Parent = sc
			addCorner(row, 10)
			addStroke(row, tw.BaseCol, 1.7)
			addGradient(row, Color3.fromRGB(36, 40, 78), Color3.fromRGB(18, 20, 42), 90)

			local stageBox = Instance.new("Frame")
			stageBox.Size = UDim2.fromOffset(58, 52)
			stageBox.Position = UDim2.fromOffset(6, 5)
			stageBox.BackgroundColor3 = Color3.fromRGB(16, 19, 38)
			stageBox.BorderSizePixel = 0
			stageBox.ZIndex = 54
			stageBox.Parent = row
			addCorner(stageBox, 8)
			addStroke(stageBox, Color3.fromRGB(78, 86, 134), 1.3)

			if pedUrl then
				local ped = Instance.new("ImageLabel")
				ped.Size = UDim2.fromOffset(54, 40)
				ped.Position = UDim2.new(0.5, 0, 1, -2)
				ped.AnchorPoint = Vector2.new(0.5, 1)
				ped.BackgroundTransparency = 1
				ped.Image = pedUrl
				ped.ImageTransparency = 0.15
				ped.ScaleType = Enum.ScaleType.Fit
				ped.ZIndex = 54
				ped.Parent = stageBox
			end

			local twHolder = Instance.new("Frame")
			twHolder.Size = UDim2.fromOffset(36, 36)
			twHolder.Position = UDim2.fromScale(0.5, 0.44)
			twHolder.AnchorPoint = Vector2.new(0.5, 0.5)
			twHolder.BackgroundTransparency = 1
			twHolder.ZIndex = 56
			twHolder.Parent = stageBox
			GFX.buildTowerSprite(twHolder, tw, 34, 56)

			local lvBadge = Instance.new("TextLabel")
			lvBadge.Size = UDim2.fromOffset(34, 13)
			lvBadge.Position = UDim2.new(1, -2, 0, 2)
			lvBadge.AnchorPoint = Vector2.new(1, 0)
			lvBadge.BackgroundColor3 = Color3.fromRGB(22, 24, 46)
			lvBadge.BorderSizePixel = 0
			lvBadge.Text = "C" .. tostring(lv)
			lvBadge.TextColor3 = THEME.TextGold
			lvBadge.Font = Enum.Font.GothamBlack
			lvBadge.TextSize = 8
			lvBadge.ZIndex = 60
			lvBadge.Parent = stageBox
			addCorner(lvBadge, 4)
			addStroke(lvBadge, THEME.TextGold, 1.0)

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.fromOffset(210, 18)
			nm.Position = UDim2.fromOffset(72, 5)
			nm.BackgroundTransparency = 1
			nm.Text = tw.Name .. "  •  Cấp " .. tostring(lv) .. "/100"
			nm.TextColor3 = THEME.TextGold
			nm.Font = THEME.FontHead
			nm.TextSize = 11
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.ZIndex = 54
			nm.Parent = row

			local function getBonusStr(curLv)
				if isBuff then
					local curB = curLv * 3
					return (curLv >= 100) and ("Buff vĩnh viễn: +" .. curB .. "% (TỐI ĐA)") or ("Buff vĩnh viễn: +" .. curB .. "% → +" .. (curB + 3) .. "%")
				else
					local curD = math.floor(tw.Damage * (1 + curLv * 0.08) + 0.5)
					local nxtD = math.floor(tw.Damage * (1 + (curLv + 1) * 0.08) + 0.5)
					return (curLv >= 100) and ("ST gốc: " .. formatNum(curD) .. " (+" .. (curLv * 8) .. "% TỐI ĐA)") or ("ST gốc: " .. formatNum(curD) .. "→" .. formatNum(nxtD) .. " (+" .. (curLv * 8) .. "%)")
				end
			end

			local ds = Instance.new("TextLabel")
			ds.Size = UDim2.fromOffset(220, 16)
			ds.Position = UDim2.fromOffset(72, 23)
			ds.BackgroundTransparency = 1
			ds.Text = getBonusStr(lv)
			ds.TextColor3 = THEME.TextCyan
			ds.Font = THEME.FontBody
			ds.TextSize = 9
			ds.TextXAlignment = Enum.TextXAlignment.Left
			ds.ZIndex = 54
			ds.Parent = row

			local barBg = Instance.new("Frame")
			barBg.Size = UDim2.fromOffset(210, 8)
			barBg.Position = UDim2.fromOffset(72, 44)
			barBg.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
			barBg.BorderSizePixel = 0
			barBg.ZIndex = 54
			barBg.Parent = row
			addCorner(barBg, 4)
			local barFl = Instance.new("Frame")
			barFl.Size = UDim2.fromScale(math.clamp(lv / 100, 0, 1), 1)
			barFl.BackgroundColor3 = (lv >= 100) and THEME.TextGold or THEME.TextGreen
			barFl.BorderSizePixel = 0
			barFl.ZIndex = 55
			barFl.Parent = barBg
			addCorner(barFl, 4)

			local c1 = calcPermCost(lv)
			local c5, st5 = calcPermCostN(lv, 5)
			local uBtn, uLbl, uFace = makeArcadeBtn(
				row, "",
				UDim2.fromOffset(76, 34), UDim2.new(1, -152, 0, 14),
				Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 8, { TextSize = 10, ZIndex = 54, Depth = 3 }
			)
			local u5Btn, u5Lbl, u5Face = makeArcadeBtn(
				row, "",
				UDim2.fromOffset(68, 34), UDim2.new(1, -72, 0, 14),
				Color3.fromRGB(54, 178, 224), Color3.fromRGB(26, 98, 174), 8, { TextSize = 10, ZIndex = 54, Depth = 3 }
			)
			FN.setUpgBtnCoin(uFace or uBtn, uLbl, lv >= 100, "+1", c1, 56)
			FN.setUpgBtnCoin(u5Face or u5Btn, u5Lbl, lv >= 100, "+" .. tostring(st5), c5, 56)
			FN.setBtnAfford(uBtn, uFace, lv < 100 and saveState.Stars >= c1)
			FN.setBtnAfford(u5Btn, u5Face, lv < 100 and saveState.Stars >= c5)

			local function doTowerUp(stepCount)
				local curLv = (saveState.TowerUpgrades and saveState.TowerUpgrades[tw.Id]) or 0
				if curLv >= 100 then showToast(tw.Name .. " đã đạt tối đa Cấp 100!", THEME.TextGold, 1.8) return end
				local need, actualSteps = calcPermCostN(curLv, stepCount)
				if saveState.Stars < need then
					showToast("Cần " .. formatNum(need) .. " Vàng để nâng " .. tw.Name .. "!", THEME.TextRed, 1.8)
					return
				end
				saveState.Stars -= need
				saveState.TowerUpgrades[tw.Id] = curLv + actualSteps
				saveData()
				refreshLobbyStats()
				local nLv = curLv + actualSteps
				local nc1 = calcPermCost(nLv)
				local nc5, nst5 = calcPermCostN(nLv, 5)
				FN.setModalTitle("NÂNG CẤP THÁP (C100)", true)
				nm.Text = tw.Name .. "  •  Cấp " .. tostring(nLv) .. "/100"
				lvBadge.Text = "C" .. tostring(nLv)
				ds.Text = getBonusStr(nLv)
				barFl.Size = UDim2.fromScale(math.clamp(nLv / 100, 0, 1), 1)
				barFl.BackgroundColor3 = (nLv >= 100) and THEME.TextGold or THEME.TextGreen
				FN.setUpgBtnCoin(uFace or uBtn, uLbl, nLv >= 100, "+1", nc1, 56)
				FN.setUpgBtnCoin(u5Face or u5Btn, u5Lbl, nLv >= 100, "+" .. tostring(nst5), nc5, 56)
				FN.setBtnAfford(uBtn, uFace, nLv < 100 and saveState.Stars >= nc1)
				FN.setBtnAfford(u5Btn, u5Face, nLv < 100 and saveState.Stars >= nc5)
				TweenService:Create(twHolder, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(42, 42) }):Play()
				task.delay(0.15, function()
					if twHolder and twHolder.Parent then
						TweenService:Create(twHolder, TweenInfo.new(0.14), { Size = UDim2.fromOffset(36, 36) }):Play()
					end
				end)
			end
			uBtn.MouseButton1Click:Connect(function() doTowerUp(1) end)
			u5Btn.MouseButton1Click:Connect(function() doTowerUp(5) end)
		end
	else
		for _, sk in ipairs(SHOP_SKILLS) do
			local lv = (saveState.SkillUpgrades and saveState.SkillUpgrades[sk.Id]) or 0
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 62)
			row.BackgroundColor3 = Color3.fromRGB(26, 30, 56)
			row.BorderSizePixel = 0
			row.ZIndex = 53
			row.Parent = sc
			addCorner(row, 10)
			addStroke(row, sk.Color, 1.7)
			addGradient(row, Color3.fromRGB(36, 40, 78), Color3.fromRGB(18, 20, 42), 90)

			local icBox = Instance.new("Frame")
			icBox.Size = UDim2.fromOffset(58, 52)
			icBox.Position = UDim2.fromOffset(6, 5)
			icBox.BackgroundColor3 = Color3.fromRGB(16, 19, 38)
			icBox.BorderSizePixel = 0
			icBox.ZIndex = 54
			icBox.Parent = row
			addCorner(icBox, 8)
			addStroke(icBox, sk.Color, 1.4)

			local skUrl = getMapImageAsset(sk.Img)
			if skUrl then
				local im = Instance.new("ImageLabel")
				im.Size = UDim2.fromOffset(42, 42)
				im.Position = UDim2.fromScale(0.5, 0.5)
				im.AnchorPoint = Vector2.new(0.5, 0.5)
				im.BackgroundTransparency = 1
				im.Image = skUrl
				im.ScaleType = Enum.ScaleType.Fit
				im.ZIndex = 55
				im.Parent = icBox
			end

			local lvBadge = Instance.new("TextLabel")
			lvBadge.Size = UDim2.fromOffset(34, 13)
			lvBadge.Position = UDim2.new(1, -2, 0, 2)
			lvBadge.AnchorPoint = Vector2.new(1, 0)
			lvBadge.BackgroundColor3 = Color3.fromRGB(22, 24, 46)
			lvBadge.BorderSizePixel = 0
			lvBadge.Text = "C" .. tostring(lv)
			lvBadge.TextColor3 = THEME.TextGold
			lvBadge.Font = Enum.Font.GothamBlack
			lvBadge.TextSize = 8
			lvBadge.ZIndex = 60
			lvBadge.Parent = icBox
			addCorner(lvBadge, 4)
			addStroke(lvBadge, THEME.TextGold, 1.0)

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.fromOffset(210, 18)
			nm.Position = UDim2.fromOffset(72, 5)
			nm.BackgroundTransparency = 1
			nm.Text = sk.Name .. "  •  Cấp " .. tostring(lv) .. "/100"
			nm.TextColor3 = THEME.TextGold
			nm.Font = THEME.FontHead
			nm.TextSize = 11
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.ZIndex = 54
			nm.Parent = row

			local function getSkBonusStr(curLv)
				if sk.Id == "goldbag" then
					local curG = 1000 + curLv * 25
					return (curLv >= 100) and ("Nhận: " .. formatNum(curG) .. " (TỐI ĐA)") or ("Nhận: " .. formatNum(curG) .. " → " .. formatNum(curG + 25) .. ")")
				elseif sk.Id == "bliz" then
					return (curLv >= 100) and ("ST +" .. (curLv * 5) .. "% • Đóng băng 8.5s (TỐI ĐA)") or ("ST +" .. (curLv * 5) .. "% • Đóng băng +" .. string.format("%.2fs", curLv * 0.04))
				else
					return (curLv >= 100) and ("Sát thương kỹ năng: +" .. (curLv * 5) .. "% (TỐI ĐA)") or ("Sát thương: +" .. (curLv * 5) .. "% → +" .. ((curLv + 1) * 5) .. "%")
				end
			end

			local ds = Instance.new("TextLabel")
			ds.Size = UDim2.fromOffset(220, 16)
			ds.Position = UDim2.fromOffset(72, 23)
			ds.BackgroundTransparency = 1
			ds.Text = getSkBonusStr(lv)
			ds.TextColor3 = THEME.TextCyan
			ds.Font = THEME.FontBody
			ds.TextSize = 9
			ds.TextXAlignment = Enum.TextXAlignment.Left
			ds.ZIndex = 54
			ds.Parent = row

			local barBg = Instance.new("Frame")
			barBg.Size = UDim2.fromOffset(210, 8)
			barBg.Position = UDim2.fromOffset(72, 44)
			barBg.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
			barBg.BorderSizePixel = 0
			barBg.ZIndex = 54
			barBg.Parent = row
			addCorner(barBg, 4)
			local barFl = Instance.new("Frame")
			barFl.Size = UDim2.fromScale(math.clamp(lv / 100, 0, 1), 1)
			barFl.BackgroundColor3 = (lv >= 100) and THEME.TextGold or THEME.TextPurple
			barFl.BorderSizePixel = 0
			barFl.ZIndex = 55
			barFl.Parent = barBg
			addCorner(barFl, 4)

			local c1 = calcPermCost(lv)
			local c5, st5 = calcPermCostN(lv, 5)
			local uBtn, uLbl, uFace = makeArcadeBtn(
				row, "",
				UDim2.fromOffset(76, 34), UDim2.new(1, -152, 0, 14),
				Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 8, { TextSize = 10, ZIndex = 54, Depth = 3 }
			)
			local u5Btn, u5Lbl, u5Face = makeArcadeBtn(
				row, "",
				UDim2.fromOffset(68, 34), UDim2.new(1, -72, 0, 14),
				Color3.fromRGB(168, 72, 232), Color3.fromRGB(108, 36, 178), 8, { TextSize = 10, ZIndex = 54, Depth = 3 }
			)
			FN.setUpgBtnCoin(uFace or uBtn, uLbl, lv >= 100, "+1", c1, 56)
			FN.setUpgBtnCoin(u5Face or u5Btn, u5Lbl, lv >= 100, "+" .. tostring(st5), c5, 56)
			FN.setBtnAfford(uBtn, uFace, lv < 100 and saveState.Stars >= c1)
			FN.setBtnAfford(u5Btn, u5Face, lv < 100 and saveState.Stars >= c5)

			local function doSkillUp(stepCount)
				local curLv = (saveState.SkillUpgrades and saveState.SkillUpgrades[sk.Id]) or 0
				if curLv >= 100 then showToast(sk.Name .. " đã đạt tối đa Cấp 100!", THEME.TextGold, 1.8) return end
				local need, actualSteps = calcPermCostN(curLv, stepCount)
				if saveState.Stars < need then
					showToast("Cần " .. formatNum(need) .. " Vàng để nâng " .. sk.Name .. "!", THEME.TextRed, 1.8)
					return
				end
				saveState.Stars -= need
				saveState.SkillUpgrades[sk.Id] = curLv + actualSteps
				saveData()
				refreshLobbyStats()
				local nLv = curLv + actualSteps
				local nc1 = calcPermCost(nLv)
				local nc5, nst5 = calcPermCostN(nLv, 5)
				FN.setModalTitle("NÂNG CẤP KỸ NĂNG (C100)", true)
				nm.Text = sk.Name .. "  •  Cấp " .. tostring(nLv) .. "/100"
				lvBadge.Text = "C" .. tostring(nLv)
				ds.Text = getSkBonusStr(nLv)
				barFl.Size = UDim2.fromScale(math.clamp(nLv / 100, 0, 1), 1)
				barFl.BackgroundColor3 = (nLv >= 100) and THEME.TextGold or THEME.TextPurple
				FN.setUpgBtnCoin(uFace or uBtn, uLbl, nLv >= 100, "+1", nc1, 56)
				FN.setUpgBtnCoin(u5Face or u5Btn, u5Lbl, nLv >= 100, "+" .. tostring(nst5), nc5, 56)
				FN.setBtnAfford(uBtn, uFace, nLv < 100 and saveState.Stars >= nc1)
				FN.setBtnAfford(u5Btn, u5Face, nLv < 100 and saveState.Stars >= nc5)
				TweenService:Create(icBox, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(62, 56) }):Play()
				task.delay(0.15, function()
					if icBox and icBox.Parent then
						TweenService:Create(icBox, TweenInfo.new(0.14), { Size = UDim2.fromOffset(58, 52) }):Play()
					end
				end)
			end
			uBtn.MouseButton1Click:Connect(function() doSkillUp(1) end)
			u5Btn.MouseButton1Click:Connect(function() doSkillUp(5) end)
		end
	end
	UI.pmOverlay.Visible = true
end
if UI.upgLobbyBtn then UI.upgLobbyBtn.MouseButton1Click:Connect(FN.openTowerUpgradeModal) end

-- Modal Ruong Moc Sao Ai (bam vao o Sao 0/84 ngoai Sanh)
function FN.openStarMilestoneModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	local totalSt = 0
	for _, stv in pairs(saveState.StageStars) do totalSt += (tonumber(stv) or 0) end
	FN.setModalTitle("RƯƠNG MỐC SAO ẢI  •  " .. tostring(totalSt) .. " / 84 Sao", false)

	local sc = Instance.new("ScrollingFrame")
	sc.Size = UDim2.new(1, 0, 0, 260)
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 5
	sc.ScrollBarImageColor3 = THEME.TextGold
	sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	sc.ZIndex = 53
	sc.Parent = UI.pmList
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.Parent = sc

	local MILESTONES = {
		{ Goal = 15, Gold = 80,  meteor = 2, goldbag = 2, Desc = "+80 Vàng, +2 Thiên Thạch, +2 Túi Vàng" },
		{ Goal = 30, Gold = 150, bliz = 3, spike = 3, goldbag = 2, Desc = "+150 Vàng, +3 Bão Tuyết, +3 Bẫy Gai, +2 Túi Vàng" },
		{ Goal = 50, Gold = 260, void = 4, mine = 4, goldbag = 3, Desc = "+260 Vàng, +4 Hố Đen, +4 Mìn Nổ, +3 Túi Vàng" },
		{ Goal = 70, Gold = 420, meteor = 5, void = 5, goldbag = 5, Desc = "+420 Vàng, +5 Thiên Thạch, +5 Hố Đen, +5 Túi Vàng" },
		{ Goal = 84, Gold = 800, meteor = 10, bliz = 10, void = 10, spike = 10, mine = 10, goldbag = 10, Desc = "+800 Vàng & +10 tất cả Kỹ Năng, Bẫy, Túi Vàng!" },
	}
	local starUrl = getMapImageAsset("icon_star3d")
	for _, ms in ipairs(MILESTONES) do
		local key = tostring(ms.Goal)
		local claimed = (saveState.StarMilestones[key] == true)
		local ready = (totalSt >= ms.Goal) and not claimed

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 52)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
		row.BorderSizePixel = 0
		row.ZIndex = 53
		row.Parent = sc
		addCorner(row, 10)
		local rSt = addStroke(row, ready and THEME.TextGreen or Color3.fromRGB(78, 86, 134), 1.6)

		if starUrl then
			local ic = Instance.new("ImageLabel")
			ic.Size = UDim2.fromOffset(30, 30)
			ic.Position = UDim2.fromOffset(10, 11)
			ic.BackgroundTransparency = 1
			ic.Image = starUrl
			ic.ScaleType = Enum.ScaleType.Fit
			ic.ZIndex = 54
			ic.Parent = row
		end

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.fromOffset(296, 18)
		nm.Position = UDim2.fromOffset(48, 6)
		nm.BackgroundTransparency = 1
		nm.Text = "Mốc " .. tostring(ms.Goal) .. " Sao  (" .. tostring(math.min(totalSt, ms.Goal)) .. "/" .. tostring(ms.Goal) .. ")"
		nm.TextColor3 = THEME.TextGold
		nm.Font = THEME.FontHead
		nm.TextSize = 11
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.ZIndex = 54
		nm.Parent = row

		local ds = Instance.new("TextLabel")
		ds.Size = UDim2.fromOffset(296, 18)
		ds.Position = UDim2.fromOffset(48, 26)
		ds.BackgroundTransparency = 1
		ds.Text = ms.Desc
		ds.TextColor3 = THEME.TextMuted
		ds.Font = THEME.FontBody
		ds.TextSize = 9
		ds.TextXAlignment = Enum.TextXAlignment.Left
		ds.ZIndex = 54
		ds.Parent = row

		local cBtn, cLbl = makeArcadeBtn(
			row, claimed and "ĐÃ NHẬN" or (ready and "NHẬN QUÀ" or "CHƯA ĐỦ"),
			UDim2.fromOffset(96, 32), UDim2.new(1, -104, 0, 10),
			ready and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(72, 82, 112),
			ready and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(48, 54, 78),
			8, { TextSize = 10, ZIndex = 54, Depth = 3 }
		)
		cBtn.MouseButton1Click:Connect(function()
			if saveState.StarMilestones[key] or totalSt < ms.Goal then return end
			saveState.StarMilestones[key] = true
			saveState.Stars += (ms.Gold or 0)
			for _, sk in ipairs({"meteor", "bliz", "void", "spike", "mine"}) do
				if ms[sk] then saveState.SkillStock[sk] = (saveState.SkillStock[sk] or 0) + ms[sk] end
			end
			if ms.goldbag then saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + ms.goldbag end
			saveData()
			refreshLobbyStats()
			cLbl.Text = "ĐÃ NHẬN"
			rSt.Color = Color3.fromRGB(78, 86, 134)
			showToast("NHẬN RƯƠNG MỐC " .. tostring(ms.Goal) .. " SAO: " .. ms.Desc, THEME.TextGold, 3.0)
		end)
	end
	UI.pmOverlay.Visible = true
end
if UI.lobbyStarBtn then UI.lobbyStarBtn.MouseButton1Click:Connect(FN.openStarMilestoneModal) end

UI.shopBtn.MouseButton1Click:Connect(function()
	if not UI.openStarShop then FN.openPermUpgrades() end
	if UI.openStarShop then UI.openStarShop() end
end)
UI.pmClose.MouseButton1Click:Connect(function() UI.pmOverlay.Visible = false end)

-- Modal Nhiem Vu Kiem Sao (dung chung pmOverlay gon gang)
function FN.openStarQuests()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle("NHIỆM VỤ", true)
	local qScroll = Instance.new("ScrollingFrame")
	qScroll.Size = UDim2.new(1, 0, 0, 260)
	qScroll.BackgroundTransparency = 1
	qScroll.BorderSizePixel = 0
	qScroll.ScrollBarThickness = 5
	qScroll.ScrollBarImageColor3 = THEME.TextGold
	qScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	qScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	qScroll.ZIndex = 53
	qScroll.Parent = UI.pmList
	local qLay = Instance.new("UIListLayout")
	qLay.Padding = UDim.new(0, 6)
	qLay.Parent = qScroll
	local allDone = true
	for _, q in ipairs(saveState.Quests) do
		if not q.Claimed then allDone = false end
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 44)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
		row.BorderSizePixel = 0
		row.ZIndex = 53
		row.Parent = qScroll
		addCorner(row, 9)
		local rowStroke = addStroke(row, (q.Progress >= q.Goal and not q.Claimed) and THEME.TextGreen or Color3.fromRGB(74, 82, 128), 1.5)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.fromOffset(306, 20)
		tLbl.Position = UDim2.fromOffset(10, 4)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = q.Title .. "  (" .. math.min(q.Progress, q.Goal) .. "/" .. q.Goal .. ")"
		tLbl.TextColor3 = THEME.TextMain
		tLbl.Font = THEME.FontHead
		tLbl.TextSize = 11
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.ZIndex = 54
		tLbl.Parent = row

		local qBarBg = Instance.new("Frame")
		qBarBg.Size = UDim2.fromOffset(296, 8)
		qBarBg.Position = UDim2.fromOffset(10, 28)
		qBarBg.BackgroundColor3 = Color3.fromRGB(16, 18, 36)
		qBarBg.BorderSizePixel = 0
		qBarBg.ZIndex = 54
		qBarBg.Parent = row
		addCorner(qBarBg, 4)
		local qBarFl = Instance.new("Frame")
		qBarFl.Size = UDim2.fromScale(math.clamp(q.Progress / math.max(1, q.Goal), 0, 1), 1)
		qBarFl.BackgroundColor3 = (q.Progress >= q.Goal) and THEME.TextGreen or THEME.TextGold
		qBarFl.BorderSizePixel = 0
		qBarFl.ZIndex = 55
		qBarFl.Parent = qBarBg
		addCorner(qBarFl, 4)

		local canClaim = (q.Progress >= q.Goal) and not q.Claimed
		local btn, btnLbl, btnFace = makeArcadeBtn(
			row, q.Claimed and "ĐÃ NHẬN" or "",
			UDim2.fromOffset(106, 30), UDim2.new(1, -114, 0, 7),
			canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(72, 82, 112),
			canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(48, 54, 78),
			8, { TextSize = 11, ZIndex = 54, Depth = 3 }
		)
		if not q.Claimed then
			FN.setCoinInline(btnFace or btn, "+" .. tostring(q.Reward), 56, { IconSize = 14, TextSize = 11, NumColor = Color3.fromRGB(255, 240, 120), Gap = 4 })
		end
		btn.MouseButton1Click:Connect(function()
			if q.Claimed or q.Progress < q.Goal then return end
			q.Claimed = true
			saveState.Stars += q.Reward
			saveData()
			refreshLobbyStats()
			FN.setModalTitle("NHIỆM VỤ", true)
			local ci = (btnFace or btn):FindFirstChild("CoinInlineRow")
			if ci then ci:Destroy() end
			btnLbl.Text = "ĐÃ NHẬN"
			btn.BackgroundColor3 = Color3.fromRGB(72, 82, 112)
			rowStroke.Color = Color3.fromRGB(74, 82, 128)
			for _, gc in ipairs(btn:GetDescendants()) do
				if gc:IsA("UIGradient") then
					gc.Color = ColorSequence.new(Color3.fromRGB(72, 82, 112), Color3.fromRGB(48, 54, 78))
				elseif gc:IsA("Frame") and gc.Name == "Face" then
					gc.BackgroundColor3 = Color3.fromRGB(72, 82, 112)
				end
			end
			local nowAll = true
			for _, oq in ipairs(saveState.Quests) do if not oq.Claimed then nowAll = false break end end
			if nowAll and not qScroll:FindFirstChild("ResetQuestRow") then
				local rRow = Instance.new("Frame")
				rRow.Name = "ResetQuestRow"
				rRow.Size = UDim2.new(1, 0, 0, 38)
				rRow.BackgroundTransparency = 1
				rRow.ZIndex = 53
				rRow.Parent = qScroll
				local rb = makeArcadeBtn(rRow, "LÀM MỚI NHIỆM VỤ", UDim2.fromOffset(200, 32), UDim2.new(0.5, -100, 0, 3), Color3.fromRGB(154, 72, 218), Color3.fromRGB(94, 34, 168), 9, { TextSize = 11, ZIndex = 54, Depth = 3 })
				rb.MouseButton1Click:Connect(function()
					saveState.Quests = createDefaultQuests()
					saveData()
					refreshLobbyStats()
					FN.openStarQuests()
				end)
			end
		end)
	end
	if allDone then
		local rRow = Instance.new("Frame")
		rRow.Size = UDim2.new(1, 0, 0, 38)
		rRow.BackgroundTransparency = 1
		rRow.ZIndex = 53
		rRow.Parent = qScroll
		local rb = makeArcadeBtn(rRow, "LÀM MỚI NHIỆM VỤ", UDim2.fromOffset(200, 32), UDim2.new(0.5, -100, 0, 3), Color3.fromRGB(154, 72, 218), Color3.fromRGB(94, 34, 168), 9, { TextSize = 11, ZIndex = 54, Depth = 3 })
		rb.MouseButton1Click:Connect(function()
			saveState.Quests = createDefaultQuests()
			saveData()
			refreshLobbyStats()
			FN.openStarQuests()
		end)
	end
	UI.pmOverlay.Visible = true
end
UI.questBtn.MouseButton1Click:Connect(FN.openStarQuests)

-- ============================================================
-- VONG QUAY HINH VUONG 12 O DO HOA 3D VIP (FREE THAP NGAU NHIEN)
-- ============================================================
local WHEEL_PRIZES = {
	{ Label = "+20",   Sub = "",             Img = "icon_coin3d",  Col = Color3.fromRGB(238, 178, 38),  Bg1 = Color3.fromRGB(64, 52, 24),  Bg2 = Color3.fromRGB(30, 24, 14),  Kind = "gold",       Amt = 20,  W = 20 },
	{ Label = "x2",    Sub = "Thiên Thạch",  Img = "sk_meteor",    Col = Color3.fromRGB(236, 92, 48),   Bg1 = Color3.fromRGB(72, 32, 24),  Bg2 = Color3.fromRGB(34, 16, 16),  Kind = "meteor",     Amt = 2,   W = 12 },
	{ Label = "+45",   Sub = "",             Img = "icon_coin3d",  Col = Color3.fromRGB(62, 206, 114),  Bg1 = Color3.fromRGB(24, 62, 42),  Bg2 = Color3.fromRGB(14, 32, 24),  Kind = "gold",       Amt = 45,  W = 14 },
	{ Label = "FREE",  Sub = "1 Tháp VIP",   Img = nil,            Col = Color3.fromRGB(68, 232, 255),  Bg1 = Color3.fromRGB(28, 76, 112), Bg2 = Color3.fromRGB(16, 36, 68),  Kind = "free_tower", Amt = 1,   W = 4, Special = true },
	{ Label = "x2",    Sub = "Bão Tuyết",    Img = "sk_bliz",      Col = Color3.fromRGB(56, 196, 244),  Bg1 = Color3.fromRGB(22, 54, 78),  Bg2 = Color3.fromRGB(14, 28, 46),  Kind = "bliz",       Amt = 2,   W = 12 },
	{ Label = "+30",   Sub = "",             Img = "icon_coin3d",  Col = Color3.fromRGB(228, 152, 44),  Bg1 = Color3.fromRGB(62, 44, 22),  Bg2 = Color3.fromRGB(30, 22, 14),  Kind = "gold",       Amt = 30,  W = 16 },
	{ Label = "x2",    Sub = "Túi Vàng",     Img = "icon_goldbag", Col = Color3.fromRGB(244, 144, 36),  Bg1 = Color3.fromRGB(74, 44, 18),  Bg2 = Color3.fromRGB(36, 22, 12),  Kind = "goldbag",    Amt = 2,   W = 10 },
	{ Label = "+80",   Sub = "",             Img = "icon_coin3d",  Col = Color3.fromRGB(178, 86, 246),  Bg1 = Color3.fromRGB(56, 28, 82),  Bg2 = Color3.fromRGB(28, 16, 46),  Kind = "gold",       Amt = 80,  W = 8  },
	{ Label = "x1",    Sub = "Hố Đen",       Img = "sk_void",      Col = Color3.fromRGB(154, 64, 232),  Bg1 = Color3.fromRGB(48, 22, 76),  Bg2 = Color3.fromRGB(24, 14, 42),  Kind = "void",       Amt = 1,   W = 6  },
	{ Label = "x3",    Sub = "Bẫy Gai",      Img = "icon_spike",   Col = Color3.fromRGB(128, 88, 226),  Bg1 = Color3.fromRGB(42, 30, 74),  Bg2 = Color3.fromRGB(22, 18, 42),  Kind = "spike",      Amt = 3,   W = 11 },
	{ Label = "x3",    Sub = "Mìn Nổ",       Img = "icon_mine",    Col = Color3.fromRGB(224, 68, 76),   Bg1 = Color3.fromRGB(70, 24, 30),  Bg2 = Color3.fromRGB(34, 14, 18),  Kind = "mine",       Amt = 3,   W = 11 },
	{ Label = "+120",  Sub = "",             Img = "icon_coin3d",  Col = Color3.fromRGB(48, 214, 158),  Bg1 = Color3.fromRGB(20, 64, 54),  Bg2 = Color3.fromRGB(12, 34, 30),  Kind = "gold",       Amt = 120, W = 5  },
}

local WHEEL_GRID_POS = {
	{0, 0}, {1, 0}, {2, 0}, {3, 0},
	{3, 1}, {3, 2}, {3, 3},
	{2, 3}, {1, 3}, {0, 3},
	{0, 2}, {0, 1},
}

local function rollWheelPrizeIndex()
	local totW = 0
	for _, pz in ipairs(WHEEL_PRIZES) do totW += pz.W end
	local r, acc = math.random(1, totW), 0
	for i, pz in ipairs(WHEEL_PRIZES) do
		acc += pz.W
		if r <= acc then return i end
	end
	return 1
end

local function grantWheelPrize(pz)
	if pz.Kind == "gold" then
		saveState.Stars += pz.Amt
	elseif pz.Kind == "goldbag" then
		saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + pz.Amt
	elseif pz.Kind == "free_tower" then
		local pick = TOWERS[math.random(1, #TOWERS)]
		saveState.FreeTowers = saveState.FreeTowers or {}
		local curCnt = saveState.FreeTowers[pick.Id] or 0
		local newCnt = curCnt + 1
		saveState.FreeTowers[pick.Id] = newCnt
		return pick, curCnt, newCnt
	else
		saveState.SkillStock[pz.Kind] = (saveState.SkillStock[pz.Kind] or 0) + pz.Amt
	end
	return nil
end

-- Hieu ung quay random 1 Thap ngau nhien hien ngay chinh giua Vong Quay khi trung o FREE THAP
local function showRandomTowerReveal(parentWrap, wonList)
	if not (parentWrap and parentWrap.Parent) or not wonList or #wonList == 0 then return end
	local mainWin = wonList[1]

	local dim = Instance.new("TextButton")
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.fromRGB(6, 8, 22)
	dim.BackgroundTransparency = 0.28
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.BorderSizePixel = 0
	dim.ZIndex = 62
	dim.Parent = parentWrap
	addCorner(dim, 14)

	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(252, 186)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 60)
	card.BorderSizePixel = 0
	card.ZIndex = 63
	card.Parent = dim
	addCorner(card, 14)
	addStroke(card, THEME.TextGold, 2.8)
	addGradient(card, Color3.fromRGB(46, 42, 102), Color3.fromRGB(16, 18, 42), 110)
	add3DGloss(card, 12, 6, 0.84)

	local ttl = Instance.new("TextLabel")
	ttl.Size = UDim2.new(1, -16, 0, 22)
	ttl.Position = UDim2.fromOffset(8, 8)
	ttl.BackgroundTransparency = 1
	ttl.Text = "RANDOM THÁP MIỄN PHÍ!"
	ttl.TextColor3 = THEME.TextGold
	ttl.Font = Enum.Font.GothamBlack
	ttl.TextSize = 13
	ttl.ZIndex = 64
	ttl.Parent = card
	addTextOutline(ttl, 1.5, THEME.Outline)

	local iconSlot = Instance.new("Frame")
	iconSlot.Size = UDim2.fromOffset(74, 74)
	iconSlot.Position = UDim2.new(0.5, 0, 0, 34)
	iconSlot.AnchorPoint = Vector2.new(0.5, 0)
	iconSlot.BackgroundColor3 = Color3.fromRGB(16, 20, 44)
	iconSlot.BorderSizePixel = 0
	iconSlot.ZIndex = 64
	iconSlot.Parent = card
	addCorner(iconSlot, 14)
	local slotSt = addStroke(iconSlot, THEME.TextCyan, 2.4)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -16, 0, 22)
	nameLbl.Position = UDim2.fromOffset(8, 112)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = "Đang chọn ngẫu nhiên..."
	nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLbl.Font = Enum.Font.GothamBlack
	nameLbl.TextSize = 13
	nameLbl.ZIndex = 64
	nameLbl.Parent = card
	addTextOutline(nameLbl, 1.4, THEME.Outline)

	local lvLbl = Instance.new("TextLabel")
	lvLbl.Size = UDim2.new(1, -16, 0, 16)
	lvLbl.Position = UDim2.fromOffset(8, 134)
	lvLbl.BackgroundTransparency = 1
	lvLbl.Text = "Vào trận đặt không tốn Vàng!"
	lvLbl.TextColor3 = THEME.TextCyan
	lvLbl.Font = THEME.FontHead
	lvLbl.TextSize = 10
	lvLbl.ZIndex = 64
	lvLbl.Parent = card

	local okBtn = makeArcadeBtn(
		card, "NHẬN NGAY",
		UDim2.fromOffset(124, 28), UDim2.new(0.5, -62, 1, -34),
		Color3.fromRGB(54, 206, 94), Color3.fromRGB(22, 136, 52),
		8, { TextSize = 11, ZIndex = 65, Depth = 3, Stroke = 1.5 }
	)
	okBtn.Visible = false
	okBtn.MouseButton1Click:Connect(function()
		if dim and dim.Parent then dim:Destroy() end
	end)

	local function renderTowerPreview(td)
		for _, ch in ipairs(iconSlot:GetChildren()) do
			if not ch:IsA("UICorner") and not ch:IsA("UIStroke") then ch:Destroy() end
		end
		local sp = GFX.buildTowerSprite(iconSlot, td, 52, 65)
		if sp then
			sp.Position = UDim2.fromScale(0.5, 0.5)
			sp.AnchorPoint = Vector2.new(0.5, 0.5)
		end
		slotSt.Color = td.Accent or THEME.TextGold
		nameLbl.Text = td.Name
	end

	task.spawn(function()
		for k = 1, 14 do
			if not (dim and dim.Parent) then return end
			local tmp = TOWERS[((k - 1) % #TOWERS) + 1]
			renderTowerPreview(tmp)
			task.wait(0.055 + k * 0.008)
		end
		if not (dim and dim.Parent) then return end
		renderTowerPreview(mainWin.Tower)
		slotSt.Color = THEME.TextGold
		nameLbl.Text = mainWin.Tower.Name .. (#wonList > 1 and (" (+" .. tostring(#wonList) .. " tháp)") or "")
		nameLbl.TextColor3 = THEME.TextGold
		lvLbl.Text = "Vào trận đặt miễn phí! (Có: x" .. tostring(mainWin.NewLv) .. ")"
		lvLbl.TextColor3 = THEME.TextGreen
		okBtn.Visible = true
	end)
end

local wheelSpinning = false
local wheelLastIdx = 1
function FN.openLuckyWheelModal()
	if wheelSpinning then return end
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	local todayKey = os.date("%Y-%m-%d")
	local hasFree = (saveState.LastFreeSpinDay ~= todayKey)
	FN.setModalTitle("VÒNG QUAY MAY MẮN", true)

	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 260)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = 53
	wrap.Parent = UI.pmList

	-- Khung vien casino VIP 3D bao ngoai luoi 4x4
	local boardBg = Instance.new("Frame")
	boardBg.Size = UDim2.fromOffset(448, 256)
	boardBg.Position = UDim2.new(0.5, 0, 0.5, 0)
	boardBg.AnchorPoint = Vector2.new(0.5, 0.5)
	boardBg.BackgroundColor3 = Color3.fromRGB(16, 18, 42)
	boardBg.BorderSizePixel = 0
	boardBg.ZIndex = 53
	boardBg.Parent = wrap
	addCorner(boardBg, 14)
	addStroke(boardBg, Color3.fromRGB(132, 108, 218), 2.2)
	addGradient(boardBg, Color3.fromRGB(32, 34, 78), Color3.fromRGB(12, 14, 32), 115)

	-- 8 den LED trang tri quanh vien
	local ledDots = {}
	for _, lp in ipairs({ {5, 5}, {221, 3}, {437, 5}, {439, 125}, {437, 245}, {221, 247}, {5, 245}, {3, 125} }) do
		local d = Instance.new("Frame")
		d.Size = UDim2.fromOffset(6, 6)
		d.Position = UDim2.fromOffset(lp[1], lp[2])
		d.BackgroundColor3 = THEME.TextGold
		d.BorderSizePixel = 0
		d.ZIndex = 58
		d.Parent = boardBg
		addCorner(d, 99)
		table.insert(ledDots, d)
	end

	local tileW, tileH, gap = 104, 56, 6
	local startX, startY = 7, 7
	local tileFrames = {}

	for i, pz in ipairs(WHEEL_PRIZES) do
		local gp = WHEEL_GRID_POS[i]
		local tx = startX + gp[1] * (tileW + gap)
		local ty = startY + gp[2] * (tileH + gap)

		local cell = Instance.new("Frame")
		cell.Size = UDim2.fromOffset(tileW, tileH)
		cell.Position = UDim2.fromOffset(tx, ty)
		cell.BackgroundColor3 = pz.Bg1
		cell.BorderSizePixel = 0
		cell.ZIndex = 54
		cell.Parent = boardBg
		addCorner(cell, 10)
		local st = addStroke(cell, pz.Col, pz.Special and 2.4 or 1.6)
		addGradient(cell, pz.Bg1, pz.Bg2, 95)
		add3DGloss(cell, 9, 5, 0.78)

		if pz.Special then
			-- O dac biet: FREE 1 Thap ngau nhien (dung hinh thap mini phat sang)
			local twBox = Instance.new("Frame")
			twBox.Size = UDim2.fromOffset(36, 36)
			twBox.Position = UDim2.fromOffset(6, 10)
			twBox.BackgroundColor3 = Color3.fromRGB(16, 26, 54)
			twBox.BorderSizePixel = 0
			twBox.ZIndex = 55
			twBox.Parent = cell
			addCorner(twBox, 8)
			addStroke(twBox, THEME.TextGold, 1.5)
			local sp = GFX.buildTowerSprite(twBox, TOWERS[7] or TOWERS[1], 28, 56)
			if sp then
				sp.Position = UDim2.fromScale(0.5, 0.5)
				sp.AnchorPoint = Vector2.new(0.5, 0.5)
			end
			local qTag = Instance.new("TextLabel")
			qTag.Size = UDim2.fromOffset(14, 14)
			qTag.Position = UDim2.new(1, -12, 0, -2)
			qTag.BackgroundColor3 = THEME.TextGold
			qTag.BorderSizePixel = 0
			qTag.Text = "?"
			qTag.TextColor3 = Color3.fromRGB(24, 18, 8)
			qTag.Font = Enum.Font.GothamBlack
			qTag.TextSize = 10
			qTag.ZIndex = 57
			qTag.Parent = twBox
			addCorner(qTag, 99)
		else
			local iconUrl = getMapImageAsset(pz.Img)
			if iconUrl then
				local ic = Instance.new("ImageLabel")
				ic.Size = UDim2.fromOffset(36, 36)
				ic.Position = UDim2.fromOffset(6, 10)
				ic.BackgroundTransparency = 1
				ic.Image = iconUrl
				ic.ScaleType = Enum.ScaleType.Fit
				ic.ZIndex = 56
				ic.Parent = cell
			end
		end

		local valLbl = Instance.new("TextLabel")
		local noSub = (pz.Sub == nil or pz.Sub == "")
		valLbl.Size = UDim2.new(1, -46, 0, noSub and 36 or 24)
		valLbl.Position = UDim2.fromOffset(44, noSub and 10 or 7)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = pz.Label
		valLbl.TextColor3 = (pz.Special or noSub) and THEME.TextGold or Color3.fromRGB(255, 255, 255)
		valLbl.Font = Enum.Font.GothamBlack
		valLbl.TextSize = noSub and 16 or (pz.Special and 14 or 15)
		valLbl.TextXAlignment = Enum.TextXAlignment.Left
		valLbl.ZIndex = 56
		valLbl.Parent = cell
		addTextOutline(valLbl, 1.5, THEME.Outline)

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -46, 0, 16)
		subLbl.Position = UDim2.fromOffset(44, 31)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = pz.Sub
		subLbl.TextColor3 = pz.Special and Color3.fromRGB(168, 244, 255) or lightenCol(pz.Col, 0.25)
		subLbl.Font = THEME.FontHead
		subLbl.TextSize = 8
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextTruncate = Enum.TextTruncate.AtEnd
		subLbl.ZIndex = 56
		subLbl.Parent = cell

		local hi = Instance.new("Frame")
		hi.Size = UDim2.fromScale(1, 1)
		hi.BackgroundColor3 = Color3.fromRGB(255, 224, 86)
		hi.BackgroundTransparency = 0.72
		hi.BorderSizePixel = 0
		hi.Visible = (i == wheelLastIdx)
		hi.ZIndex = 57
		hi.Parent = cell
		addCorner(hi, 10)
		addStroke(hi, Color3.fromRGB(255, 246, 164), 3.0)

		local hitTag = Instance.new("TextLabel")
		hitTag.Size = UDim2.fromOffset(28, 16)
		hitTag.Position = UDim2.new(1, -30, 0, 3)
		hitTag.BackgroundColor3 = Color3.fromRGB(238, 174, 24)
		hitTag.BorderSizePixel = 0
		hitTag.Text = ""
		hitTag.TextColor3 = Color3.fromRGB(255, 255, 255)
		hitTag.Font = Enum.Font.GothamBlack
		hitTag.TextSize = 9
		hitTag.Visible = false
		hitTag.ZIndex = 59
		hitTag.Parent = cell
		addCorner(hitTag, 6)
		addStroke(hitTag, THEME.Outline, 1.3)

		tileFrames[i] = { Cell = cell, Stroke = st, Hi = hi, HitTag = hitTag }
	end

	-- Khung trung tam 2x2 VIP: 2 nut QUAY x1 & QUAY x10 co nen bong kinh + the gia rieng
	local centerW = tileW * 2 + gap
	local centerH = tileH * 2 + gap
	local centerBox = Instance.new("Frame")
	centerBox.Size = UDim2.fromOffset(centerW, centerH)
	centerBox.Position = UDim2.fromOffset(startX + tileW + gap, startY + tileH + gap)
	centerBox.BackgroundColor3 = Color3.fromRGB(18, 20, 48)
	centerBox.BorderSizePixel = 0
	centerBox.ZIndex = 54
	centerBox.Parent = boardBg
	addCorner(centerBox, 12)
	addStroke(centerBox, THEME.TextGold, 2.2)
	addGradient(centerBox, Color3.fromRGB(38, 34, 86), Color3.fromRGB(14, 16, 38), 115)
	add3DGloss(centerBox, 10, 6, 0.86)

	local function makeSpinBtn(xOff, titleTxt, priceTxt, cTop, cBot)
		local btn, mainLbl, face = makeArcadeBtn(
			centerBox, "", UDim2.fromOffset(96, 90), UDim2.fromOffset(xOff, 14),
			cTop, cBot, 12, { TextSize = 13, ZIndex = 56, Depth = 5, Stroke = 1.8 }
		)
		add3DGloss(face, 10, 5, 0.74)
		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -6, 0, 34)
		tLbl.Position = UDim2.fromOffset(3, 14)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = titleTxt
		tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		tLbl.Font = Enum.Font.GothamBlack
		tLbl.TextSize = 16
		tLbl.ZIndex = 58
		tLbl.Parent = face
		addTextOutline(tLbl, 1.8, THEME.Outline)

		local pPill = Instance.new("Frame")
		pPill.Size = UDim2.new(1, -16, 0, 22)
		pPill.Position = UDim2.new(0, 8, 1, -30)
		pPill.BackgroundColor3 = Color3.fromRGB(14, 16, 34)
		pPill.BackgroundTransparency = 0.22
		pPill.BorderSizePixel = 0
		pPill.ZIndex = 58
		pPill.Parent = face
		addCorner(pPill, 7)

		local pLbl = Instance.new("TextLabel")
		pLbl.Size = UDim2.fromScale(1, 1)
		pLbl.BackgroundTransparency = 1
		pLbl.Text = ""
		pLbl.TextColor3 = THEME.TextGold
		pLbl.Font = THEME.FontHead
		pLbl.TextSize = 10
		pLbl.ZIndex = 59
		pLbl.Parent = pPill
		addTextOutline(pLbl, 1.2, THEME.Outline)
		local function setPillPrice(txt, isCoin)
			local oldRow = pPill:FindFirstChild("CoinInlineRow")
			if oldRow then oldRow:Destroy() end
			if isCoin then
				pLbl.Text = ""
				FN.setCoinInline(pPill, txt, 59, { IconSize = 14, TextSize = 11, NumColor = THEME.TextGold, Gap = 4 })
			else
				pLbl.Text = txt
			end
		end
		setPillPrice(priceTxt, priceTxt ~= "MIỄN PHÍ")
		return btn, tLbl, setPillPrice, face
	end

	local x1Btn, x1Title, setX1Price, x1Face = makeSpinBtn(
		8, "QUAY x1", hasFree and "MIỄN PHÍ" or "25",
		hasFree and Color3.fromRGB(52, 206, 94) or Color3.fromRGB(242, 174, 34),
		hasFree and Color3.fromRGB(22, 134, 52) or Color3.fromRGB(174, 98, 14)
	)
	local x10Btn, x10Title, setX10Price = makeSpinBtn(
		110, "QUAY x10", "225",
		Color3.fromRGB(186, 62, 242), Color3.fromRGB(112, 24, 182)
	)

	local function clearHitTags()
		for _, tf in ipairs(tileFrames) do
			if tf.HitTag and tf.HitTag.Parent then tf.HitTag.Visible = false end
		end
	end

	local function setActiveTile(idx)
		for j, tf in ipairs(tileFrames) do
			if tf.Hi and tf.Hi.Parent then tf.Hi.Visible = (j == idx) end
		end
	end

	local function runSquareSpin(count)
		if wheelSpinning then return end
		local curDay = os.date("%Y-%m-%d")
		local isFreeNow = (count == 1 and saveState.LastFreeSpinDay ~= curDay)
		local cost = (count == 1) and (isFreeNow and 0 or 25) or 225
		if cost > 0 and saveState.Stars < cost then
			showToast("Cần " .. formatNum(cost) .. " Vàng sảnh để quay x" .. tostring(count) .. "!", THEME.TextRed, 1.8)
			return
		end
		if cost > 0 then
			saveState.Stars -= cost
		elseif isFreeNow then
			saveState.LastFreeSpinDay = curDay
		end

		wheelSpinning = true
		clearHitTags()
		FN.setModalTitle("VÒNG QUAY MAY MẮN", true)
		x1Title.Text = "QUAY..."
		x10Title.Text = "QUAY..."

		local results = {}
		local hitCounts = {}
		local bestIdx, bestW = 1, 999
		for _ = 1, count do
			local idx = rollWheelPrizeIndex()
			table.insert(results, idx)
			hitCounts[idx] = (hitCounts[idx] or 0) + 1
			if WHEEL_PRIZES[idx].W < bestW then
				bestW = WHEEL_PRIZES[idx].W
				bestIdx = idx
			end
		end
		local winIdx = (count == 1) and results[1] or bestIdx

		local laps = (count == 10) and 2 or 3
		local delta = (winIdx - wheelLastIdx) % 12
		if delta == 0 then delta = 12 end
		local totalSteps = laps * 12 + delta

		task.spawn(function()
			local cur = wheelLastIdx
			for step = 1, totalSteps do
				cur = (cur % 12) + 1
				if wrap and wrap.Parent then
					setActiveTile(cur)
					for li, ld in ipairs(ledDots) do
						if ld and ld.Parent then
							ld.BackgroundColor3 = ((step + li) % 2 == 0) and THEME.TextGold or Color3.fromRGB(92, 224, 255)
						end
					end
				end
				local rem = totalSteps - step
				local waitT = 0.04
				if rem <= 1 then waitT = 0.25
				elseif rem <= 3 then waitT = 0.16
				elseif rem <= 6 then waitT = 0.10
				elseif rem <= 10 then waitT = 0.065 end
				task.wait(waitT)
			end
			wheelLastIdx = winIdx

			local wonTowers = {}
			for _, idx in ipairs(results) do
				local twObj, oldLv, newLv = grantWheelPrize(WHEEL_PRIZES[idx])
				if twObj then
					table.insert(wonTowers, { Tower = twObj, OldLv = oldLv, NewLv = newLv })
				end
			end
			saveData()
			refreshLobbyStats()
			wheelSpinning = false

			if wrap and wrap.Parent then
				FN.setModalTitle("VÒNG QUAY MAY MẮN", true)
				local freeStill = (saveState.LastFreeSpinDay ~= os.date("%Y-%m-%d"))
				x1Title.Text = "QUAY x1"
				setX1Price(freeStill and "MIỄN PHÍ" or "25", not freeStill)
				if x1Face then x1Face.BackgroundColor3 = freeStill and Color3.fromRGB(52, 206, 94) or Color3.fromRGB(242, 174, 34) end
				x10Title.Text = "QUAY x10"
				for j, tf in ipairs(tileFrames) do
					local cnt = hitCounts[j] or 0
					if tf.Hi and tf.Hi.Parent then tf.Hi.Visible = (cnt > 0) end
					if tf.HitTag and tf.HitTag.Parent then
						if cnt > 0 then
							tf.HitTag.Text = "x" .. tostring(cnt)
							tf.HitTag.Visible = true
						else
							tf.HitTag.Visible = false
						end
					end
				end
				if #wonTowers > 0 then
					showRandomTowerReveal(wrap, wonTowers)
				end
			end
		end)
	end

	x1Btn.MouseButton1Click:Connect(function() runSquareSpin(1) end)
	x10Btn.MouseButton1Click:Connect(function() runSquareSpin(10) end)

	UI.pmOverlay.Visible = true
end
if UI.wheelBtn then UI.wheelBtn.MouseButton1Click:Connect(FN.openLuckyWheelModal) end

-- ============================================================
-- QUA TANG & DIEM DANH 3D VIP (7 NGAY CO ICON 3D + 3 THE ONLINE)
-- ============================================================
local DAILY_GIFTS = {
	{ Day = 1, Label = "+25",     Sub = "",           Img = "icon_coin3d",  Kind = "gold",    Amt = 25  },
	{ Day = 2, Label = "x2",      Sub = "Th.Thạch",   Img = "sk_meteor",    Kind = "meteor",  Amt = 2   },
	{ Day = 3, Label = "+45",     Sub = "",           Img = "icon_coin3d",  Kind = "gold",    Amt = 45  },
	{ Day = 4, Label = "x2",      Sub = "Bão Tuyết",  Img = "sk_bliz",      Kind = "bliz",    Amt = 2   },
	{ Day = 5, Label = "+70",     Sub = "",           Img = "icon_coin3d",  Kind = "gold",    Amt = 70  },
	{ Day = 6, Label = "x3",      Sub = "Túi Vàng",   Img = "icon_goldbag", Kind = "goldbag", Amt = 3   },
	{ Day = 7, Label = "+180",    Sub = "+2 Hố Đen",  Img = "sk_void",      Kind = "mega",    Amt = 180, CoinNum = true },
}
local ONLINE_GIFTS = {
	{ Id = 1, Mins = 5,  Label = "Online 5 phút",  Reward = "+20",           Img = "icon_coin3d",  Kind = "gold",    Amt = 20, CoinNum = true },
	{ Id = 2, Mins = 15, Label = "Online 15 phút", Reward = "+2 Túi Vàng",   Img = "icon_goldbag", Kind = "goldbag", Amt = 2  },
	{ Id = 3, Mins = 30, Label = "Online 30 phút", Reward = "+60",           Suffix = "+1 Hố Đen", Img = "sk_void", Kind = "online3", Amt = 60, CoinNum = true },
}

function FN.openGiftModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	local todayKey = os.date("%Y-%m-%d")
	local canClaimToday = (saveState.LastClaimDay ~= todayKey)
	local curStreak = math.clamp(saveState.LoginStreak or 0, 0, 7)
	local nextDay = (curStreak >= 7) and 1 or (curStreak + 1)
	FN.setModalTitle("QUÀ TẶNG & ĐIỂM DANH", true)

	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 260)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = 53
	wrap.Parent = UI.pmList

	-- PHAN 1: KHUNG DIEM DANH 7 NGAY CO ICON 3D (cao 148px)
	local dBox = Instance.new("Frame")
	dBox.Size = UDim2.new(1, 0, 0, 148)
	dBox.Position = UDim2.fromOffset(0, 2)
	dBox.BackgroundColor3 = Color3.fromRGB(22, 26, 54)
	dBox.BorderSizePixel = 0
	dBox.ZIndex = 54
	dBox.Parent = wrap
	addCorner(dBox, 12)
	addStroke(dBox, THEME.TextGold, 1.8)
	addGradient(dBox, Color3.fromRGB(36, 40, 82), Color3.fromRGB(16, 18, 40), 100)

	local dHead = Instance.new("TextLabel")
	dHead.Size = UDim2.new(1, -148, 0, 22)
	dHead.Position = UDim2.fromOffset(10, 7)
	dHead.BackgroundTransparency = 1
	dHead.Text = "ĐIỂM DANH 7 NGÀY  •  " .. tostring(curStreak) .. "/7 ngày"
	dHead.TextColor3 = THEME.TextGold
	dHead.Font = Enum.Font.GothamBlack
	dHead.TextSize = 11
	dHead.TextXAlignment = Enum.TextXAlignment.Left
	dHead.ZIndex = 55
	dHead.Parent = dBox
	addTextOutline(dHead, 1.3, THEME.Outline)

	local claimDayBtn = makeArcadeBtn(
		dBox, canClaimToday and ("NHẬN NGÀY " .. tostring(nextDay)) or "ĐÃ ĐIỂM DANH",
		UDim2.fromOffset(128, 26), UDim2.new(1, -136, 0, 5),
		canClaimToday and Color3.fromRGB(54, 206, 94) or Color3.fromRGB(64, 70, 102),
		canClaimToday and Color3.fromRGB(22, 134, 52) or Color3.fromRGB(44, 48, 72),
		8, { TextSize = 10, ZIndex = 56, Depth = 3, Stroke = 1.4 }
	)
	claimDayBtn.MouseButton1Click:Connect(function()
		if saveState.LastClaimDay == todayKey then return end
		local g = DAILY_GIFTS[nextDay]
		if g.Kind == "gold" then
			saveState.Stars += g.Amt
		elseif g.Kind == "goldbag" then
			saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + g.Amt
		elseif g.Kind == "mega" then
			saveState.Stars += g.Amt
			saveState.SkillStock.void = (saveState.SkillStock.void or 0) + 2
		else
			saveState.SkillStock[g.Kind] = (saveState.SkillStock[g.Kind] or 0) + g.Amt
		end
		saveState.LoginStreak = nextDay
		saveState.LastClaimDay = todayKey
		saveData()
		refreshLobbyStats()
		FN.openGiftModal()
	end)

	for i, g in ipairs(DAILY_GIFTS) do
		local cw = 60
		local cx = 8 + (i - 1) * 63
		local done = (i <= curStreak)
		local isNext = (i == nextDay and canClaimToday)
		local isDay7 = (i == 7)
		local cell = Instance.new("Frame")
		cell.Size = UDim2.fromOffset(cw, 104)
		cell.Position = UDim2.fromOffset(cx, 36)
		cell.BackgroundColor3 = done and Color3.fromRGB(24, 62, 42) or (isNext and Color3.fromRGB(68, 52, 20) or (isDay7 and Color3.fromRGB(54, 30, 74) or Color3.fromRGB(18, 22, 44)))
		cell.BorderSizePixel = 0
		cell.ZIndex = 55
		cell.Parent = dBox
		addCorner(cell, 9)
		addStroke(cell, isNext and THEME.TextGold or (done and THEME.TextGreen or (isDay7 and Color3.fromRGB(224, 152, 48) or Color3.fromRGB(72, 82, 132))), isNext and 2.2 or 1.4)
		add3DGloss(cell, 8, 4, 0.82)

		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, 0, 0, 17)
		dl.Position = UDim2.fromOffset(0, 3)
		dl.BackgroundTransparency = 1
		dl.Text = "Ngày " .. tostring(i)
		dl.TextColor3 = isNext and THEME.TextGold or (isDay7 and Color3.fromRGB(255, 212, 88) or THEME.TextCyan)
		dl.Font = Enum.Font.GothamBlack
		dl.TextSize = 9
		dl.ZIndex = 56
		dl.Parent = cell

		local icUrl = getMapImageAsset(g.Img)
		if icUrl then
			local ic = Instance.new("ImageLabel")
			ic.Size = UDim2.fromOffset(30, 30)
			ic.Position = UDim2.new(0.5, 0, 0, 22)
			ic.AnchorPoint = Vector2.new(0.5, 0)
			ic.BackgroundTransparency = 1
			ic.Image = icUrl
			ic.ScaleType = Enum.ScaleType.Fit
			ic.ZIndex = 56
			ic.Parent = cell
		end

		if g.CoinNum then
			local vHold = Instance.new("Frame")
			vHold.Size = UDim2.new(1, -4, 0, 16)
			vHold.Position = UDim2.fromOffset(2, 53)
			vHold.BackgroundTransparency = 1
			vHold.ZIndex = 56
			vHold.Parent = cell
			FN.setCoinInline(vHold, g.Label, 56, { IconSize = 12, TextSize = 10, NumColor = THEME.TextGold, Gap = 2 })
		else
			local noSub = (g.Sub == nil or g.Sub == "")
			local vl = Instance.new("TextLabel")
			vl.Size = UDim2.new(1, -4, 0, noSub and 24 or 15)
			vl.Position = UDim2.fromOffset(2, noSub and 56 or 53)
			vl.BackgroundTransparency = 1
			vl.Text = g.Label
			vl.TextColor3 = noSub and THEME.TextGold or Color3.fromRGB(255, 255, 255)
			vl.Font = Enum.Font.GothamBlack
			vl.TextSize = noSub and 13 or 10
			vl.ZIndex = 56
			vl.Parent = cell
			addTextOutline(vl, 1.2, THEME.Outline)
		end

		if g.Sub and g.Sub ~= "" then
			local sl = Instance.new("TextLabel")
			sl.Size = UDim2.new(1, -4, 0, 13)
			sl.Position = UDim2.fromOffset(2, 68)
			sl.BackgroundTransparency = 1
			sl.Text = g.Sub
			sl.TextColor3 = Color3.fromRGB(184, 200, 232)
			sl.Font = THEME.FontBody
			sl.TextSize = 8
			sl.TextTruncate = Enum.TextTruncate.AtEnd
			sl.ZIndex = 56
			sl.Parent = cell
		end

		local stTag = Instance.new("TextLabel")
		stTag.Size = UDim2.new(1, -8, 0, 16)
		stTag.Position = UDim2.new(0, 4, 1, -19)
		stTag.BackgroundColor3 = done and Color3.fromRGB(28, 128, 62) or (isNext and Color3.fromRGB(214, 146, 22) or Color3.fromRGB(28, 32, 62))
		stTag.BorderSizePixel = 0
		stTag.Text = done and "✓ Xong" or (isNext and "NHẬN!" or "Chờ")
		stTag.TextColor3 = (done or isNext) and Color3.fromRGB(255, 255, 255) or THEME.TextMuted
		stTag.Font = THEME.FontHead
		stTag.TextSize = 8
		stTag.ZIndex = 56
		stTag.Parent = cell
		addCorner(stTag, 5)
	end

	-- PHAN 2: 3 THE QUA ONLINE XEP NGANG (khong bi cat o day, co thanh tien trinh + icon 3D)
	local onlineMins = math.floor((os.clock() - (UI.sessionStartTime or os.clock())) / 60)
	for idx, og in ipairs(ONLINE_GIFTS) do
		local claimed = (UI.onlineClaimed and UI.onlineClaimed[og.Id] == true)
		local ready = (onlineMins >= og.Mins) and not claimed
		local cardW = 148
		local cardX = (idx - 1) * (cardW + 6)

		local oCard = Instance.new("Frame")
		oCard.Size = UDim2.fromOffset(cardW, 100)
		oCard.Position = UDim2.fromOffset(cardX, 156)
		oCard.BackgroundColor3 = Color3.fromRGB(24, 28, 56)
		oCard.BorderSizePixel = 0
		oCard.ZIndex = 54
		oCard.Parent = wrap
		addCorner(oCard, 10)
		addStroke(oCard, ready and THEME.TextGreen or Color3.fromRGB(76, 86, 142), ready and 2.0 or 1.4)
		addGradient(oCard, Color3.fromRGB(36, 42, 82), Color3.fromRGB(16, 20, 42), 95)

		local oIcUrl = getMapImageAsset(og.Img)
		if oIcUrl then
			local oic = Instance.new("ImageLabel")
			oic.Size = UDim2.fromOffset(32, 32)
			oic.Position = UDim2.fromOffset(8, 10)
			oic.BackgroundTransparency = 1
			oic.Image = oIcUrl
			oic.ScaleType = Enum.ScaleType.Fit
			oic.ZIndex = 55
			oic.Parent = oCard
		end

		local ol = Instance.new("TextLabel")
		ol.Size = UDim2.new(1, -48, 0, 16)
		ol.Position = UDim2.fromOffset(44, 8)
		ol.BackgroundTransparency = 1
		ol.Text = og.Label
		ol.TextColor3 = THEME.TextCyan
		ol.Font = THEME.FontHead
		ol.TextSize = 10
		ol.TextXAlignment = Enum.TextXAlignment.Left
		ol.ZIndex = 55
		ol.Parent = oCard

		if og.CoinNum then
			local rHold = Instance.new("Frame")
			rHold.Size = UDim2.new(1, -48, 0, 18)
			rHold.Position = UDim2.fromOffset(44, 24)
			rHold.BackgroundTransparency = 1
			rHold.ZIndex = 55
			rHold.Parent = oCard
			FN.setCoinInline(rHold, og.Reward, 55, { Align = Enum.HorizontalAlignment.Left, IconSize = 13, TextSize = 10, NumColor = THEME.TextGold, Suffix = og.Suffix, SuffixColor = Color3.fromRGB(220, 200, 255), Gap = 3 })
		else
			local orw = Instance.new("TextLabel")
			orw.Size = UDim2.new(1, -48, 0, 18)
			orw.Position = UDim2.fromOffset(44, 24)
			orw.BackgroundTransparency = 1
			orw.Text = og.Reward
			orw.TextColor3 = THEME.TextGold
			orw.Font = Enum.Font.GothamBlack
			orw.TextSize = 10
			orw.TextXAlignment = Enum.TextXAlignment.Left
			orw.TextTruncate = Enum.TextTruncate.AtEnd
			orw.ZIndex = 55
			orw.Parent = oCard
		end

		-- Thanh tien trinh thoi gian online
		local pBg = Instance.new("Frame")
		pBg.Size = UDim2.new(1, -16, 0, 7)
		pBg.Position = UDim2.fromOffset(8, 49)
		pBg.BackgroundColor3 = Color3.fromRGB(12, 16, 34)
		pBg.BorderSizePixel = 0
		pBg.ZIndex = 55
		pBg.Parent = oCard
		addCorner(pBg, 4)

		local pFill = Instance.new("Frame")
		pFill.Size = UDim2.fromScale(math.clamp(onlineMins / og.Mins, 0, 1), 1)
		pFill.BackgroundColor3 = (claimed or ready) and THEME.TextGreen or THEME.TextCyan
		pFill.BorderSizePixel = 0
		pFill.ZIndex = 56
		pFill.Parent = pBg
		addCorner(pFill, 4)

		local btnTxt = claimed and "ĐÃ NHẬN" or (ready and "NHẬN QUÀ" or (tostring(onlineMins) .. "/" .. tostring(og.Mins) .. " phút"))
		local ob = makeArcadeBtn(
			oCard, btnTxt, UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 63),
			ready and Color3.fromRGB(54, 206, 94) or Color3.fromRGB(58, 64, 98),
			ready and Color3.fromRGB(22, 134, 52) or Color3.fromRGB(38, 42, 68),
			7, { TextSize = 10, ZIndex = 56, Depth = 3, Stroke = 1.3 }
		)
		ob.MouseButton1Click:Connect(function()
			if not ready then return end
			UI.onlineClaimed[og.Id] = true
			if og.Kind == "gold" then
				saveState.Stars += og.Amt
			elseif og.Kind == "goldbag" then
				saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + og.Amt
			elseif og.Kind == "online3" then
				saveState.Stars += og.Amt
				saveState.SkillStock.void = (saveState.SkillStock.void or 0) + 1
			end
			saveData()
			refreshLobbyStats()
			FN.openGiftModal()
		end)
	end

	UI.pmOverlay.Visible = true
end
if UI.giftBtn then UI.giftBtn.MouseButton1Click:Connect(FN.openGiftModal) end


-- Bang chon Man Choi & Cap Do 3D: bo chu tru sao, dung nut Khoa/Xich 3D va them nut BAT DAU
UI.openDiffModal = function(mp)
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle(mp.Name .. (mp.Endless and "  •  CHỌN CẤP ĐỘ" or "  •  CHỌN MÀN CHƠI"), false)

	local maxUnlocked = math.clamp(saveState.StageUnlocked[mp.Id] or 1, 1, 7)
	if (saveState.SelectedStage or 1) > maxUnlocked then saveState.SelectedStage = maxUnlocked end
	local curStage = mp.Endless and 1 or math.clamp(saveState.SelectedStage or 1, 1, maxUnlocked)
	local stKey = mp.Id .. "_" .. tostring(curStage)
	local unlockedDiffLv = math.clamp(saveState.StageDiffUnlocked[stKey] or 1, 1, 3)

	-- Dam bao cap do dang chon nam trong pham vi da mo khoa cua Ai nay
	local curDiffLv = (saveState.Difficulty == "hard") and 3 or ((saveState.Difficulty == "normal") and 2 or 1)
	if curDiffLv > unlockedDiffLv then
		curDiffLv = unlockedDiffLv
		saveState.Difficulty = DIFFICULTIES[curDiffLv].Id
	end

	-- 1. Thanh gioi thieu ban do gon dep (chi giu Tong Sao Ai)
	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(1, 0, 0, 48)
	banner.BackgroundColor3 = Color3.fromRGB(26, 30, 62)
	banner.BorderSizePixel = 0
	banner.ZIndex = 53
	banner.Parent = UI.pmList
	addCorner(banner, 10)
	addStroke(banner, THEME.TextGold, 1.8)
	addGradient(banner, Color3.fromRGB(44, 48, 96), Color3.fromRGB(20, 22, 46), 90)

	local thumbUrl = getMapImageAsset(mp.Id)
	if thumbUrl then
		local th = Instance.new("ImageLabel")
		th.Size = UDim2.fromOffset(40, 38)
		th.Position = UDim2.fromOffset(6, 5)
		th.BackgroundTransparency = 1
		th.Image = thumbUrl
		th.ScaleType = Enum.ScaleType.Fit
		th.ZIndex = 54
		th.Parent = banner
	end

	local curDiffDef = getDiffDef(saveState.Difficulty)
	local totalSt = 0
	for s = 1, 7 do totalSt += FN.getStageStar(mp.Id, s, saveState.Difficulty) end
	local bName = Instance.new("TextLabel")
	bName.Size = UDim2.new(1, -60, 0, 20)
	bName.Position = UDim2.fromOffset(52, 5)
	bName.BackgroundTransparency = 1
	bName.Text = mp.Endless and (mp.Name .. "  •  Kỷ lục Đợt " .. tostring(saveState.BestWave[mp.Id] or 0)) or (mp.Name .. "  •  Ải đang chọn: " .. tostring(curStage) .. "/7")
	bName.TextColor3 = THEME.TextGold
	bName.Font = THEME.FontHead
	bName.TextSize = 12
	bName.TextXAlignment = Enum.TextXAlignment.Left
	bName.ZIndex = 54
	bName.Parent = banner

	local bSub = Instance.new("TextLabel")
	bSub.Size = UDim2.new(1, -60, 0, 18)
	bSub.Position = UDim2.fromOffset(52, 25)
	bSub.BackgroundTransparency = 1
	bSub.Text = mp.Endless and "Vượt Đợt 10 mở Bình Thường • Đợt 20 mở Khó" or string.format("Sao (%s): %d/21", curDiffDef.Name, totalSt)
	bSub.TextColor3 = THEME.TextCyan
	bSub.Font = THEME.FontHead
	bSub.TextSize = 11
	bSub.TextXAlignment = Enum.TextXAlignment.Left
	bSub.ZIndex = 54
	bSub.Parent = banner

	-- 2. Khung chon 7 Ai co 3 Sao tung ai + icon O Khoa 3D
	if not mp.Endless then
		local stCard = Instance.new("Frame")
		stCard.Size = UDim2.new(1, 0, 0, 86)
		stCard.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
		stCard.BorderSizePixel = 0
		stCard.ZIndex = 53
		stCard.Parent = UI.pmList
		addCorner(stCard, 11)
		addStroke(stCard, Color3.fromRGB(78, 88, 142), 1.6)

		local stTitle = Instance.new("TextLabel")
		stTitle.Size = UDim2.new(1, -20, 0, 18)
		stTitle.Position = UDim2.fromOffset(10, 4)
		stTitle.BackgroundTransparency = 1
		stTitle.Text = "CHỌN ẢI (7 MÀN • SAO RIÊNG TỪNG ẢI)"
		stTitle.TextColor3 = THEME.TextCyan
		stTitle.Font = THEME.FontHead
		stTitle.TextSize = 10
		stTitle.TextXAlignment = Enum.TextXAlignment.Left
		stTitle.ZIndex = 54
		stTitle.Parent = stCard

		local stGrid = Instance.new("Frame")
		stGrid.Size = UDim2.new(1, -14, 0, 60)
		stGrid.Position = UDim2.fromOffset(7, 23)
		stGrid.BackgroundTransparency = 1
		stGrid.ZIndex = 54
		stGrid.Parent = stCard

		local lockUrl = getMapImageAsset("tile_lock")
		local stageDotMap = {}
		UI._curStageDotMap = stageDotMap
		for sIdx = 1, 7 do
			local unlocked = (sIdx <= maxUnlocked)
			local picked = (curStage == sIdx)
			local earned = FN.getStageStar(mp.Id, sIdx, saveState.Difficulty)
			stageDotMap[sIdx] = {}
			local sBtn
			if (not unlocked) and lockUrl then
				sBtn = Instance.new("ImageButton")
				sBtn.Size = UDim2.fromOffset(58, 40)
				sBtn.Position = UDim2.fromOffset((sIdx - 1) * 63 + 2, 1)
				sBtn.BackgroundTransparency = 1
				sBtn.Image = lockUrl
				sBtn.ScaleType = Enum.ScaleType.Stretch
				sBtn.AutoButtonColor = false
				sBtn.ZIndex = 55
				sBtn.Parent = stGrid
				addCorner(sBtn, 8)
			else
				local c1 = picked and Color3.fromRGB(228, 176, 44) or (unlocked and Color3.fromRGB(58, 132, 208) or Color3.fromRGB(46, 50, 74))
				local c2 = picked and Color3.fromRGB(164, 102, 16) or (unlocked and Color3.fromRGB(32, 74, 148) or Color3.fromRGB(28, 32, 52))
				sBtn = makeArcadeBtn(
					stGrid, unlocked and ("Ải " .. tostring(sIdx)) or "Khóa",
					UDim2.fromOffset(58, 40), UDim2.fromOffset((sIdx - 1) * 63 + 2, 1),
					c1, c2, 8, { TextSize = 11, ZIndex = 55, Depth = 3, Stroke = picked and 2.4 or 1.6 }
				)
			end
			for si = 1, 3 do
				local stDot = Instance.new("Frame")
				stDot.Size = UDim2.fromOffset(9, 9)
				stDot.Position = UDim2.fromOffset((sIdx - 1) * 63 + 12 + (si - 1) * 14, 46)
				stDot.Rotation = 45
				stDot.BackgroundColor3 = (si <= earned) and THEME.TextGold or Color3.fromRGB(54, 60, 88)
				stDot.BorderSizePixel = 0
				stDot.ZIndex = 55
				stDot.Parent = stGrid
				addCorner(stDot, 2)
				addStroke(stDot, THEME.Outline, 1.1)
				stageDotMap[sIdx][si] = stDot
			end
			sBtn.MouseButton1Click:Connect(function()
				if not unlocked then
					showToast("Thắng Ải " .. tostring(sIdx - 1) .. " để mở khóa Ải " .. tostring(sIdx) .. "!", THEME.TextRed, 1.9)
					return
				end
				saveState.SelectedStage = sIdx
				UI.openDiffModal(mp)
			end)
		end
	end

	-- 3. Khung chon Cap Do (De -> Binh Thuong -> Kho) voi day xich 3D khi khoa
	local dWrap = Instance.new("Frame")
	dWrap.Size = UDim2.new(1, 0, 0, 72)
	dWrap.BackgroundColor3 = Color3.fromRGB(22, 26, 52)
	dWrap.BorderSizePixel = 0
	dWrap.ZIndex = 53
	dWrap.Parent = UI.pmList
	addCorner(dWrap, 11)
	addStroke(dWrap, Color3.fromRGB(78, 88, 142), 1.6)

	local dTitle = Instance.new("TextLabel")
	dTitle.Size = UDim2.new(1, -20, 0, 18)
	dTitle.Position = UDim2.fromOffset(10, 4)
	dTitle.BackgroundTransparency = 1
	dTitle.Text = "CHỌN CẤP ĐỘ (THẮNG ĐỂ MỞ CẤP TIẾP THEO)"
	dTitle.TextColor3 = THEME.TextGold
	dTitle.Font = THEME.FontHead
	dTitle.TextSize = 10
	dTitle.TextXAlignment = Enum.TextXAlignment.Left
	dTitle.ZIndex = 54
	dTitle.Parent = dWrap

	local diffStrokes = {}
	for dIdx, df in ipairs(DIFFICULTIES) do
		local isOpen = (dIdx <= unlockedDiffLv)
		local isPicked = (saveState.Difficulty == df.Id)
		local lockImgKey = (dIdx == 2) and "diff_norm_lock" or ((dIdx == 3) and "diff_hard_lock" or nil)
		local lockImgUrl = (not isOpen) and lockImgKey and getMapImageAsset(lockImgKey) or nil
		local dBtn
		if lockImgUrl then
			dBtn = Instance.new("ImageButton")
			dBtn.Size = UDim2.fromOffset(138, 40)
			dBtn.Position = UDim2.fromOffset(12 + (dIdx - 1) * 146, 25)
			dBtn.BackgroundTransparency = 1
			dBtn.Image = lockImgUrl
			dBtn.ScaleType = Enum.ScaleType.Stretch
			dBtn.AutoButtonColor = false
			dBtn.ZIndex = 55
			dBtn.Parent = dWrap
			addCorner(dBtn, 9)
		else
			local cTop = isOpen and df.Top or Color3.fromRGB(62, 68, 92)
			local cBot = isOpen and df.Bot or Color3.fromRGB(36, 40, 58)
			local btnTxt = isOpen and df.Name or (df.Name .. " (Khóa)")
			dBtn = makeArcadeBtn(
				dWrap, btnTxt,
				UDim2.fromOffset(138, 40), UDim2.fromOffset(12 + (dIdx - 1) * 146, 25),
				cTop, cBot, 10, { TextSize = isOpen and 12 or 10, ZIndex = 55, Depth = 3, Stroke = 1.6 }
			)
			local selRing = Instance.new("Frame")
			selRing.Size = UDim2.new(1, 4, 1, 4)
			selRing.Position = UDim2.fromOffset(-2, -2)
			selRing.BackgroundTransparency = 1
			selRing.Visible = isPicked
			selRing.ZIndex = 58
			selRing.Parent = dBtn
			addCorner(selRing, 11)
			addStroke(selRing, Color3.fromRGB(254, 214, 58), 3.0)
			diffStrokes[df.Id] = selRing
		end
		dBtn.MouseButton1Click:Connect(function()
			if not isOpen then
				local prevName = DIFFICULTIES[dIdx - 1] and DIFFICULTIES[dIdx - 1].Name or "Dễ"
				showToast("Hãy thắng cấp " .. prevName .. " trước để mở " .. df.Name .. "!", THEME.TextRed, 2.2)
				return
			end
			saveState.Difficulty = df.Id
			saveData()
			for idKey, ring in pairs(diffStrokes) do
				ring.Visible = (idKey == df.Id)
			end
			if not mp.Endless then
				local dTot = 0
				local dMap = UI._curStageDotMap
				for sIdx = 1, 7 do
					local er = FN.getStageStar(mp.Id, sIdx, df.Id)
					dTot += er
					if dMap and dMap[sIdx] then
						for si = 1, 3 do
							local dot = dMap[sIdx][si]
							if dot and dot.Parent then
								dot.BackgroundColor3 = (si <= er) and THEME.TextGold or Color3.fromRGB(54, 60, 88)
							end
						end
					end
				end
				bSub.Text = string.format("Sao (%s): %d/21", df.Name, dTot)
			end
		end)
	end

	if mp.Endless then
		local spEnd = Instance.new("Frame")
		spEnd.Size = UDim2.new(1, 0, 0, 62)
		spEnd.BackgroundTransparency = 1
		spEnd.ZIndex = 53
		spEnd.Parent = UI.pmList
	end

	-- 4. Nut BAT DAU 3D o day bang chon man choi
	local startRow = Instance.new("Frame")
	startRow.Size = UDim2.new(1, 0, 0, 42)
	startRow.BackgroundTransparency = 1
	startRow.ZIndex = 53
	startRow.Parent = UI.pmList

	local stUrl = getMapImageAsset("btn_start")
	local startBtn
	if stUrl then
		startBtn = Instance.new("ImageButton")
		startBtn.Size = UDim2.fromOffset(172, 42)
		startBtn.Position = UDim2.new(0.5, -86, 0, 0)
		startBtn.BackgroundTransparency = 1
		startBtn.Image = stUrl
		startBtn.ScaleType = Enum.ScaleType.Fit
		startBtn.AutoButtonColor = false
		startBtn.ZIndex = 55
		startBtn.Parent = startRow
	else
		startBtn = makeArcadeBtn(
			startRow, "BẮT ĐẦU",
			UDim2.fromOffset(172, 40), UDim2.new(0.5, -86, 0, 1),
			Color3.fromRGB(48, 218, 92), Color3.fromRGB(16, 148, 52), 12,
			{ TextSize = 14, ZIndex = 55, Depth = 4, Stroke = 2.2 }
		)
	end
	startBtn.MouseButton1Click:Connect(function()
		UI.pmOverlay.Visible = false
		local mpSel = MAPS[saveState.SelectedMap] or MAPS[1]
		local stSel = mpSel.Endless and 1 or (saveState.SelectedStage or 1)
		local sm = saveState.SavedMatch
		if sm and sm.mapId == mpSel.Id and (mpSel.Endless or (sm.stage or 1) == stSel) then
			FN.promptResumeOrRestart(sm)
		else
			FN.startNewMatch()
		end
	end)

	UI.pmOverlay.Visible = true
end

-- Bang Cai Dat o sanh chinh (Cong tac gat Toggle Switch + Thanh truot Am Luong)
function FN.openLobbySettings()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle("CÀI ĐẶT & NHẬP CODE", false)
	local setScroll = Instance.new("ScrollingFrame")
	setScroll.Size = UDim2.new(1, 0, 0, 260)
	setScroll.BackgroundTransparency = 1
	setScroll.BorderSizePixel = 0
	setScroll.ScrollBarThickness = 5
	setScroll.ScrollBarImageColor3 = THEME.TextGold
	setScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	setScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	setScroll.ZIndex = 53
	setScroll.Parent = UI.pmList
	local setLay = Instance.new("UIListLayout")
	setLay.Padding = UDim.new(0, 6)
	setLay.SortOrder = Enum.SortOrder.LayoutOrder
	setLay.Parent = setScroll
	local function addToggleOpt(titleTxt, descTxt, isOn, onClick)
		local row = Instance.new("Frame")
		row.LayoutOrder = 2
		row.Size = UDim2.new(1, 0, 0, 50)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
		row.BorderSizePixel = 0
		row.ZIndex = 53
		row.Parent = setScroll
		addCorner(row, 10)
		addStroke(row, Color3.fromRGB(78, 86, 134), 1.6)

		local t1 = Instance.new("TextLabel")
		t1.Size = UDim2.fromOffset(320, 20)
		t1.Position = UDim2.fromOffset(12, 6)
		t1.BackgroundTransparency = 1
		t1.Text = titleTxt
		t1.TextColor3 = THEME.TextGold
		t1.Font = THEME.FontHead
		t1.TextSize = 12
		t1.TextXAlignment = Enum.TextXAlignment.Left
		t1.ZIndex = 54
		t1.Parent = row

		local t2 = Instance.new("TextLabel")
		t2.Size = UDim2.fromOffset(320, 20)
		t2.Position = UDim2.fromOffset(12, 24)
		t2.BackgroundTransparency = 1
		t2.Text = descTxt
		t2.TextColor3 = THEME.TextMuted
		t2.Font = THEME.FontBody
		t2.TextSize = 10
		t2.TextXAlignment = Enum.TextXAlignment.Left
		t2.ZIndex = 54
		t2.Parent = row

		-- Cong tac gat Toggle Switch xanh / xam (giong anh mau)
		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(62, 30)
		sw.Position = UDim2.new(1, -74, 0, 10)
		sw.BackgroundColor3 = isOn and Color3.fromRGB(56, 192, 92) or Color3.fromRGB(64, 70, 96)
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.BorderSizePixel = 0
		sw.ZIndex = 54
		sw.Parent = row
		addCorner(sw, 99)
		addStroke(sw, THEME.Outline, 1.8)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(22, 22)
		knob.Position = isOn and UDim2.fromOffset(35, 4) or UDim2.fromOffset(5, 4)
		knob.BackgroundColor3 = Color3.fromRGB(224, 228, 236)
		knob.BorderSizePixel = 0
		knob.ZIndex = 55
		knob.Parent = sw
		addCorner(knob, 99)
		addStroke(knob, THEME.Outline, 1.3)

		sw.MouseButton1Click:Connect(onClick)
	end

	addToggleOpt("Tối ưu FPS (Giảm hiệu ứng)", "Tắt chữ dame, hạt nổ nhỏ, thời tiết để mượt hơn", saveState.LowFx, function()
		saveState.LowFx = not saveState.LowFx
		saveData()
		FN.openLobbySettings()
	end)
	addToggleOpt("Ẩn số sát thương bay", "Tắt số dame nổi để mượt hơn khi chơi 4x hoặc Vô Tận", saveState.HideDmgNum, function()
		saveState.HideDmgNum = not saveState.HideDmgNum
		saveData()
		FN.openLobbySettings()
	end)
	addToggleOpt("Ẩn 3D nền khi chơi (Siêu mượt)", "Tạm tắt vẽ game 3D phía sau; thu nhỏ sẽ tự bật lại", saveState.Hide3D, function()
		saveState.Hide3D = not saveState.Hide3D
		saveData()
		if UI.apply3dState then UI.apply3dState() end
		FN.openLobbySettings()
	end)

	-- Nhap Code nhan Sao + Ky Nang + Tui Vang (kem nut ? goi y code)
	local codeRow = Instance.new("Frame")
	codeRow.LayoutOrder = 1
	codeRow.Size = UDim2.new(1, -6, 0, 56)
	codeRow.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
	codeRow.BorderSizePixel = 0
	codeRow.ZIndex = 53
	codeRow.Parent = setScroll
	addCorner(codeRow, 10)
	addStroke(codeRow, THEME.TextGold, 1.8)
	addGradient(codeRow, Color3.fromRGB(44, 38, 86), Color3.fromRGB(20, 22, 46), 90)

	local cTitle = Instance.new("TextLabel")
	cTitle.Size = UDim2.fromOffset(118, 46)
	cTitle.Position = UDim2.fromOffset(10, 5)
	cTitle.BackgroundTransparency = 1
	cTitle.Text = "NHẬP CODE QUÀ"
	cTitle.TextColor3 = THEME.TextGold
	cTitle.Font = THEME.FontHead
	cTitle.TextSize = 11
	cTitle.TextXAlignment = Enum.TextXAlignment.Left
	cTitle.ZIndex = 54
	cTitle.Parent = codeRow

	local cBox = Instance.new("Frame")
	cBox.Size = UDim2.new(1, -234, 0, 34)
	cBox.Position = UDim2.fromOffset(128, 11)
	cBox.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
	cBox.BorderSizePixel = 0
	cBox.ZIndex = 54
	cBox.Parent = codeRow
	addCorner(cBox, 8)
	addStroke(cBox, Color3.fromRGB(82, 92, 148), 1.4)

	local cInput = Instance.new("TextBox")
	cInput.Size = UDim2.new(1, -38, 1, 0)
	cInput.Position = UDim2.fromOffset(8, 0)
	cInput.BackgroundTransparency = 1
	cInput.BorderSizePixel = 0
	cInput.Text = ""
	cInput.PlaceholderText = "Nhập code tại đây..."
	cInput.PlaceholderColor3 = Color3.fromRGB(118, 126, 158)
	cInput.TextColor3 = THEME.TextMain
	cInput.Font = THEME.FontHead
	cInput.TextSize = 11
	cInput.TextXAlignment = Enum.TextXAlignment.Left
	cInput.ClearTextOnFocus = false
	cInput.ZIndex = 55
	cInput.Parent = cBox

	local qmUrl = getMapImageAsset("btn_qmark")
	local hintBtn
	if qmUrl then
		hintBtn = Instance.new("ImageButton")
		hintBtn.Size = UDim2.fromOffset(26, 26)
		hintBtn.Position = UDim2.new(1, -30, 0.5, -13)
		hintBtn.BackgroundTransparency = 1
		hintBtn.Image = qmUrl
		hintBtn.ScaleType = Enum.ScaleType.Fit
		hintBtn.AutoButtonColor = false
		hintBtn.ZIndex = 56
		hintBtn.Parent = cBox
	else
		hintBtn = makeArcadeBtn(cBox, "?", UDim2.fromOffset(26, 26), UDim2.new(1, -30, 0.5, -13), Color3.fromRGB(48, 152, 232), Color3.fromRGB(24, 86, 182), 7, { TextSize = 12, ZIndex = 56, Depth = 2 })
	end

	local cBtn = makeArcadeBtn(codeRow, "NHẬN", UDim2.fromOffset(88, 34), UDim2.new(1, -96, 0, 11), Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 8, { TextSize = 11, ZIndex = 54, Depth = 3 })

	hintBtn.MouseButton1Click:Connect(function()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		FN.setModalTitle("GỢI Ý CODE QUÀ TẶNG", false)
		local PUBLIC_CODES = {
			{ Code = "THUTHANH2D", Desc = "+30 Vàng, +2 Thiên Thạch, +2 Bão Tuyết, +2 Túi Vàng" },
			{ Code = "TANTHU2026", Desc = "+25 Vàng, +3 Bẫy Gai, +2 Mìn Nổ, +1 Hố Đen" },
			{ Code = "VIPBOSS888", Desc = "+50 Vàng, +3 Thiên Thạch, +3 Hố Đen, +3 Túi Vàng" },
			{ Code = "SIEUCAP999", Desc = "+100 Vàng & +5 tất cả Kỹ Năng, Bẫy, Túi Vàng" },
			{ Code = "QUATANG500", Desc = "+40 Vàng, +3 Bão Tuyết, +3 Bẫy Gai, +2 Túi Vàng" },
			{ Code = "THAPCANH2D", Desc = "+35 Vàng, +3 Thiên Thạch, +3 Mìn Nổ" },
			{ Code = "PHONGTHU77", Desc = "+60 Vàng, +2 Hố Đen, +4 Bẫy Gai, +3 Mìn Nổ" },
			{ Code = "VUOTAI2026", Desc = "+80 Vàng, +4 Thiên Thạch, +4 Bão Tuyết, +4 Túi Vàng" },
			{ Code = "CHIENBINH9", Desc = "+75 Vàng, +4 Hố Đen, +5 Bẫy Gai, +5 Mìn Nổ" },
			{ Code = "DAUTRUONG1", Desc = "+120 Vàng & +6 tất cả Kỹ Năng, Bẫy, Túi Vàng" },
			{ Code = "BAOVETHANH", Desc = "+45 Vàng, +3 Thiên Thạch, +3 Bẫy Gai, +2 Túi Vàng" },
			{ Code = "THIENTHACH", Desc = "+55 Vàng, +5 Thiên Thạch, +2 Túi Vàng" },
			{ Code = "BAOTUYET26", Desc = "+55 Vàng, +5 Bão Tuyết, +3 Bẫy Gai" },
			{ Code = "HODENVIP99", Desc = "+65 Vàng, +4 Hố Đen, +4 Mìn Nổ" },
			{ Code = "KHOBAUVANG", Desc = "+90 Vàng, +6 Túi Vàng, +3 Thiên Thạch" },
			{ Code = "HUYENTHOAI", Desc = "+150 Vàng & +8 tất cả Kỹ Năng, Bẫy, Túi Vàng" },
		}
		local cScroll = Instance.new("ScrollingFrame")
		cScroll.Size = UDim2.new(1, 0, 0, 218)
		cScroll.BackgroundTransparency = 1
		cScroll.BorderSizePixel = 0
		cScroll.ScrollBarThickness = 5
		cScroll.ScrollBarImageColor3 = THEME.TextCyan
		cScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		cScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		cScroll.ZIndex = 53
		cScroll.Parent = UI.pmList
		local cLay = Instance.new("UIListLayout")
		cLay.Padding = UDim.new(0, 6)
		cLay.Parent = cScroll
		for _, pc in ipairs(PUBLIC_CODES) do
			local used = (saveState.UsedCodes[pc.Code] == true)
			local r = Instance.new("Frame")
			r.Size = UDim2.new(1, -8, 0, 48)
			r.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
			r.BorderSizePixel = 0
			r.ZIndex = 53
			r.Parent = cScroll
			addCorner(r, 9)
			addStroke(r, used and Color3.fromRGB(72, 78, 112) or THEME.TextCyan, 1.5)

			local cl = Instance.new("TextLabel")
			cl.Size = UDim2.fromOffset(318, 18)
			cl.Position = UDim2.fromOffset(10, 4)
			cl.BackgroundTransparency = 1
			cl.Text = pc.Code .. (used and "  (Đã dùng)" or "")
			cl.TextColor3 = used and THEME.TextMuted or THEME.TextGold
			cl.Font = THEME.FontHead
			cl.TextSize = 11
			cl.TextXAlignment = Enum.TextXAlignment.Left
			cl.ZIndex = 54
			cl.Parent = r

			local dl = Instance.new("TextLabel")
			dl.Size = UDim2.fromOffset(318, 18)
			dl.Position = UDim2.fromOffset(10, 24)
			dl.BackgroundTransparency = 1
			dl.Text = pc.Desc
			dl.TextColor3 = THEME.TextMuted
			dl.Font = THEME.FontBody
			dl.TextSize = 9
			dl.TextXAlignment = Enum.TextXAlignment.Left
			dl.ZIndex = 54
			dl.Parent = r

			local cpBtn = makeArcadeBtn(r, "CHÉP", UDim2.fromOffset(92, 30), UDim2.new(1, -100, 0, 9), Color3.fromRGB(54, 152, 214), Color3.fromRGB(28, 86, 168), 8, { TextSize = 10, ZIndex = 54, Depth = 3 })
			cpBtn.MouseButton1Click:Connect(function()
				if typeof(setclipboard) == "function" then pcall(setclipboard, pc.Code) end
				showToast("Đã sao chép code: " .. pc.Code, THEME.TextCyan, 1.8)
			end)
		end
		local backR = Instance.new("Frame")
		backR.Size = UDim2.new(1, 0, 0, 36)
		backR.BackgroundTransparency = 1
		backR.ZIndex = 53
		backR.Parent = UI.pmList
		local bk = makeArcadeBtn(backR, "QUAY LẠI CÀI ĐẶT", UDim2.fromOffset(180, 30), UDim2.new(0.5, -90, 0, 3), Color3.fromRGB(154, 72, 218), Color3.fromRGB(94, 34, 168), 8, { TextSize = 10, ZIndex = 54, Depth = 3 })
		bk.MouseButton1Click:Connect(FN.openLobbySettings)
	end)

	cBtn.MouseButton1Click:Connect(function()
		local code = string.upper((cInput.Text or ""):gsub("%s+", ""))
		if code == "" then return end
		if saveState.UsedCodes[code] then
			showToast("Code này bạn đã sử dụng rồi!", THEME.TextRed, 2.0)
			return
		end
		if code == "ADMINFULLALLTHUTHANH2D" then
			saveState.UsedCodes[code] = true
			saveState.Stars += 999999
			for _, sk in ipairs({"meteor", "bliz", "void", "spike", "mine"}) do
				saveState.SkillStock[sk] = (saveState.SkillStock[sk] or 0) + 9999
			end
			saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + 9999
			for _, u in ipairs(PERM_UPGRADES) do saveState.Upgrades[u.Key] = u.Max end
			for _, tw in ipairs(TOWERS) do saveState.TowerUpgrades[tw.Id] = 100 end
			for _, sk in ipairs(SHOP_SKILLS) do saveState.SkillUpgrades[sk.Id] = 100 end
			for _, mp in ipairs(MAPS) do
				saveState.StageUnlocked[mp.Id] = 7
				for s = 1, 7 do saveState.StageDiffUnlocked[mp.Id .. "_" .. tostring(s)] = 3 end
			end
			saveData()
			refreshLobbyStats()
			showToast("ADMIN FULL: +999,999 Vàng, +9,999 Kỹ Năng/Vật Phẩm & Mở Full Ải!", THEME.TextGold, 3.2)
			cInput.Text = ""
			return
		end
		local REWARDS = {
			THUTHANH2D = { Stars = 30,  meteor = 2, bliz = 2, goldbag = 2, Msg = "+30 Vàng, +2 Thiên Thạch, +2 Bão Tuyết, +2 Túi Vàng!" },
			TANTHU2026 = { Stars = 25,  spike = 3, mine = 2, void = 1, Msg = "+25 Vàng, +3 Bẫy Gai, +2 Mìn Nổ, +1 Hố Đen!" },
			VIPBOSS888 = { Stars = 50,  meteor = 3, void = 3, goldbag = 3, Msg = "+50 Vàng, +3 Thiên Thạch, +3 Hố Đen, +3 Túi Vàng!" },
			SIEUCAP999 = { Stars = 100, meteor = 5, bliz = 5, void = 5, spike = 5, mine = 5, goldbag = 5, Msg = "+100 Vàng & +5 tất cả Kỹ Năng, Bẫy, Túi Vàng!" },
			QUATANG500 = { Stars = 40,  bliz = 3, spike = 3, goldbag = 2, Msg = "+40 Vàng, +3 Bão Tuyết, +3 Bẫy Gai, +2 Túi Vàng!" },
			THAPCANH2D = { Stars = 35,  meteor = 3, mine = 3, Msg = "+35 Vàng, +3 Thiên Thạch, +3 Mìn Nổ!" },
			PHONGTHU77 = { Stars = 60,  void = 2, spike = 4, mine = 3, Msg = "+60 Vàng, +2 Hố Đen, +4 Bẫy Gai, +3 Mìn Nổ!" },
			VUOTAI2026 = { Stars = 80,  meteor = 4, bliz = 4, goldbag = 4, Msg = "+80 Vàng, +4 Thiên Thạch, +4 Bão Tuyết, +4 Túi Vàng!" },
			CHIENBINH9 = { Stars = 75,  void = 4, spike = 5, mine = 5, Msg = "+75 Vàng, +4 Hố Đen, +5 Bẫy Gai, +5 Mìn Nổ!" },
			DAUTRUONG1 = { Stars = 120, meteor = 6, bliz = 6, void = 6, spike = 6, mine = 6, goldbag = 6, Msg = "+120 Vàng & +6 tất cả Kỹ Năng, Bẫy, Túi Vàng!" },
			BAOVETHANH = { Stars = 45,  meteor = 3, spike = 3, goldbag = 2, Msg = "+45 Vàng, +3 Thiên Thạch, +3 Bẫy Gai, +2 Túi Vàng!" },
			THIENTHACH = { Stars = 55,  meteor = 5, goldbag = 2, Msg = "+55 Vàng, +5 Thiên Thạch, +2 Túi Vàng!" },
			BAOTUYET26 = { Stars = 55,  bliz = 5, spike = 3, Msg = "+55 Vàng, +5 Bão Tuyết, +3 Bẫy Gai!" },
			HODENVIP99 = { Stars = 65,  void = 4, mine = 4, Msg = "+65 Vàng, +4 Hố Đen, +4 Mìn Nổ!" },
			KHOBAUVANG = { Stars = 90,  goldbag = 6, meteor = 3, Msg = "+90 Vàng, +6 Túi Vàng, +3 Thiên Thạch!" },
			HUYENTHOAI = { Stars = 150, meteor = 8, bliz = 8, void = 8, spike = 8, mine = 8, goldbag = 8, Msg = "+150 Vàng & +8 tất cả Kỹ Năng, Bẫy, Túi Vàng!" },
		}
		local rw = REWARDS[code]
		if not rw then
			showToast("Code không hợp lệ! Bấm dấu ? để xem gợi ý.", THEME.TextRed, 2.2)
			return
		end
		saveState.UsedCodes[code] = true
		saveState.Stars += (rw.Stars or 0)
		for _, sk in ipairs({"meteor", "bliz", "void", "spike", "mine"}) do
			if rw[sk] then saveState.SkillStock[sk] = (saveState.SkillStock[sk] or 0) + rw[sk] end
		end
		if rw.goldbag then saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + rw.goldbag end
		saveData()
		refreshLobbyStats()
		showToast("NHẬN CODE THÀNH CÔNG: " .. rw.Msg, THEME.TextGold, 3.0)
		cInput.Text = ""
	end)

	-- Nut Reset du lieu choi lai tu dau (co xac nhan 2 buoc)
	local resetRow = Instance.new("Frame")
	resetRow.LayoutOrder = 4
	resetRow.Size = UDim2.new(1, -6, 0, 52)
	resetRow.BackgroundColor3 = Color3.fromRGB(40, 22, 34)
	resetRow.BorderSizePixel = 0
	resetRow.ZIndex = 53
	resetRow.Parent = setScroll
	addCorner(resetRow, 10)
	addStroke(resetRow, THEME.TextRed, 1.8)
	addGradient(resetRow, Color3.fromRGB(64, 24, 38), Color3.fromRGB(28, 14, 24), 90)

	local rTitle = Instance.new("TextLabel")
	rTitle.Size = UDim2.fromOffset(310, 20)
	rTitle.Position = UDim2.fromOffset(12, 6)
	rTitle.BackgroundTransparency = 1
	rTitle.Text = "CHƠI LẠI TỪ ĐẦU (RESET DỮ LIỆU)"
	rTitle.TextColor3 = THEME.TextRed
	rTitle.Font = THEME.FontHead
	rTitle.TextSize = 11
	rTitle.TextXAlignment = Enum.TextXAlignment.Left
	rTitle.ZIndex = 54
	rTitle.Parent = resetRow

	local rDesc = Instance.new("TextLabel")
	rDesc.Size = UDim2.fromOffset(310, 18)
	rDesc.Position = UDim2.fromOffset(12, 27)
	rDesc.BackgroundTransparency = 1
	rDesc.Text = "Xóa Sao, Ải đã mở, Kỹ năng, Nhiệm vụ & Code đã nhập"
	rDesc.TextColor3 = THEME.TextMuted
	rDesc.Font = THEME.FontBody
	rDesc.TextSize = 9
	rDesc.TextXAlignment = Enum.TextXAlignment.Left
	rDesc.ZIndex = 54
	rDesc.Parent = resetRow

	local rBtn = makeArcadeBtn(resetRow, "RESET", UDim2.fromOffset(88, 32), UDim2.new(1, -96, 0, 10), Color3.fromRGB(218, 62, 72), Color3.fromRGB(148, 28, 38), 8, { TextSize = 11, ZIndex = 54, Depth = 3 })
	rBtn.MouseButton1Click:Connect(function()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		FN.setModalTitle("XÁC NHẬN CHƠI LẠI TỪ ĐẦU", false)

		local warnCard = Instance.new("Frame")
		warnCard.Size = UDim2.new(1, 0, 0, 118)
		warnCard.BackgroundColor3 = Color3.fromRGB(36, 20, 32)
		warnCard.BorderSizePixel = 0
		warnCard.ZIndex = 53
		warnCard.Parent = UI.pmList
		addCorner(warnCard, 12)
		addStroke(warnCard, THEME.TextRed, 2.0)

		local wl = Instance.new("TextLabel")
		wl.Size = UDim2.new(1, -24, 0, 86)
		wl.Position = UDim2.fromOffset(12, 16)
		wl.BackgroundTransparency = 1
		wl.Text = "Bạn có chắc chắn muốn RESET toàn bộ dữ liệu game?\n\nToàn bộ Sao, Ải & Độ khó đã mở, Kỹ năng/Kho đồ, Nhiệm vụ và Code đã dùng sẽ quay về trạng thái ban đầu."
		wl.TextColor3 = THEME.TextMain
		wl.Font = THEME.FontBody
		wl.TextSize = 12
		wl.TextWrapped = true
		wl.ZIndex = 54
		wl.Parent = warnCard

		local actRow = Instance.new("Frame")
		actRow.Size = UDim2.new(1, 0, 0, 44)
		actRow.BackgroundTransparency = 1
		actRow.ZIndex = 53
		actRow.Parent = UI.pmList

		local cancelB = makeArcadeBtn(actRow, "HỦY", UDim2.fromOffset(156, 36), UDim2.new(0.5, -166, 0, 4), Color3.fromRGB(82, 92, 128), Color3.fromRGB(48, 54, 82), 9, { TextSize = 12, ZIndex = 54, Depth = 3 })
		local okB     = makeArcadeBtn(actRow, "XÁC NHẬN RESET", UDim2.fromOffset(176, 36), UDim2.new(0.5, 6, 0, 4), Color3.fromRGB(224, 58, 68), Color3.fromRGB(152, 24, 34), 9, { TextSize = 12, ZIndex = 54, Depth = 3 })

		cancelB.MouseButton1Click:Connect(FN.openLobbySettings)
		okB.MouseButton1Click:Connect(function()
			saveState.BestWave = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 }
			saveState.Wins = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 }
			saveState.TotalKills = 0
			saveState.Stars = 15
			saveState.Upgrades = { dmg = 0, gold = 0, lives = 0, skill = 0 }
			saveState.TowerUpgrades = { archer = 0, frost = 0, cannon = 0, poison = 0, buff = 0, tesla = 0, laser = 0, sniper = 0, barracks = 0, flame = 0 }
			saveState.SkillUpgrades = { meteor = 0, bliz = 0, void = 0, spike = 0, mine = 0, goldbag = 0 }
			saveState.StarMilestones = {}
			saveState.MapStars = { meadow = 0, desert = 0, citadel = 0, heroic_boss = 0, endless = 0 }
			saveState.StageUnlocked = { meadow = 1, desert = 1, citadel = 1, heroic_boss = 1, endless = 1 }
			saveState.StageStars = {}
			saveState.StageDiffUnlocked = {}
			saveState.SelectedStage = 1
			saveState.Bag = { goldbag = 2 }
			saveState.SkillStock = { meteor = 3, bliz = 3, void = 2, spike = 4, mine = 3 }
			saveState.SelectedMap = 1
			saveState.Difficulty = "easy"
			saveState.OwnedSkins = { default = true }
			saveState.EquippedSkin = "default"
			saveState.UsedCodes = {}
			saveState.FirstCleared = {}
			saveState.Perfect3Star = {}
			saveState.FreeTowers = {}
			saveState.LastFreeSpinDay = ""
			saveState.LoginStreak = 0
			saveState.LastClaimDay = ""
			saveState.Quests = createDefaultQuests()
			saveData()
			refreshLobbyStats()
			UI.pmOverlay.Visible = false
			showToast("Đã reset toàn bộ dữ liệu! Bắt đầu hành trình mới.", THEME.TextGold, 2.8)
		end)
	end)

	UI.pmOverlay.Visible = true
end
UI.settingsBtn.MouseButton1Click:Connect(FN.openLobbySettings)

-- Bang KHO DO dang luoi o vuong icon 3D + so luong nho goc tren phai (khong chu mo ta)
function FN.openInventoryModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	FN.setModalTitle("KHO ĐỒ", false)

	local sc = Instance.new("ScrollingFrame")
	sc.Size = UDim2.new(1, 0, 0, 260)
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 5
	sc.ScrollBarImageColor3 = THEME.TextGold
	sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	sc.ZIndex = 53
	sc.Parent = UI.pmList

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = sc

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(80, 80)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = sc

	local function addInvTile(borderCol, qty, renderIconFn)
		local tile = Instance.new("Frame")
		tile.BackgroundColor3 = Color3.fromRGB(24, 28, 56)
		tile.BorderSizePixel = 0
		tile.ZIndex = 54
		tile.Parent = sc
		addCorner(tile, 12)
		addStroke(tile, borderCol or Color3.fromRGB(92, 108, 178), 1.8)
		addGradient(tile, Color3.fromRGB(38, 44, 84), Color3.fromRGB(16, 20, 42), 100)
		add3DGloss(tile, 10, 5, 0.80)

		renderIconFn(tile)

		-- Con so nho gon goc tren phai
		local qTag = Instance.new("TextLabel")
		qTag.Size = UDim2.fromOffset(42, 16)
		qTag.Position = UDim2.new(1, -4, 0, 4)
		qTag.AnchorPoint = Vector2.new(1, 0)
		qTag.BackgroundColor3 = Color3.fromRGB(12, 16, 34)
		qTag.BackgroundTransparency = 0.14
		qTag.BorderSizePixel = 0
		qTag.Text = formatCompact(qty)
		qTag.TextColor3 = THEME.TextGold
		qTag.Font = Enum.Font.GothamBlack
		qTag.TextSize = 9
		qTag.ZIndex = 57
		qTag.Parent = tile
		addCorner(qTag, 6)
		addStroke(qTag, borderCol or THEME.TextGold, 1.1)
	end

	local countShown = 0
	-- 1. Ky nang & Tui vang dang co
	for _, it in ipairs(SHOP_SKILLS) do
		local qty = (it.Kind == "bag") and (saveState.Bag[it.Id] or 0) or (saveState.SkillStock[it.Id] or 0)
		if qty > 0 then
			countShown += 1
			addInvTile(it.Color, qty, function(tile)
				local u = getMapImageAsset(it.Img)
				if u then
					local ic = Instance.new("ImageLabel")
					ic.Size = UDim2.fromOffset(54, 54)
					ic.Position = UDim2.fromScale(0.5, 0.54)
					ic.AnchorPoint = Vector2.new(0.5, 0.5)
					ic.BackgroundTransparency = 1
					ic.Image = u
					ic.ScaleType = Enum.ScaleType.Fit
					ic.ZIndex = 55
					ic.Parent = tile
				end
			end)
		end
	end

	-- 2. The Thap Dat Mien Phi trung tu Vong Quay
	if saveState.FreeTowers then
		for _, td in ipairs(TOWERS) do
			local fQty = saveState.FreeTowers[td.Id] or 0
			if fQty > 0 then
				countShown += 1
				addInvTile(THEME.TextGreen, fQty, function(tile)
					local sp = GFX.buildTowerSprite(tile, td, 48, 55)
					if sp then
						sp.Position = UDim2.fromScale(0.5, 0.56)
						sp.AnchorPoint = Vector2.new(0.5, 0.5)
					end
				end)
			end
		end
	end

	if countShown == 0 then
		grid:Destroy()
		local emptyL = Instance.new("TextLabel")
		emptyL.Size = UDim2.new(1, 0, 0, 80)
		emptyL.BackgroundTransparency = 1
		emptyL.Text = "Kho đồ đang trống!"
		emptyL.TextColor3 = THEME.TextMuted
		emptyL.Font = THEME.FontHead
		emptyL.TextSize = 12
		emptyL.ZIndex = 54
		emptyL.Parent = sc
	end
	UI.pmOverlay.Visible = true
end
UI.bagBtn.MouseButton1Click:Connect(FN.openInventoryModal)


function FN.refreshTrapHighlight()
	if UI.spikeStroke then
		UI.spikeStroke.Color = (TD.trapMode == "spike") and THEME.TextGold or Color3.fromRGB(72, 78, 118)
		UI.spikeStroke.Thickness = (TD.trapMode == "spike") and 2.6 or 1.4
	end
	if UI.mineStroke then
		UI.mineStroke.Color = (TD.trapMode == "mine") and THEME.TextGold or Color3.fromRGB(72, 78, 118)
		UI.mineStroke.Thickness = (TD.trapMode == "mine") and 2.6 or 1.4
	end
end

UI.spikeBtn.MouseButton1Click:Connect(function()
	if TD.trapMode == "spike" then
		TD.trapMode = "none"
		showToast("Đã tắt đặt Bẫy Gai", THEME.TextMuted, 1.5)
	else
		TD.trapMode = "spike"
		if (saveState.SkillStock.spike or 0) <= 0 then showToast("Hết Bẫy Gai! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0) return end
		showToast("Chạm vào đường đi để đặt Bẫy Gai (Còn x" .. tostring(saveState.SkillStock.spike) .. ")", THEME.TextCyan, 2.0)
	end
	FN.refreshTrapHighlight()
end)

UI.mineBtn.MouseButton1Click:Connect(function()
	if TD.trapMode == "mine" then
		TD.trapMode = "none"
		showToast("Đã tắt đặt Mìn Nổ", THEME.TextMuted, 1.5)
	else
		TD.trapMode = "mine"
		if (saveState.SkillStock.mine or 0) <= 0 then showToast("Hết Mìn Nổ! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0) return end
		showToast("Chạm vào đường đi để đặt Mìn Nổ (Còn x" .. tostring(saveState.SkillStock.mine) .. ")", THEME.TextRed, 2.0)
	end
	FN.refreshTrapHighlight()
end)

UI.goldBagBtn.MouseButton1Click:Connect(function()
	if not TD.active or TD.paused or TD.over then return end
	local q = saveState.Bag.goldbag or 0
	if q <= 0 then
		showToast("Hết Túi Vàng! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0)
		return
	end
	saveState.Bag.goldbag = q - 1
	local gbVal = 1000 + ((saveState.SkillUpgrades and saveState.SkillUpgrades.goldbag) or 0) * 25
	TD.gold += gbVal
	addQuestProg("skill", 1)
	saveData()
	showToast("Dùng Túi Vàng: +" .. formatNum(gbVal) .. " Vàng!", THEME.TextGold, 2.0)
	updateHUD()
end)

-- Nut Ky Nang Bao Tuyet (dong bang toan ban do 4s)
UI.blizBtn.MouseButton1Click:Connect(function()
	if not TD.active or TD.paused or TD.over or TD.blizCd > 0 then return end
	if #TD.enemies == 0 then
		showToast("Chưa có quái trên đường!", THEME.TextCyan, 1.8)
		return
	end
	local stk = saveState.SkillStock.bliz or 0
	if stk <= 0 then showToast("Hết Bão Tuyết! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0) return end
	saveState.SkillStock.bliz = stk - 1
	addQuestProg("skill", 1)
	saveData()
	TD.blizCd = math.max(14, 24 - (saveState.Upgrades.skill or 0) * 2)
	local bzLv = (saveState.SkillUpgrades and saveState.SkillUpgrades.bliz) or 0
	local bMult = (1 + (saveState.Upgrades.dmg or 0) * 0.08) * (1 + bzLv * 0.05)
	local bzDur = 4.5 + bzLv * 0.04
	for _, e in ipairs(TD.enemies) do
		if not e.Dead then
			e.SlowFactor = 0.05
			e.SlowTimer = math.max(e.SlowTimer, bzDur)
			local bDmg = (140 + TD.wave * 36 + math.floor(e.MaxHP * (e.Def.Boss and 0.04 or 0.12))) * bMult
			damageEnemy(e, bDmg, 0.05, bzDur, nil, nil, "Bão Tuyết")
			FN.spawnExplosionRing(e.X, e.Y, 28, THEME.TextCyan)
		end
	end
	showToast("Bão Tuyết đóng băng 4.5s & gây sát thương băng giá!", THEME.TextCyan, 2.2)
	updateHUD()
end)

UI.sellBtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	if not t then return end
	local isUndo = isFullRefundTower(t)
	local refund = isUndo and t.Invested or math.floor(t.Invested * 0.7)
	TD.gold += refund
	spawnFloatingText(t.X, t.Y, (isUndo and "HOÀN +" or "+") .. formatNum(refund), isUndo and THEME.TextGreen or THEME.TextGold)
	if isUndo then showToast("Đã hoàn tác 100% vàng (+" .. formatNum(refund) .. ")!", THEME.TextGreen, 1.8) end
	if t.LaserBeams then for _, bm in ipairs(t.LaserBeams) do if bm and bm.Parent then bm:Destroy() end end end
	if TD.stormClouds then
		for ci = #TD.stormClouds, 1, -1 do
			local cl = TD.stormClouds[ci]
			if cl.Tower == t then
				if cl.Node and cl.Node.Parent then cl.Node:Destroy() end
				table.remove(TD.stormClouds, ci)
			end
		end
	end
	if t.FlagNode and t.FlagNode.Parent then t.FlagNode:Destroy() end
	if TD.rallyTower == t then TD.rallyTower = nil end
	if t.Soldiers then
		for _, s in ipairs(t.Soldiers) do if s.Node and s.Node.Parent then s.Node:Destroy() end end
	end
	if t.Node and t.Node.Parent then t.Node:Destroy() end
	for i = #TD.towers, 1, -1 do
		if TD.towers[i] == t then table.remove(TD.towers, i) break end
	end
	TD.selectedTower = nil
	FN.refreshAllBuffHalos()
	FN.saveActiveMatch()
	updateHUD()
end)

-- Do hoa hieu ung chien dau (VFX) cho 8 ky nang moi
function FN.spawnSkillVfxMeteor(tx, ty)
	if not canSpawnFx(true) then return end
	local rock = Instance.new("Frame")
	rock.Size = UDim2.fromOffset(18, 18)
	rock.Position = UDim2.fromOffset(tx - 54, ty - 76)
	rock.AnchorPoint = Vector2.new(0.5, 0.5)
	rock.BackgroundColor3 = Color3.fromRGB(232, 92, 36)
	rock.BorderSizePixel = 0
	rock.ZIndex = 27
	rock.Parent = UI.fxLayer
	addCorner(rock, 99)
	local tw = TweenService:Create(rock, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.fromOffset(tx, ty),
		Size = UDim2.fromOffset(24, 24)
	})
	tw:Play()
	tw.Completed:Connect(function()
		releaseFx(rock)
		FN.spawnExplosionRing(tx, ty, 38, Color3.fromRGB(234, 98, 42))
	end)
end

-- 3. Ky nang HO DEN: tao lo den hut quai & rut mau lien tuc 3.2s
UI.voidBtn.MouseButton1Click:Connect(function()
	if not TD.active or TD.paused or TD.over or (TD.voidCd or 0) > 0 then return end
	if #TD.enemies == 0 then showToast("Chưa có quái trên đường!", THEME.TextPurple, 1.8) return end
	local lead = TD.enemies[1]
	for _, e in ipairs(TD.enemies) do if not e.Dead and e.Progress > lead.Progress then lead = e end end
	local stk = saveState.SkillStock.void or 0
	if stk <= 0 then showToast("Hết Hố Đen! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0) return end
	saveState.SkillStock.void = stk - 1
	addQuestProg("skill", 1)
	saveData()
	TD.voidCd = math.max(14, 24 - (saveState.Upgrades.skill or 0) * 2)
	if TD.voidHole and TD.voidHole.Node and TD.voidHole.Node.Parent then TD.voidHole.Node:Destroy() end
	local vn = Instance.new("Frame")
	vn.Size = UDim2.fromOffset(56, 56)
	vn.Position = UDim2.fromOffset(lead.X, lead.Y)
	vn.AnchorPoint = Vector2.new(0.5, 0.5)
	vn.BackgroundColor3 = Color3.fromRGB(18, 8, 36)
	vn.BorderSizePixel = 0
	vn.ZIndex = 23
	vn.Parent = UI.fxLayer
	addCorner(vn, 99)
	addStroke(vn, Color3.fromRGB(196, 72, 242), 3.0)
	TD.voidHole = { X = lead.X, Y = lead.Y, Timer = 3.5, Node = vn }
	FN.spawnExplosionRing(lead.X, lead.Y, 64, Color3.fromRGB(192, 72, 238))
	showToast("Hố Đen xuất hiện — hút và nghiền nát quái!", THEME.TextPurple, 2.2)
	updateHUD()
end)

UI.skillBtn.MouseButton1Click:Connect(function()
	if not TD.active or TD.paused or TD.over then return end
	if TD.skillCd > 0 then return end
	if #TD.enemies == 0 then
		showToast("Chưa có quái trên đường để thả Thiên Thạch!", THEME.TextGold, 2.0)
		return
	end
	local stk = saveState.SkillStock.meteor or 0
	if stk <= 0 then showToast("Hết Thiên Thạch! Mua thêm ở Cửa Hàng ngoài Sảnh.", THEME.TextRed, 2.0) return end
	saveState.SkillStock.meteor = stk - 1
	addQuestProg("skill", 1)
	saveData()
	TD.skillCd = math.max(12, 25 - (saveState.Upgrades.skill or 0) * 2)
	TD.shakeTime = 0.28
	local metLv = (saveState.SkillUpgrades and saveState.SkillUpgrades.meteor) or 0
	local mMult = (1 + (saveState.Upgrades.dmg or 0) * 0.10) * (1 + metLv * 0.05)
	for _, e in ipairs(TD.enemies) do
		if not e.Dead then
			local dmg = (260 + TD.wave * 68 + math.floor(e.MaxHP * (e.Def.Boss and 0.08 or 0.22))) * mMult
			FN.spawnSkillVfxMeteor(e.X, e.Y)
			damageEnemy(e, dmg, nil, nil, nil, nil, "Thiên Thạch")
		end
	end
	showToast("Mưa Thiên Thạch giáng xuống toàn bản đồ!", THEME.TextGold, 2.2)
	updateHUD()
end)

UI.waveBtn.MouseButton1Click:Connect(startNextWave)
UI.endReplayBtn.MouseButton1Click:Connect(function() FN.startNewMatch(false) end)
UI.homeBtn.MouseButton1Click:Connect(FN.goLobby)
UI.endHomeBtn.MouseButton1Click:Connect(FN.goLobby)

UI.spdBtn.MouseButton1Click:Connect(function()
	TD.speedMult = (TD.speedMult == 1) and 2 or ((TD.speedMult == 2) and 3 or ((TD.speedMult == 3) and 4 or 1))
	updateHUD()
end)

function FN.openPauseMenu()
	if not TD.active or TD.over then return end
	TD.paused = true
	if UI.pauseOverlay and UI.pauseOverlay.Parent then UI.pauseOverlay:Destroy() UI.pauseOverlay = nil end

	local ov = Instance.new("TextButton")
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
	ov.BackgroundTransparency = 0.42
	ov.Text = ""
	ov.AutoButtonColor = false
	ov.Active = true
	ov.Modal = true
	ov.BorderSizePixel = 0
	ov.ZIndex = 58
	ov.Parent = mainFrame

	local box = Instance.new("TextButton")
	box.Size = UDim2.fromOffset(446, 242)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(20, 24, 48)
	box.Text = ""
	box.AutoButtonColor = false
	box.Active = true
	box.Modal = true
	box.BorderSizePixel = 0
	box.ZIndex = 59
	box.Parent = ov
	addCorner(box, 14)
	addStroke(box, THEME.TextGold, 2.2)
	addGradient(box, Color3.fromRGB(34, 38, 76), Color3.fromRGB(14, 16, 36), 95)

	local ttl = Instance.new("TextLabel")
	ttl.Size = UDim2.new(1, 0, 0, 30)
	ttl.Position = UDim2.fromOffset(0, 8)
	ttl.BackgroundTransparency = 1
	ttl.Text = "TẠM DỪNG & CÀI ĐẶT NHANH"
	ttl.TextColor3 = THEME.TextGold
	ttl.Font = THEME.FontHead
	ttl.TextSize = 14
	ttl.ZIndex = 60
	ttl.Parent = box
	addTextOutline(ttl, 1.5, THEME.Outline)

	-- 3 tinh nang cai dat nhanh (Toi uu FPS, An 3D nen, Am thanh SFX + Am luong)
	local function addQuickToggle(yPos, titleTxt, isOn, onToggle)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -24, 0, 38)
		row.Position = UDim2.fromOffset(12, yPos)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 60)
		row.BorderSizePixel = 0
		row.ZIndex = 60
		row.Parent = box
		addCorner(row, 9)
		addStroke(row, Color3.fromRGB(78, 86, 134), 1.4)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -86, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = titleTxt
		lbl.TextColor3 = THEME.TextMain
		lbl.Font = THEME.FontHead
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 61
		lbl.Parent = row

		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(50, 24)
		sw.Position = UDim2.new(1, -60, 0.5, -12)
		sw.BackgroundColor3 = isOn and Color3.fromRGB(62, 198, 92) or Color3.fromRGB(68, 76, 108)
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.BorderSizePixel = 0
		sw.ZIndex = 61
		sw.Parent = row
		addCorner(sw, 99)
		addStroke(sw, THEME.Outline, 1.4)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(18, 18)
		knob.Position = isOn and UDim2.fromOffset(28, 3) or UDim2.fromOffset(4, 3)
		knob.BackgroundColor3 = Color3.fromRGB(236, 240, 248)
		knob.BorderSizePixel = 0
		knob.ZIndex = 62
		knob.Parent = sw
		addCorner(knob, 99)
		addStroke(knob, THEME.Outline, 1.2)

		sw.MouseButton1Click:Connect(function()
			local nv = onToggle()
			sw.BackgroundColor3 = nv and Color3.fromRGB(62, 198, 92) or Color3.fromRGB(68, 76, 108)
			knob.Position = nv and UDim2.fromOffset(28, 3) or UDim2.fromOffset(4, 3)
		end)
	end

	addQuickToggle(42, "Tối ưu FPS (Giảm hiệu ứng mượt máy)", saveState.LowFx, function()
		saveState.LowFx = not saveState.LowFx
		saveData()
		return saveState.LowFx
	end)
	addQuickToggle(86, "Ẩn 3D nền khi chơi (Siêu mượt)", saveState.Hide3D, function()
		saveState.Hide3D = not saveState.Hide3D
		saveData()
		if UI.apply3dState then UI.apply3dState() end
		return saveState.Hide3D
	end)
	addQuickToggle(130, "Ẩn số sát thương bay (Mượt 4x / Vô Tận)", saveState.HideDmgNum, function()
		saveState.HideDmgNum = not saveState.HideDmgNum
		saveData()
		return saveState.HideDmgNum
	end)
	-- Hang 3 nut chu binh thuong gon dep o day: TIEP TUC | CHOI LAI | THOAT
	local function makePmBtn(xOff, txt, c1, c2)
		return makeArcadeBtn(box, txt, UDim2.fromOffset(134, 40), UDim2.fromOffset(xOff, 184), c1, c2, 10, { TextSize = 13, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 60, Depth = 4 })
	end

	local resBtn    = makePmBtn(12,  "TIẾP TỤC", Color3.fromRGB(54, 214, 88),  Color3.fromRGB(22, 146, 52))
	local replayBtn = makePmBtn(156, "CHƠI LẠI", Color3.fromRGB(42, 172, 242), Color3.fromRGB(18, 92, 198))
	local quitBtn   = makePmBtn(300, "THOÁT",    Color3.fromRGB(224, 58, 66),  Color3.fromRGB(158, 24, 34))

	resBtn.MouseButton1Click:Connect(function()
		ov.Visible = false
		TD.paused = false
	end)
	replayBtn.MouseButton1Click:Connect(function()
		ov.Visible = false
		TD.paused = false
		FN.startNewMatch()
	end)
	quitBtn.MouseButton1Click:Connect(function()
		ov.Visible = false
		TD.paused = false
		FN.goLobby()
	end)

	UI.pauseOverlay = ov
end

UI.pauseBtn.MouseButton1Click:Connect(FN.openPauseMenu)

function FN.apply3dState()
	pcall(function()
		RunService:Set3dRenderingEnabled(not (saveState.Hide3D and mainFrame.Visible))
	end)
end
UI.apply3dState = FN.apply3dState

function FN.minimizeMenu()
	if TD.active and not TD.over then TD.paused = true end
	mainFrame.Visible = false
	backdrop.Visible = false
	floatBtn.Visible = true
	FN.apply3dState()
end

function FN.restoreMenu()
	floatBtn.Visible = false
	mainFrame.Visible = true
	backdrop.Visible = true
	if UI.pauseOverlay then UI.pauseOverlay.Visible = false end
	if UI.resumeOverlay then UI.resumeOverlay.Visible = false end
	if TD.active and not TD.over then TD.paused = false end
	FN.apply3dState()
end

screenGui.Destroying:Connect(function()
	pcall(function()
		if TD.active and not TD.over then FN.saveActiveMatch() end
		RunService:Set3dRenderingEnabled(true)
	end)
end)
FN.apply3dState()

UI.minBtn.MouseButton1Click:Connect(FN.minimizeMenu)
floatBtn.MouseButton1Click:Connect(function() if not floatDragged then FN.restoreMenu() end end)
-- Hop thoai Xac Nhan Thoat Game gon gang (khong long khung ngoai lon)
function FN.openExitConfirm()
	if not UI.exitOverlay then
		local ov = Instance.new("TextButton")
		ov.Size = UDim2.fromScale(1, 1)
		ov.BackgroundColor3 = Color3.fromRGB(6, 8, 18)
		ov.BackgroundTransparency = 0.42
		ov.Text = ""
		ov.AutoButtonColor = false
		ov.Active = true
		ov.Modal = true
		ov.BorderSizePixel = 0
		ov.ZIndex = 60
		ov.Visible = false
		ov.Parent = mainFrame

		local box = Instance.new("TextButton")
		box.Size = UDim2.fromOffset(396, 150)
		box.Position = UDim2.fromScale(0.5, 0.5)
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.BackgroundColor3 = Color3.fromRGB(24, 28, 52)
		box.Text = ""
		box.AutoButtonColor = false
		box.Active = true
		box.Modal = true
		box.BorderSizePixel = 0
		box.ZIndex = 61
		box.Parent = ov
		addCorner(box, 14)
		addStroke(box, THEME.TextGold, 2.2)

		local msg = Instance.new("TextLabel")
		msg.Size = UDim2.new(1, -28, 0, 56)
		msg.Position = UDim2.fromOffset(14, 18)
		msg.BackgroundTransparency = 1
		msg.Text = "Bạn có chắc muốn thoát game Thủ Thành 2D?\nTiến trình Sao và kỷ lục sẽ tự động được lưu lại."
		msg.TextColor3 = THEME.TextMain
		msg.Font = THEME.FontHead
		msg.TextSize = 13
		msg.TextWrapped = true
		msg.ZIndex = 62
		msg.Parent = box

		local clUrl, exUrl = getMapImageAsset("btn_close"), getMapImageAsset("btn_exit")
		local cancelB, okB
		if clUrl then
			cancelB = Instance.new("ImageButton")
			cancelB.Size = UDim2.fromOffset(146, 44)
			cancelB.Position = UDim2.new(0.5, -156, 0, 88)
			cancelB.BackgroundTransparency = 1
			cancelB.Image = clUrl
			cancelB.ScaleType = Enum.ScaleType.Fit
			cancelB.AutoButtonColor = false
			cancelB.ZIndex = 62
			cancelB.Parent = box
		else
			cancelB = makeArcadeBtn(box, "ĐÓNG", UDim2.fromOffset(146, 38), UDim2.new(0.5, -156, 0, 92), Color3.fromRGB(78, 92, 134), Color3.fromRGB(48, 56, 86), 9, { TextSize = 13, ZIndex = 62, Depth = 3 })
		end
		if exUrl then
			okB = Instance.new("ImageButton")
			okB.Size = UDim2.fromOffset(146, 44)
			okB.Position = UDim2.new(0.5, 10, 0, 88)
			okB.BackgroundTransparency = 1
			okB.Image = exUrl
			okB.ScaleType = Enum.ScaleType.Fit
			okB.AutoButtonColor = false
			okB.ZIndex = 62
			okB.Parent = box
		else
			okB = makeArcadeBtn(box, "THOÁT", UDim2.fromOffset(146, 38), UDim2.new(0.5, 10, 0, 92), Color3.fromRGB(214, 62, 68), Color3.fromRGB(152, 28, 36), 9, { TextSize = 13, ZIndex = 62, Depth = 3 })
		end
		cancelB.MouseButton1Click:Connect(function() ov.Visible = false end)
		ov.MouseButton1Click:Connect(function() ov.Visible = false end)
		okB.MouseButton1Click:Connect(function()
			if TD.active and not TD.over then FN.saveActiveMatch() else saveData() end
			screenGui:Destroy()
		end)
		UI.exitOverlay = ov
	end
	UI.exitOverlay.Visible = true
end

UI.closeBtn.MouseButton1Click:Connect(function()
	if gamePage.Visible and TD.active and not TD.over then
		FN.openPauseMenu()
	else
		FN.openExitConfirm()
	end
end)
UI.lobbyExitBtn.MouseButton1Click:Connect(FN.openExitConfirm)

track(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then FN.minimizeMenu() else FN.restoreMenu() end
	end
end))

local cam = workspace.CurrentCamera
if cam then
	track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale))
end

track(RunService.Heartbeat:Connect(function(rawDt)
	if not mainFrame.Visible or not TD.active or TD.paused or TD.over then return end
	local dt = math.min(0.05, rawDt) * TD.speedMult

	-- Rung nhe ban co khi tha Thien Thach
	if TD.shakeTime > 0 then
		TD.shakeTime = math.max(0, TD.shakeTime - rawDt)
		UI.board.Position = UDim2.new(0.5, math.random(-3, 3), 0.5, -20 + math.random(-3, 3))
	else
		UI.board.Position = UDim2.new(0.5, 0, 0.5, -20)
	end

	-- Xoay vong cong quai
	if UI.portalVortices then
		for pi, vx in ipairs(UI.portalVortices) do
			if vx and vx.Parent then vx.Rotation = (vx.Rotation + dt * (160 + (pi - 1) * 35)) % 360 end
		end
	end

	-- Hoi chieu Thien Thach
	local needHud = false
	if TD.skillCd > 0 then
		local p1 = math.ceil(TD.skillCd)
		TD.skillCd = math.max(0, TD.skillCd - dt)
		if math.ceil(TD.skillCd) ~= p1 then needHud = true end
	end
	if TD.blizCd > 0 then
		local p2 = math.ceil(TD.blizCd)
		TD.blizCd = math.max(0, TD.blizCd - dt)
		if math.ceil(TD.blizCd) ~= p2 then needHud = true end
	end
	local function tickCd(key)
		local v = TD[key] or 0
		if v > 0 then
			local prev = math.ceil(v)
			TD[key] = math.max(0, v - dt)
			if math.ceil(TD[key]) ~= prev then needHud = true end
		end
	end
	tickCd("healCd")
	tickCd("voidCd")
	tickCd("rageCd")
	if (TD.rageTimer or 0) > 0 then
		TD.rageTimer = math.max(0, TD.rageTimer - dt)
	end
	if TD.voidHole then
		local vh = TD.voidHole
		vh.Timer -= dt
		if vh.Node and vh.Node.Parent then
			vh.Node.Rotation = (vh.Node.Rotation + dt * 260) % 360
		end
		local vdLv = (saveState.SkillUpgrades and saveState.SkillUpgrades.void) or 0
		local vMult = (1 + (saveState.Upgrades.dmg or 0) * 0.08) * (1 + vdLv * 0.05)
		for _, e in ipairs(TD.enemies) do
			if not e.Dead then
				local dx, dy = vh.X - e.X, vh.Y - e.Y
				local d = math.sqrt(dx * dx + dy * dy)
				if d <= 135 and d > 4 then
					e.X += (dx / d) * 42 * dt
					e.Y += (dy / d) * 42 * dt
					local vDps = (135 + TD.wave * 38 + e.MaxHP * (e.Def.Boss and 0.025 or 0.065)) * vMult * dt
					damageEnemy(e, vDps, 0.45, 0.40, nil, nil, "Hố Đen")
				end
			end
		end
		if vh.Timer <= 0 then
			if vh.Node and vh.Node.Parent then vh.Node:Destroy() end
			TD.voidHole = nil
		end
	end
	if needHud then updateHUD() end

	-- Sinh quai theo dot
	if TD.waveSpawning then
		TD.spawnTimer -= dt
		if TD.spawnTimer <= 0 then
			if #TD.spawnQueue > 0 then
				local kind = table.remove(TD.spawnQueue, 1)
				spawnEnemy(kind)
				TD.spawnTimer = 0.68
			else
				TD.waveSpawning = false
			end
		end
	end

	-- Di chuyen & hoat anh nhun nhay cua quai
	for i = #TD.enemies, 1, -1 do
		local e = TD.enemies[i]
		if e.Dead then
			table.remove(TD.enemies, i)
		else
			if e.PoisonTimer > 0 then
				e.PoisonTimer = math.max(0, e.PoisonTimer - dt)
				damageEnemy(e, e.PoisonDps * dt)
				if e.Dead then table.remove(TD.enemies, i) continue end
			end
			if e.BurnTimer and e.BurnTimer > 0 then
				e.BurnTimer = math.max(0, e.BurnTimer - dt)
				e.BurnTick = (e.BurnTick or 0) + dt
				if e.BurnTick >= 0.5 then
					local chunk = (e.BurnDps or 20) * e.BurnTick
					e.BurnTick = 0
					damageEnemy(e, chunk, nil, nil, nil, nil, e.BurnSrc or "Tháp Lửa")
					if not e.Dead then
						FN.spawnExplosionRing(e.X, e.Y, 10, Color3.fromRGB(248, 122, 34))
					end
				end
				if e.Dead then table.remove(TD.enemies, i) continue end
			end
			if e.SlowTimer > 0 then
				e.SlowTimer = math.max(0, e.SlowTimer - dt)
				if e.SlowTimer == 0 then e.SlowFactor = 1 end
			end
			if e.FrostCoat then e.FrostCoat.Visible = (e.SlowTimer > 0) end
			local stRow = e.Node and e.Node:FindFirstChild("StatusRow")
			if stRow then
				local bd = stRow:FindFirstChild("BurnDot")
				local pd = stRow:FindFirstChild("PoisonDot")
				local sd = stRow:FindFirstChild("SlowDot")
				if bd then bd.Visible = ((e.BurnTimer or 0) > 0) end
				if pd then pd.Visible = ((e.PoisonTimer or 0) > 0) end
				if sd then sd.Visible = ((e.SlowTimer or 0) > 0) end
			end
			if e.Def.Healer and not e.Dead then
				e.HealCd = (e.HealCd or 2.5) - dt
				if e.HealCd <= 0 then
					e.HealCd = 3.2
					local healed = 0
					for _, ally in ipairs(TD.enemies) do
						if not ally.Dead and ally.HP < ally.MaxHP and math.sqrt((ally.X - e.X)^2 + (ally.Y - e.Y)^2) <= 90 then
							local hAmt = math.max(12, math.floor(ally.MaxHP * 0.08))
							ally.HP = math.min(ally.MaxHP, ally.HP + hAmt)
							ally.HpFill.Size = UDim2.fromScale(math.clamp(ally.HP / ally.MaxHP, 0, 1), 1)
							healed += 1
							if healed >= 4 then break end
						end
					end
					if healed > 0 then
						FN.spawnExplosionRing(e.X, e.Y, 44, THEME.TextGreen)
						spawnFloatingText(e.X, e.Y - 12, "+HỒI MÁU", THEME.TextGreen)
					end
				end
			end
			if e.HitFlash > 0 then
				e.HitFlash = math.max(0, e.HitFlash - rawDt)
				e.Body.BackgroundColor3 = Color3.fromRGB(224, 224, 232)
			elseif e.SlowTimer > 0 then
				e.Body.BackgroundColor3 = Color3.fromRGB(96, 186, 224)
			elseif e.BurnTimer and e.BurnTimer > 0 then
				e.Body.BackgroundColor3 = Color3.fromRGB(246, 118, 42)
			elseif e.PoisonTimer > 0 then
				e.Body.BackgroundColor3 = Color3.fromRGB(108, 214, 72)
			else
				e.Body.BackgroundColor3 = e.Def.Color
			end
			if e.WingL and e.WingR then
				local flap = math.sin(e.BobPhase * 1.4) * 20
				e.WingL.Rotation = -18 + flap
				e.WingR.Rotation = 18 - flap
			end
			if e.SprintTimer and e.SprintTimer > 0 then
				e.SprintTimer = math.max(0, e.SprintTimer - dt)
			end
			if e.Def.Boss then
				e.SkillCd -= dt
				if e.SkillCd <= 0 then
					e.SkillCd = 7.8
					local roll = math.random(1, 4)
					if roll == 1 then
						-- Goi 2-3 linh con tai vi tri Boss
						FN.spawnExplosionRing(e.X, e.Y, 44, Color3.fromRGB(178, 82, 224))
						spawnFloatingText(e.X, e.Y - 12, "GỌI LÍNH!", THEME.TextPurple)
						local pool = { "goblin", "spider", "skeleton" }
						local cnt = e.Def.HeroBoss and 3 or 2
						for sIdx = 1, cnt do
							local sub = spawnEnemy(pool[((sIdx - 1) % #pool) + 1])
							if sub then
								sub.Summoned = true
								sub.X = e.X + math.random(-10, 10)
								sub.Y = e.Y + math.random(-10, 10)
								sub.WpIdx = e.WpIdx
								sub.Progress = e.Progress
								sub.Node.Position = UDim2.fromOffset(sub.X, sub.Y)
							end
						end
					elseif roll == 2 then
						-- Dong bang toi da 2 thap gan nhat trong 2.2 giay
						local hit = 0
						for _, tw in ipairs(TD.towers) do
							if math.sqrt((tw.X - e.X)^2 + (tw.Y - e.Y)^2) <= 175 then
								tw.FreezeTimer = math.max(tw.FreezeTimer or 0, 2.2)
								FN.spawnBeamLine(e.X, e.Y, tw.X, tw.Y, THEME.TextCyan, 4, 0.28)
								FN.spawnExplosionRing(tw.X, tw.Y, 26, THEME.TextCyan)
								spawnFloatingText(tw.X, tw.Y - 10, "ĐÓNG BĂNG!", THEME.TextCyan)
								hit += 1
								if hit >= 2 then break end
							end
						end
						if hit <= 0 then e.SprintTimer = 1.8 end
					elseif roll == 3 then
						-- Lam choang 1 thap gan nhat trong 2.0 giay + rung nhe
						local nearT, bestD = nil, 170
						for _, tw in ipairs(TD.towers) do
							local dd = math.sqrt((tw.X - e.X)^2 + (tw.Y - e.Y)^2)
							if dd < bestD then bestD = dd nearT = tw end
						end
						if nearT then
							nearT.StunTimer = math.max(nearT.StunTimer or 0, 2.0)
							TD.shakeTime = math.max(TD.shakeTime or 0, 0.16)
							FN.spawnBeamLine(e.X, e.Y, nearT.X, nearT.Y, Color3.fromRGB(186, 86, 232), 4, 0.25)
							FN.spawnExplosionRing(nearT.X, nearT.Y, 28, Color3.fromRGB(186, 86, 232))
							spawnFloatingText(nearT.X, nearT.Y - 10, "CHOÁNG!", THEME.TextPurple)
						else
							e.SprintTimer = 2.0
						end
					else
						if e.Def.HeroBoss then
							local heal = math.floor(e.MaxHP * 0.04)
							e.HP = math.min(e.MaxHP, e.HP + heal)
							e.HpFill.Size = UDim2.fromScale(math.clamp(e.HP / e.MaxHP, 0, 1), 1)
							FN.spawnExplosionRing(e.X, e.Y, 44, Color3.fromRGB(186, 86, 232))
							spawnFloatingText(e.X, e.Y, "+" .. formatNum(heal) .. " HP", THEME.TextPurple)
						else
							e.SprintTimer = 2.0
							FN.spawnExplosionRing(e.X, e.Y, 36, THEME.TextRed)
							spawnFloatingText(e.X, e.Y - 12, "TĂNG TỐC!", THEME.TextRed)
						end
					end
				end
			elseif not e.Summoned and (e.Kind == "golem" or e.Kind == "orc" or e.Kind == "wraith" or e.Kind == "skeleton" or e.Kind == "scorpion" or e.Elite) then
				-- Quai dac biet / Tinh anh co ky nang rieng: Choang, Dong bang, hoac Goi linh
				e.SkillCd -= dt
				if e.SkillCd <= 0 then
					e.SkillCd = 10.0
					if e.Kind == "golem" or e.Kind == "orc" then
						local nearT, bestD = nil, 125
						for _, tw in ipairs(TD.towers) do
							local dd = math.sqrt((tw.X - e.X)^2 + (tw.Y - e.Y)^2)
							if dd < bestD then bestD = dd nearT = tw end
						end
						if nearT then
							nearT.StunTimer = math.max(nearT.StunTimer or 0, 1.3)
							FN.spawnExplosionRing(nearT.X, nearT.Y, 22, THEME.TextGold)
							spawnFloatingText(nearT.X, nearT.Y - 10, "CHOÁNG!", THEME.TextGold)
						end
					elseif e.Kind == "wraith" or e.Kind == "skeleton" then
						local nearT, bestD = nil, 130
						for _, tw in ipairs(TD.towers) do
							local dd = math.sqrt((tw.X - e.X)^2 + (tw.Y - e.Y)^2)
							if dd < bestD then bestD = dd nearT = tw end
						end
						if nearT then
							nearT.FreezeTimer = math.max(nearT.FreezeTimer or 0, 1.5)
							FN.spawnBeamLine(e.X, e.Y, nearT.X, nearT.Y, THEME.TextCyan, 3, 0.22)
							spawnFloatingText(nearT.X, nearT.Y - 10, "ĐÓNG BĂNG!", THEME.TextCyan)
						end
					elseif (e.Kind == "scorpion" or e.Elite) and #TD.enemies < 32 then
						local sub = spawnEnemy("spider")
						if sub then
							sub.Summoned = true
							sub.X = e.X + math.random(-6, 6)
							sub.Y = e.Y + math.random(-6, 6)
							sub.WpIdx = e.WpIdx
							sub.Progress = e.Progress
							sub.Node.Position = UDim2.fromOffset(sub.X, sub.Y)
							spawnFloatingText(e.X, e.Y - 10, "GỌI LÍNH!", THEME.TextPurple)
						end
					end
				end
			end

			local pathPts = e.Path or TD.pathPoints
			local wp = pathPts[e.WpIdx]
			if wp then
				local dx, dy = wp.x - e.X, wp.y - e.Y
				local dist = math.sqrt(dx * dx + dy * dy)
				local diffSpd = (getDiffDef(saveState.Difficulty).SpdMult or 1.0)
				local sprintMult = (e.SprintTimer and e.SprintTimer > 0) and 1.65 or 1.0
				local blkMult = 1.0
				if e.BlockedTimer and e.BlockedTimer > 0 then
					e.BlockedTimer = math.max(0, e.BlockedTimer - dt)
					blkMult = 0.0
				end
				local step = e.Def.Speed * diffSpd * e.SlowFactor * sprintMult * blkMult * dt
				if dist <= step then
					e.X, e.Y = wp.x, wp.y
					e.WpIdx += 1
				else
					e.X += (dx / dist) * step
					e.Y += (dy / dist) * step
				end
				e.Progress += step
				e.BobPhase += dt * 11
				local bobY = -math.abs(math.sin(e.BobPhase)) * 4
				e.Node.Position = UDim2.fromOffset(e.X, e.Y)
				e.Body.Position = UDim2.new(0.5, 0, 0.5, bobY)
			else
				-- Quai thuong lot vao -1 HP, Boss lot vao la THUA NGAY!
				if e.Def.Boss then
					TD.lives = 0
					showToast("BOSS ĐÃ PHÁ HỦY THÀNH TRÌ!", THEME.TextRed, 3.0)
				else
					TD.lives -= 1
					TD.leaks = (TD.leaks or 0) + 1
				end
				if e.Node and e.Node.Parent then e.Node:Destroy() end
				table.remove(TD.enemies, i)
				updateHUD()
				if TD.lives <= 0 then
					finishMatch(false)
					return
				end
			end
		end
	end

	-- Cap nhat Thanh Mau Boss lon tren cung ban co
	local activeBoss = nil
	for _, e in ipairs(TD.enemies) do
		if not e.Dead and e.Def.Boss then
			if not activeBoss or e.MaxHP > activeBoss.MaxHP then activeBoss = e end
		end
	end
	if activeBoss then
		UI.bossBarBg.Visible = true
		UI.bossBarFill.Size = UDim2.fromScale(math.clamp(activeBoss.HP / activeBoss.MaxHP, 0, 1), 1)
		UI.bossBarLbl.Text = activeBoss.Def.Name .. "  •  " .. formatNum(activeBoss.HP) .. " / " .. formatNum(activeBoss.MaxHP)
	else
		UI.bossBarBg.Visible = false
	end

	-- Kiem tra Bay Duong (Bay Gai & Min No) kich hoat khi quai giam len
	for ti = #TD.traps, 1, -1 do
		local tr = TD.traps[ti]
		tr.Cd = math.max(0, tr.Cd - dt)
		if tr.Cd <= 0 then
			local triggered = false
			for _, e in ipairs(TD.enemies) do
				if not e.Dead and math.sqrt((e.X - tr.X)^2 + (e.Y - tr.Y)^2) <= 22 then
					triggered = true
					if tr.Def.Id == "mine" then
						local mDmg = (tr.Def.Damage + TD.wave * 55 + math.floor(e.MaxHP * (e.Def.Boss and 0.08 or 0.24))) * (1 + (saveState.Upgrades.dmg or 0) * 0.10) * (1 + ((saveState.SkillUpgrades and saveState.SkillUpgrades.mine) or 0) * 0.05)
						FN.spawnExplosionRing(tr.X, tr.Y, tr.Def.Splash or 82, tr.Def.Color)
						for _, oe in ipairs(TD.enemies) do
							if not oe.Dead and math.sqrt((oe.X - tr.X)^2 + (oe.Y - tr.Y)^2) <= (tr.Def.Splash or 82) then
								damageEnemy(oe, mDmg, nil, nil, nil, nil, "Mìn Nổ")
							end
						end
						tr.Uses = 0
					else
						local sDmg = (tr.Def.Damage + TD.wave * 18 + math.floor(e.MaxHP * (e.Def.Boss and 0.025 or 0.08))) * (1 + (saveState.Upgrades.dmg or 0) * 0.08) * (1 + ((saveState.SkillUpgrades and saveState.SkillUpgrades.spike) or 0) * 0.05)
						damageEnemy(e, sDmg, tr.Def.Slow, 1.4, nil, nil, "Bẫy Gai")
						FN.spawnExplosionRing(tr.X, tr.Y, 18, tr.Def.Color)
						tr.Uses -= 1
						tr.Cd = 0.50
					end
					break
				end
			end
			if triggered and tr.Uses <= 0 then
				if tr.Node and tr.Node.Parent then tr.Node:Destroy() end
				table.remove(TD.traps, ti)
			end
		end
	end

	-- Thoi tiet theo ban do & khoi thanh tri khi mau thap
	if not saveState.LowFx then
		TD.weatherTimer = (TD.weatherTimer or 0.5) - rawDt
		if TD.weatherTimer <= 0 then
			TD.weatherTimer = 0.75
			spawnWeatherParticle(TD.map)
		end
		local lowHp = (TD.lives / math.max(1, TD.maxLives) <= 0.35) or (TD.maxLives <= 3 and TD.lives < TD.maxLives)
		if lowHp then
			TD.smokeTimer = (TD.smokeTimer or 0.6) - rawDt
			if TD.smokeTimer <= 0 then
				TD.smokeTimer = 0.55
				local pEnd = TD.pathPoints[#TD.pathPoints]
				if pEnd then spawnCastleSmoke(pEnd.x, pEnd.y) end
			end
		end
	end

	-- Thap tim muc tieu theo TargetMode + huong Buff tu Thap Buff + Kiem tra choang Boss
	for _, t in ipairs(TD.towers) do
		local disabled = false
		if t.FreezeTimer and t.FreezeTimer > 0 then
			t.FreezeTimer = math.max(0, t.FreezeTimer - dt)
			if t.FreezeTimer > 0 then
				disabled = true
				if t.StunBadge then
					t.StunBadge.Text = "ĐÓNG BĂNG"
					t.StunBadge.BackgroundColor3 = Color3.fromRGB(32, 148, 214)
					t.StunBadge.TextColor3 = Color3.fromRGB(236, 248, 255)
					t.StunBadge.Visible = true
				end
			end
		end
		if t.StunTimer and t.StunTimer > 0 then
			t.StunTimer = math.max(0, t.StunTimer - dt)
			if t.StunTimer > 0 and not disabled then
				disabled = true
				if t.StunBadge then
					t.StunBadge.Text = "CHOÁNG"
					t.StunBadge.BackgroundColor3 = Color3.fromRGB(132, 42, 186)
					t.StunBadge.TextColor3 = THEME.TextGold
					t.StunBadge.Visible = true
				end
			end
		end
		if disabled then
			if t.LaserBeams then for _, bm in ipairs(t.LaserBeams) do if bm and bm.Parent then bm.Visible = false end end end
			continue
		end
		if t.StunBadge and t.StunBadge.Visible then
			t.StunBadge.Visible = false
		end
		if t.Def.Kind == "Barracks" and t.Soldiers then
			local bDmg = getTowerBuffMults(t)
			for _, s in ipairs(t.Soldiers) do
				if not s.Alive then
					s.RespawnCd -= dt
					if s.RespawnCd <= 0 then
						s.Alive = true
						s.X = t.X
						s.Y = t.Y
						local hpMult = (t.Branch == "Bảo Vệ") and 2.15 or ((t.Branch == "Chiến Binh") and 1.25 or 1.0)
						s.MaxHP = math.floor((120 + t.Level * 55) * hpMult)
						s.HP = s.MaxHP
						s.OutCombat = 0
						if s.Node then
							s.Node.Position = UDim2.fromOffset(s.X, s.Y)
							s.Node.Visible = true
						end
						if s.HpBar then s.HpBar.Size = UDim2.fromOffset(18, 3) end
					end
				else
					local mdx = (s.TX or s.X) - s.X
					local mdy = (s.TY or s.Y) - s.Y
					local mdist = math.sqrt(mdx * mdx + mdy * mdy)
					if mdist > 2 then
						local mstep = math.min(mdist, 115 * dt)
						s.X += (mdx / mdist) * mstep
						s.Y += (mdy / mdist) * mstep
						if s.Node then s.Node.Position = UDim2.fromOffset(s.X, s.Y) end
					end
					s.AtkCd = math.max(0, s.AtkCd - dt)
					local tgt, bestD = nil, 38
					for _, e in ipairs(TD.enemies) do
						if not e.Dead then
							local dd = math.sqrt((e.X - s.X)^2 + (e.Y - s.Y)^2)
							if dd < bestD then bestD = dd tgt = e end
						end
					end
					if tgt then
						s.OutCombat = 0
						tgt.BlockedTimer = 0.22
						if s.AtkCd <= 0 then
							s.AtkCd = math.max(0.40, t.FireRate)
							local hitVal = t.Damage * (bDmg or 1)
							damageEnemy(tgt, hitVal, nil, nil, nil, nil, t.Def.Name, t)
							if t.Branch == "Chiến Binh" then
								-- Chien Binh chem lan AoE 38px (55% ST)
								FN.spawnExplosionRing(tgt.X, tgt.Y, 24, Color3.fromRGB(248, 122, 48))
								for _, oe in ipairs(TD.enemies) do
									if oe ~= tgt and not oe.Dead and math.sqrt((oe.X - tgt.X)^2 + (oe.Y - tgt.Y)^2) <= 38 then
										damageEnemy(oe, hitVal * 0.55, nil, nil, nil, nil, t.Def.Name, t)
									end
								end
							else
								FN.spawnExplosionRing(tgt.X, tgt.Y, 12, THEME.TextCyan)
							end
						end
						local defMult = (t.Branch == "Bảo Vệ") and 0.65 or 1.0
						local inDmg = (tgt.Def.Damage or 1) * 14 * defMult * dt
						s.HP -= inDmg
						if t.Branch == "Bảo Vệ" then
							-- Khien Bao Ve phan 35% ST len quai dang tan cong
							local thorn = math.max(inDmg * 0.35, t.Damage * 0.35 * dt)
							damageEnemy(tgt, thorn, nil, nil, nil, nil, t.Def.Name, t)
						end
						if s.HpBar then s.HpBar.Size = UDim2.fromOffset(math.max(1, math.floor(18 * math.clamp(s.HP / math.max(1, s.MaxHP), 0, 1))), 3) end
						if s.HP <= 0 then
							s.Alive = false
							s.RespawnCd = 5.5
							if s.Node then s.Node.Visible = false end
						end
					else
						s.OutCombat = (s.OutCombat or 0) + dt
						if s.OutCombat >= 2.0 and s.HP < s.MaxHP then
							local regenRate = (t.Branch == "Bảo Vệ") and 0.20 or 0.12
							s.HP = math.min(s.MaxHP, s.HP + s.MaxHP * regenRate * dt)
							if s.HpBar then s.HpBar.Size = UDim2.fromOffset(math.max(1, math.floor(18 * math.clamp(s.HP / math.max(1, s.MaxHP), 0, 1))), 3) end
						end
					end
				end
			end
		elseif t.Def.Kind == "Laser" and (t.Level or 1) >= 4 then
			local bDmg, bRate, bRange = getTowerBuffMults(t)
			local effRange = t.Range * (bRange or 1)
			local maxBeams = (t.Level >= 5 and t.Branch == "Siêu Tốc") and 4 or ((t.Level >= 5) and 3 or 2)
			local cands = {}
			for _, e in ipairs(TD.enemies) do
				if not e.Dead and math.sqrt((e.X - t.X)^2 + (e.Y - t.Y)^2) <= effRange then
					table.insert(cands, e)
				end
			end
			local mode = t.TargetMode or "First"
			table.sort(cands, function(a, b)
				if mode == "Strong" then return a.HP > b.HP
				elseif mode == "Weak" then return a.HP < b.HP
				else return a.Progress > b.Progress end
			end)
			t.LaserBeams = t.LaserBeams or {}
			local rageDmg = ((TD.rageTimer or 0) > 0) and 1.50 or 1.0
			local rageRate = ((TD.rageTimer or 0) > 0) and 0.60 or 1.0
			local dpsPerBeam = (t.Damage * bDmg * rageDmg) / math.max(0.12, t.FireRate * bRate * rageRate)
			local activeCount = math.min(maxBeams, #cands)
			if activeCount > 0 then
				t.Turret.Rotation = math.deg(math.atan2(cands[1].Y - t.Y, cands[1].X - t.X))
			end
			for bi = 1, math.max(activeCount, #t.LaserBeams) do
				local bm = t.LaserBeams[bi]
				if bi <= activeCount then
					local tgt = cands[bi]
					if not (bm and bm.Parent) then
						bm = Instance.new("Frame")
						bm.AnchorPoint = Vector2.new(0.5, 0.5)
						bm.BackgroundColor3 = Color3.fromRGB(242, 72, 172)
						bm.BackgroundTransparency = 0.14
						bm.BorderSizePixel = 0
						bm.ZIndex = 20
						bm.Parent = UI.fxLayer
						addCorner(bm, 99)
						addStroke(bm, Color3.fromRGB(255, 164, 224), 1.4)
						local core = Instance.new("Frame")
						core.Size = UDim2.new(1, 0, 0, 3)
						core.Position = UDim2.fromScale(0.5, 0.5)
						core.AnchorPoint = Vector2.new(0.5, 0.5)
						core.BackgroundColor3 = Color3.fromRGB(255, 250, 232)
						core.BorderSizePixel = 0
						core.ZIndex = 21
						core.Parent = bm
						addCorner(core, 99)
						local tip = Instance.new("Frame")
						tip.Size = UDim2.fromOffset(12, 12)
						tip.Position = UDim2.fromScale(1, 0.5)
						tip.AnchorPoint = Vector2.new(0.5, 0.5)
						tip.BackgroundColor3 = Color3.fromRGB(255, 236, 168)
						tip.BorderSizePixel = 0
						tip.ZIndex = 22
						tip.Parent = bm
						addCorner(tip, 99)
						addStroke(tip, Color3.fromRGB(246, 92, 186), 1.6)
						t.LaserBeams[bi] = bm
					end
					local ldx, ldy = tgt.X - t.X, tgt.Y - t.Y
					local ldist = math.max(2, math.sqrt(ldx * ldx + ldy * ldy))
					local pulse = math.sin(os.clock() * 28 + bi) * 1.2
					bm.Size = UDim2.fromOffset(ldist, ((t.Level >= 4) and 7 or 6) + pulse)
					bm.Position = UDim2.fromOffset((t.X + tgt.X) * 0.5, (t.Y + tgt.Y) * 0.5)
					bm.Rotation = math.deg(math.atan2(ldy, ldx))
					bm.Visible = true
					local hitDmg = dpsPerBeam * dt
					if (tgt.PoisonTimer or 0) > 0 then hitDmg *= 1.25 end
					damageEnemy(tgt, hitDmg, nil, nil, nil, nil, t.Def.Name, t)
				elseif bm and bm.Parent then
					bm.Visible = false
				end
			end
		elseif t.Def.Kind ~= "Buff" then
			t.Cooldown = math.max(0, t.Cooldown - dt)
			local bDmg, bRate, bRange = getTowerBuffMults(t)
			local effRange = t.Range * (bRange or 1)
			local mode = t.TargetMode or "First"
			local bestE, bestVal = nil, nil
			for _, e in ipairs(TD.enemies) do
				if not e.Dead then
					local d = math.sqrt((e.X - t.X)^2 + (e.Y - t.Y)^2)
					if d <= effRange then
						local val = (mode == "Strong") and e.HP or ((mode == "Weak") and -e.HP or e.Progress)
						if bestVal == nil or val > bestVal then
							bestVal = val
							bestE = e
						end
					end
				end
			end
			if bestE then
				t.Turret.Rotation = math.deg(math.atan2(bestE.Y - t.Y, bestE.X - t.X))
				if t.Cooldown <= 0 then
					local rageDmg = ((TD.rageTimer or 0) > 0) and 1.50 or 1.0
					local rageRate = ((TD.rageTimer or 0) > 0) and 0.60 or 1.0
					t.Cooldown = math.max(0.08, t.FireRate * bRate * rageRate)
					fireTower(t, bestE, t.Damage * bDmg * rageDmg)
				end
			end
		end
	end

	-- Cap nhat Dam May Sam Set vinh vien cua Loi Dien Cap 4+
	if TD.stormClouds and #TD.stormClouds > 0 then
		for ci = #TD.stormClouds, 1, -1 do
			local cl = TD.stormClouds[ci]
			if not (cl.Node and cl.Node.Parent) then
				table.remove(TD.stormClouds, ci)
			else
				cl.StrikeCd = math.max(0, (cl.StrikeCd or 0) - dt)
				local bestE, bestScore = nil, -1
				for _, e in ipairs(TD.enemies) do
					if not e.Dead then
						local d = math.sqrt((e.X - cl.X)^2 + (e.Y - cl.Y)^2)
						local sc = (e.Progress or 0) - d * 0.25
						if bestE == nil or sc > bestScore then bestScore = sc bestE = e end
					end
				end
				if bestE then
					local tx, ty = bestE.X, bestE.Y - 24
					local dx, dy = tx - cl.X, ty - cl.Y
					local d = math.sqrt(dx * dx + dy * dy)
					if d > 4 then
						local mv = math.min(d, 120 * dt)
						cl.X += (dx / d) * mv
						cl.Y += (dy / d) * mv
					end
					cl.Node.Position = UDim2.fromOffset(cl.X, cl.Y + math.sin(os.clock() * 4 + ci) * 2)
					if d <= 36 and cl.StrikeCd <= 0 then
						cl.StrikeCd = 0.75
						local baseD = (cl.Tower and cl.Tower.Damage) or 40
						local cDmg = math.max(1, baseD * 0.20 * (cl.PowerMult or 1))
						local boltCol = ((cl.PowerMult or 1) > 1.01) and Color3.fromRGB(252, 212, 78) or Color3.fromRGB(118, 242, 255)
						FN.spawnLightningBolt(cl.X, cl.Y + 6, bestE.X, bestE.Y, boltCol)
						FN.spawnHitSparks(bestE.X, bestE.Y, boltCol, 2)
						damageEnemy(bestE, cDmg, nil, nil, nil, nil, "Lôi Điện", cl.Tower)
					end
				end
			end
		end
	end

	-- Cap nhat dan bay & va cham
	for i = #TD.projectiles, 1, -1 do
		local p = TD.projectiles[i]
		if p.Target and not p.Target.Dead then
			p.TX, p.TY = p.Target.X, p.Target.Y
		end
		local dx, dy = p.TX - p.X, p.TY - p.Y
		local dist = math.sqrt(dx * dx + dy * dy)
		local step = p.Speed * dt
		if dist <= step + 4 then
			if p.Splash then
				FN.spawnExplosionRing(p.TX, p.TY, p.Splash, p.Color)
				FN.spawnHitSparks(p.TX, p.TY, Color3.fromRGB(255, 178, 62), 5)
				for _, e in ipairs(TD.enemies) do
					if not e.Dead then
						local ed = math.sqrt((e.X - p.TX)^2 + (e.Y - p.TY)^2)
						if ed <= p.Splash then
							local spDmg = p.Damage
							if (e.SlowTimer or 0) > 0 then
								local shatter = math.min(e.Def.Boss and 180 or 120, math.floor(e.MaxHP * 0.04))
								spDmg = p.Damage * 1.30 + shatter
								spawnFloatingText(e.X, e.Y - 12, "VỠ BĂNG!", THEME.TextCyan)
							end
							if p.SrcName == "Đại Bác" then
								e.BlockedTimer = math.max(e.BlockedTimer or 0, e.Def.Boss and 0.15 or 0.40)
							end
							damageEnemy(e, spDmg, p.Slow, p.SlowDur, p.PoisonDps, p.PoisonDur, p.SrcName, p.SrcTower)
						end
					end
				end
			elseif p.Target and not p.Target.Dead then
				if p.Slow then
					FN.spawnExplosionRing(p.TX, p.TY, 20, THEME.TextCyan)
					FN.spawnHitSparks(p.TX, p.TY, Color3.fromRGB(168, 242, 255), 3)
				elseif p.PoisonDps then
					FN.spawnExplosionRing(p.TX, p.TY, 18, THEME.TextGreen)
					FN.spawnHitSparks(p.TX, p.TY, Color3.fromRGB(152, 248, 96), 3)
				else
					FN.spawnHitSparks(p.TX, p.TY, p.Color or THEME.TextGold, 2)
				end
				damageEnemy(p.Target, p.Damage, p.Slow, p.SlowDur, p.PoisonDps, p.PoisonDur, p.SrcName, p.SrcTower)
			end
			if p.Node and p.Node.Parent then p.Node:Destroy() end
			table.remove(TD.projectiles, i)
		else
			p.X += (dx / dist) * step
			p.Y += (dy / dist) * step
			p.Node.Position = UDim2.fromOffset(p.X, p.Y)
			if not p.Splash then p.Node.Rotation = math.deg(math.atan2(dy, dx)) end
		end
	end

	if TD.drops and #TD.drops > 0 then
		for di = #TD.drops, 1, -1 do
			local dr = TD.drops[di]
			dr.Life -= rawDt
			if dr.Collected or dr.Life <= 0 or not (dr.Node and dr.Node.Parent) then
				if dr.Node and dr.Node.Parent then dr.Node:Destroy() end
				table.remove(TD.drops, di)
			else
				dr.Node.Position = UDim2.fromOffset(dr.X, dr.Y + math.sin(os.clock() * 5 + di) * 2.5)
				if dr.Life < 2.2 then
					dr.Node.Visible = (math.floor(os.clock() * 8) % 2 == 0)
				end
			end
		end
	end

	-- Kiem tra hoan thanh dot quai + thuong Sao + Tu Dong Goi Dot
	if (TD.waveSpawning or #TD.enemies > 0) and (not TD.lastEarlyUi or os.clock() - TD.lastEarlyUi >= 0.45) then
		TD.lastEarlyUi = os.clock()
		local eb = getEarlyWaveBonus()
		if eb > 0 then
			UI.waveBtnLbl.Text = "GỌI SỚM +" .. tostring(eb)
			if UI.waveFace then UI.waveFace.BackgroundColor3 = Color3.fromRGB(234, 158, 34) end
		end
	end
	if not TD.waveSpawning and #TD.enemies == 0 and TD.wave > 0 then
		if (not TD.map.Endless) and TD.wave >= TD.map.Waves then
			finishMatch(true)
		elseif UI.waveBtnLbl.Text == "ĐANG CHIẾN..." and TD.waveCleared ~= TD.wave then
			TD.waveCleared = TD.wave
			UI.waveBtnLbl.Text = "GỌI ĐỢT " .. tostring(TD.wave + 1)
			addQuestProg("wave", 1)
			local bonus = 35 + TD.wave * 10
			local interest = math.min(350, math.floor((TD.gold or 0) * 0.05))
			TD.gold += bonus + interest
			FN.saveActiveMatch()
			local wStars = math.max(2, math.floor(2 * (getDiffDef(saveState.Difficulty).StarMult or 1) + 0.5))
			local endlessExtra = 0
			if TD.map.Endless and TD.wave % 5 == 0 then
				local tier = math.floor(TD.wave / 5)
				endlessExtra = 5 + tier * 5
				wStars += endlessExtra
			end
			saveState.Stars += wStars
			if TD.wave > (saveState.BestWave[TD.map.Id] or 0) then
				saveState.BestWave[TD.map.Id] = TD.wave
			end
			saveData()
			TD.autoTimer = 2.4
			local intTxt = (interest > 0) and (" (+" .. interest .. " lãi 5%)") or ""
			if endlessExtra > 0 then
				showToast("MỐC VÔ TẬN ĐỢT " .. TD.wave .. "! +" .. bonus .. intTxt .. " & +" .. wStars .. "!", THEME.TextGold, 3.0)
			else
				showToast("Xong Đợt " .. TD.wave .. "! +" .. bonus .. intTxt .. " & +" .. wStars, THEME.TextGreen, 2.2)
			end
			updateHUD()
		elseif TD.autoWave then
			TD.autoTimer -= dt
			if TD.autoTimer <= 0 then
				startNextWave(true)
			end
		end
	end
end))

screenGui.Destroying:Connect(function()
	TD.active = false
	for _, c in ipairs(connections) do
		if c.Connected then c:Disconnect() end
	end
end)
end)
if not _ok then
	local errMsg = "[ThuThanh2D v12.14 ERROR]: " .. tostring(_err)
	warn(errMsg)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = (typeof(gethui) == "function" and select(2, pcall(gethui))) or (lp and lp:FindFirstChildOfClass("PlayerGui"))
		if pg then
			local eg = Instance.new("ScreenGui")
			eg.Name = "ThuThanh2D_ErrBox"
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
