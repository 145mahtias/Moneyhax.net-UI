-- Library.lua : pixel-style executor UI with LinoriaLib-style Toggles / Options
local function service(name)
    local s = game:GetService(name)
    return cloneref and cloneref(s) or s
end

local Players = service("Players")
local UserInputService = service("UserInputService")
local RunService = service("RunService")
local HttpService = service("HttpService")
local TextService = service("TextService")
local Lighting = service("Lighting")
local Stats = service("Stats")
local Marketplace = service("MarketplaceService")
local TweenService = service("TweenService")
local LocalPlayer = Players.LocalPlayer

local Library = {
    Toggles = {}, Options = {}, Registry = {}, Connections = {}, KeyPickers = {},
    Priorities = {}, Ignore = {}, Unloaded = false,
    Folder = "Moneyhax", Title = "Moneyhax", Suffix = ".net", UID = tostring(LocalPlayer.UserId),
    ToggleKey = Enum.KeyCode.RightShift, TextSize = 12,
    ToggleTime = 0.18, SliderTime = 0.12, DropTime = 0.22, RevealTime = 0.55, StepTime = 0.5,
    PageOutTime = 0.1, PageInTime = 0.16,
}

local env = getgenv and getgenv() or _G
env.Toggles, env.Options = Library.Toggles, Library.Options

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function theme(accent, back, inner, section, border)
    return { Accent = accent, Background = back, Inner = inner, Section = section, Border = border,
        Text = rgb(255, 255, 255), Dim = rgb(140, 140, 140), Edge = border:Lerp(accent, 0.4) }
end

Library.ThemeOrder = { "Aptitude", "Lavender", "Gamesense", "Entropy", "Dracula", "Wine" }
Library.Themes = {
    Aptitude = theme(rgb(192, 191, 224), rgb(20, 19, 25), rgb(17, 16, 20), rgb(20, 19, 24), rgb(32, 31, 38)),
    Lavender = theme(rgb(150, 130, 210), rgb(27, 22, 40), rgb(23, 19, 34), rgb(28, 23, 41), rgb(45, 37, 66)),
    Gamesense = theme(rgb(150, 190, 70), rgb(22, 28, 20), rgb(19, 24, 17), rgb(23, 29, 20), rgb(38, 48, 32)),
    Entropy = theme(rgb(140, 170, 220), rgb(36, 36, 44), rgb(32, 32, 39), rgb(38, 38, 46), rgb(56, 56, 68)),
    Dracula = theme(rgb(154, 130, 180), rgb(36, 37, 49), rgb(31, 32, 43), rgb(37, 38, 51), rgb(56, 58, 76)),
    Wine = theme(rgb(190, 50, 70), rgb(40, 14, 19), rgb(33, 11, 16), rgb(39, 14, 19), rgb(62, 24, 31)),
}
Library.Theme = table.clone(Library.Themes.Aptitude)
Library.ThemeName = "Aptitude"

