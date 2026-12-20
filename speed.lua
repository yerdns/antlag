--==============================================================--
--                🕷️  yerdnaSPEED  🕷️
--     Speed Boost com GUI vermelha e preta (tema de aranha)
--
--  • Q (configurável): liga/desliga o Speed Boost.
--  • Velocidade ajustável na janela: caixa numérica + botões − e +
--    (limite seguro 16–100), aplicada na hora, mesmo com o boost ligado.
--  • Botão "Tecla": clique e aperte a nova tecla (ou o botão do meio
--    do mouse) para trocar o atalho do Speed Boost. Esc cancela.
--  • P: a interface INTEIRA some da tela (sem aba nem ícone) e
--    volta ao apertar P de novo, no mesmo lugar.
--  • Botão "–" (útil no celular): minimiza para a aba 🕷️ SPEED.
--  • Esconder a GUI NUNCA desliga o Speed Boost.
--==============================================================--

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--======================== CONFIG ==============================--

local GUI_NAME = "yerdnaSPEED" -- nome único da GUI (anti-duplicata)

local SPEED = 23.4      -- velocidade inicial
local MIN_SPEED = 16    -- limite mínimo aceito na caixa/botões
local MAX_SPEED = 100   -- limite máximo aceito na caixa/botões
local SPEED_STEP = 1    -- quanto os botões − e + mudam por clique

-- Atalho do Speed Boost. Pode ser uma TECLA (Enum.KeyCode.X) ou um
-- botão do mouse (Enum.UserInputType.MouseButton3 = botão do meio).
-- Obs.: o Roblox só expõe MouseButton1, 2 e 3; os botões laterais
-- (4/5) não chegam ao jogo como entrada própria.
local TOGGLE_SPEED = Enum.KeyCode.Q

-- Atalho que faz a interface INTEIRA sumir/voltar. Mesma regra acima.
local TOGGLE_GUI = Enum.KeyCode.P

--======================== CORES (TEMA) ========================--

local THEME = {
	Red       = Color3.fromRGB(255, 25, 25),   -- vermelho vibrante
	DarkRed   = Color3.fromRGB(160, 0, 0),     -- vermelho escuro
	Black     = Color3.fromRGB(15, 15, 18),    -- preto da borda
	Bg        = Color3.fromRGB(14, 14, 18),    -- fundo principal
	Card      = Color3.fromRGB(24, 24, 30),    -- grafite (cabeçalho/botões)
	Text      = Color3.fromRGB(245, 245, 245), -- texto principal
	Accent    = Color3.fromRGB(255, 45, 45),   -- destaques/labels
	TrackOff  = Color3.fromRGB(40, 40, 46),    -- toggle desligado
	Knob      = Color3.fromRGB(245, 245, 245), -- bolinha do toggle
	SubText   = Color3.fromRGB(150, 150, 160),
}

-- Gradiente animado vermelho ↔ preto (borda da janela e da aba)
local RED_BLACK = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, THEME.Red),
	ColorSequenceKeypoint.new(0.30, THEME.DarkRed),
	ColorSequenceKeypoint.new(0.50, THEME.Black),
	ColorSequenceKeypoint.new(0.70, THEME.DarkRed),
	ColorSequenceKeypoint.new(1.00, THEME.Red),
})

--==================== LIMPEZA AO REEXECUTAR ====================--
-- Fecha a execução anterior por completo: GUI, conexões E o loop de
-- velocidade antigo (senão dois loops rodariam ao mesmo tempo).
-- Também fecha as versões antigas (UNJAPS / ChilliBoost).

local env = (type(getgenv) == "function" and getgenv()) or _G
for _, key in ipairs({ "yerdnaSPEEDCleanup", "UnjapsSpeedHubCleanup" }) do
	if type(env[key]) == "function" then
		pcall(env[key])
	end
end
for _, name in ipairs({ GUI_NAME, "UnjapsSpeedHub", "ChilliBoost29", "ChilliBoost unjaps" }) do
	local old = playerGui:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local connections = {}
