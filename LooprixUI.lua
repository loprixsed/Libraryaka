local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local Library = {
	Version = "2.1.0",
	Name = "LooprixUI",
	Flags = {},
	Options = {},
	Themes = {
		Obsidian = {
			Background = Color3.fromRGB(12, 12, 16),
			Surface = Color3.fromRGB(20, 20, 26),
			SurfaceAlt = Color3.fromRGB(28, 28, 36),
			Border = Color3.fromRGB(40, 40, 52),
			Text = Color3.fromRGB(235, 236, 242),
			TextDim = Color3.fromRGB(135, 139, 156),
			Accent = Color3.fromRGB(123, 92, 255),
			AccentText = Color3.fromRGB(255, 255, 255),
			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
		},
		Midnight = {
			Background = Color3.fromRGB(9, 13, 22),
			Surface = Color3.fromRGB(15, 21, 34),
			SurfaceAlt = Color3.fromRGB(22, 30, 48),
			Border = Color3.fromRGB(36, 49, 76),
			Text = Color3.fromRGB(226, 234, 248),
			TextDim = Color3.fromRGB(126, 142, 172),
			Accent = Color3.fromRGB(56, 189, 248),
			AccentText = Color3.fromRGB(9, 13, 22),
			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
		},
		Crimson = {
			Background = Color3.fromRGB(15, 10, 12),
			Surface = Color3.fromRGB(24, 16, 20),
			SurfaceAlt = Color3.fromRGB(34, 22, 27),
			Border = Color3.fromRGB(58, 34, 42),
			Text = Color3.fromRGB(242, 232, 236),
			TextDim = Color3.fromRGB(154, 128, 138),
			Accent = Color3.fromRGB(244, 63, 94),
			AccentText = Color3.fromRGB(255, 255, 255),
			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(251, 113, 133),
		},
		Emerald = {
			Background = Color3.fromRGB(9, 16, 14),
			Surface = Color3.fromRGB(15, 25, 22),
			SurfaceAlt = Color3.fromRGB(22, 36, 31),
			Border = Color3.fromRGB(36, 60, 52),
			Text = Color3.fromRGB(228, 244, 238),
			TextDim = Color3.fromRGB(124, 158, 146),
			Accent = Color3.fromRGB(16, 185, 129),
			AccentText = Color3.fromRGB(9, 16, 14),
			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
		},
	},
	ConfigFolder = "LooprixUI_Configs",
	ConfigFile = "default.json",
	_connections = {},
	_themeBindings = {},
	_activeTheme = "Obsidian",
	_palette = {},
	_rootGui = nil,
	_toastGui = nil,
	_toastHolder = nil,
	_unloadCallbacks = {},
	_dragOwner = nil,
}

for k, v in pairs(Library.Themes.Obsidian) do
	Library._palette[k] = v
end

local function connect(signal, fn)
	local conn = signal:Connect(fn)
	table.insert(Library._connections, conn)
	return conn
end

local function tween(obj, duration, props, style, dir)
	local info = TweenInfo.new(
		duration or 0.18,
		style or Enum.EasingStyle.Quart,
		dir or Enum.EasingDirection.Out
	)
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local function create(className, props, parent)
	local inst = Instance.new(className)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			inst.AutoLocalize = false
		end
	elseif inst:IsA("LayerCollector") then
		inst.AutoLocalize = false
	end
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function bindTheme(inst, prop, token)
	table.insert(Library._themeBindings, {
		inst = inst,
		prop = prop,
		token = token,
	})
	pcall(function()
		inst[prop] = Library._palette[token]
	end)
end

local function corner(parent, radius)
	return create("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
	}, parent)
end

local function stroke(parent, token, thickness, transparency)
	local s = create("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0.65,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	bindTheme(s, "Color", token or "Border")
	return s
end

local function padding(parent, top, bottom, left, right)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
	}, parent)
end

