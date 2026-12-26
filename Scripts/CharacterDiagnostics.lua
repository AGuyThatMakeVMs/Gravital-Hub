-- Gravital Hub | Character Diagnostics
-- Keyless, read-only utility. Does not modify the character or game.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

if not player then
    warn("[Gravital] LocalPlayer is unavailable.")
    return
end

local function inspectCharacter()
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    print("========== GRAVITAL | CHARACTER DIAGNOSTICS ==========")
    print("Player: " .. player.DisplayName .. " (@" .. player.Name .. ")")
    print("UserId: " .. tostring(player.UserId))
    print("PlaceId: " .. tostring(game.PlaceId))
    print("JobId: " .. (game.JobId ~= "" and game.JobId or "Studio / unavailable"))

    if humanoid then
        print("Rig: " .. humanoid.RigType.Name)
        print("Health: " .. tostring(math.floor(humanoid.Health * 10) / 10)
            .. " / " .. tostring(humanoid.MaxHealth))
        print("WalkSpeed: " .. tostring(humanoid.WalkSpeed))
        print("JumpPower: " .. tostring(humanoid.JumpPower))
        print("HipHeight: " .. tostring(humanoid.HipHeight))
    else
        warn("[Gravital] Humanoid not found.")
    end

    if root then
        local p = root.Position
        print(string.format("Position: X %.1f | Y %.1f | Z %.1f", p.X, p.Y, p.Z))
    else
        warn("[Gravital] HumanoidRootPart not found.")
    end

    print("======================================================")
    print("[Gravital] Diagnostics completed. No game settings were changed.")
end

local ok, err = pcall(inspectCharacter)
if not ok then
    warn("[Gravital] Diagnostics failed: " .. tostring(err))
end