-- font ----------------------------------------------------------------------
local FontFace = Font.fromEnum(Enum.Font.Code)
do
    local ok, err = pcall(function()
        if not isfolder(Library.Folder) then makefolder(Library.Folder) end
        local ttf = Library.Folder .. "/ProggyClean.ttf"
        local json = Library.Folder .. "/ProggyClean.json"
        if not isfile(ttf) then
            writefile(ttf, game:HttpGet("https://raw.githubusercontent.com/ocornut/imgui/master/misc/fonts/ProggyClean.ttf"))
        end
        writefile(json, HttpService:JSONEncode({
            name = "ProggyClean",
            faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        FontFace = Font.new(getcustomasset(json))
    end)
    if not ok then warn("[ui] ProggyClean unavailable, using Code font: " .. tostring(err)) end
end

-- ProggyClean has no bold face, so headings get their own
local HeadingFont = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)

-- pixel outline tiles (grayscale PNGs, tinted by the theme) -------------------
local Tiles = {}
do
    local sources = {
        h1 = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\128\000\000\000\001\008\000\000\000\000\051\185\249\106\000\000\000\040\073\068\065\084\120\218\099\248\143\004\174\033\129\077\064\208\135\004\242\128\032\004\009\056\097\001\200\242\032\245\200\250\065\230\033\155\015\179\019\000\100\160\075\085\083\157\228\106\000\000\000\000\073\069\078\068\174\066\096\130",
        v1 = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\001\000\000\000\128\008\000\000\000\000\239\146\092\040\000\000\000\043\073\068\065\084\120\218\099\248\207\128\029\094\195\001\055\065\097\031\014\152\007\133\033\056\160\019\145\016\151\126\152\249\184\236\135\185\015\151\251\209\252\009\000\125\234\075\085\134\052\054\107\000\000\000\000\073\069\078\068\174\066\096\130",
        h2 = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\128\000\000\000\002\008\000\000\000\000\181\045\139\196\000\000\000\045\073\068\065\084\120\218\099\248\143\004\174\033\129\077\064\208\135\004\242\128\032\004\009\056\097\001\200\242\032\245\200\250\065\230\033\155\015\179\147\097\032\044\069\006\000\078\160\150\169\022\073\182\095\000\000\000\000\073\069\078\068\174\066\096\130",
        v2 = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\002\000\000\000\128\008\000\000\000\000\004\165\231\043\000\000\000\057\073\068\065\084\120\218\133\194\049\013\000\064\008\003\064\180\161\001\029\072\169\152\138\193\014\191\118\232\135\203\197\078\156\135\018\062\037\090\150\223\178\242\158\191\117\175\150\240\091\130\114\124\202\217\251\250\015\033\180\150\169\253\098\043\077\000\000\000\000\073\069\078\068\174\066\096\130",
    }
    local ok, err = pcall(function()
        if not isfolder(Library.Folder) then makefolder(Library.Folder) end
        for name, bytes in pairs(sources) do
            local path = Library.Folder .. "/edge_" .. name .. ".png"
            writefile(path, bytes)
            Tiles[name] = getcustomasset(path)
        end
    end)
    if not ok then warn("[ui] pixel tiles unavailable, using solid outlines: " .. tostring(err)) end
end

-- helpers --------------------------------------------------------------------
function Library:Connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self.Connections, c)
    return c
end

-- one live tween per instance and channel, so fast clicks and drags do not fight
local running = setmetatable({}, { __mode = "k" })
function Library:Tween(inst, duration, props, channel)
    channel = channel or "main"
    running[inst] = running[inst] or {}
    if running[inst][channel] then running[inst][channel]:Cancel() end
    local tween = TweenService:Create(inst, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    running[inst][channel] = tween
    tween:Play()
    return tween
end

-- animated version of Set: binds the theme key, then eases toward it
function Library:Fade(inst, prop, key, duration)
    self.Registry[inst] = self.Registry[inst] or {}
    self.Registry[inst][prop] = key
    self:Tween(inst, duration, { [prop] = self.Theme[key] }, prop)
end

-- slide a clipping frame between 0 and `height`, hiding it once closed
local function slide(clip, open, height)
    if open then clip.Visible = true end
    local tween = Library:Tween(clip, Library.DropTime, { Size = UDim2.new(1, 0, 0, open and height or 0) })
    if not open then
        tween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed then clip.Visible = false end
        end)
    end
end

function Library:Safe(fn, ...)
    if not fn then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[ui] callback error: " .. tostring(err)) end
end

-- props whose value is a string naming a theme key stay bound to the theme
local themed = { BackgroundColor3 = true, TextColor3 = true, Color = true, ImageColor3 = true, ScrollBarImageColor3 = true }

function Library:Set(inst, prop, key)
    self.Registry[inst] = self.Registry[inst] or {}
    self.Registry[inst][prop] = key
    inst[prop] = self.Theme[key]
end

local function new(class, props, children)
    local inst = Instance.new(class)
    if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
    if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
        inst.FontFace = FontFace
        inst.TextSize = Library.TextSize
        inst.TextStrokeTransparency = 0.5
        inst.BackgroundTransparency = 1
        inst.Text = ""
        Library:Set(inst, "TextColor3", "Dim")
    end
    if class == "TextButton" then inst.AutoButtonColor = false end
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            if themed[k] and type(v) == "string" then Library:Set(inst, k, v) else inst[k] = v end
        end
    end
    for _, child in ipairs(children or {}) do child.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

-- one tiled strip; thickness 2 uses the dithered two-row tile
local function strip(parent, key, vertical, thickness, position, size, z)
    local name = (vertical and "v" or "h") .. thickness
    local img = new("ImageLabel", { Parent = parent, Position = position, Size = size, ZIndex = z or 10,
        BackgroundTransparency = 1 })
    if Tiles[name] then
        img.Image = Tiles[name]
        img.ScaleType = Enum.ScaleType.Tile
        img.TileSize = vertical and UDim2.fromOffset(thickness, 128) or UDim2.fromOffset(128, thickness)
        img.ResampleMode = Enum.ResamplerMode.Pixelated
        Library:Set(img, "ImageColor3", key)
    else
        img.BackgroundTransparency = 0
        Library:Set(img, "BackgroundColor3", key)
    end
    return img
end

-- four strips just outside the parent. Scale-based, so AutomaticSize parents still shrink
local function stroke(parent, key, thickness)
    key = key == "Accent" and "Accent" or "Edge"
    local t = thickness or (key == "Accent" and 2 or 1)
    local sides = {
        strip(parent, key, false, t, UDim2.fromOffset(-t, -t), UDim2.new(1, 2 * t, 0, t)),
        strip(parent, key, false, t, UDim2.new(0, -t, 1, 0), UDim2.new(1, 2 * t, 0, t)),
        strip(parent, key, true, t, UDim2.fromOffset(-t, 0), UDim2.new(0, t, 1, 0)),
        strip(parent, key, true, t, UDim2.fromScale(1, 0), UDim2.new(0, t, 1, 0)),
    }
    return { SetKey = function(_, newKey)
        for _, img in ipairs(sides) do
            Library:Set(img, img.Image ~= "" and "ImageColor3" or "BackgroundColor3", newKey)
        end
    end }
end

local function list(parent, pad, horizontal)
    return new("UIListLayout", { Parent = parent, Padding = UDim.new(0, pad or 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical })
end

local function shade(parent)
    new("UIGradient", { Parent = parent, Rotation = 90,
        Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(190, 190, 190)) })
end

local function textWidth(text)
    -- ProggyClean is monospace (~0.58em); avoids TextService not knowing custom fonts
    return math.ceil(#text * Library.TextSize * 0.6)
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function drag(guiObject, onMove)
    Library:Connect(guiObject.InputBegan, function(input)
        if not isPress(input) then return end
        Library.Dragging = onMove
        onMove(input.Position)
    end)
end

local function makeDraggable(handle, target)
    local grab, origin
    Library:Connect(handle.InputBegan, function(input)
        if not isPress(input) then return end
        grab, origin = input.Position, target.Position
        Library.Dragging = function(pos)
            local d = pos - grab
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
end

Library:Connect(UserInputService.InputChanged, function(input)
    if Library.Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        Library.Dragging(input.Position)
    end
end)
Library:Connect(UserInputService.InputEnded, function(input)
    if isPress(input) then Library.Dragging = nil end
end)

local Gui = new("ScreenGui", { Name = HttpService:GenerateGUID(false), ResetOnSpawn = false,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
Gui.Parent = gethui and gethui() or service("CoreGui")
Library.Gui = Gui

-- title: ProggyClean struck twice (1px apart) for bold, sliced into cells so the wave stays blocky
local function waveTitle(outer)
    local CELL_W, CELL_H, ROWS, TOP = 3, 4, 7, 1 -- rows span the whole title bar so no glyph gets clipped
    local text = Library.Title .. Library.Suffix
    local size = Library.TextSize + 1
    local span = textWidth(text) + 16
    local boxWidth = outer.Size.X.Offset
    local holder = new("Frame", { Parent = outer, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Active = true })
    local cells = {}
    local first = math.floor((boxWidth - span) / 2)
    for col = 0, math.ceil(span / CELL_W) - 1 do
        for r = 0, ROWS - 1 do
            local x, y = first + col * CELL_W, TOP + r * CELL_H
            local clip = new("Frame", { Parent = holder, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(CELL_W, CELL_H),
                BackgroundTransparency = 1, ClipsDescendants = true })
            local labels = {}
            for strike = 0, 1 do
                labels[#labels + 1] = new("TextLabel", { Parent = clip, Position = UDim2.fromOffset(strike - x, -y),
                    Size = UDim2.fromOffset(boxWidth, 30), Text = text, TextSize = size, TextStrokeTransparency = 1 })
            end
            cells[#cells + 1] = { labels = labels, phase = col + r }
        end
    end

    local last, connection = nil, nil
    local function paint(step)
        local accent = Library.Theme.Accent
        local dark = accent:Lerp(Color3.new(0, 0, 0), 0.45)
        for _, cell in ipairs(cells) do
            local t = (cell.phase - step) % 24
            local k = (t <= 12 and t or 24 - t) / 12 -- triangle wave, 0..1
            k = math.floor(k * 5 + 0.5) / 5          -- hard colour steps
            local color
            if k < 0.5 then
                color = Color3.new(1, 1, 1):Lerp(accent, k * 2)
            else
                color = accent:Lerp(dark, (k - 0.5) * 2)
            end
            for _, label in ipairs(cell.labels) do label.TextColor3 = color end
        end
    end
    -- TextColor3 is driven here, so drop the theme binding these labels got on creation
    for _, cell in ipairs(cells) do
        for _, label in ipairs(cell.labels) do Library.Registry[label] = nil end
    end
    paint(0)
    connection = Library:Connect(RunService.RenderStepped, function()
        if not outer.Parent then connection:Disconnect() return end
        local step = math.floor(os.clock() * 14)
        if step ~= last then last = step; paint(step) end
    end)
    return holder
end

-- window shell shared by main, login and loader
local function shell(width, height)
    local outer = new("Frame", { Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height), BackgroundColor3 = "Background", Active = true })
    stroke(outer, "Accent")
    local title = waveTitle(outer)
    makeDraggable(title, outer)
    local inner = new("Frame", { Parent = outer, Position = UDim2.fromOffset(10, 30), Size = UDim2.new(1, -20, 1, -40),
        BackgroundColor3 = "Inner" })
    stroke(inner, "Accent")
    return outer, inner
end

-- pixel dissolve: blocks cover the window, then clear (or fill) along a diagonal
local function pixelCover(outer, hidden)
    local block = 20
    local width, height = outer.Size.X.Offset + 4, outer.Size.Y.Offset + 4
    local cover = new("Frame", { Parent = outer, Position = UDim2.fromOffset(-2, -2), Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 1, ZIndex = 40 })
    local blocks = {}
    local cols, rows = math.ceil(width / block), math.ceil(height / block)
    for x = 0, cols - 1 do
        for y = 0, rows - 1 do
            local f = new("Frame", { Parent = cover, Position = UDim2.fromOffset(x * block, y * block),
                Size = UDim2.fromOffset(math.min(block, width - x * block), math.min(block, height - y * block)),
                BackgroundColor3 = "Background", BackgroundTransparency = hidden and 0 or 1 })
            table.insert(blocks, { frame = f, at = (x + y) / math.max(cols + rows - 2, 1) })
        end
    end
    return cover, blocks
end

local function dissolve(cover, blocks, showing)
    local start = os.clock()
    local k
    repeat
        k = math.clamp((os.clock() - start) / Library.RevealTime, 0, 1)
        for _, b in ipairs(blocks) do
            local v = math.clamp((k - b.at * 0.7) / 0.3, 0, 1)
            v = math.floor(v * 3 + 0.5) / 3 -- stepped, so it reads as pixels
            b.frame.BackgroundTransparency = showing and v or 1 - v
        end
        task.wait()
    until k >= 1 or Library.Unloaded
    if showing then cover:Destroy() end
end

-- for the length of a fade the window sits in a fullscreen CanvasGroup: it fades as one piece and
-- its strokes (which sit outside the frame) are not clipped
local function fadeHost(outer, startTransparency)
    local host = new("CanvasGroup", { Parent = Gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        GroupTransparency = startTransparency })
    outer.Parent = host
    return host
end

-- page fade without a CanvasGroup: the transparency of every part is scaled toward invisible,
-- so the tiled outline images keep rendering exactly as they were built
local function snapshot(root)
    local list = {}
    for _, inst in ipairs(root:GetDescendants()) do
        local props = {}
        if inst:IsA("GuiObject") then props.BackgroundTransparency = inst.BackgroundTransparency end
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            props.TextTransparency, props.TextStrokeTransparency = inst.TextTransparency, inst.TextStrokeTransparency
        end
        if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then props.ImageTransparency = inst.ImageTransparency end
        if inst:IsA("ScrollingFrame") then props.ScrollBarImageTransparency = inst.ScrollBarImageTransparency end
        if next(props) then table.insert(list, { inst, props }) end
    end
    return list
end

local function applyAlpha(list, alpha) -- 1 = as built, 0 = invisible
    for _, entry in ipairs(list) do
        local inst = entry[1]
        if inst.Parent then
            for prop, base in pairs(entry[2]) do inst[prop] = 1 - (1 - base) * alpha end
        end
    end
end

local function reveal(outer) -- returns at once; the window fades in while the pixel cover clears
    local host = fadeHost(outer, 1)
    local cover, blocks = pixelCover(outer, true)
    Library:Tween(host, Library.RevealTime, { GroupTransparency = 0 })
    task.spawn(function()
        dissolve(cover, blocks, true)
        if Library.Unloaded then return end
        outer.Parent = Gui
        host:Destroy()
    end)
end

local function conceal(outer) -- yields until the window is gone; the window fades out while the cover closes
    local host = fadeHost(outer, 0)
    local cover, blocks = pixelCover(outer, false)
    Library:Tween(host, Library.RevealTime, { GroupTransparency = 1 })
    dissolve(cover, blocks, false)
    host:Destroy() -- takes the window with it; callers destroy it again harmlessly
end

local function textButton(parent, text, props)
    local b = new("TextButton", { Parent = parent, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 0,
        BackgroundColor3 = "Section", Text = text })
    for k, v in pairs(props or {}) do b[k] = v end
    stroke(b)
    shade(b)
    Library:Connect(b.MouseEnter, function() Library:Set(b, "TextColor3", "Text") end)
    Library:Connect(b.MouseLeave, function() Library:Set(b, "TextColor3", "Dim") end)
    return b
end

local function inputBox(parent, placeholder, masked)
    local holder = new("Frame", { Parent = parent, Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = "Section" })
    stroke(holder)
    shade(holder)
    local box = new("TextBox", { Parent = holder, Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -10, 1, 0),
        PlaceholderText = placeholder, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true })
    local value = ""
    if masked then
        box.TextTransparency, box.TextStrokeTransparency = 1, 1
        local stars = new("TextLabel", { Parent = holder, Position = box.Position, Size = box.Size,
            TextXAlignment = Enum.TextXAlignment.Left })
        Library:Connect(box:GetPropertyChangedSignal("Text"), function() stars.Text = string.rep("*", #box.Text) end)
    end
    Library:Connect(box:GetPropertyChangedSignal("Text"), function() value = box.Text end)
    return box, function() return value end
end

-- notifications ---------------------------------------------------------------
local Notes = new("Frame", { Parent = Gui, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -8),
    Size = UDim2.fromOffset(400, 500), BackgroundTransparency = 1, ZIndex = 100 })
list(Notes, 5).VerticalAlignment = Enum.VerticalAlignment.Bottom
Notes:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Right

function Library:Notify(text, duration)
    duration = duration or 4
    local f = new("Frame", { Parent = Notes, Size = UDim2.fromOffset(textWidth(text) + 20, 23), BackgroundColor3 = "Section" })
    stroke(f)
    new("TextLabel", { Parent = f, Size = UDim2.fromScale(1, 1), Text = text, TextColor3 = "Text" })
    local bar = new("Frame", { Parent = f, Position = UDim2.new(0, 2, 1, -3), Size = UDim2.new(0, 0, 0, 1), BackgroundColor3 = "Accent" })
    bar:TweenSize(UDim2.new(1, -4, 0, 1), Enum.EasingDirection.In, Enum.EasingStyle.Linear, duration, true)
    task.delay(duration, function() f:Destroy() end)
end

-- color picker popup -----------------------------------------------------------
local popup
local function closePopup()
    if popup then
        for _, inst in ipairs(popup) do inst:Destroy() end
        popup = nil
        Library.Dragging = nil
    end
end

local function openPicker(picker, anchor)
    closePopup()
    local blocker = new("TextButton", { Parent = Gui, Size = UDim2.fromScale(1, 1), ZIndex = 50 })
    local dim = Library.Main and new("Frame", { Parent = Library.Main, Size = UDim2.fromScale(1, 1), ZIndex = 20,
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5 })
    local at = anchor.AbsolutePosition
    local inset = service("GuiService"):GetGuiInset()
    local box = new("Frame", { Parent = Gui, ZIndex = 51, Active = true, BackgroundColor3 = "Background",
        Position = UDim2.fromOffset(at.X, at.Y + inset.Y + 16), Size = UDim2.fromOffset(222, 188) })
    stroke(box)
    new("TextLabel", { Parent = box, Size = UDim2.new(1, 0, 0, 24), Text = picker.Title, TextColor3 = "Text", FontFace = HeadingFont })
    local body = new("Frame", { Parent = box, Position = UDim2.fromOffset(6, 26), Size = UDim2.fromOffset(210, 156), BackgroundColor3 = "Inner" })
    stroke(body, "Accent")

    local h, s, v = picker.Value:ToHSV()
    local alpha = picker.Transparency

    local sv = new("Frame", { Parent = body, Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(152, 138),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1), Active = true })
    local white = new("Frame", { Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
    new("UIGradient", { Parent = white, Transparency = NumberSequence.new(0, 1) })
    local black = new("Frame", { Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 2 })
    new("UIGradient", { Parent = black, Rotation = 90, Transparency = NumberSequence.new(1, 0) })
    local dot = new("Frame", { Parent = sv, Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3,
        BackgroundColor3 = Color3.new(1, 1, 1) })
    new("UIStroke", { Parent = dot, Color = Color3.new(0, 0, 0) })

    local hue = new("Frame", { Parent = body, Position = UDim2.fromOffset(168, 9), Size = UDim2.fromOffset(13, 138),
        BackgroundColor3 = Color3.new(1, 1, 1), Active = true })
    local keys = {}
    for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i == 6 and 0.999 or i / 6, 1, 1)) end
    new("UIGradient", { Parent = hue, Rotation = 90, Color = ColorSequence.new(keys) })
    local alphaBar = new("Frame", { Parent = body, Position = UDim2.fromOffset(188, 9), Size = UDim2.fromOffset(13, 138), Active = true })
    new("UIGradient", { Parent = alphaBar, Rotation = 90, Transparency = NumberSequence.new(0, 0.85) })

    local hueMark = new("Frame", { Parent = body, Size = UDim2.fromOffset(13, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 })
    local alphaMark = new("Frame", { Parent = body, Size = UDim2.fromOffset(13, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3 })

    local function refresh(fire)
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        alphaBar.BackgroundColor3 = Color3.fromHSV(h, s, v)
        dot.Position = UDim2.fromScale(s, 1 - v)
        hueMark.Position = UDim2.fromOffset(168, 9 + h * 136)
        alphaMark.Position = UDim2.fromOffset(188, 9 + alpha * 136)
        if fire then picker:SetValue(Color3.fromHSV(h, s, v), alpha) end
    end

    local function frac(obj, pos)
        local p, size = obj.AbsolutePosition, obj.AbsoluteSize
        return math.clamp((pos.X - p.X) / math.max(size.X, 1), 0, 1), math.clamp((pos.Y - p.Y) / math.max(size.Y, 1), 0, 1)
    end
    drag(sv, function(pos) local x, y = frac(sv, pos); s, v = x, 1 - y; refresh(true) end)
    drag(hue, function(pos) local _, y = frac(hue, pos); h = math.min(y, 0.999); refresh(true) end)
    drag(alphaBar, function(pos) local _, y = frac(alphaBar, pos); alpha = y; refresh(true) end)
    refresh(false)

    popup = { blocker, box, dim }
    blocker.Activated:Connect(closePopup)
end

-- elements --------------------------------------------------------------------
local Container = {}
Container.__index = Container

local function container(frame) return setmetatable({ Frame = frame }, Container) end

local function row(parent, height)
    return new("Frame", { Parent = parent, Size = UDim2.new(1, 0, 0, height or 15), BackgroundTransparency = 1 })
end

local function signalled(obj, info)
    obj.Callbacks = {}
    obj.Callback = info.Callback
    function obj:OnChanged(fn)
        table.insert(self.Callbacks, fn)
        Library:Safe(fn, self.Value)
    end
    function obj:Fire(...)
        Library:Safe(self.Callback, self.Value, ...)
        for _, fn in ipairs(self.Callbacks) do Library:Safe(fn, self.Value, ...) end
    end
    return obj
end

-- right-aligned slot that holds color swatches, key pickers and the settings arrow
local function addons(obj, frame, holderParent)
    local slot = new("Frame", { Parent = frame, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 2 })
    local layout = list(slot, 5, true)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.VerticalAlignment = Enum.VerticalAlignment.Center

    function obj:AddColorPicker(idx, info)
        local picker = signalled({ Type = "ColorPicker", Title = info.Title or idx, Value = info.Default or Color3.new(1, 1, 1),
            Transparency = info.Transparency or 0 }, info)
        local swatch = new("TextButton", { Parent = slot, Size = UDim2.fromOffset(17, 9), BackgroundTransparency = 0 })
        stroke(swatch)
        function picker:SetValue(color, transparency)
            self.Value, self.Transparency = color, transparency or self.Transparency
            swatch.BackgroundColor3 = color
            swatch.BackgroundTransparency = self.Transparency * 0.85
            self:Fire(self.Transparency)
        end
        picker.SetValueRGB = picker.SetValue
        swatch.BackgroundColor3 = picker.Value
        swatch.BackgroundTransparency = picker.Transparency * 0.85
        Library:Connect(swatch.Activated, function() openPicker(picker, swatch) end)
        Library.Options[idx] = picker
        return self
    end

    function obj:AddKeyPicker(idx, info)
        local parentToggle = self.Type == "Toggle" and self or nil
        local kp = signalled({ Type = "KeyPicker", Value = info.Default or "None", Mode = info.Mode or "Toggle",
            Text = info.Text or idx, Toggled = false, Sync = info.SyncToggleState, Clicks = {} }, info)
        local button = new("TextButton", { Parent = slot, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 13) })
        local picking = false
        local function paint() button.Text = picking and "[...]" or ("[" .. kp.Value:lower() .. "]") end
        function kp:GetState()
            if self.Mode == "Always" then return true end
            if self.Value == "None" then return false end
            if self.Mode == "Hold" then
                if self.Value == "MB1" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
                if self.Value == "MB2" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
                return UserInputService:IsKeyDown(Enum.KeyCode[self.Value])
            end
            return self.Toggled
        end
        function kp:SetValue(data)
            self.Value, self.Mode = data[1] or self.Value, data[2] or self.Mode
            paint()
        end
        function kp:OnClick(fn) table.insert(self.Clicks, fn) end
        Library:Connect(button.Activated, function() picking = true; paint() end)
        Library:Connect(button.MouseButton2Click, function()
            local modes = { Toggle = "Hold", Hold = "Always", Always = "Toggle" }
            kp.Mode = modes[kp.Mode]
            Library:Notify(kp.Text .. " mode: " .. kp.Mode:lower(), 2)
        end)
        Library:Connect(UserInputService.InputBegan, function(input, processed)
            local name
            if input.UserInputType == Enum.UserInputType.Keyboard then name = input.KeyCode.Name
            elseif input.UserInputType == Enum.UserInputType.MouseButton1 then name = "MB1"
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then name = "MB2" end
            if not name then return end
            if picking then
                if name == "MB1" then return end
                picking = false
                kp.Value = (name == "Escape" or name == "Backspace") and "None" or name
                paint()
                Library:Safe(info.ChangedCallback, kp.Value)
                return
            end
            if processed or name ~= kp.Value or UserInputService:GetFocusedTextBox() then return end
            if kp.Mode == "Toggle" then
                kp.Toggled = not kp.Toggled
                if kp.Sync and parentToggle then parentToggle:SetValue(kp.Toggled) end
            end
            local state = kp:GetState()
            Library:Safe(kp.Callback, state)
            for _, fn in ipairs(kp.Clicks) do Library:Safe(fn, state) end
        end)
        paint()
        Library.Options[idx] = kp
        table.insert(Library.KeyPickers, kp)
        return self
    end

    -- arrow that expands a nested container with the accent guide line
    function obj:AddSettings(open)
        local expanded = open == true
        local wrap = new("Frame", { Parent = holderParent, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true,
            BackgroundTransparency = 1, Visible = expanded })
        local body = new("Frame", { Parent = wrap, Position = UDim2.fromOffset(10, 1), Size = UDim2.new(1, -11, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
        list(body, 4)
        local guide = new("Frame", { Parent = wrap, Position = UDim2.fromOffset(4, 0), Size = UDim2.fromOffset(2, 0),
            BackgroundColor3 = "Accent", BackgroundTransparency = 0.4 })
        local function height() return body.AbsoluteSize.Y + 2 end
        Library:Connect(body:GetPropertyChangedSignal("AbsoluteSize"), function()
            guide.Size = UDim2.fromOffset(2, body.AbsoluteSize.Y)
            -- a dropdown animating inside an open section drives the height directly
            if expanded then Library:Tween(wrap, 0, { Size = UDim2.new(1, 0, 0, height()) }) end
        end)
        local arrow = new("TextButton", { Parent = slot, Size = UDim2.fromOffset(10, 13), Text = "▾", LayoutOrder = 100 })
        arrow.Text = expanded and "▴" or "▾"
        Library:Connect(arrow.Activated, function()
            expanded = not expanded
            arrow.Text = expanded and "▴" or "▾"
            slide(wrap, expanded, height())
        end)
        if expanded then wrap.Size = UDim2.new(1, 0, 0, height()) end
        return container(body)
    end
    return obj
end

function Container:AddToggle(idx, info)
    local toggle = signalled({ Type = "Toggle", Value = info.Default == true, Text = info.Text or idx }, info)
    -- wrapper keeps the settings body directly under its own row
    local wrap = new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 })
    list(wrap, 4)
    local frame = row(wrap)
    local hit = new("TextButton", { Parent = frame, Size = UDim2.fromScale(1, 1) })
    local box = new("Frame", { Parent = frame, Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = "Section" })
    local edge = stroke(box)
    shade(box)
    local mark = new("Frame", { Parent = box, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 0), BackgroundColor3 = "Accent", BackgroundTransparency = 1 })
    shade(mark)
    local label = new("TextLabel", { Parent = frame, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0),
        Text = toggle.Text, TextXAlignment = Enum.TextXAlignment.Left })
    local function paint()
        local on, t = toggle.Value, Library.ToggleTime
        Library:Tween(mark, t, { Size = on and UDim2.fromScale(1, 1) or UDim2.fromOffset(0, 0),
            BackgroundTransparency = on and 0 or 1 })
        edge:SetKey(on and "Accent" or "Edge")
        Library:Fade(label, "TextColor3", on and "Text" or "Dim", t)
        Library:Tween(label, t, { Position = UDim2.fromOffset(on and 18 or 16, 0) }, "shift")
    end
    function toggle:SetValue(value)
        value = not not value
        if value == self.Value then return end
        self.Value = value
        paint()
        self:Fire()
    end
    Library:Connect(hit.Activated, function() toggle:SetValue(not toggle.Value) end)
    paint()
    Library.Toggles[idx] = toggle
    return addons(toggle, frame, wrap)
end

function Container:AddLabel(text)
    local wrap = new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 })
    list(wrap, 4)
    local frame = row(wrap)
    local label = new("TextLabel", { Parent = frame, Size = UDim2.fromScale(1, 1), Text = text,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = "Text" })
    local obj = { Type = "Label", SetText = function(_, t) label.Text = t end }
    return addons(obj, frame, wrap)
end

function Container:AddDivider()
    new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "Border" })
