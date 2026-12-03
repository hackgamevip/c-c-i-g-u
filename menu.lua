-- ============================================================
-- THU THANH 2D (TOWER DEFENSE) v11.7 - KHO DO + NUT TRON 3D + HOI MAU THANH + 3 SAO MAP + TOGGLE + XAC NHAN THOAT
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
	{ Id = "easy",   Name = "Dễ",          Lives = 40, HpMult = 0.90, SpdMult = 0.98, StarMult = 1.00, Color = Color3.fromRGB(82, 206, 108),  Top = Color3.fromRGB(64, 196, 92),  Bot = Color3.fromRGB(28, 134, 54) },
	{ Id = "normal", Name = "Bình Thường", Lives = 25, HpMult = 1.30, SpdMult = 1.05, StarMult = 1.65, Color = Color3.fromRGB(84, 178, 228),  Top = Color3.fromRGB(54, 152, 214), Bot = Color3.fromRGB(28, 92, 164) },
	{ Id = "hard",   Name = "Khó",         Lives = 10, HpMult = 1.85, SpdMult = 1.12, StarMult = 2.40, Color = Color3.fromRGB(228, 148, 56),  Top = Color3.fromRGB(218, 94, 52),  Bot = Color3.fromRGB(154, 42, 32) },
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
	StarMilestones = {},
	SfxOn = true,
	SfxVol = 0.7,
	LowFx = false,
	Hide3D = false,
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
		{ Id = "kills",   Track = "kills", Title = "Tiêu diệt 50 quái vật",          Goal = 50,   Progress = 0, Reward = 10, Claimed = false },
		{ Id = "boss",    Track = "boss",  Title = "Hạ gục 2 Boss bất kỳ",           Goal = 2,    Progress = 0, Reward = 12, Claimed = false },
		{ Id = "skill",   Track = "skill", Title = "Dùng kỹ năng hoặc bẫy 5 lần",    Goal = 5,    Progress = 0, Reward = 8,  Claimed = false },
		{ Id = "build",   Track = "build", Title = "Xây dựng 12 tòa tháp",           Goal = 12,   Progress = 0, Reward = 8,  Claimed = false },
		{ Id = "tier3",   Track = "tier3", Title = "Nâng 3 tháp lên Cấp 3",          Goal = 3,    Progress = 0, Reward = 10, Claimed = false },
		{ Id = "wave",    Track = "wave",  Title = "Vượt qua 10 đợt quái",           Goal = 10,   Progress = 0, Reward = 12, Claimed = false },
		{ Id = "win",     Track = "win",   Title = "Chiến thắng 2 ải bất kỳ",        Goal = 2,    Progress = 0, Reward = 18, Claimed = false },
		{ Id = "kills2",  Track = "kills", Title = "Tiêu diệt 250 quái vật",         Goal = 250,  Progress = 0, Reward = 25, Claimed = false },
		{ Id = "kills3",  Track = "kills", Title = "Tiêu diệt 1,000 quái vật",       Goal = 1000, Progress = 0, Reward = 60, Claimed = false },
		{ Id = "boss2",   Track = "boss",  Title = "Hạ gục 10 Boss bất kỳ",          Goal = 10,   Progress = 0, Reward = 35, Claimed = false },
		{ Id = "skill2",  Track = "skill", Title = "Dùng kỹ năng hoặc bẫy 25 lần",   Goal = 25,   Progress = 0, Reward = 22, Claimed = false },
		{ Id = "build2",  Track = "build", Title = "Xây dựng 50 tòa tháp",           Goal = 50,   Progress = 0, Reward = 25, Claimed = false },
		{ Id = "tier3_2", Track = "tier3", Title = "Nâng 15 tháp lên Cấp 3",         Goal = 15,   Progress = 0, Reward = 30, Claimed = false },
		{ Id = "wave2",   Track = "wave",  Title = "Vượt qua 50 đợt quái",           Goal = 50,   Progress = 0, Reward = 40, Claimed = false },
		{ Id = "win2",    Track = "win",   Title = "Chiến thắng 10 ải bất kỳ",       Goal = 10,   Progress = 0, Reward = 55, Claimed = false },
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
			if type(tbl.SfxOn) == "boolean" then saveState.SfxOn = tbl.SfxOn end
			if type(tbl.LowFx) == "boolean" then saveState.LowFx = tbl.LowFx end
			if type(tbl.Hide3D) == "boolean" then saveState.Hide3D = tbl.Hide3D end
			if type(tbl.StageUnlocked) == "table" then for k, v in pairs(tbl.StageUnlocked) do saveState.StageUnlocked[k] = math.clamp(tonumber(v) or 1, 1, 7) end end
			if type(tbl.StageStars) == "table" then for k, v in pairs(tbl.StageStars) do saveState.StageStars[k] = math.clamp(tonumber(v) or 0, 0, 3) end end
			if type(tbl.StageDiffUnlocked) == "table" then for k, v in pairs(tbl.StageDiffUnlocked) do saveState.StageDiffUnlocked[k] = math.clamp(tonumber(v) or 1, 1, 3) end end
			if type(tbl.SkillStock) == "table" then for k, v in pairs(tbl.SkillStock) do saveState.SkillStock[k] = math.max(0, math.floor(tonumber(v) or 0)) end end
			if type(tbl.UsedCodes) == "table" then for k, v in pairs(tbl.UsedCodes) do if v == true then saveState.UsedCodes[k] = true end end end
			if type(tbl.FirstCleared) == "table" then for k, v in pairs(tbl.FirstCleared) do if v == true then saveState.FirstCleared[k] = true end end end
			if type(tbl.Perfect3Star) == "table" then for k, v in pairs(tbl.Perfect3Star) do if v == true then saveState.Perfect3Star[k] = true end end end
			if type(tbl.StarMilestones) == "table" then for k, v in pairs(tbl.StarMilestones) do if v == true then saveState.StarMilestones[tostring(k)] = true end end end
			if saveState.Difficulty == "insane" or saveState.Difficulty == "hell" then saveState.Difficulty = "hard" end
			if type(tbl.SfxVol) == "number" then saveState.SfxVol = math.clamp(tbl.SfxVol, 0.2, 1.0) end
			if type(tbl.MapStars) == "table" then
				for k, v in pairs(tbl.MapStars) do if type(v) == "number" then saveState.MapStars[k] = math.clamp(math.floor(v), 0, 3) end end
			end
			if type(tbl.Bag) == "table" then
				for k, v in pairs(tbl.Bag) do if type(v) == "number" and saveState.Bag[k] ~= nil then saveState.Bag[k] = math.max(0, math.floor(v)) end end
			end
			if type(tbl.TowerUpgrades) == "table" then
				for k, v in pairs(tbl.TowerUpgrades) do
					if type(v) == "number" and saveState.TowerUpgrades[k] ~= nil then saveState.TowerUpgrades[k] = math.clamp(math.floor(v), 0, 10) end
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

