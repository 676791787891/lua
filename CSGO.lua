--!native
local function New(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
getgenv()._thrT = getgenv()._thrT or {}
getgenv()._canRun = function(key, interval)
	local n = tick()
	local l = getgenv()._thrT[key]
	if not l or n - l >= interval then
		getgenv()._thrT[key] = n
		return true
	end
	return false
end
do
	local _ = getgenv()._canRun
end
do
	local Players = game:GetService("Players")
	local LocalPlayer = Players.LocalPlayer
	local function createErrorToast(msg)
		pcall(function()
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if not pg then return end
			local sg = pg:FindFirstChild("SkinHubErrorToast")
			if not sg then
				sg = Instance.new("ScreenGui")
				sg.Name = "SkinHubErrorToast"
				sg.ResetOnSpawn = false
				sg.IgnoreGuiInset = true
				sg.DisplayOrder = 2147483647
				sg.Parent = pg
				local frame = New("Frame", { Name = "Container", Size = UDim2.new(0, 380, 0, 260), Position = UDim2.new(1, -395, 0.5, -130),
					BackgroundColor3 = Color3.fromRGB(20, 20, 25), BackgroundTransparency = 0.05, BorderSizePixel = 0, Visible = false
				}, sg)
				New("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)
				New("UIStroke", { Color = Color3.fromRGB(255, 80, 80), Thickness = 2 }, frame)
				New("TextLabel", { Size = UDim2.new(1, -60, 0, 30), Position = UDim2.new(0, 15, 0, 15),
					Text = "防崩溃", TextColor3 = Color3.fromRGB(255, 80, 80),
					BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15,
					TextXAlignment = Enum.TextXAlignment.Left
				}, frame)
				local close = New("TextButton", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -45, 0, 10), Text = "✕",
					TextColor3 = Color3.fromRGB(200, 200, 200), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16
				}, frame)
				local box = New("ScrollingFrame", { Name = "ErrorBox", Size = UDim2.new(1, -30, 1, -60), Position = UDim2.new(0, 15, 0, 50),
					BackgroundColor3 = Color3.fromRGB(10, 10, 15), BorderSizePixel = 0, ScrollBarThickness = 4,
					CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
				}, frame)
				New("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
				New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, box)
				New("TextLabel", { Name = "TextContent", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(255, 120, 120),
					Font = Enum.Font.Code, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top
				}, box)
				close.MouseButton1Click:Connect(function() frame.Visible = false end)
			end
			local frame = sg:FindFirstChild("Container")
			if frame then
				frame.Visible = true
				local box = frame:FindFirstChild("ErrorBox")
				if box then
					local text = box:FindFirstChild("TextContent")
					if text then
						local timeStr = os.date("%H:%M:%S")
						local newMsg = "[" .. timeStr .. "] " .. tostring(msg) .. "\n\n"
						if #text.Text > 10000 then text.Text = newMsg else text.Text = text.Text .. newMsg end
					end
				end
			end
		end)
	end
	local function handleError(err)
		local trace = ""
		pcall(function()
			trace = debug.traceback("", 3) or ""
			trace = trace:gsub("\n%s*%[C%]: in function 'xpcall'", "")
			trace = trace:gsub("\n%s*%[C%]: in function 'task%.spawn'", "")
		end)
		local finalMsg = tostring(err)
		if trace ~= "" then finalMsg = finalMsg .. "\n栈追踪:\n" .. trace end
		createErrorToast(finalMsg)
	end
	local originalSpawn = task.spawn
	local originalDelay = task.delay
	local originalDefer = task.defer
	local function safeExecute(fn, ...)
		local args = table.pack(...)
		return function()
			local ok, err = xpcall(function() fn(table.unpack(args, 1, args.n)) end, handleError)
			return ok, err
		end
	end
	pcall(function() function task.spawn(fn, ...) return originalSpawn(safeExecute(fn, ...)) end end)
	pcall(function() function task.delay(delayTime, fn, ...) return originalDelay(delayTime, safeExecute(fn, ...)) end end)
	pcall(function() function task.defer(fn, ...) return originalDefer(fn, ...) end end)
	pcall(function() if spawn then local origSpawn = spawn; spawn = function(fn, ...) return origSpawn(safeExecute(fn, ...)) end end end)
	pcall(function() if delay then local origDelay = delay; delay = function(delayTime, fn, ...) return origDelay(delayTime, safeExecute(fn, ...)) end end end)
	pcall(function()
		if coroutine and coroutine.wrap then
			local origWrap = coroutine.wrap
			function coroutine.wrap(fn)
				return origWrap(function(...)
					local ok = xpcall(fn, handleError, ...)
					if not ok then return nil end
				end)
			end
		end
	end)
end
local tick_ = os.clock
local mathFloor = math.floor
local mathCeil = math.ceil
local mathAbs = math.abs
local mathMin = math.min
local mathMax = math.max
local mathHuge = math.huge
local mathSqrt = math.sqrt
local mathRad = math.rad
local mathClamp = math.clamp
local v3new = Vector3.new
local v2new = Vector2.new
local c3rgb = Color3.fromRGB
local cfNew = CFrame.new
local strFormat = string.format
local cloneref = (function()
	local Native = cloneref
	if not Native then return function(Object) return Object end end
	local Cache = setmetatable({}, { __mode = "v" })
	return function(Object)
		if not Object then return nil end
		local Id = Object:GetDebugId()
		local Cached = Cache[Id]
		if Cached then return Cached end
		local Cloned = Native(Object)
		Cache[Id] = Cloned
		return Cloned
	end
end)()
pcall(function()
	if getgenv().SkinHubCleanupAll then getgenv().SkinHubCleanupAll(); getgenv().SkinHubCleanupAll = nil end
	local prev = getgenv().SkinHubInstance
	if prev then
		if prev.ScreenGui then pcall(function() prev.ScreenGui:Destroy() end) end
		if type(prev.Unload) == "function" then pcall(function() prev:Unload() end) end
		if type(prev.Destroy) == "function" then pcall(function() prev:Destroy() end) end
	end
	local lp = game:GetService("Players").LocalPlayer
	local _sc = lp and lp:FindFirstChild("PlayerGui")
	local cg = game:GetService("CoreGui")
	local _sc1 = cg
	if cg then _sc1 = cg:FindFirstChildOfClass("ScreenGui") end
	for _, host in ipairs({ _sc, cg, _sc1 }) do
		if host then
			for _, n in ipairs({ "SkinHubESPTags", "SkinHubCustomCursor", "SkinHubLanguagePicker", "BS_ESP" }) do
				local inst = host:FindFirstChild(n)
				if inst then pcall(function() inst:Destroy() end) end
			end
		end
	end
	cloneref(game:GetService("StarterGui")):SetCore("SendNotification", { Title = "Skin HUB",
		Text = "已检测到重复执行，旧线程与实例已强制清理", Duration = 3 })
end)
getgenv().SkinHubLoaded = true
local __SkinHubLoadStart = tick_()
local HttpService = cloneref(game:GetService("HttpService"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
getgenv().SkinHubInstance = Library
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua"))()
local Options = Library.Options
local Toggles = Library.Toggles
local L = {}
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TweenService = cloneref(game:GetService("TweenService"))
local Lighting = cloneref(game:GetService("Lighting"))
local Stats = cloneref(game:GetService("Stats"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local MarketplaceService = cloneref(game:GetService("MarketplaceService"))
local LocalPlayer = Players.LocalPlayer
local function getPlayerGui()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then return pg end
	return LocalPlayer:WaitForChild("PlayerGui")
end
local SkinHubLogo = "fish"
pcall(function()
	local ImageManager = Library.ImageManager
	if not ImageManager then return end
	if not ImageManager.GetAsset("SkinHubLogo") then
		ImageManager.AddAsset("SkinHubLogo", 0, "https://raw.githubusercontent.com/Zephyrastic/sepweqeq/main/UI_image.png")
	end
	SkinHubLogo = ImageManager.GetAsset("SkinHubLogo") or SkinHubLogo
end)
local __LoadTotal = 100
local Loading = Library:CreateLoading({ Title = "Skin HUB v5.1", Icon = SkinHubLogo, IconSize = UDim2.fromOffset(40, 40), CurrentStep = 0,
	TotalSteps = __LoadTotal, ShowSidebar = false, AlwaysOnTop = true, WindowWidth = 460, WindowHeight = 220, ContentWidth = 460
})
Loading:SetMessage("Skin HUB v5.1")
Loading:SetDescription("正在初始化...")
Loading:SetCurrentStep(0)
local LOADING_TEXT_WHITE = Color3.fromRGB(255, 255, 255)
function __StyleLoadingDesc()
	local _sc3 = Loading and Loading.ScreenGui
	local sg = _sc3
	if not _sc3 then return end
	local function style(inst)
		if inst:IsA("TextLabel") then
			pcall(function()
				inst.TextColor3 = LOADING_TEXT_WHITE
				inst.TextStrokeTransparency = 0.4
				inst.TextStrokeColor3 = Color3.fromRGB(15, 15, 20)
			end)
			if not inst:GetAttribute("SkinHubDescLock") then
				inst:SetAttribute("SkinHubDescLock", true)
				inst:GetPropertyChangedSignal("TextColor3"):Connect(function()
					if inst.TextColor3 ~= LOADING_TEXT_WHITE then
						pcall(function() inst.TextColor3 = LOADING_TEXT_WHITE end)
					end
				end)
			end
		end
	end
	for _, inst in sg:GetDescendants() do style(inst) end
	if not sg:GetAttribute("SkinHubDescHook") then
		sg:SetAttribute("SkinHubDescHook", true)
		sg.DescendantAdded:Connect(function(inst) task.defer(function() style(inst) end) end)
	end
end
task.defer(function() pcall(__StyleLoadingDesc) end)
local __FinishLoading
do
	local ACCENT = c3rgb(225, 225, 232)
	local MAIN = c3rgb(24, 24, 29)
	local BG = c3rgb(11, 11, 14)
	local OUTL = c3rgb(42, 42, 50)
	local WHITE = Color3.new(1, 1, 1)
	local DESIRED_FONT = Font.fromEnum(Enum.Font.SciFi)
	local root = Loading.ScreenGui
	local function applyStyle(inst)
		if inst:IsA("Frame") then
			local c = inst.BackgroundColor3
			if c == Color3.fromRGB(15, 15, 15) then inst.BackgroundColor3 = BG
			elseif c == Color3.fromRGB(25, 25, 25) then inst.BackgroundColor3 = MAIN
			elseif c == Color3.fromRGB(125, 85, 255) then inst.BackgroundColor3 = ACCENT end
			if inst.BackgroundColor3 == ACCENT and inst.Size.Y.Offset <= 20 then
				local g = inst:FindFirstChildOfClass("UIGradient")
				if not g then
					g = Instance.new("UIGradient")
					g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3rgb(70, 220, 255)), ColorSequenceKeypoint.new(0.5, c3rgb(150, 245, 255)), ColorSequenceKeypoint.new(1, c3rgb(70, 220, 255)) })
					g.Rotation = 0
					g.Parent = inst
					task.spawn(function()
						local t0 = tick_()
						while inst and inst.Parent do
							g.Rotation = (tick_() - t0) * 90 % 360
							RunService.RenderStepped:Wait()
						end
					end)
				end
			end
		elseif inst:IsA("ImageLabel") then
			if not (inst.Size.X.Offset >= 36) then inst.ImageColor3 = ACCENT end
		elseif inst:IsA("UIStroke") then
			inst.Color = OUTL
		elseif inst:IsA("TextLabel") then
			inst.TextColor3 = WHITE
			inst.TextStrokeTransparency = 0.4
			inst.TextStrokeColor3 = c3rgb(15, 15, 20)
			if not inst:GetAttribute("SkinHubFontGuard") then
				inst:SetAttribute("SkinHubFontGuard", true)
				local applying = false
				inst:GetPropertyChangedSignal("FontFace"):Connect(function()
					if applying then return end
					if inst.FontFace ~= DESIRED_FONT then
						applying = true
						inst.FontFace = DESIRED_FONT
						applying = false
					end
				end)
				task.spawn(function()
					while inst and inst.Parent do
						if inst.FontFace ~= DESIRED_FONT then inst.FontFace = DESIRED_FONT end
						task.wait(0.15)
					end
				end)
			end
			if inst.FontFace ~= DESIRED_FONT then inst.FontFace = DESIRED_FONT end
			if inst.Text == "Skin HUB v5.1" and not inst:GetAttribute("SkinHubTitleFX") then
				inst:SetAttribute("SkinHubTitleFX", true)
				local grad = Instance.new("UIGradient")
				grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3rgb(120, 220, 255)), ColorSequenceKeypoint.new(0.35, c3rgb(200, 245, 255)), ColorSequenceKeypoint.new(0.65, c3rgb(140, 220, 255)), ColorSequenceKeypoint.new(1, c3rgb(120, 220, 255)) })
				grad.Parent = inst
				task.spawn(function()
					local t0 = tick_()
					while inst and inst.Parent do
						grad.Rotation = (tick_() - t0) * 60 % 360
						RunService.RenderStepped:Wait()
					end
				end)
			end
		end
	end
	for _, d in root:GetDescendants() do pcall(applyStyle, d) end
	root.DescendantAdded:Connect(function(d) task.defer(function() pcall(applyStyle, d) end) end)
	task.defer(function()
		for _, d in root:GetDescendants() do
			if d:IsA("Frame") and d.Size.X.Offset >= 400 and d.Size.Y.Offset >= 180 then
				local s = d:FindFirstChildOfClass("UIStroke")
				if s then
					s.Color = ACCENT; s.Thickness = 1.5; s.Transparency = 0.4
					task.spawn(function()
						while d and d.Parent do
							local breath = (math.sin(tick_() * 1.8) + 1) * 0.5
							s.Transparency = 0.25 + breath * 0.35
							task.wait(0.05)
						end
					end)
				end
				break
			end
		end
	end)
