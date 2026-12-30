local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local Library = {
    Version = "1.0.0",
    Flags = {},
    Options = {},
    Unloaded = false,
    Theme = {},
}

Library.Themes = {
    Midnight = {
        Background = Color3.fromRGB(12, 12, 16),
        Surface = Color3.fromRGB(21, 21, 27),
        Element = Color3.fromRGB(30, 30, 38),
        Border = Color3.fromRGB(42, 42, 53),
        Text = Color3.fromRGB(232, 233, 238),
        TextDim = Color3.fromRGB(135, 138, 152),
        Accent = Color3.fromRGB(255, 255, 255),
    },
    Ocean = {
        Background = Color3.fromRGB(10, 15, 24),
        Surface = Color3.fromRGB(16, 23, 36),
        Element = Color3.fromRGB(23, 33, 51),
        Border = Color3.fromRGB(36, 50, 74),
        Text = Color3.fromRGB(226, 234, 246),
        TextDim = Color3.fromRGB(124, 142, 170),
        Accent = Color3.fromRGB(77, 163, 255),
    },
    Emerald = {
        Background = Color3.fromRGB(11, 16, 14),
        Surface = Color3.fromRGB(18, 26, 22),
        Element = Color3.fromRGB(26, 37, 32),
        Border = Color3.fromRGB(40, 56, 48),
        Text = Color3.fromRGB(229, 240, 234),
        TextDim = Color3.fromRGB(128, 154, 141),
        Accent = Color3.fromRGB(61, 214, 140),
    },
    Rose = {
        Background = Color3.fromRGB(18, 12, 15),
        Surface = Color3.fromRGB(28, 19, 24),
        Element = Color3.fromRGB(40, 27, 34),
        Border = Color3.fromRGB(60, 40, 51),
        Text = Color3.fromRGB(244, 231, 236),
        TextDim = Color3.fromRGB(164, 132, 145),
        Accent = Color3.fromRGB(255, 100, 140),
    },
}

for key, value in pairs(Library.Themes.Midnight) do
    Library.Theme[key] = value
end

local themed = {}
local connections = {}
local unloadHooks = {}
local windowInstance = nil
local activeDrag = nil

local FONT = Enum.Font.Gotham
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function safeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local arguments = table.pack(...)
    task.spawn(function()
        local ok, message = pcall(callback, table.unpack(arguments, 1, arguments.n))
        if not ok then
            warn("[LooprixUI] callback error: " .. tostring(message))
        end
    end)
end

local function bind(instance, property, key)
    local entry = themed[instance]
    if not entry then
        entry = {}
        themed[instance] = entry
        instance.Destroying:Connect(function()
            themed[instance] = nil
        end)
    end
    entry[property] = key
    instance[property] = Library.Theme[key]
end

local function new(className, properties, children)
    local instance = Instance.new(className)
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
        instance.AutoLocalize = false
    end
    if instance:IsA("GuiButton") then
        instance.AutoButtonColor = false
    end
    if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
        instance.Font = FONT
        instance.TextSize = 12
        instance.Text = ""
        bind(instance, "TextColor3", "Text")
    end
    local parent = nil
    for property, value in pairs(properties or {}) do
        if property == "Parent" then
            parent = value
        elseif type(value) == "string" and value:sub(1, 1) == "@" and property:find("Color") then
            bind(instance, property, value:sub(2))
        else
            instance[property] = value
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = instance
    end
    instance.Parent = parent
    return instance
end

local function corner(radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function stroke(key, transparency)
    return new("UIStroke", {
        Color = "@" .. (key or "Border"),
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function padding(left, right, top, bottom)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, left),
        PaddingRight = UDim.new(0, right or left),
        PaddingTop = UDim.new(0, top or left),
        PaddingBottom = UDim.new(0, bottom or top or left),
    })
end