function FN.setBtnAfford(btn, face, afford)
	if not (btn and face) then return end
	pcall(function()
		local c1 = afford and Color3.fromRGB(54, 206, 92) or Color3.fromRGB(218, 52, 58)
		local c2 = afford and Color3.fromRGB(22, 138, 54) or Color3.fromRGB(142, 24, 32)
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
	btn_start = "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",
	btn_exit_lobby = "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",
	icon_goldbag = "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",
	icon_star3d = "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",
	icon_coin3d = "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",
	btn_upgrade = "iVBORw0KGgoAAAANSUhEUgAAAKAAAAA2CAMAAAB3LmJBAAACf1BMVEVoXRjlUgDdRQDd31fltBogJwhhJQDr26Tj3uAVXgUX5RZe4ByV70WmmlOW7yiolBellpbaLwDhSQD/mgDFvcAcAAAaAABVkxRhFAB5Xl+wOAD//wDO3Q8AVQAgrAxGCgBABAB/fwC8PQCNdT+RfVqRkQD7uUD7lwL7uAP7xAP7pgT7+/v7igLxWQUrAwEAAAAXAAD4ZQH75TNKCwDjNQD7dgDtSgAiAADROwCddAH7+Gj+4wTbMgD82AloEQBuJQBnDgBMFgJGJipP9xQ2FRKtRwJZJgHNhwVvVlj71yn4+VbMWQGyVQLq6OpwNgFv9wuqZwNkSEqJdXdVNzgeAACTOALb1tWP+QrRysr4943EuroFmAWs+Qizp6iYhof7yyo09xyxdgSnl5j76UsDuAd6Y2SLRgKXZQLTlgQZSAUs+SORWAPQYwH+9wUV+CiPKACCbG68srPNdwQMowgJ1hAoAADPpgH/fQDi3Nr89Dj5+dAcAAA8HCJVAACuNwD76W4JxQ0jAAAp1xFeREWqVQCyhwYCiQIpAwAnNQVYKQBaPkF4RwGOfYHaQgDG+zH22EoqAQBTMwtE+CF/AABs3QmEHACrKgDKTADWVAD/AADkSgD9+K8/AgA0BwA0KAqs/zMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADqwL5CAAAAoHRSTlP8FqP8+/wi/f38+/z8/Pv8/PxaCv1vjPyb/VUC+gP8YdkCjv39B/36+fr8/fz8+wD8/Pz8/Pv809f+/Pv7+/78//z8+vz8/fz8/Pz8/v39+v38/PzQ/P37/fz9+/v8/Pz6/Pz8/Pz8/fz8+/38+/v6/P38+/uK/QX9/P2r/QP6/Pyv+/0D/ftU/Bj9/f3P/Pxp/fsC+////BgBcfwKKfz8H95GiwAAC+9JREFUeNrFmolf28YSxxUg99E2Se+++5Asy+MVRuYVkF058g2ujWOHm3LTEAKEQIAkEJr7TpqXu0n/1TezK8sy0KTJ54X+AEl7fzUzu1pbSEFXjy7i4V+vrn/62Xrzm3WcH44fF0cu51IUbFXdmxbVt+p2/cH1m0jxS5VKCnp08/r5Zkjkpia+/WM0MXU7AbD+YFcweHEjIGa8WoDExKI5TWp9i0xzqxzT5Plmq1mpwi9Ns6aFWWlgukdvP4sTFizc3GzBXetwexHJfKqsGTopIBT+cHK6D1SkG5qs4D1dTcCDjYDXIdcw3ao4bLqXcJtUGVLXVNMcgvVdws0O4AJcnW5VkU5rGBxZa2lp6Sa1fBBlMpmWDD/z64ynZOT+oIwQhmo2JJpvuhb8JbhgNUwrBhakqf7ycmNj48jISKOj5cYPLzHaCDEPamgnn5kThBLNjwXrm1bZMOT7mUz3it/f0ioamT6U6Vtc9PGr7ZBpNqJ5G8hWZmL9aw54EeNvsVUzjAbE85NaOF5atFAeArMmt42QGEda7hOhYi0gHFpwF0wQ32BmWfB1V83nMxdt+MdBm139fYTK22sobwc005kRTTeUJOCCKGEAJkyZ+Bp3e/icypNg17dk6h/+PkIFJQ4CVdlUKsp4tTexmplGwzB8ufPBi1LwJnzkMww10zrC+dZaXfcS3+v6lZW+e0g4ZHpH2mA3+qkAVOTbcLWx3OXdUsuDhi5Pwit08YOETzO0TKNJeC9HkC9timbmVfYQrbrS19dXL1UItyKosc17yKdMJpOLtYSNMoZh7lMEPJ9X0MHLZhpR1pAOzec0G2ISReW9vr4TJzjh2xBU5T0QiSbHAGDC4xpFMdNownzz19IvMCkb2rLpM3EpMtNpNJ/TcELw1SPeie9P3JNY/o3Dq/ict5LvTjh0e3ycDZTLF8C9PU6KJtQ0eCVdtxRNV5Z9vjTHS7uVbnO+lXucD4WEE28YXrWgc+ACS76r/aaYfYHF/P47LFFbYiq6IVufSp/l0MNpnLXdK2kkdMtz7CNcFrv7KnzHvv9VYlO+Db5xzrx+j9+/ZIPs5iieib0hNnyVSeXLszG/f7gT+SBZM9mxAvo495l0flzVtUafkn65ZrrmQ3+xg5m+b+5V+VBEWB1kMj+RzyNOMp/PJzFeh2mcLpbzqUNYgJZMTkxMDeFA8kQuER1PVgNVSU5FEzlqq0xCyl/u9/cUAc6oSdKk6vpQ07Xx89L5dlmXEdCXxgeax1/I18fxXL4ffkbC2zQC/SSBoWByiE4sn2cDA4x1fgwJJYERjzlJRuecMgXsQiwGLDFJ7VRVkXFKxGI2A7zbIdbZD/QHp4Z4h9goRxUJEIMwflw6nkdA03WLUALqK3zfV/iOnTx58tDnLI+DEGQOuspLPZCwYl3lchGSNkv1988yQLCBpXI5BpZdXtqTggRLdeFU2zMA6H3OZ8PBJczpKuDdyhYr9vcP2yynQnGuf26uf3gMICkIEbC9WWrOa7pq8khRKz5IYvwd+i/JNd+xn1Bnzx67YdEoOE40RutmJ4MCnlJMzgGlY6CeYQTUAxDj5WzAL7QbZwE1TMBuJ2cM73aclfFqmOVV6HSyyzYIJ20A5GzCOlPs0P5e0vwhl+9a77Vr13r37QXuJxyHA/pjjANCEoMJNcCSSZotxCwAU/6KsAz7pmCt6IKlWrybDohWAf39GOrc1rrhARTjCutMsM/3kb1GP//1mNAP+3pHz6Iu7QSnjgPYzwELMC6wyiznAJa5BWe5gTpjWKncSeGhRC9w48U+JmRoZx/zbgp4hwSYukzmt6MOoGtBn+oVTgB4fePGjb29+w8JPNT8tZ07b9ywWbQW0F8scguGMFnGzm9BXgD6Z20Owh3IWKyI4X8Gx4UxkQNdXQNFCMGSv2OOG40AO2x+vzFLrbWgXAuoquM0o8CeP7Df4Tt5ev4azU1mJTcA9ghA6v7OAA2dAwHYwQtovFusOJZKfVlg7aqa5CYrgAXUHVAEHy0QmcUBLR6ytYDtWwCqp9rb4/Dj6AGX7/Ro706rPd6uqV7APeRkHnBA1rtMIwEB7ulAdPxLjfGZ0yUCLUeAVL8IZyykK41TagB4D4xc3NXFoyPBx/AAKupmabD30oFjPzt8py/17gzJcjUMOOAdYSzsvkhsMcGKmf3O3E3RHCnyee1fwpmAc5zmyC1oB7wTAJtugvjngLmTJMXGawCNrQBxLwO9+w/88DOufsR3et/8XphUNgDOFitd0rBLZNA5bsE5GpkKinwqF8b6HcAk9yGuTnbHnp4UPef8HeUOvhw4gF0peqq8BZAeYFEYPYAWrBASID2eKlX4OjjAHUYx1eGuHTECPMpmxVIHPBoZzPEZjoPydbPjsj3Mm/e4zWY5YKGIzxyIC09pvwmoDFmQsF8f2//n+fneikZHwbYhKnsB77AYJ7vFRy1zU8yyo3yd7hLD8lWPFwxzz0Wg7ELttHlsdlBpDxOzmIEVdwLdBQxsAMSFWqpfnoD9+y6hRh2dnWdXGw++BodQxKAIbf9lxOiIiYdHF5mlh89PArS7HJo9FsuqstrOLlf4OnnjlG3zOjYBXgjFs4Ymu4BxAahtsCD882XrdAPs3PujV8zGXWS3PS4q8wW3E4SlUmiVOeYk7Dkeidz7+GC1RRTMxZilIaBmsQK3YccswFEx7XlcXqZ4tC1NE1MRj1qgCih7+ZLQ8LK7dfqjh6Ea5fADfMtaIoGj4G+OFS8XbCgxu4h7lWIhFWPxOC54hRjECoUYiwLcKuIuCpeT2JezKQqtUzK2k7N4VZidTeF2BmumiiyaBXssVQS7UMCEzHuX5SpgHAFVWa4BnDTXVjLT0/z7NM/n1ZHuBs1KiNan+O4oakT5FokOIcOwqgm9xDdPJT0qtlEQPaVxQC1rOfuqUoSfslq1D8iK3vnBCOirzdL5khEwKEPA0UmGpIkb2PtpocFB/CXV1+MW0gGUZT0ej7cbmpHFczZeKpV0zMNTnDLiulNAFUrRSLREoSWkGfEc5sRPGdhFqZTVZANP8afULEsOFnwcsISAM3hWnCwHH6xJ3B1qxmZp7TgVKwNpFC/8RFUpQReakJMQJ6fYbShyxAXvg8p5U9d+sqroASO6Li1EjEAAn3tVqWdAsqZ8Pq1W1F6PWglLfmdpHjrvvb1RihoI6NaC9CCkB8JaDeC43X0/kThzylHWVRxyvqvsjLwt8mlhXYe/SLugXQ9XfCwAc5Zvrftb/qyslTVkqtltAiQP63HYJR1pjhqBsKzUACrq/e4Rc9P3PiZ+Eny6TYCKHA7okb8ekYJfAPo4oKoeF+PHG1lp0DYLw7bEjG0xoIpQWfgiKAW/gpIRDhseExp8O6HpNXK+6J5hUW1bHIxMejT0FQKeiwC9DPDOk2yIlWR8Euq6s7pUKJ9auDS//7DaW9IePg35sjBzJChdCf49ZOmcUHVbGDO48m9WBHdCfLHS3IMs1kIx2BZrh+auMloNlMZ/5JrV0elPE3y4xoTqglekc8EdMzCjh9HLFIeV9lkLtlBU1z60ZNqNon/D+gysnnv+SApeCR5+zFaRsAm3XWKnwtf2rd61GB8ej77yCDQ1hfFZPvMC4aTg83NH6iL4UA+Em5pwX5PuXtldP+hzPsarYmtRmePqh5biw89yTQiCfJG64A7+nuRvwWd3Iywa0MNUov179+61tJfQI47oPrbF1kJVnYtqdmVz5Fk0VPcGnUrVuxUlogwd10Tm06Ps8d1nj56LN00YhndnAFZ1nb/ao1lLrFxt761PPuHHavqNtZtcYfTp8RDM3H2GYM67uivBHXWrIRYqZZ01Lxxu+j+p7Z1q09xFPIuFVut2IJb7MhFRX7Q9CeHTdib+1HnxSKDVV54i5V45JXrt68rAbyb12kxvb553nZh4uoob3NBM24s/cfu5bzvR28/q2lYfh/hqEvqjxEePPGlD8wWfb3ihjVnPDte1tT2ZeRxx9J0rnvBk4GXku4hbr1LdqcSzRCu3lkhFnM7criLVznnVx0+etN19sYPjbPyfhUeUt+Pwi7q6//xhultXd5gwrpxzsf4HG8wIO5tmq4YAAAAASUVORK5CYII=",
	icon_upg_pedestal = "iVBORw0KGgoAAAANSUhEUgAAADwAAAAsCAMAAAAO9CvbAAACWFBMVEUbJyDz3FffpSGdXRNjKhXhp1IbWRjt3CJqUhteWWIXER2olyDb1OOql6CeMwL16Bnv25GgaFuU5iDSahUJEB8JS1NVpBIUBxhREQ0rLEwf2RJkcKBj4iD30yX75V4HDVortghFOFhgSQtybWifl1Kurs3y8Va3riuz3Uf30Cz52UhQHBD0DADEopzEutD////MdGTInSNzVgtKHSd1g2CacSGCeqHsrA3/qlX//6osKUMAAP8Af78Af/9V//+cNDmPNRm0UwCqdAC7gwDabQDIbQEAAACQ9A381gQu2RIDqSsEtSr7xwRKCAeq+Av6twVt6xH7+I7S+ipsZo/4pggPtgt28hD4lgL4+G79+rDPSgFQ5Q3L+xH4+C/9/M1UVITVVQAMAQ8PpwU9AABPuQyNaRWGd5Wt9Cj75mz9/vURAQ9OSXDtaAP95gj2/U0KAA8ImAQ6AgVFBQkSyQ4wAQpNSoRJ2ArwdQL4igI2BAlSFQljXIqNhqnMxtn21C0DAQ8LODYPxyUpAQsxAAo6OGcv4RFVAAAtyg52FQWLGgLoWgEELEgEMU8HiAYtiRExlBYxkyJ/AAB5c5hotg+VJwStqMoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4fp4aAAAAlnRSTlPx8/v7+Pz9+Pz8Hv38/f4I+f38+af7/Vyi+fz8/WyfA/z8XQb+/BYK/ZBiYgX9/QH8KZof/yr9WQMDuQEEAgMsp3eotAeHAPv8/Pv8/O/8/Pz7/P38/Pv8+/v+/Pz7/fz+VPwE/P39/Pv8bvr8/Psv/PLR/JT8/Pz8zvL9/f39j/78drP9/AP8+Pv8/f38/fz8Av38/f3QW2kTAAAGq0lEQVR42p2W+V/ayhrGJwskAdkpILiv1dba9ux3O3c5JwQlJIEgiyxalH2HIiguVaxLj1qt/r93BqS157T3fu59foCQeb/zvO+QdyaA/brWzQDsq/5DAPjqyOT+oAZ7/C1Y/z9gFWBCxcjqymOwP/u/wlmgkSIRr2i3pxjwWeq6/wZPmhl9NCJlgtGUy26c+lrqv4N19yl/K0W8sUysGPF4h2oo9Z8+zvtl5x8XZ0bYn35kWSvQFD1YJiNFvR6Px2usHT9mzL3UdYu6kV8WdbovOA+HhuGn9UAf9WAxuFyI9Tg9qRN7aqpf+Ehs+I/OupmZkVgmNDJjfpSOOLGY5O2xHqfTmRqqObuF6+b1sBhsXterrwdfP2VVs/MjoYw0QjPBiFMKBe9ZZ1epIT8sPMvOzmOhTAgbfnH9CX7bT1sa3meCHmcwiHm93o+o07niHPKvYmAfxsyF5h6mDW1L1SpManJ03swUPcYgJL2RjySU6Fo1+hte5T7711ls5m+H9RJ73YUT7F/qpB6jj0osC1lnj32IQhZqyO/yKrOw7lLLoCCzKF/orKoaYsFCFCcP9xFb/J3tyoroOkYSIQ3WF7PkQihKEUdd50NSL0U5zl2gSFD0iI+9qdRnriurLtfJmP8VUoMCLUNMKnBcQb29zgKbIRiFPzi32w0wyolCXS5/n18RRXTjouz3+2s1lysCpoJUN5rbow8Bv1fgCgVB4NwCMBotlqvLS+VlLdVHxWOXq2YvK+91BaiuE4zm5Arg3QVOyGvJvMDRSr/yEdS7y2Njt9iVru2bZfurC4AGHimVNETl8NmW4HYHqhB25894mq7AGzRQKg8ODsAHVwrZdtna8vLym7GyEhygkQrOyWskT/MwGsEmLU8uBOFiV27z/JOJiYmXwNhIrdxX+2YZaax8AV7Cse/4rTxZMeiLMFq7VgFPKvxUqAiroNTbFRt6biaUCBb7tsvLS8snF2PgBRqr8zytl6hetBXUiXSxuwACt7dpm5n9bsZMOxspUezbLkE1IDyhe/Fi9gmpCEbhWqNooo5W281xggxvuGWSHZ7TAbWz4YG29jf36NKSqzymtLFzcyyPQxSGd6N5wAtw+fJnZ2sQb54Nh6Q5oBZF57HrE7q0dHL1ykIOS9IPpzJk5fBtHuJNCLuF87PqobV6Gg40b7FYbI+mVsWVz9ilk7HyxmYwk0kTMhcInx7t8xAP8KBC3FazcJdYtNpOteRTDPunkmqIQ5+xS7WNi4byX8H0D6dba6dHsAFVh7yWaAFVPTsKOyQBe/ob2z9GKJygKZdo7/1FcKH96MEUNy5WlS8pat5G2qywiRMIr6u6m0Gi29pP/m5SSDhO05ETcWjIjp5xV6Oxuio6vcZyedVC40J65Nefe+FdBFwnEqpJOJGNUONYBlM8J9UR18lGXx+gLBbLhl/8AAwKKoYRNrQTTo6yiUR/A7Ru45RCEYpRz5/TlqLxBHVgGQr1od8/RlFDHgswGHAptocTddWnbegb658YEuc4hSKdCeI4ATYs79+/v3oP++vyCl1ZqJBEfVDSz/G9mKTAOQLkzNlJBI+y5vbAHROluCiGp0OhNKZG7fEO6beulGp9JoPhmzgWhJNglOAmHHc35p7z4PRAmy7AnWVKocAwvRSSFFNqYpOgaRKJIAhZkvYwSdJjmEKhwHHB1Lmb/q3EjgLW6nAkfQTHEcyz3YEBvb43A1QwncYwLJ1OByX4BTm9fmBg9y6nDTRpR9xhRrDZ4fB1cLegTSaT7enpto8xGEwmE67oC8dxk4kwGJLTz6a/9zFxcqtJdOIOwP4ZPFUN+hzjASFAapJJX9KXY6D/7u4zjWFhQbOggUoyGs0dzEqTu9nJ5XLx8XB+bTD+zoqc2RLokLJsIhnfzU17Z7zdRqG7STjHvW40u9N3mnb7UQ76vs4Nas/PycH1/nGz3iICJlxNMMzOYPLGB3WT87WT36Mr386ObzAeZ5h4PD7YGR+nN3EifItOiP5Bp8puE1w0iinUhIGBme3sMKgIRELGl+u8Hu90xhmaVuNCYIvgsw+OWNgZpRbsNoqTBQHH1Wo1PQ7B1311SALew2VBDjTz51q43b99eD4nYJdUtcTW+dZWMyDLewW1moB/9ea9cLfc3Mqfm8LhNe02bMnEH98MSofVbVIbXjvPB2Q3LsiyHOiq2YR+4bBWe3vKH2VLX3on6WVSytZb1W3tmsm01lO4K+3pdvWoni2hlrh++6W3obeJp73lY9ePWi3+oyqtVn2dVd3HPAD+DaIwwN1YhobvAAAAAElFTkSuQmCC",
	btn_replay = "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",
	btn_qmark = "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",
	tile_lock = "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",
	diff_norm_lock = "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",
	diff_hard_lock = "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",
	btn_menu3 = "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",
	icon_spike = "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",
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
	local fname = "ThuThanh2D_Map_" .. tostring(mapId) .. "_v72.png"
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

-- Hieu ung am thanh nhe (SFX) co nut bat/tat
local SFX_IDS = {
	shoot     = "rbxassetid://12222216",
	explosion = "rbxassetid://12222084",
	frost     = "rbxassetid://12222030",
	zap       = "rbxassetid://12222200",
	laser     = "rbxassetid://12222140",
	flame     = "rbxassetid://12222030",
	upgrade   = "rbxassetid://12222253",
	kill      = "rbxassetid://12221967",
	place     = "rbxassetid://12222124",
	boss      = "rbxassetid://12222058",
	victory   = "rbxassetid://12222253",
	freeze      = "rbxassetid://12222030",
	sk_meteor   = "rbxassetid://12222084",
	sk_blizzard = "rbxassetid://12222030",
	sk_void     = "rbxassetid://12222058",
	sk_spike    = "rbxassetid://12222216",
	sk_mine     = "rbxassetid://12222084",
	sk_gold     = "rbxassetid://12222253",
}
local SFX_WAV_B64 = {
	shoot = "UklGRuQHAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YcAHAAAAABQBlQKYA08DVQHm/dL5WPa99Oz1HfqsADEIyw6ZEkESVw2TBL75Tu/e54DlN+mc8uL/Lg42GgMhqCDKGMgKgPm46EfcOdcP21fntPlODqognSw/L6AnCRfEAHXq39isz7fQrtss7kAERxnjKOIv6CyqIMcNM/hi5GHW/dA81SjiC/UBCskcnin5LQ8p8xtZCQb1CuPx1hTTIdgE5R/31ApFHAso6iszJ+YaeQla9jvlZtkU1QbZZ+T39IEHehiuJNgpECfxHHMNjvug6tHde9e72EPhbO+JAG0R/B6/JlonwiA9FCAEZPMQ5bfb/dhO3dPnmfbxBuwV4yDtJTIkExwPD33/IPCp40DcJdt44D3riPnVCH8WLSA/JBEiEBqqDQj/rPAG5Qne2NyY4W7rpvj/BhEUsR1MIiohihqTDx4CavS46O7gSt4u4RLpovT0AdsOQxmEH6YghxzdExYIHfsD77TlouCR4Hblge47+sUGKBKfGuAeSh4BGeMPYgRL+HrtluXO4aviAej18CH8zAc0EsgZax2aHIAX6g4rBOL4ve4853Xj7eOK6JLwz/q6BbsPXBeIG6obyRd9EN4GVPxl8n7quuXB5K7nC+7q9gAB3wojE6QYpBrjGKkTugs3Ann42O+F6Vrmv+ae6mXxIfqYA4AMoxMNGCoZ3RZ9EcwJ1wDY9wHwXeqn5zXo6+tE8mP6LwN/CzwShxbXFwYWWBFyCj0Czvk88oDsUukV6crrEPE1+EoARwgnDw4UYhbfFZoSBQ3ZBf/9dPYo8OHrI+od66vuVvRm+/kCIAr8D9kTQxUUFHYQ4QoFBLv84/VQ8KnsWuuF7AHwXvX0+/cCkwkCD6ISCRQUE+UP4AqgBOP9cfcK8krunewv7ervefRR+sMAFAeKDIkQoBKXEnUQfQwkBwgB2/pM9frwXO667R/vYfIe98z8yQJtCBoNThC1ESwRxQ7ICqgF9v9Q+lD1gfFH79vuRfBa88H3AP2GAr4HGgwoD5gQRxBCDsQKLQb6ALj78PYi87Dw1u+o8Azzv/Zd+2sAZQXKCScNKQ+fD4AO7gstCKIDw/4M+vf16PIt8e3wLPLG9Hb43fyKAQgG5gnGDGEOlA5cDdoKUQcaA6D+TvqR9sPzJfLc8e3yOvWI+IT8zQD7BKkIfws8DbkN7QzuCu4HOAQkABb8a/h69YbzvPIp88P0YPfB+pb+hAIxBkcJgQuuDLUMlwtyCXoG8gIw/4b7SPjA9SX0mPMk9Lr1M/hX+93+dALPBaMIsQrPC+UL9AoUCXAGRAPW/3P8Y/np9jn1d/Sw9N314/eU+rT9/wAvBP8GNQmjCisLxgp9CW4HxgS+AZn+lfv1+Oz2pfU49az19vb4+Ij7cP5xAVAE0QbBCPsJZgr9CcoI5gZ6BLgB2v4X/Kj5vfd89vv1Q/ZN9wL5P/vW/ZEAPgOlBZkH8wicCYcJuAhBBz8F2wJEAK79SftD+cL34/a19jn3Y/gd+kT8rv4rAY4DqgVWB3UI8wjICPkHlga7BIoCLwDW/aj7z/ls+Jf3X/fF98L4Qvoo/FD+kgDGAsQEaAaVBzYIQwi6B6gGIQVBAyoBA//x/Bn7nPmS+A74F/is+MD5QPsQ/RD/HAERA84ENAYrB6UHmgcLBwUGmQThAvoACP8p/X37Ivot+a34qvgj+Q/6Xfv3/MD+mgBoAgoEZQVlBvgGFwfABvoF1ARgA7cB9/85/pv8OPsm+nX5L/lY+e354voo/Kr9T//6AJQCAQQsBQIGdwaFBisGcAVhBA8DjwH6/2j+8fyt+6/6Bvq7+dL5SPoX+y/8gP32/ncA8AFIA2sESQXVBQcG3AVaBYcEcQMqAsQAVv/0/bP8pvvc+mD6Ofpo+ur6tvvA/Pj9TP+mAPYBJgMmBOgEYAWJBWEF7AQwBDgDFALUAIz/S/4l/Sv8afvq+rT6y/or+8/7rvy5/eP+GgBOAW0CaAMxBL8ECQUMBckERASFA5YChgFiADz/Iv4j/U78rftI+yX7RPuj+zz8CP36/Qb/HQAwATICFAPLA08ElwSiBG8EAQRfA5ECowGhAJn/mP6r/d/8PfzN+5X7mPvT+0X85/yv/ZT+iv+CAHQBUQIPA6QDCQQ6BDQE+QOMA/MCNQJcAXQAif+l/tP9Hv2P/Cv8+fv5+yz8jfwZ/cj9kv5r/0kAIwHuAZ8CLgOWA9ED3QO5A2gD7wJTApsB0gAAADD/a/66/Sb9tvxt/FD8X/yZ/Pz8gv0k/tv+nv9kACQB1gFxAu4CRwN6A4MDYwMdA7ICKQKHAdUAGwBi/7D+D/6F/Rn9z/yq/Kv80/we/Yr9Ef6t/lf/BgC0AFoB7wFtAs8CEAMvAyoDAgO4AlEC0AE9AZ0A+P9T/7j+K/60/Vf9GP35/Pv8H/1h/cD9N/7A/lb/8f+MACABpwEbAngCugLeAuMCyQKRAj8C1QFYAc4APQCr/xz/mf4k/sX9ff1Q/UD9Tf11/bn9E/6B/v3+g/8MAJUAFwGMAfEBQQJ5ApgCmwKEAlQCDAKvAUMBygBKAMn/Sv/T/mn+EP7L/Zz9hv2J/aX92P0g/nr+4/5W/8//RwC+ACwBjgHfAR4CRwJaAlYCOwIKAsUBcAEOAaIAMAC//1D/6P6L/j7+",
	explosion = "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",
	frost = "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",
	zap = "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",
	laser = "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",
	flame = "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",
	place = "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",
	kill = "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",
	upgrade = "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",
	boss = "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",
	victory = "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",
	freeze = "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",
	sk_meteor = "UklGRhgyAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YfQxAAAAAAUACQAPABMADgAOAAcA8P/k/9f/zP/b/97/2f/5/xAAPQBdAGYAcQB5AF0AIQDi/7b/kf9s/5D/qf+e/7X/IQCFAP8AVwEvAQcBnABpAMn/ov8I//3+m/7j/u3+hf+6//n/YwCWAL4AIwGUAEsAOwD7/3H/q/5I/p7+yv7z/m7/SABzALcAtQAxAQ8BHAGJADMA8v8o/4j+gP5A/gP/5/9sAHABkgIyA2cDhwOJAzkCyAF6ADn/Df59/Qj9sPw7/a399f7U/xwAbAE+Ad4AXAB5AIH/Cf+m/p3+N/4l/eb8Rf7M/j//DgF/ApMCmQLRAVACBALHAHv/nP2D/Pb89vsN/c39g/+YAHkCdQKfA2MEYASzAwwDwAHi/2r/sv0z/dv7V/xn/U3/0QB8AVkC1AM2BLYEzQOrA3wC3P9M/wL+Mvxa/Df9uP44/+v/cgK8BF0FxAT9A3wEBwQ8Ap8Bqv4L/cT7tvuh+w/9lP7+/9sA3gERAzcFBAaiBEQDKQK2AAz+5Pxd+1P5GPr++tf6n/11/6MCEQWVBg8I0wYSBkcEZAKx/8P9V/0G/NH6A/wi+7P8Pf2x/sgBMAIHBSIFhAS2AucCcQBs/hD+XPsq+dn3EvmZ+XH70fzR/XIBsgSrBIMGXgdIBosFfgIf/0P9S/xj+Wn5xfrn+8b7tP1AAMoC0wIsBSAHMgdOBfoBWgDC/tv7r/hQ+Y/5evrA+w3+Cf+PAU0FLAd6B9QG9wQPBP8AGv+W/or8JPwb+QP67vm2+/v8/f8EAu0FmwUMB94FWgbuBIYFOwGF/Rn6BPob+ZX2FPVY9tb3p/g8/BsAMwP6A7oHaQmKCFgFJgTcAfn9C/3H+Nf1nveS+GP7O/3I/k8BxAQGBawG2QeZCKYH+QZIBWcELf9x+iX5Ofpj99r2+/gm+n3/8AK/BkUGgQiMCi8KUQbyA4b/1Pug+q/4B/Vd8pP0nPhZ+XX71gA4A6YFGgYXCMkGuwXoBUACT/2Z+0j47PMc83/wSPH19HX3pvwvAFcCdQWDBkAKjwwfCaEJdgYXBFz+T/kL+Ob4PfmI+Gz5y/o6/x0EDAWLB/UKewy9C8kJLweFAhAAR/2q90z4nfj09Kb2t/Zx+hH7kPt2ADUFuQe7CG4HsgmKCBcJIQbQAkr8KPk8+cj5Z/vZ+1L7tf5lAyUELAmVCtEMeBDEDV4LTQmNBTID1P4j/nf7WPvP+kX6G/ig+Bf6k/qU/ff+/wL0BLIIBAmeB64D8QAvAe/7mvkL9m3ySvUX9pz2fvck/HP+pP+OBiULcA42EYgQ6Q8OD/kHxQGF/cf2y/TC9RX2NvlU+MH45Pua/5YDoASPBpAH8wizCJwJDgQ8A939+fvU+035FvYA9Pzya/UZ+f3+XAAGBsAL5w7bDy0TkA6KEPAL5Qp7CWEDjfwF/PD2AfJH8XX1VfcF/TkDWAN6Bz8MZhHxFPEVNhd8FDQTAQq3AuD/Sv76/Xb4c/qN+Yz4H/5RATQF3wfgCMoIjwcGBi8LZgl2C/4JTARI/FH7LvrJ94H3AfY89XD4Bvj+/ED9cgUiB5sMAhHEDVoPEg86CnMF3P3m+gP1p+9m8C/vM+tP7n30lfiC+9UBnQnNCE4JPwrvCLQKbgeBCLoCQv+H/zf+Vfuu9nnycPA677nwQfWg9bD8Gv4KAm8DAAVpB2QKfA3uB0AFFP9Z/5L+PPvt9Lnul+qj7qXvRPU9+vH+yADjA4MHNQgJCbsIogrGB90J2gd+BMX7v/vH+Cf0nPI+8H70zPSz94f3p/4h/yAEOwV1B50OwxIDEjwROgzqCa4BGvsu9KTtkeh+6s3sgu+s8Tr0TfYU/8YDugamCH0OhQ5+C6kMpw2kDZ0IZQHx/fH7C/mi9Rnyt/Rv85v4H/4QAq0FYAqiCVcO/RM2FRUUPRZVEP4K5ATg/wj4vvep87PxsvFC8bXu1fDH9kb4xQA/Bz0N/w4iFiMTfA/VET4PuwnjCA0HvQE1+Tj0vfG+79/r0+gZ7pvtkPNG+oL5FANgDLcRkBZkFWQYBxe1E7EUehHSEFgNCAmdAkQBO/7/9UH1x/gq+QL/tgSVBfIGqwwVDvoM/ROqD2ALpwYGAkH8DfsZ+IX40vCO66vn2ekK56zpPutM7lfvU/KY/cL/mQAJCi8KDBLCEXkRwxOfDYsKOQac/Tr9KPe586D0ufQe81z3n/i+94n6Tv/cAx8NBQxSDDMKOwu1EL0QSQlvCmYLggT+AFH3Ne9P6jbkZ+lY6S/wA/RE8lz7DwPkCr4S/BYXHMsYhBXVFBQP0RK3D0wMxAh0BLYDbf8J+ov2kO9H7EHy1fea/H8AVgLmB/MJtA0VDFoQpA3hE1gOnQyID4kMUAqdCfP/x/hZ8iLrreX35rntEe4+9gL2rfWG+zMC5wkeC5wNChLsFsURDxXADsUK6AjnADj9fvZn7Vzo+eTm4mPoTuZQ6DXx7O8w+L/9qgDgBvIPZhdxFTkVxBh7FDoXbBAJCBYHgwA1+Gby8uiH4Qjep9oR3Tfhj+rY7pf1LflG+QcAoQnXChkQHQ1JDEkRfxSIFMkTUQs+Bjv7R/x8+8j1VfUn9hn5q/EV8ifwo+748kX18viAARwLzQ/jFjkXdxw0G2UTchajEjAKHP8q/xX84/Bv83nvJPBE8XvxgPP88B36Df1f/YgHmw+2DVMVJRnyFmMYhhe7GFQbaxT0CEoJLwItAcn1E+6Q7YPrAOXC6trvue9j9WX3hP7mB3gHbg2OE7QacSG9JSMi0x34FIUUlhRyD2gIEQVHAGn9OPYh7QTo3uNE5GnkjesA8VP2Lf4iB7IIkgwtFmoXDxgFGpkUDA9/CfAJYwX6Bgb/0fr3+gLx6PD869nmVuir5rDpSO7o7+zz3fuu+r/+8//JBBwPARGMD2ITxxOlD3MPIxI8CgcEWgA4AvL4ufph7x7s2+wi57njDujo50/otfLq8fH8Hwa9CLwQ5hD6Dm4QJBNHFqgU9ReFETEPrQT+A3f99fkE7+3nIurk6W/sxOhG6b/wAPib/mL82/paAsAFmg5uDn4Myxb0GSQV8ht4GNAZ8hPfC1YM+AUXB3EFfP2t9crqveEh3sDiaupM71r0nPNQ+oH+vfxLBSsNNhMzGBcc9RqlId4f5yJIGpwc2h2sHc0V7glD/rH6KfSa7Y3tZeaX4hPosuLq4h/kV+/+9oECYP9U/jz/BgIYBwIKwQyZDwMNkAoxCpALrQNfACL+mvMX8PjouuHR3OLYod7L4jLgNt+W3IziseJz5B7pRvcJ/gUGZAz7FMcZxBv6Ge8ccR+2HdUgICI6GbgODg4oDQAMKAhs/HX9sf3r+5r6TvFA8UX18fKz+Uj8aPma+H/3yfx/BwYJTRG+FuEWeBWYEQAXJRGTEr4S+QdPBaoGygS2/Wr3W/Kh7XPknt5w4wzlY+nY6RDqme6q+Ab6CQCxBHkNng/XDb0XzhteFrEc9iKWH7obkxeYEboMIw+WDCIMFQY9BuYA1/s5+fX60PS3+Fv50vYN/uj60/rxA9QMcAciEjMYdx5aH7sekSTHJmQlaSnxHfMX5xGCCHgBSPg1+1D0/e088dXs++IL2/Tc7Nt+26bc3NuH3Y7dZN4K37XiU+ua8zgAVwLpC9MNpQ2rGOEXqhVnE8AUmhEOED4I2AP5+RH18u5P58Hm3OSY4FHjR96l1zPdXOBp6aPrSvC/8pH2/vb3ALj+SAHuCIgHMRCDD7oPSRSLGgMU4BbYE4cR4QzMCiYJFwZjCHMBpP18+LXsz+1o6Mbqvefz5z7i+OXg61ntwu+y8nD7Hv4zAPgCFQyWCaMPlxiBFmUSCw4IEi8YehyEEksMQw79De4CXfjB8Czv0++Y5/rrmuc87Dnt3/HX6cDqBOdM7CPtvPSw9FH/8AX6DFkPzg9LEg8T4xazEh0VKhe9FVkSygzCCNEKqAoNEKERKRGABOv9Sfif7fztR+7y7wbpWeL55P3gXd644lTfTuJ4427r9u2d7dL5Bvm7+rIAjQFHCbMOlQ0YD+kLHBNCHIYYWh5AHSEXWRi7D/oJWgtqC+sJkQhKBAn8RPJQ7gvsqObz6D3jgd++3VXmCuOr5nHwwO4S8Fbz0POl+TD7MwOyB8QToB2VJMcr8yZkJZkc8xeKEQsYZRoaDugFhP/H+gj/g/Tk83HzFPUr8pfwe+X950zl1OqO8fft6uv39ED1lPPf+e71Ofp8/GX7cfugBx8KiAaYEXYN1grSCagJDwhzBYYCKQufBwwNDBExC3MFmwWsAyYE9vuU9F7yDfWL8fXpqOR841bjzuBj4Mvact4e5drsTfHX7NH32v/E/mP+qAZ1DScLbQjGCsITnxrPFxkdCyVvJY8o2id1HswWwhf2EwgInwKb+irzZetO8pTtve/q5XTq/+CG5Nrog+f23vfnouyj8CPxb/E08ITxz/ly9mwAxQI5CkoN8whgFB8WOBWCE8AXiB6LGIse7xddFhQSOxIsF6kacRFWDvUOag6VDq4GpwW/+N7uiu134zrnBd4O2NbVqNq72EnfvOJ/50LpQ+6H9uj6vgJLBtoLRwmtD5wMbgtPB1wL4RViEagSFxlLFvwV2xG7DvQSCAzNCS4JPQYhCg8RMwxdDxIIwANc/O78NPwC8evu/uWs6SPlP+rd6P/lrOhl5z/f/+IZ5hvi2uPR31vjHejq7mnrqfNI8678gPxdBlYX7h8rKjA5zkhWVPxY4VpcZoln2WY/ZtdqonCaahZmr2eeXQRbRU7WS1RBezKkLfUgbxUuDFABE/ts6wXkOd4r0unLx7/Eu160oKhdo1qjTZuTnXKdbJnZm76b1aIHpVWuj7nHwWTGAtSB4SLnwvO1/wQGjRG9FuUayiZwLnozhjneO4g84D67PXBBS0CuPSs/RkL7RTNH/kaNRMZDsD3GOwEx/CexIbYhaR/NFroR1gmxCfIF8gOKA9oAC/yH983t/edq4JvY29lF16zWh9DT0U/RrNPcz9zMJ88A0HHQNsyJzBHKn86dz2LNcdAz2WDfFuZX7SPsafLL76j3wvc5+F/5Nf7dA/oKRg3sFdoUmh3WJQwnBimPK9gv0DWONjI1Ejh1ODg4ZjfeObo6cjjIOsA2nzLaNNktBSphJSwegByuGiASRAaR/af6EPEc6+LgD9Vcz7bITsICwnq/UrtWt96xsbDUrr6rXq3pq0CqgK0ZsWW0gbnVw5/NRtMy1yrhiOTM7Zb22gBvBKgOnBJ9F8QbqCPzJ+0vfTTmPzNJI01iUeBWrVPpUZ1SsFMhV/lYg1iVUuBHdUVePdIxpyiCHrEWYg4eC9j+8vN16xPpVuRy3sPaHNVP0ZLKn8a8xUPC1MJEvdW94cDTvjW7yLowvvy8Ab70wl/DxMQzzD3QgNWi2Tjlg+lA70b5lfzcAWELKw9qEOwVnR/PI7wiCSRRJFMrMS3sKtUsTCw/KuguQDB8MjouVjELMZssXy5yLBYneCU4IescjRiPEeEKhQt0C4QJYgT4Anr///rE+Rv1qvJc6xjmi+Uq4tPesN9I3vzayNew2CDY29SB1U7RetAZz4XMTMdjxB7Fi8Ysxq7EMMZAzanNVc4q1/HfQ+cl7iz1v/Uo/Gj/ugWGCjUNdRW/G/cgEScjMPgviDEWMxgz6jVqNfw1KjZ/PatD0kcNSDlGuD9KQcc79DkUNH0wzSpxIo4YHRAEDrAKZQe8/Gv2h/FW64ngVt2N2erSpcsDyIrB6bsJudi52baStRK27bodvmu6TcDBwRTB4MUdysPOA9dC3dTe6eEM6xzyZPphA00EEghNDZ0RFBpXICsikCj8L4Q0lTOANSg3bz0VO1A5Mjz4PV5BUz6HPmU9fjwmOIMxAzPqLagoDSKUIdca/BoOFy8SPgtGCu0FBQZBBT4EwwEb+zL1r/Gv8BTvmept5DHhAdzV1TjTaNR90cbRRNByy4rHDMYLyZ/I7skCziDOUcujzXPNy823z9PPidaL1greOONN57npSfE69q76TAL4Bd4OzxBsESQZ6By0IgQluiZuLeIzmjnQOy867z7IQvRDIUPyRjVDKkYKQ0lFQEGGQQ4+mTmEN9QwDy5yJc4imh8tGsUT6gt+Ap376PJT6y3nGOa83WbYrdY01GnQ9c4mzBbJP8osyyLGUsR0xKTAXcQXyVzIt8qlyxbL3s5n1gPZLtu93wjlbuli73by2fWO+Ob57wKyB90H8g5PE6cayRqwH2Eipyg5KsooES5JLwwtWi7WLpMtDSzqLv8uLDDSLUgwuy+lLoctWylBKpAn6yEcIx0fghpBFKkQdgvBB4UCeAIUA30CJwGu+tT0bu1Y7rzuwe285dXhRN231wrS3NAezR7Pvs3azqPMy8qzzcbKfssqzLrJHsltzVnMwc7Fzk3OPtBS0OvQqtQB15/fsOiv6mvyCfVg/hcF6At5Ds8RBhVnGq8bCyQdJKwori7xLooxIzL+NHI5vTtTOQc9hDxuOXg2DjhcOhY4PDT/MxEuECvFJx0i2R1EG3IVrBJXDBoE+gDD/zX7N/jo9HbuoOd64hbcSNzX1kHWzNXbz+XNHtAWy0zImMdRxXzGqcUlx17HpspvztbOJNKR1QDZa91y2wfdDtzi4pXjZ+o47s3wGfDn9Mf5y/66ApEIPw7IE+8SJRkuGegYXRiYG+kd+h/IHqAeviCuIbwgmiVZJmIqSigBKoMnBiqHK1orjCjwKIcqvCsTKIIkPR8/HbQbnRhfF9oTQg/uDBUIFQHz/NX6FPiJ91Hxo+oP6fLk+uGN4dza4dqs1onT182xyo7IP8iuxX3FwMVcyA/HdcfjylnK6s1T0QfW2dYn2JPZKN/24hvpnuxX7RLyAfYB+OH7fwGyA08EXgQBBnoHPQ+xFCkbzB5xJEEm8SfHKeUtUCwPK+QosSg+LWMs5C9BLdYvzi4RLgYr/SjIJ9wj7yNPIT0efRpXGp4apxh0ExYOJApoC6YLZwjLA8sB5QHb/u37fPts+w72I/Kf7Q3u3eex5OngaOCT3QXZf9dj1zXVxdCT0UDP4ssCy7HJdslXzEbKVsv0y6TNDc1s0eTVctVI2l3b7t/o5XrrbOyr7UrxDvat+ST67f7wAYkEeQqwEJMSwhdAF24XSRtfGyMbVR3jHikfCSEoI3sl1ijgKTEoFSZdJ2cohyv9J2MmAyXdIdUgfiHYHWMboxskHAUY+xLREYQRvwwgDSIMxQb+ALX/tfzR9nr1hPJt8Qbt1+eE6DDnpecN5IDk69+B3zHdFN5X2gzWEteF1BfTptOP0KrQBM/l0qjRAdab173bH9vE30rfLuTR5Ojm9uk7697uuu/f8jPzzPWe+qT+awLQBQ8JdQsCEd4S7RSJFRcWJBokHtsgmCX1KPcp9SsbLmYx3zT8Njc0yzaiNc80/jZ+NNwxiS7WLi4uui49KnYmbSIbIdQcRR1eHSYa7RbkFIITng/FDfELpgpnCG0D2v5O+vD5zPjW9ZHzgvEi6/foqeUn5Xficd0H2QHbVde31SvXodgs2VPZO9ob2Cfbg9gg2QfXjdXw1cHWu9U82GHcOt2f4LvjL+Px4z7pTO5R8jX1wfag/Lj/1QC8BEgHtQrBDlMTJBKTErwVKBV7FUUZSxyrHeAdFiDaIOshlSI7JW8kjiMDJCInwylcJ0EqDywyKXsp5ijcJ7Um5iRvJUMiBx9VGmgX0BaHEjgT8A3rDX8IbQMPA7D+LP8b+iH5H/c79lvzCvOb7uztvunX6RnqoujO6Pfm0eYG4q7fodtZ2x3YW9fY13nXxdQi1/LVUtg/13nad90q4Qzhwd/841fm8OZ46+7sYPFY9Sn2LfV09Lb1wPn2+bj8VwGgBjkLcwsjD2MPbRKpE5cSWBOpFukauB7bIs4hqSVsKJoq7SlaKCQn0Cc0KWMqoSijJ+AlfCVBJHIjWyW/JFwj+yATH2Afmx4aHAQcdxsOF7IW5hHoD1ALpQoUCPMG2QTGARkA4v9m/3/9KftM9jPyyu0b7Svod+P644/gjdyE3dDcbttV2q7Zatfn1hLYr9bT1yfXQdlm2YjZf9i126jcu9zn3K7d1Nzd34nifOao5f3nwOt17STy1vQx9Lf2Zfi8+HD6Xf9TBP0DggbvCaELNw0OEm0W7Ra9Ff8WXReTF6gbPxxGHwMexh0iHwMiAiUNKMAlpSgeJsQmMif+Jk0lMSW+IeweYBwTHnUckBynG7IZWBkeGkAZ3hgkFCoRigyQCSwHAwM6A3gAewD4/xr89/c89en0TfGE7UvqeOeY5bvlSOM94Rnf0d5526Da1tsx3Qjav9nV2d3aJ9253prg6OKw443j0+AE4RLfaeJ74p7hEOLH5bjkw+UL6ibqbOuy7NrwOvLl9Cv56fuB/akAWAA7AIECIwOkBz0MQg/ZENsTnBOGFycWthbRFRMVOReRF5Ebhh03IKweuyDHH+geZR3TG+YeUh9AHsQfpB1MGwMaIBr/G0YadxfMGCUWIhURE28UoBLZEhITFRImDisNnwhVBD4EEgLG/r3+A/uo+iz5KfdD8y/ysu4S7Ybt8+pn62Xp7ekU6NXlFeYX5K7iZODP3a7cb97/36zg3t3l3ZPfWt5q35jeCuBs3nDhieTd40zl5eNy5Rnpoekx6zXtdO5y76zxkPMK86/2Bfa79dL5gfpO/nQBIAQQBvYJtg2BD4gRbxBaEo8TrRIAFaAWnRWQGGsX5xYBGs8bZBzrHuEhkiC+H2chsCKvIZcjJiP1IQ4h8iF5IsgfyB2tHGQcqh2CGssXqhfMF9AUoRTpE64RDxLhDaQKPghMBIoB3AFX//T/of+w/fH60vie9xH4e/XI8//zxvPH8cfxufAa7wXurezX65DoDuiV5GvhPuGv4TXjVeBw4YbgG+Bn4gjkr+LZ41flXOUp52TlIuSF547msunQ6TDrbu6f72HxM/Gx8fryaPWR9hv5pfsv/gH+tv6OAlgCMwYlCqML5AoOCw4NPhCpElIURxVpFUEXTxZ6GC0ZuxuTGtgcQRzrHCoelR5hH4kfGSEMIhgj6CCQIF8exR37HvgeFhxxHHAdExwuGxEb5xhvGSMWNxa5EmUROBEUEbQPawwDDKoJtQXtAST/efu5+l33oPdk+Gv4WvVv9J/z3vP68tLx+O2t6mPoNeVJ5jLl1+OE5PbiDuQa5NjkeOT15DXluuV543jhaOIH4bDgqeD94RbiIuKU4cLkPeVI5kzp6Oid6+LtO+407gXuOfEW8o717ffW+N75XPuy+/3+2AEEAuIFmgd5CoALdg67DvYOvw/4EHISexH0FC4VAxcvF8sZkRlVG8cZOhpoGbUb1By9Gz4cPhuYG9obxhlfGwQcDBwGHEoboxqZGXsXQRedFvQVqxZuFuQVfhNWEv8P6g5sDyMMegzJCjwJiAe2BoAExQAlARoB1/1k/O35gPa98+zwpe8+7oTvz+567Ujqx+gR6ZXpd+dU6HHpWedv5rbnXuVE5P/iiOTN4gjijuEu4JjgzeCG4FTgqt+m4SHiQ+Wa5ofmkeb+527qf+nb6VLrBewN7crv2PKd8kjypPSM9ub2VfeJ+oH7/f0IAOkBZQOvBtAIdQp8CrIKdA1QDpcOKQ4UDoUOQw6cDmQPAxH+Eb8SghI2E5AVkRTRE7IT/RMcFDEWShVQFbgXqhhtGYkaARnxF2cWaRRYEqESQxHvElYR0xCUDpINoAwiCjgLRAsmCrgHHAbUAwMCX/9F/ycASP42/lX+4PsE/B76Ovfx9ZjzHPEq8UnwVPDB7z7vZuy565frxumY6LnnZuga5yPn5OSQ5KjiKOTn4+jiQ+I+4+bhyeGe4d7gL+Fi46nkcuR95aLmO+gQ6+3sl+588GDw0PGr8OjxefOz81Xz1PIc9F/2hfaC9k34CvlZ+V76Ovxz/9z/jQIaBuAH2Qn9C3ALjQ7eDn0QVhK/E3ETYBKwFIcVRReeFtQXQhj/GYgZsRmSGhYZYBplG1scaht4HGcd0xpCGbIayRtIHAAaKxitGI0YNxniFkwWBRRFEY8Q6Q+/DVgMQAvICggKZQlrCGQFsgRoBKUCs//V/ZH7JPtd+Gn44faX9rP0CPQ48gPwjPCF8JPvlu5t7BbtF+3U7LDtw+1K62/qHOje5/joz+g26WDqceoC667o3Onm6p/rl+uT6/7qx+ya6/Tqw+qH6/nqQ+vQ6k/rYOxx7H/uHu7O8AzylPGb8kP0AfWE91P6xfsx/uL/y/8uAuMBRwTfBVgF0QUoB+IIAwpaDE4NxAw0DgMPng7BD/oPMRBSENARqxO3EugUERfIFw4XPhdmGF8Y1BcoGOUZDhlXFzQYyRndFyEYnBZfFyYWHhSJFCgUwBT1FMsTLRShFKQSxBAxD5kMxwo8CdUGlwWNBQEGMQQmAyUB5f4u/xH99f1V/e785/qH+xL5kvmx+FT3UfcM9ZnyvPKt8L3xge8t8P3vDu+V77XuQe/n7JHt/euz7CzrV+vv6oXpT+jU6A3pQ+qR65nq2en16HDqueu26rTqoOrt6c3r8uwC7Yzs4Ou27FLuRvD777PxTPNv88v0+PaY+C763Plg+vD5W/uW/df9RQCjABkBxwOABDME+wbIBrEIDAtuDSMOzw4IDwEOsg+7DpsO6g2KDhoQrhF7EuMRZhGqECYQEhE1EpkSvxTSEzMUdBS1E+ES4BKdEX4SRxGQENcP9BBHEpsTjBGgEl8Qww6tDqAPcg8NEEAQERDdDxsPYgzWC1QLTglcBy0GJAbQA2kCBwL1/3z+IvzM++n5d/iQ9jH33/aN9w/13vLk8jPzjfM88jbyLfHR7yjuQu2G69Xr2+up7Ajsn+yw6lDpT+og6UPpzupc6iPpM+rI6SnqZeos6rbr0uzQ7XbsKux17Ojt3e9U7yHxYfJ78rDzqvUj9zH2YPZI9kn2Xfg++M732fix+vP7i/3Z/3IAkALSAUUBRwJQAwsD/AMpBuQHgAcMBxoIWApiDCEOIw1ADWgNww1oDr0PthCaEBgSiBFgEXgQIhAMETIQiQ9REY4QZBHhEJARPBOtE3MTNhPsE68ThhS0EmgTfBKzErIS4BE5ENMO7w5jDZ4LEwxlDCYMVQufCY0I5ga8BSoGCQTNAr4AeAFNAOQATQCQACf/O/3O++b7dfrT+sn5Ufiq93f3sva99rf0XPPG86XxCfE78X7veO4y76Ptw+7x7Ajt6ety6zbsx+wb7XvteO3c7ffu7O+J8P/w4/Gw8Lrwv++Z7pLtL+437+TwhfDb8cPx6/Bw8ePwKfH98gv0e/OC9Mr0ePZp+L35APpi++T75P2V/uD96v/BADkBdAI8AhkE5wTABi0GdwaABxQJaAoyCwENCg4MDb8NeQ7EDdgMvQ4CDqwPwA9sEM0Q2A/LD6EPfw+TEDMRMRKYEsUTdhOpE9QTUxKHEf4SvhO8FDATaBPZElYRPRCKD0cQiRDJDsAP2g2dDAMMzQthDAgNKw2rC2kLxgoACSYHDwcNB+sFBAV8A9wBigFfAPb+w/4W/WP9UfwN+zz5Ffln+af4Zfim9/T1l/Qg9fHzQfPz8aPwhPBK8BTxzvDz7y3vyu7l7uDuJu/G793u0+2m7DTs2eyw68jsSu0m7LTt0O0a7cPtpe1X7Sjuce2T7hruK+/P78fvKO/Y8HryQvNF9Pf1vPVH9rP2lvYR+Lj3HvfY+ML4G/q1+Q/7GPzo/TD+9/65/1YA3gDTAZID6wSDBDYG6QZdCNMIvgj2CXkLpAqPCmgKdgpwCngKsgqkC9kMsg10DXENUw3WDdIOSA/dD1kR4REXEV8RnhLZEbsQzxEPEioTUBMkExISwhJQE7YTWRKxETQRNRHzEJQQFQ9EDd4MEA31DIILYwrGCvIJKAiPBsIGuwVZBv4EyAQmA/QCsQFXAjUBTP/S/xv/kP6j/UX8YPuY+/j7yfrK+kL53vd99rH2p/Ue9JfyXfF48OzvpvBg8JjwGfEC8F7w8+427wjw7vCV7yTwmO9e7lbuJ+697YDtpOwy7Nftru7e7jnvsu+H7wDv1O5A7uftNu+x8Kbx6PEt88L0d/UG9a31vPVO9en0I/ac9QT26/V29n73Sfh2+Xr6h/tz/LL8ofw4/uL+fQA7AVACAwRJBQoFMQZ5B5AI6AclB9sICApLClkLYwwNDPEMDA1LDL8N8wx6DkYP4g/VD/gQMRBnD2MQoRF+ESQS6hKRE7kTixLIEogSOhLpENcP1w6LDscOjw+WDn4PbA5NDhYPdA+cD98Pyw6dDecN1AwsC0oLLQu+ChcJygdpBykG3wSDBXsEcQPJAwwEgwIIAQgAkP5C/13/Ev/Z/cL9QP4q/m/9pPs7+oj6V/oX+Vn4Qfcy9nL1nPXz9eP09vOv8p7zwvIF82DypfEU8kLy//Hh8TzyBPHS8IHxzPAA8O/vRe9x7xPvO++G7tLvZu8C8HzwRvH/8fjxDPJp86P08/MX89jyLfQo9H701vQ99oH22PXw9UP3O/jC+WH5bvlx+sL6Bft5/Pj9lf78/nT/sP82/0oAEgF1AmwCYQNJBEgE8wNKBPIFdAa6Bq4HpghuCDwJPwmTCDwJyQiFCBoI+QhyCj4KwAprC7wL6gwLDcYN0A7iDTwN/gw5DCMMrQtHC8EM/wzUDKAMWg3eDccO8g77DWYObg2dDIcMdwyYDLAMWAs/Ch0LCAtPC5ULWArnCjULlArSCXIImQh3B88HHgj9BwMIZgfCBkIFiAPGA00DGwMRAnYA5P8f/739tvxn+3b69voV+6v54vkG+d73TPgw+MP4xfiz+L/3efcS9sH1afUD9B70F/OP883zEPST9Bv0y/KU86vzAfNe8hLz//Jv8/7yr/IZ82Lzu/LU8a7xLvGc8ZXx8vFB82/0tfM29BX1t/TW9Nb1DveQ9/z3pPjU+KL48/dM+XX6nPrc+lr7Qft//IX8w/yo/P78ev6h/hP/fgBFAKv/jADvAboB/AGTAfABowKbAvsDAAQuBIQEKAQIBIgFAwZgBhAGOAZEB/QG4wdECJEJxgphCm8KugtYDNELngyMDBYMAw1zDQAOdA19DcIN/Q2XDXINoA2DDTsOTQ0wDV0N7w3NDVkONw5DDQAMiwzJCx4LkguCC/4K+Qk1Cc4J2wgcCbcH0QcjB/cGsQaVBoUF7wRJBeEELgQxAzgC5QHXAcYAmP+f/0D/hv+p/2L+b/3k/DL8dvxx+3n7KfoV+YT53PkT+ez3uva99uX2MPfB9zn3j/fb9+H31veS9qL2XPaQ9az0C/U19eb0tPQx9QH0z/PC8rfyUfNs88XykfMg9Ezz5fL9873zuvTj89jzxfSu9Dr0nfO18wr0BfUk9p/1Kva/9ez1Q/YV9+/3zvhj+L/4F/qf+e76J/wI/XX8iPyt/I39I/09/Xr+8v6z/hn/nP8oAH8BQgEnAUkC/QItAzMDWwMQBNQEKQYzBgEG5QVYBvkFTQfmBp8HHAjKCNoI6AmmCicK9QpCCogKMQqWCS0JGwk2CfEJtgpWCyIMCw27DYYN1gxfDLwMdwz3CwIMgwy3CzIMhwsYC0YLpgrqCpMLoAsAC70KJgtNCnQKRgoaCd8INQk1CVoJYQiRCGcIwAeNB50GhAVBBGADZgPPA4wCzQGjAYkAUf9o/sn+7v7Z/Rn9Gvyx+xj7NPoc+ov5UPpx+tP5mfkP+Tb4Qfen97X2B/ec9hr3Fvcr96r3l/ek9wL47PcG91z2Y/Wh9bf1fPXc9Rz1hPXk9ZH1zPQc9WH0gvSD9ID04/RQ9fz0vvT9837z0fOo9Kv14/WQ9df10PaR9qD2TvcO+LD3EPjd+G34Z/gl+M34WPn9+Kj4Jfmb+bn6o/ti+2X8jv3M/Rf+nP4Y/3T/KgBdADwAsgBHADEBnAGCARAC9wHiAlQDwgNxBGIEGwQYBMoE1ATIBWIFdwaRB8UH1QhTCdkIMwm8Cf8JlAp3ChsK3AmGCicL8go2CuIKXQshDBAMEgxVDH0LPAutCu0JHAoBCmoK/wkzCgAKOQrMCQ8JIQn9CDUIfAgoCV8IzAc7B8YHXQhMCE8HjgdEBzoHLgbjBcUFGgY/BdwE2ATUA+YDDAT8AzYE6AN/A44DTgNRAhkCCwLjAYcBNwHz/+r+Qf+R/2P/AP/F/kD+Bv0h/Pj7Gvwd+4X6qfkM+k/5x/mT+bb5u/jO92D34/et9zL34PYF92z2vPUZ9o72+/a/9h72i/Xm9E70JPT+85D0YPQy9bj1Mfaj9fL1c/Vg9TL25PZj9572F/ap9gL3hfe59z737/fI+Bz4Ovgs+en5fvkq+lr6Xfok+or6UfpE+/v7wvsT/BT9Av3N/dX9a/1i/rP+rf9bABcBKQHxAKsAHgGeAZYCBwJWAoQCVwIxA68DZQMMBKYDVAROBYYFMAXaBJoE2gTnBGEFgwblBrAGqQcnCA4JBwmMCS4JlgnICcYJ3QnBCQoKsQlqCgIKkArDCooKOwvrCt0KtAoPCzEL1gqSClkKjAkRCrQJIQpnCrkJ3ggaCW8IqAj3B18IOQj4B5YHXwe5BxYHqAZCBucF/ATSBPoDjAQUBAoEWwSuBKQEygM+AxkDkwLiAQsBIACTAMn/Dv+B/gz+0v0s/Wr8wftm+/n6nPuD+/P6Pfql+jT7TfsP+zT6YPpn+qz6evog+k/6Ufmh+BT5xfit+GL4cfjQ+Bz5Y/jG94L37PZ89wH3XPbp9aL2Lfao9j72vfXy9af2pfae9hv35PZs94r3evcl+Jr37/f191v3QvfB92n4tPgw+Kj4MPmY+V/53vlF+iD6z/mg+kL7/Ppt+6n77vsL/MX8Uf25/Un+8/5U/ur+B/93/+L/cv/P/0kAgwCgABcBtwBJAQcCZALjAdsBsgJ4AjgDVwNfA8QDWANNA3UDMAMfA5IDcwRzBFEE4gS+BA0FOAUrBhsGKAYuBuoGmQfwB6wHfgh3CCUJiQlwCY8JFgkNCYcIdgjuB3wICwhICIUI6Ac5COsIfwnBCeUJNwp+CtAJ2gkGChoKcQlXCY4IoAiACAMI6gcnB+MG6gY7BnMFrQS7BBAEdATHBBoEVAPAAlEDtQItA5oC8gHcAUkBjwASAWsBsQG7ADMAMgAIAGMAbABt/6/+EP50/WD9w/xl/AH8Xfsq+0/70Psz/Ib7wfvh+mb6SPqA+kf6qPrE+kr6mfq2+jT6vPlL+Z35WPnP+EL4h/eA9/D3Hvi294H3TvfK9j33MvcX98v2S/Zg9lD2BfZf9sT2hfYb9tH2G/eM94X3v/d++CH5i/nm+Ir5JPk0+TH5mfnE+U355vib+WP69vqb+0D8FPw+/Lz8zPzu/Fn9Cv2l/GL8vfyw/PD8bv01/vf9xf6d/vf+8P59/4n/JQDVAGYBiAEBAjwCQwLbAa8CDgP8ArACjgLSAlwDWgMqA+gCigPCA3cEgAQyBB0EZwQxBCQEAwUvBekEuwSZBf0FaAYSBq4GTQYTBqUGagY1BkkGMAbwBW4GUQazBtwGhAZCBy4HNweDBwYHKgeTB6YHXwdlB7sH2gdxB04H7ga9BpUGSAaqBgEHgQbaBqAGUgacBQgFcAUnBcUE0QRQBFIEnAShBOAD3QOtA1sDSAOrAv8B8AE3AowBBQEvAXoAvQBwABUA8//h//r/JQCc/x7/VP5X/mP+TP51/o79A/1r/KT8lfx0/BD80/t0+y/7M/tt+8/6q/rw+VX6cvrK+cn5kvmf+YX5evkU+Rb5zfh9+O/3Lvh0+Cr46vcq+LH4tPjE+CD5S/nJ+K/4XPiE+Gb49viB+eH59fnX+Tb6WfrO+XH5xPl7+RX6wvl2+af5xfnw+SH64/nr+af5cvql+rz6cPoi+5H7c/tC+xv8+Pu7+4D8Rv31/Tb+5/4w/7P/ev90/yEA+v/y/1gAhQAfAYwBEQLtAQUCjwKHAn0CZgKOAjUCOgLaAo0DqwP1Aw8EiQS8BM8EoQS1BEEF2gSQBK8EJwWPBYIF3AXiBbEFWAUzBTcF3gW9BSwGsAY6B8UGBgcuB5cHFAcGB+EGagbSBh0HmwaTBtwGXwZGBg4GPgbyBYMFHgVyBZsFJAUkBSoFrAX7BXUF6ASmBGsEhwRSBKwE0QRKBLoDlwPLA4YDzANIA8oCLgN7A5UDsQNMA2MD0gJ6AtUBTwE5AZgAJgAPAGoAagAiADMATgAPADYAVwDF/+j/mP+9//3+tP6e/mP++P2t/d39Y/2k/ar9Af3j/FL8S/zl+5b7o/vM+3r7h/sV+2v6dvp6+uv5XPpy+i76XfoI+o75gvk0+Rr5kfkd+Xv59fhF+ZP5g/mz+S35FPln+Xj5jfmQ+eb5T/oi+rD5R/nZ+ab5QPlo+cT5Cvqv+QT6Ofrt+S766vkW+tn5RPo9+gv6NPqU+sz6EvuD+6P7N/wX/KD83Pxg/dH9xv2Y/U39I/2b/cH9b/6W/n/+BP+1/3j/iP8uAO7/AAAPAGwAzQAJARcB2AByAXsBFwIrAjQC0QKiAvgC3QKLA3wDsQN6AzcDegNHAwQEggRXBGcETQTzBL0E3AQgBTUFlAWrBS4GOgbzBfsFZgZZBh4GKgbVBYkFcQU3BQ0FrQUrBqoGpQaTBhIG/gUABk4G1gVIBlkGmQZBBiUGOQYBBtEFCgZ9BXEFCQUrBZ4EpQTWBIwEHwRxBAkEOwQeBMwDSgP3AqcCLwLVAcYBCALoAfwBjwFkAa0BMAEVASgB8AAVAesA1wB9AIMAAACm/zL/IP+M/pP+pP5e/sz9Kv4r/gz+Av57/cr9T/0y/WL9MP2Q/D38+Psb/LD77vsC/A78oftC+1z7Ovv2+tT6M/vA+nv6mPrR+nz6yfqK+m36l/rx+rj60fr5+oL6EPr2+Zv5//lh+jz6KvpE+kr6bfrE+hb7G/tp+5j76ft6+yH7Tvtl+0P7HvtV+5r7xvuG+6L7aPuW+3/7jfup+wj8Tfy3/PH8qPzo/FD9Ef3w/Kr8Ff0Q/SL9Xf2//fP98/3K/Uv+gv7B/vr+2/4f/23/tf/y/4QAqQDWACsBPAHuAKsA0wAEAQABigFjAdABUgIsAvIB2AEcAr4CLAMsAw==",
	sk_blizzard = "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",
	sk_void = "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",
	sk_spike = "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",
	sk_mine = "UklGRt4gAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YbogAAAAANAt0zwVI/TxYsrRxojpKht2Ooky0ghY2eLDudYeBfEvizrwHWXtdckiytvu7R4mOl8umgOR1mbFgNv0CZgx7DfPGDLp/8i1zQ/0RSJnOQwqnP4+1EvHVeB6Dsoy/zS7E2Dl/MiA0Rv5MSVAOJsl3fle0onJLeWtEogzzDG/DvHhZsl41fb9rye4NhchZPXu0BfMAOqIFtgzXy7iCejeNsqT2ZoCwSnXNIgcNvHuz+zOwu4HGr4zwCouBUXcZsvI3QAHZyukMvgXWe1Yz//RbfMoHT4z+CapAAna8MwO4iMLoywoMHET0Okqz0jV9/fpH2AyEiNa/DPYzM5Z5v0OeC1sLfsOnuZez7zYWfxJIikxFx9H+MLW8tCj6ooS6C13Kp4KxuPwz1TcjABIJJ8vDxt19LTVW9Pj7sgV+S1TJ2IGSOHa0AfgjAToJcstAxfo8AfV/tUR87IYry0IJE0CJd8W0svjUQgpJ7Ir+hKl7bbU1Ngl90gbDS2dIGb+Xd2d05nn2AsNKF0p/g6u6sDU1dsY+4kdGywdHbH679tp1WnrHQ+XKNImFQsF6B7V+N7l/nQf3CqNGTT32tpz1zLvGxLKKBskRges5czVNuKFAgkhWSn3FfPzG9q12e/y0RSqKD0hlwOk48XWiOX0BUoilidhEvHwsdkm3Jf2PRc8KEAeDgDt4QTY5egtCTgjmyXTDjPul9nA3iX6XhmEJywbsfyG4ILZRuwtDNQjbiNTC7jrytl84ZT9MhuGJgkYg/lu3zrbpe/wDiMkFSHnB4XpRtpT5NwAuhxIJdwUifak3ibd+/J0ESYkmB6WBJjnB9s+5/sD9x3QI60RxvMm3j/fQva2E+Ij/RtkAfPlB9w26uwG6h4jIoIOPfHw3X/hdPm2FVojSxlX/pbkQ9007awJkx9HIGEL8O4A3t/jjPxzF5MihxZz+4DjtN408DcM9x9DHlAI4OxT3lrmhf/sGJIhuRO6+K/iVOAt84oOFiAbHFQFEOvk3uroWQIiGlog5hAy9iLiIOIc9qUQ9R/WGXICf+mw34jrCAUVG/EeFQ7b89fhEeT6+IQSlh96F7D/Luix4C7uiwfIG10dSgu58cvhIebD+ykU/h4MFQ/9HOfk4dbw4Qk7HKEbiwjO7/vhSuhy/pEVLx6TEpP6SeZE433zBgxxHMUZ3QUa7mTiieoDAb4WLx0TEEH4suXM5Bv2+g1sHMwXRAOe7APj1uxzA68XARySDRv2VuV35q34ug8vHL0VxABb69PjLO++BWYYqxoVCyP0M+VA6C77RhG9G5sTY/5P6tHkiPHiB+QYMBmgCFryR+Uh6pr9nRIaG24RIPx86fjl4/PcCSsZlRc5BsLwj+UX7O3/vhNJGjgPAfrf6EXnOfarCz0Z4BXiA1vvB+Yd7iMCqxRPGf8MCPh36LLohvhMDRwZFBShASbureYt8DoEZBUuGMgKN/ZC6D3qxvrADssYNxJ5/yTtfedD8jAG6RXsFpcIj/Q/6N/r9PwEEE0YTRBr/VPsdOha9AEIPRaLFW8GEvNr6JXtDv8ZEaUXWQ58+7Prjelv9qwJYRYRFFYEwfHE6FrvDgH/EdcWYgyt+ULrxep9+DALVxaCEjUHwwaEHs0iyjR7O2VAqU4tVExe8l8bWepf61mxXeNdnlmtTCY8izmfNvIuiiPSFhoVdwyg+ijlU9z11z3PI8r3vZO4X7s8tpSw2qVxndmbH6l8rqS5xr7Kts+3ucNzzDTelO3Y6XnqZv1r/9QJuBD9FFMZ2RiiGRAn+jZoRJZVGFoQW91fF2mJXP5U3lm1Xy1XnUYMRC8y8iE0GroJPQXi/K7/MAFP/ETvGe6P2mDGCshMyKK8/LYyuxOsR7K1rYSqpbEMuEPEys1axJDN7te41L/mzeW17LD3hPsICegZGipmLRMt9Cz7Lno9U0pXS/lO4FdBWL9UvE0wSVJFF0gbS35D2UWKRGg4FypwIuwTLAdACzoLLQOk8C/ygO6c3rbWTNb4yYLEd7ritq2whKooqJyljrDBrTatA69hrkC3IMcS0krTKNxk2xLsv+sE7YDyc/5UAagF7hsgH70uyTE8MS4+QkBkTUxVRVYPXWNT5lMpUdZWsU1NU/lDXzWZJ14dFCJCItke6hzDGpURZP2+8vniC97w1QfI0L8+xJW/17xKwYO2d649qlKyh63Wqymvoa62rn68rce81QvTsts458T0nfgf+6j2xwBjDlAYxxqUH+4vaTmMRIQ81EJNStdGXEoBQiBFS0YNTzdEoktbRBc/+Td2LSks+icGHnIdEBzRGXIL9gDx+srxjuv07G3jiNP81YrNQM2dz63Ks78Swya+scMFwG3BRLg+tsu6KMZQworKfdXf02beneQb4RzixeWM58juUe/J8nz/hwyjDqMWBBrAHtorLDGIOPBAsUxPSeFPnUjES21UIlWCWj5Wa1S3U4lLJj8tQfQ6piuqHU4ZpBAhCRkFjwcKBqX/p/yo8hbxrubz3gHP2MhXxuvCzcFvwQbARbXEvHy1Mbj+vhXEZMtTwyHGzM6FymPKlMlI1VHVmOP65cjkdehO8Rr6qQvqEUsXpRnpGXwqvS+xNVhCO0bQTQhOB0y/TSlLj0nARa5IG0vaRZk9tTy8QE44ADHZIu0edRPdDHgNqgU6/5f6Zvp698bxz+0Z7CPldeYm2MLYvdcW1zDY+M/Dy9jBqLgvtB2uebNUt+y/j75/usS6YbzNxUnFCMhtzEbVdNzQ3zrtm/BC/Ez/mgHeEOcdrCrSLCc3Rz7JPok7KDVxMLYxgTVCQcRE4kUuRcQ9dkWMQLZEV0n+R8BHhkLiNdQ1qC5yJ+8hoBWrDOINMQSsBNoDQPZr7/3ocesj4kTdCdyg1MLRAcsXxWHJOMLGxFrCgsWayMvH5b5qwR7J8cU+xf/H8sOTw6nCk84wzyvPFtt02yjc7uJN76Dv9vG48z4FHgq0EC0X5h5gIkwmGCPlLlQ6OjzPOe0zNjF9LxA2ATzJPdQ+UT89QGJDVDw+Nt8v8S3RJYMlcR8fHXYP0hJpE1cLiAv3Bkf48eyD7EDqe+Sh2R/YJdnf04bJHca5wAG5tcAvw5y7lbi0wWjDssHyyezM3cz1y2jVt9BA1EvS99t24pvtlfWW+x73B/RG+ccBEANYA8oNjw3wFTgYHhqRIWsglCr7KzIvti9IN8EzTjKoOLEzIzWFPbY+tzeVMCI3hTABK60v0yiMLV0kqCXCJu4h+SOcIK4Uuwqa/rT9+PUJ76vqzeZ66N3p8eZy5dPly+Xp4sTiWt3F2JLYuNLUyPfK0s+20d3LWMiIx3fDVsynx5TJJ86004HTIdQH3rvoT++Y6hXtrfHz+eb5cQFlDCoVexNiFMUcwxt3GTEfDCJSJ+IsMzLINxozLzcQMoEwnjU3MVo3yD1jNXI4jTFVNF4tyy4yKKopmyQFKi4tGy7hLtoqMSbGG1gbfRqoEAwE//uo8qP0D/Z58n7zOuzH6TvnldsP3/LY1tc/zwbLtdBqy03L9NCfzMvEI8ASwUjFls0bzOrUJNVR3Yjj9uMd6kjjMOWj4o3q3e6q8Br40fc9/VsFxAeZDBMT1BG6E4gTfxTrFFIdviF0JzQu7DTCOsY0ozPVM9U2izWWOvc1XDqMOV082j+9P3c4DDmBMcItRii9KXYhfSNOJR0eZh/ZFGUUIRC2BRID0/qx96j2n+6566btku9W79bveu6t7jXvUuRM2vfZcdmS2pTXt9pC3qrgJOKm3dnduuCB2KvStNCP1OHUhNjW1RTejNox2wLjJOfB7zXyuflq9y77JQNNASP9GALsA+4KBgjZEIkWKRVIHXQd2hmdHq0iOiElJOYm7ipRJi8qTTJEMsUyTjhsPP8/ZDunOEQ8hTv1OEUvPzBhLzkmmCLjHosd3Rh1F8YVFg3MBYoFdgDVADX+m/bV+V78UPhb9njzNuxO5TzjGNug22bUZtHhzXLJWMYGx0LHuMrTxtfDFsF1vhnHQcRzw9rBZsRnyKjJz8ZKz/zUT9IV2p3ZONcr3J7eLd675XDu4PRf9DXzHPGk8Xj76QPaBRAIigenBScG6QwlEtwbaBjoF8sfYCPnH8wkkyOhJ/ElTyriLCMvxTFULcUpJTAhMRIuZyrSLmksnCoJJvcmwCIjJhQleSTHG8AazBuTHLsaCBDBEpMQzQw2CrgGgwG9AqAAswF6AUD6svUe8pLuJeXa5v7e2t404mLiPd0m3dnZJttU15jTCtbR2FHUutYu1dzVI9tD1YHa7tXh05nSH9I11vrdLNyw433gyOJZ6svpdegX7JbxT/ml98T/LAR2AaEEwQRiC/YMFxXaEpQalBm1F6AV1BdUIHwmeyYWKHwmMiL2IysitCAwKG0j5iFkJ6wq+CwwK1gmPirwJvggXR4eGUMdvhtDIBgbURYlGu8S1g4/EYELKQhbA8D9iPpW9+z6A/uR+IPzg/Os9Z7vge2167jqIOWo5NrgpeJv5ZTe+OFq2xjfUtkZ3RjZj9dk1F/SQs+Ny7rQmdH91THTrdJ60bzYcdYI1WPTjNdp2qraRd0I5PLrAui46sfp5uiG8dPylvqCAI0ExAr3CZ4N+A/MEmYXBxcIGykZrBY9Hasd/SDzI/wgLyXJJzwojidDKbArKjB+LOwpDClLJ14qWy7yMCUq4CnxJ4wo2yXIJSMmaCE4IgUe0Rt7HRUcbhuLG3UblhbvDioOmglwB/wGdgKLAsL+Lvn5/F/5//ho9oP3mvY/8J7q0+nT66Ltv+mN6+3sruzA62zsd+095+fnp+SZ4Enb5d144OjiTuIK3mTih90A4NPjh+LK3fDhmOCx3izckOEl597s7fCP8XbzWO8b80X0gPqb+wT8C/3J/lr/cwVZBnoHTwZLB74KaAmACQcKjBGvEC8XWBdHFboZdh2NICMlqSIIIUsdyCDhIdUjMiQdJQgjyCORJJ8iZiSaJYcoVyKPJpklrCT2IuYkViVeIsAiFRxdFRcXKxMoFCwWEhXyFKIUohQIFSoVUg7HDl0O4waNAPn/3P/d+TT4x/bN9tXx+PI18fDt0+t167Powufr4lrhqeM24FDf2Nol25jYmtf+2yXYzto53HXbNdrW2U/btt1G4KXh6uMG5G7jh+hO5JnmzeU66ZHoVeqh6Vnt0vJ28QH0jfTA9nf0PfZ59fn4NAB2/qAA/QB8BboL1QlwCJoOug+XDZEOTBD5Fe0U4BbMGyUZoBh7HNwe/h3gHFAhUx9VIi8hYSDXIkkm8COXIrwiGCPtHpMa3RbqGKkVuRoUG5QaSxnQGDEYgRZTF5MZ3RWRE2kRwxLGDMsM3g0VDOUIhgS0BO4GjgadBNYFNgWzBNj9If+J/a36yvu7+p32E/Mu8B3tTOpe7Dzu0+nG6jrlzecD6RfnEukY697sLevR6jHpZOVN4+3goN5m4pHfZeTr44jnzOcQ6cTorOje6FfqS+527SnsvOqj7Z7wkPGd9Cj0k/NI9Wz5yPlB/fb9IP3W/KIClgW4BOAEEgTwCWwJXQoNCRkN5xIzF3oU6RUCFSwZsRpcGtMbDh9+HLoeMR7UH60eNx28GsMY+hu6GnsebhyGHJMZIh1IHrsZxxnDFdoUrxiXFUUTghR4El0S8RGcERUOLg8REcQPQg3FCZEFlwhXBXYFOAjkCH4DIQMtASwCXwAPAA/+RvzP+If00PBm8rTuvetn6mfpp+Vn48Ll++Ki37bddOKZ5HHkguKO4TzgWOJH5F7hoeGo5aXoyenS6Z3os+ci5e/m9ed05KjlwOhK6EDrH+ov64Pt6u277Pfs1e578VL1IPWv9X3zm/Ke9/n1sfWb9C708/jd+X/54P3XAjwGWAk3C2gNwwxhDhMLPw6bEY4TJBKxEnYQQQ+aD1AO+A0TD1EQoRKnFw8aJxrKG+kcPBnGGgAZPhgcFqgXxRZfGtUXLRZ3Ez0RLxWaF0oWTBlLGY8ZURZfE2kU3RFnER8OigrRCUkJ8Qr6Cq4JVwo3CqcJGgpkCB8KRAhBB9IHwQgaB5wC3/9w+kr7I/yN+3L4pfWV9Fvz/fKg9Hz0G+/j6hrtrO5w8KfskerI7G3siOg85evm4elF5rjnwOVO4iThAeLj4azgd9+54XPlv+Rr5kvo5Of26pLoPej35W3mH+nt6kTvZfD28TLwOPFN8Zbzm/LG9nj5wvr8+Uv60veH++b7q/5O/zQBGwWOBYME0wTKBjkH3wjvDAoPUxLpFAUTSRB3DksNYQ7eEscTRRcEGH8UmhQSExwX4RWIFKgSJRT1FawV6hSwFiEXbxfUGFYW9hamGC0YfReMF1wWEhQ7FDwVLBSAFHQRyhTgEyQRQxNhENMRlhKCDgYOeQo1DM0NWgnfCLgGvQRuBRMCVP/5AZgAUf6l/JL+5v4a+x383/pR+Bv61/s5/Tr9T/i49534jvkR+Gn0fPTY8SLurfA58IbueO2G7vfv6u8X8PDwbPAs8A3wye1Y79Tr9uvt6znrZem16A/m8Odh5sbmw+Tt52zrhe2U8DfxjO6s7MTuze9N79PwjvOe9HvyE/TJ9Zn3hvZL9OT2BPeN9y353fe89qD6avtK/ncCFAVNBfAH+gTvBmEJfAlQDLQM8w6LDDgPUA9sD3wN6wwVEK0OMxL4D9ETiBQtFHEWhBNxFmUXfherFrgY5RimF+cX5hUcF/AXmhgWGmMZRBq0F3QVGxX2FRgUABTiEgUUrBGGDmIN+gsOD+4MHwzwCnUL1woQCWkIFAjBCEQG0AQUBQwC8ABq/1AAdgHVAJwC5gB0AAT9Kvsm+9n38PU797/2l/cz9vP0ePKu8LHxxu+Z7/Xvre297JLu3O4h8WvxovIO8VLyz+6C7Ofssuz16wrqkekt56Lm7+e16IrrB+n86MnqjuvN6TLpZOuD6uHpFOlE6N7pA+q77A/s0uxT7IftwPB987T0tPQG9En0XvSg9e70g/NQ9V340vsx/Cf94v6V/xUBqQIlAeUDeAPFAdsEBQNxBWMILgoYCwENQA42DnsOpQ8OEf8Sog8YEZkO+BC1Ea8PKBATDhgPZBAzEnATOhOWEZkQaQ+0EZgScBPtERIR8xE6E2AVcBOIFMQU0hSNFcgSvBTHFtEX6BTmE84TexMiEx8T0RL0EWoTUBIqEsgQ+xHkDr8OARDxEDYOHg/BD5sNRguCCKUJMwo9CJgH4ARUBFUB9QIFACEANQDf/a78X/qh+dn2e/Qf9cvzIPNo8WDxb/Av8efw8/CD8VbxI/IQ8fXxRfJs8anxLe9v8MftcexN7lruZO3Y7FProuxQ7tbuyuy47IfuJu7/7qXsuexS7G7qWO2r64DuC/CB8qbw0vLH8+T0GvbN96/0F/Rj9MDz3PG59Kzz5fUq9ff3J/c29wj2j/nP+w/6tPxs/X7+wP1y/Cr9Wv1X/S0AZQEnAP8ADwDQAeEBuQNcBIsDdwS1BCkEmQW/BSgI8gfSBiMK7gn/CAkMHAyEC80L1QqOCskNnwwhDYINCA6qDSYPqRFFET4SlhE1EMwQ7Q/REA0ToRCqDiQQXhAHD3INoA41ENoP6w76DFcMlg3bDWYMYwqmDF8NogotDAsMgAsUCXgHPQYtB5MFHwcbBfYD9AO0A2cDJgTwAloDZAAG/p7/H//Q/y8Bu/+t/fz+fP2n+674qvbW9f/zGvP09Nrz2vJw8erwSvNZ8k/xgO/B7nrvJPDS7iDwte6t7SDs6u2A7/ztXuw27Knra+t57K3t2e1F74Xtuu0Q7Mzr5urY6k7t9e/q8YfzvPSS81P0jvIf9Izz6POt9NrypfRB9r326fd896v4Yfh7+u/4N/c/+AT3JfZt+OX5iftD+hr8Uv1f/M77VvuP/UT+Z/1G/xsClQIWBUMFqgNHAwsELgW5BiMItQliCnQLRAznDO4KogzGCp8KEQq0CHoIXgo3CugKwQxhDbkOBg0tD5EOlRC/DkkOhA5lDecPvhF9Ek0RPBJTEFAPUA9LETUPhg2IDp0MsAuHDGMLkAs+CtUIuwmGCpsJJglKCtAK/AmGCb8KqQgMB/gGOgaEBysJOgkvCroJvAp/B9wEzQUJBwgI2gZDBS4FHAWPAu4B9P9M/4/9v/1W/LL6p/xy/Ez8sf0p/kv9xP36+vf4y/jg90/5wvnK96L1G/RY9OPyFfLL8nbxd/En8v3xhPAC8lLzXvRu9IT1H/N48vjxFfMv8dDyb/Rl9Or0hvWN9Vbz4/Ma8n3wTPKj8fzyGvIf9Ln1OPU/8yTyJfPG8uH0AfTS9cf2gPdu9vv2mPic9pL2Vvjg9sz4B/iG+dz5W/iV+lH6yfqA/Lj+Jv14/Lj9ov3V/k3+/f1i/k//7wH8A2IEhwWLBTYHwwYqCJcJPwpECXYJhAcxBuUFxwQCBv4GQwZTB10H2AYFBnoFdAXAB3QKigs3CxoMvwu/DUIN/QyhDGUOgw4AD0cPUw+ZD2APUw9oDwEOng+uEHURNRLkEAARRxFsDx4NRg6AD0QOVQ1UDGINMg7JC3YMgQ1ZDioO4A2nDNMLMQphCB0IngZ4BW8FPQVsBhEHsQQWBEMEuAOXAUMACP8P/sP/sABZAWICCQG0AA7/GP0u+yj7hfwr/dr71vxw/JP7e/uj+eH54fha+bv3k/eJ9nH10PWu9EP18/TB9MP1VfR79eX2D/VB9fj1d/U79oz1MfYY9Tr1bPbP9ev0K/MD8+3xhvP684rye/Lm8fXyo/F38f/wAvKZ8r7xsvKG8nf0Y/OY8vryAfPw9ND2jPZD9/D3KvfI9vD3rPYo+Jv5rPoD+y38gf1W/b/8c/1y/pj95v5N/83/g/5m/tH/TwGtATgAWf8f/z8BygD//1ACogJxAX4AyAL/AdIBBgIzBFYDjQKCBEsE1AWvBocGQwi+CXQJ4wj8B1wIlwfoCJ8IPAi6CPAI4glhC5MKrwrjC2QNJAwVC4MLmgwVC+cJcArSCfcI3QmmCb8KcgnXCmMKqAnfCNwI+wcrCQ4KHQt/CgAKzAixB+sHxgZBB5YINAjbB9sHHwhbB5gGhAb6BfoGYwdRCFIG3QUjBUgGrgaTBNAChQIJAd0A///1/qcAQwGI/6gAoQCi/1H/d/4G/xUA1wDnACgB/v7k/l//Zf4N/z3/fv2a+2n6DvoN+5z5Hfl5+GX5UPkv+MD3EvjR90/42feQ9332TfZU9x/3XfbE9Gb14fMn9Uj2HPbb9bz0zPWU9Hv1zvS/9Iz1QPS59DP1b/SH9Z/0pfUA9jv2+/S19Dv1ffaR9xz37ffB+Ab5q/lM+Uj5//cJ9+j24fgQ+gf5dPmO+hj6t/nl+Bf64/o5/Dn7QfrI++T8eP0J/S38PPzi/Fz+wf+y/gH/xf4Y/w4BmwI0AnsDoALqAg4DFwNuAyEDrgSqA/oCPQLiAoAC7QIBAz4EXAWWBZYF/wSrBD4FqwReBOwERQVNBWAHwQY3CIEIgAn5CAQKPAsRC6sLlgrNCqkJ6AoRCogJ/wlECmILmAq6CcYINQhWCa4J4Ai+CZII3AhACRcJJQkOCYYI/AcmCV0JaAjVCBEImwfIBrkG6waXBqoG1wZRBkoF4gN0BCYDOAK6AckCsgN9BMkDqAR7A34CMQN/AnYBwQEkAlcBCwFNAasBogHQAMIA7QBHAFQAtf/o/eH9Wf5t/VX8TvvR+iD73vld+YT68Ppe+gb7svod+Yb4uPk++Zn5MPlG+bH3Vvhm+Dr3zvYT9hH3pfdG9pf1pvRT9V32lfYp95b2r/UF9qz1LvYy9ub1Avf296z4+vgV+AH4efiz+L33/vez9iX4rvjR+HP4nfhu+FP44vhQ+R34o/l3+NP5FvmV+hD7Nvxk/Ov79PuD+wT77/qp+jf8+Pun+/763/vD/JD99P6z/3EAgQDkADMAI/8+/5n/BgBy/2AAnv/eAGkA/AD5APkApgIKApoCDAKXATkBzgJvBA4F/gWcBscFLwXlBSIFrAU8BgIHeweiB/gHAgjuBkwH+QatBmQG3gWFBVMHEwgNCYYJNwrjCEkIBAgLB8MHPggwCIsHNgc8CEMHZgbJBwUHHwhTCLcIdwcyCCsJrwkqCbsH0gZZBvAGqwbvBsMFtwTsA6YDsQQ1BbUE2QMnBHUElwQcBeEFawYVBScFOQQKBO4CqALeAgIDPAPhArkCmwKhAboBJAI4AioB+gCA//3+8/9LAJr/HP7D/VD+Gf4h/Q387vw8/WL8hPv3+kD73/pQ+tT6j/t5+pz5G/ov+uz5kPqU+bf4O/mx+S36QvrU+rz6Svvk+ob6+fik+If4FPgc99335fYz9jL2x/Y49kL2mvbd95X45vdi9/j30Pec95P3BPgi+Nn3evgj+N/3pPgZ+ND4n/hQ+S/5Ufma+R/57Pn4+C36MPpt+Sz6avlz+b/5afpA+mj7yvur/Pj71Pu5/ML9V/0q/tb+m/8BAEkAmP+m/ob+A/6r/Rj/df8g//r+bQC2/xABXwABAYgBOwLtAvQCDAN1A8gCpwP+A3QE/wMKBMUEUQXkBIcEaQQnBTwGvwUMBbgEXAUxBecE8wSlBcUGqgZ/Bk0GBQecB7QGOgZkBosHKwcHB3AH4wdoCF0ITwgjCFsI6wgMCcEHmAclCAsIOAdDBwIH0gZFBxIHAwhaBy4IvgcECD4H0AaXBgMGpQayBlwHjwaJBrwGBwdkBtkFiQWqBL8DpgPHAvYBJgKVAasBEQFMAqoCdwL/AQEB7QBJAU0B7QGoAW8AbwDJ/7j/PP8k/3n+a/5g/wP/u/5t/zX+Av8b/0X/8/7Z/TL+9vzX/Mb8jvxC/MH8Zvwc/AP8K/vr+iX71/py+uX5FPo2+uj6yPpR+pf6L/tN+3L7rPpv+gr6Y/pv+Uv5BvnM+U36q/pr+Z75fvnr+AL5ufnF+Jj5xvgc+dv54/kq+aH5d/qu+TP5cvhM+eP4kfjp+Or5dPnR+Gn4rfmq+aH5kPrG+SD6+fkD+i/7Kvx7+zP8ffwJ/Cn8tvvB+zP8CPww/IH8Rf2g/SP9B/6O/dT9f/22/v7+S//y/tr+EP+1/kj+nP89/9H+9f/oAHAAQgEAAd0BUgJaAsQBuwHyAekBIAJAA5ECKwNiAwEDYwJXAmQCawIfAp8CoAMYA9QDcwM9A/QCkQMyBA0FbQUVBt8G6wbyBoIHbAfOBmQG7QYrB5MGMwbBBg==",
	sk_gold = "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",
}
local sfxAssetCache = {}
local function getSfxAsset(kind)
	if sfxAssetCache[kind] ~= nil then return sfxAssetCache[kind] end
	local getAsset = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset) or nil
	local b64 = SFX_WAV_B64[kind]
	if getAsset and type(writefile) == "function" and b64 then
		local fname = "ThuThanh2D_Sfx_" .. tostring(kind) .. "_v99.wav"
		local ok, url = pcall(function()
			local exists = (type(isfile) == "function") and isfile(fname)
			if not exists then writefile(fname, b64DecodeLua(b64)) end
			return getAsset(fname)
		end)
		if ok and type(url) == "string" and #url > 0 then
			sfxAssetCache[kind] = url
			return url
		end
	end
	sfxAssetCache[kind] = SFX_IDS[kind] or false
	return sfxAssetCache[kind]
