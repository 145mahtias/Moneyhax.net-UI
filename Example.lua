-- put Library.lua in your executor's workspace folder, or swap this for loadstring(game:HttpGet(url))()
local Library = loadstring(readfile("Library.lua"))()

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

-- demo validator: accepts any non-empty pair. replace with your own auth check
if not Library:Login({ Validate = function(user, pass) return user ~= "" and pass ~= "" end }) then return end
if not Library:Loader({ Game = "Project Delta", Updated = "N/A", Status = "Testing",
    Steps = { -- each runs for real; swap in your own setup functions
        { "waiting for game", function() if not game:IsLoaded() then game.Loaded:Wait() end end },
        { "waiting for character", function()
            local player = game:GetService("Players").LocalPlayer
            if not player.Character then player.CharacterAdded:Wait() end
        end },
        { "building interface" },
    } }) then return end

local Window = Library:CreateWindow({ Title = "Moneyhax", Suffix = ".net" })

local Combat = Window:AddTab("combat")
local Visuals = Window:AddTab("visuals")
local Misc = Window:AddTab("misc")
local Environment = Window:AddTab("environment")

-- combat ------------------------------------------------------------------------
local Aim = Combat:AddLeftGroupbox("aimbot")
local aimToggle = Aim:AddToggle("AimEnabled", { Text = "enabled" })
aimToggle:AddKeyPicker("AimKey", { Default = "MB2", Mode = "Hold", Text = "aimbot" })
local aimSettings = aimToggle:AddSettings()
aimSettings:AddSlider("AimFov", { Text = "fov", Min = 10, Max = 500, Default = 120, Suffix = "px" })
aimSettings:AddSlider("AimSmooth", { Text = "smoothing", Min = 1, Max = 20, Default = 4, Rounding = 1 })
aimSettings:AddDropdown("AimPart", { Text = "hit part", Values = { "Head", "UpperTorso" }, Default = 1 })
Aim:AddToggle("AimFovCircle", { Text = "draw fov circle", Default = true })
    :AddColorPicker("AimFovColor", { Title = "fov circle", Default = Color3.fromRGB(192, 191, 224) })

local Tuning = Combat:AddRightGroupbox("tuning")
Tuning:AddToggle("Smoothing", { Text = "smooth aim", Default = true })
Tuning:AddSlider("HitChance", { Text = "hit chance", Min = 0, Max = 100, Default = 70, Suffix = "%" })
Tuning:AddSlider("MaxDistance", { Text = "max distance", Min = 50, Max = 2000, Default = 600, Suffix = " studs" })
Tuning:AddDropdown("Priority", { Text = "target priority", Values = { "crosshair", "distance", "health" }, Default = 1 })
Tuning:AddDropdown("Checks", { Text = "checks", Multi = true, Values = { "team", "alive", "visible", "friend" }, Default = { "team", "alive" } })

local Hit = Combat:AddRightGroupbox("hit feedback")
Hit:AddToggle("Hitmarker", { Text = "hitmarker" })
    :AddColorPicker("HitmarkerColor", { Title = "hitmarker", Default = Color3.new(1, 1, 1) })
Hit:AddSlider("HitmarkerTime", { Text = "duration", Min = 0.1, Max = 2, Default = 0.4, Rounding = 1, Suffix = "s" })
Hit:AddDropdown("HitSound", { Text = "hit sound", Values = { "none", "tick", "bell", "bonk" }, Default = 1 })
Hit:AddSlider("HitVolume", { Text = "volume", Min = 0, Max = 10, Default = 5 })

-- visuals > players -------------------------------------------------------------
local PlayersTab = Visuals:AddSubTab("players")
local Esp = PlayersTab:AddLeftGroupbox("players")
Esp:AddToggle("EspBox", { Text = "box" }):AddColorPicker("EspBoxColor", { Title = "box", Default = Color3.new(1, 1, 1) })
Esp:AddToggle("EspName", { Text = "name" })
local NameOptions = Esp:AddDependencyBox()
NameOptions:AddSlider("EspNameSize", { Text = "name size", Min = 8, Max = 20, Default = 12 })
NameOptions:SetupDependencies({ { Toggles.EspName, true } })
Esp:AddToggle("EspHealth", { Text = "health bar" })
    :AddColorPicker("EspHealthHigh", { Title = "full health", Default = Color3.fromRGB(110, 220, 120) })
    :AddColorPicker("EspHealthLow", { Title = "low health", Default = Color3.fromRGB(220, 70, 70) })
Esp:AddToggle("EspDistance", { Text = "distance" })
Esp:AddDivider()
Esp:AddSlider("EspMaxDistance", { Text = "esp range", Min = 100, Max = 3000, Default = 1000, Suffix = " studs" })

local Chams = PlayersTab:AddRightGroupbox("chams")
local chamsToggle = Chams:AddToggle("Chams", { Text = "enabled" })
chamsToggle:AddColorPicker("ChamsFill", { Title = "fill", Default = Color3.fromRGB(150, 130, 210), Transparency = 0.5 })
chamsToggle:AddColorPicker("ChamsOutline", { Title = "outline", Default = Color3.new(1, 1, 1) })
Chams:AddDropdown("ChamsMode", { Text = "visibility", Values = { "always", "visible only", "hidden only" }, Default = 1 })
Chams:AddToggle("ChamsTeam", { Text = "include teammates" })