local function list(spacing, direction)
    return new("UIListLayout", {
        Padding = UDim.new(0, spacing),
        FillDirection = direction or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function tween(instance, goal, duration)
    local animation = TweenService:Create(instance, TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
    animation:Play()
    return animation
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function beginDrag(input, onMove, onEnd)
    if activeDrag then
        return
    end
    activeDrag = { input = input, move = onMove, finish = onEnd }
end

local function endDrag()
    local drag = activeDrag
    activeDrag = nil
    if drag and drag.finish then
        drag.finish()
    end
end

connect(UserInputService.InputChanged, function(input)
    if not activeDrag then
        return
    end
    local isTouch = activeDrag.input.UserInputType == Enum.UserInputType.Touch
    if (isTouch and input == activeDrag.input) or (not isTouch and input.UserInputType == Enum.UserInputType.MouseMovement) then
        activeDrag.move(input.Position)
    end
end)

connect(UserInputService.InputEnded, function(input)
    if not activeDrag then
        return
    end
    local isTouch = activeDrag.input.UserInputType == Enum.UserInputType.Touch
    if (isTouch and input == activeDrag.input) or (not isTouch and input.UserInputType == Enum.UserInputType.MouseButton1) then
        endDrag()
    end
end)

local function makeDraggable(handle, target, onTap)
    connect(handle.InputBegan, function(input)
        if not isPointer(input) then
            return
        end
        local origin = input.Position
        local start = target.Position
        local moved = false
        beginDrag(input, function(position)
            local delta = position - origin
            if math.abs(delta.X) + math.abs(delta.Y) > 4 then
                moved = true
            end
            target.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
        end, function()
            if not moved and onTap then
                onTap()
            end
        end)
    end)
end

local function trackArea(area, onPoint)
    connect(area.InputBegan, function(input)
        if not isPointer(input) or activeDrag then
            return
        end
        local scroller = area:FindFirstAncestorOfClass("ScrollingFrame")
        if scroller then
            scroller.ScrollingEnabled = false
        end
        local function update(position)
            local size = area.AbsoluteSize
            local x = math.clamp((position.X - area.AbsolutePosition.X) / math.max(size.X, 1), 0, 1)
            local y = math.clamp((position.Y - area.AbsolutePosition.Y) / math.max(size.Y, 1), 0, 1)
            onPoint(x, y)
        end
        beginDrag(input, update, function()
            if scroller then
                scroller.ScrollingEnabled = true
            end
        end)
        update(input.Position)
    end)
end

local function getHost()
    if type(gethui) == "function" then
        local ok, host = pcall(gethui)
        if ok and typeof(host) == "Instance" then
            return host
        end
    end
    local ok = pcall(function()
        local probe = Instance.new("Folder")
        probe.Parent = CoreGui
        probe:Destroy()
    end)
    if ok then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function toHex(color)
    return string.format("#%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function fromHex(text)
    local r, g, b = tostring(text):match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
    if not r then
        return nil
    end
    return Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

local function isFinite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function keyName(key)
    return key and key.Name or "None"
end

local function parseKey(name)
    if type(name) ~= "string" then
        return nil
    end
    local ok, key = pcall(function()
        return Enum.KeyCode[name]
    end)
    if ok and key then
        return key
    end
    ok, key = pcall(function()
        return Enum.UserInputType[name]
    end)
    if ok and key then
        return key
    end
    return nil
end

local function matchesKey(input, key)
    if not key then
        return false
    end
    if key.EnumType == Enum.KeyCode then
        return input.KeyCode == key
    end
    return input.UserInputType == key
end

local function register(flag, option)
    if not flag then
        return
    end
    if Library.Options[flag] then
        warn("[LooprixUI] duplicate flag: " .. flag)
    end
    Library.Options[flag] = option
    Library.Flags[flag] = option.Value
end

local function store(option, value)
    option.Value = value
    if option.Flag then
        Library.Flags[option.Flag] = value
    end
end

local Section = {}
Section.__index = Section

function Section:_frame(height)
    self.Count = self.Count + 1
    return new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 0),
        AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self.Count,
        Parent = self.Body,
    })
end

local function withVisibility(option, frame)
    function option:SetVisible(visible)
        frame.Visible = visible
    end
    return option
end

function Section:AddLabel(text)
    local frame = self:_frame()
    local label = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = text,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = "@TextDim",
        Parent = frame,
    })
    local option = {}
    function option:Set(value)
        label.Text = tostring(value)
    end
    return withVisibility(option, frame)
end

function Section:AddDivider()
    local frame = self:_frame(7)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = "@Border",
        Parent = frame,
    })
    return withVisibility({}, frame)
end

function Section:AddButton(config)
    local frame = self:_frame(28)
    local button = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = "@Element",
        Font = FONT_MEDIUM,
        Text = config.Text or "Button",
        Parent = frame,
    }, { corner(6), stroke() })
    local armed = 0
    connect(button.MouseEnter, function()
        tween(button, { BackgroundTransparency = 0.25 })
    end)
    connect(button.MouseLeave, function()
        tween(button, { BackgroundTransparency = 0 })
    end)
    connect(button.Activated, function()
        if config.Confirm then
            if os.clock() > armed then
                armed = os.clock() + 2
                button.Text = "Click again to confirm"
                task.delay(2, function()
                    if button.Parent and os.clock() >= armed then
                        button.Text = config.Text or "Button"
                    end
                end)
                return
            end
            armed = 0
            button.Text = config.Text or "Button"
        end
        safeCall(config.Callback)
    end)
    local option = {}
    function option:SetText(value)
        config.Text = value
        button.Text = value
    end
    return withVisibility(option, frame)
end

function Section:AddToggle(flag, config)
    local frame = self:_frame(24)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Parent = frame,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    })
    local track = new("Frame", {
        Size = UDim2.new(0, 32, 0, 18),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        BackgroundColor3 = "@Element",
        Parent = row,
    }, { corner(9), stroke() })
    local knob = new("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 3, 0.5, 0),
        BackgroundColor3 = "@TextDim",
        Parent = track,
    }, { corner(6) })
    local option = { Type = "Toggle", Flag = flag, Value = false, Callback = config.Callback }
    local function render()
        bind(track, "BackgroundColor3", option.Value and "Accent" or "Element")
        bind(knob, "BackgroundColor3", option.Value and "Background" or "TextDim")
        tween(knob, { Position = UDim2.new(0, option.Value and 17 or 3, 0.5, 0) })
    end
    function option:Set(value, silent)
        value = value == true
        if value == self.Value then
            return
        end
        store(self, value)
        render()
        if not silent then
            safeCall(self.Callback, value)
        end
    end
    function option:Serialize()
        return self.Value
    end
    function option:Deserialize(data)
        if type(data) == "boolean" then
            self:Set(data)
        end
    end
    store(option, config.Default == true)
    render()
    register(flag, option)
    connect(row.Activated, function()
        option:Set(not option.Value)
    end)
    return withVisibility(option, frame)
end

