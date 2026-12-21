local p, c = game.Players.LocalPlayer, workspace.CurrentCamera
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.ResetOnSpawn = false

local DARK_BROWN = Color3.fromRGB(45, 30, 20)
local MID_BROWN = Color3.fromRGB(65, 45, 30)
local LIGHT_BROWN = Color3.fromRGB(90, 65, 45)
local ACCENT = Color3.fromRGB(0, 120, 255)
local GREEN = Color3.fromRGB(0, 255, 0)

local Main = Instance.new("Frame", ScreenGui)
Main.BackgroundColor3 = DARK_BROWN
Main.Position = UDim2.new(0, 10, 0.5, -100)
Main.Size = UDim2.new(0, 180, 0, 200)
Main.BorderSizePixel = 0
Main.Active = true

local Bar = Instance.new("Frame", Main)
Bar.Size = UDim2.new(1, 0, 0, 30)
Bar.BackgroundColor3 = MID_BROWN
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
T.Text = "TTyan tcg-@gipersyan"
T.Size = UDim2.new(0, 120, 0, 30)
T.BackgroundTransparency = 1
T.TextColor3 = GREEN
T.TextScaled = true
T.Font = Enum.Font.SourceSansBold

local M = Instance.new("TextButton", Bar)
M.Text = "-"
M.Size = UDim2.new(0, 30, 0, 30)
M.Position = UDim2.new(0, 120, 0, 0)
M.BackgroundColor3 = LIGHT_BROWN
M.TextColor3 = Color3.fromRGB(255, 255, 255)
M.BorderSizePixel = 0

local X = Instance.new("TextButton", Bar)
X.Text = "X"
X.Size = UDim2.new(0, 30, 0, 30)
X.Position = UDim2.new(0, 150, 0, 0)
X.BackgroundColor3 = LIGHT_BROWN
X.TextColor3 = Color3.fromRGB(255, 255, 255)
X.BorderSizePixel = 0

local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size = UDim2.new(0, 180, 0, 170)
Scroll.Position = UDim2.new(0, 0, 0, 30)
Scroll.BackgroundTransparency = 1
Scroll.CanvasSize = UDim2.new(0, 0, 0, 920)
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = LIGHT_BROWN

local menuOpen = true

X.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
M.MouseButton1Click:Connect(function()
  Scroll.Visible = not Scroll.Visible
  menuOpen = Scroll.Visible
  Main.Size = Scroll.Visible and UDim2.new(0, 180, 0, 200) or UDim2.new(0, 180, 0, 30)
  M.Text = Scroll.Visible and "-" or "+"
end)

local function btn(txt, y, bg, cb)
  local b = Instance.new("TextButton", Scroll)
  b.Text = txt
  b.Size = UDim2.new(0, 160, 0, 32)
  b.Position = UDim2.new(0, 10, 0, y)
  b.BackgroundColor3 = bg
  b.TextColor3 = Color3.fromRGB(255, 255, 255)
  b.BorderSizePixel = 0
  b.TextSize = 11
  b.MouseButton1Click:Connect(function() cb(b) end)
  return b
end

local saved, saved2, fly, clip, god, speed, curWalk, curFly, hold = nil, nil, false, false, false, 70, 16, 70, false
local airWalk = false
local noKnockback = false
local airPart = nil
local flyBV, flyBG
local autoRespawn = false
local antiFling = false
local espEnabled = false
local espHighlights = {}
local infiniteJump = false
local lowGravity = false
local freeze = false
local xray = false
local xraySaved = {}

local function makeTP(text, x, y, target)
  local b = Instance.new("TextButton", ScreenGui)
  b.Text = text
  b.Size = UDim2.new(0, 45, 0, 45)
  b.Position = UDim2.new(0, x, 0, y)
  b.BackgroundColor3 = DARK_BROWN
  b.BackgroundTransparency = 0.35
  b.TextColor3 = Color3.fromRGB(255, 255, 255)
  b.TextSize = 12
  b.BorderSizePixel = 0
  b.Active = true
  b.AutoButtonColor = false

  local dragStart, startPos, moved = nil, nil, false

  b.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      if not (menuOpen and Scroll.Visible) then return end
      dragStart = i.Position
      startPos = b.Position
      moved = false
    end
  end)

  UIS.InputChanged:Connect(function(i)
    if dragStart and (menuOpen and Scroll.Visible) and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
      local d = i.Position - dragStart
      if d.Magnitude > 8 then
        moved = true
        b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
      end
    end
  end)

  UIS.InputEnded:Connect(function(i)
    if dragStart and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
      if not moved then
        local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if h and target == 1 and saved then h.CFrame = saved end
        if h and target == 2 and saved2 then h.CFrame = saved2 end
      end
      dragStart = nil
      moved = false
    end
  end)
