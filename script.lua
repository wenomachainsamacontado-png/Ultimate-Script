local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
repeat task.wait() until player:FindFirstChild("PlayerGui")

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "UltimateScript"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,380,0,300)
frame.Position = UDim2.new(0,20,0,200)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.BackgroundColor3 = Color3.fromRGB(45,45,45)
title.Text = "ULTIMATE SCRIPT"
title.TextColor3 = Color3.new(1,1,1)

-- Tabs
local tabNames = {"MOV","VISUAL","ESP","MISC"}
local tabFrames = {}

for i,name in ipairs(tabNames) do
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1/#tabNames,0,0,30)
    btn.Position = UDim2.new((i-1)/#tabNames,0,1,-30)
    btn.Text = name
    Instance.new("UICorner", btn)

    local f = Instance.new("Frame", frame)
    f.Size = UDim2.new(1,0,1,-60)
    f.Position = UDim2.new(0,0,0,30)
    f.BackgroundTransparency = 1
    f.Visible = (i==1)

    tabFrames[name] = f

    btn.MouseButton1Click:Connect(function()
        for _,fr in pairs(tabFrames) do fr.Visible=false end
        f.Visible=true
    end)
end

-- ===== SLIDER BASE =====
local function createSlider(parent, text, min, max, default, pos, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(0.9,0,0,50)
    frame.Position = pos
    frame.BackgroundTransparency = 1

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1,0,0.4,0)
    label.BackgroundTransparency = 1
    label.Text = text..": "..default
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true

    local bar = Instance.new("Frame", frame)
    bar.Size = UDim2.new(1,0,0.3,0)
    bar.Position = UDim2.new(0,0,0.6,0)
    bar.BackgroundColor3 = Color3.fromRGB(60,60,60)
    Instance.new("UICorner", bar)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(0,170,255)
    Instance.new("UICorner", fill)

    local dragging = false

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    bar.InputEnded:Connect(function()
        dragging = false
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging then
            local percent = math.clamp((i.Position.X - bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
            fill.Size = UDim2.new(percent,0,1,0)
            local val = math.floor(min + (max-min)*percent)
            label.Text = text..": "..val
            callback(val)
        end
    end)

    callback(default)
end

-- ===== MOV =====
local mov = tabFrames["MOV"]

local function makeBtn(parent,text,pos)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0.45,0,0,40)
    b.Position = pos
    b.Text = text
    Instance.new("UICorner", b)
    return b
end

local flyBtn = makeBtn(mov,"VOAR: OFF",UDim2.new(0.05,0,0.1,0))
local spinBtn = makeBtn(mov,"SPIN",UDim2.new(0.5,0,0.1,0))

local flying=false
local flyForce
local flySpeed=60

createSlider(mov,"FLY SPEED",20,200,60,UDim2.new(0.05,0,0.55,0),function(v)
    flySpeed=v
end)

createSlider(mov,"WALK SPEED",10,100,16,UDim2.new(0.05,0,0.7,0),function(v)
    if player.Character then
        player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed=v
    end
end)

createSlider(mov,"JUMP POWER",30,150,50,UDim2.new(0.05,0,0.85,0),function(v)
    if player.Character then
        player.Character:FindFirstChildOfClass("Humanoid").JumpPower=v
    end
end)

flyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    flyBtn.Text = flying and "VOAR: ON" or "VOAR: OFF"

    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    if flying then
        flyForce = Instance.new("BodyVelocity", hrp)
        flyForce.MaxForce = Vector3.new(1e9,1e9,1e9)

        task.spawn(function()
            while flying do
                task.wait()
                if flyForce then
                    flyForce.Velocity = workspace.CurrentCamera.CFrame.LookVector * flySpeed
                end
            end
        end)
    else
        if flyForce then flyForce:Destroy() flyForce=nil end
    end
end)

spinBtn.MouseButton1Click:Connect(function()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(1e9,1e9,1e9)
    bv.Velocity = workspace.CurrentCamera.CFrame.LookVector * 100

    local bav = Instance.new("BodyAngularVelocity", hrp)
    bav.MaxTorque = Vector3.new(1e9,1e9,1e9)
    bav.AngularVelocity = Vector3.new(10,0,0)

    task.wait(1)
    bv:Destroy()
    bav:Destroy()
end)

-- ===== VISUAL =====
local vis = tabFrames["VISUAL"]

local function toggleBtn(parent,text,pos,callback)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0.9,0,0,40)
    b.Position = pos
    b.Text = text..": OFF"
    Instance.new("UICorner", b)

    local state=false
    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = text..": "..(state and "ON" or "OFF")
        callback(state)
    end)
end

toggleBtn(vis,"XRAY",UDim2.new(0.05,0,0.1,0),function(v)
    for _,p in pairs(workspace:GetDescendants()) do
        if p:IsA("BasePart") then
            p.Transparency = v and 0.5 or 0
        end
    end
end)

toggleBtn(vis,"BRILHO",UDim2.new(0.05,0,0.3,0),function(v)
    Lighting.Brightness = v and 6 or 1
    Lighting.Ambient = v and Color3.new(1,1,1) or Color3.new(0.5,0.5,0.5)
end)

toggleBtn(vis,"NO FOG",UDim2.new(0.05,0,0.5,0),function(v)
    Lighting.FogEnd = v and 1e6 or 1000
end)

-- ===== ESP =====
local espFrame = tabFrames["ESP"]

local esp=false
local line=false
local nametag=false

