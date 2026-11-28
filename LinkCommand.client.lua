-- Put this in StarterPlayer > StarterPlayerScripts as a LocalScript named "LinkCommand".
-- Adds the /link chat command (works with the current TextChatService chat).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local linkRequest = ReplicatedStorage:WaitForChild("LinkRequest")
local linkResult = ReplicatedStorage:WaitForChild("LinkResult")

local function say(message)
	local channel = TextChatService:FindFirstChild("TextChannels")
		and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
	if channel then
		channel:DisplaySystemMessage(message)
	end
end

local command = Instance.new("TextChatCommand")
command.Name = "LinkCommand"
command.PrimaryAlias = "/link"
command.Parent = TextChatService

command.Triggered:Connect(function(_, text)
	local code = string.match(text, "^%s*/link%s+(%S+)")
	if not code then
		say("Usage: /link CODE (get your code on the website).")
		return
	end
	linkRequest:FireServer(code)
end)

linkResult.OnClientEvent:Connect(say)