end

makeTP("TP1", 10, 260, 1)
makeTP("TP2", 60, 260, 2)

btn("Сохранить Поз 1", 10, Color3.fromRGB(50, 100, 50), function(b) local h = p.Character:FindFirstChild("HumanoidRootPart") if h then saved = h.CFrame b.Text = "Сохранено 1" task.wait(0.5) b.Text = "Сохранить Поз 1" end end)
btn("Телепорт Туда 1", 50, Color3.fromRGB(30, 60, 60), function() local h = p.Character:FindFirstChild("HumanoidRootPart") if h and saved then h.CFrame = saved end end)
btn("Сохранить Поз 2", 90, Color3.fromRGB(50, 100, 50), function(b) local h = p.Character:FindFirstChild("HumanoidRootPart") if h then saved2 = h.CFrame b.Text = "Сохранено 2" task.wait(0.5) b.Text = "Сохранить Поз 2" end end)
btn("Телепорт Туда 2", 130, Color3.fromRGB(30, 60, 60), function() local h = p.Character:FindFirstChild("HumanoidRootPart") if h and saved2 then h.CFrame = saved2 end end)

btn("Полёт: ВЫКЛ", 170, LIGHT_BROWN, function(b)
  fly = not fly
  b.Text = fly and "Полёт: ВКЛ" or "Полёт: ВЫКЛ"
  b.BackgroundColor3 = fly and ACCENT or LIGHT_BROWN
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

btn("Сквозь Стены: ВЫКЛ", 210, LIGHT_BROWN, function(b)
  clip = not clip
  b.Text = clip and "Сквозь Стены: ВКЛ" or "Сквозь Стены: ВЫКЛ"
  b.BackgroundColor3 = clip and ACCENT or LIGHT_BROWN
end)

btn("Режим Бога: ВЫКЛ", 250, LIGHT_BROWN, function(b)
  god = not god
  b.Text = god and "Режим Бога: ВКЛ" or "Режим Бога: ВЫКЛ"
  b.BackgroundColor3 = god and ACCENT or LIGHT_BROWN
end)

btn("Ходьба по воздуху: ВЫКЛ", 290, LIGHT_BROWN, function(b)
  airWalk = not airWalk
  b.Text = airWalk and "Ходьба по воздуху: ВКЛ" or "Ходьба по воздуху: ВЫКЛ"
  b.BackgroundColor3 = airWalk and ACCENT or LIGHT_BROWN
  if not airWalk then stopAirWalk() end
end)

btn("Без отбрасывания: ВЫКЛ", 330, LIGHT_BROWN, function(b)
  noKnockback = not noKnockback
  b.Text = noKnockback and "Без отбрасывания: ВКЛ" or "Без отбрасывания: ВЫКЛ"
  b.BackgroundColor3 = noKnockback and ACCENT or LIGHT_BROWN
end)

btn("Бесконечный прыжок: ВЫКЛ", 370, LIGHT_BROWN, function(b)
  infiniteJump = not infiniteJump
  b.Text = infiniteJump and "Бесконечный прыжок: ВКЛ" or "Бесконечный прыжок: ВЫКЛ"
  b.BackgroundColor3 = infiniteJump and ACCENT or LIGHT_BROWN
end)

btn("Авто-респавн: ВЫКЛ", 410, LIGHT_BROWN, function(b)
  autoRespawn = not autoRespawn
  b.Text = autoRespawn and "Авто-респавн: ВКЛ" or "Авто-респавн: ВЫКЛ"
  b.BackgroundColor3 = autoRespawn and ACCENT or LIGHT_BROWN
end)

btn("Анти-флинг: ВЫКЛ", 450, LIGHT_BROWN, function(b)
  antiFling = not antiFling
  b.Text = antiFling and "Анти-флинг: ВКЛ" or "Анти-флинг: ВЫКЛ"
  b.BackgroundColor3 = antiFling and ACCENT or LIGHT_BROWN
end)

btn("ESP игроков: ВЫКЛ", 490, LIGHT_BROWN, function(b)
  espEnabled = not espEnabled
  b.Text = espEnabled and "ESP игроков: ВКЛ" or "ESP игроков: ВЫКЛ"
  b.BackgroundColor3 = espEnabled and ACCENT or LIGHT_BROWN
end)

btn("Low Gravity: ВЫКЛ", 530, LIGHT_BROWN, function(b)
  lowGravity = not lowGravity
  b.Text = lowGravity and "Low Gravity: ВКЛ" or "Low Gravity: ВЫКЛ"
  b.BackgroundColor3 = lowGravity and ACCENT or LIGHT_BROWN
  workspace.Gravity = lowGravity and 50 or 196.2
end)

btn("Freeze: ВЫКЛ", 570, LIGHT_BROWN, function(b)
  freeze = not freeze
  b.Text = freeze and "Freeze: ВКЛ" or "Freeze: ВЫКЛ"
  b.BackgroundColor3 = freeze and ACCENT or LIGHT_BROWN
end)

btn("X-Ray: ВЫКЛ", 610, LIGHT_BROWN, function(b)
  xray = not xray
  b.Text = xray and "X-Ray: ВКЛ" or "X-Ray: ВЫКЛ"
  b.BackgroundColor3 = xray and ACCENT or LIGHT_BROWN
  if xray then
    for _, v in pairs(workspace:GetDescendants()) do
      if v:IsA("BasePart") and v.Parent ~= p.Character then
        xraySaved[v] = v.Transparency
        v.Transparency = 0.85
      end
    end
  else
    for v, tr in pairs(xraySaved) do
      if v and v.Parent then v.Transparency = tr end
    end
    xraySaved = {}
  end
end)

btn("Kill All: ВЫКЛ", 650, Color3.fromRGB(120, 50, 50), function(b)
  b.Text = "Kill All: ВКЛ"
  b.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
  for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= p and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
      local h = plr.Character:FindFirstChild("HumanoidRootPart")
      if h then h.CFrame = h.CFrame + Vector3.new(0, 500, 0) end
    end
  end
  task.wait(0.3)
  b.Text = "Kill All: ВЫКЛ"
  b.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
end)

local SF = Instance.new("Frame", Scroll)
SF.Size = UDim2.new(0, 160, 0, 15)
SF.Position = UDim2.new(0, 10, 0, 690)
SF.BackgroundTransparency = 1
local Line = Instance.new("Frame", SF)
Line.Size = UDim2.new(0, 0, 0, 5)
Line.Position = UDim2.new(0, 0, 0.5, -1)
Line.BackgroundColor3 = LIGHT_BROWN
local SB = Instance.new("TextButton", SF)
SB.Size = UDim2.new(0, 12, 0, 12)
SB.Position = UDim2.new(0.2, -6, 0.5, -6)
SB.BackgroundColor3 = ACCENT
SB.Text = ""
SB.BorderSizePixel = 0

local SL = Instance.new("TextLabel", Scroll)
SL.Size = UDim2.new(0, 160, 0, 20)
SL.Position = UDim2.new(0, 10, 0, 705)
SL.Text = "Скорость: 70"
SL.TextColor3 = Color3.fromRGB(255, 255, 255)
SL.TextSize = 12
SL.BackgroundTransparency = 1
SL.ZIndex = 5

local SpeedInput = Instance.new("TextBox", Scroll)
SpeedInput.Size = UDim2.new(0, 60, 0, 20)
SpeedInput.Position = UDim2.new(0, 110, 0, 705)
SpeedInput.BackgroundColor3 = LIGHT_BROWN
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.PlaceholderText = "1-6000"
SpeedInput.Text = ""
SpeedInput.TextSize = 10
SpeedInput.BorderSizePixel = 0

local speedValue = 70
SB.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hold = true end end)
UIS.InputChanged:Connect(function(i)
  if hold and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
    local pct = math.clamp((i.Position.X - SF.AbsolutePosition.X) / SF.AbsoluteSize.X, 0, 1)
    SB.Position = UDim2.new(pct, -6, 0.5, -6)
    speedValue = math.floor(16 + (pct * 5984))
    SL.Text = "Скорость: " .. speedValue
  end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hold = nil end end)

