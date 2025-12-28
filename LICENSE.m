--====================================================
-- RAYFIELD
--====================================================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Aim Lock Tunado",
    LoadingTitle = "Aim System",
    LoadingSubtitle = "by You",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "AimConfig",
        FileName = "AimLock"
    },
    Discord = { Enabled = false },
    KeySystem = false
})

local Tab = Window:CreateTab("🎯 Aim", 4483362458)

--====================================================
-- SERVIÇOS
--====================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

--====================================================
-- CONFIG
--====================================================
local LOCK_PART = "Head"
local MAX_DISTANCE = 300

local SWITCH_DELAY = 6      -- troca normal
local KILL_SWITCH_DELAY = 1 -- troca após kill

local aimbotEnabled = false
local currentTarget = nil
local lockStartTime = 0
local waitingKillSwitch = false

--====================================================
-- FUNÇÃO: ACHAR ALVO
--====================================================
local function getClosestTarget()
    local closest, shortest = nil, MAX_DISTANCE

    for _, model in pairs(workspace:GetChildren()) do
        if model:IsA("Model")
        and model ~= player.Character
        and model:FindFirstChild("Humanoid")
        and model:FindFirstChild("HumanoidRootPart")
        and model.Humanoid.Health > 0 then

            local dist = (camera.CFrame.Position - model.HumanoidRootPart.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closest = model
            end
        end
    end

    return closest
end

--====================================================
-- PAINEL (RAYFIELD)
--====================================================
Tab:CreateToggle({
    Name = "Aim Lock",
    CurrentValue = false,
    Flag = "AimLock",
    Callback = function(Value)
        aimbotEnabled = Value
        currentTarget = nil
        waitingKillSwitch = false
    end,
})

Tab:CreateSlider({
    Name = "Tempo troca normal (seg)",
    Range = {2, 10},
    Increment = 1,
    CurrentValue = 6,
    Flag = "SwitchDelay",
    Callback = function(Value)
        SWITCH_DELAY = Value
    end,
})

Tab:CreateSlider({
    Name = "Tempo troca após kill (seg)",
    Range = {0, 3},
    Increment = 0.5,
    CurrentValue = 1,
    Flag = "KillDelay",
    Callback = function(Value)
        KILL_SWITCH_DELAY = Value
    end,
})

--====================================================
-- DETECTAR DISPARO
--====================================================
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe or not aimbotEnabled then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if currentTarget and currentTarget:FindFirstChild("Humanoid") then
            task.delay(0.1, function()
                if currentTarget
                and currentTarget:FindFirstChild("Humanoid")
                and currentTarget.Humanoid.Health <= 0 then
                    waitingKillSwitch = true
                    lockStartTime = tick()
                end
            end)
        end
    end
end)

--====================================================
-- LOOP PRINCIPAL
--====================================================
RunService.RenderStepped:Connect(function()
    if not aimbotEnabled then
        currentTarget = nil
        return
    end

    -- Alvo atual
    if currentTarget then
        local humanoid = currentTarget:FindFirstChild("Humanoid")

        -- Morreu
        if humanoid and humanoid.Health <= 0 then
            if waitingKillSwitch and tick() - lockStartTime >= KILL_SWITCH_DELAY then
                currentTarget = nil
                waitingKillSwitch = false
            end
            return
        end

        -- Troca normal
        if tick() - lockStartTime >= SWITCH_DELAY then
            currentTarget = nil
            return
        end
    end

    -- Novo alvo
    if not currentTarget then
        currentTarget = getClosestTarget()
        if currentTarget then
            lockStartTime = tick()
        end
        return
    end

    -- Travar câmera
    local part = currentTarget:FindFirstChild(LOCK_PART)
    if part then
        camera.CFrame = CFrame.new(camera.CFrame.Position, part.Position)
    end
end)
