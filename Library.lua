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
    BoldFont = true, -- true: ProggyClean with the title's double strike baked in (one font for the whole ui)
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
    -- UIStroke keeps the outline visible even if the executor cannot load the pixel PNG assets.
    local innerEdge = new("UIStroke", { Parent = parent, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    Library:Set(innerEdge, "Color", key)
    return { SetKey = function(_, newKey)
        for _, img in ipairs(sides) do
            Library:Set(img, img.Image ~= "" and "ImageColor3" or "BackgroundColor3", newKey)
        end
        Library:Set(innerEdge, "Color", newKey)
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

-- vertical gradient from `top` to `bottom` brightness (1 = unchanged, lower = darker)
local function gradient(parent, top, bottom)
    new("UIGradient", { Parent = parent, Rotation = 90,
        Color = ColorSequence.new(Color3.new(top, top, top), Color3.new(bottom, bottom, bottom)) })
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

-- title: ProggyClean struck twice (1px apart) for bold (once when the bold font is active), sliced into cells so the wave stays blocky
local function waveTitle(outer, caption)
    local CELL_W, CELL_H, ROWS, TOP = 3, 4, 7, 1 -- rows span the whole title bar so no glyph gets clipped
    local text = caption or (Library.Title .. Library.Suffix)
    local size = Library.TextSize + 1
    local span = textWidth(text) + 16
    local boxWidth = outer.Size.X.Offset
    local holder = new("Frame", { Parent = outer, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Active = true })
    local cells = {}
    local first = math.floor((boxWidth - span) / 2)
    for col = 0, math.ceil(span / CELL_W) - 1 do
        for r = 0, ROWS - 1 do
            local x, y = first + col * CELL_W, TOP + r * CELL_H
            local clip = new("Frame", { Parent = holder, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(CELL_W, CELL_H),
                BackgroundTransparency = 1, ClipsDescendants = true })
            local labels = {}
            for strike = 0, BoldActive and 0 or 1 do
                labels[#labels + 1] = new("TextLabel", { Parent = clip, Position = UDim2.fromOffset(strike - x, -y),
                    Size = UDim2.fromOffset(boxWidth, 28), Text = text, TextSize = size, TextStrokeTransparency = 1 })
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
        if not outer.Visible then return end
        local step = math.floor(os.clock() * 14)
        if step ~= last then last = step; paint(step) end
    end)
    return holder
end

-- window shell shared by main, login and loader
local function shell(width, height, caption)
    local outer = new("Frame", { Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height), BackgroundColor3 = "Background", Active = true })
    stroke(outer, "Accent")
    local title = waveTitle(outer, caption)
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
    local box = new("Frame", { Parent = frame, Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = "Border" })
    local edge = stroke(box)
    gradient(box, 1, 0.55) -- lighter top, darker bottom
    local mark = new("Frame", { Parent = box, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 0), BackgroundColor3 = "Accent", BackgroundTransparency = 1 })
    gradient(mark, 1, 0.6)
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
        self:PlayLoadSound()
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
            self.Hidden = not self.Hidden
            self:RefreshWindows()
        end
    end)
    self.Windows = { menu = { Frame = main, Open = true } }
    if info.Taskbar ~= false then self:CreateTaskbar(info.Icon) end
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

-- load sound ------------------------------------------------------------------
local LOAD_SOUND_B64 = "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"
Library.LoadSoundVolume = 0.6

function Library:PlayLoadSound()
    if self.SoundPlayed then return end
    self.SoundPlayed = true
    task.spawn(function()
        local ok, err = pcall(function()
            if not isfolder(self.Folder) then makefolder(self.Folder) end
            local path = self.Folder .. "/load_v1.mp3"
            if not isfile(path) then writefile(path, b64decode(LOAD_SOUND_B64)) end
            if self.Unloaded then return end
            local sound = Instance.new("Sound")
            sound.SoundId = getcustomasset(path)
            sound.Volume = self.LoadSoundVolume
            sound.Parent = Gui
            sound.Ended:Connect(function() sound:Destroy() end)
            sound:Play()
        end)
        if not ok then warn("[ui] load sound unavailable: " .. tostring(err)) end
    end)
end

-- taskbar + tool windows ------------------------------------------------------
Library.Weapons, Library.WeaponOrder = {}, {}

