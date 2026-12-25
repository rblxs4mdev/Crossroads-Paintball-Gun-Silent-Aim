local replicatedStorage = game:GetService("ReplicatedStorage")
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local lplr = playersService.LocalPlayer
local mouse = lplr:GetMouse()
local gameCamera = workspace.CurrentCamera
local store, silentAim = {}, {}

local function getCursorNearest()
	local nearest, shortest = nil, math.huge
	for _, plr in playersService:GetPlayers() do
		local root = plr ~= lplr and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character:FindFirstChild("Humanoid").Health > 0 and plr.Character:FindFirstChild("HumanoidRootPart") -- meh
		if root then
			local pos, onScreen = workspace.CurrentCamera:WorldToScreenPoint(root.Position)
			local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
			if onScreen and dist < shortest then
				nearest, shortest = plr, dist
			end
		end
	end
	return nearest, shortest
end

store = {
    input = lplr.BrickBattleInputContext,
    mouseBinding = lplr.BrickBattleInputContext.Target.MouseBinding,
}

silentAim = {
    focusOn = function(instance, dist)
        dist = dist or 0
        local state = lplr:GetCameraState()
        local char = lplr.Character
        local head = char and char:FindFirstChild("Head")
        local origin = head and head.Position or state.CFrame.Position
        local targetPos = instance.Position
        local targetVel = instance.AssemblyLinearVelocity or instance.Velocity or Vector3.new()
        local g, spawnFwd, speed = workspace.Gravity, 5, 85
        local camCF = state.CFrame
        local camPos = camCF.Position
        local rayDir = (targetPos - camPos).Unit
        local t = (targetPos - origin).Magnitude / speed
        for _ = 1, 12 do
        local P = targetPos + targetVel * t
        local d = math.max((P - camPos).Magnitude, 1)
        local v = camPos + rayDir * d
        local unit = (v - origin)
        unit = unit.Magnitude > 1e-3 and unit.Unit or rayDir
        local spawn = origin + unit * spawnFwd
        local rel = v - spawn
        local dh = Vector3.new(rel.X, 0, rel.Z).Magnitude
        local v2 = 52200625 - g * (g * dh * dh + rel.Y * 2 * 7225)
        local ang
        if v2 > 0 then
        local v4 = math.sqrt(v2)
        local v5 = g * dh
        ang = math.min(math.atan((v4 + 7225) / v5), math.atan((7225 - v4) / v5))
        else
        ang = 0.7853981633974483
        end
        local flat = dh > 1e-3 and Vector3.new(rel.X, 0, rel.Z) / dh or rayDir
        local vel = flat * math.cos(ang) * speed + Vector3.new(0, 1, 0) * math.sin(ang) * speed
        local vh = Vector3.new(vel.X, 0, vel.Z).Magnitude
        t = vh > 1e-3 and (dh / vh) or 0.001
        local land = spawn + vel * t + Vector3.new(0, -0.5 * g * t * t, 0)
        local corr = P - land
        if corr.Magnitude > 1e-4 then
        local newDir = (v + corr - camPos)
        rayDir = (rayDir + (newDir.Unit - rayDir) * 0.5).Unit
        end
        end
        local d = math.max((targetPos - camPos).Magnitude, 1)
        local rel2 = camCF:PointToObjectSpace(camPos + rayDir * d)
        if rel2.Z >= 0 then return nil end
        local size = state.ViewportSize
        local scale = size.Y / 2 / math.tan(math.rad(state.FieldOfView) / 2) / -rel2.Z
        store.mouseBinding.Type = Enum.InputBindingType.Scriptable
        store.mouseBinding:Fire(size / 2 + Vector2.new(rel2.X, -rel2.Y) * scale)
    end
}

if shared.silentAimConnection then
    shared.silentAimConnection:Disconnect()
    shared.silentAimConnection = nil
end

shared.silentAimConnection = runService.RenderStepped:Connect(function()
    local entity, dist = getCursorNearest()
    if entity then
        silentAim.focusOn(entity.Character.HumanoidRootPart, dist)
    end
end)
