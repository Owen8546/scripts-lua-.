-- Delta Fling GUI (Detección instantánea de asiento/moto -> Vacío + Reinicio) + Ancla al Piso
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local TargetPlayer = nil
local FlingActive = false
local AnchorActive = false

local ParentGui = (gethui and gethui()) or CoreGui

if ParentGui:FindFirstChild("DeltaFlingAnchorGUI") then
	ParentGui:FindFirstChild("DeltaFlingAnchorGUI"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaFlingAnchorGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = ParentGui

-- Marco Principal
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 500, 0, 215)
MainFrame.Position = UDim2.new(0.5, -250, 0.5, -107)
MainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Barra de Título
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 0, 32)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Delta Fling (Detector Moto/Vacío) & Ancla"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = MainFrame

-- Botón Cerrar (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -32, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 85, 85)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 15
CloseBtn.Parent = MainFrame

-- Divisor vertical
local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(0, 1, 1, -44)
Divider.Position = UDim2.new(0, 260, 0, 36)
Divider.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
Divider.BorderSizePixel = 0
Divider.Parent = MainFrame

-- ==========================================
-- IZQUIERDA: FLING + DETECTOR DE ASIENTO/MOTO
-- ==========================================
local NameBox = Instance.new("TextBox")
NameBox.Size = UDim2.new(0, 240, 0, 36)
NameBox.Position = UDim2.new(0, 10, 0, 42)
NameBox.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
NameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
NameBox.PlaceholderText = "Escribe las primeras letras..."
NameBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
NameBox.Text = ""
NameBox.Font = Enum.Font.Gotham
NameBox.TextSize = 13
NameBox.ClearTextOnFocus = false
NameBox.Parent = MainFrame

local BoxCorner = Instance.new("UICorner")
BoxCorner.CornerRadius = UDim.new(0, 6)
BoxCorner.Parent = NameBox

local DetectedLabel = Instance.new("TextLabel")
DetectedLabel.Size = UDim2.new(0, 240, 0, 40)
DetectedLabel.Position = UDim2.new(0, 10, 0, 84)
DetectedLabel.BackgroundTransparency = 1
DetectedLabel.Text = "Objetivo: Ninguno"
DetectedLabel.TextColor3 = Color3.fromRGB(185, 185, 195)
DetectedLabel.Font = Enum.Font.GothamSemibold
DetectedLabel.TextSize = 12
DetectedLabel.TextWrapped = true
DetectedLabel.Parent = MainFrame

local FlingBtn = Instance.new("TextButton")
FlingBtn.Size = UDim2.new(0, 240, 0, 44)
FlingBtn.Position = UDim2.new(0, 10, 0, 150)
FlingBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
FlingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FlingBtn.Text = "FLING: OFF"
FlingBtn.Font = Enum.Font.GothamBold
FlingBtn.TextSize = 14
FlingBtn.Parent = MainFrame

local FlingCorner = Instance.new("UICorner")
FlingCorner.CornerRadius = UDim.new(0, 6)
FlingCorner.Parent = FlingBtn

-- ==========================================
-- DERECHA: ANCLA PEGADA AL PISO + FANTASMA
-- ==========================================
local AnchorTitle = Instance.new("TextLabel")
AnchorTitle.Size = UDim2.new(0, 220, 0, 24)
AnchorTitle.Position = UDim2.new(0, 270, 0, 40)
AnchorTitle.BackgroundTransparency = 1
AnchorTitle.Text = "Ancla Pegada al Piso"
AnchorTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
AnchorTitle.Font = Enum.Font.GothamBold
AnchorTitle.TextSize = 13
AnchorTitle.Parent = MainFrame

local AnchorDesc = Instance.new("TextLabel")
AnchorDesc.Size = UDim2.new(0, 220, 0, 74)
AnchorDesc.Position = UDim2.new(0, 270, 0, 66)
AnchorDesc.BackgroundTransparency = 1
AnchorDesc.Text = "• Pegada al suelo (sin elevarse)\n• Fantasma (CanCollide/CanTouch off)\n• WalkFling al caminar junto a otros\n• Física pesada + obito/sit"
AnchorDesc.TextColor3 = Color3.fromRGB(175, 215, 190)
AnchorDesc.Font = Enum.Font.Gotham
AnchorDesc.TextSize = 11
AnchorDesc.TextXAlignment = Enum.TextXAlignment.Left
AnchorDesc.TextYAlignment = Enum.TextYAlignment.Top
AnchorDesc.Parent = MainFrame

local AnchorBtn = Instance.new("TextButton")
AnchorBtn.Size = UDim2.new(0, 220, 0, 44)
AnchorBtn.Position = UDim2.new(0, 270, 0, 150)
AnchorBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
AnchorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AnchorBtn.Text = "ANCLA PISO: OFF"
AnchorBtn.Font = Enum.Font.GothamBold
AnchorBtn.TextSize = 14
AnchorBtn.Parent = MainFrame

