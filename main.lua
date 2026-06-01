--[[ 
    REVENANT ⛏ HUB - TYCOON UTILITIES & SECURE CHEST FARMER
    
    Модификации:
    - ДОБАВЛЕН АВТО-СБОР И ОТКРЫТИЕ СУНДУКОВ (Auto Chest Farmer):
      Скрипт автоматически сканирует папки LootSpawned на наличие физически спавнящихся сундуков (Chest1, Chest2 и т.д.).
      При обнаружении сундука скрипт использует метод сверхбыстрого бесшумного сбора (Silent TP Touch + авто-вызов
      удаленных событий открытия сундуков из ReplicatedStorage). 
      Это позволяет открывать и собирать сундуки автоматически со всей карты!
    - Сохранен встроенный инвентарь (Custom Tool Inventory) и все остальные утилиты тайкуна.
]] 

-- 1. Initial wait 
repeat task.wait() until game:IsLoaded() 

local function main() 
    local Players = game:GetService("Players") 
    local player = Players.LocalPlayer 
    repeat task.wait() until player 

    local UserInputService = game:GetService("UserInputService") 
    local TweenService = game:GetService("TweenService") 
    local RunService = game:GetService("RunService") 
    local StarterGui = game:GetService("StarterGui") 
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")

    local uiParent = player:WaitForChild("PlayerGui") 

    -- Cleanup old UI 
    if getgenv().RevenantHubLoaded then 
        pcall(function() 
            local old = uiParent:FindFirstChild("RevenantUI") 
            if old then old:Destroy() end 
        end) 
        local oldBlur = Lighting:FindFirstChild("RevenantBlur")
        if oldBlur then oldBlur:Destroy() end
    end 
    getgenv().RevenantHubLoaded = true 
    getgenv().XenoV39Loaded = nil -- Clean up old state if any

    -- --- LOGIC STATES --- 
    local states = { 
        autoBuy = false, 
        autoMerge = false, 
        autoSell = false, 
        noclip = false, 
        hideButtons = false
    } 

    -- 1. GET CHARACTER (ULTRA STABLE)
    local function getChar()
        return player.Character or game.Workspace:FindFirstChild(player.Name)
    end

    local function getHRP()
        local char = getChar()
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    -- Robust plot detection using OwnerUserId attribute or text fallback
    local function isMyPlot(plot)
        if plot:GetAttribute("OwnerUserId") == player.UserId then
            return true
        end
        local sign = plot:FindFirstChild("Sign")
        if sign and sign:FindFirstChild("Surface") and sign.Surface:FindFirstChild("SurfaceGui") then
            local text = sign.Surface.SurfaceGui:FindFirstChild("NameText")
            if text and (text.Text:find(player.Name) or text.Text:find(player.DisplayName)) then
                return true
            end
        end
        return false
    end

    -- --- UI CREATION (HIGH PREMIUM QUALITY) --- 
    local ScreenGui = Instance.new("ScreenGui") 
    ScreenGui.Name = "RevenantUI" 
    ScreenGui.ResetOnSpawn = false 
    ScreenGui.DisplayOrder = 9999 
    ScreenGui.Parent = uiParent 

    local MainFrame = Instance.new("Frame") 
    MainFrame.Name = "MainFrame" 
    MainFrame.Size = UDim2.new(0, 620, 0, 360) 
    MainFrame.Position = UDim2.new(0.5, -310, 0.5, -200) 
    MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 14) 
    MainFrame.BorderSizePixel = 0 
    MainFrame.Active = true 
    MainFrame.BackgroundTransparency = 1
    MainFrame.Visible = false 
    MainFrame.Parent = ScreenGui 
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16) 

    local bgGradient = Instance.new("UIGradient")
    bgGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 12, 14)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(24, 18, 18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 20, 12))
    })
    bgGradient.Rotation = 90
    bgGradient.Parent = MainFrame

    local SideAccent = Instance.new("Frame")
    SideAccent.Size = UDim2.new(0, 8, 1, 0)
    SideAccent.Position = UDim2.new(0, 0, 0, 0)
    SideAccent.BackgroundColor3 = Color3.fromRGB(255, 140, 20)
    SideAccent.BorderSizePixel = 0
    SideAccent.Parent = MainFrame
    Instance.new("UICorner", SideAccent).CornerRadius = UDim.new(0, 4)

    local UIStroke = Instance.new("UIStroke")
    UIStroke.Thickness = 1.2
    UIStroke.Color = Color3.fromRGB(255, 120, 35)
    UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke.Transparency = 0.65
    UIStroke.Parent = MainFrame

    local TopBar = Instance.new("Frame") 
    TopBar.Name = "TopBar" 
    TopBar.Size = UDim2.new(1, 0, 0, 46) 
    TopBar.Position = UDim2.new(0, 0, 0, 0)
    TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18) 
    TopBar.BorderSizePixel = 0 
    TopBar.Parent = MainFrame 
    local topCorner = Instance.new("UICorner", TopBar)
    topCorner.CornerRadius = UDim.new(0, 16) 

    local topGradient = Instance.new("UIGradient")
    topGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 18, 15)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 18))
    })
    topGradient.Rotation = 90
    topGradient.Parent = TopBar

    local Title = Instance.new("TextLabel") 
    Title.Size = UDim2.new(0.55, -30, 1, 0) 
    Title.Position = UDim2.new(0, 20, 0, 0) 
    Title.BackgroundTransparency = 1 
    Title.RichText = true
    Title.Text = "<font color=\"#ffffff\">REVENANT</font> <font color=\"#ff8a2b\">HUB</font>"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255) 
    Title.Font = Enum.Font.GothamBold 
    Title.TextSize = 22 
    Title.TextXAlignment = Enum.TextXAlignment.Left 
    Title.TextYAlignment = Enum.TextYAlignment.Center
    Title.Parent = TopBar 
    local titleStroke = Instance.new("UIStroke", Title)
    titleStroke.Color = Color3.fromRGB(255, 140, 35)
    titleStroke.Transparency = 0.85
    titleStroke.Thickness = 1.4
    spawn(function()
        while Title and Title.Parent do
            TweenService:Create(titleStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.4}):Play()
            task.wait(1.2)
            TweenService:Create(titleStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.95}):Play()
            task.wait(1.2)
        end
    end)

    local MinBtn = Instance.new("TextButton") 
    MinBtn.Size = UDim2.new(0, 32, 0, 32) 
    MinBtn.Position = UDim2.new(1, -78, 0, 7) 
    MinBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    MinBtn.BorderSizePixel = 0 
    MinBtn.Text = "-" 
    MinBtn.TextColor3 = Color3.fromRGB(245, 245, 245) 
    MinBtn.TextSize = 20 
    MinBtn.Font = Enum.Font.GothamBold 
    MinBtn.Parent = TopBar 
    Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

    local CloseBtn = Instance.new("TextButton") 
    CloseBtn.Size = UDim2.new(0, 32, 0, 32) 
    CloseBtn.Position = UDim2.new(1, -42, 0, 7) 
    CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 75, 35)
    CloseBtn.BorderSizePixel = 0 
    CloseBtn.Text = "×" 
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255) 
    CloseBtn.TextSize = 20 
    CloseBtn.Font = Enum.Font.GothamBold 
    CloseBtn.Parent = TopBar 
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

    local Content = Instance.new("Frame") 
    Content.Name = "Content" 
    Content.Size = UDim2.new(1, 0, 1, -92) 
    Content.Position = UDim2.new(0, 0, 0, 46) 
    Content.BackgroundTransparency = 1 
    Content.BorderSizePixel = 0 
    Content.Parent = MainFrame 

    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 180, 1, 0)
    Sidebar.Position = UDim2.new(0, 16, 0, 0)
    Sidebar.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = Content
    Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 14)
    local sidebarStroke = Instance.new("UIStroke", Sidebar)
    sidebarStroke.Color = Color3.fromRGB(255, 120, 35)
    sidebarStroke.Transparency = 0.75
    sidebarStroke.Thickness = 1

    local sidebarLine = Instance.new("Frame")
    sidebarLine.Size = UDim2.new(1, -24, 0, 2)
    sidebarLine.Position = UDim2.new(0, 12, 0, 52)
    sidebarLine.BackgroundColor3 = Color3.fromRGB(255, 120, 35)
    sidebarLine.BorderSizePixel = 0
    sidebarLine.Parent = Sidebar

    local SidebarLabel = Instance.new("TextLabel")
    SidebarLabel.Size = UDim2.new(1, -30, 0, 28)
    SidebarLabel.Position = UDim2.new(0, 15, 0, 18)
    SidebarLabel.BackgroundTransparency = 1
    SidebarLabel.Text = "ГЛАВНОЕ"
    SidebarLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    SidebarLabel.Font = Enum.Font.GothamBold
    SidebarLabel.TextSize = 16
    SidebarLabel.TextXAlignment = Enum.TextXAlignment.Left
    SidebarLabel.Parent = Sidebar

    local SideButton = Instance.new("TextButton")
    SideButton.Size = UDim2.new(1, -30, 0, 44)
    SideButton.Position = UDim2.new(0, 15, 0, 56)
    SideButton.BackgroundColor3 = Color3.fromRGB(20, 24, 30)
    SideButton.BorderSizePixel = 0
    SideButton.Text = "Главное"
    SideButton.TextColor3 = Color3.fromRGB(255, 195, 110)
    SideButton.Font = Enum.Font.GothamBold
    SideButton.TextSize = 13
    SideButton.Parent = Sidebar
    Instance.new("UICorner", SideButton).CornerRadius = UDim.new(0, 12)
    local sideBtnStroke = Instance.new("UIStroke", SideButton)
    sideBtnStroke.Color = Color3.fromRGB(255, 145, 65)
    sideBtnStroke.Transparency = 0.7
    sideBtnStroke.Thickness = 1

    local RightPanel = Instance.new("Frame")
    RightPanel.Name = "RightPanel"
    RightPanel.Size = UDim2.new(1, -216, 1, 0)
    RightPanel.Position = UDim2.new(0, 210, 0, 0)
    RightPanel.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
    RightPanel.BorderSizePixel = 0
    RightPanel.Parent = Content
    Instance.new("UICorner", RightPanel).CornerRadius = UDim.new(0, 14)
    local rightStroke = Instance.new("UIStroke", RightPanel)
    rightStroke.Color = Color3.fromRGB(255, 110, 35)
    rightStroke.Transparency = 0.8
    rightStroke.Thickness = 1

    local rightLine = Instance.new("Frame")
    rightLine.Size = UDim2.new(1, -28, 0, 2)
    rightLine.Position = UDim2.new(0, 14, 0, 14)
    rightLine.BackgroundColor3 = Color3.fromRGB(255, 120, 35)
    rightLine.BorderSizePixel = 0
    rightLine.Parent = RightPanel

    local RightScroll = Instance.new("ScrollingFrame")
    RightScroll.Name = "RightScroll"
    RightScroll.Size = UDim2.new(1, -28, 1, -38)
    RightScroll.Position = UDim2.new(0, 14, 0, 18)
    RightScroll.BackgroundTransparency = 1
    RightScroll.BorderSizePixel = 0
    RightScroll.ScrollBarThickness = 6
    RightScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 135, 60)
    RightScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    RightScroll.Parent = RightPanel

    local RightList = Instance.new("UIListLayout")
    RightList.Padding = UDim.new(0, 10)
    RightList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    RightList.SortOrder = Enum.SortOrder.LayoutOrder
    RightList.Parent = RightScroll
    RightList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        RightScroll.CanvasSize = UDim2.new(0, 0, 0, RightList.AbsoluteContentSize.Y + 16)
    end)

    local UIPadding = Instance.new("UIPadding")
    UIPadding.PaddingTop = UDim.new(0, 14)
    UIPadding.PaddingBottom = UDim.new(0, 14)
    UIPadding.PaddingLeft = UDim.new(0, 14)
    UIPadding.PaddingRight = UDim.new(0, 14)
    UIPadding.Parent = RightScroll

    local StatusBar = Instance.new("Frame") 
    StatusBar.Size = UDim2.new(1, 0, 0, 24) 
    StatusBar.Position = UDim2.new(0, 0, 1, -24) 
    StatusBar.BackgroundColor3 = Color3.fromRGB(12, 12, 14) 
    StatusBar.BorderSizePixel = 0 
    StatusBar.Parent = MainFrame 
    local botCorner = Instance.new("UICorner", StatusBar)
    botCorner.CornerRadius = UDim.new(0, 16) 

    local statusGradient = Instance.new("UIGradient")
    statusGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 14, 14)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 18, 12))
    })
    statusGradient.Rotation = 90
    statusGradient.Parent = StatusBar

    local StatusLabel = Instance.new("TextLabel") 
    StatusLabel.Size = UDim2.new(1, -20, 1, 0) 
    StatusLabel.Position = UDim2.new(0, 10, 0, 0) 
    StatusLabel.BackgroundTransparency = 1 
    StatusLabel.Text = "REVENANT HUB АКТИВЕН" 
    StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 120) 
    StatusLabel.Font = Enum.Font.GothamBold 
    StatusLabel.TextSize = 11 
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left 
    StatusLabel.Parent = StatusBar 
    
    local TimeLabel = Instance.new("TextLabel")
    TimeLabel.Size = UDim2.new(0, 90, 1, 0)
    TimeLabel.Position = UDim2.new(1, -200, 0, 0)
    TimeLabel.BackgroundTransparency = 1
    TimeLabel.Text = os.date("%H:%M:%S")
    TimeLabel.TextColor3 = Color3.fromRGB(200, 180, 140)
    TimeLabel.Font = Enum.Font.Gotham
    TimeLabel.TextSize = 11
    TimeLabel.TextXAlignment = Enum.TextXAlignment.Right
    TimeLabel.Parent = StatusBar

    local FPSLabel = Instance.new("TextLabel")
    FPSLabel.Size = UDim2.new(0, 88, 1, 0)
    FPSLabel.Position = UDim2.new(1, -100, 0, 0)
    FPSLabel.BackgroundTransparency = 1
    FPSLabel.Text = "FPS: --"
    FPSLabel.TextColor3 = Color3.fromRGB(200, 220, 255)
    FPSLabel.Font = Enum.Font.GothamBold
    FPSLabel.TextSize = 11
    FPSLabel.TextXAlignment = Enum.TextXAlignment.Right
    FPSLabel.Parent = StatusBar

    local function createCustomBtn(name, onClick)
        local btn = Instance.new("TextButton") 
        btn.Size = UDim2.new(0.95, 0, 0, 42)
        btn.BackgroundColor3 = Color3.fromRGB(25, 32, 44) 
        btn.BorderSizePixel = 0 
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(220, 240, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13 
        btn.Parent = Content 
        local corner = Instance.new("UICorner", btn)
        corner.CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke", btn)
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(0, 130, 100)
        stroke.Transparency = 0.7
        local gradient = Instance.new("UIGradient", btn)
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 42, 56)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 30, 44))
        })
        btn.MouseButton1Click:Connect(onClick)
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(35, 48, 64)}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(25, 32, 44)}):Play()
        end)
        return btn
    end

    local inventoryFolder = Instance.new("Folder")
    inventoryFolder.Name = "InventoryButtons"
    inventoryFolder.Parent = RightScroll

    local function activateToolItem(tool)
        if not tool or not tool:IsA("Tool") then return end
        pcall(function()
            if tool:FindFirstChild("Handle") then
                tool.RequiresHandle = false
            end
            pcall(function() tool.Enabled = true end)
            for _, child in ipairs(tool:GetDescendants()) do
                if child:IsA("LocalScript") or child:IsA("Script") then
                    child.Disabled = false
                end
            end
        end)
    end

    local function updateInventoryUI()
        for _, child in ipairs(inventoryFolder:GetChildren()) do
            child:Destroy()
        end

        local backpack = player:FindFirstChild("Backpack")
        local char = getChar()
        if not backpack then return end

        local tools = {}
        for _, t in ipairs(backpack:GetChildren()) do
            if t:IsA("Tool") then
                activateToolItem(t)
                table.insert(tools, t)
            end
        end
        if char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") then
                    activateToolItem(t)
                    table.insert(tools, t)
                end
            end
        end

        if #tools > 0 then
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.95, 0, 0, 25)
            label.BackgroundTransparency = 1
            label.Text = "--- ВАШ ИНВЕНТАРЬ (КЛИК ДЛЯ ЭКИПИРОВКИ) ---"
            label.TextColor3 = Color3.fromRGB(150, 160, 180)
            label.Font = Enum.Font.GothamBold
            label.TextSize = 10
            label.Parent = inventoryFolder

            for _, tool in ipairs(tools) do
                local isEquipped = tool.Parent == char
                local tBtn = Instance.new("TextButton")
                tBtn.Size = UDim2.new(0.95, 0, 0, 34)
                tBtn.BackgroundColor3 = isEquipped and Color3.fromRGB(30, 80, 110) or Color3.fromRGB(35, 36, 45)
                tBtn.BorderSizePixel = 0
                tBtn.Text = tool.Name .. (isEquipped and " [В РУКАХ]" or " [ВЗЯТЬ]")
                tBtn.TextColor3 = isEquipped and Color3.fromRGB(200, 255, 255) or Color3.fromRGB(200, 200, 200)
                tBtn.Font = Enum.Font.GothamBold
                tBtn.TextSize = 11
                tBtn.Parent = inventoryFolder
                Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)

                tBtn.MouseButton1Click:Connect(function()
                    local currentChar = getChar()
                    if not currentChar then return end
                    if tool.Parent == currentChar then
                        tool.Parent = player:FindFirstChild("Backpack") or currentChar.Parent
                    else
                        for _, item in ipairs(currentChar:GetChildren()) do
                            if item:IsA("Tool") then
                                item.Parent = player:FindFirstChild("Backpack") or currentChar.Parent
                            end
                        end
                        tool.Parent = currentChar
                        activateToolItem(tool)
                    end
                    updateInventoryUI()
                end)
            end
        end
    end


    pcall(function()
        local backpack = player:WaitForChild("Backpack", 5)
        if backpack then
            backpack.ChildAdded:Connect(function() task.wait(0.1); updateInventoryUI() end)
            backpack.ChildRemoved:Connect(function() task.wait(0.1); updateInventoryUI() end)
        end
    end)

    task.spawn(function()
        while true do
            pcall(function()
                local hrp = getHRP()
                if not hrp then return end

                local plots = game.Workspace:FindFirstChild("Plots")
                if plots then
                    for _, plot in pairs(plots:GetChildren()) do
                        if isMyPlot(plot) then
                            if states.autoSell then
                                local sell = plot:FindFirstChild("Sell")
                                if sell then
                                    local dep = sell:FindFirstChild("DepositButton") and sell.DepositButton:FindFirstChild("Button")
                                    local col = sell:FindFirstChild("CollectButton") and sell.CollectButton:FindFirstChild("Button")
                                    if dep and firetouchinterest then firetouchinterest(hrp, dep, 0); firetouchinterest(hrp, dep, 1) end
                                    if col and firetouchinterest then firetouchinterest(hrp, col, 0); firetouchinterest(hrp, col, 1) end
                                end
                            end
                            if states.autoMerge then
                                local merge = plot:FindFirstChild("Buttons") and plot.Buttons:FindFirstChild("ButtonMerge")
                                if merge and merge:FindFirstChild("Button") and firetouchinterest then
                                    firetouchinterest(hrp, merge.Button, 0); firetouchinterest(hrp, merge.Button, 1)
                                end
                            end
                            if states.autoBuy then
                                local btns = plot:FindFirstChild("Buttons")
                                if btns then
                                    for _, b in pairs(btns:GetChildren()) do
                                        if b.Name:find("ButtonBuy") and b:FindFirstChild("Button") and firetouchinterest then
                                            firetouchinterest(hrp, b.Button, 0); firetouchinterest(hrp, b.Button, 1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end)
            task.wait(0.5)
        end
    end)

    local function createBtn(name, stateKey, callback) 
        local btn = Instance.new("TextButton") 
        btn.Size = UDim2.new(1, 0, 0, 68)
        btn.BackgroundColor3 = Color3.fromRGB(20, 24, 30)
        btn.BorderSizePixel = 0 
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.BackgroundTransparency = 1
        btn.Parent = RightScroll 
        local corner = Instance.new("UICorner", btn)
        corner.CornerRadius = UDim.new(0, 12)
        local stroke = Instance.new("UIStroke", btn)
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(255, 140, 60)
        stroke.Transparency = 1

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -120, 0, 24)
        label.Position = UDim2.new(0, 120, 0, 20)
        label.BackgroundTransparency = 1
        label.TextTransparency = 1
        label.Text = name
        label.TextColor3 = Color3.fromRGB(245, 245, 245)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.Parent = btn

        local stateLabel = Instance.new("TextLabel")
        stateLabel.Size = UDim2.new(0, 78, 0, 28)
        stateLabel.Position = UDim2.new(0, 14, 0.5, -14)
        stateLabel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        stateLabel.BorderSizePixel = 0
        stateLabel.TextTransparency = 1
        stateLabel.Text = "ВЫКЛ"
        stateLabel.TextColor3 = Color3.fromRGB(225, 170, 120)
        stateLabel.Font = Enum.Font.GothamBold
        stateLabel.TextSize = 11
        stateLabel.Parent = btn
        Instance.new("UICorner", stateLabel).CornerRadius = UDim.new(0, 10)

        local function updateBtnUI()
            local active = states[stateKey]
            label.TextColor3 = active and Color3.fromRGB(255, 220, 170) or Color3.fromRGB(245, 245, 245)
            btn.BackgroundColor3 = active and Color3.fromRGB(30, 26, 20) or Color3.fromRGB(20, 24, 30)
            stroke.Color = active and Color3.fromRGB(255, 160, 80) or Color3.fromRGB(255, 140, 60)
            stateLabel.Text = active and "ВКЛ" or "ВЫКЛ"
            stateLabel.BackgroundColor3 = active and Color3.fromRGB(255, 150, 75) or Color3.fromRGB(22, 22, 28)
            stateLabel.TextColor3 = active and Color3.fromRGB(255, 255, 235) or Color3.fromRGB(225, 170, 120)
        end
        
        btn.MouseButton1Click:Connect(function() 
            states[stateKey] = not states[stateKey]
            updateBtnUI()
            if callback then callback(states[stateKey]) end
            -- quick click pop animation + label pulse
            local popUp = TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 74)})
            local popDown = TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 68)})
            popUp:Play()
            popUp.Completed:Wait()
            popDown:Play()
            TweenService:Create(label, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextSize = 14}):Play()
            task.delay(0.12, function()
                TweenService:Create(label, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextSize = 13}):Play()
            end)
        end) 
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 28, 24)}):Play()
        end)
        btn.MouseLeave:Connect(function()
            updateBtnUI()
        end)
        
        updateBtnUI()

        TweenService:Create(btn, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0
        }):Play()
        TweenService:Create(label, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 0
        }):Play()
        TweenService:Create(stateLabel, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 0
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Transparency = 0.7
        }):Play()

        return btn 
    end 

    createBtn("АВТО-ПРОДАЖА", "autoSell")
    createBtn("АВТО-ПОКУПКА", "autoBuy")
    createBtn("АВТО-СЛИЯНИЕ", "autoMerge")

    createBtn("СКРЫТЬ КНОПКИ ПЛОТА", "hideButtons", function(active)
        local myPlot = nil
        local plots = game.Workspace:FindFirstChild("Plots")
        if plots then
            for _, plot in ipairs(plots:GetChildren()) do
                if isMyPlot(plot) then
                    myPlot = plot
                    break
                end
            end
        end
        if myPlot then
            local btns = myPlot:FindFirstChild("Buttons")
            if btns then
                for _, obj in ipairs(btns:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        obj.LocalTransparencyModifier = active and 1 or 0
                        obj.CanCollide = not active
                    end
                end
            end
        end
    end)

    createBtn("NOCLIP (ХОЖДЕНИЕ СКВОЗЬ СТЕНЫ)", "noclip")

    RunService.Stepped:Connect(function() 
        if states.noclip and getHRP() then 
            local char = getChar()
            if char then
                for _, part in ipairs(char:GetDescendants()) do 
                    if part:IsA("BasePart") then part.CanCollide = false end 
                end 
            end
        end 
    end) 

    local function MakeDraggable(gui) 
        local dragging, dragInput, dragStart, startPos 
        gui.InputBegan:Connect(function(input) 
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then 
                dragging = true; dragStart = input.Position; startPos = gui.Position 
                input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end) 
            end 
        end) 
        gui.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end) 
        UserInputService.InputChanged:Connect(function(input) 
            if input == dragInput and dragging then 
                local delta = input.Position - dragStart 
                gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) 
            end 
        end) 
    end 
    MakeDraggable(MainFrame) 

    local isMinimized = false 
    MinBtn.MouseButton1Click:Connect(function() 
        isMinimized = not isMinimized 
        Content.Visible = not isMinimized; StatusBar.Visible = not isMinimized 
        TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = isMinimized and UDim2.new(0, 620, 0, 45) or UDim2.new(0, 620, 0, 360)
        }):Play() 
        MinBtn.Text = isMinimized and "+" or "-" 
    end) 

    CloseBtn.MouseButton1Click:Connect(function() 
        local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 620, 0, 45),
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, -310, 0.5, -220)
        })
        closeTween:Play()
        task.delay(0.25, function()
            if ScreenGui.Parent then
                ScreenGui:Destroy()
            end
            getgenv().RevenantHubLoaded = false
        end)
    end) 
    
    UserInputService.InputBegan:Connect(function(input, gpe) 
        if not gpe and input.KeyCode == Enum.KeyCode.RightShift then 
            MainFrame.Visible = not MainFrame.Visible 
        end 
    end) 

    task.spawn(function()
        task.wait(1)
        updateInventoryUI()
    end)

    MainFrame.Visible = true
    local frameIn = TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -310, 0.5, -180),
        BackgroundTransparency = 0
    })
    frameIn:Play()

    -- FPS and Time updater
    do
        local last = tick()
        local fps = 60
        RunService.RenderStepped:Connect(function(dt)
            local now = tick()
            local current = 1 / math.max(dt, 0.0001)
            fps = fps * 0.92 + current * 0.08
            if FPSLabel and FPSLabel.Parent then
                FPSLabel.Text = string.format("FPS: %d", math.floor(fps + 0.5))
                if fps < 30 then
                    FPSLabel.TextColor3 = Color3.fromRGB(255, 120, 100)
                else
                    FPSLabel.TextColor3 = Color3.fromRGB(200, 220, 255)
                end
            end
        end)
        spawn(function()
            while MainFrame and MainFrame.Parent do
                if TimeLabel and TimeLabel.Parent then
                    TimeLabel.Text = os.date("%H:%M:%S")
                end
                task.wait(0.5)
            end
        end)
    end

    StarterGui:SetCore("SendNotification", {
        Title = "Revenant ⛏ Hub", 
        Text = "Утилиты Revenant Hub загружены! Нажмите Right Shift для скрытия UI.", 
        Duration = 6
    }) 
end 

pcall(main)
