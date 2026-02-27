-- =========================
-- TOGGLE PLAYER ESP
-- =========================

if _G.PlayerESP then
	_G.PlayerESP.Enabled = false
	
	-- borrar todos los ESP existentes
	for _, plr in pairs(game:GetService("Players"):GetPlayers()) do
		if plr.Character then
			for _, v in ipairs(plr.Character:GetDescendants()) do
				if v.Name == "PlayerESP"
				or v.Name == "ESP_TEXT"
				or v.Name == "ESP_DISTANCE" then
					v:Destroy()
				end
			end
		end
	end
	
	_G.PlayerESP = nil
	return
end

_G.PlayerESP = {Enabled = true}

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local COLOR = Color3.fromRGB(0,255,0)

--------------------------------------------------
-- Crear ESP
--------------------------------------------------
local function createESP(player)

	if player == LocalPlayer then return end

	local function setup(character)
		if not _G.PlayerESP or not _G.PlayerESP.Enabled then return end
		if not character then return end
		if character:FindFirstChild("PlayerESP") then return end

		local hrp = character:WaitForChild("HumanoidRootPart",5)
		if not hrp then return end

		-- Highlight
		local highlight = Instance.new("Highlight")
		highlight.Name = "PlayerESP"
		highlight.FillColor = COLOR
		highlight.OutlineColor = COLOR
		highlight.FillTransparency = 0.5
		highlight.Parent = character

		-- Billboard superior
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "ESP_TEXT"
		billboard.AlwaysOnTop = true
		billboard.Size = UDim2.new(0,200,0,120)
		billboard.StudsOffset = Vector3.new(0,3,0)
		billboard.Parent = hrp

		local escapesText = Instance.new("TextLabel")
		escapesText.Size = UDim2.new(1,0,0,20)
		escapesText.BackgroundTransparency = 1
		escapesText.TextSize = 14
		escapesText.Font = Enum.Font.SourceSansBold
		escapesText.TextColor3 = COLOR
		escapesText.TextStrokeTransparency = 0
		escapesText.TextStrokeColor3 = Color3.new(0,0,0)
		escapesText.Text = "Escapes: ?"
		escapesText.Parent = billboard

		local nameText = escapesText:Clone()
		nameText.Position = UDim2.new(0,0,0,20)
		nameText.Text = player.DisplayName
		nameText.Parent = billboard

		-- Distancia abajo
		local distanceBill = Instance.new("BillboardGui")
		distanceBill.Name = "ESP_DISTANCE"
		distanceBill.AlwaysOnTop = true
		distanceBill.Size = UDim2.new(0,200,0,40)
		distanceBill.StudsOffset = Vector3.new(0,-3,0)
		distanceBill.Parent = hrp

		local distanceText = Instance.new("TextLabel")
		distanceText.Size = UDim2.new(1,0,1,0)
		distanceText.BackgroundTransparency = 1
		distanceText.TextSize = 14
		distanceText.Font = Enum.Font.SourceSansBold
		distanceText.TextColor3 = COLOR
		distanceText.TextStrokeTransparency = 0
		distanceText.TextStrokeColor3 = Color3.new(0,0,0)
		distanceText.Text = "0m"
		distanceText.Parent = distanceBill

		-- Update loop
		RunService.RenderStepped:Connect(function()

			if not _G.PlayerESP or not _G.PlayerESP.Enabled then return end
			if not character.Parent then return end

			local myChar = LocalPlayer.Character
			if not myChar then return end

			local myHRP = myChar:FindFirstChild("HumanoidRootPart")
			if not myHRP then return end

			local dist = (myHRP.Position - hrp.Position).Magnitude
			distanceText.Text = math.floor(dist).."m"

			local stats = player:FindFirstChild("leaderstats")
			if stats then
				local escapes = stats:FindFirstChild("Escapes")
				if escapes then
					escapesText.Text = "Escapes: "..escapes.Value
				end
			end
		end)
	end

	if player.Character then
		setup(player.Character)
	end

	player.CharacterAdded:Connect(setup)
end

--------------------------------------------------
-- Aplicar a jugadores
--------------------------------------------------
for _,plr in pairs(Players:GetPlayers()) do
	createESP(plr)
end

Players.PlayerAdded:Connect(createESP)