local function track(conn)
	connections[#connections + 1] = conn
	return conn
end

local Enabled = false
local SpeedConn = nil

--======================== GUI PRINCIPAL =========================--

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local GUI_WIDTH = 250
local TITLE_HEIGHT = 25
local PADDING = 8
local BUTTON_HEIGHT = 45
local SPEED_LABEL_HEIGHT = 20
local FOOTER_HEIGHT = 18
local ROW_HEIGHT = 28 -- linha da velocidade e linha da tecla

-- Posição vertical de cada linha da janela
local Y_SPEED_LABEL = TITLE_HEIGHT + PADDING
local Y_SPEED_ROW   = Y_SPEED_LABEL + SPEED_LABEL_HEIGHT + PADDING
local Y_TOGGLE_BTN  = Y_SPEED_ROW + ROW_HEIGHT + PADDING
local Y_KEY_ROW     = Y_TOGGLE_BTN + BUTTON_HEIGHT + PADDING
local Y_FOOTER      = Y_KEY_ROW + ROW_HEIGHT + PADDING

local GUI_INNER_HEIGHT = Y_FOOTER + FOOTER_HEIGHT + PADDING
local GUI_OUTER_HEIGHT = GUI_INNER_HEIGHT + 6

local mainGuiFrame = Instance.new("Frame")
mainGuiFrame.Name = "MainFrame"
mainGuiFrame.Size = UDim2.new(0, GUI_WIDTH, 0, GUI_OUTER_HEIGHT)
mainGuiFrame.AnchorPoint = Vector2.new(1, 0)
mainGuiFrame.Position = UDim2.new(1, -10, 0, 205)
mainGuiFrame.BackgroundColor3 = THEME.Bg
mainGuiFrame.BorderSizePixel = 0
mainGuiFrame.Parent = screenGui
Instance.new("UICorner", mainGuiFrame).CornerRadius = UDim.new(0, 12)

-- Borda: frame branco tingido pelo gradiente vermelho/preto
local borderFrame = Instance.new("Frame")
borderFrame.Size = UDim2.new(1, 0, 1, 0)
borderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
borderFrame.BorderSizePixel = 0
borderFrame.Parent = mainGuiFrame
Instance.new("UICorner", borderFrame).CornerRadius = UDim.new(0, 12)

local borderGradient = Instance.new("UIGradient")
borderGradient.Color = RED_BLACK
borderGradient.Parent = borderFrame

local innerFrame = Instance.new("Frame")
innerFrame.Size = UDim2.new(1, -6, 1, -6)
innerFrame.Position = UDim2.new(0, 3, 0, 3)
innerFrame.BackgroundColor3 = THEME.Bg
innerFrame.BorderSizePixel = 0
innerFrame.ClipsDescendants = true
innerFrame.Parent = borderFrame
Instance.new("UICorner", innerFrame).CornerRadius = UDim.new(0, 10)

--================== DETALHES DE ARANHA (FUNDO) ==================--
-- Ficam ATRÁS dos textos/botões (ZIndex 0) e bem transparentes.

local function decor(text, size, position, anchor, transparency, rotation)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextSize = size
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = THEME.Text
	label.TextTransparency = transparency
	label.Size = UDim2.new(0, size + 6, 0, size + 6)
	label.Position = position
	label.AnchorPoint = anchor
	label.Rotation = rotation or 0
	label.ZIndex = 0
	label.Parent = innerFrame
	return label
end

-- Teias nos cantos de baixo
decor("🕸️", 34, UDim2.new(1, 6, 1, 6), Vector2.new(1, 1), 0.82, 0)
decor("🕸️", 26, UDim2.new(0, -6, 1, 6), Vector2.new(0, 1), 0.88, 90)

-- Aranha pendurada num fio, descendo do cabeçalho (lado direito)
local thread = Instance.new("Frame")
thread.Size = UDim2.new(0, 1, 0, 10)
thread.AnchorPoint = Vector2.new(0.5, 0)
thread.Position = UDim2.new(1, -20, 0, TITLE_HEIGHT)
thread.BackgroundColor3 = THEME.DarkRed
thread.BackgroundTransparency = 0.2
thread.BorderSizePixel = 0
thread.ZIndex = 0
thread.Parent = innerFrame

local hangingSpider = decor("🕷️", 13, UDim2.new(1, -20, 0, TITLE_HEIGHT + 8), Vector2.new(0.5, 0), 0.15, 0)

--======================== CABEÇALHO ============================--

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, TITLE_HEIGHT)
titleLabel.Text = "🕷️ yerdnaSPEED 🕷️"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextColor3 = THEME.Text
titleLabel.BackgroundColor3 = THEME.Card
titleLabel.BorderSizePixel = 0
titleLabel.Active = true
titleLabel.ZIndex = 2
titleLabel.Parent = innerFrame
Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 8)

