-- ServerScriptService.EduSystem.Handlers.ObstacleController
-- Pengendali terpusat (server-authoritative, tag-based) untuk obstacle dinamis:
-- MovingPlatformObs, RotatingObstacle, DisappearingPlatform, FallingPlatform,
-- SwingingObstacle, MovingWall, ConveyorBelt, TimedLaser.
-- Menggunakan TweenService & task.delay (tanpa Heartbeat/RenderStepped berlebih).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ObstacleController = {}

local initialized = false
local activeTweens = {}   -- [Instance] = Tween
local runningFlags = {}   -- [Instance] = true
local touchDebounce = {}  -- [Instance] = bool

local function stopInstance(inst)
	runningFlags[inst] = nil
	if activeTweens[inst] then
		activeTweens[inst]:Cancel()
		activeTweens[inst] = nil
	end
end

-- 1. MovingPlatformObs & MovingWall (Linear ping-pong via TweenService)
local function setupMoving(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local offset = part:GetAttribute("MoveOffset") or Vector3.new(12, 0, 0)
	local duration = part:GetAttribute("MoveDuration") or 2.5
	local pause = part:GetAttribute("MovePause") or 0.4
	local startCF = part.CFrame
	local endCF = startCF + offset

	task.spawn(function()
		while runningFlags[part] and part.Parent do
			local t1 = TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = endCF })
			activeTweens[part] = t1
			t1:Play()
			t1.Completed:Wait()
			if not runningFlags[part] or not part.Parent then break end
			if pause > 0 then task.wait(pause) end

			local t2 = TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = startCF })
			activeTweens[part] = t2
			t2:Play()
			t2.Completed:Wait()
			if pause > 0 then task.wait(pause) end
		end
	end)
end

-- 2. RotatingObstacle (Continuous smooth 360° server rotation)
local function setupRotating(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local stepTime = part:GetAttribute("StepDuration") or 0.8
	local dmg = part:GetAttribute("Damage") or 25

	if dmg > 0 then
		part.Touched:Connect(function(hit)
			local hum = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				hum:TakeDamage(dmg)
			end
		end)
	end

	task.spawn(function()
		while runningFlags[part] and part.Parent do
			local targetCF = part.CFrame * CFrame.Angles(0, math.rad(120), 0)
			local t = TweenService:Create(part, TweenInfo.new(stepTime, Enum.EasingStyle.Linear), { CFrame = targetCF })
			activeTweens[part] = t
			t:Play()
			t.Completed:Wait()
		end
	end)
end

-- 3. SwingingObstacle (Pendulum swing around Z/X axis)
local function setupSwinging(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local angleDeg = part:GetAttribute("SwingAngle") or 38
	local duration = part:GetAttribute("SwingDuration") or 1.4
	local baseCF = part.CFrame
	local leftCF = baseCF * CFrame.Angles(0, 0, math.rad(-angleDeg))
	local rightCF = baseCF * CFrame.Angles(0, 0, math.rad(angleDeg))

	part.Touched:Connect(function(hit)
		local hum = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum:TakeDamage(20)
		end
	end)

	task.spawn(function()
		part.CFrame = leftCF
		while runningFlags[part] and part.Parent do
			local t1 = TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = rightCF })
			activeTweens[part] = t1
			t1:Play()
			t1.Completed:Wait()
			if not runningFlags[part] or not part.Parent then break end
			local t2 = TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = leftCF })
			activeTweens[part] = t2
			t2:Play()
			t2.Completed:Wait()
		end
	end)
end

-- 4. DisappearingPlatform (Touch -> fade -> disable collision -> respawn)
local function setupDisappearing(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local fadeTime = part:GetAttribute("FadeTime") or 0.9
	local respawnTime = part:GetAttribute("RespawnTime") or 2.8
	local origTrans = part.Transparency

	part.Touched:Connect(function(hit)
		if touchDebounce[part] then return end
		local char = hit and hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		if not player then return end

		touchDebounce[part] = true
		local tOut = TweenService:Create(part, TweenInfo.new(fadeTime), { Transparency = 0.85 })
		tOut:Play()
		tOut.Completed:Wait()
		if part.Parent then
			part.CanCollide = false
			part.Transparency = 1
		end
		task.wait(respawnTime)
		if part.Parent then
			part.CanCollide = true
			part.Transparency = origTrans
		end
		touchDebounce[part] = nil
	end)
end

-- 5. FallingPlatform (Touch -> brief warning -> drop -> return)
local function setupFalling(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local origCF = part.CFrame
	local delayDrop = part:GetAttribute("DropDelay") or 0.65
	local respawnTime = part:GetAttribute("RespawnTime") or 3.0

	part.Touched:Connect(function(hit)
		if touchDebounce[part] then return end
		local char = hit and hit.Parent
		local player = char and Players:GetPlayerFromCharacter(char)
		if not player then return end

		touchDebounce[part] = true
		task.wait(delayDrop)
		if part.Parent then
			local tDrop = TweenService:Create(part, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = origCF - Vector3.new(0, 26, 0),
				Transparency = 0.8,
			})
			tDrop:Play()
			tDrop.Completed:Wait()
			if part.Parent then part.CanCollide = false end
		end
		task.wait(respawnTime)
		if part.Parent then
			part.CFrame = origCF
			part.Transparency = 0
			part.CanCollide = true
		end
		touchDebounce[part] = nil
	end)
end

-- 6. ConveyorBelt (Surface velocity)
local function setupConveyor(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	local speed = part:GetAttribute("ConveyorSpeed") or 18
	local dir = part:GetAttribute("ConveyorDir") or Vector3.new(0, 0, -1)
	part.AssemblyLinearVelocity = dir.Unit * speed
end

-- 7. TimedLaser (Timed active / safe interval)
local function setupLaser(part)
	if not part:IsA("BasePart") or runningFlags[part] then return end
	runningFlags[part] = true
	part:SetAttribute("NoSafePoint", true)

	local onTime = part:GetAttribute("ActiveTime") or 1.6
	local offTime = part:GetAttribute("SafeTime") or 1.6
	local isActive = true

	part.Touched:Connect(function(hit)
		if not isActive then return end
		local hum = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum.Health = 0
		end
	end)

	task.spawn(function()
		while runningFlags[part] and part.Parent do
			isActive = true
			part.Transparency = 0.1
			task.wait(onTime)
			if not runningFlags[part] or not part.Parent then break end
			isActive = false
			part.Transparency = 0.85
			task.wait(offTime)
		end
	end)
end

local TAG_HANDLERS = {
	MovingPlatformObs = setupMoving,
	MovingWall = setupMoving,
	RotatingObstacle = setupRotating,
	SwingingObstacle = setupSwinging,
	DisappearingPlatform = setupDisappearing,
	FallingPlatform = setupFalling,
	ConveyorBelt = setupConveyor,
	TimedLaser = setupLaser,
}

function ObstacleController.init()
	if initialized then return end
	initialized = true

	for tag, fn in pairs(TAG_HANDLERS) do
		CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(stopInstance)
		for _, inst in ipairs(CollectionService:GetTagged(tag)) do
			fn(inst)
		end
	end
end

return ObstacleController