function Library:RefreshWindows()
    for id, entry in pairs(self.Windows or {}) do
        local visible = not self.Hidden and entry.Open
        entry.Frame.Visible = visible
        if entry.Line then entry.Line.Visible = entry.Open end
        if visible and entry.OnShow and not entry.Shown then self:Safe(entry.OnShow) end
        entry.Shown = visible
    end
    if self.Taskbar then self.Taskbar.Visible = not self.Hidden end
end

-- 7x7 pixel bitmaps, so the icons follow the theme and need no assets
local ICONS = {
    menu = { "1111111", "1000001", "1111111", "1010001", "1010001", "1000001", "1111111" },
    esp = { "1100011", "1000001", "0011100", "0011100", "0001000", "1011101", "1100011" },
    console = { "0000000", "1000000", "0100000", "0010000", "0100000", "1001111", "0000000" },
    skins = { "0000000", "1111111", "1111110", "0110100", "1100000", "1100000", "0000000" },
}
local function pixelIcon(parent, rows, position)
    local holder = new("Frame", { Parent = parent, Position = position, Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1 })
    for y, line in ipairs(rows) do
        for x = 1, #line do
            if line:sub(x, x) == "1" then
                new("Frame", { Parent = holder, Position = UDim2.fromOffset((x - 1) * 2, (y - 1) * 2),
                    Size = UDim2.fromOffset(2, 2), BackgroundColor3 = "Accent" })
            end
        end
    end
end

local function panel(parent, position, size)
    local f = new("Frame", { Parent = parent, Position = position, Size = size, BackgroundColor3 = "Section" })
    stroke(f)
    return f
end

local function scroller(parent, position, size)
    local f = new("ScrollingFrame", { Parent = parent, Position = position, Size = size, BackgroundTransparency = 1,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2 })
    list(f, 2)
    return f
end

-- copy of a character or tool, scripts removed, wrapped in a Model
local function copyForPreview(source)
    if not source then return nil end
    local was = source.Archivable
    source.Archivable = true
    local clone = source:Clone()
    source.Archivable = was
    if not clone then return nil end
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("LuaSourceContainer") then d:Destroy() end
    end
    if clone:IsA("Model") then return clone end
    local model = Instance.new("Model")
    for _, child in ipairs(clone:GetChildren()) do child.Parent = model end
    clone:Destroy()
    return model
end

local function viewport(parent)
    local view = new("ViewportFrame", { Parent = parent, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Ambient = rgb(200, 200, 200), LightColor = rgb(255, 255, 255) })
    local camera = new("Camera", { Parent = view, FieldOfView = 30 })
    view.CurrentCamera = camera
    return view, camera
end

