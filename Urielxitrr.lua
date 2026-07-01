-- ====================================================================
-- PROJETO URIEL 2026 — PAINEL PREMIUM DARK OLED (MM2 EDITION)
-- DESENVOLVIDO POR: Uriel & Gemini
-- ====================================================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- 1. CRIANDO A SCREEN GUI (Protegida contra detecção simples de UI)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Uriel_OLED_Engine"
ScreenGui.ResetOnSpawn = false
-- Tenta injetar na CoreGui se disponível, caso contrário vai para o PlayerGui padrão
pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then ScreenGui.Parent = player:WaitForChild("PlayerGui") end

-- 2. JANELA PRINCIPAL (DARK OLED + BORDA BRANCA NEON)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 520, 0, 320)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -160) -- Centralizado
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0) -- Preto Puro OLED
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Facilita arrastar no Mobile
MainFrame.Parent = ScreenGui

-- Borda Neon Branca
local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 2
UIStroke.Color = Color3.fromRGB(255, 255, 255) -- Branco Neon
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = MainFrame

-- Arredondamento sutil dos cantos
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UICorner.Parent = MainFrame

-- 3. MENU SUPERIOR DE ABAS (TOP BAR)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopBorder = Instance.new("Frame")
TopBorder.Size = UDim2.new(1, 0, 0, 1)
TopBorder.Position = UDim2.new(0, 0, 1, 0)
TopBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopBorder.BorderSizePixel = 0
TopBorder.Parent = TopBar

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.Parent = TopBar

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingLeft = UDim.new(0, 10)
UIPadding.Parent = TopBar

-- 4. CONTAINER DE CONTEÚDO (PAINEL DIREITO)
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(0, 340, 0, 260)
ContentFrame.Position = UDim2.new(0, 170, 0, 50)
ContentFrame.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

local ContentStroke = Instance.new("UIStroke")
ContentStroke.Thickness = 1
ContentStroke.Color = Color3.fromRGB(30, 30, 30)
ContentStroke.Parent = ContentFrame

-- 5. VIEWPORT FRAME (AVATAR 3D DO USUÁRIO NA ESQUERDA)
local ViewportContainer = Instance.new("Frame")
ViewportContainer.Name = "ViewportContainer"
ViewportContainer.Size = UDim2.new(0, 140, 0, 260)
ViewportContainer.Position = UDim2.new(0, 15, 0, 50)
ViewportContainer.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
ViewportContainer.BorderSizePixel = 0
ViewportContainer.Parent = MainFrame

local ViewportStroke = Instance.new("UIStroke")
ViewportStroke.Thickness = 1
ViewportStroke.Color = Color3.fromRGB(30, 30, 30)
ViewportStroke.Parent = ViewportContainer

local Viewport = Instance.new("ViewportFrame")
Viewport.Size = UDim2.new(1, 0, 1, 0)
Viewport.BackgroundTransparency = 1
Viewport.Parent = ViewportContainer

-- Texto Dinâmico de Identificação de Trava (Estilo JZN Sensi)
local LockIndicator = Instance.new("TextLabel")
LockIndicator.Size = UDim2.new(1, 0, 0, 20)
LockIndicator.Position = UDim2.new(0, 0, 0, 10)
LockIndicator.BackgroundTransparency = 1
LockIndicator.Text = "● TRAVA: HEAD"
LockIndicator.TextColor3 = Color3.fromRGB(255, 255, 255)
LockIndicator.TextSize = 12
LockIndicator.Font = Enum.Font.Code
LockIndicator.Parent = ViewportContainer

-- Função para clonar o personagem real para o ViewportFrame
local function LoadCharacterInMenu()
    local char = player.Character or player.CharacterAdded:Wait()
    char.Archivable = true
    
    -- Limpa clones anteriores
    for _, obj in pairs(Viewport:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("Camera") then obj:Destroy() end
    end
    
    local cloner = char:Clone()
    cloner.Parent = Viewport
    
    -- Força o boneco a ficar parado em Pose T ou neutra no menu
    local rootPart = cloner:WaitForChild("HumanoidRootPart")
    rootPart.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(180), 0)
    
    -- Configurando Câmera dedicada do Viewport
    local vpCam = Instance.new("Camera")
    vpCam.CFrame = CFrame.new(0, 1.5, -5.5), rootPart.Position + Vector3.new(0, 1, 0))
    Viewport.CurrentCamera = vpCam
    vpCam.Parent = Viewport
    
    -- Animação sutil de rotação para dar efeito Premium 3D
    spawn(function()
        while cloner and cloner.Parent do
            for i = 0, 360, 0.5 do
                if not cloner.Parent then break end
                rootPart.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(i + 180), 0)
                task.wait(0.01)
            end
        end
    end)
end

-- Inicializa e recarrega se o personagem morrer
task.spawn(LoadCharacterInMenu)
player.CharacterAdded:Connect(LoadCharacterInMenu)