-- Linha vermelha sob o cabeçalho
local titleLine = Instance.new("Frame")
titleLine.Size = UDim2.new(1, -16, 0, 1)
titleLine.Position = UDim2.new(0, 8, 0, TITLE_HEIGHT - 1)
titleLine.BackgroundColor3 = THEME.Accent
titleLine.BackgroundTransparency = 0.25
titleLine.BorderSizePixel = 0
titleLine.ZIndex = 2
titleLine.Parent = innerFrame

-- Botão "–" (minimizar para a aba) no topo, por cima do título
local hideBtn = Instance.new("TextButton")
hideBtn.Name = "Hide"
hideBtn.Size = UDim2.new(0, 22, 0, 19)
hideBtn.AnchorPoint = Vector2.new(1, 0.5)
hideBtn.Position = UDim2.new(1, -4, 0, TITLE_HEIGHT / 2)
hideBtn.Text = "–"
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 16
hideBtn.TextColor3 = THEME.Accent
hideBtn.BackgroundColor3 = THEME.Bg
hideBtn.AutoButtonColor = true
hideBtn.ZIndex = 3
hideBtn.Parent = innerFrame
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local hideStroke = Instance.new("UIStroke")
hideStroke.Color = THEME.DarkRed
hideStroke.Thickness = 1
hideStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
hideStroke.Parent = hideBtn

--===================== VALOR DA VELOCIDADE =====================--

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -PADDING * 2 - 24, 0, SPEED_LABEL_HEIGHT)
speedLabel.Position = UDim2.new(0, PADDING, 0, Y_SPEED_LABEL)
speedLabel.Text = "Speed Value: " .. tostring(SPEED)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 14
speedLabel.TextColor3 = THEME.Accent
speedLabel.BackgroundTransparency = 1
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.ZIndex = 2
speedLabel.Parent = innerFrame

--======================== BOTÃO =========================--

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(1, -PADDING * 2, 0, BUTTON_HEIGHT)
speedBtn.Position = UDim2.new(0, PADDING, 0, Y_TOGGLE_BTN)
speedBtn.BackgroundColor3 = THEME.Card
speedBtn.AutoButtonColor = false
speedBtn.Text = ""
speedBtn.ZIndex = 2
speedBtn.Parent = innerFrame
Instance.new("UICorner", speedBtn).CornerRadius = UDim.new(0, 8)

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = THEME.DarkRed
btnStroke.Thickness = 1
btnStroke.Transparency = 0.3
btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
btnStroke.Parent = speedBtn

-- Nome legível do atalho (tecla ou botão do mouse)
local function bindName(bind)
	if bind.EnumType == Enum.UserInputType then
		local names = { MouseButton1 = "Mouse1", MouseButton2 = "Mouse2", MouseButton3 = "Mouse3" }
		return names[bind.Name] or bind.Name
	end
	return bind.Name
end

local speedText = Instance.new("TextLabel")
speedText.Size = UDim2.new(1, -70, 1, 0)
speedText.Position = UDim2.new(0, 8, 0, 0)
speedText.Text = "Speed Boost (" .. bindName(TOGGLE_SPEED) .. "): OFF"
speedText.Font = Enum.Font.GothamBold
speedText.TextSize = 14
speedText.TextColor3 = THEME.Text
speedText.BackgroundTransparency = 1
speedText.TextXAlignment = Enum.TextXAlignment.Left
speedText.ZIndex = 3
speedText.Parent = speedBtn

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -PADDING * 2, 0, FOOTER_HEIGHT)
footer.Position = UDim2.new(0, PADDING, 0, Y_FOOTER)
footer.BackgroundTransparency = 1
footer.Text = "🕸️ yerdnaSPEED • " .. bindName(TOGGLE_GUI) .. ": ocultar/mostrar"
footer.TextColor3 = THEME.Accent
footer.Font = Enum.Font.GothamBold
footer.TextSize = 12
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.ZIndex = 2
footer.Parent = innerFrame

--=================== CONTROLE DE VELOCIDADE =====================--
-- [ − ] [ 23.4 ] [ + ]          16 – 100

local function smallButton(text, position, size)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = THEME.Accent
	b.BackgroundColor3 = THEME.Card
	b.AutoButtonColor = true
	b.ZIndex = 2
	b.Parent = innerFrame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke")
	st.Color = THEME.DarkRed
	st.Thickness = 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = b
	return b, st