end
local SFX_COOLDOWN = { flame = 0.50, laser = 0.42, explosion = 0.22, shoot = 0.13, kill = 0.16, zap = 0.18, sk_meteor = 0.15, sk_blizzard = 0.15, sk_void = 0.15, sk_spike = 0.12, sk_mine = 0.12, sk_gold = 0.12 }
local SFX_GAIN = { flame = 0.45, laser = 0.35, shoot = 0.45, kill = 0.40, explosion = 0.55, boss = 0.72, victory = 0.70, upgrade = 0.62, place = 0.55, sk_meteor = 0.78, sk_blizzard = 0.72, sk_void = 0.76, sk_spike = 0.58, sk_mine = 0.76, sk_gold = 0.72 }
local sfxPool, sfxLast = {}, {}
local function playSfx(kind, pitch)
	if not saveState.SfxOn then return end
	local id = getSfxAsset(kind)
	if not id then return end
	local now = os.clock()
	local cd = SFX_COOLDOWN[kind] or 0.10
	if sfxLast[kind] and (now - sfxLast[kind]) < cd then return end
	sfxLast[kind] = now
	pcall(function()
		local s = sfxPool[kind]
		if not (s and s.Parent) then
			s = Instance.new("Sound")
			s.SoundId = id
			s.Parent = screenGui
			sfxPool[kind] = s
		end
		s.Volume = (SFX_GAIN[kind] or 0.48) * (saveState.SfxVol or 0.7)
		s.PlaybackSpeed = pitch or 1
		s.TimePosition = 0
		s:Play()
	end)