local function buildEspPreview(self, inner)
    local stage = panel(inner, UDim2.fromOffset(8, 8), UDim2.new(1, -16, 1, -16))
    local view, camera = viewport(stage)
    local box = new("Frame", { Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, ZIndex = 2 })
    local edge = new("UIStroke", { Parent = box, Thickness = 1 })
    local name = new("TextLabel", { Parent = box, Position = UDim2.new(0.5, -90, 0, -16), Size = UDim2.fromOffset(180, 13),
        Text = LocalPlayer.DisplayName, TextColor3 = "Text" })
    local distance = new("TextLabel", { Parent = box, Position = UDim2.new(0.5, -90, 1, 3), Size = UDim2.fromOffset(180, 13),
        Text = "42 studs (sample)", TextColor3 = "Text" })
    local healthBack = new("Frame", { Parent = box, Position = UDim2.fromOffset(-7, 0), Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0) })
    local health = new("Frame", { Parent = healthBack, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 0.75), BackgroundColor3 = Color3.new(1, 1, 1) })
    local ratio, model, avatar, fetching = 0.5, nil, nil, false
    local world = new("WorldModel", { Parent = view }) -- solves the Motor6D joints of a model that is not in workspace
    local function present(nextModel)
        if not nextModel then return end
        if model then model:Destroy() end
        model = nextModel
        local root = model:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored = true end
        model.Parent = world
        local cf, size = model:GetBoundingBox()
        local forward = root and root.CFrame.LookVector or cf.LookVector
        local dist = size.Y / 2 / (0.7 * math.tan(math.rad(15))) + size.Z / 2
        camera.CFrame = CFrame.lookAt(cf.Position + forward * dist, cf.Position)
        ratio = size.X / math.max(size.Y, 0.1)
    end
    -- account avatar first choice; the in-game character is shown while it loads or if the call is refused
    local function rebuild()
        if avatar then present(avatar:Clone()) return end
        present(copyForPreview(LocalPlayer.Character))
        if fetching then return end
        fetching = true
        task.spawn(function()
            local ok, result = pcall(Players.CreateHumanoidModelFromUserId, Players, LocalPlayer.UserId)
            fetching = false
            if not ok then warn("[ui] account avatar unavailable, showing character: " .. tostring(result)) return end
            if self.Unloaded then result:Destroy() return end
            for _, d in ipairs(result:GetDescendants()) do
                if d:IsA("LuaSourceContainer") then d:Destroy() end
            end
            avatar = result
            present(avatar:Clone())
        end)
    end
    local function value(id, fallback)
        local o = self.Options[id]
        return o and o.Value or fallback
    end
    local function on(id)
        local t = self.Toggles[id]
        return t ~= nil and t.Value
    end
    self:Connect(RunService.RenderStepped, function()
        if not inner.Parent.Visible then return end
        local h = stage.AbsoluteSize.Y * 0.7
        box.Size = UDim2.fromOffset(h * ratio, h)
        edge.Transparency = on("EspBox") and 0 or 1
        edge.Color = value("EspBoxColor", Color3.new(1, 1, 1))
        name.Visible, distance.Visible, healthBack.Visible = on("EspName"), on("EspDistance"), on("EspHealth")
        name.TextSize = value("EspNameSize", self.TextSize)
        health.BackgroundColor3 = value("EspHealthLow", rgb(220, 70, 70)):Lerp(value("EspHealthHigh", rgb(110, 220, 120)), 0.75)
    end)
    return rebuild
end