function Section:AddSlider(flag, config)
    local minimum = config.Min or 0
    local maximum = config.Max or 100
    local step = config.Step or 1
    assert(maximum > minimum and step > 0, "AddSlider: invalid Min, Max or Step")
    local decimals = 0
    local fraction = tostring(step):match("%.(%d+)")
    if fraction then
        decimals = #fraction
    end
    local suffix = config.Suffix or ""
    local frame = self:_frame(36)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 20),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = frame,
    })
    local input = new("TextBox", {
        Size = UDim2.new(0, 64, 0, 18),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = "@Element",
        ClearTextOnFocus = false,
        Font = FONT_MEDIUM,
        TextSize = 11,
        Parent = frame,
    }, { corner(4) })
    local area = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundTransparency = 1,
        Parent = frame,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 5),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = "@Element",
        Parent = area,
    }, { corner(3) })
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = "@Accent",
        Parent = bar,
    }, { corner(3) })
    local option = { Type = "Slider", Flag = flag, Value = minimum, Callback = config.Callback }
    local function snap(value)
        value = minimum + math.floor((value - minimum) / step + 0.5) * step
        value = math.clamp(value, minimum, maximum)
        return tonumber(string.format("%." .. decimals .. "f", value))
    end
    local function render()
        input.Text = string.format("%." .. decimals .. "f", option.Value) .. suffix
        fill.Size = UDim2.new((option.Value - minimum) / (maximum - minimum), 0, 1, 0)
    end
    function option:Set(value, silent)
        value = tonumber(value)
        if not isFinite(value) then
            render()
            return
        end
        value = snap(value)
        local changed = value ~= self.Value
        store(self, value)
        render()
        if changed and not silent then
            safeCall(self.Callback, value)
        end
    end
    function option:Serialize()
        return self.Value
    end
    function option:Deserialize(data)
        self:Set(data)
    end
    local default = tonumber(config.Default)
    store(option, snap(isFinite(default) and default or minimum))
    render()
    register(flag, option)
    trackArea(area, function(x)
        option:Set(minimum + (maximum - minimum) * x)
    end)
    connect(input.FocusLost, function()
        option:Set(input.Text:match("-?%d*%.?%d+"))
    end)
    return withVisibility(option, frame)
end

function Section:AddTextbox(flag, config)
    local frame = self:_frame(46)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame,
    })
    local input = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 26),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundColor3 = "@Element",
        PlaceholderText = config.Placeholder or "",
        PlaceholderColor3 = "@TextDim",
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame,
    }, { corner(6), stroke(), padding(8, 8, 0, 0) })
    local option = { Type = "Textbox", Flag = flag, Value = "", Callback = config.Callback, NoSave = config.NoSave }
    function option:Set(value, silent)
        value = tostring(value)
        if config.Numeric and value ~= "" and not isFinite(tonumber(value)) then
            input.Text = self.Value
            return
        end
        local changed = value ~= self.Value
        store(self, value)
        input.Text = value
        if changed and not silent then
            safeCall(self.Callback, value)
        end
    end
    function option:Serialize()
        return self.Value
    end
    function option:Deserialize(data)
        if type(data) == "string" then
            self:Set(data)
        end
    end
    store(option, tostring(config.Default or ""))
    input.Text = option.Value
    register(flag, option)
    connect(input.FocusLost, function()
        option:Set(input.Text)
    end)
    return withVisibility(option, frame)
end

function Section:AddDropdown(flag, config)
    local multi = config.Multi == true
    local values = {}
    local frame = self:_frame()
    list(4).Parent = frame
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        Parent = frame,
    })
    local header = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = "@Element",
        LayoutOrder = 2,
        Parent = frame,
    }, { corner(6), stroke() })
    local selected = new("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = header,
    })
    local arrow = new("TextLabel", {
        Size = UDim2.new(0, 20, 1, 0),
        Position = UDim2.new(1, -23, 0, 0),
        BackgroundTransparency = 1,
        Text = "+",
        TextSize = 14,
        TextColor3 = "@TextDim",
        Parent = header,
    })
    local panel = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "@Element",
        Visible = false,
        LayoutOrder = 3,
        Parent = frame,
    }, { corner(6), padding(4), list(3) })
    local search = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundColor3 = "@Surface",
        PlaceholderText = "Search...",
        PlaceholderColor3 = "@TextDim",
        ClearTextOnFocus = false,
        LayoutOrder = 1,
        Parent = panel,
    }, { corner(4) })
    local scroller = new("ScrollingFrame", {
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "@Accent",
        LayoutOrder = 2,
        Parent = panel,
    }, { list(2) })
    local option = { Type = "Dropdown", Flag = flag, Value = multi and {} or nil, Callback = config.Callback, NoSave = config.NoSave }
    local buttons = {}

    local function contains(value)
        return table.find(values, value) ~= nil
    end

    local function isSelected(value)
        if multi then
            return table.find(option.Value, value) ~= nil
        end
        return option.Value == value
    end

    local function render()
        if multi then
            selected.Text = #option.Value > 0 and table.concat(option.Value, ", ") or "None"
        else
            selected.Text = option.Value or "None"
        end
        for value, button in pairs(buttons) do
            local active = isSelected(value)
            bind(button, "TextColor3", active and "Accent" or "TextDim")
            button.BackgroundTransparency = active and 0 or 1
        end
    end

    local function setOpen(open)
        panel.Visible = open
        arrow.Text = open and "-" or "+"
    end

    local function filter()
        local query = search.Text:lower()
        local shown = 0
        for value, button in pairs(buttons) do
            button.Visible = query == "" or value:lower():find(query, 1, true) ~= nil
            if button.Visible then
                shown = shown + 1
            end
        end
        scroller.Size = UDim2.new(1, 0, 0, math.min(shown * 24, 144))
    end

    function option:Set(value, silent)
        local nextValue
        if multi then
            nextValue = {}
            if type(value) == "table" then
                for _, item in ipairs(values) do
                    if table.find(value, item) then
                        table.insert(nextValue, item)
                    end
                end
            end
        elseif value ~= nil and contains(tostring(value)) then
            nextValue = tostring(value)
        end
        local changed
        if multi then
            changed = table.concat(nextValue, "\0") ~= table.concat(self.Value, "\0")
        else
            changed = nextValue ~= self.Value
        end
        store(self, nextValue)
        render()
        if changed and not silent then
            safeCall(self.Callback, nextValue)
        end
    end

    function option:SetValues(newValues)
        for _, button in pairs(buttons) do
            button:Destroy()
        end
        buttons = {}
        values = {}
        for index, raw in ipairs(newValues or {}) do
            local value = tostring(raw)
            if not buttons[value] then
                table.insert(values, value)
                local button = new("TextButton", {
                    Size = UDim2.new(1, -4, 0, 22),
                    BackgroundColor3 = "@Surface",
                    Text = value,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    LayoutOrder = index,
                    Parent = scroller,
                }, { corner(4) })
                buttons[value] = button
                button.Activated:Connect(function()
                    if multi then
                        local copy = table.clone(option.Value)
                        local found = table.find(copy, value)
                        if found then
                            table.remove(copy, found)
                        else
                            table.insert(copy, value)
                        end
                        option:Set(copy)
                    else
                        option:Set(value)
                        setOpen(false)
                    end
                end)
            end
        end
        search.Visible = #values > 6
        search.Text = ""
        filter()
        option:Set(option.Value)
        render()
    end

    function option:Serialize()
        return self.Value
    end

    function option:Deserialize(data)
        self:Set(data)
    end

    connect(header.Activated, function()
        setOpen(not panel.Visible)
    end)
    connect(search:GetPropertyChangedSignal("Text"), filter)
    option:SetValues(config.Values)
    option:Set(config.Default, true)
    register(flag, option)
    return withVisibility(option, frame)
