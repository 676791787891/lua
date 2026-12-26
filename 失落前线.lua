--!native
if type(getgenv) == "function" and type(getgenv().__LF_FEATURE_STOP) == "function" then pcall(getgenv().__LF_FEATURE_STOP) end
L = {}
L.cfg = { esp = false, team = true, reload = false, norecoil = false }
L.conns = {}
L.badScriptNames = { ["llIIllIIIIIIIlllllIIlllllIlllIIIIIlIIlIIIllllIIlllIllIlIIIlI"] = true, ["IllllIlIIlIlIlIllIllIIIIIlIIIlllllllIllIIlIIlIIIlIIIlIIlIlIl"] = true }
L.badMarkers = { "UGCValidationService", "we28fb4vsd2wrr", "grt4g4g4gtg4tv" }
L.noop = function() end
L.getEnv = function() local ok, env = pcall(function() if type(getgenv) == "function" then return getgenv() end return _G end) if ok and type(env) == "table" then return env end return _G end
L.isBadScript = function(inst) if not inst:IsA("LocalScript") then return false end if L.badScriptNames[inst.Name] then return true end local ok, src = pcall(function() return inst.Source end) if ok and type(src) == "string" then for i = 1, #L.badMarkers do if string.find(src, L.badMarkers[i], 1, true) then return true end end end return false end
L.purge = function(root) if not root then return end local ok, list = pcall(function() return root:GetDescendants() end) if not ok or type(list) ~= "table" then return end for i = 1, #list do local d = list[i] if L.isBadScript(d) then pcall(function() d:Destroy() end) end end end
L.getOth = function() local ok, env = pcall(function() if type(getgenv) == "function" then return getgenv() end return nil end) if ok and type(env) == "table" and type(env.oth) == "table" then return env.oth end local ok2, o = pcall(function() return oth end) if ok2 and type(o) == "table" then return o end return nil end
L.othApi = L.getOth()
L.hookMeta = function(obj, field, wrapper) if L.othApi and type(L.othApi.hook) == "function" and type(getrawmetatable) == "function" then local okmt, mt = pcall(getrawmetatable, obj) if okmt and type(mt) == "table" then local mm = rawget(mt, field) if type(mm) == "function" then local ok, prev = pcall(L.othApi.hook, mm, wrapper) if ok and type(prev) == "function" then return prev end end end end if type(hookmetamethod) == "function" then local w = wrapper if type(newcclosure) == "function" then local okc, cc = pcall(newcclosure, wrapper) if okc and type(cc) == "function" then w = cc end end local ok, prev = pcall(hookmetamethod, obj, field, w) if ok and type(prev) == "function" then return prev end end return nil end
L.ac = function()
	local ENV = L.getEnv()
	if ENV.__LF_AC_BYPASS_LOADED then return end
	ENV.__LF_AC_BYPASS_LOADED = true
	local RS = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local GuiService = game:GetService("GuiService")
	L.purge(RS)
	if Players.LocalPlayer then L.purge(Players.LocalPlayer:FindFirstChild("PlayerGui")) end
	pcall(function() game.DescendantAdded:Connect(function(d) if d:IsA("LocalScript") and L.isBadScript(d) then pcall(function() d:Destroy() end) end end) end)
	local execEnv = nil
	if type(getfenv) == "function" then pcall(function() execEnv = getfenv(1) end) end
	local hasCheckCaller = type(checkcaller) == "function"
	local function isExecutorCaller()
		if hasCheckCaller then local ok, res = pcall(checkcaller) if ok then return res == true end end
		if execEnv ~= nil and type(getfenv) == "function" then local ok, e = pcall(getfenv, 2) if ok and e ~= nil then return e == execEnv end end
		return true
	end
	local oldNamecall = nil
	local function onNamecall(self, ...)
		local method = nil
		if type(getnamecallmethod) == "function" then method = getnamecallmethod() end
		if method then
			if self == game then
				if method == "FindService" then local a = ... if a == "UGCValidationService" then return nil end
				elseif method == "GetService" then local a = ... if a == "CoreGui" and not isExecutorCaller() then return nil end end
			elseif self == GuiService then
				if method == "CloseInspectMenu" or method == "InspectPlayerFromHumanoidDescription" then return nil end
			end
		end
		if oldNamecall then return oldNamecall(self, ...) end
	end
	oldNamecall = L.hookMeta(game, "__namecall", onNamecall)
	local function hookGuiMethod(name)
		local ok, fn = pcall(function() return GuiService[name] end)
		if not ok or type(fn) ~= "function" then return false end
		if L.othApi and type(L.othApi.hook) == "function" then local okh, prev = pcall(L.othApi.hook, fn, L.noop) if okh and type(prev) == "function" then return true end end
		if type(hookfunction) == "function" then local okh, prev = pcall(hookfunction, fn, L.noop) if okh and type(prev) == "function" then return true end end
		return false
	end
	local hookedGuiMethod = 0
	if hookGuiMethod("CloseInspectMenu") then hookedGuiMethod = hookedGuiMethod + 1 end
	if hookGuiMethod("InspectPlayerFromHumanoidDescription") then hookedGuiMethod = hookedGuiMethod + 1 end
	if hookedGuiMethod < 2 then
		local oldIndex = nil
		local function onIndex(self, key)
			if self == GuiService and (key == "CloseInspectMenu" or key == "InspectPlayerFromHumanoidDescription") then return L.noop end
			if oldIndex then return oldIndex(self, key) end
		end
		oldIndex = L.hookMeta(game, "__index", onIndex)
	end
	pcall(function()
		local loaderInst = RS:FindFirstChild("lIIIlIIllIIlllIIIlllllIIlIIIIIlllIIIlIlllIllllIlIIIllIlIIIIl")
		if not loaderInst then ENV.__LF_AC_MUTE_ERR = true return end
		local loader = require(loaderInst)
		local net = loader.import("IllIIllIllIlIIIlIIllIlIIIIlIllllllIllIllIIlIllIIIlllllIlIIll")
		local defs = loader.import("lIllIIlIllIIIIlllIlIlIlllllllllIIlIIIIlIllIIIIIIlIIlllllIlIl")
		local function mute(name)
			local ok, pkt = pcall(function() return net(defs.get(name)) end)
			if ok and type(pkt) == "table" then rawset(pkt, "Fire", L.noop) rawset(pkt, "FireServer", L.noop) return true end
			return false
		end
		if not mute("grt4g4g4gtg4tv") then ENV.__LF_AC_MUTE_ERR = true end
		if not mute("we28fb4vsd2wrr") then ENV.__LF_AC_MUTE_ERR = true end
	end)