local highlights={}
local beams={}
local tags={}

local function clearAll()
    for _,h in pairs(highlights) do if h then h:Destroy() end end
    highlights={}
    for _,b in pairs(beams) do
        if b.beam then b.beam:Destroy() end
        if b.a0 then b.a0:Destroy() end
        if b.a1 then b.a1:Destroy() end
    end
    beams={}
    for _,t in pairs(tags) do if t then t:Destroy() end end
    tags={}
end

local function updateESP()
    clearAll()

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local char = plr.Character

            if esp then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(0,255,255)
                hl.FillTransparency = 0.5
                hl.Parent = char
                table.insert(highlights, hl)
            end

            if line and player.Character then
                local a0 = Instance.new("Attachment", player.Character.HumanoidRootPart)
                local a1 = Instance.new("Attachment", char.HumanoidRootPart)

                local beam = Instance.new("Beam")
                beam.Attachment0 = a0
                beam.Attachment1 = a1
                beam.Width0 = 0.05
                beam.Width1 = 0.05
                beam.Color = ColorSequence.new(Color3.fromRGB(0,255,255))
                beam.FaceCamera = true
                beam.Parent = a0

                table.insert(beams,{beam=beam,a0=a0,a1=a1})
            end

            if nametag then
                local head = char:FindFirstChild("Head")
                if head then
                    local tag = Instance.new("BillboardGui", head)
                    tag.Size = UDim2.new(0,200,0,40)
                    tag.StudsOffset = Vector3.new(0,2.5,0)
                    tag.AlwaysOnTop = true

                    local txt = Instance.new("TextLabel", tag)
                    txt.Size = UDim2.new(1,0,1,0)
                    txt.BackgroundTransparency = 1
                    txt.TextScaled = true

                    table.insert(tags, tag)

                    task.spawn(function()
                        while nametag and char and char:FindFirstChild("Humanoid") do
                            task.wait(0.25)
                            if not player.Character then continue end

                            local dist = (player.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                            local hp = char.Humanoid.Health
                            local c = hp>75 and "🟢" or hp>25 and "🟡" or "🔴"

                            txt.Text = plr.Name.." ["..math.floor(dist).."] "..c.." "..math.floor(hp)
                        end
                    end)
                end
            end
        end
    end
end

local function espButton(text,pos,flag)
    local b = Instance.new("TextButton", espFrame)
    b.Size = UDim2.new(0.9,0,0,40)
    b.Position = pos
    b.Text = text..": OFF"
    Instance.new("UICorner", b)

    b.MouseButton1Click:Connect(function()
        if flag=="esp" then esp = not esp end
        if flag=="line" then line = not line end
        if flag=="name" then nametag = not nametag end

        local state = (flag=="esp" and esp) or (flag=="line" and line) or (flag=="name" and nametag)
        b.Text = text..": "..(state and "ON" or "OFF")

        updateESP()
    end)
end

espButton("ESP",UDim2.new(0.05,0,0.1,0),"esp")
espButton("LINHA",UDim2.new(0.05,0,0.3,0),"line")
espButton("NAMETAG",UDim2.new(0.05,0,0.5,0),"name")

-- ===== MISC =====
local misc = tabFrames["MISC"]

local function miscBtn(text,pos,callback)
    local b = Instance.new("TextButton", misc)
    b.Size = UDim2.new(0.45,0,0,40)
    b.Position = pos
    b.Text = text..": OFF"
    Instance.new("UICorner", b)

    local state=false
    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = text..": "..(state and "ON" or "OFF")
        callback(state)
    end)
end

miscBtn("RESET",UDim2.new(0.05,0,0.1,0),function(v)
    if v then player.Character:BreakJoints() end
end)

miscBtn("NOCLIP",UDim2.new(0.5,0,0.1,0),function(v)
    _G.noclip=v
end)

RunService.Stepped:Connect(function()
    if _G.noclip and player.Character then
        for _,v in pairs(player.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide=false end
        end
    end
end)

miscBtn("INF JUMP",UDim2.new(0.05,0,0.3,0),function(v)
    _G.infjump=v
end)

UIS.JumpRequest:Connect(function()
    if _G.infjump and player.Character then
        player.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

miscBtn("SPIN LOOP",UDim2.new(0.5,0,0.3,0),function(v)
    _G.spin=v
end)

RunService.Heartbeat:Connect(function()
    if _G.spin and player.Character then
        player.Character.HumanoidRootPart.CFrame *= CFrame.Angles(0.2,0,0)
    end
end)

-- REJOIN
local rejoin = Instance.new("TextButton", misc)
rejoin.Size = UDim2.new(0.45,0,0,40)
rejoin.Position = UDim2.new(0.05,0,0.5,0)
rejoin.Text = "REJOIN"
Instance.new("UICorner", rejoin)

rejoin.MouseButton1Click:Connect(function()
    TeleportService:Teleport(game.PlaceId, player)
end)

-- SERVER HOP
local hop = Instance.new("TextButton", misc)
hop.Size = UDim2.new(0.45,0,0,40)
hop.Position = UDim2.new(0.5,0,0.5,0)
hop.Text = "SERVER HOP"
Instance.new("UICorner", hop)

hop.MouseButton1Click:Connect(function()
    local data = HttpService:JSONDecode(game:HttpGet(
        "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
    ))

    for _,s in pairs(data.data) do
        if s.playing < s.maxPlayers then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, player)
            break
        end
    end
end)