end

local minusBtn = smallButton("−", UDim2.new(0, PADDING, 0, Y_SPEED_ROW), UDim2.new(0, ROW_HEIGHT, 0, ROW_HEIGHT))

local speedBox = Instance.new("TextBox")
speedBox.Name = "SpeedBox"
speedBox.Size = UDim2.new(0, 70, 0, ROW_HEIGHT)
speedBox.Position = UDim2.new(0, PADDING + ROW_HEIGHT + 6, 0, Y_SPEED_ROW)
speedBox.BackgroundColor3 = THEME.Bg
speedBox.Text = tostring(SPEED)
speedBox.PlaceholderText = tostring(MIN_SPEED) .. "-" .. tostring(MAX_SPEED)
speedBox.PlaceholderColor3 = THEME.SubText
speedBox.TextColor3 = THEME.Text
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 14
speedBox.ClearTextOnFocus = false
speedBox.ZIndex = 2
speedBox.Parent = innerFrame
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 7)

local boxStroke = Instance.new("UIStroke")
boxStroke.Color = THEME.DarkRed
boxStroke.Thickness = 1
boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
boxStroke.Parent = speedBox

local plusBtn = smallButton("+", UDim2.new(0, PADDING + ROW_HEIGHT + 6 + 70 + 6, 0, Y_SPEED_ROW), UDim2.new(0, ROW_HEIGHT, 0, ROW_HEIGHT))

local rangeLabel = Instance.new("TextLabel")
rangeLabel.Size = UDim2.new(1, -(PADDING + ROW_HEIGHT * 2 + 70 + 12 + 6) - PADDING, 0, ROW_HEIGHT)
rangeLabel.Position = UDim2.new(0, PADDING + ROW_HEIGHT * 2 + 70 + 12 + 6, 0, Y_SPEED_ROW)
rangeLabel.BackgroundTransparency = 1
rangeLabel.Text = MIN_SPEED .. " – " .. MAX_SPEED
rangeLabel.TextColor3 = THEME.SubText
rangeLabel.Font = Enum.Font.Gotham
rangeLabel.TextSize = 11
rangeLabel.TextXAlignment = Enum.TextXAlignment.Right
rangeLabel.ZIndex = 2
rangeLabel.Parent = innerFrame

--====================== LINHA DA TECLA (KEYBIND) ======================--
-- Tecla do Speed:            [ Q ]

local keyTitle = Instance.new("TextLabel")
keyTitle.Size = UDim2.new(0, 104, 0, ROW_HEIGHT)
keyTitle.Position = UDim2.new(0, PADDING, 0, Y_KEY_ROW)
keyTitle.BackgroundTransparency = 1
keyTitle.Text = "Tecla do Speed:"
keyTitle.TextColor3 = THEME.Text
keyTitle.Font = Enum.Font.GothamBold
keyTitle.TextSize = 13
keyTitle.TextXAlignment = Enum.TextXAlignment.Left
keyTitle.ZIndex = 2
keyTitle.Parent = innerFrame

local keyBtn, keyStroke = smallButton("", UDim2.new(0, PADDING + 108, 0, Y_KEY_ROW), UDim2.new(1, -(PADDING + 108) - PADDING, 0, ROW_HEIGHT))
keyBtn.Name = "KeybindButton"
keyBtn.TextColor3 = THEME.Text
keyBtn.TextScaled = true -- textos longos encolhem em vez de vazar

local keyTextLimit = Instance.new("UITextSizeConstraint")
keyTextLimit.MaxTextSize = 13
keyTextLimit.MinTextSize = 8
keyTextLimit.Parent = keyBtn

local keyPadding = Instance.new("UIPadding")
keyPadding.PaddingLeft = UDim.new(0, 4)
keyPadding.PaddingRight = UDim.new(0, 4)
keyPadding.Parent = keyBtn

--======================== TOGGLE =========================--

local TRACK_W, CIRCLE_W = 53, 18

local toggleTrack = Instance.new("Frame")
toggleTrack.Size = UDim2.new(0, TRACK_W, 0, 25)
toggleTrack.Position = UDim2.new(1, -8, 0.5, 0)
toggleTrack.AnchorPoint = Vector2.new(1, 0.5)
toggleTrack.BackgroundColor3 = THEME.TrackOff
toggleTrack.BorderSizePixel = 0
toggleTrack.ZIndex = 3
toggleTrack.Parent = speedBtn
Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)