end

function Section:AddColorPicker(flag, config)
    local hasAlpha = config.Transparency ~= nil
    local frame = self:_frame()
    list(5).Parent = frame
    local header = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = frame,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = header,
    })
    local preview = new("Frame", {
        Size = UDim2.new(0, 32, 0, 18),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        Parent = header,
    }, { corner(4), stroke() })
    local panel = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = false,
        LayoutOrder = 2,
        Parent = frame,
    }, { list(6) })
    local square = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 100),
        LayoutOrder = 1,
        Parent = panel,
    }, { corner(4) })
    new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = square,
    }, { corner(4), new("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
    new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        ZIndex = 2,
        Parent = square,
    }, { corner(4), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
    local cursor = new("Frame", {
        Size = UDim2.new(0, 8, 0, 8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = square,
    }, { corner(4), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

    local function makeBar(order)
        local bar = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 10),
            BackgroundColor3 = Color3.new(1, 1, 1),
            LayoutOrder = order,
            Parent = panel,
        }, { corner(3) })
        local marker = new("Frame", {
            Size = UDim2.new(0, 4, 1, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1),
            Parent = bar,
        }, { corner(2), new("UIStroke", { Color = Color3.new(0, 0, 0) }) })
        return bar, marker
    end

    local hueBar, hueMarker = makeBar(2)
    local keypoints = {}
    for index = 0, 6 do
        table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV((index % 6) / 6, 1, 1)))
    end
    new("UIGradient", { Color = ColorSequence.new(keypoints), Parent = hueBar })

    local alphaBar, alphaMarker
    if hasAlpha then
        alphaBar, alphaMarker = makeBar(3)
        new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alphaBar })
    end

    local swatchRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        LayoutOrder = 4,
        Parent = panel,
    }, { list(4, Enum.FillDirection.Horizontal) })

    local hexRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = 5,
        Parent = panel,
    })
    local hexInput = new("TextBox", {
        Size = UDim2.new(1, -54, 1, 0),
        BackgroundColor3 = "@Element",
        ClearTextOnFocus = false,
        Font = FONT_MEDIUM,
        Parent = hexRow,
    }, { corner(4) })
    local copyButton = new("TextButton", {
        Size = UDim2.new(0, 48, 1, 0),
        Position = UDim2.new(1, -48, 0, 0),
        BackgroundColor3 = "@Element",
        Text = "Copy",
        Parent = hexRow,
    }, { corner(4) })

    local option = {
        Type = "ColorPicker",
        Flag = flag,
        Value = config.Default or Color3.new(1, 1, 1),
        Transparency = math.clamp(config.Transparency or 0, 0, 1),
        Callback = config.Callback,
    }
    local hue, saturation, brightness = option.Value:ToHSV()

    local function render()
        square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        cursor.Position = UDim2.new(saturation, 0, 1 - brightness, 0)
        hueMarker.Position = UDim2.new(hue, 0, 0.5, 0)
        preview.BackgroundColor3 = option.Value
        preview.BackgroundTransparency = option.Transparency
        hexInput.Text = toHex(option.Value)
        if hasAlpha then
            alphaBar.BackgroundColor3 = option.Value
            alphaMarker.Position = UDim2.new(option.Transparency, 0, 0.5, 0)
        end
    end

    local function apply(color, transparency, silent)
        local changed = color ~= option.Value or transparency ~= option.Transparency
        option.Transparency = transparency
        store(option, color)
        render()
        if changed and not silent then
            safeCall(option.Callback, color, transparency)
        end
    end

    function option:Set(color, transparency, silent)
        if typeof(color) ~= "Color3" then
            return
        end
        hue, saturation, brightness = color:ToHSV()
        local alpha = self.Transparency
        if isFinite(transparency) then
            alpha = math.clamp(transparency, 0, 1)
        end
        apply(color, alpha, silent)
    end

    function option:Serialize()
        return { Color = toHex(self.Value), Transparency = self.Transparency }
    end

    function option:Deserialize(data)
        if type(data) == "table" then
            local color = fromHex(data.Color)
            if color then
                self:Set(color, data.Transparency)
            end
        end
    end

    trackArea(square, function(x, y)
        saturation, brightness = x, 1 - y
        apply(Color3.fromHSV(hue, saturation, brightness), option.Transparency)
    end)
    trackArea(hueBar, function(x)
        hue = x
        apply(Color3.fromHSV(hue, saturation, brightness), option.Transparency)
    end)
    if hasAlpha then
        trackArea(alphaBar, function(x)
            apply(option.Value, x)
        end)
    end

    local swatches = config.Swatches or {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(255, 85, 85),
        Color3.fromRGB(255, 170, 60),
        Color3.fromRGB(255, 230, 90),
        Color3.fromRGB(70, 220, 120),
        Color3.fromRGB(70, 200, 255),
        Color3.fromRGB(110, 120, 255),
        Color3.fromRGB(210, 110, 255),
    }
    for index, color in ipairs(swatches) do
        local swatch = new("TextButton", {
            Size = UDim2.new(0, 16, 0, 16),
            BackgroundColor3 = color,
            LayoutOrder = index,
            Parent = swatchRow,
        }, { corner(4), stroke() })
        connect(swatch.Activated, function()
            option:Set(color)
        end)
    end

    connect(header.Activated, function()
        panel.Visible = not panel.Visible
    end)
    connect(hexInput.FocusLost, function()
        local color = fromHex(hexInput.Text)
        if color then
            option:Set(color)
        else
            render()
        end
    end)
    connect(copyButton.Activated, function()
        local writer = setclipboard or toclipboard
        if writer then
            local ok = pcall(writer, toHex(option.Value))
            copyButton.Text = ok and "Copied" or "Failed"
        else
            copyButton.Text = "N/A"
        end
        task.delay(1, function()
            if copyButton.Parent then
                copyButton.Text = "Copy"
            end
        end)
    end)

    store(option, option.Value)
    render()
    register(flag, option)
    return withVisibility(option, frame)