end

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
addCorner(mainFrame, 16)
addStroke(mainFrame, Color3.fromRGB(118, 86, 214), 2.4)
addGradient(mainFrame, Color3.fromRGB(24, 28, 54), Color3.fromRGB(11, 13, 26), 110)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function applyScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local sx = vp.X / BASE_W
	local sy = vp.Y / BASE_H
	uiScale.Scale = math.clamp(math.min(sx, sy), 0.45, 2.2)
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
	hudGroup.Size = UDim2.fromOffset(350, 40)
	hudGroup.Position = UDim2.fromOffset(146, 4)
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

	-- O Vang (dung anh 3D + so vang nhay dong)
	local coinImgUrl = getMapImageAsset("pill_coin")
	if coinImgUrl then
		local cp = Instance.new("ImageLabel")
		cp.Size = UDim2.fromOffset(96, 34)
		cp.Position = UDim2.fromOffset(90, 3)
		cp.BackgroundTransparency = 1
		cp.Image = coinImgUrl
		cp.ScaleType = Enum.ScaleType.Fit
		cp.ZIndex = 12
		cp.Parent = hudGroup
		local cl = Instance.new("TextLabel")
		cl.Size = UDim2.new(1, -36, 1, 0)
		cl.Position = UDim2.fromOffset(32, 0)
		cl.BackgroundTransparency = 1
		cl.Text = "240"
		cl.TextColor3 = THEME.TextGold
		cl.Font = THEME.FontHead
		cl.TextSize = 12
		cl.ZIndex = 14
		cl.Parent = cp
		addTextOutline(cl, 1.5, THEME.Outline)
		UI.goldLbl = cl
	else
		UI.goldLbl = makeStatPill(90, 96, Color3.fromRGB(186, 146, 42), THEME.TextGold, "240", "coin")
	end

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
	row.Size = UDim2.new(1, -16, 0, 228)
	row.Position = UDim2.fromOffset(8, 66)
	row.BackgroundTransparency = 1
	row.ZIndex = 4
	row.Parent = lobbyPage

	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.Padding = UDim.new(0, 6)
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.Parent = row

	for idx, mp in ipairs(MAPS) do
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(136, 224)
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
		prev.Size = UDim2.fromOffset(122, 118)
		prev.Position = UDim2.fromOffset(7, 10)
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
		nLbl.Size = UDim2.new(1, -12, 0, 26)
		nLbl.Position = UDim2.fromOffset(6, 138)
		nLbl.BackgroundTransparency = 1
		nLbl.Text = mp.Name
		nLbl.TextColor3 = THEME.TextMain
		nLbl.Font = THEME.FontHead
		nLbl.TextSize = 13
		nLbl.ZIndex = 6
		nLbl.Parent = card

		local recLbl = Instance.new("TextLabel")
		recLbl.Size = UDim2.new(1, -12, 0, 18)
		recLbl.Position = UDim2.fromOffset(6, 166)
		recLbl.BackgroundTransparency = 1
		recLbl.Text = mp.Endless and "Vô Tận" or "Ải 1/7"
		recLbl.TextColor3 = THEME.TextMuted
		recLbl.Font = THEME.FontBody
		recLbl.TextSize = 11
		recLbl.ZIndex = 6
		recLbl.Parent = card

		mapCards[idx] = { Card = card, Stroke = st, RecLbl = recLbl, Map = mp }
		card.MouseButton1Click:Connect(function()
			saveState.SelectedMap = idx
			saveData()
			for j, mc in ipairs(mapCards) do
				mc.Stroke.Color = (j == idx) and THEME.TextGold or Color3.fromRGB(76, 86, 134)
				mc.Stroke.Thickness = (j == idx) and 3.0 or 2.2
			end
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

	local upgLobbyBtn = makeLobbyImgBtn("btn_upgrade", "NÂNG CẤP", UDim2.fromOffset(112, 44), UDim2.new(0.5, -351, 1, -62), Color3.fromRGB(244, 186, 32), Color3.fromRGB(204, 122, 16), "star5", nil)
	UI.upgLobbyBtn = upgLobbyBtn

	local shopBtn = makeLobbyImgBtn("btn_shop", "CỬA HÀNG", UDim2.fromOffset(112, 44), UDim2.new(0.5, -233, 1, -62), Color3.fromRGB(236, 134, 34), Color3.fromRGB(186, 74, 18), "chest", nil)
	UI.shopBtn = shopBtn

	local bagBtn, bagLbl = makeLobbyImgBtn("btn_bag", "KHO ĐỒ", UDim2.fromOffset(112, 44), UDim2.new(0.5, -115, 1, -62), Color3.fromRGB(168, 68, 224), Color3.fromRGB(108, 32, 178), "chest", nil)
	UI.bagBtn = bagBtn
	UI.bagLbl = bagLbl

	local qBtn, qLbl, qIsImg = makeLobbyImgBtn("btn_quest", "NHIỆM VỤ", UDim2.fromOffset(112, 44), UDim2.new(0.5, 3, 1, -62), Color3.fromRGB(244, 206, 42), Color3.fromRGB(222, 132, 18), "star5", Color3.fromRGB(214, 52, 58))
	UI.questBtn = qBtn
	UI.questLbl = qLbl
	UI.qIsImg   = qIsImg

	local setBtn = makeLobbyImgBtn("btn_settings", "CÀI ĐẶT", UDim2.fromOffset(112, 44), UDim2.new(0.5, 121, 1, -62), Color3.fromRGB(48, 148, 232), Color3.fromRGB(24, 86, 182), "gear", nil)
	UI.settingsBtn = setBtn

	local lobbyExitBtn = makeLobbyImgBtn("btn_exit_lobby", "THOÁT", UDim2.fromOffset(112, 44), UDim2.new(0.5, 239, 1, -62), Color3.fromRGB(224, 58, 66), Color3.fromRGB(158, 24, 34), "close", nil)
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
	for j, mc in ipairs(mapCards) do
		local id = mc.Map.Id
		local uSt = math.clamp(saveState.StageUnlocked[id] or 1, 1, 7)
		mc.RecLbl.Text = mc.Map.Endless and "Chế độ Vô Tận" or ("Mở khóa: Ải " .. tostring(uSt) .. "/7")
		local ms = saveState.MapStars[id] or 0
		if mc.Stars then for si = 1, 3 do mc.Stars[si].BackgroundColor3 = (si <= ms) and THEME.TextGold or Color3.fromRGB(64, 70, 96) end end
		mc.Stroke.Color = (j == saveState.SelectedMap) and THEME.TextGold or Color3.fromRGB(76, 86, 134)
		mc.Stroke.Thickness = (j == saveState.SelectedMap) and 3.0 or 2.2
	end
end
refreshLobbyStats()

-- ============================================================
-- XAY DUNG MAN CHOI (BAN CO 14x9 + BANG CHON 5 THAP + NANG CAP)
-- ============================================================
local popupBuildBtns = {}
function SEC.buildGameUI()
	-- Ban co 560x360 can giua dep mat (khong con cot thap ben ngoai)
	local board = Instance.new("Frame")
	board.Size = UDim2.fromOffset(COLS * CELL, ROWS * CELL)
	board.Position = UDim2.fromOffset(82, 4)
	board.BackgroundColor3 = Color3.fromRGB(24, 32, 48)
	board.BorderSizePixel = 0
	board.ClipsDescendants = true
	board.ZIndex = 4
	board.Parent = gamePage
	addCorner(board, 10)
	addStroke(board, Color3.fromRGB(92, 74, 168), 2.2)
	UI.board = board

	-- Bang Ky Nang ben trai ban co (tan dung khoang trong 76x360)
	local leftHud = Instance.new("Frame")
	leftHud.Size = UDim2.fromOffset(76, 360)
	leftHud.Position = UDim2.fromOffset(0, 4)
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

	-- 6 O Ky Nang & Vat Pham xep 1 hang doc can giua gon dep
	local function makeSkillSlot(idx, labelTxt, priceTxt, imgKey, c1, c2)
		local xPos = 19
		local yPos = 26 + (idx - 1) * 55
		local url = getMapImageAsset(imgKey)
		local btn
		if url then
			btn = Instance.new("ImageButton")
			btn.Size = UDim2.fromOffset(38, 38)
			btn.Position = UDim2.fromOffset(xPos, yPos)
			btn.BackgroundTransparency = 1
			btn.Image = url
			btn.ScaleType = Enum.ScaleType.Fit
			btn.AutoButtonColor = false
			btn.BorderSizePixel = 0
			btn.ZIndex = 7
			btn.Parent = leftHud
		else
			btn = makeArcadeBtn(leftHud, "", UDim2.fromOffset(38, 38), UDim2.fromOffset(xPos, yPos), c1, c2, 8, { ZIndex = 7, Depth = 2, Stroke = 1.4 })
		end
		local st = addStroke(btn, Color3.fromRGB(72, 78, 118), 1.5)
		addCorner(btn, 7)

		local costTag = Instance.new("TextLabel")
		costTag.Size = UDim2.fromOffset(28, 10)
		costTag.Position = UDim2.new(0.5, 0, 1, 0)
		costTag.AnchorPoint = Vector2.new(0.5, 1)
		costTag.BackgroundColor3 = Color3.fromRGB(14, 16, 30)
		costTag.BackgroundTransparency = 0.18
		costTag.BorderSizePixel = 0
		costTag.Text = priceTxt
		costTag.TextColor3 = THEME.TextGold
		costTag.Font = THEME.FontHead
		costTag.TextSize = 7
		costTag.ZIndex = 8
		costTag.Parent = btn
		addCorner(costTag, 3)

		local cdMask = Instance.new("TextLabel")
		cdMask.Size = UDim2.fromScale(1, 1)
		cdMask.BackgroundColor3 = Color3.fromRGB(8, 10, 22)
		cdMask.BackgroundTransparency = 0.35
		cdMask.BorderSizePixel = 0
		cdMask.Text = ""
		cdMask.TextColor3 = THEME.TextGold
		cdMask.Font = THEME.FontHead
		cdMask.TextSize = 11
		cdMask.Visible = false
		cdMask.ZIndex = 9
		cdMask.Parent = btn
		addCorner(cdMask, 7)

		local cap = Instance.new("TextLabel")
		cap.Size = UDim2.fromOffset(72, 13)
		cap.Position = UDim2.fromOffset(2, yPos + 39)
		cap.BackgroundTransparency = 1
		cap.Text = labelTxt
		cap.TextColor3 = THEME.TextMain
		cap.Font = Enum.Font.GothamBlack
		cap.TextSize = 7
		cap.ZIndex = 7
		cap.Parent = leftHud
		addTextOutline(cap, 1.3, THEME.Outline)
		return btn, cdMask, st, costTag
	end

	UI.skillBtn,   UI.skillLbl,   UI.skillSt,    UI.skillQtyLbl   = makeSkillSlot(1, "Thiên Thạch", "x0", "sk_meteor",    Color3.fromRGB(224, 96, 46),  Color3.fromRGB(154, 34, 32))
	UI.blizBtn,    UI.blizLbl,    UI.blizSt,     UI.blizQtyLbl    = makeSkillSlot(2, "Bão Tuyết",   "x0", "sk_bliz",      Color3.fromRGB(54, 178, 228), Color3.fromRGB(28, 96, 178))
	UI.voidBtn,    UI.voidLbl,    UI.voidSt,     UI.voidQtyLbl    = makeSkillSlot(3, "Hố Đen",      "x0", "sk_void",      Color3.fromRGB(168, 56, 224), Color3.fromRGB(88, 22, 148))
	local _u
	UI.spikeBtn,   _u,            UI.spikeStroke,UI.spikeQtyLbl   = makeSkillSlot(4, "Bẫy Gai",     "x0", "icon_spike",   Color3.fromRGB(142, 62, 212), Color3.fromRGB(82, 32, 148))
	UI.mineBtn,    _u,            UI.mineStroke, UI.mineQtyLbl    = makeSkillSlot(5, "Mìn Nổ",      "x0", "icon_mine",    Color3.fromRGB(214, 72, 46),  Color3.fromRGB(146, 36, 28))
	UI.goldBagBtn, _u,            UI.goldBagSt,  UI.goldBagLbl    = makeSkillSlot(6, "Túi Vàng",    "x0", "icon_goldbag", Color3.fromRGB(236, 184, 38), Color3.fromRGB(178, 108, 16))

	-- Bang Thong Ke Sat Thuong truc tiep ben phai ban co (76x360)
	local rightHud = Instance.new("Frame")
	rightHud.Size = UDim2.fromOffset(76, 360)
	rightHud.Position = UDim2.fromOffset(648, 4)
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
	rhTitle.Font = THEME.FontHead
	rhTitle.TextSize = 9
	rhTitle.ZIndex = 6
	rhTitle.Parent = rightHud

	local dmgListLbl = Instance.new("TextLabel")
	dmgListLbl.Size = UDim2.new(1, -8, 1, -36)
	dmgListLbl.Position = UDim2.fromOffset(4, 32)
	dmgListLbl.BackgroundTransparency = 1
	dmgListLbl.Text = "Chưa có\nsát thương"
	dmgListLbl.TextColor3 = THEME.TextMain
	dmgListLbl.Font = THEME.FontBody
	dmgListLbl.TextSize = 9
	dmgListLbl.TextYAlignment = Enum.TextYAlignment.Top
	dmgListLbl.TextWrapped = true
	dmgListLbl.ZIndex = 6
	dmgListLbl.Parent = rightHud
	UI.dmgListLbl = dmgListLbl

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
	addStroke(rangeRing, Color3.fromRGB(118, 212, 232), 1.6)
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
		pr.Text = tostring(td.Cost) .. "V"
		pr.TextColor3 = THEME.TextGold
		pr.Font = THEME.FontHead
		pr.TextSize = 10
		pr.ZIndex = 36
		pr.Parent = b

		popupBuildBtns[i] = { Btn = b, Stroke = st, PriceLbl = pr, Def = td }
	end

	-- POPUP NANG CAP + NHANH TIEN HOA CAP 3 + MUC TIEU + BAN THAP
	local upgradePopup = Instance.new("Frame")
	upgradePopup.Size = UDim2.fromOffset(266, 126)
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
		UDim2.fromOffset(250, 28), UDim2.fromOffset(8, 52),
		Color3.fromRGB(64, 188, 96), Color3.fromRGB(28, 132, 58), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.6 }
	)
	UI.upgBtn = upgBtn
	UI.upgLbl = upgLbl
	UI.upgFace = upgFace

	local upg5Btn, upg5Lbl, upg5Face = makeArcadeBtn(
		upgradePopup, "x5",
		UDim2.fromOffset(80, 28), UDim2.fromOffset(93, 52),
		Color3.fromRGB(58, 198, 94), Color3.fromRGB(24, 134, 56), 8,
		{ TextSize = 9, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	upg5Btn.Visible = false
	UI.upg5Btn = upg5Btn
	UI.upg5Lbl = upg5Lbl
	UI.upg5Face = upg5Face

	local upg10Btn, upg10Lbl, upg10Face = makeArcadeBtn(
		upgradePopup, "x10",
		UDim2.fromOffset(80, 28), UDim2.fromOffset(178, 52),
		Color3.fromRGB(58, 198, 94), Color3.fromRGB(24, 134, 56), 8,
		{ TextSize = 9, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	upg10Btn.Visible = false
	UI.upg10Btn = upg10Btn
	UI.upg10Lbl = upg10Lbl
	UI.upg10Face = upg10Face

	-- 2 nhanh tien hoa khi nang tu Cap 2 len Cap 3
	local evoABtn, evoALbl, evoAFace = makeArcadeBtn(
		upgradePopup, "HỦY DIỆT",
		UDim2.fromOffset(122, 28), UDim2.fromOffset(8, 52),
		Color3.fromRGB(214, 96, 48), Color3.fromRGB(154, 42, 32), 8,
		{ TextSize = 9, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	evoABtn.Visible = false
	UI.evoABtn = evoABtn
	UI.evoALbl = evoALbl
	UI.evoAFace = evoAFace

	local evoBBtn, evoBLbl, evoBFace = makeArcadeBtn(
		upgradePopup, "SIÊU TỐC",
		UDim2.fromOffset(122, 28), UDim2.fromOffset(136, 52),
		Color3.fromRGB(54, 152, 218), Color3.fromRGB(30, 88, 174), 8,
		{ TextSize = 9, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	evoBBtn.Visible = false
	UI.evoBBtn = evoBBtn
	UI.evoBLbl = evoBLbl
	UI.evoBFace = evoBFace

	local targetBtn, targetLbl = makeArcadeBtn(
		upgradePopup, "Mục tiêu: Xa nhất",
		UDim2.fromOffset(146, 28), UDim2.fromOffset(8, 88),
		Color3.fromRGB(108, 74, 186), Color3.fromRGB(66, 38, 134), 8,
		{ TextSize = 10, ZIndex = 35, Depth = 3, Stroke = 1.5 }
	)
	UI.targetBtn = targetBtn
	UI.targetLbl = targetLbl

	local sellBtn, sellLbl = makeArcadeBtn(
		upgradePopup, "BÁN",
		UDim2.fromOffset(98, 28), UDim2.fromOffset(160, 88),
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

	-- Thanh duoi (724x38): Huong dan + Nut Thien Thach + Nut Goi Dot
	local botBar = Instance.new("Frame")
	botBar.Size = UDim2.fromOffset(724, 38)
	botBar.Position = UDim2.fromOffset(0, 368)
	botBar.BackgroundColor3 = Color3.fromRGB(22, 26, 48)
	botBar.BorderSizePixel = 0
	botBar.ZIndex = 6
	botBar.Parent = gamePage
	addCorner(botBar, 10)
	addStroke(botBar, Color3.fromRGB(92, 82, 168), 1.8)
	addGradient(botBar, Color3.fromRGB(34, 38, 72), Color3.fromRGB(16, 18, 36), 90)
	add3DGloss(botBar, 8, 7, 0.84)

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.fromOffset(316, 36)
	infoLbl.Position = UDim2.fromOffset(12, 1)
	infoLbl.BackgroundTransparency = 1
	infoLbl.Text = "Chạm ô cỏ để xây tháp  •  Chạm tháp để nâng cấp"
	infoLbl.TextColor3 = THEME.TextMain
	infoLbl.Font = THEME.FontBody
	infoLbl.TextSize = 11
	infoLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoLbl.TextTruncate = Enum.TextTruncate.AtEnd
	infoLbl.ZIndex = 7
	infoLbl.Visible = false
	infoLbl.Text = ""
	infoLbl.Parent = botBar
	UI.botInfoLbl = infoLbl
	UI.trapLbl = { Text = "BẪY: TẮT" }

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
	if priority then cap += 4 end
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
	if saveState.LowFx or not canSpawnFx(isCrit) then return end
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
			local afford = (TD.gold >= pb.Def.Cost)
			local isPrev = (TD.previewTowerIdx == idx)
			pb.Stroke.Color = isPrev and THEME.TextCyan or (afford and THEME.TextGold or Color3.fromRGB(118, 52, 58))
			pb.Stroke.Thickness = isPrev and 2.6 or 1.6
			pb.PriceLbl.TextColor3 = afford and THEME.TextGold or THEME.TextRed
		end
		if TD.previewTowerIdx and TOWERS[TD.previewTowerIdx] then
			local pDef = TOWERS[TD.previewTowerIdx]
			UI.rangeRing.Visible = true
			UI.rangeRing.Position = UDim2.fromOffset(cx, cy)
			UI.rangeRing.Size = UDim2.fromOffset(pDef.Range * 2, pDef.Range * 2)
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
		local sellVal = math.floor(t.Invested * 0.7)
		UI.upgradePopup.Visible = true
		positionPopupNear(UI.upgradePopup, t.X, t.Y, 266, 126)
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
			UI.evoABtn.Visible = true
			UI.evoBBtn.Visible = true
			local canEvo = (TD.gold >= upCost)
			FN.setBtnAfford(UI.evoABtn, UI.evoAFace, canEvo)
			FN.setBtnAfford(UI.evoBBtn, UI.evoBFace, canEvo)
			if t.Def.Kind == "Barracks" then
				UI.evoALbl.Text = "CHIẾN BINH (" .. formatNum(upCost) .. "V)"
				UI.evoBLbl.Text = "BẢO VỆ (" .. formatNum(upCost) .. "V)"
			else
				UI.evoALbl.Text = "HỦY DIỆT (" .. formatNum(upCost) .. "V)"
				UI.evoBLbl.Text = "SIÊU TỐC (" .. formatNum(upCost) .. "V)"
			end
		else
			UI.upgBtn.Visible = true
			UI.evoABtn.Visible = false
			UI.evoBBtn.Visible = false
			local cost5 = FN.getMultiUpgradeCost(t, 5)
			local cost10 = FN.getMultiUpgradeCost(t, 10)
			if UI.upg5Btn and UI.upg10Btn then
				UI.upg5Btn.Visible = true
				UI.upg10Btn.Visible = true
				UI.upgBtn.Size = UDim2.fromOffset(80, 28)
				UI.upgLbl.Text = "x1 (" .. formatNum(upCost) .. "V)"
				UI.upg5Lbl.Text = "x5 (" .. formatNum(cost5) .. "V)"
				UI.upg10Lbl.Text = "x10 (" .. formatNum(cost10) .. "V)"
				FN.setBtnAfford(UI.upgBtn, UI.upgFace, TD.gold >= upCost)
				FN.setBtnAfford(UI.upg5Btn, UI.upg5Face, TD.gold >= cost5)
				FN.setBtnAfford(UI.upg10Btn, UI.upg10Face, TD.gold >= cost10)
			else
				UI.upgBtn.Size = UDim2.fromOffset(250, 28)
				UI.upgLbl.Text = "NÂNG C" .. tostring(t.Level + 1) .. " (" .. formatNum(upCost) .. "V)"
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
		UI.sellLbl.Text = "BÁN (+" .. sellVal .. "V)"
		UI.rangeRing.Visible = true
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
			local lines = {}
			for i = 1, math.min(5, #ranked) do
				table.insert(lines, ranked[i].Name .. "\n" .. formatNum(ranked[i].Dmg))
			end
			UI.dmgListLbl.Text = table.concat(lines, "\n\n")
		else
			UI.dmgListLbl.Text = "Chưa có\nsát thương"
		end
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
	if TD.waveSpawning or #TD.enemies > 0 then
		UI.waveBtnLbl.Text = "ĐANG CHIẾN..."
	elseif (not TD.map.Endless) and TD.wave >= TD.map.Waves then
		UI.waveBtnLbl.Text = "HOÀN THÀNH"
	else
		local nw = TD.wave + 1
		local nextBoss = TD.map.BossArena or (TD.map.Endless and nw % 3 == 0) or ((not TD.map.Endless) and (nw % 5 == 0 or nw == TD.map.Waves))
		UI.waveBtnLbl.Text = nextBoss and ("ĐỢT " .. tostring(nw) .. " (BOSS)") or ("GỌI ĐỢT " .. tostring(nw))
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
				starNote = starNote .. " | Lần đầu +" .. tostring(fcBonus) .. "V"
			end
			if earnedStageStars == 3 and not saveState.Perfect3Star[fcKey] then
				saveState.Perfect3Star[fcKey] = true
				local p3Bonus = (saveState.Difficulty == "hard") and 60 or ((saveState.Difficulty == "normal") and 35 or 15)
				matchStars += p3Bonus
				saveState.Bag.goldbag = (saveState.Bag.goldbag or 0) + 1
				starNote = starNote .. " | Trọn 3★ +" .. tostring(p3Bonus) .. "V & +1 Túi Vàng"
			end
		end
		saveState.Stars += matchStars
		playSfx("victory", 1.25)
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
	if not isRestore then
		if TD.gold < def.Cost then
			showToast("Không đủ vàng để xây " .. def.Name .. " (" .. def.Cost .. "V)!", THEME.TextRed, 2.0)
			return
		end
		TD.gold -= def.Cost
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
		Def = def, Level = 1, Branch = nil, TargetMode = "First", Invested = def.Cost,
		Damage = def.Damage * dmgMult, Range = def.Range, FireRate = def.FireRate,
		BuffDmg = (def.BuffDmg or 0) + buffPermBonus, BuffRate = def.BuffRate or 0, BuffRange = (def.Kind == "Buff") and (0.18 + buffPermBonus) or 0, BuffMode = "dmg",
		Cooldown = 0, StunTimer = 0, FreezeTimer = 0, TotalDmg = 0, StormShots = 0, Node = holder, Turret = turret, Barrel = barrel, LvTag = lvTag,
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
		playSfx("place", 1.1)
		FN.spawnExplosionRing(cx, cy, 24, def.Accent)
		FN.spawnHitSparks(cx, cy, def.Accent, 4)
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
								playSfx("place", 1.25)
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
								playSfx("upgrade", 1.2)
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

local function startNextWave()
	if TD.over or TD.paused or TD.waveSpawning or #TD.enemies > 0 then return end
	if TD.wave >= TD.map.Waves then return end
	TD.wave += 1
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
		playSfx("boss", 0.78)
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
		if srcTower then srcTower.TotalDmg = (srcTower.TotalDmg or 0) + actual end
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
		playSfx("kill", 1.1)
		FN.spawnDeathParticles(e.X, e.Y, e.Def.Color)
		spawnFloatingText(e.X, e.Y, "+" .. tostring(e.Def.Reward) .. "V", THEME.TextGold)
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
		playSfx("zap", 1.1)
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
		playSfx("laser", 1.0)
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
		playSfx("shoot", 0.65)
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
		playSfx("flame", 0.58)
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
		playSfx(t.Def.Kind == "Frost" and "frost" or "shoot", 1.0)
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
	TD.gold = TD.map.StartGold + (TD.stage - 1) * 35 + (saveState.Upgrades.gold or 0) * 40
	TD.lives = (diffDef.Id == "hell") and 1 or (diffDef.Lives + (saveState.Upgrades.lives or 0) * 2)
	TD.maxLives = TD.lives
	TD.leaks = 0
	TD.healCd = 0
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
	TD.speedMult = sm.speedMult or 1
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
	addCorner(ov, 14)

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
	info.Text = string.format("%s (%s) • Đợt %d\nMáu: %d/%d • Vàng: %sV • Tháp: %d", mpName, stTxt, sm.wave or 0, sm.lives or 20, sm.maxLives or 20, formatNum(sm.gold or 0), tCnt)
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
	playSfx("upgrade", 1.0)
	FN.spawnExplosionRing(t.X, t.Y, 30, THEME.TextGold)
	FN.spawnHitSparks(t.X, t.Y, THEME.TextGold, 5)
	FN.refreshAllBuffHalos()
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
	playSfx("upgrade", (n >= 10) and 1.25 or 1.15)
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
		playSfx("sk_gold", 1.05)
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
			spawnFloatingText(x, y - 10, "+" .. formatNum(gVal) .. "V!", THEME.TextGold)
		end
		if btn and btn.Parent then btn:Destroy() end
		updateHUD()
	end)
end

UI.upgBtn.MouseButton1Click:Connect(function() FN.applyTowerUpgrade(nil) end)
if UI.upg5Btn then UI.upg5Btn.MouseButton1Click:Connect(function() FN.applyTowerUpgradeMulti(5) end) end
if UI.upg10Btn then UI.upg10Btn.MouseButton1Click:Connect(function() FN.applyTowerUpgradeMulti(10) end) end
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
	UI.pmTitle.Text = "CÂY KỸ NĂNG  •  " .. formatNum(saveState.Stars) .. " Sao"
	local tabRow = Instance.new("Frame")
	tabRow.Size = UDim2.new(1, 0, 0, 32)
	tabRow.BackgroundTransparency = 1
	tabRow.ZIndex = 53
	tabRow.Parent = UI.pmList
	local function openStarShop()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		UI.pmTitle.Text = "CỬA HÀNG  •  " .. formatNum(saveState.Stars) .. " Vàng"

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

			local buyB = makeArcadeBtn(row, "MUA (" .. tostring(it.Cost) .. " Vàng)", UDim2.fromOffset(118, 34), UDim2.new(1, -126, 0, 9),
				Color3.fromRGB(64, 194, 92), Color3.fromRGB(28, 134, 58), 8, { TextSize = 10, ZIndex = 54, Depth = 3 })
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
				playSfx("upgrade", 1.1)
				refreshLobbyStats()
				local newQty = (it.Kind == "bag") and (saveState.Bag[it.Id] or 0) or (saveState.SkillStock[it.Id] or 0)
				nm.Text = it.Name .. "  •  Đang có: x" .. tostring(newQty)
				UI.pmTitle.Text = "CỬA HÀNG  •  " .. formatNum(saveState.Stars) .. " Vàng"
			end)
		end
		UI.pmOverlay.Visible = true
	end
	UI.openStarShop = openStarShop
	local tSkinBtn = makeArcadeBtn(tabRow, "MỞ CỬA HÀNG HIỆU ỨNG SAO", UDim2.fromOffset(290, 28), UDim2.new(0.5, -145, 0, 2), Color3.fromRGB(186, 68, 214), Color3.fromRGB(118, 32, 168), 8, { TextSize = 11, ZIndex = 54, Depth = 3 })
	tSkinBtn.MouseButton1Click:Connect(function()
		for _, ch in ipairs(UI.pmList:GetChildren()) do if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end end
		UI.pmTitle.Text = "CỬA HÀNG SKIN SAO  •  " .. formatNum(saveState.Stars) .. " Sao"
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
					playSfx("upgrade", 1.1)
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
			playSfx("upgrade", 1.0)
			refreshLobbyStats()
			FN.openPermUpgrades()
		end)
	end
	UI.pmOverlay.Visible = true
end

-- Modal Nang Cap Sat Thuong Vinh Vien cho tung Thap (co do hoa thap dung tren be nang cap 3D)
function FN.openTowerUpgradeModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	UI.pmTitle.Text = "NÂNG CẤP THÁP  •  " .. formatNum(saveState.Stars) .. " Vàng"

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

	local pedUrl = getMapImageAsset("icon_upg_pedestal")
	for _, tw in ipairs(TOWERS) do
		local lv = (saveState.TowerUpgrades and saveState.TowerUpgrades[tw.Id]) or 0
		local cost = 20 + lv * 15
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

		-- Khung do hoa hien thap dung tren be nang cap 3D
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
		lvBadge.Size = UDim2.fromOffset(30, 13)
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
		nm.Size = UDim2.fromOffset(244, 18)
		nm.Position = UDim2.fromOffset(72, 5)
		nm.BackgroundTransparency = 1
		nm.Text = tw.Name .. "  •  Cấp " .. tostring(lv) .. "/10"
		nm.TextColor3 = THEME.TextGold
		nm.Font = THEME.FontHead
		nm.TextSize = 11
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.ZIndex = 54
		nm.Parent = row

		local function getBonusStr(curLv)
			if isBuff then
				local curB = curLv * 3
				return (curLv >= 10) and ("Buff vĩnh viễn: +" .. curB .. "% (TỐI ĐA)") or ("Buff vĩnh viễn: +" .. curB .. "% → +" .. (curB + 3) .. "%")
			else
				local curD = math.floor(tw.Damage * (1 + curLv * 0.08) + 0.5)
				local nxtD = math.floor(tw.Damage * (1 + (curLv + 1) * 0.08) + 0.5)
				return (curLv >= 10) and ("ST gốc: " .. curD .. " (+" .. (curLv * 8) .. "% TỐI ĐA)") or ("ST gốc: " .. curD .. " → " .. nxtD .. " (+" .. (curLv * 8) .. "%→+" .. ((curLv + 1) * 8) .. "%)")
			end
		end

		local ds = Instance.new("TextLabel")
		ds.Size = UDim2.fromOffset(252, 16)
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
		barBg.Size = UDim2.fromOffset(240, 8)
		barBg.Position = UDim2.fromOffset(72, 44)
		barBg.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 54
		barBg.Parent = row
		addCorner(barBg, 4)
		local barFl = Instance.new("Frame")
		barFl.Size = UDim2.fromScale(math.clamp(lv / 10, 0, 1), 1)
		barFl.BackgroundColor3 = (lv >= 10) and THEME.TextGold or THEME.TextGreen
		barFl.BorderSizePixel = 0
		barFl.ZIndex = 55
		barFl.Parent = barBg
		addCorner(barFl, 4)

		local uBtn, uLbl = makeArcadeBtn(
			row, (lv >= 10) and "TỐI ĐA" or ("NÂNG (" .. tostring(cost) .. "V)"),
			UDim2.fromOffset(114, 36), UDim2.new(1, -122, 0, 13),
			(lv >= 10) and Color3.fromRGB(72, 82, 112) or Color3.fromRGB(64, 194, 92),
			(lv >= 10) and Color3.fromRGB(48, 54, 78) or Color3.fromRGB(28, 134, 58),
			8, { TextSize = 10, ZIndex = 54, Depth = 3 }
		)
		uBtn.MouseButton1Click:Connect(function()
			local curLv = (saveState.TowerUpgrades and saveState.TowerUpgrades[tw.Id]) or 0
			if curLv >= 10 then
				showToast(tw.Name .. " đã đạt cấp nâng tối đa!", THEME.TextGold, 1.8)
				return
			end
			local curCost = 20 + curLv * 15
			if saveState.Stars < curCost then
				showToast("Cần " .. tostring(curCost) .. " Vàng để nâng " .. tw.Name .. "!", THEME.TextRed, 1.8)
				return
			end
			saveState.Stars -= curCost
			saveState.TowerUpgrades[tw.Id] = curLv + 1
			saveData()
			playSfx("upgrade", 1.15)
			refreshLobbyStats()
			local nLv = curLv + 1
			local nCost = 20 + nLv * 15
			UI.pmTitle.Text = "NÂNG CẤP THÁP  •  " .. formatNum(saveState.Stars) .. " Vàng"
			nm.Text = tw.Name .. "  •  Cấp " .. tostring(nLv) .. "/10"
			lvBadge.Text = "C" .. tostring(nLv)
			ds.Text = getBonusStr(nLv)
			barFl.Size = UDim2.fromScale(math.clamp(nLv / 10, 0, 1), 1)
			barFl.BackgroundColor3 = (nLv >= 10) and THEME.TextGold or THEME.TextGreen
			uLbl.Text = (nLv >= 10) and "TỐI ĐA" or ("NÂNG (" .. tostring(nCost) .. "V)")
			TweenService:Create(twHolder, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(42, 42) }):Play()
			task.delay(0.15, function()
				if twHolder and twHolder.Parent then
					TweenService:Create(twHolder, TweenInfo.new(0.14), { Size = UDim2.fromOffset(36, 36) }):Play()
				end
			end)
		end)
	end
	UI.pmOverlay.Visible = true
end
UI.upgLobbyBtn.MouseButton1Click:Connect(FN.openTowerUpgradeModal)

-- Modal Ruong Moc Sao Ai (bam vao o Sao 0/84 ngoai Sanh)
function FN.openStarMilestoneModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	local totalSt = 0
	for _, stv in pairs(saveState.StageStars) do totalSt += (tonumber(stv) or 0) end
	UI.pmTitle.Text = "RƯƠNG MỐC SAO ẢI  •  " .. tostring(totalSt) .. " / 84 Sao"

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
			playSfx("victory", 1.2)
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
	UI.pmTitle.Text = "NHIỆM VỤ KIẾM VÀNG  •  " .. formatNum(saveState.Stars) .. " Vàng"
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
		local btn, btnLbl = makeArcadeBtn(
			row, q.Claimed and "ĐÃ NHẬN" or ("+" .. q.Reward .. " Vàng"),
			UDim2.fromOffset(106, 30), UDim2.new(1, -114, 0, 7),
			canClaim and Color3.fromRGB(64, 194, 92) or Color3.fromRGB(72, 82, 112),
			canClaim and Color3.fromRGB(28, 134, 58) or Color3.fromRGB(48, 54, 78),
			8, { TextSize = 11, ZIndex = 54, Depth = 3 }
		)
		btn.MouseButton1Click:Connect(function()
			if q.Claimed or q.Progress < q.Goal then return end
			q.Claimed = true
			saveState.Stars += q.Reward
			saveData()
			playSfx("upgrade", 1.1)
			refreshLobbyStats()
			UI.pmTitle.Text = "NHIỆM VỤ KIẾM VÀNG  •  " .. formatNum(saveState.Stars) .. " Vàng"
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

-- Bang chon Man Choi & Cap Do 3D: bo chu tru sao, dung nut Khoa/Xich 3D va them nut BAT DAU
UI.openDiffModal = function(mp)
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	UI.pmTitle.Text = mp.Name .. (mp.Endless and "  •  CHỌN CẤP ĐỘ" or "  •  CHỌN MÀN CHƠI")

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
			playSfx("place", 1.15)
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
	UI.pmTitle.Text = "CÀI ĐẶT & NHẬP CODE"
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
	addToggleOpt("Ẩn 3D nền khi chơi (Siêu mượt)", "Tạm tắt vẽ game 3D phía sau; thu nhỏ sẽ tự bật lại", saveState.Hide3D, function()
		saveState.Hide3D = not saveState.Hide3D
		saveData()
		if UI.apply3dState then UI.apply3dState() end
		FN.openLobbySettings()
	end)
	addToggleOpt("Âm thanh chiến đấu (SFX)", "Bật hoặc tắt tiếng bắn tháp, nổ pháo, nâng cấp", saveState.SfxOn, function()
		saveState.SfxOn = not saveState.SfxOn
		UI.sfxLbl.Text = saveState.SfxOn and "Âm" or "Tắt"
		saveData()
		FN.openLobbySettings()
	end)

	-- Thanh truot chon muc Am Luong (20% - 100%)
	local volRow = Instance.new("Frame")
	volRow.LayoutOrder = 3
	volRow.Size = UDim2.new(1, 0, 0, 52)
	volRow.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
	volRow.BorderSizePixel = 0
	volRow.ZIndex = 53
	volRow.Parent = setScroll
	addCorner(volRow, 10)
	addStroke(volRow, Color3.fromRGB(78, 86, 134), 1.6)

	local vl = Instance.new("TextLabel")
	vl.Size = UDim2.fromOffset(200, 22)
	vl.Position = UDim2.fromOffset(12, 6)
	vl.BackgroundTransparency = 1
	vl.Text = "Âm lượng hiệu ứng: " .. tostring(math.floor((saveState.SfxVol or 0.7) * 100)) .. "%"
	vl.TextColor3 = THEME.TextCyan
	vl.Font = THEME.FontHead
	vl.TextSize = 12
	vl.TextXAlignment = Enum.TextXAlignment.Left
	vl.ZIndex = 54
	vl.Parent = volRow

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -134, 0, 12)
	barBg.Position = UDim2.fromOffset(12, 34)
	barBg.BackgroundColor3 = Color3.fromRGB(16, 18, 34)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 54
	barBg.Parent = volRow
	addCorner(barBg, 6)
	addStroke(barBg, THEME.Outline, 1.3)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(math.clamp(saveState.SfxVol or 0.7, 0.2, 1), 1)
	barFill.BackgroundColor3 = Color3.fromRGB(54, 168, 224)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 55
	barFill.Parent = barBg
	addCorner(barFill, 6)

	local vMinus = makeArcadeBtn(volRow, "-", UDim2.fromOffset(44, 30), UDim2.new(1, -106, 0, 13), Color3.fromRGB(78, 88, 124), Color3.fromRGB(48, 54, 82), 8, { TextSize = 16, ZIndex = 54, Depth = 3 })
	local vPlus  = makeArcadeBtn(volRow, "+", UDim2.fromOffset(44, 30), UDim2.new(1, -56, 0, 13), Color3.fromRGB(56, 152, 214), Color3.fromRGB(32, 92, 174), 8, { TextSize = 16, ZIndex = 54, Depth = 3 })
	vMinus.MouseButton1Click:Connect(function()
		saveState.SfxVol = math.max(0.2, math.floor(((saveState.SfxVol or 0.7) - 0.2) * 10 + 0.5) / 10)
		saveData()
		FN.openLobbySettings()
	end)
	vPlus.MouseButton1Click:Connect(function()
		saveState.SfxVol = math.min(1.0, math.floor(((saveState.SfxVol or 0.7) + 0.2) * 10 + 0.5) / 10)
		saveData()
		playSfx("upgrade", 1.1)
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
		UI.pmTitle.Text = "GỢI Ý CODE QUÀ TẶNG"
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
			for _, tw in ipairs(TOWERS) do saveState.TowerUpgrades[tw.Id] = 10 end
			for _, mp in ipairs(MAPS) do
				saveState.StageUnlocked[mp.Id] = 7
				for s = 1, 7 do saveState.StageDiffUnlocked[mp.Id .. "_" .. tostring(s)] = 3 end
			end
			saveData()
			playSfx("upgrade", 1.25)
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
		playSfx("upgrade", 1.2)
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
		UI.pmTitle.Text = "XÁC NHẬN CHƠI LẠI TỪ ĐẦU"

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
			saveState.Quests = createDefaultQuests()
			saveData()
			refreshLobbyStats()
			UI.pmOverlay.Visible = false
			playSfx("upgrade", 0.9)
			showToast("Đã reset toàn bộ dữ liệu! Bắt đầu hành trình mới.", THEME.TextGold, 2.8)
		end)
	end)

	UI.pmOverlay.Visible = true
end
UI.settingsBtn.MouseButton1Click:Connect(FN.openLobbySettings)

-- Bang KHO DO: chi hien thi vat pham & ky nang da mua (so luong > 0) kem hinh anh 3D
function FN.openInventoryModal()
	for _, ch in ipairs(UI.pmList:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("ScrollingFrame") then ch:Destroy() end
	end
	UI.pmTitle.Text = "KHO ĐỒ CỦA BẠN  •  VẬT PHẨM ĐÃ MUA"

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

	local countShown = 0
	for _, it in ipairs(SHOP_SKILLS) do
		local qty = (it.Kind == "bag") and (saveState.Bag[it.Id] or 0) or (saveState.SkillStock[it.Id] or 0)
		if qty > 0 then
			countShown += 1
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 52)
			row.BackgroundColor3 = Color3.fromRGB(28, 32, 58)
			row.BorderSizePixel = 0
			row.ZIndex = 53
			row.Parent = sc
			addCorner(row, 10)
			addStroke(row, it.Color, 1.6)

			local u = getMapImageAsset(it.Img)
			if u then
				local ic = Instance.new("ImageLabel")
				ic.Size = UDim2.fromOffset(38, 38)
				ic.Position = UDim2.fromOffset(8, 7)
				ic.BackgroundTransparency = 1
				ic.Image = u
				ic.ScaleType = Enum.ScaleType.Fit
				ic.ZIndex = 54
				ic.Parent = row
			end

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.fromOffset(270, 20)
			nm.Position = UDim2.fromOffset(54, 6)
			nm.BackgroundTransparency = 1
			nm.Text = it.Name
			nm.TextColor3 = THEME.TextGold
			nm.Font = THEME.FontHead
			nm.TextSize = 12
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.ZIndex = 54
			nm.Parent = row

			local ds = Instance.new("TextLabel")
			ds.Size = UDim2.fromOffset(270, 18)
			ds.Position = UDim2.fromOffset(54, 27)
			ds.BackgroundTransparency = 1
			ds.Text = it.Desc
			ds.TextColor3 = THEME.TextMuted
			ds.Font = THEME.FontBody
			ds.TextSize = 10
			ds.TextXAlignment = Enum.TextXAlignment.Left
			ds.ZIndex = 54
			ds.Parent = row

			local qBadge = Instance.new("TextLabel")
			qBadge.Size = UDim2.fromOffset(64, 30)
			qBadge.Position = UDim2.new(1, -72, 0, 11)
			qBadge.BackgroundColor3 = Color3.fromRGB(38, 46, 86)
			qBadge.BorderSizePixel = 0
			qBadge.Text = formatNum(qty)
			qBadge.TextColor3 = THEME.TextGold
			qBadge.Font = THEME.FontHead
			qBadge.TextSize = 13
			qBadge.ZIndex = 54
			qBadge.Parent = row
			addCorner(qBadge, 8)
			addStroke(qBadge, it.Color, 1.4)
		end
	end
	if countShown == 0 then
		local emptyL = Instance.new("TextLabel")
		emptyL.Size = UDim2.new(1, 0, 0, 80)
		emptyL.BackgroundTransparency = 1
		emptyL.Text = "Kho đồ trống! Hãy vào Cửa Hàng ngoài Sảnh để mua Kỹ Năng & Túi Vàng."
		emptyL.TextColor3 = THEME.TextMuted
		emptyL.Font = THEME.FontHead
		emptyL.TextSize = 12
		emptyL.TextWrapped = true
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
	TD.gold += 1000
	addQuestProg("skill", 1)
	saveData()
	playSfx("sk_gold", 1.0)
	showToast("Dùng Túi Vàng: +1,000 Vàng!", THEME.TextGold, 2.0)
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
	playSfx("sk_blizzard", 1.0)
	local bMult = 1 + (saveState.Upgrades.dmg or 0) * 0.08
	for _, e in ipairs(TD.enemies) do
		if not e.Dead then
			e.SlowFactor = 0.05
			e.SlowTimer = math.max(e.SlowTimer, 4.5)
			local bDmg = (140 + TD.wave * 36 + math.floor(e.MaxHP * (e.Def.Boss and 0.04 or 0.12))) * bMult
			damageEnemy(e, bDmg, 0.05, 4.5, nil, nil, "Bão Tuyết")
			FN.spawnExplosionRing(e.X, e.Y, 28, THEME.TextCyan)
		end
	end
	showToast("Bão Tuyết đóng băng 4.5s & gây sát thương băng giá!", THEME.TextCyan, 2.2)
	updateHUD()
end)

UI.sellBtn.MouseButton1Click:Connect(function()
	local t = TD.selectedTower
	if not t then return end
	local refund = math.floor(t.Invested * 0.7)
	TD.gold += refund
	spawnFloatingText(t.X, t.Y, "+" .. refund .. "V", THEME.TextGold)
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
	playSfx("sk_void", 1.0)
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
	playSfx("sk_meteor", 1.0)
	TD.shakeTime = 0.28
	local mMult = 1 + (saveState.Upgrades.dmg or 0) * 0.10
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
	addCorner(ov, 14)

	local box = Instance.new("TextButton")
	box.Size = UDim2.fromOffset(446, 294)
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
	addQuickToggle(130, "Âm thanh chiến đấu (SFX)", saveState.SfxOn, function()
		saveState.SfxOn = not saveState.SfxOn
		saveData()
		return saveState.SfxOn
	end)

	-- Thanh chinh Am luong gon dep
	local volRow = Instance.new("Frame")
	volRow.Size = UDim2.new(1, -24, 0, 44)
	volRow.Position = UDim2.fromOffset(12, 174)
	volRow.BackgroundColor3 = Color3.fromRGB(28, 32, 60)
	volRow.BorderSizePixel = 0
	volRow.ZIndex = 60
	volRow.Parent = box
	addCorner(volRow, 9)
	addStroke(volRow, Color3.fromRGB(78, 86, 134), 1.4)

	local vl = Instance.new("TextLabel")
	vl.Size = UDim2.fromOffset(220, 18)
	vl.Position = UDim2.fromOffset(12, 4)
	vl.BackgroundTransparency = 1
	vl.Text = "Âm lượng hiệu ứng: " .. tostring(math.floor((saveState.SfxVol or 0.7) * 100)) .. "%"
	vl.TextColor3 = THEME.TextCyan
	vl.Font = THEME.FontHead
	vl.TextSize = 11
	vl.TextXAlignment = Enum.TextXAlignment.Left
	vl.ZIndex = 61
	vl.Parent = volRow

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -124, 0, 10)
	barBg.Position = UDim2.fromOffset(12, 27)
	barBg.BackgroundColor3 = Color3.fromRGB(14, 16, 32)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 61
	barBg.Parent = volRow
	addCorner(barBg, 5)
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(math.clamp(saveState.SfxVol or 0.7, 0.2, 1), 1)
	barFill.BackgroundColor3 = Color3.fromRGB(54, 168, 224)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 62
	barFill.Parent = barBg
	addCorner(barFill, 5)

	local vMinus = makeArcadeBtn(volRow, "-", UDim2.fromOffset(40, 28), UDim2.new(1, -96, 0, 8), Color3.fromRGB(78, 88, 124), Color3.fromRGB(48, 54, 82), 7, { TextSize = 15, ZIndex = 61, Depth = 2 })
	local vPlus  = makeArcadeBtn(volRow, "+", UDim2.fromOffset(40, 28), UDim2.new(1, -50, 0, 8), Color3.fromRGB(56, 152, 214), Color3.fromRGB(32, 92, 174), 7, { TextSize = 15, ZIndex = 61, Depth = 2 })
	local function refreshVolUI()
		vl.Text = "Âm lượng hiệu ứng: " .. tostring(math.floor((saveState.SfxVol or 0.7) * 100)) .. "%"
		barFill.Size = UDim2.fromScale(math.clamp(saveState.SfxVol or 0.7, 0.2, 1), 1)
	end
	vMinus.MouseButton1Click:Connect(function()
		saveState.SfxVol = math.max(0.2, math.floor(((saveState.SfxVol or 0.7) - 0.2) * 10 + 0.5) / 10)
		saveData()
		refreshVolUI()
	end)
	vPlus.MouseButton1Click:Connect(function()
		saveState.SfxVol = math.min(1.0, math.floor(((saveState.SfxVol or 0.7) + 0.2) * 10 + 0.5) / 10)
		saveData()
		refreshVolUI()
		playSfx("place", 1.1)
	end)

	-- Hang 3 nut chu binh thuong gon dep o day: TIEP TUC | CHOI LAI | THOAT
	local function makePmBtn(xOff, txt, c1, c2)
		return makeArcadeBtn(box, txt, UDim2.fromOffset(134, 40), UDim2.fromOffset(xOff, 236), c1, c2, 10, { TextSize = 13, TextColor = Color3.fromRGB(255, 255, 255), ZIndex = 60, Depth = 4 })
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
		addCorner(ov, 14)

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
		UI.board.Position = UDim2.fromOffset(82 + math.random(-3, 3), 4 + math.random(-3, 3))
	else
		UI.board.Position = UDim2.fromOffset(82, 4)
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
		local vMult = 1 + (saveState.Upgrades.dmg or 0) * 0.08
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
						if hit > 0 then playSfx("freeze", 0.95) else e.SprintTimer = 1.8 end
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
						local mDmg = (tr.Def.Damage + TD.wave * 55 + math.floor(e.MaxHP * (e.Def.Boss and 0.08 or 0.24))) * (1 + (saveState.Upgrades.dmg or 0) * 0.10)
						playSfx("sk_mine", 1.0)
						FN.spawnExplosionRing(tr.X, tr.Y, tr.Def.Splash or 82, tr.Def.Color)
						for _, oe in ipairs(TD.enemies) do
							if not oe.Dead and math.sqrt((oe.X - tr.X)^2 + (oe.Y - tr.Y)^2) <= (tr.Def.Splash or 82) then
								damageEnemy(oe, mDmg, nil, nil, nil, nil, "Mìn Nổ")
							end
						end
						tr.Uses = 0
					else
						local sDmg = (tr.Def.Damage + TD.wave * 18 + math.floor(e.MaxHP * (e.Def.Boss and 0.025 or 0.08))) * (1 + (saveState.Upgrades.dmg or 0) * 0.08)
						playSfx("sk_spike", 1.0)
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
				playSfx("laser", 1.05)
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
						playSfx("zap", 1.35)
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
				playSfx("explosion", 1.15)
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
				playSfx("victory", 1.15)
			end
			saveState.Stars += wStars
			if TD.wave > (saveState.BestWave[TD.map.Id] or 0) then
				saveState.BestWave[TD.map.Id] = TD.wave
			end
			saveData()
			TD.autoTimer = 2.4
			local intTxt = (interest > 0) and (" (+" .. interest .. "V lãi 5%)") or ""
			if endlessExtra > 0 then
				showToast("MỐC VÔ TẬN ĐỢT " .. TD.wave .. "! +" .. bonus .. "V" .. intTxt .. " & +" .. wStars .. " Vàng sảnh!", THEME.TextGold, 3.0)
			else
				showToast("Xong Đợt " .. TD.wave .. "! +" .. bonus .. "V" .. intTxt .. " & +" .. wStars .. " Vàng sảnh", THEME.TextGreen, 2.2)
			end
			updateHUD()
		elseif TD.autoWave then
			TD.autoTimer -= dt
			if TD.autoTimer <= 0 then
				startNextWave()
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
	local errMsg = "[ThuThanh2D v11.7 ERROR]: " .. tostring(_err)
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
