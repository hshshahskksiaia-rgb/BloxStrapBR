-- BloxStrapBR Mobile Competitive v3.0
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Config = {
    MaxFPS = 60,
    AFKFPS = 15,
    AFKTime = 60,
    CullDistance = 220,
    DisableShadows = true,
    DisablePostFX = true,
    KillAllParticles = true,
    KillAttackEffects = true,
    HideOtherPlayers = true,
    HideFoliage = true,
    GCInterval = 30,
}

local function readPreset()
    if not readfile or not isfile then return nil end
    local p = "/sdcard/BloxStrapBR/preset.txt"
    if not isfile(p) then return nil end
    local name = readfile(p)
    if not name or name == "" then return nil end
    name = string.gsub(name, "%s+", "")
    if name == "Low-End" then
        Config.CullDistance = 160
        Config.MaxFPS = 45
    elseif name == "Unbannable" then
        Config.CullDistance = 280
        Config.MaxFPS = 60
    end
    return name
end

local presetName = readPreset()

local function applyLighting()
    pcall(function()
        if Lighting.Technology ~= Enum.Technology.Voxel then
            Lighting.Technology = Enum.Technology.Voxel
        end
        if Config.DisableShadows then
            Lighting.GlobalShadows = false
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.Brightness = 1
            Lighting.ClockTime = 14.5
        end
        if Config.DisablePostFX then
            for _, v in ipairs(Lighting:GetDescendants()) do
                if v:IsA("PostEffect") then
                    pcall(function() v.Enabled = false end)
                end
            end
        end
    end)
end

local EFFECT_CLASSES = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
    Explosion = true,
    Highlight = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true,
}

local function killEffect(inst)
    pcall(function()
        if inst:IsA("ParticleEmitter") then inst.Enabled = false; inst.Rate = 0 end
        if inst:IsA("Trail") then inst.Enabled = false end
        if inst:IsA("Beam") then inst.Enabled = false end
        if inst:IsA("Smoke") then inst.Enabled = false end
        if inst:IsA("Fire") then inst.Enabled = false end
        if inst:IsA("Sparkles") then inst.Enabled = false end
        if inst:IsA("Explosion") then inst.Visible = false end
        if inst:IsA("Highlight") then inst.Enabled = false end
        if inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then inst.Enabled = false end
    end)
end

local function killAllParticlesNow()
    task.spawn(function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if EFFECT_CLASSES[v.ClassName] then killEffect(v) end
            if Config.HideFoliage and v:IsA("Terrain") and v.Name == "Grass" then
                pcall(function() v:Destroy() end)
            end
        end
    end)
end

local function watchNewEffects()
    Workspace.DescendantAdded:Connect(function(inst)
        if not Config.KillAllParticles then return end
        if EFFECT_CLASSES[inst.ClassName] then killEffect(inst) end
    end)
end

local ATTACK_FOLDERS = {
    "Effects", "Effect", "VFX", "Visuals", "Skills", "Attacks",
    "Fruits", "FruitEffects", "Particles", "Trails", "Beams"
}

local function killAttackEffects()
    if not Config.KillAttackEffects then return end
    task.spawn(function()
        for _, desc in ipairs(Workspace:GetDescendants()) do
            if desc:IsA("Folder") or desc:IsA("Model") or desc:IsA("Part") then
                local name = desc.Name:lower()
                for _, key in ipairs(ATTACK_FOLDERS) do
                    if name:find(key:lower()) then
                        pcall(function()
                            for _, child in ipairs(desc:GetDescendants()) do
                                if EFFECT_CLASSES[child.ClassName] then killEffect(child) end
                            end
                        end)
                    end
                end
            end
        end
    end)
end

local function cullCharacters()
    if not Config.HideOtherPlayers then return end
    task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and Camera then
                    local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                    pcall(function()
                        if dist > Config.CullDistance then p.Character.Parent = nil
                        else p.Character.Parent = Workspace end
                    end)
                end
            end
        end
    end)
end

local function applyPhysicsAndFPS()
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Workspace, "PhysicsEnvironmentalThrottle", Enum.EnviromentalPhysicsThrottle.Skip)
        end
    end)
    pcall(function() if setfpscap then setfpscap(Config.MaxFPS) end end)
end

