-- 1. Load LinoriaLib and its Addons from the repository
local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

-- 2. Create the Window
local Window = Library:CreateWindow({
    Title = '7ten Hub | Football Fusion',
    Center = true,
    AutoShow = true,
    TabWidth = 160
})

-- 3. Define Tabs
local Tabs = {
    Throwing = Window:AddTab('Throwing'),
    Catching = Window:AddTab('Catching'),
    Player = Window:AddTab('Player'),
    Visuals = Window:AddTab('Visuals'),
    Automatics = Window:AddTab('Automatics'),
    ['UI Settings'] = Window:AddTab('Settings'),
}

----------------------------------------------------------------
-- TAB: THROWING
----------------------------------------------------------------
local LeftThrowBox = Tabs.Throwing:AddLeftGroupbox('Throw Assists')

LeftThrowBox:AddToggle('PowerHelper', {
    Text = 'Custom Throw Power',
    Default = false,
})

LeftThrowBox:AddSlider('ThrowPowerMultiplier', {
    Text = 'Power Multiplier',
    Default = 1.0,
    Min = 0.5,
    Max = 2.0,
    Rounding = 2,
})

----------------------------------------------------------------
-- TAB: CATCHING (Magnets & Hitbox)
----------------------------------------------------------------
local LeftCatchBox = Tabs.Catching:AddLeftGroupbox('Magnets')

LeftCatchBox:AddToggle('MagnetToggle', {
    Text = 'Magnet',
    Default = false,
    Tooltip = 'Pulls or adjusts catch radius towards the football',
})

LeftCatchBox:AddSlider('MagnetDistance', {
    Text = 'Magnet Distance',
    Default = 5,
    Min = 1,
    Max = 20,
    Rounding = 1,
})

LeftCatchBox:AddSlider('MagnetChance', {
    Text = 'Magnet Chance',
    Default = 100,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Suffix = '%',
})

LeftCatchBox:AddDropdown('MagnetMode', {
    Values = { 'Normal', 'Legit' },
    Default = 1,
    Text = 'Magnet Mode',
})

LeftCatchBox:AddDropdown('MagnetType', {
    Values = { 'FTI', 'Standard' },
    Default = 1,
    Text = 'Magnet Type',
})

LeftCatchBox:AddToggle('ShowHitbox', {
    Text = 'Show Magnet Hitbox',
    Default = false,
})

----------------------------------------------------------------
-- TAB: PLAYER (Speed & Jump)
----------------------------------------------------------------
local LeftPlayerBox = Tabs.Player:AddLeftGroupbox('Movement Modifications')

LeftPlayerBox:AddToggle('SpeedToggle', {
    Text = 'Enable WalkSpeed',
    Default = false,
})

LeftPlayerBox:AddSlider('WalkSpeedSlider', {
    Text = 'WalkSpeed',
    Default = 16,
    Min = 16,
    Max = 30,
    Rounding = 1,
})

-- Handle WalkSpeed Updates Dynamically
Toggles.SpeedToggle:OnChanged(function()
    local player = game.Players.LocalPlayer
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = Toggles.SpeedToggle.Value and Options.WalkSpeedSlider.Value or 16
    end
end)

Options.WalkSpeedSlider:OnChanged(function()
    if Toggles.SpeedToggle.Value then
        local player = game.Players.LocalPlayer
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = Options.WalkSpeedSlider.Value
        end
    end
end)

----------------------------------------------------------------
-- TAB: VISUALS (Ball Landing Predictor & ESP)
----------------------------------------------------------------
local RightVisualBox = Tabs.Visuals:AddRightGroupbox('Ball Landing Predictor')

RightVisualBox:AddToggle('PredictorToggle', {
    Text = 'Landing Indicator',
    Default = false,
})

RightVisualBox:AddLabel('Indicator Color'):AddColorPicker('PredictorColor', {
    Default = Color3.fromRGB(150, 0, 255), -- Purple theme accent
})

-- Drawing setup for the ball indicator
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local predictionDot = Drawing.new("Circle")
predictionDot.Visible = false
predictionDot.Radius = 8
predictionDot.Thickness = 2
predictionDot.Filled = true

RunService.RenderStepped:Connect(function()
    if not Toggles.PredictorToggle.Value then 
        predictionDot.Visible = false
        return 
    end
    
    predictionDot.Color = Options.PredictorColor.Value
    
    local foundBall = nil
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj.Name == "Football" or (obj:IsA("BasePart") and obj.AssemblyLinearVelocity.Magnitude > 20) then
            foundBall = obj
            break
        end
    end
    
    if foundBall then
        local pos = foundBall.Position
        local vel = foundBall.AssemblyLinearVelocity
        local gravity = Vector3.new(0, -Workspace.Gravity, 0)
        local landingSpot = pos + (vel * 0.5) + (0.5 * gravity * 0.25)
        
        local screenPos, onScreen = Workspace.CurrentCamera:WorldToViewportPoint(landingSpot)
        if onScreen then
            predictionDot.Position = Vector2.new(screenPos.X, screenPos.Y)
            predictionDot.Visible = true
        else
            predictionDot.Visible = false
        end
    else
        predictionDot.Visible = false
    end
end)

----------------------------------------------------------------
-- TAB: AUTOMATICS
----------------------------------------------------------------
local AutoBox = Tabs.Automatics:AddLeftGroupbox('Automation')

AutoBox:AddToggle('AutoCatch', {
    Text = 'Auto Catch Assist',
    Default = false,
})

----------------------------------------------------------------
-- TAB: UI SETTINGS (Theme & Config Management)
----------------------------------------------------------------
local MenuGroup = Tabs['UI Settings']:AddLeftGroupbox('Menu')

MenuGroup:AddButton('Unload Hub', function() 
    predictionDot:Remove()
    Library:Unload() 
end)

MenuGroup:AddLabel('Menu Bind'):AddKeyPicker('MenuKeybind', { Default = 'End', Text = 'Menu keybind', NoUI = true })

Library.ToggleKeybind = Options.MenuKeybind

-- Setup Theme and Save Managers
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
ThemeManager:ApplyToTab(Tabs['UI Settings'])
SaveManager:BuildConfigSection(Tabs['UI Settings'])
SaveManager:LoadAutoloadConfig()

Library:Notify("7ten Hub loaded successfully!", 4)
