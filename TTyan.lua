local p, c = game.Players.LocalPlayer, workspace.CurrentCamera
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame", ScreenGui)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Main.Position = UDim2.new(0, 10, 0.5, -100)
Main.Size = UDim2.new(0, 180, 0, 200)
Main.BorderSizePixel = 0
Main.Active = true

local Bar = Instance.new("Frame", Main)
Bar.Size = UDim2.new(1, 0, 0, 30)
Bar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Bar.BorderSizePixel = 0
Bar.Active = true

local dragStart, startPos
Bar.InputBegan:Connect(function(i)
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
    dragStart = i.Position
    startPos = Main.Position
  end
end)
UIS.InputChanged:Connect(function(i)
  if dragStart and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
    local d = i.Position - dragStart
    Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
  end
end)
UIS.InputEnded:Connect(function(i)
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
    dragStart = nil
  end
end)

local T = Instance.new("TextLabel", Bar)
T.Text = "TTyan"
T.Size = UDim2.new(0, 120, 0, 30)
T.BackgroundTransparency = 1
T.TextColor3 = Color3.fromRGB(255, 255, 255)
T.Font = Enum.Font.SourceSansBold

local M = Instance.new("TextButton", Bar)
M.Text = "-"
M.Size = UDim2.new(0, 30, 0, 30)
M.Position = UDim2.new(0, 120, 0, 0)
M.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
M.TextColor3 = Color3.fromRGB(255, 255, 255)
M.BorderSizePixel = 0

local X = Instance.new("TextButton", Bar)
X.Text = "X"
X.Size = UDim2.new(0, 30, 0, 30)
X.Position = UDim2.new(0, 150, 0, 0)
X.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
X.TextColor3 = Color3.fromRGB(255, 255, 255)
X.BorderSizePixel = 0

local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size = UDim2.new(0, 180, 0, 170)
Scroll.Position = UDim2.new(0, 0, 0, 30)
Scroll.BackgroundTransparency = 1
Scroll.CanvasSize = UDim2.new(0, 0, 0, 600)
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)

X.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
M.MouseButton1Click:Connect(function() Scroll.Visible = not Scroll.Visible Main.Size = Scroll.Visible and UDim2.new(0, 180, 0, 200) or UDim2.new(0, 180, 0, 30) M.Text = Scroll.Visible and "-" or "+" end)

local function btn(txt, y, bg, cb)
  local b = Instance.new("TextButton", Scroll)
  b.Text = txt
  b.Size = UDim2.new(0, 150, 0, 35)
  b.Position = UDim2.new(0, 10, 0, y)
  b.BackgroundColor3 = bg
  b.TextColor3 = Color3.fromRGB(255, 255, 255)
  b.BorderSizePixel = 0
  b.MouseButton1Click:Connect(function() cb(b) end)
  return b
end

local saved, saved2, fly, clip, god, speed, curWalk, curFly, hold = nil, nil, false, false, false, 70, 16, 70, false
local airWalk = false
local noKnockback = false
local airPart = nil
local flyBV, flyBG

btn("Сохранить Поз 1", 15, Color3.fromRGB(50, 120, 50), function(b) local h = p.Character:FindFirstChild("HumanoidRootPart") if h then saved = h.CFrame b.Text = "Сохранено 1" task.wait(0.5) b.Text = "Сохранить Поз 1" end end)
btn("Телепорт Туда 1", 65, Color3.fromRGB(20, 50, 50), function() local h = p.Character:FindFirstChild("HumanoidRootPart") if h and saved then h.CFrame = saved end end)

btn("Сохранить Поз 2", 115, Color3.fromRGB(50, 120, 50), function(b) local h = p.Character:FindFirstChild("HumanoidRootPart") if h then saved2 = h.CFrame b.Text = "Сохранено 2" task.wait(0.5) b.Text = "Сохранить Поз 2" end end)
btn("Телепорт Туда 2", 165, Color3.fromRGB(20, 50, 50), function() local h = p.Character:FindFirstChild("HumanoidRootPart") if h and saved2 then h.CFrame = saved2 end end)