local function startGC()
    task.spawn(function()
        while true do
            task.wait(Config.GCInterval)
            collectgarbage("collect")
        end
    end)
end

local function startAFKCheck()
    local lastMove = tick()
    task.spawn(function()
        while true do
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hrp.Velocity.Magnitude < 1 then
                    if tick() - lastMove > Config.AFKTime then
                        pcall(function() if setfpscap then setfpscap(Config.AFKFPS) end end)
                    end
                else
                    lastMove = tick()
                    pcall(function() if setfpscap then setfpscap(Config.MaxFPS) end end)
                end
            end
            task.wait(5)
        end
    end)
end

local function buildUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloxStrapBR_Mobile_v3"
    gui.ResetOnSpawn = false
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 460)
    frame.Position = UDim2.new(0.5, -160, 0.5, -230)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = Color3.fromRGB(124, 77, 255)
    title.Text = "BloxStrapBR Mobile v3"
    title.TextColor3 = Color3.new(1,1,1)
    title.TextSize = 16
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 40, 0, 40)
    close.Position = UDim2.new(1, -40, 0, 0)
    close.Text = "X"
    close.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    close.TextColor3 = Color3.new(1,1,1)
    close.Parent = frame

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -40)
    scroll.Position = UDim2.new(0, 0, 0, 40)
    scroll.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    scroll.ScrollBarThickness = 6
    scroll.CanvasSize = UDim2.new(0, 0, 0, 700)
    scroll.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 40)
    status.Position = UDim2.new(0, 10, 0, 10)
    status.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    status.Text = "Preset: " .. (presetName or "Padrão") .. " | FPS: --"
    status.TextColor3 = Color3.fromRGB(0, 229, 255)
    status.Font = Enum.Font.GothamMedium
    status.TextSize = 13
    status.Parent = scroll

    local function addButton(label, callback, y)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -20, 0, 36)
        b.Position = UDim2.new(0, 10, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        b.Text = label
        b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 14
        b.Parent = scroll
        b.MouseButton1Click:Connect(callback)
    end

    addButton("Aplicar Tudo (Ultra Mobile)", function()
        applyLighting()
        killAllParticlesNow()
        killAttackEffects()
        cullCharacters()
        applyPhysicsAndFPS()
    end, 60)

    addButton("Limpar Memória (GC)", function()
        collectgarbage("collect")
    end, 104)

    addButton("Alternar Sombras", function()
        Config.DisableShadows = not Config.DisableShadows
        applyLighting()
    end, 148)

    addButton("Alternar Partículas/VFX", function()
        Config.KillAllParticles = not Config.KillAllParticles
        if Config.KillAllParticles then killAllParticlesNow() end
    end, 192)

    addButton("Alternar Efeitos de Ataque", function()
        Config.KillAttackEffects = not Config.KillAttackEffects
        if Config.KillAttackEffects then killAttackEffects() end
    end, 236)

    addButton("Alternar Culling de Jogadores", function()
        Config.HideOtherPlayers = not Config.HideOtherPlayers
        if not Config.HideOtherPlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    pcall(function() p.Character.Parent = Workspace end)
                end
            end
        else
            cullCharacters()
        end
    end, 280)

    close.MouseButton1Click:Connect(function() frame.Visible = false end)

    local open = Instance.new("TextButton")
    open.Size = UDim2.new(0, 48, 0, 48)
    open.Position = UDim2.new(0, 16, 0, 16)
    open.BackgroundColor3 = Color3.fromRGB(124, 77, 255)
    open.Text = "B"
    open.TextColor3 = Color3.new(1,1,1)
    open.Font = Enum.Font.GothamBold
    open.Parent = gui
    open.MouseButton1Click:Connect(function() frame.Visible = not frame.Visible end)

    task.spawn(function()
        while true do
            local fps = 0
            pcall(function() fps = math.floor(1 / RunService.RenderStepped:Wait()) end)
            status.Text = string.format("Preset: %s | FPS: %d", presetName or "Padrão", fps)
            task.wait(1)
        end
    end)
end

buildUI()
watchNewEffects()
killAllParticlesNow()
killAttackEffects()
applyLighting()
applyPhysicsAndFPS()
startGC()
startAFKCheck()
cullCharacters()

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    killAllParticlesNow()
    killAttackEffects()
    applyPhysicsAndFPS()
end)