end

function Section:AddKeybind(flag, config)
    local modes = { "Toggle", "Hold", "Press" }
    local frame = self:_frame(24)
    new("TextLabel", {
        Size = UDim2.new(1, -104, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Text or flag,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = frame,
    })
    local button = new("TextButton", {
        Size = UDim2.new(0, 100, 0, 20),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        BackgroundColor3 = "@Element",
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = frame,
    }, { corner(4), stroke() })
    local option = {
        Type = "Keybind",
        Flag = flag,
        Value = config.Default,
        Mode = table.find(modes, config.Mode) and config.Mode or "Toggle",
        Active = false,
        Callback = config.Callback,
        OnChanged = config.OnChanged,
        NoSave = config.NoSave,
    }
    local listening = false

    local function render()
        if listening then
            button.Text = "..."
        else
            button.Text = keyName(option.Value) .. " · " .. option.Mode
        end
    end

    local function setActive(active)
        if option.Active == active then
            return
        end
        option.Active = active
        safeCall(option.Callback, active)
    end

    function option:Set(key, mode, silent)
        if self.Mode == "Hold" then
            setActive(false)
        end
        if table.find(modes, mode) then
            self.Mode = mode
        end
        local changed = key ~= self.Value
        store(self, key)
        render()
        if changed and not silent then
            safeCall(self.OnChanged, key)
        end
    end

    function option:Serialize()
        return { Key = self.Value and self.Value.Name or false, Mode = self.Mode }
    end

    function option:Deserialize(data)
        if type(data) == "table" then
            self:Set(parseKey(data.Key), data.Mode)
        end
    end

    function option:Release()
        if self.Mode == "Hold" then
            setActive(false)
        end
    end

    connect(button.Activated, function()
        task.defer(function()
            listening = true
            render()
        end)
    end)
    connect(button.MouseButton2Click, function()
        if listening then
            return
        end
        local index = table.find(modes, option.Mode)
        option:Set(option.Value, modes[index % #modes + 1])
    end)
    connect(UserInputService.InputBegan, function(input, processed)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                if input.KeyCode == Enum.KeyCode.Backspace then
                    option:Set(nil)
                elseif input.KeyCode ~= Enum.KeyCode.Escape then
                    option:Set(input.KeyCode)
                end
                render()
            elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                listening = false
                option:Set(input.UserInputType)
            end
            return
        end
        if processed or UserInputService:GetFocusedTextBox() or not matchesKey(input, option.Value) then
            return
        end
        if option.Mode == "Toggle" then
            setActive(not option.Active)
        elseif option.Mode == "Hold" then
            setActive(true)
        else
            safeCall(option.Callback, true)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if option.Mode == "Hold" and matchesKey(input, option.Value) then
            setActive(false)
        end
    end)
    connect(UserInputService.WindowFocusReleased, function()
        option:Release()
    end)

    store(option, config.Default)
    render()
    register(flag, option)
    return withVisibility(option, frame)
end

local Tab = {}
Tab.__index = Tab

function Tab:AddSection(title, side)
    local column = side == "Right" and self.Right or self.Left
    local box = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "@Surface",
        LayoutOrder = #column:GetChildren(),
        Parent = column,
    }, { corner(8), stroke("Border", 0.3), padding(10, 10, 8, 10), list(7) })
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        Font = FONT_BOLD,
        Text = string.upper(title or "Section"),
        TextSize = 10,
        TextColor3 = "@TextDim",
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 0,
        Parent = box,
    })
    return setmetatable({ Body = box, Count = 0 }, Section)
end

local Window = {}
Window.__index = Window

function Window:AddTab(name)
    local button = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = "@Element",
        BackgroundTransparency = 1,
        Font = FONT_MEDIUM,
        Text = name,
        TextColor3 = "@TextDim",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = #self.Tabs + 1,
        Parent = self.Sidebar,
    }, { corner(6), padding(12, 6, 0, 0) })
    local indicator = new("Frame", {
        Size = UDim2.new(0, 3, 0, 14),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -10, 0.5, 0),
        BackgroundColor3 = "@Accent",
        Visible = false,
        Parent = button,
    }, { corner(2) })
    local page = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "@Accent",
        Visible = false,
        Parent = self.Pages,
    }, { padding(8, 8, 8, 8) })
    local function column(position)
        return new("Frame", {
            Size = UDim2.new(0.5, -4, 0, 0),
            Position = position,
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = page,
        }, { list(8) })
    end
    local tab = setmetatable({
        Button = button,
        Indicator = indicator,
        Page = page,
        Left = column(UDim2.new()),
        Right = column(UDim2.new(0.5, 4, 0, 0)),
    }, Tab)
    table.insert(self.Tabs, tab)
    connect(button.Activated, function()
        self:SelectTab(tab)
    end)
    if #self.Tabs == 1 then
        self:SelectTab(tab)
    end
    return tab