btn("Полёт: ВЫКЛ", 215, Color3.fromRGB(50, 50, 50), function(b)
  fly = not fly
  b.Text = fly and "Полёт: ВКЛ" or "Полёт: ВЫКЛ"
  b.BackgroundColor3 = fly and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
  if fly then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if h and hum then
      flyBV, flyBG = Instance.new("BodyVelocity"), Instance.new("BodyGyro")
      flyBV.MaxForce = Vector3.new(1e9,1e9,1e9)
      flyBV.Parent = h
      flyBG.MaxTorque = Vector3.new(1e9,1e9,1e9)
      flyBG.P = 1e6
      flyBG.Parent = h
      hum.PlatformStand = true
    end
  else
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
  end
end)

btn("Сквозь Стены: ВЫКЛ", 265, Color3.fromRGB(50, 50, 50), function(b)
  clip = not clip
  b.Text = clip and "Сквозь Стены: ВКЛ" or "Сквозь Стены: ВЫКЛ"
  b.BackgroundColor3 = clip and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
end)

btn("Режим Бога: ВЫКЛ", 315, Color3.fromRGB(50, 50, 50), function(b)
  god = not god
  b.Text = god and "Режим Бога: ВКЛ" or "Режим Бога: ВЫКЛ"
  b.BackgroundColor3 = god and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
end)

btn("Ходьба по воздуху: ВЫКЛ", 365, Color3.fromRGB(50, 50, 50), function(b)
  airWalk = not airWalk
  b.Text = airWalk and "Ходьба по воздуху: ВКЛ" or "Ходьба по воздуху: ВЫКЛ"
  b.BackgroundColor3 = airWalk and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
end)

btn("Без отбрасывания: ВЫКЛ", 415, Color3.fromRGB(50, 50, 50), function(b)
  noKnockback = not noKnockback
  b.Text = noKnockback and "Без отбрасывания: ВКЛ" or "Без отбрасывания: ВЫКЛ"
  b.BackgroundColor3 = noKnockback and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(50, 50, 50)
end)

local function stopAirWalk()
  if airPart then airPart:Destroy() airPart = nil end
end

local function startAirWalk()
  stopAirWalk()
  local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not h then return end
  airPart = Instance.new("Part")
  airPart.Size = Vector3.new(6, 1, 6)
  airPart.Anchored = true
  airPart.CanCollide = true
  airPart.Transparency = 1
  airPart.Parent = workspace
  airPart.CFrame = CFrame.new(h.Position - Vector3.new(0, 3.5, 0))
end

RunService.RenderStepped:Connect(function(dt)
  if fly and p.Character and flyBV and flyBG then
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      flyBV.Velocity = hum.MoveDirection.Magnitude > 0 and c.CFrame.LookVector * curFly or Vector3.new(0,0,0)
      flyBG.CFrame = c.CFrame
    end
  end

  if airWalk and p.Character then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if h and hum then
      if not airPart or not airPart.Parent then startAirWalk() end
      airPart.CFrame = CFrame.new(h.Position - Vector3.new(0, 3.5, 0))
      hum:ChangeState(Enum.HumanoidStateType.Running)
    end
  else
    if airPart then stopAirWalk() end
  end
end)

RunService.Stepped:Connect(function()
  if noKnockback and p.Character then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    if h then
      local v = h.AssemblyLinearVelocity
      if v.Magnitude > 30 then
        h.AssemblyLinearVelocity = v.Unit * 30
      end
    end
  end
end)