end
local __loadProgress = 0
local __loadTarget = 90
local __loadStop = false
local __finishStarted = false
task.spawn(function()
	local msgList = { { 0, "Skin HUB v5.1", "正在启动..." }, { 15, "初始化界面", "准备 UI 资源..." }, { 35, "加载模块", "解析脚本模块..." },
		{ 55, "构建功能", "注册自动化任务..." }, { 75, "应用主题", "调整配色与字体..." }, { 85, "收尾工作", "检查依赖..." } }
	local function setStage(i)
		if i <= #msgList then
			Loading:SetMessage(msgList[i][2]); Loading:SetDescription(msgList[i][3]); pcall(__StyleLoadingDesc)
		end
		__loadProgress = i <= #msgList and msgList[i][1] or __loadTarget
		if __loadProgress > __loadTarget then __loadProgress = __loadTarget end
		Loading:SetCurrentStep(__loadProgress)
	end
	for i = 1, #msgList do
		if __loadStop then break end
		setStage(i)
		task.wait(0.2)
	end
	__loadProgress = __loadTarget
	Loading:SetCurrentStep(90)
	Loading:SetMessage("加载完成")
	Loading:SetDescription("Loading complete")
	pcall(__StyleLoadingDesc)
	task.defer(__FinishLoading)
end)
__FinishLoading = function()
	if __finishStarted then return end
	__finishStarted = true
	__loadStop = true
	local function __pumpLoadProgress()
		task.wait(0.15)
		Loading:SetMessage("加载完成"); Loading:SetDescription("Loading complete"); pcall(__StyleLoadingDesc)
		while __loadProgress < __LoadTotal do
			__loadProgress = math.min(__loadProgress + 2, __LoadTotal)
			Loading:SetCurrentStep(__loadProgress)
			task.wait(0.03)
		end
		task.wait(0.4)
	end
	local function __fadeThroughBlack()
		local overlayGui = New("ScreenGui", { Name = "SkinHubFadeOverlay", DisplayOrder = 2147483647, IgnoreGuiInset = true, ResetOnSpawn = false })
		local parented = pcall(function() overlayGui.Parent = cloneref(game:GetService("CoreGui")) end)
		if not parented then overlayGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
		local blackFrame = New("Frame", { BackgroundColor3 = Color3.fromRGB(11, 11, 14), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 1 }, overlayGui)
		local fadeIn = TweenService:Create(blackFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 })
		fadeIn:Play(); fadeIn.Completed:Wait()
		Loading:Continue(); task.wait(0.15)
		local fadeOut = TweenService:Create(blackFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
		fadeOut:Play(); fadeOut.Completed:Wait()
		overlayGui:Destroy()
	end
	local function __notifyLoadComplete()
		pcall(function()
			cloneref(game:GetService("StarterGui")):SetCore("SendNotification", { Title = "Skin HUB v5.1",
				Text = strFormat("已加载，耗时 %.2f 秒", tick_() - __SkinHubLoadStart), Duration = 5 })
		end)
	end
	task.spawn(function() __pumpLoadProgress(); __fadeThroughBlack(); __notifyLoadComplete() end)
end
Library.Scheme = { BackgroundColor = c3rgb(11, 11, 14), MainColor = c3rgb(24, 24, 29), AccentColor = c3rgb(225, 225, 232), OutlineColor = c3rgb(42, 42, 50),
	FontColor = Color3.new(1, 1, 1), Font = Font.fromEnum(Enum.Font.Code), RedColor = c3rgb(255, 80, 80), DestructiveColor = c3rgb(220, 38, 38),
	DarkColor = Color3.new(0, 0, 0), WhiteColor = Color3.new(1, 1, 1), BackgroundImage = "" }
local Window = Library:CreateWindow({ Title = "Skin HUB v5.1", Footer = "Created by Liuye 柳叶（Willow leaf）",
	NotifySide = "Right", ShowCustomCursor = true, CornerRadius = 6,
	TabButtonsStyle = { Gap = 6, Padding = 6, CornerRadius = 6, Indicator = true, IndicatorWidth = 2, IndicatorHeight = 20 },
	Icon = SkinHubLogo, IconSize = UDim2.fromOffset(44, 44),
	Animations = { ToggleWindow = false, TabSwitch = true, Groupbox = true, Dropdown = true, KeyPicker = true },
	TabTransitionTime = 0.22, TabSwipeOffset = 26, TabSwipeFrom = "Auto" })
Window:SetBackgroundImage("https://aka.doubaocdn.com/s/jn0SUgLVob")
task.defer(function()
	local tries = 0
	while (not Library.Window or not Library.Window.MainFrame) and tries < 100 do task.wait(0.1); tries = tries + 1 end
	if not Library.Window or not Library.Window.MainFrame then return end
	local MainFrame = Library.Window.MainFrame
	local IMAGE_URL = "https://aka.doubaocdn.com/s/4FpVNxZ8d9"
	local WIDTH, HEIGHT, OFFSET_X, OVERLAP_Y = 800, 300, 8, 75.32
	local finalImage = IMAGE_URL
	local ImageManager = Library.ImageManager
	if ImageManager then
		local Existing = ImageManager.GetAsset("SkinHubTopCharacter2")
		if Existing then finalImage = Existing
		else
			pcall(function() ImageManager.AddAsset("SkinHubTopCharacter2", 0, IMAGE_URL) end)
			finalImage = ImageManager.GetAsset("SkinHubTopCharacter2") or IMAGE_URL
		end
	end
	if MainFrame:FindFirstChild("TopBorderCharacter") then MainFrame.TopBorderCharacter:Destroy() end
	local char = New("ImageLabel", { Name = "TopBorderCharacter", BackgroundTransparency = 1, BorderSizePixel = 0, Image = finalImage,
		ImageTransparency = 0, ScaleType = Enum.ScaleType.Fit, ZIndex = 25, Visible = false }, Library.ScreenGui)
	local _syncPx, _syncPy, _syncSized = nil, nil, false
	local function syncChar()
		if not char or not char.Parent then return end
		if not MainFrame.Visible then
			if char.Visible then char.Visible = false end
			return
		end
		local ap = MainFrame.AbsolutePosition
		local as = MainFrame.AbsoluteSize
		local px = ap.X + as.X / 2 - WIDTH / 2 + OFFSET_X
		local py = ap.Y + OVERLAP_Y - HEIGHT
		if px ~= _syncPx or py ~= _syncPy then
			_syncPx, _syncPy = px, py
			char.Position = UDim2.new(0, px, 0, py)
		end
		if not _syncSized then _syncSized = true; char.Size = UDim2.new(0, WIDTH, 0, HEIGHT) end
		if not char.Visible then char.Visible = true end
	end
	local connR = RunService.RenderStepped:Connect(syncChar)
	if type(L.track) == "function" then pcall(L.track, connR) end
	MainFrame.ClipsDescendants = false
end)
local _ok, _err = pcall(function()
	local RunSvc = game:GetService("RunService")
	local TweenSvc = game:GetService("TweenService")
	local c3 = Color3.fromRGB
	local c3n = Color3.new
	local CFG = { Accent = c3(122, 176, 255), Accent2 = c3(170, 128, 255), AccentHit = c3(60, 220, 255), Bg = c3(8, 9, 14), Main = c3(18, 20, 27),
		Outline = c3(46, 50, 66), Dark = c3(3, 4, 7), Text = c3(236, 241, 252), FlowSpeed = 0.7, GlowOn = 0.12, LiftAmt = 1.025, PressScale = 0.93,
		Shadow = true, TextStrokes = false }
	local lib = type(Library) == "table" and Library or getgenv().Library
	if type(lib) ~= "table" then return end
	getgenv().SkinHubDisableHighlights = false
	local function give(conn) pcall(function() lib:GiveSignal(conn) end); return conn end
	if type(lib.Scheme) == "table" then
		local m = { BackgroundColor = CFG.Bg, MainColor = CFG.Main, AccentColor = CFG.Accent, OutlineColor = CFG.Outline, DarkColor = CFG.Dark, TextColor = CFG.Text, FontColor = CFG.Text }
		for k, v in pairs(m) do pcall(function() lib.Scheme[k] = v end) end
	end
	pcall(function() lib:UpdateColorsUsingRegistry() end)
	local BEVEL_N = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3n(1, 1, 1)), ColorSequenceKeypoint.new(0.55, c3n(0.95, 0.96, 0.99)), ColorSequenceKeypoint.new(1, c3n(0.62, 0.65, 0.74)) })
	local BEVEL_H = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3n(1, 1, 1)), ColorSequenceKeypoint.new(0.55, c3n(1, 1, 1)), ColorSequenceKeypoint.new(1, c3n(0.8, 0.84, 0.98)) })
	local function addBevel(o)
		if o:FindFirstChild("SH_Bevel") or o:FindFirstChildOfClass("UIGradient") then return nil end
		return (New("UIGradient", { Name = "SH_Bevel", Rotation = 90, Color = BEVEL_N }, o))
	end
	local g_lastLeave
	local function addHover(o)
		if o:GetAttribute("SH_HoverBound") then return end
		o:SetAttribute("SH_HoverBound", true)
		local glow = o:FindFirstChild("SH_Glow")
		if not glow then
			glow = Instance.new("UIStroke"); glow.Name = "SH_Glow"; glow.Color = CFG.Accent; glow.Thickness = 1; glow.Transparency = 1
			glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; glow.LineJoinMode = Enum.LineJoinMode.Round; glow.Parent = o
		end
		local us = o:FindFirstChild("SH_Scale")
		if not us then
			us = Instance.new("UIScale"); us.Name = "SH_Scale"; us.Scale = 1; us.Parent = o
		end
		local bevel = o:FindFirstChild("SH_Bevel")
		local hoverOn = false
		local function enter()
			if getgenv().SkinHubDisableHighlights then return end
			hoverOn = true
			glow.Color = CFG.AccentHit
			TweenSvc:Create(glow, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Transparency = CFG.GlowOn, Thickness = 1.8 }):Play()
			TweenSvc:Create(us, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Scale = CFG.LiftAmt }):Play()
			if bevel then bevel.Color = BEVEL_H end
		end
		local function leave()
			hoverOn = false
			TweenSvc:Create(glow, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Transparency = 1, Thickness = 1 }):Play()
			TweenSvc:Create(us, TweenInfo.new(0.26, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
			if bevel then bevel.Color = BEVEL_N end
			if g_lastLeave == leave then g_lastLeave = nil end
		end
		local function instantLeave()
			hoverOn = false; glow.Transparency = 1; glow.Thickness = 1; glow.Color = CFG.Accent; us.Scale = 1
			if bevel then bevel.Color = BEVEL_N end
			if g_lastLeave == leave then g_lastLeave = nil end
		end
		give(o.MouseEnter:Connect(function()
			if g_lastLeave and g_lastLeave ~= leave then pcall(g_lastLeave); g_lastLeave = nil end
			g_lastLeave = instantLeave; enter()
		end))
		give(o.MouseLeave:Connect(function() leave() end))
		give(o.MouseButton1Down:Connect(function()
			if getgenv().SkinHubDisableHighlights then return end
			glow.Color = CFG.AccentHit
			TweenSvc:Create(us, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = CFG.PressScale }):Play()
		end))
		give(o.MouseButton1Up:Connect(function()
			local _sc4 = hoverOn
			local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if hoverOn then _sc4 = CFG.LiftAmt end
			TweenSvc:Create(us, tweenInfo, { Scale = _sc4 or 1 }):Play()
		end))
	end
	local function addTextStroke(o)
		if o:FindFirstChild("SH_TS") then return end
		New("UIStroke", { Name = "SH_TS", Color = c3n(0, 0, 0), Thickness = 1, Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, o)
	end
	local function decorateLine(o)
		if o:FindFirstChild("SH_LineFade") or o:FindFirstChildOfClass("UIGradient") then return end
		local g = Instance.new("UIGradient"); g.Name = "SH_LineFade"; g.Rotation = 0
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.18, 0.15), NumberSequenceKeypoint.new(0.82, 0.15), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = o
	end
	local function styleObject(o)
		if not o or not o.Parent then return end
		if not o:IsA("GuiObject") then return end
		if (o.Name or ""):sub(1, 3) == "SH_" then return end
		if o:GetAttribute("SH_Done") then return end
		local size = o.AbsoluteSize
		if size.X <= 1 or size.Y <= 1 then
			local t = o:GetAttribute("SH_Try") or 0
			if t < 6 then
				o:SetAttribute("SH_Try", t + 1)
				task.delay(0.12, function() if o.Parent and not o:GetAttribute("SH_Done") then queue(o) end end)
			end
			return
		end
		o:SetAttribute("SH_Done", true)
		local _sc6_s1 = o:IsA("TextLabel") or o:IsA("TextButton")
		local isText = _sc6_s1 or o:IsA("TextBox")
		local isBtn = o:IsA("GuiButton")
		if o:IsA("Frame") and size.Y <= 2 and size.X > 20 then decorateLine(o); return end
		if (o:IsA("Frame") or o:IsA("GuiButton")) and o.BackgroundTransparency < 0.98 then
			if o:FindFirstChildOfClass("UICorner") or size.Y >= 20 then addBevel(o) end
		end
		if isText and size.X >= 30 and CFG.TextStrokes then addTextStroke(o) end
		if isBtn and size.X >= 40 and size.Y >= 18 then
			local skipRow = false
			if size.Y <= 24 then
				for _, c in ipairs(o:GetChildren()) do
					local cx, cy = c.AbsoluteSize.X, c.AbsoluteSize.Y
					if c:IsA("Frame") and cx <= 26 and cy <= 26 and cx >= cy - 4 and cy >= cx - 4 then skipRow = true; break end
				end
			end
			if not skipRow then addHover(o) end
		end
	end
	local pending, pendingSet = {}, {}
	function queue(o)
		if not o or pendingSet[o] then return end
		pendingSet[o] = true
		pending[#pending + 1] = o
	end
	local function flush()
		local n = 0
		while #pending > 0 and n < 150 do
			local o = table.remove(pending, 1)
			pendingSet[o] = nil
			n += 1
			if o and o.Parent then pcall(styleObject, o) end
		end
	end
	local origAddOutline = lib.AddOutline
	if type(origAddOutline) == "function" then
		function lib.AddOutline(self, frame, ...)
			local r = { origAddOutline(self, frame, ...) }
			if frame then queue(frame) end
			return table.unpack(r)
		end
	end
	local origMakeLine = lib.MakeLine
	if type(origMakeLine) == "function" then
		function lib.MakeLine(self, frame, ...)
			local r = { origMakeLine(self, frame, ...) }
			if frame then
				task.defer(function()
					for _, c in ipairs(frame:GetChildren()) do
						if c:IsA("Frame") then decorateLine(c) end
					end
				end)
			end
			return table.unpack(r)
		end
	end
	local function decorateWindow(main)
		if main:GetAttribute("SH_Win") then return end
		main:SetAttribute("SH_Win", true)
		local flow = New("UIStroke", { Name = "SH_Flow", Color = c3n(1, 1, 1), Thickness = 2.5, Transparency = 0.05, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round })
		local grad = Instance.new("UIGradient"); grad.Name = "SH_FlowGrad"; grad.Rotation = 0
		grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3(10, 20, 50)), ColorSequenceKeypoint.new(0.08, c3(255, 255, 255)), ColorSequenceKeypoint.new(0.16, c3(0, 200, 255)),
			ColorSequenceKeypoint.new(0.28, c3(10, 20, 50)), ColorSequenceKeypoint.new(0.44, c3(230, 80, 255)), ColorSequenceKeypoint.new(0.56, c3(10, 20, 50)),
			ColorSequenceKeypoint.new(0.72, c3(0, 220, 255)), ColorSequenceKeypoint.new(0.84, c3(10, 20, 50)), ColorSequenceKeypoint.new(1, c3(10, 20, 50)) })
		grad.Parent = flow; flow.Parent = main
		local sheen = New("Frame", { Name = "SH_Sheen", BackgroundColor3 = c3n(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, Active = false, ZIndex = -2,
			Position = UDim2.new(0, 1, 0, 1), Size = UDim2.new(1, -2, 0, 132) })
		New("UICorner", { CornerRadius = UDim.new(0, 14) }, sheen)
		local shg = Instance.new("UIGradient"); shg.Rotation = 90
		shg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.45, 0.93), NumberSequenceKeypoint.new(1, 1) })
		shg.Parent = sheen; sheen.Parent = main
		local us
		if not main:FindFirstChildOfClass("UIScale") then
			us = Instance.new("UIScale"); us.Name = "SH_WinUS"; us.Scale = 0.94; us.Parent = main
		end
		main.GroupTransparency = 1
		TweenSvc:Create(main, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
		if us then TweenSvc:Create(us, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
		local layers = {}
		if CFG.Shadow and main.Parent then
			for i, cfg in ipairs({ { 5, 0.74 }, { 11, 0.88 } }) do
				local f = New("Frame", { Name = "SH_Shadow" .. i, BackgroundColor3 = c3n(0, 0, 0), BackgroundTransparency = cfg[2], BorderSizePixel = 0, ZIndex = math.max(-1, main.ZIndex - 1), Visible = false })
				New("UICorner", { CornerRadius = UDim.new(0, 12) }, f)
				f.Parent = main.Parent
				layers[#layers + 1] = { f = f, pad = cfg[1] }
			end
		end
		local T = 0
		give(RunSvc.RenderStepped:Connect(function(dt)
			T += dt
			flow.Enabled = not getgenv().SkinHubDisableHighlights
			if CFG.FlowSpeed > 0 and flow.Enabled then
				grad.Offset = Vector2.new(T * 0.7 % 1, 0)
				grad.Rotation = -30 + math.sin(T * 1.6) * 30
				flow.Transparency = 0.02 + 0.08 * math.abs(math.sin(T * 3))
				flow.Thickness = 2.5 + 0.25 * math.sin(T * 5)
			end
			for _, L in ipairs(layers) do
				local f = L.f
				if f.Parent and main.Parent and main.Visible then
					local p = L.pad
					f.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset - p, main.Position.Y.Scale, main.Position.Y.Offset - p)
					f.Size = UDim2.new(main.Size.X.Scale, main.Size.X.Offset + p * 2, main.Size.Y.Scale, main.Size.Y.Offset + p * 2)
					f.Visible = true
				elseif f.Visible then f.Visible = false end
			end
		end))
		if not main:GetAttribute("SH_CursorGlow") then
			main:SetAttribute("SH_CursorGlow", true)
			local UIS = game:GetService("UserInputService")
			local GuiSvc = game:GetService("GuiService")
			local rootGui = main
			while rootGui and not rootGui:IsA("ScreenGui") do rootGui = rootGui.Parent end
			local hostParent = rootGui or main.Parent
			local useInset = rootGui and not rootGui.IgnoreGuiInset or true
			local insetTop = 0
			pcall(function() insetTop = GuiSvc:GetGuiInset().Y end)
			local cursor = New("Frame", { Name = "SH_CursorGlow", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(72, 72), ZIndex = 20000, Visible = false, Active = false }, hostParent)
			local specs = { { size = 72, trans = 0.955 }, { size = 50, trans = 0.915 }, { size = 30, trans = 0.835 }, { size = 14, trans = 0.695 } }
			for _, cfg in ipairs(specs) do
				local f = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(cfg.size, cfg.size),
					BackgroundColor3 = c3n(1, 1, 1), BackgroundTransparency = cfg.trans, BorderSizePixel = 0, ZIndex = 20000, Active = false })
				New("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
				f.Parent = cursor
			end
			give(RunSvc.RenderStepped:Connect(function()
				if not cursor.Parent then return end
				if getgenv().SkinHubDisableHighlights then cursor.Visible = false; return end
				if not main.Parent or not main.Visible then cursor.Visible = false; return end
				local m = UIS:GetMouseLocation()
				local mp = main.AbsolutePosition
				local ms = main.AbsoluteSize
				local _sc9 = m.X >= mp.X and m.X <= mp.X + ms.X and m.Y >= mp.Y and m.Y <= mp.Y + ms.Y
				cursor.Visible = _sc9
				if _sc9 then
					local px = m.X
					local _sc10 = useInset and m.Y - insetTop or m.Y
					cursor.Position = UDim2.fromOffset(px, _sc10)
				end
			end))
		end
	end
	local function installNow()
		local screen = lib.ScreenGui
		if not screen then return false end
		for _, d in ipairs(screen:GetDescendants()) do if d:IsA("GuiObject") then queue(d) end end
		give(screen.DescendantAdded:Connect(function(d) if d:IsA("GuiObject") then queue(d) end end))
		give(RunSvc.RenderStepped:Connect(flush))
		local main = screen:FindFirstChild("Main", true)
		if main and main:IsA("GuiObject") then decorateWindow(main)
		else
			task.spawn(function()
				for _ = 1, 100 do
					local m = screen:FindFirstChild("Main", true)
					if m and m:IsA("GuiObject") then decorateWindow(m); return end
					task.wait(0.1)
				end
			end)
		end
		return true
	end
	task.spawn(function()
		for _ = 1, 150 do
			if pcall(installNow) then return end
			task.wait(0.1)
		end
	end)
end)
if not _ok then warn("[Aurora] error:", _err) end
Library.IsMobile = true
for _, child in Library.Floats:GetChildren() do
	if not child:IsA("TextButton") then continue end
	if child.Text == "Toggle" then
		child.Text = "Skin v5.1"
		child.TextColor3 = Color3.new(1, 1, 1)
		child.TextSize = 13
		child.FontFace = Font.fromEnum(Enum.Font.SciFi)
		child.Size = UDim2.new(0, 55, 0, 55)
		child.Position = UDim2.new(0.02, 0, 0.5, -120)
		child.AnchorPoint = v2new(0, 0.5)
		child.BackgroundTransparency = 1
		local corner = child:FindFirstChild("UICorner")
		if not corner then corner = Instance.new("UICorner"); corner.Parent = child end
		corner.CornerRadius = UDim.new(1, 0)
		local gradient = child:FindFirstChild("UIGradient")
		if gradient then gradient:Destroy() end
		local strokeOuter = child:FindFirstChild("StrokeOuter")
		if not strokeOuter then strokeOuter = Instance.new("UIStroke"); strokeOuter.Name = "StrokeOuter"; strokeOuter.Parent = child end
		strokeOuter.Thickness = 4; strokeOuter.Transparency = 0.2; strokeOuter.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; strokeOuter.Color = c3rgb(0, 110, 180)
		local strokeInner = child:FindFirstChild("StrokeInner")
		if not strokeInner then strokeInner = Instance.new("UIStroke"); strokeInner.Name = "StrokeInner"; strokeInner.Parent = child end
		strokeInner.Thickness = 2; strokeInner.Transparency = 0; strokeInner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; strokeInner.Color = c3rgb(220, 250, 255)
		child.TextStrokeColor3 = c3rgb(15, 15, 20); child.TextStrokeTransparency = 0.35
		local DESIRED_FONT = Font.fromEnum(Enum.Font.SciFi)
		local applying = false
		child:GetPropertyChangedSignal("FontFace"):Connect(function()
			if applying then return end
			if child.FontFace ~= DESIRED_FONT then applying = true; child.FontFace = DESIRED_FONT; applying = false end
		end)
		task.spawn(function()
			while child and child.Parent do
				if child.FontFace ~= DESIRED_FONT then child.FontFace = DESIRED_FONT end
				task.wait(0.2)
			end
		end)
		task.spawn(function()
			while child and child.Parent do
				local t = tick_()
				local breath = (math.sin(t * 2.2) + 1) * 0.5
				strokeOuter.Transparency = 0.1 + breath * 0.3
				strokeInner.Transparency = 0.3 + breath * 0.4
				task.wait(0.05)
			end
		end)
		local BASE_SIZE, HOVER_SIZE, PRESS_SIZE, DRAG_SIZE = 55, 62, 48, 68
		local isHovering, isPressing, isDragging = false, false, false
		local activeTween
		local function updateSize()
			if activeTween then activeTween:Cancel() end
			local target
			if isDragging then target = DRAG_SIZE
			elseif isPressing then target = PRESS_SIZE
			elseif isHovering then target = HOVER_SIZE
			else target = BASE_SIZE end
			activeTween = TweenService:Create(child, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, target, 0, target) })
			activeTween:Play()
		end
		child.MouseEnter:Connect(function() isHovering = true; updateSize() end)
		child.MouseLeave:Connect(function() isHovering = false; updateSize() end)
		local pressStart
		local DRAG_THRESHOLD = 5
		child.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				isPressing = true; pressStart = input.Position; updateSize()
			end
		end)
		child.InputChanged:Connect(function(input)
			if not isPressing or not pressStart then return end
			if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
				and (input.Position - pressStart).Magnitude > DRAG_THRESHOLD and not isDragging then
				isDragging = true; updateSize()
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				isPressing = false; isDragging = false; pressStart = nil; updateSize()
			end
		end)
	end
	if child.Text == "Lock" then child.Visible = false end