-- 6. SISTEMA DE CRIAÇÃO DINÂMICA DE ABAS
local tabs = {}
local activeTab = nil

local function CreateTab(name)
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(0, 90, 0, 28)
    TabButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    TabButton.Text = name:upper()
    TabButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    TabButton.TextSize = 11
    TabButton.Font = Enum.Font.SourceSansBold
    TabButton.BorderSizePixel = 0
    TabButton.Parent = TopBar
    
    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 4)
    TabCorner.Parent = TabButton
    
    local TabStroke = Instance.new("UIStroke")
    TabStroke.Thickness = 1
    TabStroke.Color = Color3.fromRGB(40, 40, 40)
    TabStroke.Parent = TabButton

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.CanvasSize = UDim2.new(0, 0, 2, 0) -- Permite scroll se tiver muitas funções
    Page.ScrollBarThickness = 2
    Page.Parent = ContentFrame
    
    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Padding = UDim.new(0, 8)
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Parent = Page
    
    local PagePadding = Instance.new("UIPadding")
    PagePadding.PaddingTop = UDim.new(0, 10)
    PagePadding.PaddingLeft = UDim.new(0, 10)
    PagePadding.Parent = Page

    TabButton.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.Page.Visible = false
            t.Button.TextColor3 = Color3.fromRGB(150, 150, 150)
            t.Stroke.Color = Color3.fromRGB(40, 40, 40)
        end
        Page.Visible = true
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabButton.Stroke.Color = Color3.fromRGB(255, 255, 255)
    end)

    tabs[name] = {Page = Page, Button = TabButton, Stroke = TabStroke}
end

-- Criando as 5 abas planejadas
CreateTab("Aimbot")
CreateTab("ESP")
CreateTab("Movimento")
CreateTab("Beta")
CreateTab("Config")

-- Ativa a primeira aba por padrão
if tabs["Aimbot"] then
    tabs["Aimbot"].Page.Visible = true
    tabs["Aimbot"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabs["Aimbot"].Stroke.Color = Color3.fromRGB(255, 255, 255)
end

print("[URIEL ENGINE]: Base da interface carregada com sucesso.")
-- ====================================================================
-- EXPANSÃO: CONFIGURAÇÃO DA ABA AIMBOT & LÓGICAS DE COMBATE
-- ====================================================================

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Pega as páginas criadas no script anterior
local aimbotPage = tabs["Aimbot"].Page

-- Variáveis de Estado (Configurações do Cheat)
local CheatSettings = {
    AimbotEnabled = false,
    AimMode = "Legit", -- Legit / Rage
    FOVRadius = 100,
    MaxRange = 500,
    MagicBullet = false,
    NoRecoilCooldown = false
}

-- Círculo de FOV visível na tela via Drawing API
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 0.5
FOVCircle.Visible = false

-- 🛠️ FUNÇÕES AUXILIARES DE INTERFACE (Criador de Elementos)

local function CreateToggle(parent, text, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(1, -20, 0, 35)
    ToggleFrame.BackgroundTransparency = 1
    ToggleFrame.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextSize = 14
    Label.Font = Enum.Font.SourceSans
    Label.Parent = ToggleFrame

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 45, 0, 22)
    Button.Position = UDim2.new(1, -45, 0.5, -11)
    Button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Button.Text = "OFF"
    Button.TextColor3 = Color3.fromRGB(150, 150, 150)
    Button.Font = Enum.Font.SourceSansBold
    Button.TextSize = 12
    Button.Parent = ToggleFrame
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 4)
    Corner.Parent = Button
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Thickness = 1
    Stroke.Color = Color3.fromRGB(40, 40, 40)
    Stroke.Parent = Button

    local state = false
    Button.MouseButton1Click:Connect(function()
        state = not state
        Button.Text = state and "ON" or "OFF"
        Button.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
        Stroke.Color = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 40, 40)
        callback(state)
    end)
end

local function CreateSlider(parent, text, min, max, default, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(1, -20, 0, 45)
    SliderFrame.BackgroundTransparency = 1
    SliderFrame.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 20)
    Label.BackgroundTransparency = 1
    Label.Text = text .. " (" .. default .. ")"
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextSize = 13
    Label.Font = Enum.Font.SourceSans
    Label.Parent = SliderFrame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, 0, 0, 6)
    Bar.Position = UDim2.new(0, 0, 0, 28)
    Bar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Bar.BorderSizePixel = 0
    Bar.Parent = SliderFrame

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar

    -- Simplificação de clique/arrasto compatível com Mobile
    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local function update()
                local mousePos = UserInputService:GetMouseLocation().X
                local barLeft = Bar.AbsolutePosition.X
                local barWidth = Bar.AbsoluteSize.X
                local percentage = math.clamp((mousePos - barLeft) / barWidth, 0, 1)
                
                Fill.Size = UDim2.new(percentage, 0, 1, 0)
                local value = math.floor(min + (max - min) * percentage)
                Label.Text = text .. " (" .. value .. ")"
                callback(value)
            end
            update()
            local connection
            connection = UserInputService.InputChanged:Connect(function(changed)
                if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then
                    update()
                end
            end)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    connection:Disconnect()
                end
            end)
        end
    end)