local SF = Instance.new("Frame", Scroll)
SF.Size = UDim2.new(0, 150, 0, 15)
SF.Position = UDim2.new(0, 10, 0, 475)
SF.BackgroundTransparency = 1
local Line = Instance.new("Frame", SF)
Line.Size = UDim2.new(0, 0, 0, 5)
Line.Position = UDim2.new(0, 0, 0.5, -1)
Line.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
local SB = Instance.new("TextButton", SF)
SB.Size = UDim2.new(0, 12, 0, 12)
SB.Position = UDim2.new(0.2, -6, 0.5, -6)
SB.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
SB.Text = ""
SB.BorderSizePixel = 0
local SL = Instance.new("TextLabel", Scroll)
SL.Size = UDim2.new(0, 150, 0, 20)
SL.Position = UDim2.new(0, 10, 0, 490)
SL.Text = "Выбрано: 70"
SL.TextColor3 = Color3.fromRGB(255, 255, 255)
SL.TextSize = 11
SL.BackgroundTransparency = 1

SB.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hold = true end end)
UIS.InputChanged:Connect(function(i)
  if hold and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
    local pct = math.clamp((i.Position.X - SF.AbsolutePosition.X) / SF.AbsoluteSize.X, 0, 1)
    SB.Position = UDim2.new(pct, -6, 0.5, -6)
    speed = math.floor(16 + (pct * 484))
    SL.Text = "Выбрано: " .. speed
  end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hold = nil end end)

local B1 = Instance.new("TextButton", Scroll)
B1.Text = "Сид Бега"
B1.Size = UDim2.new(0, 48, 0, 22)
B1.Position = UDim2.new(0, 10, 0, 515)
B1.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
B1.TextColor3 = Color3.fromRGB(255,255,255)
B1.TextSize = 9
B1.BorderSizePixel = 0

local B2 = Instance.new("TextButton", Scroll)
B2.Text = "Сид Флай"
B2.Size = UDim2.new(0, 48, 0, 22)
B2.Position = UDim2.new(0, 61, 0, 515)
B2.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
B2.TextColor3 = Color3.fromRGB(255,255,255)
B2.TextSize = 9
B2.BorderSizePixel = 0

local B3 = Instance.new("TextButton", Scroll)
B3.Text = "Сброс"
B3.Size = UDim2.new(0, 48, 0, 22)
B3.Position = UDim2.new(0, 112, 0, 515)
B3.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
B3.TextColor3 = Color3.fromRGB(255,255,255)
B3.TextSize = 9
B3.BorderSizePixel = 0

B1.MouseButton1Click:Connect(function()
  curWalk = speed
  SL.Text = "Бег: " .. speed
  local hum = p.Character:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed = curWalk end
end)
B2.MouseButton1Click:Connect(function()
  curFly = speed
  SL.Text = "Флай: " .. speed
end)
B3.MouseButton1Click:Connect(function()
  speed, curWalk, curFly = 70, 16, 70
  SB.Position = UDim2.new(0.2, -6, 0.5, -6)
  SL.Text = "Сброс"
  local hum = p.Character:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed = 16 end
end)

task.spawn(function()
  p.Idled:Connect(function()
    game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), c.CFrame)
    task.wait(1)
    game:GetService("VirtualUser"):Button2Up(Vector2.new(0,0), c.CFrame)
  end)
end)

RunService.Stepped:Connect(function()
  if clip and p.Character then for _, v in pairs(p.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
  if god and p.Character then pcall(function() for _, v in pairs(p.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanTouch = false end end end) end
  pcall(function()
    if p.Character and p.Character.Humanoid.SeatPart then
      local seat = p.Character.Humanoid.SeatPart.Parent:FindFirstChildOfClass("VehicleSeat") or p.Character.Humanoid.SeatPart.Parent.DriveSeat
      if seat then seat.MaxSpeed = speed if seat.CFrame.UpVector.Y < 0.2 then seat.CFrame = CFrame.new(seat.Position) * CFrame.Angles(0, math.rad(seat.Orientation.Y), 0) end end
    end
  end)
end)