local Preview = PlayersTab:AddRightGroupbox("esp options")
Preview:AddDropdown("EspElements", { Text = "elements", Multi = true,
    Values = { "box", "name", "health", "distance", "weapon" }, Default = { "box", "name" } })
Preview:AddLabel("hold to peek"):AddKeyPicker("EspPeekKey", { Default = "LeftAlt", Mode = "Hold", Text = "esp peek" })

-- visuals > world (these do run: client-side camera and lighting only, restored when switched off) --
local WorldTab = Visuals:AddSubTab("world")
local Light = WorldTab:AddLeftGroupbox("lighting")
Light:AddToggle("Fullbright", { Text = "fullbright" })
    :AddColorPicker("AmbientColor", { Title = "ambient", Default = Color3.fromRGB(200, 200, 200) })
Light:AddToggle("CustomTime", { Text = "custom time" })
Light:AddSlider("ClockTime", { Text = "time of day", Min = 0, Max = 24, Default = 14, Rounding = 1, Suffix = "h" })

local Cam = WorldTab:AddRightGroupbox("camera")
Cam:AddToggle("CustomFov", { Text = "custom fov" })
Cam:AddSlider("CamFov", { Text = "field of view", Min = 30, Max = 120, Default = 90, Suffix = " deg" })
Cam:AddButton("reset fov", function()
    Options.CamFov:SetValue(70)
    Library:Notify("fov reset to 70")
end)

local saved = {} -- values from before a feature was switched on, so switching off puts them back
local function restore(key, setter)
    if saved[key] ~= nil then setter(saved[key]); saved[key] = nil end
end

Toggles.Fullbright:OnChanged(function(on)
    if on then
        saved.Light = saved.Light or { Brightness = Lighting.Brightness, GlobalShadows = Lighting.GlobalShadows,
            Ambient = Lighting.Ambient }
    else
        restore("Light", function(s)
            Lighting.Brightness, Lighting.GlobalShadows, Lighting.Ambient = s.Brightness, s.GlobalShadows, s.Ambient
        end)
    end
end)
Toggles.CustomTime:OnChanged(function(on)
    if on then saved.Time = saved.Time or Lighting.ClockTime
    else restore("Time", function(t) Lighting.ClockTime = t end) end
end)
Toggles.CustomFov:OnChanged(function(on)
    local camera = workspace.CurrentCamera
    if on then
        if camera then saved.Fov = saved.Fov or camera.FieldOfView end
    else
        restore("Fov", function(f) if camera then camera.FieldOfView = f end end)
    end
end)

Library:Connect(RunService.RenderStepped, function()
    if Toggles.Fullbright.Value then
        Lighting.Brightness, Lighting.GlobalShadows, Lighting.Ambient = 2, false, Options.AmbientColor.Value
    end
    if Toggles.CustomTime.Value then Lighting.ClockTime = Options.ClockTime.Value end
    local camera = workspace.CurrentCamera
    if Toggles.CustomFov.Value and camera then camera.FieldOfView = Options.CamFov.Value end
end)

-- misc --------------------------------------------------------------------------
local Utility = Misc:AddLeftGroupbox("utility")
Utility:AddButton("test notification", function() Library:Notify("hello from " .. Library.Title) end)
Utility:AddButton({ Text = "rejoin (double click)", DoubleClick = true, Func = function()
    Library:Notify("demo only: rejoin is not wired up", 3)
end })
Utility:AddDivider()
Utility:AddInput("NoteText", { Placeholder = "type a note, press enter", Finished = true,
    Callback = function(text) if text ~= "" then Library:Notify("note: " .. text, 3) end end })
Utility:AddButton("clear note", function() Options.NoteText:SetValue("") end)

local Binds = Misc:AddRightGroupbox("keybinds")
Binds:AddLabel("panic key"):AddKeyPicker("PanicKey", { Default = "End", Mode = "Toggle", Text = "panic",
    Callback = function() Library:Notify("panic pressed (demo, nothing happens)", 2) end })
Binds:AddToggle("AutoNotify", { Text = "notify on toggle", Default = true })
Binds:AddLabel("right click a key to change its mode")

local Info = Misc:AddRightGroupbox("info")
local player = game:GetService("Players").LocalPlayer
Info:AddLabel("user: " .. player.Name)
Info:AddLabel("place id: " .. tostring(game.PlaceId))
Info:AddLabel("ui: " .. Library.Title .. Library.Suffix)

-- environment -------------------------------------------------------------------
Library:BuildSettings(Environment)               -- environment > general
Environment:AddSubTab("players"):AddPlayerList() -- environment > players

-- callbacks ---------------------------------------------------------------------
Toggles.AimEnabled:OnChanged(function(value) print("aimbot", value) end)
Options.AimFov:OnChanged(function(value) print("fov", value) end)
Options.HitSound:OnChanged(function(value) print("hit sound", value) end)

for _, name in ipairs({ "AimEnabled", "EspBox", "Chams", "Fullbright", "CustomFov", "Hitmarker" }) do
    local toggle = Toggles[name]
    local ready = false -- OnChanged fires once on registration; skip that one
    toggle:OnChanged(function(value)
        if ready and not Library.Unloaded and Toggles.AutoNotify.Value then Library:Notify(name .. (value and " on" or " off"), 2) end
    end)
    ready = true
end

Library:OnUnload(function()
    -- Library:Unload switches every toggle off first, which already restores lighting and fov
    print("[" .. Library.Title .. "] unloaded")
end)

Library:Notify("loaded " .. Library.Title .. Library.Suffix, 4)