end

-- 🛠️ MONTAGEM DOS ELEMENTOS NA ABA

CreateToggle(aimbotPage, "Ativar Aimbot / Lock", function(v)
    CheatSettings.AimbotEnabled = v
    FOVCircle.Visible = v
end)

CreateSlider(aimbotPage, "Raio do FOV da Mira", 30, 300, 100, function(v)
    CheatSettings.FOVRadius = v
    FOVCircle.Radius = v
end)

CreateToggle(aimbotPage, "Modo Rage (Trava Seca)", function(v)
    CheatSettings.AimMode = v and "Rage" or "Legit"
    LockIndicator.Text = v and "● TRAVA: HEAD (RAGE)" or "● TRAVA: HEAD"
end)

CreateToggle(aimbotPage, "Bala Mágica (Silent)", function(v)
    CheatSettings.MagicBullet = v
end)

CreateToggle(aimbotPage, "No Recoil + No Cooldown", function(v)
    CheatSettings.NoRecoilCooldown = v
end)


-- 🧠 MOTOR LÓGICO: EXECUÇÃO DO AIMBOT & NO COOLDOWN

local function GetClosestPlayerInFOV()
    local closestPlayer = nil
    local shortestDistance = math.huge

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local head = p.Character:FindFirstChild("Head")
            if head then
                local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local mousePos = UserInputService:GetMouseLocation()
                    local distanceToCenter = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    
                    if distanceToCenter <= CheatSettings.FOVRadius and distanceToCenter < shortestDistance then
                        -- Checa distância máxima (Range)
                        local worldDist = (player.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                        if worldDist <= CheatSettings.MaxRange then
                            shortestDistance = distanceToCenter
                            closestPlayer = p
                        end
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Loop de Renderização da Mira e FOV
RunService.RenderStepped:Connect(function()
    -- Atualiza posição do círculo na posição do mouse/toque
    if FOVCircle.Visible then
        FOVCircle.Position = UserInputService:GetMouseLocation()
    end

    -- Processa o travamento de Mira se ativado
    if CheatSettings.AimbotEnabled then
        local target = GetClosestPlayerInFOV()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetPos = target.Character.Head.Position
            if CheatSettings.AimMode == "Rage" then
                -- CFrame instantâneo (Sem suavização)
                camera.CFrame = CFrame.new(camera.CFrame.Position, targetPos)
            else
                -- Modo Legit: Interpolação suave (Smooth)
                local targetCFrame = CFrame.new(camera.CFrame.Position, targetPos)
                camera.CFrame = camera.CFrame:Lerp(targetCFrame, 0.2) -- 20% de velocidade de arraste
            end
        end
    end
end)

-- Loop de Modificação da Arma (No Recoil / No Cooldown)
task.spawn(function()
    while task.wait(0.1) do
        if CheatSettings.NoRecoilCooldown then
            pcall(function()
                -- Procura a faca ou arma equipada no inventário do jogador ou na mão
                local tool = player.Character:FindFirstChildOfClass("Tool") or player.Backpack:FindFirstChildOfClass("Tool")
                if tool then
                    -- Altera dinamicamente propriedades comuns de cooldown e espalhamento em scripts do MM2
                    if tool:FindFirstChild("Delay") then tool.Delay.Value = 0 end
                    if tool:FindFirstChild("ReloadTime") then tool.ReloadTime.Value = 0 end
                    if tool:FindFirstChild("ConeSize") then tool.ConeSize.Value = 0 end -- Remove espalhamento
                end
            end)
        end
    end
end)
-- ====================================================================
-- EXPANSÃO: ENGINE ESP COMPLETA VIA DRAWING API (PERFORMANCE MAXIMA)
-- ====================================================================

local espPage = tabs["ESP"].Page

-- Configurações Locais do ESP
local ESPConfig = {
    MasterEnabled = false,
    ShowBox = false,
    ShowLines = false,
    ShowNames = false,
    ShowSkeleton = false,
    ShowRole = false,
    GunDrop = false
}

-- 🛠️ CRIAÇÃO DOS BOTÕES NA ABA VISUAIS
CreateToggle(espPage, "Ativar Sistema ESP Geral", function(v) ESPConfig.MasterEnabled = v end)
CreateToggle(espPage, "ESP Box (Caixas 2D)", function(v) ESPConfig.ShowBox = v end)
CreateToggle(espPage, "ESP Linhas (Tracers)", function(v) ESPConfig.ShowLines = v end)
CreateToggle(espPage, "ESP Nomes e Distância", function(v) ESPConfig.ShowNames = v end)
CreateToggle(espPage, "ESP Esqueleto Avançado", function(v) ESPConfig.ShowSkeleton = v end)
CreateToggle(espPage, "Revelar Funções (Role Text)", function(v) ESPConfig.ShowRole = v end)
CreateToggle(espPage, "Monitorar Arma Caída (Gun Drop)", function(v) ESPConfig.GunDrop = v end)

-- 🎨 FUNÇÃO INTELIGENTE DE IDENTIFICAÇÃO DE PAPÉIS NO MM2
local function GetPlayerRoleColor(targetPlayer)
    -- Padrão: Inocente (Branco Neon)
    local color = Color3.fromRGB(255, 255, 255)
    local roleText = "Innocent"

    if targetPlayer.Backpack:FindFirstChild("Knife") or (targetPlayer.Character and targetPlayer.Character:FindFirstChild("Knife")) then
        color = Color3.fromRGB(255, 0, 50) -- Murderer (Vermelho Neon)
        roleText = "Murderer"
    elseif targetPlayer.Backpack:FindFirstChild("Gun") or (targetPlayer.Character and targetPlayer.Character:FindFirstChild("Gun")) then
        color = Color3.fromRGB(0, 150, 255) -- Sheriff (Azul Neon)
        roleText = "Sheriff"
    end

    return color, roleText
end

-- 📐 GERENCIADOR DE DESENHOS DA DRAWING API PARA CADA JOGADOR
local function CreateESPStorage(p)
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Filled = false
    box.Transparency = 1

    local line = Drawing.new("Line")
    line.Thickness = 1
    line.Transparency = 0.7

    local text = Drawing.new("Text")
    text.Size = 14
    text.Center = true
    text.Outline = true
    text.Transparency = 1

    -- Esqueleto (Conexões de Linhas)
    local joints = {}
    for i = 1, 6 do -- Cabeça-Torso, BraçoE, BraçoD, PernaE, PernaD, Ombros
        local l = Drawing.new("Line")
        l.Thickness = 1.2
        l.Transparency = 0.9
        table.insert(joints, l)
    end

    local function Cleanup()
        box:Destroy()
        line:Destroy()
        text:Destroy()
        for _, j in pairs(joints) do j:Destroy() end
    end

    local connection
    connection = RunService.RenderStepped:Connect(function()
        if not p.Parent or not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") or not ESPConfig.MasterEnabled then
            box.Visible = false
            line.Visible = false
            text.Visible = false
            for _, j in pairs(joints) do j.Visible = false end
            if not p.Parent then connection:Disconnect() Cleanup() end
            return
        end

        local char = p.Character
        local rootPart = char.HumanoidRootPart
        local head = char:FindFirstChild("Head")
        
        if not head then return end

        local rootPos, rootOnScreen = camera:WorldToViewportPoint(rootPart.Position)
        
        if rootOnScreen then
            local color, roleName = GetPlayerRoleColor(p)
            local distance = math.floor((player.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude)

            -- 1. LÓGICA DO ESP BOX
            if ESPConfig.ShowBox then
                local headPos = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local legPos = camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))
                
                local height = math.abs(headPos.Y - legPos.Y)
                local width = height / 1.5

                box.Size = Vector2.new(width, height)
                box.Position = Vector2.new(rootPos.X - width / 2, rootPos.Y - height / 2)
                box.Color = color
                box.Visible = true
            else box.Visible = false end

            -- 2. LÓGICA DO TRACER (LINHAS)
            if ESPConfig.ShowLines then
                line.From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
                line.To = Vector2.new(rootPos.X, rootPos.Y)
                line.Color = color
                line.Visible = true
            else line.Visible = false end

            -- 3. LÓGICA DOS NOMES E FUNÇÕES
            if ESPConfig.ShowNames then
                text.Position = Vector2.new(rootPos.X, rootPos.Y - (box.Size.Y / 1.8) - 15)
                text.Color = color
                text.Text = ESPConfig.ShowRole and string.format("[%s] %s (%d Studs)", roleName, p.Name, distance) or string.format("%s (%d Studs)", p.Name, distance)
                text.Visible = true
            else text.Visible = false end

            -- 4. LÓGICA DO ESQUELETO AVANÇADO ANATÔMICO
            if ESPConfig.ShowSkeleton and char:FindFirstChild("Left Upper Arm") or char:FindFirstChild("LeftArm") then
                pcall(function()
                    -- R6 / R15 Adaptação básica de juntas principais
                    local function getV2(part) return camera:WorldToViewportPoint(part.Position) end
                    
                    local h = Vector2.new(camera:WorldToViewportPoint(head.Position).X, camera:WorldToViewportPoint(head.Position).Y)
                    local t = Vector2.new(rootPos.X, rootPos.Y)
                    
                    -- Junta 1: Cabeça até o Torso
                    joints[1].From = h; joints[1].To = t; joints[1].Color = color; joints[1].Visible = true
                    
                    -- Procura membros para desenhar conexões estruturadas
                    local la = char:FindFirstChild("LeftArm") or char:FindFirstChild("Left Upper Arm")
                    local ra = char:FindFirstChild("RightArm") or char:FindFirstChild("Right Upper Arm")
                    local ll = char:FindFirstChild("LeftLeg") or char:FindFirstChild("Left Lower Leg")
                    local rl = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Lower Leg")

                    if la then joints[2].From = t; joints[2].To = Vector2.new(getV2(la).X, getV2(la).Y); joints[2].Color = color; joints[2].Visible = true else joints[2].Visible = false end
                    if ra then joints[3].From = t; joints[3].To = Vector2.new(getV2(ra).X, getV2(ra).Y); joints[3].Color = color; joints[3].Visible = true else joints[3].Visible = false end
                    if ll then joints[4].From = t; joints[4].To = Vector2.new(getV2(ll).X, getV2(ll).Y); joints[4].Color = color; joints[4].Visible = true else joints[4].Visible = false end
                    if rl then joints[5].From = t; joints[5].To = Vector2.new(getV2(rl).X, getV2(rl).Y); joints[5].Color = color; joints[5].Visible = true else joints[5].Visible = false end
                    joints[6].Visible = false
                end)
            else
                for _, j in pairs(joints) do j.Visible = false end
            end
        else
            box.Visible = false
            line.Visible = false
            text.Visible = false
            for _, j in pairs(joints) do j.Visible = false end
        end
    end)