end
L.mk = function(class, props, parent)
	local ok, inst = pcall(Instance.new, class)
	if not ok or not inst then return nil end
	if props then for k, v in pairs(props) do pcall(function() inst[k] = v end) end end
	if parent then pcall(function() inst.Parent = parent end) end
	return inst
end
L.keep = function(conn) if conn then L.conns[#L.conns + 1] = conn end return conn end
L.c3 = Color3.fromRGB
L.ENEMY = L.c3(255, 68, 68)
L.ALLY = L.c3(74, 158, 255)
L.hls = {}
L.hlAny = false
L.clearHL = function()
	for plr, rec in pairs(L.hls) do pcall(function() if rec and rec.h then rec.h:Destroy() end end) end
	L.hls = {}
	L.hlAny = false
end
L.syncHL = function()
	L.hlAny = true
	local seen = {}
	local plist = L.Players:GetPlayers()
	for i = 1, #plist do
		local plr = plist[i]
		if plr ~= L.LP then
			local ch = plr.Character
			local alive = false
			if ch and ch.Parent then
				local hum = ch:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then alive = true end
			end
			local rec = L.hls[plr]
			if alive then
				seen[plr] = true
				local col = (L.cfg.team and L.isAlly(plr)) and L.ALLY or L.ENEMY
				if not rec or rec.ch ~= ch or not rec.h or rec.h.Parent == nil then
					if rec and rec.h then pcall(function() rec.h:Destroy() end) end
					local h = L.mk("Highlight", { Name = "spectateHighlight", Adornee = ch, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.74, OutlineTransparency = 0, FillColor = col, OutlineColor = col, Parent = ch })
					if h then L.hls[plr] = { h = h, ch = ch } end
				else
					pcall(function() rec.h.FillColor = col rec.h.OutlineColor = col rec.h.Adornee = ch rec.h.Enabled = true end)
				end
			else
				if rec and rec.h then pcall(function() rec.h:Destroy() end) end
				L.hls[plr] = nil
			end
		end
	end
	for plr, rec in pairs(L.hls) do
		if not seen[plr] then
			pcall(function() if rec and rec.h then rec.h:Destroy() end end)
			L.hls[plr] = nil
		end
	end
end
L.setup = function()
	L.Players = game:GetService("Players")
	L.RS = game:GetService("ReplicatedStorage")
	L.Run = game:GetService("RunService")
	L.UIS = game:GetService("UserInputService")
	L.LP = L.Players.LocalPlayer
	L.reg = nil
	local okr, regmod = pcall(require, L.RS:FindFirstChild("llIlIIlIllIlllIlIIlIlIIlllIIIlllIlIllllIIllIlllIlllIlIllIlII"))
	if okr and type(regmod) == "table" then L.reg = regmod end
	L.holder = (type(gethui) == "function" and gethui()) or nil
	if not L.holder then L.holder = L.LP:WaitForChild("PlayerGui") end
	L.teamOf = function(plr)
		if L.reg then
			local ok, info = pcall(L.reg.getPlayer, plr)
			if ok and type(info) == "table" and info.team then return info.team end
		end
		local ok2, team = pcall(function() return plr.Team and plr.Team.Name or nil end)
		if ok2 and team and team ~= "" then return team end
		return nil
	end
	L.myTeam = function()
		if L.reg then
			local ok, c = pcall(L.reg.getclient)
			if ok and type(c) == "table" and c.team then return c.team end
		end
		local ok2, t = pcall(function() return L.LP.Team and L.LP.Team.Name or nil end)
		if ok2 and t and t ~= "" then return t end
		return nil
	end
	L.isAlly = function(plr)
		local a = L.myTeam()
		if not a then return false end
		local b = L.teamOf(plr)
		return b ~= nil and a == b
	end
	L.cls = nil
	L.w = nil
	L.lastScan = 0
	local okc, cls = pcall(require, L.RS:FindFirstChild("lIllIIIIIlllIIlIlIIlIlllIIIlIIIlIIllllllIIlIlIIIIlIIIlIIllll"))
	if okc and type(cls) == "table" then
		L.cls = cls
		pcall(function()
			if rawget(cls, "__lf_orig_fire") == nil then rawset(cls, "__lf_orig_fire", rawget(cls, "fire")) end
			local of = rawget(cls, "__lf_orig_fire")
			if type(of) == "function" then
				if rawget(cls, "__lf_fire_hook") == nil then rawset(cls, "__lf_fire_hook", function(self, ...) if type(getgenv) == "function" then local e = getgenv() if type(e) == "table" then e.__LF_LASTW = self end end return of(self, ...) end) end
				rawset(cls, "fire", rawget(cls, "__lf_fire_hook"))
			end
		end)
	end
	L.getWeapon = function(now)
		local cam = workspace.CurrentCamera
		local function valid(w)
			if not w or type(w) ~= "table" or rawget(w, "ammo") == nil or rawget(w, "instance") == nil then return false end
			local inst = rawget(w, "instance")
			if not inst or not inst.Parent or not cam then return false end
			local ok = false
			pcall(function() ok = inst:IsDescendantOf(cam) end)
			return ok
		end
		local w = L.w
		if valid(w) then return w end
		local env = L.getEnv()
		local hw = env.__LF_LASTW
		if valid(hw) then L.w = hw return hw end
		if now and now - (L.lastScan or 0) < 1.0 then return nil end
		if now then L.lastScan = now end
		if type(getgc) ~= "function" then return nil end
		local ok, list = pcall(getgc, true)
		if not ok or type(list) ~= "table" then return nil end
		for i = 1, #list do
			local t = list[i]
			if type(t) == "table" and rawget(t, "ammo") ~= nil and rawget(t, "loadout_index") ~= nil and rawget(t, "stats") ~= nil then
				local inst = rawget(t, "instance")
				if inst ~= nil and inst.Parent then
					local okv, isInst = pcall(typeof, inst)
					if okv and isInst == "Instance" then
						local okd = false
						pcall(function() okd = inst:IsDescendantOf(cam) end)
						if okd then L.w = t return t end
					end
				end
			end
		end
		return nil
	end
	L.reloadTick = function(w)
		local a = w.ammo
		if not a then return end
		local reloading = w.reloading == true
		local canFireOk, canFire = pcall(function() return a:canFire() end)
		if not canFireOk then return end
		if reloading or not canFire then
			local okr2, canReload = pcall(function() return a:canReload() end)
			if okr2 and canReload then
				if w.animations and w.animations.reload then pcall(function() w.animations.reload:Stop() end) end
				pcall(function() w:setReloading(false) end)
				pcall(function() a:reload() end)
				pcall(function() w:setProjectileVisible(true, true) end)
				w.empty = false
				w.boltBack = false
				pcall(function() a:update() end)
			elseif reloading then
				if w.animations and w.animations.reload then pcall(function() w.animations.reload:Stop() end) end
				pcall(function() w:setReloading(false) end)
			end
		end
	end
	L.recoilMod = nil
	L.recoilOrigNew = nil
	L.effectMod = nil
	L.effectBoltOrig = nil
	L.kickback = nil
	L.importMod = function(name)
		local inst = L.RS:FindFirstChild(name)
		if not inst then return nil end
		local ok, m = pcall(require, inst)
		if ok and type(m) == "table" then return m end
		return nil
	end
	L.shotPkt = nil
	L.shotOrig = nil
	L.shotWrap = nil
	L.fixShotArgs = function(args)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local camPos = cam.CFrame.Position
		local look = cam.CFrame.LookVector
		local i1, i2 = nil, nil
		for i = 1, #args do
			if typeof(args[i]) == "Vector3" then
				if not i1 then i1 = i elseif not i2 then i2 = i end
			end
		end
		if not i2 then return end
		local v1, v2 = args[i1], args[i2]
		local d1 = v1.Magnitude <= 2
		local d2 = v2.Magnitude <= 2
		local oi, di = nil, nil
		if d1 and not d2 then oi, di = i2, i1
		elseif d2 and not d1 then oi, di = i1, i2
		elseif (v1 - camPos).Magnitude <= (v2 - camPos).Magnitude then oi, di = i1, i2
		else oi, di = i2, i1 end
		local o, other = args[oi], args[di]
		local aimPt = camPos + look * 2000
		local dv = aimPt - o
		if dv.Magnitude < 0.05 then dv = look end
		local dir = dv.Unit
		if other.Magnitude <= 2 then
			args[di] = dir
		else
			local dist = (other - o).Magnitude
			if dist < 1 then dist = 2000 end
			args[di] = o + dir * dist
		end
	end
	L.setShotFix = function(on)
		if not on then
			if L.shotPkt and L.shotWrap and rawget(L.shotPkt, "Fire") == L.shotWrap then pcall(function() rawset(L.shotPkt, "Fire", L.shotOrig) end) end
			return
		end
		if L.shotPkt and L.shotWrap and rawget(L.shotPkt, "Fire") == L.shotWrap then return end
		local loaderInst = L.RS:FindFirstChild("lIIIlIIllIIlllIIIlllllIIlIIIIIlllIIIlIlllIllllIlIIIllIlIIIIl")
		if not loaderInst then return end
		local ok, loader = pcall(require, loaderInst)
		if not ok or type(loader) ~= "table" then return end
		local okn, net = pcall(function() return loader.import("IllIIllIllIlIIIlIIllIlIIIIlIllllllIllIllIIlIllIIIlllllIlIIll") end)
		local okd, defs = pcall(function() return loader.import("lIllIIlIllIIIIlllIlIlIlllllllllIIlIIIIlIllIIIIIIlIIlllllIlIl") end)
		if not okn or not okd or type(net) ~= "function" or type(defs) ~= "table" then return end
		local okp, pkt = pcall(function() return net(defs.get("au4nf-2nfnrG-Kbf4221")) end)
		if not okp or type(pkt) ~= "table" then return end
		local mt = getmetatable(pkt)
		local orig = nil
		if type(mt) == "table" then orig = rawget(mt, "Fire") end
		if type(orig) ~= "function" then orig = pkt.Fire end
		if type(orig) ~= "function" then return end
		local wrap = function(self, ...)
			if self == pkt and not L.sending then
				local args = { ... }
				if #args == 1 and type(args[1]) == "table" then
					local t = args[1]
					local tt = {}
					for i = 1, #t do tt[i] = t[i] end
					if #tt >= 2 then args = tt end
				end
				if #args >= 2 then pcall(L.fixShotArgs, args) end
				return orig(self, table.unpack(args))
			end
			return orig(self, ...)
		end
		pcall(function() rawset(pkt, "Fire", wrap) end)
		L.shotPkt = pkt
		L.shotOrig = orig
		L.shotWrap = wrap
	end
	L.setNoRecoil = function(on)
		L.setShotFix(on)
		if not L.recoilMod then L.recoilMod = L.importMod("IIIllIIllllIlllllIllllIlIIIlIlIIIIIlIIIlIIlIIllIIlIIlIlIIlll") end
		if L.recoilMod then
			if L.recoilOrigNew == nil then local orig = rawget(L.recoilMod, "new") if type(orig) == "function" then L.recoilOrigNew = orig end end
			if on then pcall(function() rawset(L.recoilMod, "new", L.noop) end)
			elseif type(L.recoilOrigNew) == "function" then pcall(function() rawset(L.recoilMod, "new", L.recoilOrigNew) end) end
		end
		if not L.effectMod then L.effectMod = L.importMod("IIllllIIlIllllllIIIlIllllIlIIIIIlIllIIIIIllllIIIIlIIlllllIII") end
		if L.effectMod then
			if L.effectBoltOrig == nil then local orig = rawget(L.effectMod, "bolt") if type(orig) == "function" then L.effectBoltOrig = orig end end
			if on then pcall(function() rawset(L.effectMod, "bolt", L.noop) end)
			elseif type(L.effectBoltOrig) == "function" then pcall(function() rawset(L.effectMod, "bolt", L.effectBoltOrig) end) end
		end
		if on then
			if not L.kickback then
				pcall(function()
					local ac = L.RS:FindFirstChild("active")
					if ac then local cl = ac:FindFirstChild("client") if cl then L.kickback = cl:FindFirstChild("Kickback") end end
				end)
			end
			if L.kickback then pcall(function() L.kickback.Value = 0 end) end
		else
			if L.kickback then pcall(function() L.kickback.Value = 0 end) end
		end
	end
	L.applyNoRecoil = function(w)
		if not w then return end
		pcall(function()
			local st = w.stats
			if st then
				st.kickback = 0
				st.aimkickback = 0
				st.recoil_magnitude = 0
				st.recoil_roughness = 0
				st.recoil_recover_low = 0
				st.recoil_recover_high = 0
				st.recoil_rotation = Vector3.zero
				if st.min_spread ~= nil then st.min_spread = 0 end
				if st.max_spread ~= nil then st.max_spread = 0 end
			end
			local ca = w.characterAnimations
			if ca and ca.recoil then pcall(function() ca.recoil:Stop() end) end
		end)
		if L.kickback then pcall(function() L.kickback.Value = 0 end) end
	end
	L.paint = function(b, on)
		pcall(function()
			b.BackgroundColor3 = on and L.c3(45, 112, 72) or L.c3(42, 42, 50)
			b.TextColor3 = on and L.c3(255, 255, 255) or L.c3(205, 205, 215)
		end)
	end
	L.buildUI = function()
		local gui = L.mk("ScreenGui", { Name = "LFHUD", ResetOnSpawn = false, DisplayOrder = 99999, Parent = L.holder })
		if not gui then return end
		L.ui = gui
		local frame = L.mk("Frame", { Name = "Main", Size = UDim2.new(0, 164, 0, 73), Position = UDim2.new(1, -174, 0, 58), BackgroundColor3 = L.c3(18, 18, 22), BackgroundTransparency = 0.1, BorderSizePixel = 0, Active = true, ClipsDescendants = false, Parent = gui })
		if not frame then return end
		L.frame = frame
		L.mk("UICorner", { CornerRadius = UDim.new(0, 6) }, frame)
		local title = L.mk("TextLabel", { Name = "Bar", Size = UDim2.new(1, -22, 0, 22), Position = UDim2.new(0, 6, 0, 0), BackgroundTransparency = 1, Text = "失落前线", TextColor3 = L.c3(230, 230, 238), TextSize = 11, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Active = true, Parent = frame })
		local close = L.mk("TextButton", { Name = "Close", Size = UDim2.new(0, 18, 0, 20), Position = UDim2.new(1, -20, 0, 1), BackgroundTransparency = 1, Text = "×", TextColor3 = L.c3(180, 180, 190), TextSize = 14, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = frame })
		local function mkBtn(text, x, y, w, cb)
			local b = L.mk("TextButton", { Size = UDim2.new(0, w, 0, 22), Position = UDim2.new(0, x, 0, y), BackgroundColor3 = L.c3(42, 42, 50), Text = text, TextColor3 = L.c3(205, 205, 215), TextSize = 10, Font = Enum.Font.Gotham, AutoButtonColor = false, BorderSizePixel = 0, Parent = frame })
			L.mk("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
			b.MouseButton1Click:Connect(function() cb(b) end)
			return b
		end
		local bEsp = mkBtn("透视", 6, 24, 74, function(b) L.cfg.esp = not L.cfg.esp L.paint(b, L.cfg.esp) if not L.cfg.esp then L.clearHL() end end)
		local bTeam = mkBtn("队伍检测", 84, 24, 74, function(b) L.cfg.team = not L.cfg.team L.paint(b, L.cfg.team) end)
		local bReload = mkBtn("自动换弹", 6, 49, 74, function(b) L.cfg.reload = not L.cfg.reload L.paint(b, L.cfg.reload) end)
		local bNoRecoil = mkBtn("无后座", 84, 49, 74, function(b) L.cfg.norecoil = not L.cfg.norecoil L.paint(b, L.cfg.norecoil) L.setNoRecoil(L.cfg.norecoil) if L.cfg.norecoil then local w = L.getWeapon(false) if w then L.applyNoRecoil(w) end end end)
		L.paint(bTeam, L.cfg.team)
		close.MouseButton1Click:Connect(function() L.stop() end)
		local dragging = false
		local dragStart, startAbs = nil, nil
		title.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startAbs = Vector2.new(frame.AbsolutePosition.X, frame.AbsolutePosition.Y)
				input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
			end
		end)
		L.keep(L.UIS.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local d = input.Position - dragStart
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
				local maxX = math.max(0, vp.X - frame.AbsoluteSize.X)
				local maxY = math.max(0, vp.Y - frame.AbsoluteSize.Y)
				local x = math.clamp(startAbs.X + d.X, 0, maxX)
				local y = math.clamp(startAbs.Y + d.Y, 0, maxY)
				frame.Position = UDim2.new(0, x, 0, y)
			end
		end))
	end
	L.stop = function()
		L.cfg.esp = false
		L.cfg.reload = false
		L.cfg.norecoil = false
		L.setNoRecoil(false)
		for i = 1, #L.conns do pcall(function() L.conns[i]:Disconnect() end) end
		L.conns = {}
		L.clearHL()
		if L.ui then pcall(function() L.ui:Destroy() end) L.ui = nil end
		local env = L.getEnv()
		if env.__LF_FEATURE_STOP == L.stop then env.__LF_FEATURE_STOP = nil end
	end
end
L.boot = function()
	L.ac()
	L.setup()
	L.buildUI()
	local env = L.getEnv()
	env.__LF_FEATURE_STOP = L.stop
	L.keep(L.Run.RenderStepped:Connect(function()
		local now = os.clock()
		if L.cfg.esp then L.syncHL() elseif L.hlAny then L.clearHL() end
		local w = L.getWeapon(now)
		if not w then return end
		if L.cfg.norecoil then L.applyNoRecoil(w) end
		if L.cfg.reload then L.reloadTick(w) end
	end))
end
L.boot()