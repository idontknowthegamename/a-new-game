-- Put this in ServerScriptService as a Script named "GameApi".
-- Requires: Game Settings > Security > "Allow HTTP Requests" turned on.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local API_URL = "https://ggqsugbtdoetbqzlhujq.supabase.co/functions/v1/game-api"
local GAME_KEY = "PASTE_YOUR_KEY_FROM_THE_ADMIN_PANEL" -- keep this script server-side only
local HEARTBEAT_SECONDS = 30

local serverId = game.JobId ~= "" and game.JobId or "studio"

local function call(payload)
	payload.serverId = serverId
	local ok, res = pcall(function()
		return HttpService:RequestAsync({
			Url = API_URL,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				["x-game-key"] = GAME_KEY,
			},
			Body = HttpService:JSONEncode(payload),
		})
	end)
	if not ok then
		warn("[GameApi] request failed:", res)
		return nil
	end
	local decoded
	pcall(function() decoded = HttpService:JSONDecode(res.Body) end)
	if not res.Success then
		warn("[GameApi] server said:", res.StatusCode, decoded and (decoded.error or decoded.message) or res.Body)
	end
	return decoded
end

local function snapshot()
	local list = {}
	for _, player in Players:GetPlayers() do
		table.insert(list, { userId = player.UserId, username = player.Name })
	end
	return list
end

-- Presence
Players.PlayerAdded:Connect(function(player)
	task.spawn(call, { action = "join", userId = player.UserId, username = player.Name })
end)

Players.PlayerRemoving:Connect(function(player)
	task.spawn(call, { action = "leave", userId = player.UserId })
end)

task.spawn(function()
	while true do
		call({ action = "heartbeat", players = snapshot() })
		task.wait(HEARTBEAT_SECONDS)
	end
end)

game:BindToClose(function()
	call({ action = "heartbeat", players = {} }) -- marks everyone on this server offline
end)

-- Account linking: the client sends the code the player typed after /link
local linkRequest = Instance.new("RemoteEvent")
linkRequest.Name = "LinkRequest"
linkRequest.Parent = ReplicatedStorage

local linkResult = Instance.new("RemoteEvent")
linkResult.Name = "LinkResult"
linkResult.Parent = ReplicatedStorage

local lastTry = {}

linkRequest.OnServerEvent:Connect(function(player, code)
	if typeof(code) ~= "string" or #code < 4 or #code > 12 then
		linkResult:FireClient(player, "Usage: /link CODE (get your code on the website).")
		return
	end
	if lastTry[player] and os.clock() - lastTry[player] < 3 then
		return
	end
	lastTry[player] = os.clock()

	local result = call({
		action = "link",
		code = code,
		userId = player.UserId,
		username = player.Name,
	})
	linkResult:FireClient(player, result and result.message or "Couldn't reach the website. Try again soon.")
end)

Players.PlayerRemoving:Connect(function(player)
	lastTry[player] = nil
end)
