--[[
	Admin Fly Command
	Ketik /fly untuk mulai terbang, /unfly untuk berhenti.
	Hanya admin (pemilik game / UserId di daftar ADMIN_USER_IDS) yang bisa memakainya.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local flyRemote = ReplicatedStorage:WaitForChild("AdminFlyRemote")

-- Tambahkan UserId admin lain di sini, contoh: 12345678, 87654321
local ADMIN_USER_IDS = {
	[5810178456] = true,
	[8940386911] = true,
	[10097403513] = true,
	[9020739516] = true,
	[12181665918] = true,
	[12181555456] = true
}

local function isAdmin(player)
	-- Pemilik game otomatis admin
	if game.CreatorType == Enum.CreatorType.User then
		if player.UserId == game.CreatorId then
			return true
		end
	elseif game.CreatorType == Enum.CreatorType.Group then
		local success, rank = pcall(function()
			return player:GetRankInGroup(game.CreatorId)
		end)
		if success and rank >= 254 then -- rank 254/255 = pemilik grup / admin
			return true
		end
	end
	return ADMIN_USER_IDS[player.UserId] == true
end

local function onChatted(player, message)
	local msg = string.lower(string.gsub(message, "%s+", ""))
	if msg == "/fly" or msg == "/unfly" then
		if not isAdmin(player) then
			flyRemote:FireClient(player, "denied")
			return
		end
		local enable = (msg == "/fly")
		flyRemote:FireClient(player, enable)
	end
end

local function onPlayerAdded(player)
	-- Tandai admin supaya bisa ditampilkan di daftar pemain
	if isAdmin(player) then
		player:SetAttribute("IsAdmin", true)
	end

	player.Chatted:Connect(function(message)
		onChatted(player, message)
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