SpeedInput.FocusLost:Connect(function()
  local num = tonumber(SpeedInput.Text)
  if num then
    speedValue = math.clamp(math.floor(num), 1, 6000)
    SL.Text = "Скорость: " .. speedValue
  end
end)

local B1 = Instance.new("TextButton", Scroll)
B1.Text = "Бег"
B1.Size = UDim2.new(0, 50, 0, 22)
B1.Position = UDim2.new(0, 10, 0, 735)
B1.BackgroundColor3 = ACCENT
B1.TextColor3 = Color3.fromRGB(255,255,255)
B1.TextSize = 9
B1.BorderSizePixel = 0

local B2 = Instance.new("TextButton", Scroll)
B2.Text = "Флай"
B2.Size = UDim2.new(0, 50, 0, 22)
B2.Position = UDim2.new(0, 65, 0, 735)
B2.BackgroundColor3 = ACCENT
B2.TextColor3 = Color3.fromRGB(255,255,255)
B2.TextSize = 9
B2.BorderSizePixel = 0

local B3 = Instance.new("TextButton", Scroll)
B3.Text = "Сброс"
B3.Size = UDim2.new(0, 50, 0, 22)
B3.Position = UDim2.new(0, 120, 0, 735)
B3.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
B3.TextColor3 = Color3.fromRGB(255,255,255)
B3.TextSize = 9
B3.BorderSizePixel = 0