end

function Window:SelectTab(selected)
    for _, tab in ipairs(self.Tabs) do
        local active = tab == selected
        tab.Page.Visible = active
        tab.Indicator.Visible = active
        tab.Button.BackgroundTransparency = active and 0 or 1
        bind(tab.Button, "TextColor3", active and "Text" or "TextDim")
    end
end

function Window:SetVisible(visible)
    self.Main.Visible = visible
    if not visible then
        endDrag()
    end
end

function Window:Toggle()
    self:SetVisible(not self.Main.Visible)
end

function Window:SetScale(scale)
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local fit = math.min(1, (viewport.X - 16) / self.Width, (viewport.Y - 16) / self.Height)
    self.UserScale = math.clamp(scale or self.UserScale, 0.6, 1.5)
    self.ScaleObject.Scale = math.max(0.4, math.min(fit, 1) * self.UserScale)
end

function Window:SetWatermark(visible)
    self.Watermark.Visible = visible
end

function Window:AddSettingsTab(name)
    local tab = self:AddTab(name or "Settings")
    local interface = tab:AddSection("Interface", "Left")
    local configs = tab:AddSection("Configs", "Right")
    local themeNames = {}
    for themeName in pairs(Library.Themes) do
        table.insert(themeNames, themeName)
    end
    table.sort(themeNames)
    local accent
    interface:AddDropdown("UI_Theme", {
        Text = "Theme",
        Values = themeNames,
        Default = "Midnight",
        Callback = function(value)
            if value then
                Library:SetTheme(value)
                accent:Set(Library.Theme.Accent, nil, true)
            end
        end,
    })
    accent = interface:AddColorPicker("UI_Accent", {
        Text = "Accent color",
        Default = Library.Theme.Accent,
        Callback = function(color)
            Library:SetThemeColor("Accent", color)
        end,
    })
    interface:AddSlider("UI_Scale", {
        Text = "UI scale",
        Min = 60,
        Max = 140,
        Step = 5,
        Default = 100,
        Suffix = "%",
        Callback = function(value)
            if not activeDrag then
                self:SetScale(value / 100)
                return
            end
            task.spawn(function()
                while activeDrag do
                    task.wait()
                end
                if not Library.Unloaded then
                    self:SetScale(Library.Flags.UI_Scale / 100)
                end
            end)
        end,
    })
    interface:AddKeybind("UI_MenuKey", {
        Text = "Menu key",
        Default = self.ToggleKey,
        Mode = "Press",
        OnChanged = function(key)
            self.ToggleKey = key
        end,
        Callback = function()
            self:Toggle()
        end,
    })
    interface:AddToggle("UI_Watermark", {
        Text = "Watermark",
        Default = self.Watermark.Visible,
        Callback = function(value)
            self:SetWatermark(value)
        end,
    })
    interface:AddButton({
        Text = "Unload",
        Confirm = true,
        Callback = function()
            Library:Unload()
        end,
    })

    local nameBox = configs:AddTextbox(nil, { Text = "Config name", Placeholder = "default", NoSave = true })
    local picker = configs:AddDropdown(nil, { Text = "Saved configs", Values = Library:ListConfigs(), NoSave = true })

    local function report(ok, message, success)
        Library:Notify({ Title = "Configs", Text = ok and success or tostring(message), Type = ok and "Success" or "Error" })
    end

    local function chosen()
        if nameBox.Value ~= "" then
            return nameBox.Value
        end
        return picker.Value or "default"
    end

    configs:AddButton({
        Text = "Save",
        Callback = function()
            local target = chosen()
            local ok, message = Library:SaveConfig(target)
            report(ok, message, "Saved " .. target)
            picker:SetValues(Library:ListConfigs())
        end,
    })
    configs:AddButton({
        Text = "Load",
        Callback = function()
            local target = picker.Value or chosen()
            local ok, message = Library:LoadConfig(target)
            report(ok, message, "Loaded " .. target)
        end,
    })
    configs:AddButton({
        Text = "Set as autoload",
        Callback = function()
            local target = picker.Value or chosen()
            local ok, message = Library:SetAutoload(target)
            report(ok, message, "Autoload: " .. target)
        end,
    })
    configs:AddButton({
        Text = "Delete",
        Confirm = true,
        Callback = function()
            local target = picker.Value
            if not target then
                report(false, "Select a config first")
                return
            end
            local ok, message = Library:DeleteConfig(target)
            report(ok, message, "Deleted " .. target)
            picker:SetValues(Library:ListConfigs())
        end,
    })
    return tab
end

