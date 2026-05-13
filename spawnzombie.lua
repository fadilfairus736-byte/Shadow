--[[
AMBATUKAM ADMIN MENU - SURVIVE THE APOCALYPSE
Fitur: Fly, Player List, Spawn Zombie (dengan AI asli), Jumlah zombie bisa diatur
]]

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local workspace = game:GetService("Workspace")
local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")

-- Variabel fly
local flying = false
local flySpeed = 50
local bodyVelocity = nil

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AmbatukamAdmin"
screenGui.Parent = player.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 420, 0, 520)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 3
mainFrame.BorderColor3 = Color3.fromRGB(255, 50, 50)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Title bar
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.Position = UDim2.new(0, 0, 0, 0)
title.Text = " AMBATUKAM ADMIN MENU "
title.TextColor3 = Color3.fromRGB(255, 50, 50)
title.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = mainFrame

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
closeBtn.Font = Enum.Font.Bold
closeBtn.TextSize = 18
closeBtn.Parent = mainFrame
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    if flying then
        flying = false
        if bodyVelocity then bodyVelocity:Destroy() end
    end
end)

-- ========== FITUR FLY ==========
local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(0.3, 0, 0, 40)
flyBtn.Position = UDim2.new(0.05, 0, 0, 55)
flyBtn.Text = " FLY: OFF"
flyBtn.TextColor3 = Color3.fromRGB(255,255,255)
flyBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 16
flyBtn.Parent = mainFrame

local function startFly()
    if not player.Character then return end
    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.Velocity = Vector3.new(0,0,0)
    bodyVelocity.Parent = humanoidRootPart
    
    local flyConnection
    flyConnection = game:GetService("RunService").RenderStepped:Connect(function()
        if not flying or not bodyVelocity or not bodyVelocity.Parent then
            if flyConnection then flyConnection:Disconnect() end
            return
        end
        local moveDirection = Vector3.new(
            (mouse.X - (workspace.CurrentCamera.ViewportSize.X / 2)) / (workspace.CurrentCamera.ViewportSize.X / 2),
            (mouse.Y - (workspace.CurrentCamera.ViewportSize.Y / 2)) / (workspace.CurrentCamera.ViewportSize.Y / 2),
            0
        )
        local cameraCFrame = workspace.CurrentCamera.CFrame
        local forward = cameraCFrame.LookVector
        local right = cameraCFrame.RightVector
        local up = cameraCFrame.UpVector
        
        local vel = Vector3.new(0,0,0)
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W) then vel = vel + forward end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.S) then vel = vel - forward end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D) then vel = vel + right end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A) then vel = vel - right end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then vel = vel + up end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - up end
        
        if vel.Magnitude > 0 then
            vel = vel.Unit * flySpeed
        end
        bodyVelocity.Velocity = vel
    end)
end

flyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    if flying then
        flyBtn.Text = " FLY: ON"
        flyBtn.BackgroundColor3 = Color3.fromRGB(0,150,0)
        startFly()
    else
        flyBtn.Text = " FLY: OFF"
        flyBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)
        if bodyVelocity then bodyVelocity:Destroy() end
    end
end)

-- ========== PLAYER LIST ==========
local playerFrame = Instance.new("ScrollingFrame")
playerFrame.Size = UDim2.new(0.9, 0, 0, 200)
playerFrame.Position = UDim2.new(0.05, 0, 0, 110)
playerFrame.BackgroundColor3 = Color3.fromRGB(30,30,40)
playerFrame.BorderSizePixel = 1
playerFrame.BorderColor3 = Color3.fromRGB(150,0,0)
playerFrame.Parent = mainFrame

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Parent = playerFrame
playerListLayout.Padding = UDim.new(0, 5)

-- Status label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 30)
statusLabel.Position = UDim2.new(0.05, 0, 0, 320)
statusLabel.Text = "Pilih target player..."
statusLabel.TextColor3 = Color3.fromRGB(255,200,100)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.SourceSans
statusLabel.TextSize = 14
statusLabel.Parent = mainFrame

-- Jumlah zombie
local jumlahBox = Instance.new("TextBox")
jumlahBox.Size = UDim2.new(0.4, 0, 0, 40)
jumlahBox.Position = UDim2.new(0.05, 0, 0, 360)
jumlahBox.PlaceholderText = "Jumlah Zombie"
jumlahBox.Text = "3"
jumlahBox.BackgroundColor3 = Color3.fromRGB(50,50,70)
jumlahBox.TextColor3 = Color3.fromRGB(255,255,255)
jumlahBox.Font = Enum.Font.SourceSans
jumlahBox.TextSize = 16
jumlahBox.Parent = mainFrame

local jumlahLabel = Instance.new("TextLabel")
jumlahLabel.Size = UDim2.new(0.4, 0, 0, 40)
jumlahLabel.Position = UDim2.new(0.55, 0, 0, 360)
jumlahLabel.Text = "Jumlah: 3"
jumlahLabel.TextColor3 = Color3.fromRGB(100,255,100)
jumlahLabel.BackgroundTransparency = 1
jumlahLabel.Font = Enum.Font.SourceSansBold
jumlahLabel.TextSize = 14
jumlahLabel.Parent = mainFrame

jumlahBox:GetPropertyChangedSignal("Text"):Connect(function()
    local num = tonumber(jumlahBox.Text)
    if num and num > 0 and num <= 50 then
        jumlahLabel.Text = "Jumlah: " .. num
    else
        jumlahBox.Text = "3"
    end
end)