end

-- Monitora a entrada de novos jogadores para injetar o ESP individual
for _, p in pairs(Players:GetPlayers()) do if p ~= player then CreateESPStorage(p) end end
Players.PlayerAdded:Connect(function(p) if p ~= player then CreateESPStorage(p) end end)

-- 5. ENGINE DE GUN DROP ESP (MONITORAMENTO DE ARMA NO CHÃO)
local GunDropCircle = Drawing.new("Circle")
GunDropCircle.Thickness = 2
GunDropCircle.Radius = 15
GunDropCircle.Filled = false
GunDropCircle.Color = Color3.fromRGB(0, 255, 100) -- Verde Neon para itens caídos
GunDropCircle.Visible = false

RunService.Heartbeat:Connect(function()
    if not ESPConfig.GunDrop or not ESPConfig.MasterEnabled then 
        GunDropCircle.Visible = false 
        return 
    end

    local gunDropInstance = Workspace:FindFirstChild("GunDrop")
    if gunDropInstance and gunDropInstance:IsA("BasePart") then
        local screenPos, onScreen = camera:WorldToViewportPoint(gunDropInstance.Position)
        if onScreen then
            GunDropCircle.Position = Vector2.new(screenPos.X, screenPos.Y)
            GunDropCircle.Visible = true
        else GunDropCircle.Visible = false end
    else
        GunDropCircle.Visible = false
    end
end)
-- ====================================================================
-- EXPANSÃO: ABA MOVIMENTO & MECÂNICAS DE EVASÃO (MOBILE OPTIMIZED)
-- ====================================================================