local trackStroke = Instance.new("UIStroke")
trackStroke.Color = THEME.Black
trackStroke.Thickness = 1
trackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
trackStroke.Parent = toggleTrack

local toggleCircle = Instance.new("Frame")
toggleCircle.Size = UDim2.new(0, CIRCLE_W, 0, CIRCLE_W)
toggleCircle.Position = UDim2.new(0, 4, 0.5, 0)
toggleCircle.AnchorPoint = Vector2.new(0, 0.5)
toggleCircle.BackgroundColor3 = THEME.Knob
toggleCircle.BorderSizePixel = 0
toggleCircle.ZIndex = 4
toggleCircle.Parent = toggleTrack
Instance.new("UICorner", toggleCircle).CornerRadius = UDim.new(1, 0)

local knobStroke = Instance.new("UIStroke")
knobStroke.Color = THEME.Black
knobStroke.Thickness = 1.5
knobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
knobStroke.Parent = toggleCircle

--=================== ABA FLUTUANTE (botão "–") ===================--

local miniTab = Instance.new("TextButton")
miniTab.Name = "MiniTab"
miniTab.Size = UDim2.new(0, 110, 0, 30)
miniTab.AnchorPoint = Vector2.new(1, 0)
miniTab.Position = UDim2.new(1, -10, 0, 205)
miniTab.BackgroundColor3 = THEME.Bg
miniTab.AutoButtonColor = false
miniTab.Text = "🕷️ SPEED"
miniTab.Font = Enum.Font.GothamBold
miniTab.TextSize = 13
miniTab.TextColor3 = THEME.Text
miniTab.Visible = false
miniTab.Parent = screenGui
Instance.new("UICorner", miniTab).CornerRadius = UDim.new(0, 10)

local miniStroke = Instance.new("UIStroke")
miniStroke.Thickness = 2
miniStroke.Color = Color3.fromRGB(255, 255, 255)
miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
miniStroke.Parent = miniTab

local miniGradient = Instance.new("UIGradient")
miniGradient.Color = RED_BLACK
miniGradient.Parent = miniStroke

--=================== ANIMAÇÕES (BORDA + ARANHA) ===================--
-- Uma única conexão: gira o gradiente e balança a aranha no fio.

local spiderTime = 0
track(RunService.Heartbeat:Connect(function(dt)
	local r = (borderGradient.Rotation + dt * 60) % 360
	borderGradient.Rotation = r
	miniGradient.Rotation = r

	spiderTime += dt
	local drop = 2 + math.sin(spiderTime * 1.6) * 2 -- sobe/desce 0–4 px
	thread.Size = UDim2.new(0, 1, 0, 9 + drop)
	hangingSpider.Position = UDim2.new(1, -20, 0, TITLE_HEIGHT + 7 + drop)
end))

--==================== ARRASTAR (PC + MOBILE) ====================--
-- onClick (opcional): chamado se o toque/clique não virou arraste.