function Library:CreateWindow(config)
    config = config or {}
    assert(not self.Unloaded, "Library was unloaded, load it again")
    assert(not windowInstance, "Only one window per library instance")
    local title = config.Title or "Looprix"
    self.ConfigFolder = config.ConfigFolder or "LooprixUI"

    if type(getgenv) == "function" then
        local registry = getgenv().__LooprixUI or {}
        getgenv().__LooprixUI = registry
        if registry[title] then
            pcall(registry[title])
        end
        self.RegistryKey = title
        registry[title] = function()
            self:Unload()
        end
    end

    local width = config.Width or 580
    local height = config.Height or 400
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)

    local gui = new("ScreenGui", {
        Name = HttpService:GenerateGUID(false),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 100000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = getHost(),
    })
    self.Gui = gui

    local scaleObject = new("UIScale")
    local main = new("Frame", {
        Size = UDim2.new(0, width, 0, height),
        Position = UDim2.new(0, math.max(8, math.floor((viewport.X - width) / 2)), 0, math.max(8, math.floor((viewport.Y - height) / 2))),
        BackgroundColor3 = "@Background",
        ClipsDescendants = true,
        Parent = gui,
    }, { corner(10), stroke(), scaleObject })

    local topbar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        Active = true,
        Parent = main,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Font = FONT_BOLD,
        TextSize = 13,
        Text = config.Subtitle and (title .. "  |  " .. config.Subtitle) or title,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = topbar,
    })
    local function control(text, offset)
        return new("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(1, offset, 0, 6),
            BackgroundColor3 = "@Element",
            Text = text,
            TextSize = 14,
            Font = FONT_BOLD,
            TextColor3 = "@TextDim",
            Parent = topbar,
        }, { corner(6) })
    end
    local minimize = control("-", -60)
    local close = control("X", -30)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, 36),
        BackgroundColor3 = "@Border",
        Parent = main,
    })

    local body = new("Frame", {
        Size = UDim2.new(1, 0, 1, -37),
        Position = UDim2.new(0, 0, 0, 37),
        BackgroundTransparency = 1,
        Parent = main,
    })
    local sidebar = new("ScrollingFrame", {
        Size = UDim2.new(0, 124, 1, 0),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
        Parent = body,
    }, { padding(10, 6, 8, 8), list(3) })
    new("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(0, 124, 0, 0),
        BackgroundColor3 = "@Border",
        Parent = body,
    })
    local pages = new("Frame", {
        Size = UDim2.new(1, -125, 1, 0),
        Position = UDim2.new(0, 125, 0, 0),
        BackgroundTransparency = 1,
        Parent = body,
    })
    local grip = new("TextButton", {
        Size = UDim2.new(0, 14, 0, 14),
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "//",
        TextSize = 9,
        TextColor3 = "@TextDim",
        ZIndex = 5,
        Parent = main,
    })

    local watermark = new("TextLabel", {
        Size = UDim2.new(0, 0, 0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        Position = UDim2.new(0, 12, 0, 62),
        BackgroundColor3 = "@Background",
        Font = FONT_MEDIUM,
        TextSize = 11,
        Text = title,
        Active = true,
        Visible = config.Watermark ~= false,
        Parent = gui,
    }, { corner(6), stroke(), padding(10, 10, 0, 0) })

    self.NotifyHolder = new("Frame", {
        Size = UDim2.new(0, 240, 1, -16),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 8),
        BackgroundTransparency = 1,
        Parent = gui,
    }, {
        new("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
        }),
    })

    local window = setmetatable({
        Main = main,
        Sidebar = sidebar,
        Pages = pages,
        Watermark = watermark,
        ScaleObject = scaleObject,
        Tabs = {},
        Width = width,
        Height = height,
        UserScale = 1,
        ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift,
        Minimized = false,
    }, Window)
    windowInstance = window
    window:SetScale(1)

    makeDraggable(topbar, main)
    makeDraggable(watermark, watermark)

    connect(grip.InputBegan, function(input)
        if not isPointer(input) or window.Minimized then
            return
        end
        local origin = input.Position
        local startWidth, startHeight = window.Width, window.Height
        beginDrag(input, function(position)
            local delta = (position - origin) / scaleObject.Scale
            window.Width = math.clamp(startWidth + delta.X, 480, 900)
            window.Height = math.clamp(startHeight + delta.Y, 280, 700)
            main.Size = UDim2.new(0, window.Width, 0, window.Height)
        end)
    end)

    connect(minimize.Activated, function()
        window.Minimized = not window.Minimized
        body.Visible = not window.Minimized
        grip.Visible = not window.Minimized
        minimize.Text = window.Minimized and "+" or "-"
        main.Size = UDim2.new(0, window.Width, 0, window.Minimized and 36 or window.Height)
    end)
    connect(close.Activated, function()
        window:SetVisible(false)
        self:Notify({ Title = title, Text = "Menu hidden. Press " .. keyName(window.ToggleKey) .. " to show it." })
    end)

    connect(UserInputService.InputBegan, function(input, processed)
        if processed or self.Options.UI_MenuKey or UserInputService:GetFocusedTextBox() then
            return
        end
        if matchesKey(input, window.ToggleKey) then
            window:Toggle()
        end
    end)

    if UserInputService.TouchEnabled then
        local mobile = new("TextButton", {
            Size = UDim2.new(0, 42, 0, 42),
            Position = UDim2.new(0, 12, 0.4, 0),
            BackgroundColor3 = "@Background",
            Font = FONT_BOLD,
            TextSize = 16,
            Text = title:sub(1, 1):upper(),
            Parent = gui,
        }, { corner(21), stroke("Accent", 0.4) })
        makeDraggable(mobile, mobile, function()
            window:Toggle()
        end)
    end

    local frames = 0
    local elapsed = 0
    connect(RunService.RenderStepped, function(delta)
        frames = frames + 1
        elapsed = elapsed + delta
        if elapsed < 0.5 then
            return
        end
        local text = string.format("%s  |  %d fps", title, math.floor(frames / elapsed + 0.5))
        local ok, ping = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and isFinite(ping) then
            text = text .. string.format("  |  %d ms", math.floor(ping + 0.5))
        end
        watermark.Text = text
        frames, elapsed = 0, 0
    end)

    return window
end