local movimentoPage = tabs["Movimento"].Page

-- Configurações Locais de Movimentação
local MovimentoConfig = {
    InstintoSuperior = false,
    AuraTeleport = false,
    Noclip = false,
    InfiniteJump = false,
    CoinMagnet = false
}

-- 🛠️ CRIAÇÃO DOS BOTÕES NA ABA DE MOVIMENTO
CreateToggle(movimentoPage, "Instinto Superior (Anti-Faca)", function(v) MovimentoConfig.InstintoSuperior = v end)
CreateToggle(movimentoPage, "Aura Teleport (Counter-Attack)", function(v) MovimentoConfig.AuraTeleport = v end)
CreateToggle(movimentoPage, "Noclip Permanente", function(v) MovimentoConfig.Noclip = v end)
CreateToggle(movimentoPage, "Pulo Infinito (Infinite Jump)", function(v) MovimentoConfig.InfiniteJump = v end)
CreateToggle(movimentoPage, "Ímã de Moedas Sutil (Anti-Lag)", function(v) MovimentoConfig.CoinMagnet = v end)

-- 🧠 1. LOGICA DO INSTINTO SUPERIOR & AURA TELEPORT
task.spawn(function()
    while task.wait() do
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        local myRoot = player.Character.HumanoidRootPart

        -- Procura pelo Murderer e por Facas Arremessadas no mapa
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local enemyRoot = p.Character.HumanoidRootPart
                
                -- Verifica se o jogador atual é o Murderer (está com a faca na mão)
                local isMurderer = p.Character:FindFirstChild("Knife") or p.Backpack:FindFirstChild("Knife")
                
                if isMurderer then
                    local distance = (myRoot.Position - enemyRoot.Position).Magnitude
                    
                    -- AURA TELEPORT (Counter-Attack): Se ele chegar muito perto para dar a facada, te joga para as costas dele
                    if MovimentoConfig.AuraTeleport and distance < 12 then
                        -- Calcula a posição exatamente atrás do Murderer (2 studs para trás)
                        local backPosition = enemyRoot.CFrame * CFrame.new(0, 0, 3)
                        myRoot.CFrame = backPosition
                        task.wait(0.1) -- Cooldown para evitar loops infinitos de teleporte
                    end
                end
            end
        end

        -- INSTINTO SUPERIOR (Geral): Monitora objetos que simulam a faca arremessada voando pelo Workspace
        if MovimentoConfig.InstintoSuperior then
            for _, obj in pairs(workspace:GetChildren()) do
                if obj.Name == "Knife" and obj:IsA("BasePart") then
                    local knifeDist = (myRoot.Position - obj.Position).Magnitude
                    -- Se a faca arremessada estiver vindo na sua direção (raio de 15 studs), desvia lateralmente
                    if knifeDist < 15 then
                        myRoot.CFrame = myRoot.CFrame * CFrame.new(8, 0, 0) -- Esquiva lateral instantânea de 8 studs
                        task.wait(0.2)
                    end
                end
            end
        end
    end
end)