end
local Tabs = {
	Home = Window:AddTab("主页", "home"),
	Settings = Window:AddTab("设置", "settings")
}
do
	local BS={on=false,mate=false,box=true,name=true,hp=true,dist=true,trig=false,recoil=false,spread=false,aim=false,wall=false,fov=180,unlock=false,camDist=12,spin=false,spinSpd=360,headOn=false,headScale=1,speed=false,slip=false,
		-- [新增]
		autoReload=false,instaReload=false,skipReload=false,
		aimTeamCheck=true,aimFriendCheck=false,aimPart="Head",aimPriority="Distance"}
	local WS=game:GetService("Workspace")
	local RS=ReplicatedStorage
	if not getgenv().BsAcBypass then
		getgenv().BsAcBypass=true
		pcall(function()
			local getnm=getnamecallmethod
			local old
			old=hookmetamethod(game,"__namecall",function(self,...)
				local m=getnm()
				if typeof(self)=="Instance" then
					if self==LocalPlayer and (m=="Kick" or m=="Remove") then return nil end
					if m=="Destroy" then
						local cn=self.ClassName
						if cn=="RemoteEvent" or cn=="RemoteFunction" then
							local ok,res=pcall(function() return self:IsDescendantOf(ReplicatedStorage) end)
							if ok and res then return nil end
						end
					end
				end
				return old(self,...)
			end)
		end)
	end
	local c3=Color3.fromRGB
	local COL_E,COL_M,COL_T=c3(255,72,72),c3(84,168,255),c3(238,240,248)
	local HomeTab=Tabs.Home
	local GEsp=HomeTab:AddGroupbox({Side="Left",Name="透视"})
	local GCom=HomeTab:AddGroupbox({Side="Left",Name="战斗"})
	local GAim=HomeTab:AddGroupbox({Side="Right",Name="自瞄"})
	local function bsCk(g,id,text,key,def)
		g:AddCheckbox(id,{Text=text,Default=def==true,Callback=function(v) BS[key]=v end})
	end
	bsCk(GEsp,"BsEsp","透视","on")
	bsCk(GEsp,"BsMate","队友","mate")
	bsCk(GEsp,"BsBox","方框","box",true)
	bsCk(GEsp,"BsName","名字","name",true)
	bsCk(GEsp,"BsHp","血条","hp",true)
	bsCk(GEsp,"BsDist","距离","dist",true)
	bsCk(GCom,"BsRecoil","无后座","recoil")
	bsCk(GCom,"BsSpread","无扩散","spread")
	bsCk(GCom,"BsUnlock","解锁视角","unlock")
	bsCk(GCom,"BsSpeed","最大移动速度","speed")
	bsCk(GCom,"BsSlip","反打滑","slip")
	bsCk(GCom,"BsAutoReload","自动换弹","autoReload")
	bsCk(GCom,"BsInstaReload","瞬间换弹","instaReload")
	bsCk(GCom,"BsSkipReload","跳过换弹","skipReload")
	GCom:AddSlider("BsCamDist",{Text="视角距离",Default=12,Min=4,Max=40,Rounding=0,Callback=function(v) BS.camDist=v end})
	bsCk(GCom,"BsSpin","人物旋转","spin")
	GCom:AddSlider("BsSpinSpd",{Text="旋转速度",Default=360,Min=60,Max=1800,Rounding=0,Callback=function(v) BS.spinSpd=v end})
	bsCk(GCom,"BsHeadOn","碰撞箱扩大","headOn")
	GCom:AddSlider("BsHead",{Text="头部倍率",Default=1,Min=1,Max=5,Rounding=0,Callback=function(v) BS.headScale=v end})
	bsCk(GAim,"BsTrig","自动扳机","trig")
	bsCk(GAim,"BsAim","静默自瞄","aim")
	bsCk(GAim,"BsWall","墙体检测","wall")
	bsCk(GAim,"BsAimTeam","队伍检测","aimTeamCheck",true)
	bsCk(GAim,"BsAimFriend","好友检测","aimFriendCheck")
	GAim:AddDropdown("BsAimPart",{
		Text="瞄准部位",
		Values={"Head","UpperTorso","LowerTorso","HumanoidRootPart","Closest","LeftUpperArm","RightUpperArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg"},
		Default="Head",
		Multi=false,
		Callback=function(v) BS.aimPart=v end,
	})
	-- [新增] 优先级选择
	GAim:AddDropdown("BsAimPriority",{
		Text="选择优先级",
		Values={"距离优先","FOV圈内优先","血量优先"},
		Default="距离优先",
		Multi=false,
		Callback=function(v)
			if v=="距离优先" then BS.aimPriority="Distance"
			elseif v=="血量优先" then BS.aimPriority="Health"
			else BS.aimPriority="FOV" end
		end,
	})
	GAim:AddSlider("BsFov",{Text="FOV",Default=180,Min=20,Max=500,Rounding=0,Callback=function(v) BS.fov=v end})

	if type(getgenv().BS_CLEAN)=="function" then pcall(getgenv().BS_CLEAN) end
	local pool,conns={},{}
	local poolTime={}
	local function keep(c) conns[#conns+1]=c; return c end
	local holder=(gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
	local old=holder:FindFirstChild("BS_ESP")
	if old then old:Destroy() end
	local gui=New("ScreenGui",{Name="BS_ESP",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=200,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},holder)
	local ring=New("Frame",{Name="BS_FOV",BackgroundTransparency=1,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),Visible=false,ZIndex=4},gui)
	New("UICorner",{CornerRadius=UDim.new(1,0)},ring)
	local ringStroke=New("UIStroke",{Thickness=1.5,Color=c3(255,255,255),Transparency=0.25},ring)

	local function mkDraw()
		local d={}
		d.box=New("Frame",{BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=2},gui)
		d.stroke=New("UIStroke",{Thickness=1.2,Color=COL_E,Transparency=0},d.box)
		d.hpBg=New("Frame",{BackgroundColor3=c3(8,8,10),BorderSizePixel=0,Visible=false,ZIndex=2},gui)
		d.hp=New("Frame",{BackgroundColor3=c3(72,222,120),BorderSizePixel=0,Visible=false,ZIndex=3},gui)
		d.name=New("TextLabel",{BackgroundTransparency=1,TextColor3=COL_T,Font=Enum.Font.GothamBold,TextSize=12,TextStrokeColor3=c3(0,0,0),TextStrokeTransparency=0.35,Size=UDim2.fromOffset(180,14),AnchorPoint=Vector2.new(0.5,1),Visible=false,ZIndex=3},gui)
		d.dist=New("TextLabel",{BackgroundTransparency=1,TextColor3=COL_T,Font=Enum.Font.Gotham,TextSize=11,TextStrokeColor3=c3(0,0,0),TextStrokeTransparency=0.4,AnchorPoint=Vector2.new(0.5,0),Size=UDim2.fromOffset(90,13),Visible=false,ZIndex=3},gui)
		return d
	end
	local function hideD(d) d.box.Visible=false d.hpBg.Visible=false d.hp.Visible=false d.name.Visible=false d.dist.Visible=false end
	local function liveOf(m) return m and m.Parent~=nil and m:GetAttribute("ClientCharacterPresentationVisible")~=false end
	local function bodyOf(p)
		local ch=p.Character
		if liveOf(ch) and ch:FindFirstChild("Head") and ch:FindFirstChild("HumanoidRootPart") then return ch end
		local m=WS:FindFirstChild(p.Name)
		if m and m:IsA("Model") and liveOf(m) then return m end
		local cf=WS:FindFirstChild("Characters")
		if cf then m=cf:FindFirstChild(p.Name); if m and liveOf(m) then return m end end
		return nil
	end
	local function bodyPts(b)
		local head,root=b:FindFirstChild("Head"),b:FindFirstChild("HumanoidRootPart")
		if not head or not root then return nil end
		local top=head.Position+Vector3.new(0,head.Size.Y*0.5,0)
		local fy=root.Position.Y-2.8
		local lf,rf=b:FindFirstChild("LeftFoot"),b:FindFirstChild("RightFoot")
		if lf then fy=math.min(fy,lf.Position.Y-lf.Size.Y*0.5) end
		if rf then fy=math.min(fy,rf.Position.Y-rf.Size.Y*0.5) end
		return top,Vector3.new(root.Position.X,fy,root.Position.Z)
	end
	local function enemyOf(team,myTeam)
		if myTeam then return team~=myTeam end
		return team~=nil
	end
	local function scanChars(fn,withMate,withCulled)
		local myTeam=LocalPlayer:GetAttribute("Team")
		local seen={}
		local culled=WS:FindFirstChild("_PVS_CulledCharacters")
		local function isLive(m) return m and m.Parent~=nil and m.Parent~=culled and m:GetAttribute("ClientCharacterPresentationVisible")~=false end
		local function add(b,team,nm,hp,mhp,live)
			if not b or seen[b] then return end
			seen[b]=true
			local en=enemyOf(team,myTeam)
			if en or (withMate and BS.mate and team~=nil) then fn(b,en,nm,hp,mhp,live) end
		end
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LocalPlayer and p:GetAttribute("Dead")~=true and p:GetAttribute("IsSpectating")~=true then
				local hp=tonumber(p:GetAttribute("Health")) or 0
				if hp>0 then
					local b=p.Character
					if b and b.Parent and b:FindFirstChild("Head") and b:FindFirstChild("HumanoidRootPart") then
						local lv=isLive(b)
						if lv or withCulled then add(b,p:GetAttribute("Team"),p.DisplayName~="" and p.DisplayName or p.Name,hp,tonumber(p:GetAttribute("MaxHealth")) or 100,lv) end
					end
				end
			end
		end
		local function scanFolder(cf,live)
			if not cf then return end
			for _,m in ipairs(cf:GetChildren()) do
				if m:IsA("Model") and m:GetAttribute("Bot")==true and m:GetAttribute("Dead")~=true and m:FindFirstChild("Head") and m:FindFirstChild("HumanoidRootPart") then
					if live and m:GetAttribute("ClientCharacterPresentationVisible")==false then continue end
					local hp=tonumber(m:GetAttribute("Health")) or 0
					if hp>0 then add(m,m:GetAttribute("Team"),m.Name,hp,tonumber(m:GetAttribute("MaxHealth")) or 100,live) end
				end
			end
		end
		scanFolder(WS:FindFirstChild("Characters"),true)
		if withCulled then scanFolder(culled,false) end
	end

	local friendCache=setmetatable({},{__mode="k"})
	local function isFriend(plr)
		if not BS.aimFriendCheck then return false end
		local v=friendCache[plr]
		if v==nil then
			friendCache[plr]=false
			task.spawn(function()
				local ok,res=pcall(function() return plr:IsFriendsWith(LocalPlayer.UserId) end)
				friendCache[plr]=ok and res==true
			end)
			return false
		end
		return v
	end
	local function sameTeam(plr)
		if not BS.aimTeamCheck then return false end
		local myTeam=LocalPlayer:GetAttribute("Team")
		local t=plr:GetAttribute("Team")
		return myTeam~=nil and t==myTeam
	end

	local AIM_PARTS={"Head","UpperTorso","LowerTorso","HumanoidRootPart","LeftUpperArm","RightUpperArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg"}
	local function getAimPart(char)
		if not char then return nil end
		if BS.aimPart=="Closest" then
			local cam=WS.CurrentCamera
			if not cam then return char:FindFirstChild("Head") end
			local best,bd=nil,math.huge
			for _,name in ipairs(AIM_PARTS) do
				local p=char:FindFirstChild(name)
				if p and p:IsA("BasePart") then
					local d=(p.Position-cam.CFrame.Position).Magnitude
					if d<bd then best,bd=p,d end
				end
			end
			return best or char:FindFirstChild("Head")
		end
		return char:FindFirstChild(BS.aimPart) or char:FindFirstChild("Head")
	end

	-- [新增] 目标打分（越小越优先）
	local function scoreTarget(b,part,cam,center)
		local s=cam:WorldToViewportPoint(part.Position)
		if s.Z<=0 then return nil end
		local fovDist=(Vector2.new(s.X,s.Y)-center).Magnitude
		if fovDist>BS.fov then return nil end
		local worldDist=(part.Position-cam.CFrame.Position).Magnitude
		local hp=tonumber(b:GetAttribute("Health")) or 100
		if BS.aimPriority=="Distance" then return worldDist
		elseif BS.aimPriority=="Health" then return hp
		else return fovDist end
	end

	local function update()
		local cam=WS.CurrentCamera
		if not cam then return end
		local vp=cam.ViewportSize
		local myTeam=LocalPlayer:GetAttribute("Team")
		local mc=LocalPlayer.Character
		local mr=mc and mc:FindFirstChild("HumanoidRootPart")
		local from=mr and mr.Position or cam.CFrame.Position
		local list={}
		local cxS,cyS=vp.X*0.5,vp.Y*0.5
		local function edgePos(sx,sy)
			local halfW,halfH=vp.X*0.5,vp.Y*0.5
			local mx,my=math.min(26,halfW*0.2),math.min(46,halfH*0.2)
			local dx,dy=sx-cxS,sy-cyS
			if math.abs(dx)<1e-3 and math.abs(dy)<1e-3 then dy=1 end
			local k=math.min((halfW-mx)/math.max(math.abs(dx),1e-3),(halfH-my)/math.max(math.abs(dy),1e-3))
			return cxS+dx*k,cyS+dy*k
		end
		if BS.on then
			scanChars(function(b,enemy,nm,hp,mhp,live)
				local top,bot=bodyPts(b)
				if not top then return end
				local cp=cam.CFrame:PointToObjectSpace(top)
				local on=false
				local sx,sy,ph
				if cp.Z<0 then
					local a=cam:WorldToViewportPoint(top)
					local c=cam:WorldToViewportPoint(bot)
					sx=(a.X+c.X)*0.5; sy=a.Y; ph=c.Y-a.Y
					on=sx>4 and sx<vp.X-4 and sy>4 and (sy+ph)<vp.Y-4 and ph>2
				else
					sx=cxS+cp.X; sy=cyS-cp.Y; ph=64
				end
				local h,w
				if on then h=math.max(ph,8); w=math.max(h*0.5,8)
				else sx,sy=edgePos(sx,sy); h=math.clamp(ph>0 and ph or 64,42,110); w=h*0.5; sy=sy-h*0.5 end
				list[#list+1]={p=b,x=sx-w*0.5,y=sy,w=w,h=h,enemy=enemy,hp=hp,mx=mhp,nm=nm,dist=math.floor((top-from).Magnitude+0.5),live=live}
			end,true,true)
		end
		local used={}
		local now=os.clock()
		for _,e in ipairs(list) do
			local d=pool[e.p]
			if not d then d=mkDraw(); pool[e.p]=d end
			if e.live then poolTime[d]=now
			elseif now-(poolTime[d] or 0)>0.2 then continue end
			used[d]=true
			local col=e.enemy and COL_E or COL_M
			local x,y,w,h=e.x,e.y,e.w,e.h
			if BS.box then
				d.box.Visible=true; d.box.Position=UDim2.fromOffset(x,y); d.box.Size=UDim2.fromOffset(w,h)
				d.stroke.Color=col; d.stroke.Transparency=0
			else d.box.Visible=false end
			if BS.hp then
				local bw=math.clamp(w*0.08,2,4)
				local frac=math.clamp(e.hp/math.max(e.mx,1),0,1)
				d.hpBg.Visible=true; d.hpBg.Position=UDim2.fromOffset(x-bw-3,y); d.hpBg.Size=UDim2.fromOffset(bw,h)
				d.hp.Visible=true; d.hp.Position=UDim2.fromOffset(x-bw-3,y+h*(1-frac)); d.hp.Size=UDim2.fromOffset(bw,h*frac)
				d.hp.BackgroundColor3=Color3.fromRGB(255-180*frac,70+170*frac,80)
			else d.hpBg.Visible=false; d.hp.Visible=false end
			if BS.name then d.name.Visible=true; d.name.Text=e.nm; d.name.Position=UDim2.fromOffset(x+w*0.5,y-1); d.name.TextColor3=col
			else d.name.Visible=false end
			if BS.dist then d.dist.Visible=true; d.dist.Text=tostring(e.dist).."m"; d.dist.Position=UDim2.fromOffset(x+w*0.5,y+h+1)
			else d.dist.Visible=false end
		end
		for _,d in pairs(pool) do if not used[d] then hideD(d); poolTime[d]=nil end end
		if BS.aim then
			ring.Visible=true; ring.Position=UDim2.fromOffset(vp.X*0.5,vp.Y*0.5); ring.Size=UDim2.fromOffset(BS.fov*2,BS.fov*2)
		else ring.Visible=false end
	end

	local invCtrl,weapon,lastShot=nil,nil,0
	local aimHead=nil
	local silentPkt,origSend=nil,nil
	local camCtl,origKick,origSetRec,origPersp=nil,nil,nil,nil
	local rp=RaycastParams.new()
	rp.FilterType=Enum.RaycastFilterType.Exclude
	rp.IgnoreWater=true
	local function looksWeapon(v) return type(v)=="table" and typeof(v.shoot)=="function" end
	local wcache=setmetatable({},{__mode="k"})
	local function zeroCfg(s)
		if type(s)~="table" then return s end
		local n={}
		for k,v in pairs(s) do n[k]=v end
		n.Range=NumberRange.new(0,0); n.PerShot=0; n.MovementMultiplier=0; n.RecoverySpeed=100; n.JumpShotMinimum=0
		return table.freeze(n)
	end
	local function zeroProps(pr)
		local n={}
		for k,v in pairs(pr) do n[k]=v end
		if pr.Spread~=nil then n.Spread=zeroCfg(pr.Spread) end
		if type(pr.FireModes)=="table" then
			local fm={}
			for k,v in pairs(pr.FireModes) do
				if type(v)=="table" then
					local m={}
					for k2,v2 in pairs(v) do m[k2]=v2 end
					if v.Spread~=nil then m.Spread=zeroCfg(v.Spread) end
					fm[k]=table.freeze(m)
				else fm[k]=v end
			end
			n.FireModes=table.freeze(fm)
		end
		return table.freeze(n)
	end
	local function prepWeapon(w)
		local c=wcache[w]
		if c then return c end
		c={props=w.Properties,bullet=w.Bullet,zero=nil}
		local b=c.bullet
		if type(b)=="table" then
			c.ogt=b.getTrueSpread; c.ogf=b.getSpreadForConfig; c.ogb=b.getBaseSpreadForConfig; c.ogm=b.getMovementSpreadForConfig
			b.getTrueSpread=function() if BS.spread then return 0 end local f=c.ogt; return f and f(b) or 0 end
			b.getSpreadForConfig=function(_,cfg) if BS.spread then return 0 end local f=c.ogf; return f and f(b,cfg) or 0 end
			b.getBaseSpreadForConfig=function(_,cfg) if BS.spread then return 0 end local f=c.ogb; return f and f(b,cfg) or 0 end
			b.getMovementSpreadForConfig=function(_,cfg) if BS.spread then return 0 end local f=c.ogm; return f and f(b,cfg) or 0 end
		end
		wcache[w]=c
		return c
	end
	local function applySpread(w)
		local c=prepWeapon(w)
		if BS.spread then
			if not c.zero and type(c.props)=="table" then c.zero=zeroProps(c.props) end
			local z=c.zero or c.props
			if w.Properties~=z then w.Properties=z end
			if type(c.bullet)=="table" and c.bullet.Properties~=z then c.bullet.Properties=z end
		else
			if w.Properties~=c.props then w.Properties=c.props end
			if type(c.bullet)=="table" and c.bullet.Properties~=c.props then c.bullet.Properties=c.props end
		end
	end
	local function restoreWeapons()
		for w,c in pairs(wcache) do
			pcall(function()
				if w.Properties~=c.props then w.Properties=c.props end
				local b=c.bullet
				if type(b)=="table" then
					if b.Properties~=c.props then b.Properties=c.props end
					b.getTrueSpread=c.ogt; b.getSpreadForConfig=c.ogf; b.getBaseSpreadForConfig=c.ogb; b.getMovementSpreadForConfig=c.ogm
				end
				if c.oshoot and w.shoot~=c.oshoot then w.shoot=c.oshoot end
			end)
		end
		wcache={}
	end
	local function validTarget(b,head)
		if not b or not b.Parent or not head or not head.Parent then return false end
		if b:GetAttribute("Dead")==true then return false end
		return b:FindFirstChild("HumanoidRootPart")~=nil
	end
	local function ensureShootHook(w)
		local c=prepWeapon(w)
		if c.oshoot or type(w.shoot)~="function" then return end
		local f=w.shoot
		c.oshoot=f
		w.shoot=function(self,...)
			local head=aimHead
			if not validTarget(head and head.Parent,head) then aimHead=nil; head=nil end
			local hp=head and head.Parent and head.Position
			local cam=WS.CurrentCamera
			if hp and cam then
				local cf=cam.CFrame
				local d=hp-cf.Position
				if d.Magnitude>1e-3 then
					pcall(function() cam.CFrame=CFrame.lookAt(cf.Position,cf.Position+d.Unit) end)
					local ok,res=pcall(f,self,...)
					pcall(function() cam.CFrame=cf end)
					if not ok then error(res,0) end
					return res
				end
			end
			return f(self,...)
		end
	end
	local cfFrame=nil
	local function bindWeapon()
		if not cfFrame then
			local ok,m=pcall(require,RS.MovementV2.Client.CombatFrame)
			if ok and type(m)=="table" then cfFrame=m end
		end
		if invCtrl then return true end
		local ctrlFolder=RS:FindFirstChild("Controllers")
		local mod=ctrlFolder and ctrlFolder:FindFirstChild("InventoryController")
		if not mod then return false end
		local ok,ctrl=pcall(require,mod)
		if not ok or type(ctrl)~="table" then return false end
		invCtrl=ctrl
		local sig=ctrl.OnInventoryItemEquipped
		if type(sig)=="table" and typeof(sig.Connect)=="function" then
			keep(sig:Connect(function(a,b)
				local w=looksWeapon(b) and b or (looksWeapon(a) and a or nil)
				if w then weapon=w end
			end))
		end
		return true
	end
	local function curWeapon() return weapon end
	local function bindCam()
		if camCtl then return true end
		local f=RS:FindFirstChild("Controllers")
		local m=f and f:FindFirstChild("CameraController")
		if not m then return false end
		local ok,cc=pcall(require,m)
		if not ok or type(cc)~="table" then return false end
		camCtl=cc
		if type(cc.weaponKick)=="function" then origKick=cc.weaponKick; cc.weaponKick=function(a,b) if BS.recoil then return end; return origKick(a,b) end end
		if type(cc.setWeaponRecoil)=="function" then origSetRec=cc.setWeaponRecoil; cc.setWeaponRecoil=function(a,b) if BS.recoil then return end; return origSetRec(a,b) end end
		if type(cc.setPerspective)=="function" then origPersp=cc.setPerspective; cc.setPerspective=function(fp,mouse,dist) if BS.unlock then return origPersp(false,mouse,BS.camDist) end; return origPersp(fp,mouse,dist) end end
		return true
	end
	local sendHooked=false
	local function patchShot(payload)
		if type(payload)~="table" then return end
		local cam=WS.CurrentCamera
		local head=aimHead
		if not validTarget(head and head.Parent,head) then aimHead=nil; head=nil end
		local dir=nil
		if head and cam then
			local eye=cam.CFrame.Position
			local d=head.Position-eye
			if d.Magnitude>1e-4 then dir=d.Unit end
		end
		if dir then payload.AimDirection=dir end
		local eye=cam and cam.CFrame.Position
		if type(payload.Bullets)=="table" then
			for _,bl in ipairs(payload.Bullets) do
				if type(bl)=="table" then
					if dir then bl.Direction=dir end
					if eye then bl.Origin=eye end
				end
			end
		elseif dir and eye then
			local props=weapon and weapon.Properties
			local bp=props and tonumber(props.BulletsPerShot) or 1
			bp=math.clamp(math.floor(bp),1,32)
			local arr={}
			for i=1,bp do arr[i]={Origin=eye,Direction=dir} end
			payload.Bullets=arr
		end
	end
	local function installSilent()
		if sendHooked then return end
		local ok,remotes=pcall(require,RS.Database.Security.Remotes)
		if not ok or type(remotes)~="table" then return end
		local inv=remotes.Inventory
		local pkt=inv and inv.ShootWeapon
		if type(pkt)~="table" or type(pkt.Send)~="function" then return end
		origSend=pkt.Send
		local function hookedSend(payload)
			pcall(patchShot,payload)
			return origSend(payload)
		end
		local okSet=pcall(function() pkt.Send=hookedSend end)
		if okSet and pkt.Send==hookedSend then sendHooked=true end
		silentPkt=pkt
	end
	local function fireDirect(w,head)
		if type(w)~="table" then return false end
		if not silentPkt then installSilent() end
		if not silentPkt or type(silentPkt.Send)~="function" then return false end
		if not cfFrame or type(cfFrame.Capture)~="function" then return false end
		if not validTarget(head and head.Parent,head) then return false end
		local cam=WS.CurrentCamera
		if not cam then return false end
		local gen,cmd,vt,vtick,vfrac=cfFrame.Capture()
		if gen==nil or cmd==nil or vtick==nil or vfrac==nil then return false end
		local d=head.Position-cam.CFrame.Position
		if d.Magnitude<1e-4 then return false end
		local seq=(tonumber(w.ShotSeq) or 0)+1
		local payload={
			Generation=gen, MovementCommand=cmd, ViewTick=vtick, ViewFraction=vfrac,
			IsSniperScoped=w.IsSniperScoped==true, IsSecondaryFire=false,
			ShootingHand=w.ShootingHand or "Right", Identifier=w.Identifier, Seq=seq,
			ShotTime=WS:GetServerTimeNow(), AimDirection=d.Unit
		}
		silentPkt.Send(payload)
		w.ShotSeq=seq
		return true
	end
	local function canAct()
		return LocalPlayer:GetAttribute("Dead")~=true and LocalPlayer:GetAttribute("IsSpectating")~=true and (tonumber(LocalPlayer:GetAttribute("Health")) or 0)>0
	end
	local function canSee(b,head,cam)
		local eye=cam.CFrame.Position
		local filt={cam}
		if LocalPlayer.Character then filt[#filt+1]=LocalPlayer.Character end
		rp.FilterDescendantsInstances=filt
		local r=WS:Raycast(eye,head.Position-eye,rp)
		if r==nil or r.Instance==nil then return true end
		return r.Instance:IsDescendantOf(b)
	end
	local function pickTrigger()
		local cam=WS.CurrentCamera
		if not cam then return nil,nil end
		local center=cam.ViewportSize*0.5
		local best,bb,bestScore=nil,nil,nil
		scanChars(function(b,en)
			if not en then return end
			local plr=b:IsA("Player") and b or nil
			if plr then
				if sameTeam(plr) then return end
				if isFriend(plr) then return end
			end
			local part=getAimPart(b)
			local root=b:FindFirstChild("HumanoidRootPart")
			if part and root and validTarget(b,part) and canSee(b,part,cam) then
				local sc=scoreTarget(b,part,cam,center)
				if sc and (not bestScore or sc<bestScore) then best,bb,bestScore=part,b,sc end
			end
		end)
		return best,bb
	end
	local function pickAim()
		local cam=WS.CurrentCamera
		if not cam then return nil end
		local center=cam.ViewportSize*0.5
		local best,bestScore=nil,nil
		scanChars(function(b,en)
			if not en then return end
			local plr=b:IsA("Player") and b or nil
			if plr then
				if sameTeam(plr) then return end
				if isFriend(plr) then return end
			end
			local part=getAimPart(b)
			if part and validTarget(b,part) then
				if BS.wall and not canSee(b,part,cam) then return end
				local sc=scoreTarget(b,part,cam,center)
				if sc and (not bestScore or sc<bestScore) then best,bestScore=part,sc end
			end
		end)
		return best
	end
	local headOrig=setmetatable({},{__mode="k"})
	local visHead=setmetatable({},{__mode="k"})
	local function restoreHead(h,rec)
		pcall(function()
			if h.Parent then
				if h.Size~=rec.s then h.Size=rec.s end
				if h.Transparency~=rec.t then h.Transparency=rec.t end
			end
			if rec.hid then
				for d,t in pairs(rec.hid) do pcall(function() if d.Parent then d.Transparency=t end end) end
				rec.hid=nil
			end
			local v=visHead[h]
			if v then pcall(function() v:Destroy() end); visHead[h]=nil end
		end)
	end
	local function hideHeadParts(h,rec)
		rec.hid=rec.hid or {}
		for _,d in ipairs(h:GetDescendants()) do
			if (d:IsA("Decal") or d:IsA("Texture")) and rec.hid[d]==nil then
				rec.hid[d]=d.Transparency
				pcall(function() d.Transparency=1 end)
			end
		end
	end
	local function applyHeads()
		local m=BS.headOn and math.clamp(tonumber(BS.headScale) or 1,1,5) or 1
		local active={}
		if m>1 then
			local myTeam=LocalPlayer:GetAttribute("Team")
			local uid=LocalPlayer.UserId
			local function addModel(b,team)
				if not b or not b.Parent then return end
				local t=team or b:GetAttribute("Team")
				if not enemyOf(t,myTeam) then return end
				if b:GetAttribute("Dead")==true then return end
				local ow=b:GetAttribute("OwnerUserId")
				if ow==uid then return end
				local h=b:FindFirstChild("Head")
				if h and h:IsA("BasePart") then
					if not headOrig[h] then headOrig[h]={s=h.Size,t=h.Transparency,hid=nil} end
					active[h]=true
				end
			end
			for _,p in ipairs(Players:GetPlayers()) do
				if p~=LocalPlayer and p:GetAttribute("Dead")~=true then addModel(p.Character,p:GetAttribute("Team")) end
			end
			for _,fn in ipairs({"Characters","_PVS_CulledCharacters"}) do
				local f=WS:FindFirstChild(fn)
				if f then
					for _,mo in ipairs(f:GetChildren()) do
						if mo:IsA("Model") and (mo:GetAttribute("Bot")==true or mo:GetAttribute("CharacterType")=="PlayerCustomCharacter") then
							local pl=mo:GetAttribute("OwnerUserId")
							if pl~=uid then addModel(mo,nil) end
						end
					end
				end
			end
		end
		for h,rec in pairs(headOrig) do
			if not h.Parent then
				local v=visHead[h]; if v then pcall(function() v:Destroy() end) end
				visHead[h]=nil; headOrig[h]=nil
			elseif m>1 and active[h] then
				local o=rec.s
				local sz=Vector3.new(math.min(o.X*m,2.95),math.min(o.Y*m,4.15),math.min(o.Z*m,2.95))
				if h.Size~=sz then h.Size=sz end
				local v=visHead[h]
				if not v or not v.Parent then
					local ok,c=pcall(function() return h:Clone() end)
					if ok and c then
						c.Name="BS_VisHead"
						pcall(function()
							c.CanCollide=false; c.CanTouch=false; c.CanQuery=false; c.Massless=true; c.Anchored=false
							c.Size=o; c.Transparency=rec.t; c.CFrame=h.CFrame; c.Parent=h.Parent
						end)
						if c.Parent then v=c; visHead[h]=c end
					end
					hideHeadParts(h,rec)
				end
				pcall(function() if h.Transparency~=1 then h.Transparency=1 end end)
				if v and v.Parent then
					pcall(function()
						if v.Size~=o then v.Size=o end
						v.CFrame=h.CFrame
						if v.Transparency~=rec.t then v.Transparency=rec.t end
					end)
				end
			else restoreHead(h,rec) end
		end
	end
	local wasUnlock=false
	local spinAng=0
	local spinLast=os.clock()
	local function tickCombat(dt)
		if BS.unlock then
			if not camCtl then bindCam() end
			if camCtl and origPersp and (not wasUnlock or LocalPlayer.CameraMode~=Enum.CameraMode.Classic or LocalPlayer.CameraMaxZoomDistance~=BS.camDist or LocalPlayer.CameraMinZoomDistance~=BS.camDist) then
				wasUnlock=true
				pcall(origPersp,false,false,BS.camDist)
			end
		elseif wasUnlock then
			wasUnlock=false
			if origPersp then pcall(origPersp,true,false) end
		end
		if BS.spin then
			local now=os.clock()
			local d=now-spinLast
			spinLast=now
			local ch=LocalPlayer.Character
			local r=ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
			if r and r:IsA("BasePart") then
				spinAng=(spinAng+BS.spinSpd*d)%360
				r.CFrame=CFrame.new(r.Position)*CFrame.Angles(0,math.rad(spinAng),0)
			end
		else spinLast=os.clock() end
		local _=dt
	end
	local CharMod,Buttons,btnSprint
	local hookedChar,origSample=nil,nil
	local function getCharObj()
		if not CharMod then
			local ok,m=pcall(require,RS.Controllers.CharacterController.LocalCharacter)
			if ok and type(m)=="table" then CharMod=m end
		end
		if not CharMod or type(CharMod.getCurrentCharacter)~="function" then return nil end
		local ok,c=pcall(CharMod.getCurrentCharacter)
		if ok and type(c)=="table" then return c end
		return nil
	end
	local function hookChar()
		local co=getCharObj()
		if not co or co==hookedChar then return end
		if type(co.SampleInput)~="function" then return end
		if not Buttons then
			local ok,m=pcall(require,RS.MovementV2.Buttons)
			if ok and type(m)=="table" then Buttons=m; btnSprint=m.Sprint end
		end
		local orig=co.SampleInput
		co.SampleInput=function(self,ctx)
			local r=orig(self,ctx)
			if type(r)~="table" then return r end
			pcall(function()
				local mv=r.Move
				if typeof(mv)~="Vector2" then mv=Vector2.zero end
				local yaw=tonumber(r.LookYaw) or 0
				local head=aimHead
				local hp=head and head.Parent and head.Position
				local cam=WS.CurrentCamera
				local speedOn=BS.speed and btnSprint
				if speedOn then
					r.Buttons=bit32.bor(r.Buttons or 0,btnSprint)
					if not (hp and cam) and mv.Magnitude>0.05 then
						if mv.Y>-0.05 then
							local wd=CFrame.Angles(0,yaw,0):VectorToWorldSpace(Vector3.new(mv.X,0,mv.Y))
							if wd.Magnitude>1e-4 then
								local ny=math.atan2(-wd.X,-wd.Z)
								local dy=ny-yaw; dy=math.atan2(math.sin(dy),math.cos(dy))
								local c,sn=math.cos(dy),math.sin(dy)
								r.Move=Vector2.new(mv.X*c-mv.Y*sn,mv.X*sn+mv.Y*c)
								r.LookYaw=ny; yaw=ny; mv=r.Move
							end
						end
					end
				end
				if hp and cam then
					local d=hp-cam.CFrame.Position
					local m=d.Magnitude
					if m>1e-3 then
						local ny=math.atan2(-d.X,-d.Z)
						local dy=ny-yaw; dy=math.atan2(math.sin(dy),math.cos(dy))
						local c,sn=math.cos(dy),math.sin(dy)
						r.Move=Vector2.new(mv.X*c-mv.Y*sn,mv.X*sn+mv.Y*c)
						r.LookYaw=ny
						r.VerticalLook=math.clamp(d.Y/m,-1,1)
						yaw=ny
					end
				end
				if BS.slip and not speedOn then
					local vx,vz=0,0
					local gv=self.GlobalVelocity
					if typeof(gv)=="Vector3" then vx,vz=gv.X,gv.Z end
					local spd=math.sqrt(vx*vx+vz*vz)
					if spd>1.4 and self.OnGround==true then
						local ca,sa=math.cos(yaw),math.sin(yaw)
						local lm=Vector2.new(vx*ca-vz*sa,vx*sa+vz*ca)
						if lm.Magnitude>0.05 then
							local cur=r.Move
							if cur.Magnitude<0.12 then if spd>1.4 then r.Move=lm.Unit*-1 end
							elseif spd>6 and cur.Unit:Dot(lm.Unit)<-0.1 then r.Move=lm.Unit*-1 end
						end
					end
				end
			end)
			return r
		end
		hookedChar=co
		origSample=orig
	end

	-- 自动换弹 / 瞬间换弹 / 跳过换弹
	local function doReload(w)
		if not w then return end
		local props=w.Properties
		if type(props)~="table" then return end
		local rounds=tonumber(w.Rounds) or 0
		local cap=tonumber(w.Capacity) or tonumber(props.Rounds) or tonumber(props.MagazineSize) or 0
		if BS.skipReload then
			if cap>0 and rounds>=cap then return end
			pcall(function()
				if cap>0 then w.Rounds=cap end
				if type(w.FinishReload)=="function" then w:FinishReload() end
				if type(w.SetReloading)=="function" then w:SetReloading(false) end
				w.IsReloading=false
				w.RechargeStartTime=0
			end)
			return
		end
		if not BS.autoReload and not BS.instaReload then return end
		if w.IsReloading or w.IsShooting then return end
		if rounds>1 then return end
		pcall(function()
			if type(w.reload)=="function" then w:reload()
			elseif type(w.Reload)=="function" then w:Reload()
			elseif type(w.StartReload)=="function" then w:StartReload() end
		end)
	end
	local animHookInstalled=false
	local function installAnimHook()
		if animHookInstalled then return end
		local ok,m=pcall(require,RS.Classes.WeaponComponent.Classes.Viewmodel.Classes.Animation)
		if not ok or type(m)~="table" or type(m.play)~="function" then return end
		local orig=m.play
		m.play=function(self,name,...)
			local tr=orig(self,name,...)
			if BS.instaReload and tr and type(name)=="string" and name:find("^Reload") then
				pcall(function() tr:AdjustSpeed(100) end)
			end
			return tr
		end
		animHookInstalled=true
	end

	keep(RunService.Heartbeat:Connect(function()
		installSilent()
		hookChar()
		installAnimHook()
		if not canAct() then aimHead=nil; return end
		if not invCtrl then bindWeapon() end
		if not camCtl then bindCam() end
		local w=curWeapon()
		if w then applySpread(w); ensureShootHook(w) end
		doReload(w)
		local th=nil
		if BS.aim then th=pickAim() end
		if BS.trig then
			local tt=pickTrigger()
			if tt then th=tt end
		end
		aimHead=th
		if not BS.trig or not th then return end
		if type(w)~="table" then return end
		local props=w.Properties
		if type(props)~="table" then return end
		if w.IsEquipped==false or w.IsReloading==true or w.IsDestroyed==true then return end
		local rounds=tonumber(w.Rounds)
		if rounds and rounds<=0 then return end
		local fr=math.max(tonumber(props.FireRate) or 0.1,0.05)
		local now=os.clock()
		if now-lastShot<fr then return end
		lastShot=now
		pcall(fireDirect,w,th)
	end))

	task.spawn(function()
		for _=1,60 do
			if bindWeapon() and bindCam() then break end
			task.wait(1)
		end
	end)
	keep(RunService.RenderStepped:Connect(function(dt)
		pcall(update)
		pcall(applyHeads)
		pcall(tickCombat,dt)
	end))
	keep(Players.PlayerRemoving:Connect(function(p)
		local d=pool[p]
		if d then
			pool[p]=nil
			d.box:Destroy(); d.hpBg:Destroy(); d.hp:Destroy(); d.name:Destroy(); d.dist:Destroy()
		end
	end))

	local function cleanupAll()
		local function release(h)
			local k=typeof(h)
			if k=="thread" then pcall(task.cancel,h)
			elseif k=="RBXScriptConnection" then pcall(function() if h.Connected then h:Disconnect() end end) end
		end
		local steps={
			function()
				if Toggles then
					for _,t in Toggles do
						if t and t.Value==true and t.SetValue then pcall(t.SetValue,t,false) end
					end
				end
			end,
			function()
				for k,v in pairs(BS) do if type(v)=="boolean" then BS[k]=false end end
				BS.aimTeamCheck=true
				BS.aimPart="Head"
				BS.aimPriority="Distance"
			end,
			function()
				if hookedChar and origSample then hookedChar.SampleInput=origSample end
				hookedChar=nil; origSample=nil; aimHead=nil
			end,
			function() BS.headOn=false; applyHeads() end,
			function() restoreWeapons() end,
			function()
				if camCtl then
					if origKick then camCtl.weaponKick=origKick end
					if origSetRec then camCtl.setWeaponRecoil=origSetRec end
					if origPersp then camCtl.setPerspective=origPersp; pcall(origPersp,true,false) end
				end
			end,
			function()
				if silentPkt and origSend then silentPkt.Send=origSend end
				sendHooked=false; silentPkt=nil; origSend=nil
			end,
			function()
				for i=#conns,1,-1 do local c=conns[i]; conns[i]=nil; release(c) end
				conns={}
			end,
			function()
				for k,d in pairs(pool) do
					pcall(function() d.box:Destroy(); d.hpBg:Destroy(); d.hp:Destroy(); d.name:Destroy(); d.dist:Destroy() end)
					poolTime[d]=nil; pool[k]=nil
				end
			end,
			function() if ring then ring:Destroy(); ring=nil end end,
			function() if gui then gui:Destroy(); gui=nil end end,
			function()
				local pg=LocalPlayer:FindFirstChild("PlayerGui")
				for _,host in ipairs({pg,CoreGui}) do
					if host then
						for _,n in ipairs({"BS_ESP","TopBorderCharacter","SkinHubErrorToast","SkinHubFadeOverlay","SkinHubCustomCursor","SkinHubESPTags","SkinHubLanguagePicker"}) do
							local inst=host:FindFirstChild(n)
							if inst then pcall(function() inst:Destroy() end) end
						end
					end
				end
			end,
			function()
				if Library then
					local sg=Library.ScreenGui
					if sg then
						if type(Library)=="table" and type(Library.Destroy)=="function" then pcall(function() Library:Destroy() end) end
						if sg.Parent then pcall(function() sg:Destroy() end) end
					end
				end
			end,
			function()
				if L.watermark and L.watermark.Destroy then pcall(function() L.watermark:Destroy() end); L.watermark=nil end
			end,
			function()
				if L._themeWatchConns then
					for _,c in ipairs(L._themeWatchConns) do release(c) end
					L._themeWatchConns={}
				end
			end,
			function()
				getgenv().BS_CLEAN=nil
				getgenv().SkinHubCleanupAll=nil
				getgenv().SkinHubLoaded=nil
				getgenv().SkinHubInstance=nil
				getgenv().SkinHubDisableHighlights=nil
			end
		}
		for _,f in ipairs(steps) do pcall(f) end
	end
	getgenv().BS_CLEAN=cleanupAll
	getgenv().SkinHubCleanupAll=cleanupAll
	Library:OnUnload(cleanupAll)
end
local MenuGroup = Tabs.Settings:AddGroupbox({ Side = "Left", Name = "菜单" })
do
	local CompactModeToggle = MenuGroup:AddCheckbox("CompactMode", { Text = "紧凑侧边栏 / Compact Sidebar", Default = false,
		["Callback"] = function(value) pcall(function() Window:SetCompact(value) end) end }) or Toggles.CompactMode
	if CompactModeToggle then
		CompactModeToggle:OnChanged(function() pcall(function() Window:SetCompact(CompactModeToggle.Value) end) end)
	end
end
MenuGroup:AddButton("卸载脚本", function()
	pcall(function()
		if Toggles then
			for _, toggle in Toggles do
				if toggle and toggle.Value == true and toggle.SetValue then pcall(function() toggle:SetValue(false) end) end
			end
		end
	end)
	Library:Unload()
end)
MenuGroup:AddLabel("菜单快捷键"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind
pcall(function()
	local BackgroundGroup = Tabs.Settings:AddGroupbox({ Side = "Left", Name = "背景图设置" })
	BackgroundGroup:AddDropdown("BackgroundImageDropdown", { Text = "选择背景图片", Values = { "图1", "图2", "无背景" }, Default = 1, Multi = false, Searchable = false,
		["Callback"] = function(Value)
			local url
			if Value == "图1" then url = "https://aka.doubaocdn.com/s/jn0SUgLVob"
			elseif Value == "图2" then url = "https://chaton-images.s3.us-east-2.amazonaws.com/YvudrmtpgyXGDtruTUdjSczuhDWoBLhnMVgW8n6aDP2hdQwYPHQNzOoc7bQqkvFI_1826x1200x657016.jpeg" end
			if url ~= "" then pcall(function() Window:SetBackgroundImage(url) end) end
		end })
end)
pcall(function()
	local CURSOR_IMAGE = "rbxassetid://11780968239"
	local cursorGui, cursorConn
	local cursorEnabled = true
	local function buildCustomCursor()
		if cursorConn then pcall(function() cursorConn:Disconnect() end); cursorConn = nil end
		if cursorGui then pcall(function() cursorGui:Destroy() end); cursorGui = nil end
		pcall(function() UserInputService.MouseIconEnabled = true end)
		if not cursorEnabled then return end
		local sg = New("ScreenGui", { Name = "SkinHubCustomCursor", DisplayOrder = 99999, IgnoreGuiInset = true, ResetOnSpawn = false })
		local parented = false
		pcall(function() if gethui then sg.Parent = gethui(); parented = true end end)
		if not parented then pcall(function() sg.Parent = game:GetService("CoreGui"); parented = true end) end
		if not parented then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end
		cursorGui = sg
		New("ImageLabel", { Name = "CursorImage", BackgroundTransparency = 1, Image = CURSOR_IMAGE, Size = UDim2.new(0, 35, 0, 35), AnchorPoint = Vector2.new(0.5, 0.5) }, sg)
		pcall(function() UserInputService.MouseIconEnabled = false end)
		cursorConn = RunService.RenderStepped:Connect(function()
			if not cursorGui then return end
			pcall(function()
				UserInputService.MouseIconEnabled = false
				local m = UserInputService:GetMouseLocation()
				local i = cursorGui:FindFirstChild("CursorImage")
				if i then i.Position = UDim2.new(0, m.X, 0, m.Y) end
			end)
		end)
	end
	MenuGroup:AddCheckbox("CustomCursorToggle", { Text = "启用光标", Default = true,
		["Callback"] = function(v) cursorEnabled = v; buildCustomCursor() end })
	buildCustomCursor()
end)
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder("MyScriptTheme")
SaveManager:SetFolder("MyScriptConfig")
pcall(function()
	ThemeManager:SetDefaultTheme({ FontColor = "ffffff", MainColor = "18181d", AccentColor = "e1e1e8", BackgroundColor = "0b0b0e", OutlineColor = "2a2a32", BackgroundImage = "", FontFace = "RobotoMono" })
end)
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
Library.CornerRadius = 10
if Options.FontFace then Options.FontFace:SetValue("RobotoMono") end
Library:UpdateColorsUsingRegistry()
function L.fixInputColors(root)
	local _sc4 = root or Library and Library.ScreenGui
	root = _sc4
	if not _sc4 then return end
	local scheme = Library.Scheme
	local field = scheme.MainColor:Lerp(Color3.new(1, 1, 1), 0.18)
	local font = scheme.FontColor
	local function paint(inst)
		if inst:IsA("TextBox") then
			inst.BackgroundColor3 = field; inst.BackgroundTransparency = 0; inst.TextColor3 = font
			pcall(function() inst.PlaceholderColor3 = font:Lerp(field, 0.45) end)
		else
			if (inst:IsA("Frame") or inst:IsA("TextButton")) and inst.Name:lower():find("dropdown", 1, true) then
				inst.BackgroundColor3 = field; inst.BackgroundTransparency = 0
				if inst:IsA("TextButton") then inst.TextColor3 = font end
				for _, child in inst:GetDescendants() do
					if child:IsA("TextLabel") or child:IsA("TextButton") then child.TextColor3 = font end
				end
			end
		end
	end
	for _, inst in root:GetDescendants() do pcall(paint, inst) end
end
task.defer(function()
	L.fixInputColors()
	if Library.ScreenGui then
		Library.ScreenGui.DescendantAdded:Connect(function(inst) task.defer(function() L.fixInputColors(inst) end) end)
	end
	local token = 0
	local function recolorSoon()
		token = token + 1
		local mine = token
		task.delay(0.4, function() if mine == token then L.fixInputColors() end end)
	end
	for _, key in { "MainColor", "BackgroundColor", "FontColor" } do
		if Options[key] and Options[key].OnChanged then Options[key]:OnChanged(recolorSoon) end
	end
end)
local function findTitleLabel()
	local _sc4 = Library.Window and Library.Window.MainFrame
	local mf = _sc4
	if not _sc4 then return nil end
	for _, d in mf:GetDescendants() do
		if d:IsA("TextLabel") and d.Text then
			if d.Text == "Skin HUB v5.1" or d.Text:find("Skin HUB") then return d end
		end
	end
	return nil
end
task.spawn(function()
	local label
	repeat label = findTitleLabel(); if not label then task.wait(0.2) end until label
	label.FontFace = Font.fromEnum(Enum.Font.SciFi)
	label.TextSize = 22
	local grad = label:FindFirstChildOfClass("UIGradient")
	if not grad then grad = Instance.new("UIGradient"); grad.Parent = label end
	grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 220, 255)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(200, 245, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(140, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 220, 255)) })
	grad.Rotation = 0
	label.TextStrokeColor3 = Color3.fromRGB(30, 120, 200)
	label.TextStrokeTransparency = 0.3
	local t0 = tick_()
	while label and label.Parent do
		grad.Rotation = (tick_() - t0) * 60 % 360
		RunService.RenderStepped:Wait()
	end
end)
L._themeWatchConns = L._themeWatchConns or {}
Library:UpdateColorsUsingRegistry()
do
	local ACCENT = Library.Scheme.AccentColor
	local OUTLINE = Library.Scheme.OutlineColor
	local MAIN = Library.Scheme.MainColor
	local BG = Library.Scheme.BackgroundColor
	local BORDER_GLOW = Color3.fromRGB(math.min(255, OUTLINE.R * 255 + 30), math.min(255, OUTLINE.G * 255 + 30), math.min(255, OUTLINE.B * 255 + 45))
	local HOVER_BG = Color3.fromRGB(math.min(255, MAIN.R * 255 + 12), math.min(255, MAIN.G * 255 + 12), math.min(255, MAIN.B * 255 + 18))
	local function ensure(cls, parent)
		local e = parent:FindFirstChildOfClass(cls)
		if not e then e = Instance.new(cls); e.Parent = parent end
		return e
	end
	local function setGradient(inst, c1, c2, rot)
		local g = ensure("UIGradient", inst); g.Color = ColorSequence.new(c1, c2); g.Rotation = rot or 90
	end
	local function setStroke(inst, color, thickness, transparency)
		local s = ensure("UIStroke", inst); s.Color = color; s.Thickness = thickness or 1; s.Transparency = transparency or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		return s
	end
	local function setCorner(inst, radius)
		local c = ensure("UICorner", inst); c.CornerRadius = UDim.new(0, radius); return c
	end
	local function beautify(inst)
		if not inst.Parent then return end
		if inst:IsA("TextButton") and inst.Size.X.Scale == 1 and inst.Size.Y.Offset >= 34 and inst.Size.Y.Offset <= 44 then
			if not inst:GetAttribute("SkinHub_Tab") then
				inst:SetAttribute("SkinHub_Tab", true)
				setStroke(inst, BORDER_GLOW, 1, 0.55)
				setGradient(inst, MAIN, Color3.fromRGB(math.min(255, MAIN.R * 255 + 8), math.min(255, MAIN.G * 255 + 8), math.min(255, MAIN.B * 255 + 14)), 90)
			end
			return
		end
		if (inst:IsA("TextButton") or inst:IsA("TextBox")) and inst.Size.Y.Offset >= 18 and inst.Size.Y.Offset <= 25 and inst.BackgroundTransparency < 1 and inst.BackgroundColor3 ~= Color3.new(1, 1, 1) then
			if not inst:GetAttribute("SkinHub_Ctrl") then
				inst:SetAttribute("SkinHub_Ctrl", true)
				setCorner(inst, 6); setStroke(inst, OUTLINE, 1, 0.1)
				if inst.BackgroundColor3 == MAIN or inst.BackgroundColor3 == BG then
					setGradient(inst, inst.BackgroundColor3, Color3.fromRGB(math.min(255, inst.BackgroundColor3.R * 255 + 10), math.min(255, inst.BackgroundColor3.G * 255 + 10), math.min(255, inst.BackgroundColor3.B * 255 + 16)), 90)
				end
				local baseColor = inst.BackgroundColor3
				inst.MouseEnter:Connect(function() if inst:GetAttribute("SkinHub_Dis") then return end; TweenService:Create(inst, TweenInfo.new(0.15), { BackgroundColor3 = HOVER_BG }):Play() end)
				inst.MouseLeave:Connect(function() if inst:GetAttribute("SkinHub_Dis") then return end; TweenService:Create(inst, TweenInfo.new(0.15), { BackgroundColor3 = baseColor }):Play() end)
			end
			return
		end
		if inst:IsA("Frame") and inst.BackgroundTransparency == 0 then
			local corner = inst:FindFirstChildOfClass("UICorner")
			if corner and inst:FindFirstChildOfClass("UIStroke") and not inst:GetAttribute("SkinHub_Box") then
				inst:SetAttribute("SkinHub_Box", true)
				local s = inst:FindFirstChildOfClass("UIStroke")
				if s then s.Color = BORDER_GLOW; s.Transparency = 0.55; s.Thickness = 1 end
			end
		end
	end
	task.defer(function()
		local sg = Library.ScreenGui
		if not sg then return end
		for _, inst in sg:GetDescendants() do pcall(beautify, inst) end
		table.insert(L._themeWatchConns, sg.DescendantAdded:Connect(function(inst) task.defer(function() pcall(beautify, inst) end) end))
	end)
end
for _, opt in pairs(Options) do
	if type(opt) == "table" and opt.Type == "KeyPicker" and not opt.SkinHubBlankNone then
		opt.SkinHubBlankNone = true
		local update = opt.Update
		function opt.Update(self, ...)
			if self.Value == "None" then self.DisplayValue = "" end
			return update(self, ...)
		end
		opt:Update()
	end
end