local function listLayout(parent, pad, dir, hAlign, vAlign)
	return create("UIListLayout", {
		Padding = UDim.new(0, pad or 6),
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, parent)
end

local function getHostGui()
	local host
	if gethui then
		pcall(function()
			host = gethui()
		end)
	end
	if typeof(host) == "Instance" then
		return host
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	return playerGui
end

local function attachGui(gui)
	local host = getHostGui()
	if syn and syn.protect_gui then
		pcall(function()
			syn.protect_gui(gui)
		end)
	end
	gui.Parent = host or LocalPlayer:WaitForChild("PlayerGui")
end

local function colorToHex(c)
	return string.format(
		"#%02X%02X%02X",
		math.clamp(math.round(c.R * 255), 0, 255),
		math.clamp(math.round(c.G * 255), 0, 255),
		math.clamp(math.round(c.B * 255), 0, 255)
	)
end

local function hexToColor(hex)
	if type(hex) ~= "string" then
		return nil
	end
	local clean = hex:gsub("^%s*#?", ""):gsub("%s*$", "")
	if #clean == 3 then
		clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
	end
	if not clean:match("^%x%x%x%x%x%x$") then
		return nil
	end
	local r = tonumber(clean:sub(1, 2), 16)
	local g = tonumber(clean:sub(3, 4), 16)
	local b = tonumber(clean:sub(5, 6), 16)
	return Color3.fromRGB(r, g, b)
end

local function serializeValue(val)
	local t = typeof(val)
	if t == "Color3" then
		return {__type = "Color3", hex = colorToHex(val)}
	elseif t == "EnumItem" then
		return {__type = "EnumItem", enum = tostring(val.EnumType), name = val.Name}
	elseif type(val) == "table" then
		local out = {}
		for k, v in pairs(val) do
			out[tostring(k)] = serializeValue(v)
		end
		return out
	end
	return val
end

local function deserializeValue(val)
	if type(val) == "table" then
		if val.__type == "Color3" and type(val.hex) == "string" then
			return hexToColor(val.hex) or Color3.new(1, 1, 1)
		elseif val.__type == "EnumItem" and type(val.enum) == "string" and type(val.name) == "string" then
			local ok, enumObj = pcall(function()
				return Enum[val.enum][val.name]
			end)
			if ok and enumObj then
				return enumObj
			end
		end
		local out = {}
		for k, v in pairs(val) do
			out[k] = deserializeValue(v)
		end
		return out
	end
	return val
end

local function resolveSource(source)
	if type(source) == "function" then
		local ok, res = pcall(source)
		if ok then
			return res
		end
		return nil
	elseif type(source) == "string" and source:match("^https?://") then
		if game.HttpGet then
			local ok, body = pcall(function()
				return game:HttpGet(source)
			end)
			if ok and type(body) == "string" then
				return body
			end
		end
		return nil
	end
	return source
end

function Library:Execute(source, ...)
	local args = {...}
	local code = resolveSource(source)
	if type(code) == "function" then
		local ok, res = pcall(code, table.unpack(args))
		return ok, res
	end
	if type(code) ~= "string" or code == "" then
		return false, "Invalid script source"
	end
	local loader = loadstring or load
	if not loader then
		return false, "loadstring unavailable"
	end
	local fn, compileErr = loader(code)
	if not fn then
		return false, tostring(compileErr)
	end
	local ok, runtimeErr = pcall(fn, table.unpack(args))
	return ok, runtimeErr
end

function Library:ExecuteAsync(source, opts, ...)
	opts = opts or {}
	local args = {...}
	task.spawn(function()
		local ok, res = self:Execute(source, table.unpack(args))
		if ok then
			if opts.SuccessNotify ~= false then
				self:Notify({
					Title = opts.Title or "Script Loaded",
					Content = opts.SuccessText or "Executed successfully.",
					Type = "Success",
					Duration = opts.Duration or 3,
				})
			end
			if opts.OnSuccess then
				pcall(opts.OnSuccess, res)
			end
		else
			if opts.ErrorNotify ~= false then
				self:Notify({
					Title = opts.Title or "Load Error",
					Content = tostring(res),
					Type = "Error",
					Duration = opts.Duration or 4.5,
				})
			end
			if opts.OnError then
				pcall(opts.OnError, res)
			end
		end
	end)
end

function Library:SetTheme(themeName)
	local theme = self.Themes[themeName]
	if not theme then
		return
	end
	self._activeTheme = themeName
	for k, v in pairs(theme) do
		self._palette[k] = v
	end
	for i = #self._themeBindings, 1, -1 do
		local entry = self._themeBindings[i]
		if entry.inst and entry.inst.Parent then
			pcall(function()
				entry.inst[entry.prop] = self._palette[entry.token]
			end)
		else
			table.remove(self._themeBindings, i)
		end
	end
end

function Library:SetAccent(color)
	if typeof(color) ~= "Color3" then
		return
	end
	self._palette.Accent = color
	for i = #self._themeBindings, 1, -1 do
		local entry = self._themeBindings[i]
		if entry.inst and entry.inst.Parent then
			if entry.token == "Accent" then
				pcall(function()
					entry.inst[entry.prop] = color
				end)
			end
		else
			table.remove(self._themeBindings, i)
		end
	end
end

function Library:SaveConfig(fileName)
	if not writefile then
		return false
	end
	local path = (self.ConfigFolder and self.ConfigFolder ~= "" and (self.ConfigFolder .. "/") or "") .. (fileName or self.ConfigFile)
	if makefolder and isfolder and self.ConfigFolder and self.ConfigFolder ~= "" then
		pcall(function()
			if not isfolder(self.ConfigFolder) then
				makefolder(self.ConfigFolder)
			end
		end)
	end
	local payload = {
		theme = self._activeTheme,
		accent = colorToHex(self._palette.Accent),
		flags = {},
	}
	for k, opt in pairs(self.Options) do
		if opt.Save ~= false and opt.Get then
			payload.flags[k] = serializeValue(opt:Get())
		end
	end
	local ok = pcall(function()
		writefile(path, HttpService:JSONEncode(payload))
	end)
	return ok
end

function Library:LoadConfig(fileName)
	if not (isfile and readfile) then
		return false
	end
	local path = (self.ConfigFolder and self.ConfigFolder ~= "" and (self.ConfigFolder .. "/") or "") .. (fileName or self.ConfigFile)
	local ok, raw = pcall(function()
		if isfile(path) then
			return readfile(path)
		end
		return nil
	end)
	if not ok or type(raw) ~= "string" then
		return false
	end
	local okDecode, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okDecode or type(data) ~= "table" then
		return false
	end
	if type(data.theme) == "string" and self.Themes[data.theme] then
		self:SetTheme(data.theme)
	end
	if type(data.accent) == "string" then
		local c = hexToColor(data.accent)
		if c then
			self:SetAccent(c)
		end
	end
	if type(data.flags) == "table" then
		for k, rawVal in pairs(data.flags) do
			local opt = self.Options[k]
			if opt and opt.Set then
				pcall(function()
					opt:Set(deserializeValue(rawVal))
				end)
			end
		end
	end
	return true
end

function Library:Notify(opts)
	opts = opts or {}
	local title = tostring(opts.Title or "Notification")
	local content = tostring(opts.Content or "")
	local duration = tonumber(opts.Duration) or 3.5
	local kind = opts.Type or "Info"

	if not (self._toastGui and self._toastGui.Parent) then
		self._toastGui = create("ScreenGui", {
			Name = "LooprixUI_Toasts",
			ResetOnSpawn = false,
			DisplayOrder = 1000000,
			IgnoreGuiInset = true,
		})
		attachGui(self._toastGui)
		self._toastHolder = create("Frame", {
			Size = UDim2.new(0, 300, 1, -24),
			Position = UDim2.new(1, -316, 0, 12),
			BackgroundTransparency = 1,
		}, self._toastGui)
		listLayout(self._toastHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	end

	local accentToken = "Accent"
	if kind == "Success" then
		accentToken = "Success"
	elseif kind == "Warning" then
		accentToken = "Warning"
	elseif kind == "Error" or kind == "Danger" then
		accentToken = "Danger"
	end

	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.08,
		ClipsDescendants = true,
	}, self._toastHolder)
	bindTheme(card, "BackgroundColor3", "Surface")
	corner(card, 10)
	stroke(card, accentToken, 1, 0.35)

	local bar = create("Frame", {
		Size = UDim2.new(0, 4, 1, 0),
	}, card)
	bindTheme(bar, "BackgroundColor3", accentToken)

	local body = create("Frame", {
		Size = UDim2.new(1, -16, 0, 0),
		Position = UDim2.new(0, 12, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, card)
	padding(body, 9, 9, 0, 0)
	listLayout(body, 2)

	local titleLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, body)
	bindTheme(titleLbl, "TextColor3", "Text")

	if content ~= "" then
		local descLbl = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = content,
			TextSize = 12,
			Font = Enum.Font.Gotham,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, body)
		bindTheme(descLbl, "TextColor3", "TextDim")
	end

	local scale = create("UIScale", {Scale = 0.92}, card)
	tween(scale, 0.22, {Scale = 1}, Enum.EasingStyle.Back)

	task.delay(duration, function()
		if not (card and card.Parent) then
			return
		end
		tween(scale, 0.2, {Scale = 0.88}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = tween(card, 0.22, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tw.Completed:Wait()
		if card and card.Parent then
			card:Destroy()
		end
	end)
end

function Library:OnUnload(fn)
	table.insert(self._unloadCallbacks, fn)
end

function Library:Destroy()
	for _, fn in ipairs(self._unloadCallbacks) do
		pcall(fn)
	end
	self._unloadCallbacks = {}
	for _, conn in ipairs(self._connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	self._connections = {}
	if self._rootGui and self._rootGui.Parent then
		pcall(function()
			self._rootGui:Destroy()
		end)
	end
	if self._toastGui and self._toastGui.Parent then
		pcall(function()
			self._toastGui:Destroy()
		end)
	end
	self._rootGui = nil
	self._toastGui = nil
end

local function makeDraggable(frame, handle, onDragEnd)
	local dragging = false
	local dragInput = nil
	local startPos = Vector2.zero
	local frameStart = Vector2.zero

	handle.Active = true
	connect(handle.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if Library._dragOwner and Library._dragOwner ~= input then
			return
		end
		Library._dragOwner = input
		dragging = true
		dragInput = input
		startPos = Vector2.new(input.Position.X, input.Position.Y)
		frameStart = Vector2.new(frame.AbsolutePosition.X, frame.AbsolutePosition.Y)
	end)

	connect(UserInputService.InputChanged, function(input)
		if not dragging or input ~= dragInput then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - startPos
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
		local sz = frame.AbsoluteSize
		local nx = math.clamp(frameStart.X + delta.X, 6, math.max(6, vp.X - sz.X - 6))
		local ny = math.clamp(frameStart.Y + delta.Y, 6, math.max(6, vp.Y - sz.Y - 6))
		frame.Position = UDim2.fromOffset(nx, ny)
	end)

	connect(UserInputService.InputEnded, function(input)
		if input == dragInput then
			dragging = false
			dragInput = nil
			if Library._dragOwner == input then
				Library._dragOwner = nil
			end
			if onDragEnd then
				onDragEnd()
			end
		end
	end)
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local title = tostring(opts.Title or "Looprix Library")
	local subtitle = tostring(opts.Subtitle or "v2.1")
	local size = opts.Size or UDim2.fromOffset(640, 440)
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
	local configKey = opts.ConfigKey or "LooprixConfig"

	if opts.Theme and self.Themes[opts.Theme] then
		self:SetTheme(opts.Theme)
	end

	local gui = create("ScreenGui", {
		Name = "LooprixUI_Window",
		ResetOnSpawn = false,
		DisplayOrder = 999990,
		IgnoreGuiInset = true,
	})
	attachGui(gui)
	self._rootGui = gui

	local main = create("Frame", {
		Name = "Main",
		Size = size,
		Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
		BackgroundTransparency = 0.04,
		ClipsDescendants = true,
	}, gui)
	bindTheme(main, "BackgroundColor3", "Background")
	corner(main, 12)
	stroke(main, "Border", 1, 0.2)

	local uiScale = create("UIScale", {Scale = 1}, main)

	local popupLayer = create("Frame", {
		Name = "PopupLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 80,
		Visible = false,
	}, main)

	local topBar = create("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 0.25,
	}, main)
	bindTheme(topBar, "BackgroundColor3", "Surface")

	local topDivider = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
	}, topBar)
	bindTheme(topDivider, "BackgroundColor3", "Border")

	local accentPip = create("Frame", {
		Size = UDim2.fromOffset(4, 22),
		Position = UDim2.new(0, 14, 0.5, -11),
	}, topBar)
	bindTheme(accentPip, "BackgroundColor3", "Accent")
	corner(accentPip, 2)

	local titleLbl = create("TextLabel", {
		Size = UDim2.new(0, 260, 0, 20),
		Position = UDim2.new(0, 26, 0, 7),
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, topBar)
	bindTheme(titleLbl, "TextColor3", "Text")

	local subLbl = create("TextLabel", {
		Size = UDim2.new(0, 260, 0, 14),
		Position = UDim2.new(0, 26, 0, 27),
		BackgroundTransparency = 1,
		Text = subtitle,
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, topBar)
	bindTheme(subLbl, "TextColor3", "TextDim")

	local controls = create("Frame", {
		Size = UDim2.new(0, 100, 0, 28),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		BackgroundTransparency = 1,
	}, topBar)
	listLayout(controls, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local minBtn = create("TextButton", {
		Size = UDim2.fromOffset(28, 28),
		Text = "—",
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	}, controls)
	bindTheme(minBtn, "BackgroundColor3", "SurfaceAlt")
	bindTheme(minBtn, "TextColor3", "Text")
	corner(minBtn, 6)
	stroke(minBtn, "Border", 1, 0.4)

	local closeBtn = create("TextButton", {
		Size = UDim2.fromOffset(28, 28),
		Text = "×",
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	}, controls)
	bindTheme(closeBtn, "BackgroundColor3", "SurfaceAlt")
	bindTheme(closeBtn, "TextColor3", "Danger")
	corner(closeBtn, 6)
	stroke(closeBtn, "Border", 1, 0.4)

	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -48),
		Position = UDim2.new(0, 0, 0, 48),
		BackgroundTransparency = 1,
	}, main)

	local sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 168, 1, 0),
		BackgroundTransparency = 0.35,
	}, body)
	bindTheme(sidebar, "BackgroundColor3", "Surface")

	local sideDivider = create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, -1, 0, 0),
	}, sidebar)
	bindTheme(sideDivider, "BackgroundColor3", "Border")

	local tabSearchBox = create("TextBox", {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.new(0, 8, 0, 10),
		BackgroundTransparency = 0.15,
		PlaceholderText = "Search tabs...",
		Text = "",
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, sidebar)
	bindTheme(tabSearchBox, "BackgroundColor3", "SurfaceAlt")
	bindTheme(tabSearchBox, "TextColor3", "Text")
	bindTheme(tabSearchBox, "PlaceholderColor3", "TextDim")
	corner(tabSearchBox, 7)
	padding(tabSearchBox, 0, 0, 8, 8)
	stroke(tabSearchBox, "Border", 1, 0.5)

	local tabList = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -50),
		Position = UDim2.new(0, 0, 0, 48),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	bindTheme(tabList, "ScrollBarImageColor3", "Accent")
	padding(tabList, 2, 8, 8, 8)
	listLayout(tabList, 4)

	local contentArea = create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -168, 1, 0),
		Position = UDim2.new(0, 168, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, body)

	local mobileToggle = create("TextButton", {
		Name = "MobileToggle",
		Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 16, 0.5, -23),
		Text = title:sub(1, 2):upper(),
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Visible = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
	}, gui)
	bindTheme(mobileToggle, "BackgroundColor3", "Surface")
	bindTheme(mobileToggle, "TextColor3", "Accent")
	corner(mobileToggle, 12)
	stroke(mobileToggle, "Accent", 1.5, 0.35)
	makeDraggable(mobileToggle, mobileToggle)

	local minimized = false
	local fullSize = size
	local visibleState = true

	local function setVisible(state)
		visibleState = state
		main.Visible = state
		if popupLayer then
			popupLayer.Visible = false
			for _, c in ipairs(popupLayer:GetChildren()) do
				c:Destroy()
			end
		end
	end

	connect(minBtn.MouseButton1Click, function()
		minimized = not minimized
		if minimized then
			fullSize = main.Size
			body.Visible = false
			tween(main, 0.22, {Size = UDim2.new(0, fullSize.X.Offset, 0, 48)})
			minBtn.Text = "+"
		else
			tween(main, 0.22, {Size = fullSize})
			task.delay(0.1, function()
				if not minimized and main.Parent then
					body.Visible = true
				end
			end)
			minBtn.Text = "—"
		end
	end)

	connect(closeBtn.MouseButton1Click, function()
		setVisible(false)
	end)

	connect(mobileToggle.MouseButton1Click, function()
		setVisible(not visibleState)
	end)

	connect(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == toggleKey then
			setVisible(not visibleState)
		end
	end)

	makeDraggable(main, topBar)

	local Window = {
		Tabs = {},
		ActiveTab = nil,
		Gui = gui,
		Main = main,
		Scale = uiScale,
		PopupLayer = popupLayer,
		ConfigKey = configKey,
	}

	function Window:SetScale(val)
		uiScale.Scale = math.clamp(tonumber(val) or 1, 0.65, 1.35)
	end

	local function openPopup(anchorObj, buildFn)
		popupLayer.Visible = true
		for _, child in ipairs(popupLayer:GetChildren()) do
			child:Destroy()
		end
		local backdrop = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			Text = "",
			AutoButtonColor = false,
		}, popupLayer)
		local card = create("Frame", {
			Size = UDim2.fromOffset(300, 320),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 0.02,
		}, popupLayer)
		bindTheme(card, "BackgroundColor3", "Surface")
		corner(card, 10)
		stroke(card, "Accent", 1, 0.35)
		local function close()
			if popupLayer then
				for _, child in ipairs(popupLayer:GetChildren()) do
					child:Destroy()
				end
				popupLayer.Visible = false
			end
		end
		connect(backdrop.MouseButton1Click, close)
		buildFn(card, close)
	end

	local tabButtons = {}
	connect(tabSearchBox:GetPropertyChangedSignal("Text"), function()
		local q = tabSearchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
		for _, entry in ipairs(tabButtons) do
			entry.btn.Visible = (q == "" or entry.name:lower():find(q, 1, true) ~= nil)
		end
	end)

	function Window:CreateTab(tabOpts)
		if type(tabOpts) == "string" then
			tabOpts = {Name = tabOpts}
		end
		tabOpts = tabOpts or {}
		local tabName = tostring(tabOpts.Name or "Tab")

		local tabBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			Text = tabName,
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
		}, tabList)
		bindTheme(tabBtn, "TextColor3", "TextDim")
		corner(tabBtn, 7)
		padding(tabBtn, 0, 0, 10, 10)

		local indicator = create("Frame", {
			Size = UDim2.fromOffset(3, 16),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, -8, 0.5, 0),
			Visible = false,
		}, tabBtn)
		bindTheme(indicator, "BackgroundColor3", "Accent")
		corner(indicator, 2)

		local page = create("ScrollingFrame", {
			Name = tabName .. "_Page",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, contentArea)
		bindTheme(page, "ScrollBarImageColor3", "Accent")
		padding(page, 12, 14, 12, 12)
		listLayout(page, 10)

		local Tab = {
			Name = tabName,
			Button = tabBtn,
			Page = page,
		}

		local function selectTab()
			for _, t in ipairs(self.Tabs) do
				t.Page.Visible = false
				t.Button.BackgroundTransparency = 1
				t.Button.Font = Enum.Font.GothamMedium
				bindTheme(t.Button, "TextColor3", "TextDim")
				local ind = t.Button:FindFirstChildOfClass("Frame")
				if ind then
					ind.Visible = false
				end
			end
			page.Visible = true
			tabBtn.Font = Enum.Font.GothamBold
			bindTheme(tabBtn, "BackgroundColor3", "SurfaceAlt")
			tween(tabBtn, 0.16, {BackgroundTransparency = 0.15})
			bindTheme(tabBtn, "TextColor3", "Text")
			indicator.Visible = true
			self.ActiveTab = Tab
		end

		connect(tabBtn.MouseButton1Click, selectTab)
		table.insert(self.Tabs, Tab)
		table.insert(tabButtons, {name = tabName, btn = tabBtn})

		if #self.Tabs == 1 then
			selectTab()
		end

		function Tab:CreateSection(sectionTitle)
			local container = create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 0.35,
			}, page)
			bindTheme(container, "BackgroundColor3", "Surface")
			corner(container, 9)
			stroke(container, "Border", 1, 0.55)
			padding(container, 10, 10, 10, 10)
			listLayout(container, 7)

			local header = create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Text = tostring(sectionTitle or "Section"):upper(),
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, container)
			bindTheme(header, "TextColor3", "Accent")

			local Section = {
				Frame = container,
			}

			local function registerFlag(flag, api)
				if flag then
					Library.Flags[flag] = api:Get()
					Library.Options[flag] = api
				end
			end

			function Section:AddLabel(text)
				local lbl = create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = tostring(text or ""),
					TextSize = 12,
					Font = Enum.Font.Gotham,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, container)
				bindTheme(lbl, "TextColor3", "TextDim")
				return {
					Set = function(_, newText)
						lbl.Text = tostring(newText or "")
					end,
				}
			end

			function Section:AddButton(opts)
				opts = opts or {}
				local btn = create("TextButton", {
					Size = UDim2.new(1, 0, 0, 34),
					Text = tostring(opts.Name or "Button"),
					TextSize = 13,
					Font = Enum.Font.GothamSemibold,
					AutoButtonColor = false,
				}, container)
				bindTheme(btn, "BackgroundColor3", "SurfaceAlt")
				bindTheme(btn, "TextColor3", "Text")
				corner(btn, 7)
				stroke(btn, "Border", 1, 0.45)

				connect(btn.MouseEnter, function()
					tween(btn, 0.14, {BackgroundTransparency = 0.25})
				end)
				connect(btn.MouseLeave, function()
					tween(btn, 0.14, {BackgroundTransparency = 0})
				end)
				connect(btn.MouseButton1Click, function()
					tween(btn, 0.08, {BackgroundTransparency = 0.45})
					task.delay(0.08, function()
						if btn and btn.Parent then
							tween(btn, 0.14, {BackgroundTransparency = 0})
						end
					end)
					if opts.Source or opts.Url then
						Library:ExecuteAsync(opts.Source or opts.Url, {
							Title = opts.Name or "Script",
							SuccessText = opts.SuccessText,
						})
					end
					if opts.Callback then
						task.spawn(opts.Callback)
					end
				end)
				return btn
			end

			function Section:AddScriptLoader(opts)
				opts = opts or {}
				local currentUrl = tostring(opts.DefaultUrl or opts.Url or "")
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 74),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)
				padding(row, 8, 8, 8, 8)

				local box = create("TextBox", {
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 0.15,
					Text = currentUrl,
					PlaceholderText = tostring(opts.Placeholder or "Paste loadstring URL or Lua code..."),
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
				}, row)
				bindTheme(box, "BackgroundColor3", "Background")
				bindTheme(box, "TextColor3", "Text")
				bindTheme(box, "PlaceholderColor3", "TextDim")
				corner(box, 6)
				padding(box, 0, 0, 8, 8)

				local runBtn = create("TextButton", {
					Size = UDim2.new(1, 0, 0, 26),
					Position = UDim2.new(0, 0, 1, -26),
					Text = tostring(opts.ButtonText or "Execute"),
					TextSize = 12,
					Font = Enum.Font.GothamBold,
					AutoButtonColor = false,
				}, row)
				bindTheme(runBtn, "BackgroundColor3", "Accent")
				bindTheme(runBtn, "TextColor3", "AccentText")
				corner(runBtn, 6)

				connect(box.FocusLost, function()
					currentUrl = box.Text
				end)

				connect(runBtn.MouseButton1Click, function()
					local src = box.Text ~= "" and box.Text or currentUrl
					Library:ExecuteAsync(src, {
						Title = opts.Name or "Loader",
						SuccessText = opts.SuccessText or "Loaded.",
					})
					if opts.Callback then
						task.spawn(opts.Callback, src)
					end
				end)

				return {
					SetSource = function(_, src)
						currentUrl = tostring(src or "")
						box.Text = currentUrl
					end,
					GetSource = function()
						return box.Text
					end,
				}
			end

			function Section:AddToggle(opts)
				opts = opts or {}
				local state = opts.Default == true
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 36),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(1, -68, 1, 0),
					Position = UDim2.new(0, 10, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Toggle"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local pill = create("Frame", {
					Size = UDim2.fromOffset(42, 22),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
				}, row)
				corner(pill, 11)

				local knob = create("Frame", {
					Size = UDim2.fromOffset(16, 16),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 3, 0.5, 0),
				}, pill)
				bindTheme(knob, "BackgroundColor3", "Text")
				corner(knob, 8)

				local function paint(instant)
					local d = instant and 0 or 0.16
					if state then
						bindTheme(pill, "BackgroundColor3", "Accent")
						tween(knob, d, {Position = UDim2.new(1, -19, 0.5, 0)})
					else
						bindTheme(pill, "BackgroundColor3", "Border")
						tween(knob, d, {Position = UDim2.new(0, 3, 0.5, 0)})
					end
				end
				paint(true)

				local hit = create("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
				}, row)

				local api = {
					Save = opts.Save,
					Get = function()
						return state
					end,
					Set = function(_, v)
						state = v == true
						paint(false)
						if opts.Flag then
							Library.Flags[opts.Flag] = state
						end
						if state and (opts.Source or opts.Url) then
							Library:ExecuteAsync(opts.Source or opts.Url, {
								Title = opts.Name or "Script",
								SuccessText = opts.SuccessText,
							})
						end
						if opts.Callback then
							task.spawn(opts.Callback, state)
						end
					end,
				}

				connect(hit.MouseButton1Click, function()
					api:Set(not state)
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			function Section:AddSlider(opts)
				opts = opts or {}
				local minVal = tonumber(opts.Min) or 0
				local maxVal = tonumber(opts.Max) or 100
				local step = tonumber(opts.Step) or 1
				local suffix = tostring(opts.Suffix or "")
				local val = math.clamp(tonumber(opts.Default) or minVal, minVal, maxVal)

				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 50),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(1, -90, 0, 20),
					Position = UDim2.new(0, 10, 0, 4),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Slider"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local box = create("TextBox", {
					Size = UDim2.fromOffset(72, 20),
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 4),
					BackgroundTransparency = 0.2,
					Text = tostring(val) .. suffix,
					TextSize = 12,
					Font = Enum.Font.GothamBold,
					ClearTextOnFocus = true,
				}, row)
				bindTheme(box, "BackgroundColor3", "Background")
				bindTheme(box, "TextColor3", "Accent")
				corner(box, 5)

				local track = create("Frame", {
					Size = UDim2.new(1, -20, 0, 6),
					Position = UDim2.new(0, 10, 0, 34),
				}, row)
				bindTheme(track, "BackgroundColor3", "Border")
				corner(track, 3)

				local fill = create("Frame", {
					Size = UDim2.new(0, 0, 1, 0),
				}, track)
				bindTheme(fill, "BackgroundColor3", "Accent")
				corner(fill, 3)

				local thumb = create("Frame", {
					Size = UDim2.fromOffset(14, 14),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
				}, track)
				bindTheme(thumb, "BackgroundColor3", "Text")
				corner(thumb, 7)
				stroke(thumb, "Accent", 2, 0)

				local function roundStep(n)
					local snapped = math.floor((n / step) + 0.5) * step
					return math.clamp(math.round(snapped * 1000) / 1000, minVal, maxVal)
				end

				local api = {
					Save = opts.Save,
					Get = function()
						return val
					end,
					Set = function(_, v)
						val = roundStep(tonumber(v) or minVal)
						local pct = (val - minVal) / math.max(maxVal - minVal, 1e-6)
						fill.Size = UDim2.new(pct, 0, 1, 0)
						thumb.Position = UDim2.new(pct, 0, 0.5, 0)
						box.Text = tostring(val) .. suffix
						if opts.Flag then
							Library.Flags[opts.Flag] = val
						end
						if opts.Callback then
							task.spawn(opts.Callback, val)
						end
					end,
				}
				api:Set(val)

				local sliding = false
				local activeInput = nil

				local function updateFromX(x)
					local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					api:Set(minVal + (maxVal - minVal) * pct)
				end

				local hit = create("TextButton", {
					Size = UDim2.new(1, -16, 0, 24),
					Position = UDim2.new(0, 8, 0, 24),
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
				}, row)

				connect(hit.InputBegan, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						sliding = true
						activeInput = input
						updateFromX(input.Position.X)
					end
				end)
				connect(UserInputService.InputChanged, function(input)
					if sliding and input == activeInput then
						updateFromX(input.Position.X)
					end
				end)
				connect(UserInputService.InputEnded, function(input)
					if input == activeInput then
						sliding = false
						activeInput = nil
					end
				end)
				connect(box.FocusLost, function()
					local num = tonumber((box.Text:gsub("[^%d%.%-]", "")))
					if num then
						api:Set(num)
					else
						box.Text = tostring(val) .. suffix
					end
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			function Section:AddInput(opts)
				opts = opts or {}
				local val = tostring(opts.Default or "")
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(0.45, -10, 1, 0),
					Position = UDim2.new(0, 10, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Input"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local box = create("TextBox", {
					Size = UDim2.new(0.55, -14, 0, 26),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					BackgroundTransparency = 0.15,
					Text = val,
					PlaceholderText = tostring(opts.Placeholder or "Enter..."),
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					ClearTextOnFocus = false,
				}, row)
				bindTheme(box, "BackgroundColor3", "Background")
				bindTheme(box, "TextColor3", "Text")
				bindTheme(box, "PlaceholderColor3", "TextDim")
				corner(box, 6)
				padding(box, 0, 0, 8, 8)

				local api = {
					Save = opts.Save,
					Get = function()
						return val
					end,
					Set = function(_, v)
						val = tostring(v or "")
						box.Text = val
						if opts.Flag then
							Library.Flags[opts.Flag] = val
						end
						if opts.Callback then
							task.spawn(opts.Callback, val)
						end
					end,
				}

				connect(box.FocusLost, function(enterPressed)
					val = box.Text
					if opts.Flag then
						Library.Flags[opts.Flag] = val
					end
					if opts.Callback then
						task.spawn(opts.Callback, val, enterPressed)
					end
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			function Section:AddKeybind(opts)
				opts = opts or {}
				local key = opts.Default or Enum.KeyCode.Unknown
				local listening = false

				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 36),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(1, -116, 1, 0),
					Position = UDim2.new(0, 10, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Keybind"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local btn = create("TextButton", {
					Size = UDim2.fromOffset(96, 24),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Text = key == Enum.KeyCode.Unknown and "None" or key.Name,
					TextSize = 12,
					Font = Enum.Font.GothamBold,
					AutoButtonColor = false,
				}, row)
				bindTheme(btn, "BackgroundColor3", "Background")
				bindTheme(btn, "TextColor3", "Accent")
				corner(btn, 6)
				stroke(btn, "Border", 1, 0.45)

				local api = {
					Save = opts.Save,
					Get = function()
						return key
					end,
					Set = function(_, newKey)
						key = typeof(newKey) == "EnumItem" and newKey or Enum.KeyCode.Unknown
						btn.Text = key == Enum.KeyCode.Unknown and "None" or key.Name
						if opts.Flag then
							Library.Flags[opts.Flag] = key
						end
					end,
				}

				connect(btn.MouseButton1Click, function()
					if listening then
						return
					end
					listening = true
					btn.Text = "..."
				end)

				connect(UserInputService.InputBegan, function(input, gameProcessed)
					if listening then
						if input.UserInputType == Enum.UserInputType.Keyboard then
							listening = false
							local chosen = input.KeyCode == Enum.KeyCode.Backspace and Enum.KeyCode.Unknown or input.KeyCode
							api:Set(chosen)
						end
						return
					end
					if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
						if opts.Source or opts.Url then
							Library:ExecuteAsync(opts.Source or opts.Url, {
								Title = opts.Name or "Script",
								SuccessText = opts.SuccessText,
							})
						end
						if opts.Callback then
							task.spawn(opts.Callback, key)
						end
					end
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			function Section:AddDropdown(opts)
				opts = opts or {}
				local multi = opts.Multi == true
				local values = opts.Values or {}
				local selected = multi and {} or (opts.Default or values[1] or "")
				if multi and type(opts.Default) == "table" then
					for _, item in ipairs(opts.Default) do
						selected[item] = true
					end
				end

				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(0.45, -10, 1, 0),
					Position = UDim2.new(0, 10, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Chooser"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local function formatSelected()
					if multi then
						local list = {}
						for k, v in pairs(selected) do
							if v then
								table.insert(list, tostring(k))
							end
						end
						table.sort(list)
						return #list > 0 and table.concat(list, ", ") or "None"
					end
					return tostring(selected ~= "" and selected or "None")
				end

				local btn = create("TextButton", {
					Size = UDim2.new(0.55, -14, 0, 26),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Text = formatSelected() .. "  ▾",
					TextSize = 12,
					Font = Enum.Font.GothamSemibold,
					TextTruncate = Enum.TextTruncate.AtEnd,
					AutoButtonColor = false,
				}, row)
				bindTheme(btn, "BackgroundColor3", "Background")
				bindTheme(btn, "TextColor3", "Accent")
				corner(btn, 6)
				stroke(btn, "Border", 1, 0.45)

				local api = {
					Save = opts.Save,
					Get = function()
						if multi then
							local out = {}
							for k, v in pairs(selected) do
								if v then
									table.insert(out, k)
								end
							end
							return out
						end
						return selected
					end,
					Set = function(_, v)
						if multi then
							selected = {}
							if type(v) == "table" then
								for _, item in ipairs(v) do
									selected[item] = true
								end
							end
						else
							selected = v
						end
						btn.Text = formatSelected() .. "  ▾"
						if opts.Flag then
							Library.Flags[opts.Flag] = api:Get()
						end
						if opts.Callback then
							task.spawn(opts.Callback, api:Get())
						end
					end,
					Refresh = function(_, newValues)
						values = newValues or {}
					end,
				}

				connect(btn.MouseButton1Click, function()
					openPopup(btn, function(card, close)
						padding(card, 10, 10, 10, 10)
						listLayout(card, 6)

						local head = create("TextLabel", {
							Size = UDim2.new(1, 0, 0, 22),
							BackgroundTransparency = 1,
							Text = tostring(opts.Name or "Choose Option"),
							TextSize = 14,
							Font = Enum.Font.GothamBold,
							TextXAlignment = Enum.TextXAlignment.Left,
						}, card)
						bindTheme(head, "TextColor3", "Text")

						local filter = create("TextBox", {
							Size = UDim2.new(1, 0, 0, 30),
							BackgroundTransparency = 0.15,
							PlaceholderText = "Filter...",
							Text = "",
							TextSize = 12,
							Font = Enum.Font.GothamMedium,
							TextXAlignment = Enum.TextXAlignment.Left,
							ClearTextOnFocus = false,
						}, card)
						bindTheme(filter, "BackgroundColor3", "Background")
						bindTheme(filter, "TextColor3", "Text")
						bindTheme(filter, "PlaceholderColor3", "TextDim")
						corner(filter, 6)
						padding(filter, 0, 0, 8, 8)

						local scroll = create("ScrollingFrame", {
							Size = UDim2.new(1, 0, 1, -64),
							BackgroundTransparency = 1,
							ScrollBarThickness = 3,
							CanvasSize = UDim2.new(0, 0, 0, 0),
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
						}, card)
						listLayout(scroll, 4)

						local function rebuild(query)
							for _, c in ipairs(scroll:GetChildren()) do
								if c:IsA("TextButton") then
									c:Destroy()
								end
							end
							local q = (query or ""):lower()
							for _, item in ipairs(values) do
								local label = tostring(item)
								if q == "" or label:lower():find(q, 1, true) then
									local isPicked = multi and (selected[item] == true) or (selected == item)
									local optBtn = create("TextButton", {
										Size = UDim2.new(1, 0, 0, 30),
										Text = (isPicked and "✓  " or "") .. label,
										TextSize = 12,
										Font = isPicked and Enum.Font.GothamBold or Enum.Font.GothamMedium,
										TextXAlignment = Enum.TextXAlignment.Left,
										AutoButtonColor = false,
									}, scroll)
									bindTheme(optBtn, "BackgroundColor3", isPicked and "Accent" or "SurfaceAlt")
									bindTheme(optBtn, "TextColor3", isPicked and "AccentText" or "Text")
									corner(optBtn, 6)
									padding(optBtn, 0, 0, 8, 8)

									connect(optBtn.MouseButton1Click, function()
										if multi then
											selected[item] = not selected[item]
											btn.Text = formatSelected() .. "  ▾"
											if opts.Flag then
												Library.Flags[opts.Flag] = api:Get()
											end
											if opts.Callback then
												task.spawn(opts.Callback, api:Get())
											end
											rebuild(filter.Text)
										else
											api:Set(item)
											close()
										end
									end)
								end
							end
						end

						connect(filter:GetPropertyChangedSignal("Text"), function()
							rebuild(filter.Text)
						end)
						rebuild("")
					end)
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			function Section:AddColorPicker(opts)
				opts = opts or {}
				local color = typeof(opts.Default) == "Color3" and opts.Default or Color3.fromRGB(123, 92, 255)
				local h, s, v = color:ToHSV()

				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundTransparency = 0.25,
				}, container)
				bindTheme(row, "BackgroundColor3", "SurfaceAlt")
				corner(row, 7)
				stroke(row, "Border", 1, 0.65)

				local lbl = create("TextLabel", {
					Size = UDim2.new(1, -135, 1, 0),
					Position = UDim2.new(0, 10, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(opts.Name or "Color Picker"),
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)
				bindTheme(lbl, "TextColor3", "Text")

				local hexLbl = create("TextLabel", {
					Size = UDim2.fromOffset(72, 22),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -46, 0.5, 0),
					BackgroundTransparency = 1,
					Text = colorToHex(color),
					TextSize = 11,
					Font = Enum.Font.GothamBold,
				}, row)
				bindTheme(hexLbl, "TextColor3", "TextDim")

				local swatch = create("TextButton", {
					Size = UDim2.fromOffset(32, 24),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					BackgroundColor3 = color,
					Text = "",
					AutoButtonColor = false,
				}, row)
				corner(swatch, 6)
				stroke(swatch, "Border", 1, 0.2)

				local api = {
					Save = opts.Save,
					Get = function()
						return color
					end,
					Set = function(_, newColor)
						if typeof(newColor) ~= "Color3" then
							return
						end
						color = newColor
						h, s, v = color:ToHSV()
						swatch.BackgroundColor3 = color
						hexLbl.Text = colorToHex(color)
						if opts.Flag then
							Library.Flags[opts.Flag] = color
						end
						if opts.Callback then
							task.spawn(opts.Callback, color)
						end
					end,
				}

				connect(swatch.MouseButton1Click, function()
					openPopup(swatch, function(card, close)
						card.Size = UDim2.fromOffset(310, 355)
						padding(card, 10, 10, 10, 10)
						listLayout(card, 8)

						local titleLbl = create("TextLabel", {
							Size = UDim2.new(1, 0, 0, 20),
							BackgroundTransparency = 1,
							Text = tostring(opts.Name or "Color Picker"),
							TextSize = 14,
							Font = Enum.Font.GothamBold,
							TextXAlignment = Enum.TextXAlignment.Left,
						}, card)
						bindTheme(titleLbl, "TextColor3", "Text")

						local svBox = create("ImageButton", {
							Size = UDim2.new(1, 0, 0, 165),
							BackgroundColor3 = Color3.fromHSV(h, 1, 1),
							AutoButtonColor = false,
						}, card)
						corner(svBox, 8)

						local satOverlay = create("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = Color3.new(1, 1, 1),
						}, svBox)
						corner(satOverlay, 8)
						create("UIGradient", {
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(1, 1),
							}),
						}, satOverlay)

						local valOverlay = create("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = Color3.new(0, 0, 0),
						}, svBox)
						corner(valOverlay, 8)
						create("UIGradient", {
							Rotation = 90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(1, 0),
							}),
						}, valOverlay)

						local cursor = create("Frame", {
							Size = UDim2.fromOffset(12, 12),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(s, 1 - v),
							BackgroundColor3 = color,
							ZIndex = 5,
						}, svBox)
						corner(cursor, 6)
						create("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 2}, cursor)

						local hueBar = create("ImageButton", {
							Size = UDim2.new(1, 0, 0, 18),
							BackgroundColor3 = Color3.new(1, 1, 1),
							AutoButtonColor = false,
						}, card)
						corner(hueBar, 6)
						create("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
								ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
								ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
								ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
								ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
							}),
						}, hueBar)

						local hueCursor = create("Frame", {
							Size = UDim2.new(0, 6, 1, 4),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(h, 0, 0.5, 0),
							BackgroundColor3 = Color3.new(1, 1, 1),
							ZIndex = 5,
						}, hueBar)
						corner(hueCursor, 2)

						local bottomRow = create("Frame", {
							Size = UDim2.new(1, 0, 0, 32),
							BackgroundTransparency = 1,
						}, card)

						local hexBox = create("TextBox", {
							Size = UDim2.new(0.55, -4, 1, 0),
							BackgroundTransparency = 0.15,
							Text = colorToHex(color),
							TextSize = 12,
							Font = Enum.Font.GothamBold,
							ClearTextOnFocus = false,
						}, bottomRow)
						bindTheme(hexBox, "BackgroundColor3", "Background")
						bindTheme(hexBox, "TextColor3", "Text")
						corner(hexBox, 6)

						local applyBtn = create("TextButton", {
							Size = UDim2.new(0.45, -4, 1, 0),
							Position = UDim2.new(0.55, 4, 0, 0),
							Text = "DONE",
							TextSize = 12,
							Font = Enum.Font.GothamBold,
							AutoButtonColor = false,
						}, bottomRow)
						bindTheme(applyBtn, "BackgroundColor3", "Accent")
						bindTheme(applyBtn, "TextColor3", "AccentText")
						corner(applyBtn, 6)

						local presets = {
							Color3.fromRGB(255, 77, 109),
							Color3.fromRGB(251, 191, 36),
							Color3.fromRGB(52, 211, 153),
							Color3.fromRGB(56, 189, 248),
							Color3.fromRGB(123, 92, 255),
							Color3.fromRGB(244, 63, 94),
							Color3.fromRGB(255, 255, 255),
							Color3.fromRGB(30, 30, 38),
						}
						local presetRow = create("Frame", {
							Size = UDim2.new(1, 0, 0, 26),
							BackgroundTransparency = 1,
						}, card)
						listLayout(presetRow, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

						local function syncPicker()
							color = Color3.fromHSV(h, s, v)
							svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
							cursor.Position = UDim2.fromScale(s, 1 - v)
							cursor.BackgroundColor3 = color
							hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
							hexBox.Text = colorToHex(color)
							api:Set(color)
						end

						for _, pc in ipairs(presets) do
							local pBtn = create("TextButton", {
								Size = UDim2.fromOffset(26, 26),
								BackgroundColor3 = pc,
								Text = "",
								AutoButtonColor = false,
							}, presetRow)
							corner(pBtn, 6)
							connect(pBtn.MouseButton1Click, function()
								h, s, v = pc:ToHSV()
								syncPicker()
							end)
						end

						local mode = nil
						local activeInp = nil
						local function applyDrag(inp)
							if mode == "sv" then
								s = math.clamp((inp.Position.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
								v = 1 - math.clamp((inp.Position.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
								syncPicker()
							elseif mode == "hue" then
								h = math.clamp((inp.Position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
								syncPicker()
							end
						end

						connect(svBox.InputBegan, function(inp)
							if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
								mode = "sv"
								activeInp = inp
								applyDrag(inp)
							end
						end)
						connect(hueBar.InputBegan, function(inp)
							if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
								mode = "hue"
								activeInp = inp
								applyDrag(inp)
							end
						end)
						connect(UserInputService.InputChanged, function(inp)
							if mode and inp == activeInp then
								applyDrag(inp)
							end
						end)
						connect(UserInputService.InputEnded, function(inp)
							if inp == activeInp then
								mode = nil
								activeInp = nil
							end
						end)
						connect(hexBox.FocusLost, function()
							local parsed = hexToColor(hexBox.Text)
							if parsed then
								h, s, v = parsed:ToHSV()
								syncPicker()
							else
								hexBox.Text = colorToHex(color)
							end
						end)
						connect(applyBtn.MouseButton1Click, close)
					end)
				end)

				registerFlag(opts.Flag, api)
				return api
			end

			return Section
		end

		return Tab
	end

	return Window
end

function Library:BuildFromSchema(schema)
	schema = schema or {}
	local win = self:CreateWindow(schema.Window or {})
	for _, tabDef in ipairs(schema.Tabs or {}) do
		local tab = win:CreateTab(tabDef.Name or "Tab")
		for _, secDef in ipairs(tabDef.Sections or {}) do
			local sec = tab:CreateSection(secDef.Name or "Section")
			for _, item in ipairs(secDef.Items or {}) do
				local kind = item.Type
				if kind == "Label" then
					sec:AddLabel(item.Text)
				elseif kind == "Button" then
					sec:AddButton(item)
				elseif kind == "ScriptLoader" then
					sec:AddScriptLoader(item)
				elseif kind == "Toggle" then
					sec:AddToggle(item)
				elseif kind == "Slider" then
					sec:AddSlider(item)
				elseif kind == "Input" then
					sec:AddInput(item)
				elseif kind == "Keybind" then
					sec:AddKeybind(item)
				elseif kind == "Dropdown" then
					sec:AddDropdown(item)
				elseif kind == "ColorPicker" then
					sec:AddColorPicker(item)
				end
			end
		end
	end
	if schema.AutoLoadConfig then
		self:LoadConfig(schema.ConfigFile)
	end
	return win
end

return Library