local AnchorCorner = Instance.new("UICorner")
AnchorCorner.CornerRadius = UDim.new(0, 6)
AnchorCorner.Parent = AnchorBtn

-- ==========================================
-- ARRASTRAR VENTANA (MOUSE Y TÁCTIL)
-- ==========================================
local dragging = false
local dragStart, startPos

local function onDragStart(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
	end
end

local function onDragMove(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end

local function onDragEnd(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end

TitleLabel.InputBegan:Connect(onDragStart)
TitleLabel.InputEnded:Connect(onDragEnd)
MainFrame.InputBegan:Connect(onDragStart)
MainFrame.InputEnded:Connect(onDragEnd)
UserInputService.InputChanged:Connect(onDragMove)

-- ==========================================
-- DETECTOR POR PRIMERAS LETRAS Y FLING MOTO/VACÍO
-- ==========================================
local function FindPlayer(partialName)
	if partialName == "" then return nil end
	local search = string.lower(partialName)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local uName = string.lower(plr.Name)
			local dName = string.lower(plr.DisplayName)
			if string.sub(uName, 1, #search) == search or string.sub(dName, 1, #search) == search then
				return plr
			end
		end
	end
	return nil
end

NameBox:GetPropertyChangedSignal("Text"):Connect(function()
	local found = FindPlayer(NameBox.Text)
	TargetPlayer = found
	if found then
		DetectedLabel.Text = "Objetivo: " .. found.DisplayName .. " (@" .. found.Name .. ")"
		DetectedLabel.TextColor3 = Color3.fromRGB(100, 255, 120)
	else
		DetectedLabel.Text = "Objetivo: Ninguno"
		DetectedLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
	end
end)

local SavedCFrame = nil

-- Función auxiliar para mandar al vacío y reiniciar en un instante
local function SendToVoidAndReset(myChar, myRoot, targetTorso)
	local voidY = math.min(Workspace.FallenPartsDestroyHeight - 250, -800)
	local voidPos = Vector3.new(targetTorso.Position.X, voidY, targetTorso.Position.Z)

	-- Empuje instantáneo hacia el vacío profundo en menos de un frame
	for i = 1, 3 do
		if myRoot and myRoot.Parent then
			myRoot.CFrame = CFrame.new(voidPos)
			myRoot.AssemblyLinearVelocity = Vector3.new(0, -999999, 0)
			myRoot.Velocity = Vector3.new(0, -999999, 0)
		end
		RunService.Heartbeat:Wait()
	end

	-- Reinicio inmediato del personaje para completar el ciclo en < 1 segundo
	if myChar then
		local myHum = myChar:FindFirstChildOfClass("Humanoid")
		if myHum then
			myHum.Health = 0
		end
		myChar:BreakJoints()
	end
end

FlingBtn.MouseButton1Click:Connect(function()
	FlingActive = not FlingActive
	if FlingActive then
		if not TargetPlayer then
			FlingActive = false
			DetectedLabel.Text = "¡Escribe un nombre válido primero!"
			return
		end
		FlingBtn.Text = "FLING: ON"
		FlingBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)

		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then SavedCFrame = root.CFrame end

		task.spawn(function()
			local spinAngle = 0
			local voidTriggered = false

			while FlingActive do
				RunService.Heartbeat:Wait()
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local targetChar = TargetPlayer and TargetPlayer.Character
				local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")

				local targetTorso = targetChar and (
					targetChar:FindFirstChild("UpperTorso")
					or targetChar:FindFirstChild("Torso")
					or targetChar:FindFirstChild("HumanoidRootPart")
				)

				if myRoot and targetTorso then
					-- DETECCIÓN INSTANTÁNEA: Si el objetivo se sube a una moto o asiento (Sit o SeatPart)
					if targetHum and (targetHum.Sit or targetHum.SeatPart ~= nil) then
						voidTriggered = true
						FlingActive = false
						SendToVoidAndReset(myChar, myRoot, targetTorso)
						break
					end

					for _, part in ipairs(myChar:GetDescendants()) do
						if part:IsA("BasePart") then
							part.CanCollide = false
						end
					end

					-- Giro rápido en el centro del torso mientras no esté sentado
					spinAngle = spinAngle + math.rad(135)
					local torsoCenter = targetTorso.Position
					local spinCFrame = CFrame.new(torsoCenter) * CFrame.Angles(spinAngle, spinAngle * 1.5, spinAngle)

					myRoot.CFrame = spinCFrame
					myRoot.AssemblyLinearVelocity = Vector3.new(99999, 99999, 99999)
					myRoot.AssemblyAngularVelocity = Vector3.new(99999, 99999, 99999)
					myRoot.Velocity = Vector3.new(99999, 99999, 99999)
					myRoot.RotVelocity = Vector3.new(99999, 99999, 99999)
				else
					if not TargetPlayer or not TargetPlayer.Parent then
						FlingActive = false
						break
					end
				end
			end

			FlingBtn.Text = "FLING: OFF"
			FlingBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)

			-- Solo restaurar posición guardada si no fue enviado al vacío para reiniciar
			if not voidTriggered then
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if myRoot then
					myRoot.AssemblyLinearVelocity = Vector3.zero
					myRoot.AssemblyAngularVelocity = Vector3.zero
					myRoot.Velocity = Vector3.zero
					myRoot.RotVelocity = Vector3.zero
					if SavedCFrame then
						myRoot.CFrame = SavedCFrame
					end
				end
			end
		end)
	else
		FlingBtn.Text = "FLING: OFF"
		FlingBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
	end
end)

-- ==========================================
-- ANCLA PEGADA AL PISO + FANTASMA + WALKFLING
-- ==========================================
local NoclipConn = nil
local FloorAnchorConn = nil
local IsJumping = false

local function applyPhysics()
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")

	if char and AnchorActive and humanoid then
		for _, v in pairs(char:GetDescendants()) do
			if v:IsA("BasePart") then
				v.Massless = false
				v.CustomPhysicalProperties = PhysicalProperties.new(100, 2, 0, 100, 100)
				v.CanCollide = false
				v.CanTouch = false
			end
		end

		humanoid.Sit = true
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	elseif humanoid then
		if char then
			for _, v in pairs(char:GetDescendants()) do
				if v:IsA("BasePart") then
					v.CanTouch = true
				end
			end
		end
		humanoid.Sit = false
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	end
end

UserInputService.JumpRequest:Connect(function()
	if AnchorActive then
		IsJumping = true
		task.delay(0.25, function()
			IsJumping = false
		end)
	end
end)

local function SetAnchorState(state)
	AnchorActive = state

	if AnchorActive then
		AnchorBtn.Text = "ANCLA PISO: ON"
		AnchorBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
		applyPhysics()

		NoclipConn = RunService.Stepped:Connect(function()
			if not AnchorActive then return end
			local c = LocalPlayer.Character
			if not c then return end

			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
					part.CanTouch = false
				end
			end

			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					for _, part in ipairs(plr.Character:GetDescendants()) do
						if part:IsA("BasePart") then
							part.CanCollide = false
							part.CanTouch = false
						end
					end
				end
			end
		end)

		FloorAnchorConn = RunService.Heartbeat:Connect(function()
			if not AnchorActive or FlingActive then return end
			local c = LocalPlayer.Character
			local root = c and c:FindFirstChild("HumanoidRootPart")
			local hum = c and c:FindFirstChildOfClass("Humanoid")

			if root and hum then
				local moveDir = hum.MoveDirection
				local walkSpeed = hum.WalkSpeed
				local currentVel = root.AssemblyLinearVelocity

				local floorVelY = -25
				if IsJumping and currentVel.Y > 0 then
					floorVelY = math.min(currentVel.Y, hum.JumpPower)
				end

				local savedVel = Vector3.new(
					moveDir.X * walkSpeed,
					floorVelY,
					moveDir.Z * walkSpeed
				)

				root.AssemblyLinearVelocity = savedVel
				root.Velocity = savedVel + Vector3.new(0, 0.1, 0)
				root.RotVelocity = Vector3.new(0, 15000, 0)
				root.AssemblyAngularVelocity = Vector3.new(0, 15000, 0)

				RunService.RenderStepped:Wait()
				if root and root.Parent and AnchorActive and not FlingActive then
					root.AssemblyLinearVelocity = savedVel
					root.RotVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end)
	else
		AnchorBtn.Text = "ANCLA PISO: OFF"
		AnchorBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)

		if NoclipConn then NoclipConn:Disconnect() NoclipConn = nil end
		if FloorAnchorConn then FloorAnchorConn:Disconnect() FloorAnchorConn = nil end

		local c = LocalPlayer.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if root then
			root.Velocity = Vector3.zero
			root.RotVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end

		applyPhysics()
	end
end

AnchorBtn.MouseButton1Click:Connect(function()
	SetAnchorState(not AnchorActive)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.L then
		MainFrame.Visible = not MainFrame.Visible
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if AnchorActive then
		applyPhysics()
	end
end)

CloseBtn.MouseButton1Click:Connect(function()
	FlingActive = false
	SetAnchorState(false)
	ScreenGui:Destroy()
end)

print("🛡️ Delta Fling (Detector Moto/Vacío) & Ancla al Piso cargado.")