local function buildConsole(self, inner)
    local LogService = service("LogService")
    local out = scroller(panel(inner, UDim2.fromOffset(8, 8), UDim2.new(1, -16, 1, -44)), UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8))
    local lines, count = {}, 0
    local colors = { [Enum.MessageType.MessageWarning] = rgb(235, 190, 80), [Enum.MessageType.MessageError] = rgb(230, 80, 80) }
    local function add(message, kind)
        count = count + 1
        local label = new("TextLabel", { Parent = out, LayoutOrder = count, Size = UDim2.new(1, -4, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.sub(message, 1, 300) })
        if colors[kind] then
            self.Registry[label] = nil
            label.TextColor3 = colors[kind]
        end
        table.insert(lines, label)
        if #lines > 150 then
            local old = table.remove(lines, 1)
            self.Registry[old] = nil
            old:Destroy()
        end
        out.CanvasPosition = Vector2.new(0, 1e6)
    end
    local ok, history = pcall(LogService.GetLogHistory, LogService)
    if ok then
        for i = math.max(1, #history - 49), #history do add(history[i].message, history[i].messageType) end
    end
    self:Connect(LogService.MessageOut, add)
    local clear = textButton(inner, "clear", { Position = UDim2.new(0, 8, 1, -28), Size = UDim2.new(1, -16, 0, 20) })
    self:Connect(clear.Activated, function()
        for _, label in ipairs(lines) do self.Registry[label] = nil; label:Destroy() end
        table.clear(lines)
    end)
end

local function buildSkins(self, inner)
    local guns = scroller(panel(inner, UDim2.fromOffset(8, 8), UDim2.new(0, 110, 1, -16)), UDim2.fromOffset(3, 3), UDim2.new(1, -6, 1, -6))
    local stage = panel(inner, UDim2.fromOffset(126, 8), UDim2.new(1, -134, 0, 130))
    local view, camera = viewport(stage)
    local status = new("TextLabel", { Parent = stage, Position = UDim2.new(0, 4, 1, -16), Size = UDim2.new(1, -8, 0, 13), ZIndex = 2 })
    local skins = scroller(panel(inner, UDim2.fromOffset(126, 146), UDim2.new(1, -134, 1, -154)), UDim2.fromOffset(3, 3), UDim2.new(1, -6, 1, -6))
    local model, current
    local chosen = {}

    local function preview(weapon, skin)
        if model then model:Destroy(); model = nil end
        if not weapon.Model then status.Text = "no preview model" return end
        local ok, source = pcall(weapon.Model, skin)
        model = ok and copyForPreview(source) or nil
        if not model or not model:FindFirstChildWhichIsA("BasePart", true) then status.Text = "model not found" return end
        model.Parent = view
        local cf, size = model:GetBoundingBox()
        local side = size.X >= size.Z and cf.LookVector or cf.RightVector
        local dist = math.max(size.X, size.Y, size.Z) / 2 / math.tan(math.rad(15)) + math.min(size.X, size.Z) / 2
        camera.CFrame = CFrame.lookAt(cf.Position + side * dist, cf.Position)
        if ok and skin and weapon.Paint then self:Safe(weapon.Paint, model, skin) end
        status.Text = skin or "select a skin"
    end

    local function clear(frame)
        for _, child in ipairs(frame:GetChildren()) do
            if child:IsA("TextButton") then
                for _, d in ipairs(child:GetDescendants()) do self.Registry[d] = nil end
                self.Registry[child] = nil
                child:Destroy()
            end
        end
    end

    local function select(name)
        current = name
        local weapon = self.Weapons[name]
        clear(skins)
        for _, skin in ipairs(weapon.Skins) do
            local b = textButton(skins, skin, { Size = UDim2.new(1, -4, 0, 18) })
            b.Activated:Connect(function()
                chosen[name] = skin
                preview(weapon, skin)
                if weapon.Apply then self:Safe(weapon.Apply, skin) end
            end)
        end
        preview(weapon, chosen[name])
    end

    return function()
        clear(guns)
        for _, name in ipairs(self.WeaponOrder) do
            local b = textButton(guns, name, { Size = UDim2.new(1, -4, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
            b.Activated:Connect(function() select(name) end)
        end
        if current and self.Weapons[current] then select(current)
        else status.Text = #self.WeaponOrder == 0 and "no weapons registered" or "select a weapon" end
    end
end

-- info = { Skins = {...}, Model = function(skin) -> Tool or Model, Paint = function(copy, skin), Apply = function(skin) }
function Library:AddWeapon(name, info)
    if not self.Weapons[name] then table.insert(self.WeaponOrder, name) end
    info.Skins = info.Skins or {}
    self.Weapons[name] = info
    local entry = self.Windows and self.Windows.skins
    if entry and entry.Shown then self:Safe(entry.OnShow) end
end

function Library:CreateTaskbar(icon)
    local bar = new("Frame", { Parent = Gui, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
        Size = UDim2.fromOffset(140, 36), BackgroundColor3 = "Background", Active = true })
    stroke(bar, "Accent")
    self.Taskbar = bar

    local function tool(id, title, width, height, offset, build)
        local outer, inner = shell(width, height, title)
        outer.Position = UDim2.new(0.5, offset, 0.5, 0)
        self.Windows[id] = { Frame = outer, Open = false }
        self.Windows[id].OnShow = build(self, inner)
    end
    tool("esp", "esp preview", 220, 330, 394, buildEspPreview)
    tool("console", "console", 340, 320, -454, buildConsole)
    tool("skins", "skin changer", 400, 300, 0, buildSkins)

    shade(bar)
    local items = { { "menu" }, { "esp" }, { "console" }, { "skins" } }
    local x = 4
    for _, item in ipairs(items) do
        local id = item[1]
        local button = textButton(bar, "", { Position = UDim2.fromOffset(x, 4), Size = UDim2.fromOffset(30, 28) })
        if id == "menu" and icon then
            new("ImageLabel", { Parent = button, Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1, Image = icon })
        else
            pixelIcon(button, ICONS[id], UDim2.fromOffset(8, 7))
        end
        local entry = self.Windows[id]
        entry.Line = new("Frame", { Parent = button, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = "Accent" })
        self:Connect(button.Activated, function()
            closePopup()
            entry.Open = not entry.Open
            if entry.Open then
                for _, other in pairs(self.Windows) do other.Frame.ZIndex = 1 end
                entry.Frame.ZIndex = 5
            end
            self:RefreshWindows()
        end)
        x = x + 34
    end
    bar.Size = UDim2.fromOffset(x, 36)
    self:RefreshWindows()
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