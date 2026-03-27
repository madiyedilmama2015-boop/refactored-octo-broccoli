local v = { Speed = 16, InfJump = false, AutoLoot = false, LootTarget = "", Radius = 45, Theme = Color3.fromRGB(0,255,170) }
local lp = game:GetService("Players").LocalPlayer
local uis = game:GetService("UserInputService")
local ts = game:GetService("TweenService")
local rs = game:GetService("RunService")
local cg = lp:WaitForChild("PlayerGui")

-- Blur
local blur = Instance.new("BlurEffect", game.Lighting)
blur.Size = 0

-- GUI
local sg = Instance.new("ScreenGui", cg)
sg.Name = "V20"
sg.ResetOnSpawn = false

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0,420,0,320)
main.Position = UDim2.new(0.5,-210,0.5,-160)
main.BackgroundColor3 = Color3.fromRGB(25,25,30)
main.BackgroundTransparency = 0.25
Instance.new("UICorner", main).CornerRadius = UDim.new(0,22)

-- Gradient & Glow
local grad = Instance.new("UIGradient", main)
grad.Color = ColorSequence.new(Color3.fromRGB(255,255,255), Color3.fromRGB(180,180,180))
grad.Transparency = NumberSequence.new(0.75,1)

local stroke = Instance.new("UIStroke", main)
stroke.Thickness = 2
task.spawn(function() while task.wait() do stroke.Color = Color3.fromHSV(tick()%5/5,0.9,1) end end)

-- Sidebar & container
local side = Instance.new("Frame", main)
side.Size = UDim2.new(0,120,1,0)
side.BackgroundColor3 = Color3.fromRGB(12,12,16)
side.BackgroundTransparency = 0.3
Instance.new("UICorner", side).CornerRadius = UDim.new(0,22)

local container = Instance.new("Frame", main)
container.Size = UDim2.new(1,-130,1,-10)
container.Position = UDim2.new(0,125,0,5)
container.BackgroundTransparency = 1
Instance.new("UIListLayout", side).Padding = UDim.new(0,6)
Instance.new("UIPadding", side).PaddingTop = UDim.new(0,10)

-- Open/close UI
local function openUI(state)
    if state then
        blur.Size = 14
        main.Visible = true
        ts:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Quart), { Position = UDim2.new(0.5,-210,0.5,-160) }):Play()
    else
        blur.Size = 0
        ts:Create(main, TweenInfo.new(0.3), { Position = UDim2.new(0.5,-210,1,400) }):Play()
        task.wait(0.3)
        main.Visible = false
    end
end

-- Ripple
local function ripple(parent,x,y)
    local r = Instance.new("Frame", parent)
    r.Size = UDim2.new(0,0,0,0)
    r.Position = UDim2.new(0,x,0,y)
    r.BackgroundColor3 = Color3.new(1,1,1)
    r.BackgroundTransparency = 0.7
    Instance.new("UICorner", r).CornerRadius = UDim.new(1,0)
    ts:Create(r,TweenInfo.new(0.4),{Size=UDim2.new(0,120,0,120),BackgroundTransparency=1,Position=UDim2.new(0,x-60,0,y-60)}):Play()
    game.Debris:AddItem(r,0.4)
end

-- Drag
local drag,startPos,startInput
main.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        drag=true
        startInput=i.Position
        startPos=main.Position
    end
end)
uis.InputChanged:Connect(function(i)
    if drag then
        local delta=i.Position-startInput
        ts:Create(main,TweenInfo.new(0.1),{Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)}):Play()
    end
end)
uis.InputEnded:Connect(function() drag=false end)

-- Tabs
local function tab(name)
    local page = Instance.new("ScrollingFrame", container)
    page.Size=UDim2.new(1,0,1,0)
    page.Visible=false
    page.BackgroundTransparency=1
    page.ScrollBarThickness=0
    Instance.new("UIListLayout", page).Padding = UDim.new(0,8)

    local b = Instance.new("TextButton", side)
    b.Size = UDim2.new(0.9,0,0,38)
    b.Text = name
    b.Font = "GothamBold"
    b.TextColor3 = Color3.new(0.6,0.6,0.6)
    b.BackgroundColor3 = Color3.fromRGB(20,20,25)
    Instance.new("UICorner", b)
    b.MouseEnter:Connect(function() ts:Create(b, TweenInfo.new(0.15), {BackgroundColor3=v.Theme,TextColor3=Color3.new(1,1,1)}):Play() end)
    b.MouseButton1Click:Connect(function(x,y) ripple(b,x,y) for _,p in pairs(container:GetChildren()) do if p:IsA("ScrollingFrame") then p.Visible=false end end page.Visible=true end)
    return page
end

local function toggle(parent,text,cb)
    local b = Instance.new("TextButton", parent)
    b.Size=UDim2.new(0.96,0,0,44)
    b.Text=text.." : OFF"
    b.Font="GothamBold"
    b.TextColor3=Color3.new(1,1,1)
    b.BackgroundColor3=Color3.fromRGB(25,25,30)
    Instance.new("UICorner", b)
    local glow = Instance.new("UIStroke", b)
    glow.Thickness=0
    local state=false
    b.MouseButton1Click:Connect(function(x,y)
        ripple(b,x,y)
        state=not state
        b.Text=text.." : "..(state and "ON" or "OFF")
        ts:Create(b,TweenInfo.new(0.2),{BackgroundColor3=state and v.Theme or Color3.fromRGB(25,25,30)}):Play()
        ts:Create(glow,TweenInfo.new(0.2),{Thickness=state and 2 or 0}):Play()
        cb(state)
    end)
end

-- Tabs setup
local tPlayer=tab("PLAYER")
local tLoot=tab("LOOT")

toggle(tPlayer,"Speed",function(s)v.Speed=s and 150 or 16 end)
toggle(tPlayer,"Inf Jump",function(s)v.InfJump=s end)

local box = Instance.new("TextBox", tLoot)
box.Size=UDim2.new(0.96,0,0,40)
box.PlaceholderText="Item..."
box.BackgroundColor3=Color3.fromRGB(15,15,20)
box.TextColor3=Color3.new(1,1,1)
Instance.new("UICorner", box)
box.FocusLost:Connect(function() v.LootTarget=box.Text:lower() end)

toggle(tLoot,"Auto Loot",function(s)v.AutoLoot=s end)

-- Loop
task.spawn(function()
    while task.wait(0.15) do
        pcall(function()
            local char=lp.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if hum then hum.WalkSpeed=v.Speed end
            if v.AutoLoot and root then
                local parts=workspace:GetPartBoundsInRadius(root.Position,v.Radius)
                for _,p in pairs(parts) do
                    if p:IsA("BasePart") and (v.LootTarget=="" or p.Name:lower():find(v.LootTarget)) then
                        p.CFrame=root.CFrame
                    end
                end
            end
        end)
    end
end)

-- Jump
uis.JumpRequest:Connect(function()
    if v.InfJump then
        local h=lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Open button
local btn=Instance.new("TextButton", sg)
btn.Size=UDim2.new(0,55,0,55)
btn.Position=UDim2.new(0,15,0.5,-27)
btn.Text="V"
btn.Font="GothamBold"
btn.TextColor3=Color3.new(1,1,1)
btn.BackgroundColor3=Color3.fromRGB(10,10,15)
Instance.new("UICorner", btn).CornerRadius=UDim.new(1,0)
btn.MouseButton1Click:Connect(function() openUI(not main.Visible) end)

print("✅ VOIDWARE V20 ULTRA IOS26 LOADED")