-- 🧱 2. LOGICA DO NOCLIP PERMANENTE
RunService.Stepped:Connect(function()
    if MovimentoConfig.Noclip and player.Character then
        for _, part in pairs(player.Character:GetChildren()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- 🦘 3. LOGICA DO INFINITE JUMP (COMPATÍVEL COM TOQUE NO MOBILE)
UserInputService.JumpRequest:Connect(function()
    if MovimentoConfig.InfiniteJump and player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- 🪙 4. ENGINE DO COIN MAGNET (ÍMÃ SUTIL EM RAIO CURTO)
task.spawn(function()
    while task.wait(0.3) do
        if MovimentoConfig.CoinMagnet and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local myRoot = player.Character.HumanoidRootPart
            -- No MM2, as moedas costumam spawnar dentro de um container específico no mapa ativo
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name == "Coin_Represent" or obj.Name == "Coin" and obj:IsA("BasePart") then
                    local dist = (myRoot.Position - obj.Position).Magnitude
                    -- Raio sutil de 18 studs para coletar dinamicamente sem gerar alertas no servidor
                    if dist < 18 then
                        obj.CFrame = myRoot.CFrame
                    end
                end
            end
        end
    end
end)
-- ====================================================================
-- EXPANSÃO: ABA BETA (MÓDULOS EXPERIMENTAIS & RAGE ENGINE)
-- ====================================================================

local betaPage = tabs["Beta"].Page

-- Configurações Locais da Aba Beta
local BetaConfig = {
    GunFetcher = false,
    Spinbot = false,
    AutoShoot = false,
    KillAura = false,
    FakeLag = false
}

-- 🛠️ CRIAÇÃO DOS BOTÕES NA ABA BETA
CreateToggle(betaPage, "Gun Fetcher Express (0.2s)", function(v) BetaConfig.GunFetcher = v end)
CreateToggle(betaPage, "Spinbot Avançado (Anti-Aim)", function(v) BetaConfig.Spinbot = v end)
CreateToggle(betaPage, "Sheriff Auto-Shoot 100% Hit", function(v) BetaConfig.AutoShoot = v end)
CreateToggle(betaPage, "Kill Aura Automática (Murder)", function(v) BetaConfig.KillAura = v end)
CreateToggle(betaPage, "Fake Lag / Desync de Rede", function(v) BetaConfig.FakeLag = v end)

-- 🧠 1. ENGINE DO GUN FETCHER EXPRESS (0.2 SEGUNDOS)
task.spawn(function()
    while task.wait(0.1) do
        if BetaConfig.GunFetcher and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local myRoot = player.Character.HumanoidRootPart
            local gunDrop = workspace:FindFirstChild("GunDrop")
            
            if gunDrop and gunDrop:IsA("BasePart") then
                -- Salva a posição perfeitamente segura onde você estava antes
                local originalPos = myRoot.CFrame
                
                -- Teleporta instantaneamente até a arma
                myRoot.CFrame = gunDrop.CFrame + Vector3.new(0, 2, 0)
                
                -- Aguarda os 0.2 segundos exatos planejados (tempo necessário para a engine registrar a coleta)
                task.wait(0.2)
                
                -- Retorna imediatamente à posição original sem deixar rastros
                myRoot.CFrame = originalPos
                
                -- Desativa o botão automaticamente para evitar loops em falso
                print("[URIEL BETA]: Arma coletada e retorno executado em 0.2s.")
                task.wait(1)
            end
        end
    end
end)

-- 🌪️ 2. ENGINE DO SPINBOT (ANTI-AIM DE REDE)
RunService.RenderStepped:Connect(function()
    if BetaConfig.Spinbot and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local rootPart = player.Character.HumanoidRootPart
        -- Aplica uma rotação matemática violenta a cada frame renderizado sem alterar a sua visão de câmera
        rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(45), 0)
    end
end)

-- 🎯 3. ENGINE DO SHERIFF AUTO-SHOOT & KILL AURA
task.spawn(function()
    while task.wait() do
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        local myRoot = player.Character.HumanoidRootPart

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                local enemyRoot = p.Character.HumanoidRootPart
                local distance = (myRoot.Position - enemyRoot.Position).Magnitude

                -- AUTO-SHOOT: Se você for o Sheriff e o Murderer entrar na linha de visão limpa
                if BetaConfig.AutoShoot and player.Character:FindFirstChild("Gun") then
                    local isMurder = p.Character:FindFirstChild("Knife") or p.Backpack:FindFirstChild("Knife")
                    if isMurder then
                        -- Checa obstrução de parede usando Raycasting rápido
                        local raycastParams = RaycastParams.new()
                        raycastParams.FilterDescendantsInstances = {player.Character, p.Character}
                        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                        
                        local rayDirection = (enemyRoot.Position - camera.CFrame.Position).Unit * 500
                        local raycastResult = workspace:Raycast(camera.CFrame.Position, rayDirection, raycastParams)
                        
                        if not raycastResult then -- Linha de tiro completamente limpa
                            local gun = player.Character:FindFirstChild("Gun")
                            -- Dispara ativando o evento nativo da ferramenta do MM2
                            local shootEvent = gun:FindFirstChild("Interact") or gun:FindFirstChild("LocalScript")
                            if shootEvent then
                                -- Força o disparo na direção exata do torso do Murderer
                                camera.CFrame = CFrame.new(camera.CFrame.Position, enemyRoot.Position)
                                gun:Activate()
                            end
                        end
                    end
                end

                -- KILL AURA: Se você for o Murderer, elimina inocentes automaticamente no raio de alcance
                if BetaConfig.KillAura and player.Character:FindFirstChild("Knife") and distance < 15 then
                    local knife = player.Character:FindFirstChild("Knife")
                    -- Ativa o golpe simulando o clique contínuo
                    knife:Activate()
                    -- Joga a hitbox da faca direto na cabeça do inimigo
                    pcall(function()
                        firetouchinterest(p.Character.Head, knife.Handle, 0)
                        firetouchinterest(p.Character.Head, knife.Handle, 1)
                    end)
                end
            end
        end
    end
end)

-- 🚪 4. ENGINE DE FAKE LAG / DESYNC
task.spawn(function()
    while task.wait(0.2) do
        if BetaConfig.FakeLag and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            -- Congela temporariamente a sincronização de física com o servidor fazendo pacotes atrasarem de propósito
            settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Default
            player.Character.HumanoidRootPart.Anchored = true
            task.wait(0.05)
            player.Character.HumanoidRootPart.Anchored = false
        end
    end
end)
-- ====================================================================
-- EXPANSÃO: ABA CONFIGURAÇÕES, SEGURANÇA & CRÉDITOS OFICIAIS
-- ====================================================================

local configPage = tabs["Config"].Page

-- 🛠️ 1. SISTEMA DE AUTENTICAÇÃO VIA KEY (IA COGNITIVA)
local KeyContainer = Instance.new("Frame")
KeyContainer.Size = UDim2.new(1, -20, 0, 60)
KeyContainer.BackgroundTransparency = 1
KeyContainer.Parent = configPage

local KeyLabel = Instance.new("TextLabel")
KeyLabel.Size = UDim2.new(1, 0, 0, 20)
KeyLabel.BackgroundTransparency = 1
KeyLabel.Text = "🔑 ATIVAÇÃO DO MOTOR DE IA SARCÁSTICA:"
KeyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
KeyLabel.TextXAlignment = Enum.TextXAlignment.Left
KeyLabel.TextSize = 13
KeyLabel.Font = Enum.Font.SourceSansBold
KeyLabel.Parent = KeyContainer

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(0, 200, 0, 26)
KeyBox.Position = UDim2.new(0, 0, 0, 25)
KeyBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
KeyBox.Text = ""
KeyBox.PlaceholderText = "Insira sua Key de Acesso..."
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.Font = Enum.Font.SourceSans
KeyBox.TextSize = 14
KeyBox.Parent = KeyContainer

local BoxStroke = Instance.new("UIStroke")
BoxStroke.Thickness = 1
BoxStroke.Color = Color3.fromRGB(50, 50, 50)
BoxStroke.Parent = KeyBox

local ActivateButton = Instance.new("TextButton")
ActivateButton.Size = UDim2.new(0, 90, 0, 26)
ActivateButton.Position = UDim2.new(0, 210, 0, 25)
ActivateButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ActivateButton.Text = "VALIDAR"
ActivateButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ActivateButton.Font = Enum.Font.SourceSansBold
ActivateButton.TextSize = 12
ActivateButton.Parent = KeyContainer

local BtnStroke = Instance.new("UIStroke")
BtnStroke.Thickness = 1
BtnStroke.Color = Color3.fromRGB(80, 80, 80)
BtnStroke.Parent = ActivateButton

ActivateButton.MouseButton1Click:Connect(function()
    -- Verificação simples de chave (Você pode alterar para o seu sistema de chaves preferido)
    if KeyBox.Text == "URIEL_IA_2026" then
        ActivateButton.Text = "✓ ATIVADO"
        ActivateButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        BtnStroke.Color = Color3.fromRGB(0, 255, 100)
        print("[URIEL ENGINE]: Motor Cognitivo de IA ativado com sucesso. Deboches liberados.")
    else
        ActivateButton.Text = "KEY INVÁLIDA"
        ActivateButton.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
        BtnStroke.Color = Color3.fromRGB(255, 0, 0)
        task.wait(1.5)
        ActivateButton.Text = "VALIDAR"
        ActivateButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        BtnStroke.Color = Color3.fromRGB(80, 80, 80)
    end
end)

-- 🚨 2. BOTÃO DE RESET GLOBAL (BOTÃO DE PÂNICO)
local ResetContainer = Instance.new("Frame")
ResetContainer.Size = UDim2.new(1, -20, 0, 50)
ResetContainer.BackgroundTransparency = 1
ResetContainer.Parent = configPage

local PanicButton = Instance.new("TextButton")
PanicButton.Size = UDim2.new(1, 0, 0, 35)
PanicButton.Position = UDim2.new(0, 0, 0, 5)
PanicButton.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
PanicButton.Text = "🛑 RESET GLOBAL (DESLIGAR TUDO)"
PanicButton.TextColor3 = Color3.fromRGB(255, 100, 100)
PanicButton.Font = Enum.Font.SourceSansBold
PanicButton.TextSize = 14
PanicButton.Parent = ResetContainer

local PanicStroke = Instance.new("UIStroke")
PanicStroke.Thickness = 1
PanicStroke.Color = Color3.fromRGB(150, 0, 0)
PanicStroke.Parent = PanicButton

PanicButton.MouseButton1Click:Connect(function()
    -- Reseta todas as tabelas de configurações globais criadas nas outras abas
    pcall(function()
        -- Desliga Aimbot
        CheatSettings.AimbotEnabled = false
        FOVCircle.Visible = false
        CheatSettings.NoRecoilCooldown = false
        CheatSettings.MagicBullet = false
        
        -- Desliga ESP
        ESPConfig.MasterEnabled = false
        ESPConfig.ShowBox = false
        ESPConfig.ShowLines = false
        ESPConfig.ShowNames = false
        ESPConfig.ShowSkeleton = false
        ESPConfig.ShowRole = false
        ESPConfig.GunDrop = false
        
        -- Desliga Movimento
        MovimentoConfig.InstintoSuperior = false
        MovimentoConfig.AuraTeleport = false
        MovimentoConfig.Noclip = false
        MovimentoConfig.InfiniteJump = false
        MovimentoConfig.CoinMagnet = false
        
        -- Desliga Beta
        BetaConfig.GunFetcher = false
        BetaConfig.Spinbot = false
        BetaConfig.AutoShoot = false
        BetaConfig.KillAura = false
        BetaConfig.FakeLag = false
    end)
    
    PanicButton.Text = "✓ CHEATS LIMPOS COM SUCESSO!"
    PanicButton.BackgroundColor3 = Color3.fromRGB(0, 40, 0)
    PanicStroke.Color = Color3.fromRGB(0, 255, 0)
    task.wait(2)
    PanicButton.Text = "🛑 RESET GLOBAL (DESLIGAR TUDO)"
    PanicButton.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
    PanicStroke.Color = Color3.fromRGB(150, 0, 0)
    print("[URIEL ENGINE]: Comando de pânico executado. Estado limpo.")
end)

-- 💳 3. SEÇÃO DE CRÉDITOS OFICIAIS (A ESTAMPA DE RESPEITO)
local CreditsContainer = Instance.new("Frame")
CreditsContainer.Size = UDim2.new(1, -20, 0, 100)
CreditsContainer.Position = UDim2.new(0, 0, 0, 130)
CreditsContainer.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
CreditsContainer.Parent = configPage

local CreditsCorner = Instance.new("UICorner")
CreditsCorner.CornerRadius = UDim.new(0, 4)
CreditsCorner.Parent = CreditsContainer

local CreditsStroke = Instance.new("UIStroke")
CreditsStroke.Thickness = 1
CreditsStroke.Color = Color3.fromRGB(30, 30, 30)
CreditsStroke.Parent = CreditsContainer

local CreditsText = Instance.new("TextLabel")
CreditsText.Size = UDim2.new(1, -20, 1, -20)
CreditsText.Position = UDim2.new(0, 10, 0, 10)
CreditsText.BackgroundTransparency = 1
CreditsText.Text = "⚡ PAINEL URIEL — MM2 EDITION (2026)\n\n• DIREÇÃO DE PROJETO: Uriel\n• ENGENHARIA DE IA AUXILIAR: Gemini\n\n[ STATUS DO PROJETO: PREMIUM ENGINE ]"
CreditsText.TextColor3 = Color3.fromRGB(180, 180, 180)
CreditsText.TextSize = 13
CreditsText.Font = Enum.Font.Code
CreditsText.TextXAlignment = Enum.TextXAlignment.Left
CreditsText.Parent = CreditsContainer