-- Tombol spawn
local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(0.8, 0, 0, 50)
spawnBtn.Position = UDim2.new(0.1, 0, 0, 420)
spawnBtn.Text = " SPAWN ZOMBIE "
spawnBtn.TextColor3 = Color3.fromRGB(255,255,255)
spawnBtn.BackgroundColor3 = Color3.fromRGB(200,50,50)
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextSize = 18
spawnBtn.Parent = mainFrame

local statusResult = Instance.new("TextLabel")
statusResult.Size = UDim2.new(0.9, 0, 0, 40)
statusResult.Position = UDim2.new(0.05, 0, 0, 480)
statusResult.Text = "Ready"
statusResult.TextColor3 = Color3.fromRGB(200,200,200)
statusResult.BackgroundColor3 = Color3.fromRGB(0,0,0)
statusResult.BackgroundTransparency = 0.5
statusResult.Font = Enum.Font.SourceSans
statusResult.TextSize = 12
statusResult.Parent = mainFrame

-- Variabel target
local selectedTarget = nil

-- Fungsi refresh daftar player
local function refreshPlayerList()
    for _, child in pairs(playerFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    for _, p in pairs(players:GetPlayers()) do
        if p ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 35)
            btn.Text = " " .. p.Name
            if selectedTarget == p then
                btn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            else
                btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            end
            btn.TextColor3 = Color3.fromRGB(255,255,255)
            btn.Font = Enum.Font.SourceSans
            btn.TextSize = 14
            btn.Parent = playerFrame
            
            btn.MouseButton1Click:Connect(function()
                selectedTarget = p
                statusLabel.Text = " Target: " .. p.Name
                refreshPlayerList()
            end)
        end
    end
    
    local canvasHeight = playerListLayout.AbsoluteContentSize.Y
    playerFrame.CanvasSize = UDim2.new(0, 0, 0, canvasHeight + 10)
end

-- Fungsi mencari model zombie asli dari game
local function getOriginalZombieModel()
    local searchLocations = {workspace, replicatedStorage, game:GetService("ServerStorage")}
    for _, loc in pairs(searchLocations) do
        for _, child in pairs(loc:GetChildren()) do
            if child:IsA("Model") and (child.Name:lower():find("zombie") or child.Name:lower():find("zomb")) then
                return child
            end
        end
    end
    -- Fallback: cari dari descendant
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and (v.Name:lower():find("zomb") or (v:FindFirstChild("Humanoid") and v.Humanoid.Name:lower():find("zomb"))) then
            return v
        end
    end
    return nil
end

-- Fungsi spawn zombie (clone asli) ke target
local function spawnZombieToTarget(target, jumlah)
    if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then
        statusResult.Text = " Target tidak valid atau mati!"
        return false
    end
    
    local zombieTemplate = getOriginalZombieModel()
    if not zombieTemplate then
        statusResult.Text = " Gagal menemukan model zombie asli!"
        return false
    end
    
    local targetPos = target.Character.HumanoidRootPart.Position
    local spawned = 0
    
    for i = 1, jumlah do
        local newZombie = zombieTemplate:Clone()
        newZombie.Parent = workspace
        
        -- Teleport ke sekitar target (radius 5-12 stud)
        local offset = Vector3.new(math.random(-12, 12), 0, math.random(-12, 12))
        local spawnPos = targetPos + offset
        
        if newZombie:FindFirstChild("HumanoidRootPart") then
            newZombie.HumanoidRootPart.CFrame = CFrame.new(spawnPos)
        else
            local primary = newZombie:FindFirstChildWhichIsA("BasePart")
            if primary then
                newZombie:SetPrimaryPartCFrame(CFrame.new(spawnPos))
            end
        end
        
        -- Biarkan AI asli game yang menyerang, kita hanya pastikan zombie agresif
        local humanoid = newZombie:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 25 -- percepat sedikit
            humanoid.JumpPower = 0
        end
        
        spawned = spawned + 1
        wait(0.2)
    end
    
    statusResult.Text = string.format(" %d zombie muncul dan menyerang %s!", spawned, target.Name)
    return true
end

-- Event tombol spawn
spawnBtn.MouseButton1Click:Connect(function()
    if not selectedTarget then
        statusResult.Text = " Pilih target player terlebih dahulu!"
        return
    end
    
    local jumlah = tonumber(jumlahBox.Text)
    if not jumlah or jumlah < 1 then jumlah = 1 end
    if jumlah > 30 then jumlah = 30 end
    
    statusResult.Text = " Memunculkan " .. jumlah .. " zombie ke " .. selectedTarget.Name .. "..."
    spawnZombieToTarget(selectedTarget, jumlah)
end)

-- Hotkey P untuk spawn cepat
local contextAction = game:GetService("ContextActionService")
contextAction:BindAction("SpawnZombieP", function()
    if selectedTarget then
        local j = tonumber(jumlahBox.Text) or 3
        spawnZombieToTarget(selectedTarget, j)
    else
        statusResult.Text = " Tekan P: Belum pilih target!"
    end
end, false, Enum.KeyCode.P)

-- Refresh player list setiap 3 detik
refreshPlayerList()
spawn(function()
    while screenGui and screenGui.Parent do
        wait(3)
        refreshPlayerList()
    end
end)

statusResult.Text = " Script berjalan! Pilih target, atur jumlah, klik SPAWN atau tekan P."