function Library:Notify(config)
    if self.Unloaded or not self.NotifyHolder then
        return
    end
    config = config or {}
    local duration = math.max(config.Duration or 3, 0.5)
    local colors = {
        Success = Color3.fromRGB(70, 220, 120),
        Warning = Color3.fromRGB(255, 205, 80),
        Error = Color3.fromRGB(255, 95, 110),
    }
    self.NotifyCount = (self.NotifyCount or 0) + 1
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self.NotifyCount,
        Parent = self.NotifyHolder,
    })
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(1, 16, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "@Surface",
        Parent = holder,
    }, { corner(8), stroke(), padding(10, 10, 8, 8), list(3) })
    local heading = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        Font = FONT_BOLD,
        Text = config.Title or "Notification",
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        Parent = card,
    })
    if colors[config.Type] then
        themed[heading] = nil
        heading.TextColor3 = colors[config.Type]
    end
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = config.Text or "",
        TextSize = 11,
        TextWrapped = true,
        TextColor3 = "@TextDim",
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 2,
        Parent = card,
    })
    local timer = new("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = "@Accent",
        LayoutOrder = 3,
        Parent = card,
    })
    tween(card, { Position = UDim2.new() }, 0.22)
    TweenService:Create(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
    task.delay(duration, function()
        if not holder.Parent then
            return
        end
        tween(card, { Position = UDim2.new(1, 16, 0, 0) }, 0.2)
        task.wait(0.22)
        holder:Destroy()
    end)
end

local function refreshTheme()
    for instance, properties in pairs(themed) do
        for property, key in pairs(properties) do
            instance[property] = Library.Theme[key]
        end
    end
end

function Library:SetThemeColor(key, color)
    if self.Theme[key] and typeof(color) == "Color3" then
        self.Theme[key] = color
        refreshTheme()
    end
end

function Library:SetTheme(theme)
    local source = type(theme) == "string" and self.Themes[theme] or theme
    if type(source) ~= "table" then
        return
    end
    for key, color in pairs(source) do
        if self.Theme[key] and typeof(color) == "Color3" then
            self.Theme[key] = color
        end
    end
    refreshTheme()
end

local function hasFileSystem()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        and type(isfolder) == "function" and type(makefolder) == "function"
end

local function cleanName(name)
    local cleaned = tostring(name or ""):gsub("[^%w _%-]", "")
    cleaned = cleaned:match("^%s*(.-)%s*$")
    if cleaned == "" then
        return nil
    end
    return cleaned
end

local function configPath(name)
    return Library.ConfigFolder .. "/" .. name .. ".json"
end

local function ensureFolder()
    if not isfolder(Library.ConfigFolder) then
        makefolder(Library.ConfigFolder)
    end
end

function Library:SaveConfig(name)
    name = cleanName(name)
    if not hasFileSystem() then
        return false, "File functions are not available"
    end
    if not name then
        return false, "Invalid config name"
    end
    local data = {}
    for flag, option in pairs(self.Options) do
        if not option.NoSave then
            data[flag] = option:Serialize()
        end
    end
    local ok, message = pcall(function()
        ensureFolder()
        writefile(configPath(name), HttpService:JSONEncode({ Version = 1, Data = data }))
    end)
    return ok, message
end

function Library:LoadConfig(name)
    name = cleanName(name)
    if not hasFileSystem() then
        return false, "File functions are not available"
    end
    if not name then
        return false, "Invalid config name"
    end
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(readfile(configPath(name)))
    end)
    if not ok or type(decoded) ~= "table" or decoded.Version ~= 1 or type(decoded.Data) ~= "table" then
        return false, "Config is missing or damaged"
    end
    local order = {}
    for flag in pairs(decoded.Data) do
        if self.Options[flag] then
            table.insert(order, flag)
        end
    end
    table.sort(order, function(a, b)
        local rankA = a == "UI_Theme" and 1 or (a == "UI_Accent" and 2 or 3)
        local rankB = b == "UI_Theme" and 1 or (b == "UI_Accent" and 2 or 3)
        if rankA ~= rankB then
            return rankA < rankB
        end
        return a < b
    end)
    for _, flag in ipairs(order) do
        local option = self.Options[flag]
        if not option.NoSave then
            local applied, message = pcall(option.Deserialize, option, decoded.Data[flag])
            if not applied then
                warn("[LooprixUI] failed to load " .. flag .. ": " .. tostring(message))
            end
            if flag == "UI_Theme" then
                task.wait()
            end
        end
    end
    return true
end

function Library:ListConfigs()
    local result = {}
    if type(listfiles) ~= "function" or not hasFileSystem() then
        return result
    end
    pcall(function()
        ensureFolder()
        for _, path in ipairs(listfiles(self.ConfigFolder)) do
            local name = path:match("([^/\\]+)%.json$")
            if name then
                table.insert(result, name)
            end
        end
    end)
    table.sort(result)
    return result
end

function Library:DeleteConfig(name)
    name = cleanName(name)
    if type(delfile) ~= "function" or not name then
        return false, "Cannot delete this config"
    end
    return pcall(delfile, configPath(name))
end

function Library:SetAutoload(name)
    name = cleanName(name)
    if not hasFileSystem() or not name then
        return false, "Cannot set autoload"
    end
    return pcall(function()
        ensureFolder()
        writefile(self.ConfigFolder .. "/autoload.txt", name)
    end)
end

function Library:LoadAutoload()
    if not hasFileSystem() then
        return false
    end
    local ok, name = pcall(function()
        local path = self.ConfigFolder .. "/autoload.txt"
        if isfile(path) then
            return readfile(path)
        end
        return nil
    end)
    if ok and name then
        return self:LoadConfig(name)
    end
    return false
end

function Library:OnUnload(callback)
    table.insert(unloadHooks, callback)
end

function Library:Unload()
    if self.Unloaded then
        return
    end
    self.Unloaded = true
    endDrag()
    for _, option in pairs(self.Options) do
        if option.Type == "Toggle" and option.Value then
            option.Value = false
            safeCall(option.Callback, false)
        elseif option.Type == "Keybind" and option.Active then
            option.Active = false
            safeCall(option.Callback, false)
        end
    end
    for _, hook in ipairs(unloadHooks) do
        safeCall(hook)
    end
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
    table.clear(connections)
    if self.Gui then
        self.Gui:Destroy()
    end
    table.clear(themed)
    if type(getgenv) == "function" and self.RegistryKey and getgenv().__LooprixUI then
        getgenv().__LooprixUI[self.RegistryKey] = nil
    end
end

return Library