local function makeDraggable(handle, target, onClick)
	local dragging = false
	local moved = false
	local dragInput, dragStart, startPos

	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = true
		moved = false
		dragInput = input
		dragStart = input.Position
		startPos = target.Position

		local endConn
		endConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				endConn:Disconnect()
				if dragging then
					dragging = false
					if not moved and onClick then
						onClick()
					end
				end
			end
		end)
	end))

	track(handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end))

	track(UIS.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input ~= dragInput and input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - dragStart
		if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
			moved = true
		end
		if moved then
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
end

--======================== ANIMAÇÃO DO TOGGLE =========================--

local function UpdateToggle(active)
	local trackColor = active and THEME.Red or THEME.TrackOff
	local finalX = active and (TRACK_W - CIRCLE_W - 4) or 4

	TweenService:Create(toggleTrack, TweenInfo.new(0.25), {
		BackgroundColor3 = trackColor,
	}):Play()

	TweenService:Create(toggleCircle, TweenInfo.new(0.25), {
		Position = UDim2.new(0, finalX, 0.5, 0),
	}):Play()

	btnStroke.Color = active and THEME.Red or THEME.DarkRed
	speedText.Text = "Speed Boost (" .. bindName(TOGGLE_SPEED) .. "): " .. (active and "ON" or "OFF")

	-- A aba flutuante mostra o estado mesmo com a janela minimizada
	miniTab.Text = active and "🕷️ SPEED ON" or "🕷️ SPEED"
	miniTab.TextColor3 = active and THEME.Accent or THEME.Text
end

--==================== MOTOR DE VELOCIDADE ======================--

local function StartSpeed()
	if SpeedConn then
		return
	end

	SpeedConn = RunService.RenderStepped:Connect(function()
		local char = player.Character
		if not char then
			return
		end

		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or not hrp then
			return
		end

		local dir = hum.MoveDirection
		if dir.Magnitude > 0 then
			local vy = hrp.AssemblyLinearVelocity.Y
			hrp.AssemblyLinearVelocity = Vector3.new(dir.X * SPEED, vy, dir.Z * SPEED)
		end

		hrp.AssemblyAngularVelocity = Vector3.zero
	end)
end

local function StopSpeed()
	if SpeedConn then
		SpeedConn:Disconnect()
		SpeedConn = nil
	end
end

local function Toggle()
	Enabled = not Enabled
	UpdateToggle(Enabled)

	if Enabled then
		StartSpeed()
	else
		StopSpeed()
	end
end

--==================== OCULTAR / MOSTRAR ======================--
-- Só muda a visibilidade: Enabled e SpeedConn não são tocados.

-- Botão "–": janela ↔ aba flutuante (o ScreenGui continua ligado).
local function SetHidden(hidden)
	mainGuiFrame.Visible = not hidden
	miniTab.Visible = hidden
end

-- Tecla P: some TUDO (janela, aba e botões) desligando o ScreenGui.
-- Posições não são alteradas, então tudo volta exatamente onde estava.
-- Ao voltar, a janela completa aparece (mesmo se estava minimizada).
local function ToggleFullHide()
	if screenGui.Enabled then
		screenGui.Enabled = false
	else
		SetHidden(false)
		screenGui.Enabled = true
	end
end

--==================== VALORES PADRÃO AO NASCER ======================--

track(player.CharacterAdded:Connect(function(char)
	task.wait(0.3)

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
end))

--==================== AJUSTE DE VELOCIDADE ======================--
-- O motor lê SPEED a cada frame: mudar o valor vale na hora, mesmo
-- com o Speed Boost ligado (nada é reiniciado).

local function formatSpeed(value)
	if value == math.floor(value) then
		return tostring(math.floor(value))
	end
	return string.format("%.1f", value)
end

-- Aceita só números; letras/vazio/NaN mantêm o valor atual.
-- Retorna o valor aplicado.
local function SetSpeed(value)
	local n = tonumber(value)
	if n and n == n and n ~= math.huge and n ~= -math.huge then
		n = math.clamp(n, MIN_SPEED, MAX_SPEED)
		SPEED = math.floor(n * 10 + 0.5) / 10 -- 1 casa decimal
	end
	speedLabel.Text = "Speed Value: " .. formatSpeed(SPEED)
	speedBox.Text = formatSpeed(SPEED)
	return SPEED
end

-- Enquanto digita: deixa só dígitos e um ponto (vírgula vira ponto)
local filtering = false
track(speedBox:GetPropertyChangedSignal("Text"):Connect(function()
	if filtering then
		return
	end
	local raw = speedBox.Text
	local clean = string.gsub(raw, ",", ".")
	clean = string.gsub(clean, "[^%d%.]", "")
	local firstDot = string.find(clean, ".", 1, true)
	if firstDot then
		clean = string.sub(clean, 1, firstDot) .. string.gsub(string.sub(clean, firstDot + 1), "%.", "")
	end
	if #clean > 5 then
		clean = string.sub(clean, 1, 5)
	end
	if clean ~= raw then
		filtering = true
		speedBox.Text = clean
		filtering = false
	end
end))

track(speedBox.Focused:Connect(function()
	boxStroke.Color = THEME.Red
end))

-- Enter ou clicar fora: aplica (inválido/vazio volta ao valor atual)
track(speedBox.FocusLost:Connect(function()
	boxStroke.Color = THEME.DarkRed
	SetSpeed(speedBox.Text)
end))

track(minusBtn.MouseButton1Click:Connect(function()
	SetSpeed(SPEED - SPEED_STEP)
end))

track(plusBtn.MouseButton1Click:Connect(function()
	SetSpeed(SPEED + SPEED_STEP)
end))

--==================== TROCA DA TECLA (KEYBIND) ======================--
-- Clique no botão → "Pressione uma tecla..." → a próxima tecla do
-- teclado (ou o botão do meio do mouse) vira o atalho do Speed Boost.
--  • Esc ou clicar no botão de novo: cancela.
--  • A tecla de ocultar (P) não é aceita e não oculta a GUI durante a
--    captura.
--  • Botão esquerdo/direito do mouse não são aceitos (cliques e câmera).
--  • Sem resposta em 10 s: cancela sozinho.

local capturing = false
local captureToken = 0

local function refreshKeyButton()
	if capturing then
		keyBtn.Text = "Pressione uma tecla..."
		keyBtn.TextColor3 = THEME.Accent
		keyStroke.Color = THEME.Red
	else
		keyBtn.Text = bindName(TOGGLE_SPEED) .. "  •  mudar"
		keyBtn.TextColor3 = THEME.Text
		keyStroke.Color = THEME.DarkRed
	end
end

local function refreshSpeedText()
	speedText.Text = "Speed Boost (" .. bindName(TOGGLE_SPEED) .. "): " .. (Enabled and "ON" or "OFF")
end

local function StopCapture()
	capturing = false
	captureToken += 1
	refreshKeyButton()
end

local function StartCapture()
	capturing = true
	captureToken += 1
	local token = captureToken
	refreshKeyButton()
	task.delay(10, function()
		if capturing and captureToken == token then
			StopCapture()
		end
	end)
end

-- Converte a entrada num atalho válido (ou nil se não serve).
local function inputToBind(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode ~= Enum.KeyCode.Unknown then
			return input.KeyCode
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
		return Enum.UserInputType.MouseButton3
	end
	return nil
end

local function flashKeyMessage(text)
	keyBtn.Text = text
	keyBtn.TextColor3 = THEME.Accent
end

track(keyBtn.MouseButton1Click:Connect(function()
	if capturing then
		StopCapture()
	else
		StartCapture()
	end
end))

--==================== CONTROLES ======================--

-- Aceita tecla (KeyCode) ou botão do mouse (UserInputType) sem erro.
local function inputMatches(input, bind)
	if bind.EnumType == Enum.KeyCode then
		return input.KeyCode == bind
	elseif bind.EnumType == Enum.UserInputType then
		return input.UserInputType == bind
	end
	return false
end

track(speedBtn.MouseButton1Click:Connect(Toggle))
track(hideBtn.MouseButton1Click:Connect(function()
	SetHidden(true)
end))

makeDraggable(titleLabel, mainGuiFrame)
makeDraggable(miniTab, miniTab, function()
	SetHidden(false) -- toque/clique sem arrastar = reabrir
end)

-- ÚNICA conexão de teclado/mouse do script
track(UIS.InputBegan:Connect(function(input, gameProcessed)
	-- Modo de captura da tecla: tem prioridade sobre P e sobre o Speed
	if capturing then
		if input.KeyCode == Enum.KeyCode.Escape then
			StopCapture()
			return
		end
		local bind = inputToBind(input)
		if not bind then
			return -- clique/toque/movimento: continua esperando
		end
		if bind == TOGGLE_GUI then
			flashKeyMessage(bindName(TOGGLE_GUI) .. " é a tecla de ocultar • outra")
			return -- continua esperando, sem ocultar a GUI
		end
		TOGGLE_SPEED = bind
		StopCapture()
		refreshSpeedText()
		return -- esta tecla NÃO liga/desliga o Speed agora
	end

	if gameProcessed then
		return -- digitando no chat / na caixa de velocidade etc.
	end
	if inputMatches(input, TOGGLE_GUI) then
		ToggleFullHide()
	elseif inputMatches(input, TOGGLE_SPEED) then
		Toggle()
	end
end))

--==================== LIMPEZA ======================--

local cleaned = false
local function Cleanup()
	if cleaned then
		return
	end
	cleaned = true
	StopSpeed()
	Enabled = false
	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	table.clear(connections)
	if screenGui.Parent then
		screenGui:Destroy()
	end
	if env.yerdnaSPEEDCleanup == Cleanup then
		env.yerdnaSPEEDCleanup = nil
	end
end

env.yerdnaSPEEDCleanup = Cleanup
screenGui.Destroying:Connect(Cleanup)

--==================== INICIALIZAÇÃO ======================--

SetSpeed(SPEED)
refreshKeyButton()
UpdateToggle(false)
SetHidden(false)
screenGui.Enabled = true