end

function Container:AddButton(info, func)
    if type(info) == "string" then info = { Text = info, Func = func } end
    local holder = row(self.Frame, 20)
    local buttons = {}
    local function add(data)
        local b = textButton(holder, data.Text)
        table.insert(buttons, b)
        for i, other in ipairs(buttons) do
            other.Size = UDim2.new(1 / #buttons, -(4 * (#buttons - 1)) / #buttons, 1, 0)
            other.Position = UDim2.new((i - 1) / #buttons, (i - 1) * 4 / #buttons, 0, 0)
        end
        local armed = 0
        Library:Connect(b.Activated, function()
            if data.DoubleClick and os.clock() - armed > 0.6 then
                armed = os.clock()
                return Library:Notify("click again to confirm", 1)
            end
            Library:Safe(data.Func)
        end)
    end
    add(info)
    local obj = {}
    function obj:AddButton(data, f)
        add(type(data) == "string" and { Text = data, Func = f } or data)
        return self
    end
    return obj
end

function Container:AddInput(idx, info)
    local input = signalled({ Type = "Input", Value = info.Default or "" }, info)
    local box = inputBox(self.Frame, info.Placeholder or info.Text or idx)
    box.Text = input.Value
    function input:SetValue(text)
        self.Value = tostring(text)
        if box.Text ~= self.Value then box.Text = self.Value end
        self:Fire()
    end
    Library:Connect(box:GetPropertyChangedSignal("Text"), function()
        if not info.Finished and box.Text ~= input.Value then input:SetValue(box.Text) end
    end)
    Library:Connect(box.FocusLost, function(enter)
        if info.Finished and enter then input:SetValue(box.Text) end
    end)
    Library.Options[idx] = input
    return input
end

function Container:AddSlider(idx, info)
    local rounding = info.Rounding or 0
    local slider = signalled({ Type = "Slider", Min = info.Min, Max = info.Max, Value = info.Default or info.Min }, info)
    local frame = row(self.Frame, 27)
    new("TextLabel", { Parent = frame, Size = UDim2.new(1, 0, 0, 13), Text = info.Text or idx, TextXAlignment = Enum.TextXAlignment.Left })
    local bar = new("Frame", { Parent = frame, Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = "Section", Active = true })
    stroke(bar)
    local fill = new("Frame", { Parent = bar, BackgroundColor3 = "Accent", Size = UDim2.fromScale(0, 1) })
    new("UIGradient", { Parent = fill, Transparency = NumberSequence.new(0.75, 0) }) -- soft fade toward the handle end
    local read = new("TextLabel", { Parent = bar, Size = UDim2.fromScale(1, 1), TextColor3 = "Text", ZIndex = 2, TextStrokeTransparency = 0 })
    local function paint()
        local span = slider.Max - slider.Min
        Library:Tween(fill, Library.SliderTime, { Size = UDim2.fromScale(span > 0 and (slider.Value - slider.Min) / span or 0, 1) })
        read.Text = string.format("%." .. rounding .. "f", slider.Value) .. (info.Suffix or "")
    end
    function slider:SetValue(value)
        value = tonumber(value)
        if not value then return end
        local mult = 10 ^ rounding
        value = math.clamp(math.floor(value * mult + 0.5) / mult, self.Min, self.Max)
        local changed = value ~= self.Value
        self.Value = value
        paint()
        if changed then self:Fire() end
    end
    drag(bar, function(pos)
        local x = math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        slider:SetValue(slider.Min + (slider.Max - slider.Min) * x)
    end)
    paint()
    Library.Options[idx] = slider
    return slider
end

function Container:AddDropdown(idx, info)
    local multi = info.Multi == true
    local dd = signalled({ Type = "Dropdown", Multi = multi, Values = info.Values or {}, Value = multi and {} or nil }, info)
    local wrap = new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 })
    list(wrap, 4)
    if info.Text then
        new("TextLabel", { Parent = wrap, Size = UDim2.new(1, 0, 0, 13), Text = info.Text, TextColor3 = "Text",
            TextXAlignment = Enum.TextXAlignment.Left })
    end
    local head = textButton(wrap, "")
    local shown = new("TextLabel", { Parent = head, Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -22, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = "Accent", TextTruncate = Enum.TextTruncate.AtEnd })
    new("TextLabel", { Parent = head, Name = "Arrow", Position = UDim2.new(1, -16, 0, 0), Size = UDim2.new(0, 12, 1, 0), Text = "▾" })
    local clip = new("Frame", { Parent = wrap, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true,
        BackgroundTransparency = 1, Visible = false })
    local dropHolder = new("Frame", { Parent = clip, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = "Section" })
    stroke(dropHolder)
    local drop = new("Frame", { Parent = dropHolder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 })
    list(drop, 0)

    local rows, open = {}, false
    local arrow = head:FindFirstChild("Arrow")
    local function setOpen(state)
        open = state
        arrow.Text = open and "▴" or "▾"
        slide(clip, open, #dd.Values * 15 + 2)
    end
    local function selected(v) if multi then return dd.Value[v] == true end return dd.Value == v end
    local function paint()
        local names = {}
        for _, v in ipairs(dd.Values) do
            if selected(v) then table.insert(names, tostring(v)) end
            if rows[v] then
                -- chosen rows only light up, the text never moves
                local on = selected(v)
                Library:Fade(rows[v], "TextColor3", on and "Text" or "Dim", Library.ToggleTime)
                Library:Tween(rows[v], Library.ToggleTime, { BackgroundTransparency = on and 0.8 or 1 }, "glow")
            end
        end
        shown.Text = #names > 0 and table.concat(names, ", ") or "none"
    end
    function dd:SetValue(value)
        if multi then
            local map = {}
            for k, v in pairs(value or {}) do
                if type(k) == "number" then map[v] = true elseif v then map[k] = true end
            end
            self.Value = map
        else
            self.Value = table.find(self.Values, value) and value or nil
        end
        paint()
        self:Fire()
    end
    function dd:SetValues(values)
        self.Values = values
        for _, r in pairs(rows) do r:Destroy() end
        table.clear(rows)
        for i, v in ipairs(values) do
            local r = new("TextButton", { Parent = drop, Size = UDim2.new(1, 0, 0, 15), LayoutOrder = i,
                Text = " " .. tostring(v), BackgroundColor3 = "Accent", TextXAlignment = Enum.TextXAlignment.Left })
            rows[v] = r
            r.Activated:Connect(function()
                if multi then
                    local map = table.clone(self.Value)
                    map[v] = not map[v] or nil
                    self:SetValue(map)
                else
                    self:SetValue(v) -- stays open; the header closes it
                end
            end)
        end
        paint()
        if open then slide(clip, true, #values * 15 + 2) end
    end
    Library:Connect(head.Activated, function() setOpen(not open) end)
    dd:SetValues(dd.Values)
    if info.Default ~= nil then
        local def = info.Default
        if type(def) == "number" then def = dd.Values[def] end
        if multi and type(def) ~= "table" then def = { def } end
        dd:SetValue(def)
    end
    Library.Options[idx] = dd
    return dd
end

-- always-open list box (config and theme lists)
function Container:AddList(idx, info)
    local lb = signalled({ Type = "List", Values = info.Values or {}, Value = info.Default }, info)
    local listHolder = new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, info.Height or 110),
        BackgroundColor3 = "Section" })
    stroke(listHolder)
    local frame = new("ScrollingFrame", { Parent = listHolder, Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2 })
    list(frame, 0)
    local function paint()
        for _, child in ipairs(frame:GetChildren()) do
            if child:IsA("TextButton") then
                local on = child.Name == tostring(lb.Value)
                Library:Set(child, "TextColor3", on and "Accent" or "Dim")
                child.Text = (on and "  " or " ") .. child.Name
            end
        end
    end
    function lb:SetValue(v) self.Value = v; paint(); self:Fire() end
    function lb:SetValues(values)
        self.Values = values
        for _, child in ipairs(frame:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
        if self.Value and not table.find(values, self.Value) then self.Value = nil end
        for i, v in ipairs(values) do
            local r = new("TextButton", { Parent = frame, Name = tostring(v), LayoutOrder = i, Size = UDim2.new(1, 0, 0, 16),
                TextXAlignment = Enum.TextXAlignment.Left })
            r.Activated:Connect(function() self:SetValue(v) end)
        end
        paint()
    end
    lb:SetValues(lb.Values)
    Library.Options[idx] = lb
    return lb
end

function Container:AddDependencyBox()
    local body = new("Frame", { Parent = self.Frame, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 })
    list(body, 4)
    local box = container(body)
    function box:SetupDependencies(deps)
        local function update()
            local visible = true
            for _, dep in ipairs(deps) do
                if dep[1].Value ~= dep[2] then visible = false end
            end
            body.Visible = visible
        end
        for _, dep in ipairs(deps) do dep[1]:OnChanged(update) end
        update()
    end
    return box
end

-- priority / player list -------------------------------------------------------
local ORDER = { Neutral = "Enemy", Enemy = "Friend", Friend = "Neutral" }
function Library:GetPriority(player) return self.Priorities[player.UserId] or "Neutral" end

local function priorityColor(p)
    if p == "Enemy" then return rgb(230, 70, 70) elseif p == "Friend" then return rgb(110, 220, 120) end
    return Library.Theme.Dim
end

local function playerList(parent)
    local holder = new("Frame", { Parent = parent, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
    local function columns(frame, texts)
        local out = {}
        for i, t in ipairs(texts) do
            out[i] = new("TextLabel", { Parent = frame, Position = UDim2.fromScale((i - 1) / 3, 0), Size = UDim2.fromScale(1 / 3, 1), Text = t })
        end
        return out
    end
    local head = new("Frame", { Parent = holder, Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = "Section" })
    stroke(head)
    for _, l in ipairs(columns(head, { "Name", "Team", "Priority" })) do
        l.FontFace = HeadingFont
        Library:Set(l, "TextColor3", "Text")
    end
    local scroll = new("ScrollingFrame", { Parent = holder, Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 1, -93),
        BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2 })
    list(scroll, 0)
    local card = new("Frame", { Parent = holder, Position = UDim2.new(0, 0, 1, -60), Size = UDim2.new(1, 0, 0, 60), BackgroundColor3 = "Section" })
    stroke(card)
    local avatar = new("ImageLabel", { Parent = card, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(48, 48), BackgroundTransparency = 1 })
    local info = new("TextLabel", { Parent = card, Position = UDim2.fromOffset(62, 6), Size = UDim2.new(1, -68, 0, 48), TextColor3 = "Text",
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "select a player" })

    local rows, selected = {}, nil
    local function describe()
        if not selected then return end
        info.Text = string.format("Name: %s (%s)\nTeam: %s\nPriority: %s", selected.Name, selected.DisplayName,
            selected.Team and selected.Team.Name or "None", Library:GetPriority(selected))
    end
    local function add(player)
        if player == LocalPlayer or rows[player] then return end
        local r = new("TextButton", { Parent = scroll, Size = UDim2.new(1, 0, 0, 18) })
        rows[player] = r
        local cells = columns(r, { player.Name, player.Team and player.Team.Name or "None", Library:GetPriority(player) })
        cells[3].TextColor3 = priorityColor(Library:GetPriority(player))
        local prio = new("TextButton", { Parent = r, Position = UDim2.fromScale(2 / 3, 0), Size = UDim2.fromScale(1 / 3, 1), ZIndex = 2 })
        local function select()
            selected = player
            describe()
            task.spawn(function()
                local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                if ok and selected == player then avatar.Image = img end
            end)
        end
        r.Activated:Connect(select)
        prio.Activated:Connect(function()
            Library.Priorities[player.UserId] = ORDER[Library:GetPriority(player)]
            cells[3].Text = Library:GetPriority(player)
            cells[3].TextColor3 = priorityColor(cells[3].Text)
            select()
        end)
        Library:Connect(player:GetPropertyChangedSignal("Team"), function()
            cells[2].Text = player.Team and player.Team.Name or "None"
            describe()
        end)
    end
    for _, p in ipairs(Players:GetPlayers()) do add(p) end
    Library:Connect(Players.PlayerAdded, add)
    Library:Connect(Players.PlayerRemoving, function(p)
        if rows[p] then rows[p]:Destroy(); rows[p] = nil end
        if selected == p then selected, avatar.Image, info.Text = nil, "", "select a player" end
    end)
end

-- window / tabs ---------------------------------------------------------------
local function groupbox(column, name)
    local box = new("Frame", { Parent = column, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = "Section" })
    stroke(box)
    strip(box, "Accent", false, 2, UDim2.fromOffset(0, 5), UDim2.new(1, 0, 0, 2))
    local title = new("TextLabel", { Parent = box, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
        Size = UDim2.fromOffset(textWidth(name) + 12, 13), Text = name, FontFace = HeadingFont, TextColor3 = "Text",
        BackgroundColor3 = "Section", ZIndex = 11 })
    title.BackgroundTransparency = 0
    local body = new("Frame", { Parent = box, Position = UDim2.fromOffset(6, 17), Size = UDim2.new(1, -12, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
    list(body, 4)
    new("UIPadding", { Parent = body, PaddingBottom = UDim.new(0, 6) })
    return container(body)
end

function Library:CreateWindow(info)
    info = info or {}
    self.Title, self.Suffix = info.Title or self.Title, info.Suffix or self.Suffix
    self.UID = info.UID or self.UID
    local width, height = 540, 600
    local main, inner = shell(width, height)
    self.Main = main

    local bar = new("Frame", { Parent = inner, Position = UDim2.fromOffset(12, 11), Size = UDim2.new(1, -24, 0, 25), BackgroundTransparency = 1 })
    local pages = new("Frame", { Parent = inner, Position = UDim2.fromOffset(12, 43), Size = UDim2.new(1, -24, 1, -66), BackgroundColor3 = "Inner" })
    stroke(pages)
    local subBar = new("Frame", { Parent = inner, Position = UDim2.new(0, 6, 1, -19), Size = UDim2.new(0.5, 0, 0, 16), BackgroundTransparency = 1 })
    local crumb = new("TextLabel", { Parent = inner, Position = UDim2.new(0.5, 0, 1, -19), Size = UDim2.new(0.5, -6, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Right })

    local window = { Tabs = {} }
    local built = false
    task.defer(function() -- after the caller has filled it with tabs
        built = true
        reveal(main)
    end)
    local active
    local shownSub, fadeToken = nil, 0

    local function restore(sub) -- hand a page back with its built look, so changes made while hidden stay correct
        if sub.FadeList then applyAlpha(sub.FadeList, 1); sub.FadeList, sub.Alpha = nil, nil end
    end
    local function fadeTo(sub, from, to, duration, token) -- false when a newer click took over
        sub.FadeList = sub.FadeList or snapshot(sub.Page)
        local start = os.clock()
        local k
        repeat
            if token ~= fadeToken or Library.Unloaded then return false end
            k = math.clamp((os.clock() - start) / duration, 0, 1)
            sub.Alpha = from + (to - from) * (1 - (1 - k) ^ 2)
            applyAlpha(sub.FadeList, sub.Alpha)
            task.wait()
        until k >= 1
        return true
    end

    -- outgoing page fades out, then the incoming one fades in; a newer click cancels the older fade
    local function swapPage(nextSub)
        if nextSub == shownSub then return end
        local previous = shownSub
        shownSub = nextSub
        fadeToken = fadeToken + 1
        local token = fadeToken
        for _, t in ipairs(window.Tabs) do
            for _, s in ipairs(t.Subs) do
                if s ~= previous and s ~= nextSub then restore(s); s.Page.Visible = false end
            end
        end
        if not built then -- window is still being assembled and is not on screen yet
            if previous then restore(previous); previous.Page.Visible = false end
            if nextSub then restore(nextSub); nextSub.Page.Visible = true end
            return
        end
        task.spawn(function()
            if previous and previous.Page.Visible then
                if not fadeTo(previous, previous.Alpha or 1, 0, Library.PageOutTime, token) then return end
            end
            if previous then restore(previous); previous.Page.Visible = false end
            if nextSub then
                if not nextSub.Page.Visible then
                    nextSub.FadeList = snapshot(nextSub.Page)
                    nextSub.Alpha = 0
                    applyAlpha(nextSub.FadeList, 0)
                    nextSub.Page.Visible = true
                end
                if fadeTo(nextSub, nextSub.Alpha or 0, 1, Library.PageInTime, token) then restore(nextSub) end
            end
        end)
    end

    local function show(tab, sub)
        closePopup()
        active = tab
        tab.Current = sub or tab.Current
        for _, t in ipairs(window.Tabs) do
            local on = t == tab
            t.Line.Visible = on
            Library:Set(t.Button, "TextColor3", on and "Accent" or "Dim")
            t.SubHolder.Visible = on
            for _, s in ipairs(t.Subs) do
                Library:Set(s.Button, "TextColor3", s == t.Current and "Accent" or "Dim")
            end
        end
        crumb.Text = tab.Current and (tab.Name .. " > " .. tab.Current.Name) or tab.Name
        swapPage(tab.Current)
    end

    function window:AddTab(name)
        local tab = { Name = name, Subs = {} }
        tab.Button = new("TextButton", { Parent = bar, BackgroundTransparency = 0, BackgroundColor3 = "Section", Text = name, FontFace = HeadingFont })
        stroke(tab.Button)
        shade(tab.Button)
        tab.Line = new("Frame", { Parent = tab.Button, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = "Accent", Visible = false })
        tab.SubHolder = new("Frame", { Parent = subBar, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
        list(tab.SubHolder, 10, true)
        table.insert(self.Tabs, tab)
        for i, t in ipairs(self.Tabs) do
            local n = #self.Tabs
            t.Button.Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0)
            t.Button.Position = UDim2.new((i - 1) / n, (i - 1) * 6 / n, 0, 0)
        end
        Library:Connect(tab.Button.Activated, function() show(tab) end)

        function tab:AddSubTab(subName)
            local sub = { Name = subName }
            sub.Page = new("Frame", { Parent = pages, Position = UDim2.fromOffset(7, 7), Size = UDim2.new(1, -14, 1, -14),
                BackgroundTransparency = 1, Visible = false })
            sub.Button = new("TextButton", { Parent = self.SubHolder, AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.new(0, 0, 1, 0), Text = subName })
            table.insert(self.Subs, sub)
            Library:Connect(sub.Button.Activated, function() show(tab, sub) end)

            local columns = {}
            local function column(side)
                if not columns[side] then
                    local c = new("ScrollingFrame", { Parent = sub.Page, BackgroundTransparency = 1, CanvasSize = UDim2.new(),
                        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0,
                        Position = side == 1 and UDim2.new() or UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0) })
                    list(c, 7)
                    new("UIPadding", { Parent = c, PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1), PaddingBottom = UDim.new(0, 2), PaddingTop = UDim.new(0, 1) })
                    columns[side] = c
                end
                return columns[side]
            end
            function sub:AddLeftGroupbox(n) return groupbox(column(1), n) end
            function sub:AddRightGroupbox(n) return groupbox(column(2), n) end
            function sub:AddPlayerList()
                local box = new("Frame", { Parent = self.Page, Size = UDim2.fromScale(1, 1), BackgroundColor3 = "Section" })
                stroke(box)
                strip(box, "Accent", false, 2, UDim2.fromOffset(0, 5), UDim2.new(1, 0, 0, 2))
                local title = new("TextLabel", { Parent = box, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
                    Size = UDim2.fromOffset(textWidth("players") + 12, 13), Text = "players", FontFace = HeadingFont,
                    TextColor3 = "Text", BackgroundColor3 = "Section", ZIndex = 11 })
                title.BackgroundTransparency = 0
                playerList(new("Frame", { Parent = box, Position = UDim2.fromOffset(7, 19), Size = UDim2.new(1, -14, 1, -26),
                    BackgroundTransparency = 1 }))
            end

            if not self.Current then self.Current = sub end
            if active == self then show(self) end
            return sub
        end

        -- groupboxes added straight to a tab go into its "general" sub tab
        local general
        local function default()
            general = general or tab:AddSubTab("general")
            return general
        end
        function tab:AddLeftGroupbox(n) return default():AddLeftGroupbox(n) end
        function tab:AddRightGroupbox(n) return default():AddRightGroupbox(n) end

        if not active then show(tab) end
        return tab
    end

    Library:Connect(UserInputService.InputBegan, function(input)
        if input.KeyCode == Library.ToggleKey and not UserInputService:GetFocusedTextBox() then
            closePopup()
            main.Visible = not main.Visible
        end
    end)
    return window
end

-- watermark + keybind list ----------------------------------------------------
local function hud(position)
    local f = new("Frame", { Parent = Gui, Position = position, Size = UDim2.fromOffset(160, 24),
        BackgroundColor3 = "Background", Visible = false, Active = true })
    stroke(f)
    stroke(f, "Accent")
    makeDraggable(f, f)
    return f
end

local Watermark = hud(UDim2.fromOffset(12, 70))
local WatermarkText = new("TextLabel", { Parent = Watermark, Size = UDim2.fromScale(1, 1), TextColor3 = "Text" })
local Keys = hud(UDim2.fromOffset(12, 300))
local KeysText = new("TextLabel", { Parent = Keys, Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 1, -6),
    TextColor3 = "Text", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })

Library.WatermarkElements = { ["cheat name"] = true, uid = true, ping = true, fps = true }
function Library:SetWatermarkVisibility(v) Watermark.Visible = v end
function Library:SetKeybindVisibility(v) Keys.Visible = v end

local gameName = "unknown"
task.spawn(function()
    local ok, data = pcall(Marketplace.GetProductInfo, Marketplace, game.PlaceId)
    if ok and data then gameName = data.Name end
end)

local frames, elapsed = 0, 0
Library:Connect(RunService.RenderStepped, function(dt)
    frames, elapsed = frames + 1, elapsed + dt
    if elapsed < 0.25 then return end
    local fps = math.floor(frames / elapsed + 0.5)
    frames, elapsed = 0, 0
    if Watermark.Visible then
        local e, parts = Library.WatermarkElements, {}
        if e["cheat name"] then table.insert(parts, Library.Title .. Library.Suffix) end
        if e.uid then table.insert(parts, "uid " .. Library.UID) end
        if e["game name"] then table.insert(parts, gameName) end
        if e.ping then
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            table.insert(parts, ok and (math.floor(ping) .. "ms") or "? ms")
        end
        if e.fps then table.insert(parts, fps .. "fps") end
        local text = table.concat(parts, " | ")
        WatermarkText.Text = text
        Watermark.Size = UDim2.fromOffset(textWidth(text) + 16, 24)
    end
    if Keys.Visible then
        local lines = { "keybinds" }
        for _, kp in ipairs(Library.KeyPickers) do
            if kp.Value ~= "None" and kp:GetState() then
                table.insert(lines, string.format("[%s] %s (%s)", kp.Value:lower(), kp.Text, kp.Mode:lower()))
            end
        end
        local widest = 20
        for _, l in ipairs(lines) do widest = math.max(widest, #l) end
        KeysText.Text = table.concat(lines, "\n")
        Keys.Size = UDim2.fromOffset(widest * Library.TextSize * 0.6 + 16, #lines * (Library.TextSize + 1) + 10)
    end
end)

-- themes + configs ------------------------------------------------------------
function Library:SetTheme(name)
    local t = self.Themes[name]
    if not t then return false end
    self.ThemeName, self.Theme = name, table.clone(t)
    for inst, props in pairs(self.Registry) do
        if inst.Parent then
            for prop, key in pairs(props) do inst[prop] = self.Theme[key] end
        end
    end
    return true
end

local function configPath(name)
    name = tostring(name or ""):gsub("[^%w%-_ ]", "")
    if name == "" then return nil end
    return Library.Folder .. "/configs/" .. name .. ".json", name
end

function Library:ListConfigs()
    local out = {}
    pcall(function()
        for _, path in ipairs(listfiles(self.Folder .. "/configs")) do
            local name = path:match("([^/\\]+)%.json$")
            if name then table.insert(out, name) end
        end
    end)
    table.sort(out)
    return out
end

function Library:SaveConfig(name)
    local path = configPath(name)
    if not path then return false, "invalid name" end
    local data = { Theme = self.ThemeName, Toggles = {}, Options = {} }
    for idx, t in pairs(self.Toggles) do
        if not self.Ignore[idx] then data.Toggles[idx] = t.Value end
    end
    for idx, o in pairs(self.Options) do
        if self.Ignore[idx] then continue end
        if o.Type == "ColorPicker" then data.Options[idx] = { o.Value:ToHex(), o.Transparency }
        elseif o.Type == "KeyPicker" then data.Options[idx] = { o.Value, o.Mode }
        else data.Options[idx] = o.Value end
    end
    return pcall(function()
        if not isfolder(self.Folder) then makefolder(self.Folder) end
        if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
        writefile(path, HttpService:JSONEncode(data))
    end)
end

function Library:LoadConfig(name)
    local path = configPath(name)
    if not path then return false, "invalid name" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return false, "could not read config" end
    self:SetTheme(data.Theme)
    for idx, value in pairs(data.Toggles or {}) do
        if self.Toggles[idx] then self.Toggles[idx]:SetValue(value) end
    end
    for idx, value in pairs(data.Options or {}) do
        local o = self.Options[idx]
        if not o then continue end
        local applied, err = pcall(function()
            if o.Type == "ColorPicker" then o:SetValue(Color3.fromHex(value[1]), value[2]) else o:SetValue(value) end
        end)
        if not applied then warn("[ui] config field " .. idx .. ": " .. tostring(err)) end
    end
    return true
end

function Library:DeleteConfig(name)
    local path = configPath(name)
    if not path then return false end
    return pcall(delfile, path)
end

function Library:BuildSettings(tab)
    local cfg = tab:AddLeftGroupbox("config")
    local names = cfg:AddList("_ConfigList", { Values = self:ListConfigs() })
    local nameBox = cfg:AddInput("_ConfigName", { Placeholder = "name" })
    self.Ignore._ConfigList, self.Ignore._ConfigName, self.Ignore._ThemeList = true, true, true

    local function run(verb, method, name)
        if not name or name == "" then return self:Notify("no config selected", 2) end
        local ok = self[method](self, name)
        self:Notify(ok and (verb .. " config " .. name) or ("failed: " .. method .. " " .. name), 3)
        names:SetValues(self:ListConfigs())
    end
    cfg:AddButton("create", function() run("created", "SaveConfig", nameBox.Value) end)
        :AddButton("delete", function() run("deleted", "DeleteConfig", names.Value) end)
    cfg:AddButton("load", function() run("loaded", "LoadConfig", names.Value) end)
        :AddButton("save", function() run("saved", "SaveConfig", names.Value) end)

    local themes = tab:AddRightGroupbox("theme")
    local themeList = themes:AddList("_ThemeList", { Values = self.ThemeOrder, Default = self.ThemeName, Height = 100 })
    themes:AddButton("load", function()
        if self:SetTheme(themeList.Value) then self:Notify("loaded theme " .. themeList.Value) end
    end)

    local personal = tab:AddLeftGroupbox("personalization")
    local wm = personal:AddToggle("_Watermark", { Text = "watermark", Callback = function(v) self:SetWatermarkVisibility(v) end })
    wm:AddSettings():AddDropdown("_WatermarkElements", { Text = "elements", Multi = true,
        Values = { "cheat name", "uid", "game name", "ping", "fps" }, Default = { "cheat name", "uid", "ping", "fps" },
        Callback = function(v) self.WatermarkElements = v end })
    personal:AddToggle("_Keybinds", { Text = "keybinds", Callback = function(v) self:SetKeybindVisibility(v) end })
    personal:AddLabel("menu key"):AddKeyPicker("_MenuKey", { Default = self.ToggleKey.Name, Mode = "Toggle", Text = "menu",
        ChangedCallback = function(key)
            local ok, code = pcall(function() return Enum.KeyCode[key] end)
            if ok then task.defer(function() self.ToggleKey = code end) end -- same press must not hide the menu
        end })
    table.remove(self.KeyPickers) -- the menu key stays out of the keybind list
    self.Options._MenuKey:OnChanged(function() end)
    local setKey = self.Options._MenuKey.SetValue
    self.Options._MenuKey.SetValue = function(picker, data)
        setKey(picker, data)
        local ok, code = pcall(function() return Enum.KeyCode[picker.Value] end)
        if ok then self.ToggleKey = code end
    end
    personal:AddButton({ Text = "unload", DoubleClick = true, Func = function() self:Unload() end })
end

-- login + loader --------------------------------------------------------------
local function withBlur()
    local blur = new("BlurEffect", { Size = 18, Parent = Lighting })
    Library.Blur = blur
    return blur
end

-- Validate(username, password) -> boolean. Yields until it returns true.
function Library:Login(info)
    local blur = withBlur()
    local outer, inner = shell(214, 138)
    local body = new("Frame", { Parent = inner, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1 })
    list(body, 7)
    local _, user = inputBox(body, "username")
    local _, pass = inputBox(body, "password", true)
    local button = textButton(body, "login")
    reveal(outer)
    local done, busy = false, false
    Library:Connect(button.Activated, function()
        if busy then return end
        busy = true
        local ok, result = pcall(info.Validate, user(), pass())
        busy = false
        if ok and result == true then done = true
        else
            if not ok then warn("[ui] login validator: " .. tostring(result)) end
            self:Notify("login failed", 3)
        end
    end)
    repeat task.wait() until done or self.Unloaded
    if done then conceal(outer) end
    outer:Destroy()
    blur:Destroy()
    return done
end

-- returns true on Execute, false on Exit (which also unloads)
function Library:Loader(info)
    local blur = withBlur()
    local outer, inner = shell(360, 130)
    local icon = new("ImageLabel", { Parent = inner, Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = "Section", Image = info.Icon or "" })
    stroke(icon)
    new("TextLabel", { Parent = inner, Position = UDim2.fromOffset(64, 14), Size = UDim2.fromOffset(170, 44), TextColor3 = "Text",
        TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
        Text = string.format('Game: %s\nLast Updated: %s\nStatus: <font color="#%s">%s</font>', info.Game or "unknown",
            info.Updated or "N/A", (info.StatusColor or rgb(110, 220, 120)):ToHex(), info.Status or "N/A") })
    local run = textButton(inner, "Execute", { Position = UDim2.new(1, -112, 0, 14), Size = UDim2.fromOffset(102, 18) })
    local exit = textButton(inner, "Exit", { Position = UDim2.new(1, -112, 0, 38), Size = UDim2.fromOffset(102, 18) })
    local bar = new("Frame", { Parent = inner, Position = UDim2.new(0, 12, 1, -9), Size = UDim2.new(1, -24, 0, 3),
        BackgroundColor3 = "Section" })
    local fill = new("Frame", { Parent = bar, Size = UDim2.fromScale(0, 1), BackgroundColor3 = "Accent" })
    new("UIGradient", { Parent = fill, Transparency = NumberSequence.new(0.6, 0) })
    local status = new("TextLabel", { Parent = inner, Position = UDim2.new(0, 12, 1, -24), Size = UDim2.new(1, -24, 0, 13),
        TextXAlignment = Enum.TextXAlignment.Left })
    reveal(outer)
    local choice
    Library:Connect(run.Activated, function() choice = true end)
    Library:Connect(exit.Activated, function() choice = false end)
    repeat task.wait() until choice ~= nil or self.Unloaded

    local failed = false
    if choice then
        run.Visible, exit.Visible = false, false
        -- info.Steps = { { "label", function() end }, ... }
        local steps = info.Steps or { { "loading" } }
        for i, step in ipairs(steps) do
            status.Text = step[1] .. "..."
            self:Tween(fill, self.StepTime, { Size = UDim2.fromScale(i / #steps, 1) })
            task.wait(self.StepTime)
            if step[2] then
                local ok, err = pcall(step[2])
                if not ok then
                    failed = true
                    warn("[ui] load step '" .. step[1] .. "': " .. tostring(err))
                    self:Notify("failed: " .. step[1], 4)
                    break
                end
            end
        end
    end
    if choice and not failed then conceal(outer) end
    outer:Destroy()
    blur:Destroy()
    if choice == false or failed then self:Unload() end
    return choice == true and not failed
end

function Library:OnUnload(fn) self.UnloadCallback = fn end

function Library:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    for _, t in pairs(self.Toggles) do t:SetValue(false) end -- lets features switch themselves off
    self:Safe(self.UnloadCallback)
    for _, c in ipairs(self.Connections) do c:Disconnect() end
    closePopup()
    if self.Blur then self.Blur:Destroy() end
    Gui:Destroy()
    table.clear(self.Registry)
end

return Library
 