B1.MouseButton1Click:Connect(function()
  curWalk = speedValue
  local hum = p.Character:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed = curWalk end
end)
B2.MouseButton1Click:Connect(function() curFly = speedValue end)
B3.MouseButton1Click:Connect(function()
  speedValue, curWalk, curFly = 70, 16, 70
  SB.Position = UDim2.new(0.2, -6, 0.5, -6)
  SL.Text = "Скорость: 70"
  local hum = p.Character:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed = 16 end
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
    end
  else
    if airPart then stopAirWalk() end
  end
end)

RunService.Stepped:Connect(function()
  if freeze and p.Character then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    if h then h.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
  end

  if noKnockback and p.Character then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    if h then
      local v = h.AssemblyLinearVelocity
      if v.Magnitude > 30 then h.AssemblyLinearVelocity = v.Unit * 30 end
    end
  end

  if clip and p.Character then
    for _, v in pairs(p.Character:GetDescendants()) do
      if v:IsA("BasePart") then v.CanCollide = false end
    end
  end

  if god and p.Character then
    for _, v in pairs(p.Character:GetDescendants()) do
      if v:IsA("BasePart") then v.CanTouch = false end
    end
  end

  if antiFling and p.Character then
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    if h and h.AssemblyLinearVelocity.Magnitude > 100 then
      h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end
  end
end)

task.spawn(function()
  p.Idled:Connect(function()
    game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), c.CFrame)
    task.wait(1)
    game:GetService("VirtualUser"):Button2Up(Vector2.new(0,0), c.CFrame)
  end)
end)

UIS.JumpRequest:Connect(function()
  if infiniteJump and p.Character then
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
  end
end)

p.CharacterAdded:Connect(function()
  task.wait(1)
  local hum = p.Character:FindFirstChildOfClass("Humanoid")
  if hum then
    hum.Died:Connect(function()
      if autoRespawn then
        task.wait(0.5)
        p:LoadCharacter()
      end
    end)
  end
end)

Players.PlayerAdded:Connect(function(plr)
  plr.CharacterAdded:Connect(function()
    if espEnabled then
      task.wait(0.5)
      if plr.Character:FindFirstChild("HumanoidRootPart") then
        local h = Instance.new("Highlight")
        h.Adornee = plr.Character
        h.FillColor = Color3.fromRGB(255, 0, 0)
        h.OutlineColor = Color3.fromRGB(255, 0, 0)
        h.FillTransparency = 0
        h.OutlineTransparency = 0
        h.Parent = plr.Character
        espHighlights[plr] = h
      end
    end
  end)
end)

task.spawn(function()
  while task.wait(2) do
    if espEnabled then
      for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= p and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
          if not espHighlights[plr] or not espHighlights[plr].Parent then
            local h = Instance.new("Highlight")
            h.Adornee = plr.Character
            h.FillColor = Color3.fromRGB(255, 0, 0)
            h.OutlineColor = Color3.fromRGB(255, 0, 0)
            h.FillTransparency = 0
            h.OutlineTransparency = 0
            h.Parent = plr.Character
            espHighlights[plr] = h
          end
        end
      end
    else
      for plr, h in pairs(espHighlights) do
        if h then h:Destroy() end
        espHighlights[plr] = nil
      end
    end
  end
end)

local Handle = Instance.new("TextButton", ScreenGui)
Handle.Text = "≡"
Handle.Size = UDim2.new(0, 28, 0, 60)
Handle.Position = UDim2.new(0, 0, 0.5, -30)
Handle.BackgroundColor3 = ACCENT
Handle.TextColor3 = Color3.fromRGB(255, 255, 255)
Handle.TextSize = 22
Handle.BorderSizePixel = 0
Handle.Font = Enum.Font.SourceSansBold
Handle.Active = true

local hDrag, hStart
Handle.InputBegan:Connect(function(i)
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
    hDrag = i.Position
    hStart = Handle.Position
  end
end)
UIS.InputChanged:Connect(function(i)
  if hDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
    local d = i.Position - hDrag
    Handle.Position = UDim2.new(hStart.X.Scale, hStart.X.Offset + d.X, hStart.Y.Scale, hStart.Y.Offset + d.Y)
  end
end)
UIS.InputEnded:Connect(function(i)
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
    hDrag = nil
  end
end)

Handle.MouseButton1Click:Connect(function()
  menuOpen = not menuOpen
  Main.Visible = menuOpen
  if menuOpen then
    Scroll.Visible = true
  end
end)
