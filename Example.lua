-- put Library.lua in your executor's workspace folder, or swap this for loadstring(game:HttpGet(url))()
local Library = loadstring(readfile("Library.lua"))()

-- demo validator: accepts any non-empty pair. replace with your own auth check
if not Library:Login({ Validate = function(user, pass) return user ~= "" and pass ~= "" end }) then return end
if not Library:Loader({ Game = "Project Delta", Updated = "N/A", Status = "Testing" }) then return end

local Window = Library:CreateWindow({ Title = "Moneyhax", Suffix = ".net" })

local Combat = Window:AddTab("combat")
local Visuals = Window:AddTab("visuals")
local Misc = Window:AddTab("misc")
local Environment = Window:AddTab("environment")

local Aim = Combat:AddLeftGroupbox("aimbot")
local aimToggle = Aim:AddToggle("AimEnabled", { Text = "enabled" })
aimToggle:AddKeyPicker("AimKey", { Default = "MB2", Mode = "Hold", Text = "aimbot" })
local aimSettings = aimToggle:AddSettings()
aimSettings:AddSlider("AimFov", { Text = "fov", Min = 10, Max = 500, Default = 120, Suffix = "px" })
aimSettings:AddSlider("AimSmooth", { Text = "smoothing", Min = 1, Max = 20, Default = 4, Rounding = 1 })
aimSettings:AddDropdown("AimPart", { Text = "hit part", Values = { "Head", "UpperTorso" }, Default = 1 })

local Esp = Visuals:AddLeftGroupbox("players")
Esp:AddToggle("EspBox", { Text = "box" }):AddColorPicker("EspBoxColor", { Title = "box", Default = Color3.new(1, 1, 1) })
Esp:AddToggle("EspName", { Text = "name" })
local NameOptions = Esp:AddDependencyBox()
NameOptions:AddSlider("EspNameSize", { Text = "name size", Min = 8, Max = 20, Default = 12 })
NameOptions:SetupDependencies({ { Toggles.EspName, true } })

local Other = Misc:AddRightGroupbox("misc")
Other:AddButton("test notification", function() Library:Notify("hello from " .. Library.Title) end)

Library:BuildSettings(Environment)          -- environment > general
Environment:AddSubTab("players"):AddPlayerList() -- environment > players

Toggles.AimEnabled:OnChanged(function(value) print("aimbot", value) end)
Options.AimFov:OnChanged(function(value) print("fov", value) end)
