local players = game:GetService("Players")
local workspace = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")
local uis = game:GetService("UserInputService")
local runservice = game:GetService("RunService")
local tween = game:GetService("TweenService")
local vu = game:GetService("VirtualUser")
local lighting = game:GetService("Lighting")

local plr = players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")

local sid = tostring(workspace:GetServerTimeNow()) .. tostring(math.random(1000, 9999))
plr:SetAttribute("coinhubsid", sid)

for _, old in pgui:GetChildren() do
	if old:IsA("ScreenGui") and (old.Name == "coinhub" or old.Name == "coincollectorgui" or old.Name == "coinhubloading") then
		old:Destroy()
	end
end
for _, b in lighting:GetChildren() do
	if b:IsA("BlurEffect") and b.Name == "coinhubblur" then
		b:Destroy()
	end
end

local running = true
local enabled = false
local undermap = false
local avoidplayers = true
local antiafk = false
local antifling = true
local speed = 28
local avoidradius = 10
local maxplayers = 1
local yoffset = -3
local safezoneoffset = 2000
local clusterradius = 3
local resetmode = "reset"
local flingmode = 1
local flingdir = "default"

local bagfull = false
local noclip = false
local collapsed = false
local islandexpanded = false
local walktrack = nil
local lobbypos = nil
local arenapos = nil
local holdpos = nil
local curchar = nil
local lastanimspeed = 0
local mychar = nil
local myhum = nil
local myroot = nil
local targetcoin = nil
local targetpart = nil
local curpos = nil
local lastcheckpos = nil
local lastcheckt = 0
local holdt = 0
local lastscant = 0
local lasttouch = 0
local lastcrowdt = 0
local laststatt = 0
local respawnt = 0
local starttime = workspace:GetServerTimeNow()
local totalcoins = 0
local lastbag = 0
local maxbag = 0
local undermaphase = "approach"
local returnpos = nil
local clustermode = false
local safepos = nil
local wasalive = nil
local aliveapplied = false
local farmstartwait = nil
local farmdelay = 3
local farmstarted = false

local flingactive = false
local pendingfling = false
local flingattempts = 0
local flingcooldown = 0
local oldpos = nil

local conns = {}
local charconns = {}
local plrconns = {}
local contconns = {}
local containers = {}
local coins = {}
local coinparts = {}
local failed = {}
local otherparts = {}
local otherdata = {}
local otherroots = {}
local myparts = {}
local names = {coinserver = true, coin = true, snowtoken = true, token = true, coin_server = true}
local roles = {}
local dead = {}

local theme = {
	bg = Color3.fromRGB(14, 15, 20),
	panel = Color3.fromRGB(22, 24, 32),
	panel2 = Color3.fromRGB(31, 34, 45),
	stroke = Color3.fromRGB(64, 70, 92),
	text = Color3.fromRGB(242, 245, 252),
	muted = Color3.fromRGB(145, 154, 176),
	accent = Color3.fromRGB(88, 166, 255),
	accent2 = Color3.fromRGB(168, 112, 255),
	success = Color3.fromRGB(52, 211, 153),
	gold = Color3.fromRGB(251, 191, 36),
	off = Color3.fromRGB(48, 52, 66),
	danger = Color3.fromRGB(248, 113, 113),
	tfast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	tmed = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	tspring = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

local function addconn(c)
	conns[#conns + 1] = c
	return c
end

local function mkcorner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
	return c
end

local function mkstroke(p, color, thick, alpha)
	local s = Instance.new("UIStroke")
	s.Color = color or theme.stroke
	s.Thickness = thick or 1
	s.Transparency = alpha or 0.45
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

local function lighten(c, amt)
	return Color3.new(math.clamp(c.R + amt, 0, 1), math.clamp(c.G + amt, 0, 1), math.clamp(c.B + amt, 0, 1))
end

local function firetouch(p1, p2)
	if not p1 or not p2 or not p1.Parent or not p2.Parent then return end
	if typeof(firetouchinterest) == "function" then
		pcall(firetouchinterest, p1, p2, 0)
		pcall(firetouchinterest, p1, p2, 1)
	end
end

local function ismaruder(role)
	if type(role) ~= "string" then return false end
	local r = role:lower()
	return r:find("murder", 1, true) ~= nil or r:find("murdur", 1, true) ~= nil
end

local function fmttime(sec)
	local s = math.max(0, math.floor(sec))
	return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
end

local function normname(n)
	return string.lower(n)
end

local gui = Instance.new("ScreenGui")
gui.Name = "coinhub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 60
gui.IgnoreGuiInset = true
gui.Parent = pgui

local island = Instance.new("Frame")
island.Name = "island"
island.Size = UDim2.fromOffset(276, 38)
island.AnchorPoint = Vector2.new(0.5, 0)
island.Position = UDim2.new(0.5, 0, 0, 12)
island.BackgroundColor3 = Color3.fromRGB(10, 11, 15)
island.BorderSizePixel = 0
island.ClipsDescendants = true
island.Parent = gui
mkcorner(island, 19)
local islandstroke = mkstroke(island, theme.stroke, 1.2, 0.35)

local islandgrad = Instance.new("UIGradient")
islandgrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 18, 25)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 11, 15)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 16, 30)),
})
islandgrad.Rotation = 12
islandgrad.Parent = island

local islanddotwrap = Instance.new("Frame")
islanddotwrap.Size = UDim2.fromOffset(18, 18)
islanddotwrap.Position = UDim2.new(0, 10, 0, 10)
islanddotwrap.BackgroundColor3 = theme.off
islanddotwrap.BackgroundTransparency = 0.65
islanddotwrap.BorderSizePixel = 0
islanddotwrap.Parent = island
mkcorner(islanddotwrap, 9)

local islanddot = Instance.new("Frame")
islanddot.Size = UDim2.fromOffset(8, 8)
islanddot.AnchorPoint = Vector2.new(0.5, 0.5)
islanddot.Position = UDim2.fromScale(0.5, 0.5)
islanddot.BackgroundColor3 = theme.muted
islanddot.BorderSizePixel = 0
islanddot.Parent = islanddotwrap
mkcorner(islanddot, 4)

local islandtime = Instance.new("TextLabel")
islandtime.Size = UDim2.new(0, 74, 0, 38)
islandtime.Position = UDim2.fromOffset(33, 0)
islandtime.BackgroundTransparency = 1
islandtime.Text = "00:00:00"
islandtime.TextColor3 = theme.text
islandtime.Font = Enum.Font.GothamBold
islandtime.TextSize = 12
islandtime.TextXAlignment = Enum.TextXAlignment.Left
islandtime.Parent = island

local islandbadge = Instance.new("TextLabel")
islandbadge.Size = UDim2.fromOffset(66, 20)
islandbadge.Position = UDim2.new(0.5, -33, 0, 9)
islandbadge.BackgroundColor3 = theme.panel2
islandbadge.BackgroundTransparency = 0.35
islandbadge.Text = "IDLE"
islandbadge.TextColor3 = theme.accent
islandbadge.Font = Enum.Font.GothamBold
islandbadge.TextSize = 10
islandbadge.Parent = island
mkcorner(islandbadge, 10)

local islandcoins = Instance.new("TextLabel")
islandcoins.Size = UDim2.new(0, 82, 0, 38)
islandcoins.Position = UDim2.new(1, -94, 0, 0)
islandcoins.BackgroundTransparency = 1
islandcoins.Text = "0"
islandcoins.TextColor3 = theme.gold
islandcoins.Font = Enum.Font.GothamBlack
islandcoins.TextSize = 13
islandcoins.TextXAlignment = Enum.TextXAlignment.Right
islandcoins.Parent = island

local islandsub = Instance.new("Frame")
islandsub.Size = UDim2.new(1, -24, 0, 38)
islandsub.Position = UDim2.fromOffset(12, 46)
islandsub.BackgroundTransparency = 1
islandsub.Parent = island

local ratechip = Instance.new("TextLabel")
ratechip.Size = UDim2.new(0.36, -4, 1, 0)
ratechip.BackgroundColor3 = theme.panel2
ratechip.Text = "0/m"
ratechip.TextColor3 = theme.success
ratechip.Font = Enum.Font.GothamBold
ratechip.TextSize = 11
ratechip.Parent = islandsub
mkcorner(ratechip, 9)

local bagchip = Instance.new("TextLabel")
bagchip.Size = UDim2.new(0.32, -4, 1, 0)
bagchip.Position = UDim2.new(0.36, 2, 0, 0)
bagchip.BackgroundColor3 = theme.panel2
bagchip.Text = "BAG 0"
bagchip.TextColor3 = theme.text
bagchip.Font = Enum.Font.GothamBold
bagchip.TextSize = 11
bagchip.Parent = islandsub
mkcorner(bagchip, 9)

local modechip = Instance.new("TextButton")
modechip.Size = UDim2.new(0.32, -2, 1, 0)
modechip.Position = UDim2.new(0.68, 2, 0, 0)
modechip.BackgroundColor3 = theme.accent
modechip.BackgroundTransparency = 0.78
modechip.Text = "FOLD"
modechip.TextColor3 = theme.text
modechip.Font = Enum.Font.GothamBold
modechip.TextSize = 11
modechip.AutoButtonColor = false
modechip.Parent = islandsub
mkcorner(modechip, 9)

local islandbtn = Instance.new("TextButton")
islandbtn.Size = UDim2.new(1, 0, 0, 38)
islandbtn.BackgroundTransparency = 1
islandbtn.Text = ""
islandbtn.ZIndex = 4
islandbtn.Parent = island

local function setislandexpanded(exp)
	islandexpanded = exp
	tween:Create(island, theme.tspring, {
		Size = exp and UDim2.fromOffset(332, 92) or UDim2.fromOffset(276, 38),
	}):Play()
end

islandbtn.MouseButton1Click:Connect(function()
	setislandexpanded(not islandexpanded)
end)

islandbtn.MouseEnter:Connect(function()
	if not islandexpanded then
		tween:Create(island, theme.tfast, {Size = UDim2.fromOffset(288, 42)}):Play()
	end
end)

islandbtn.MouseLeave:Connect(function()
	if not islandexpanded then
		tween:Create(island, theme.tfast, {Size = UDim2.fromOffset(276, 38)}):Play()
	end
end)

local frame = Instance.new("Frame")
frame.Name = "mainframe"
frame.Size = UDim2.fromOffset(316, 468)
frame.AnchorPoint = Vector2.new(0.5, 0)
frame.Position = UDim2.new(0.5, 0, 0, 62)
frame.BackgroundColor3 = theme.bg
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Active = true
frame.Parent = gui
mkcorner(frame, 14)
mkstroke(frame, theme.stroke, 1.1, 0.35)

local framegrad = Instance.new("UIGradient")
framegrad.Color = ColorSequence.new(theme.panel, theme.bg)
framegrad.Rotation = 90
framegrad.Parent = frame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundTransparency = 1
header.Parent = frame

local accentbar = Instance.new("Frame")
accentbar.Size = UDim2.fromOffset(4, 20)
accentbar.Position = UDim2.fromOffset(14, 13)
accentbar.BackgroundColor3 = theme.accent
accentbar.BorderSizePixel = 0
accentbar.Parent = header
mkcorner(accentbar, 2)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 1, 0)
title.Position = UDim2.fromOffset(26, 0)
title.BackgroundTransparency = 1
title.Text = "COINHUB"
title.TextColor3 = theme.text
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function mkiconbtn(txt, xoff)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(28, 28)
	b.Position = UDim2.new(1, xoff, 0.5, -14)
	b.BackgroundColor3 = theme.panel2
	b.BorderSizePixel = 0
	b.Text = txt
	b.TextColor3 = theme.text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.AutoButtonColor = false
	b.Parent = header
	mkcorner(b, 8)
	mkstroke(b, theme.stroke, 1, 0.5)
	b.MouseEnter:Connect(function() tween:Create(b, theme.tfast, {BackgroundColor3 = lighten(theme.panel2, 0.14)}):Play() end)
	b.MouseLeave:Connect(function() tween:Create(b, theme.tfast, {BackgroundColor3 = theme.panel2}):Play() end)
	return b
end

local minbtn = mkiconbtn("—", -68)
local closebtn = mkiconbtn("×", -36)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 1, -48)
scroll.Position = UDim2.fromOffset(0, 48)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = theme.accent
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 4)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 10)
padding.PaddingRight = UDim.new(0, 10)
padding.Parent = scroll

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = scroll

local lo = 0
local function nextlo() lo += 1 return lo end

local function mksection(txt)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -4, 0, 18)
	l.BackgroundTransparency = 1
	l.Text = string.upper(txt)
	l.TextColor3 = theme.muted
	l.Font = Enum.Font.GothamBold
	l.TextSize = 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = nextlo()
	l.Parent = scroll
end

local function mkswitch(label, initial, onchange)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = theme.panel2
	row.BorderSizePixel = 0
	row.Text = ""
	row.AutoButtonColor = false
	row.LayoutOrder = nextlo()
	row.Parent = scroll
	mkcorner(row, 10)
	mkstroke(row, theme.stroke, 1, 0.55)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -66, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = theme.text
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(42, 22)
	track.Position = UDim2.new(1, -54, 0.5, -11)
	track.BackgroundColor3 = initial and theme.accent or theme.off
	track.BorderSizePixel = 0
	track.Parent = row
	mkcorner(track, 11)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.Position = initial and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = track
	mkcorner(knob, 9)

	local state = initial
	local function sync()
		tween:Create(knob, theme.tfast, {Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2)}):Play()
		tween:Create(track, theme.tfast, {BackgroundColor3 = state and theme.accent or theme.off}):Play()
	end

	row.MouseButton1Click:Connect(function()
		state = not state
		sync()
		if onchange then onchange(state) end
	end)
	return {set = function(v) state = v sync() end, get = function() return state end}
end

local function mktabs(options, initial, onchange)
	local cont = Instance.new("Frame")
	cont.Size = UDim2.new(1, 0, 0, 34)
	cont.BackgroundColor3 = theme.panel2
	cont.BorderSizePixel = 0
	cont.LayoutOrder = nextlo()
	cont.Parent = scroll
	mkcorner(cont, 10)
	mkstroke(cont, theme.stroke, 1, 0.55)

	local n = #options
	local ind = Instance.new("Frame")
	ind.Size = UDim2.new(1 / n, -4, 1, -4)
	ind.Position = UDim2.fromOffset(2, 2)
	ind.BackgroundColor3 = theme.accent
	ind.BorderSizePixel = 0
	ind.Parent = cont
	mkcorner(ind, 8)

	local state = initial
	local function move()
		local idx = 1
		for i, o in ipairs(options) do
			if o.value == state then idx = i break end
		end
		local w = 1 / n
		tween:Create(ind, theme.tfast, {
			Position = UDim2.new((idx - 1) * w, 2, 0, 2),
			Size = UDim2.new(w, -4, 1, -4),
		}):Play()
	end

	for i, o in ipairs(options) do
		local w = 1 / n
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(w, 0, 1, 0)
		b.Position = UDim2.new((i - 1) * w, 0, 0, 0)
		b.BackgroundTransparency = 1
		b.Text = o.label
		b.TextColor3 = theme.text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.ZIndex = 2
		b.Parent = cont
		b.MouseButton1Click:Connect(function()
			state = o.value
			move()
			if onchange then onchange(state) end
		end)
	end
	move()
	return {set = function(v) state = v move() end, get = function() return state end}
end

local function mkinput(label, getter, setter)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = theme.panel2
	row.BorderSizePixel = 0
	row.LayoutOrder = nextlo()
	row.Parent = scroll
	mkcorner(row, 10)
	mkstroke(row, theme.stroke, 1, 0.55)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = theme.muted
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.36, 0, 1, -8)
	box.Position = UDim2.new(0.62, 0, 0, 4)
	box.BackgroundColor3 = theme.bg
	box.Text = tostring(getter())
	box.TextColor3 = theme.text
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.Parent = row
	mkcorner(box, 7)
	mkstroke(box, theme.stroke, 1, 0.5)

	box.FocusLost:Connect(function()
		local raw = box.Text:gsub(",", ".")
		local num = tonumber(raw)
		box.Text = tostring(num and num == num and setter(num) or getter())
	end)
end

local function stopwalk()
	if walktrack and walktrack.IsPlaying then
		walktrack:Stop(0.15)
	end
end

local function clearstate()
	noclip = false
	targetcoin = nil
	targetpart = nil
	curpos = nil
	lastcheckpos = nil
	holdt = 0
	undermaphase = "approach"
	returnpos = nil
	clustermode = false
	lasttouch = 0
	stopwalk()
end

local isalive, applyalivestate, applydeadstate, setenabled, setmode, setresetmode, flingmaruder, startfling, tryfling

local function unbindchar(p)
	local list = charconns[p]
	if list then
		for i = 1, #list do list[i]:Disconnect() end
		charconns[p] = nil
	end
	if p == plr then
		table.clear(myparts)
		mychar, myhum, myroot, walktrack, curchar = nil, nil, nil, nil, nil
		lastanimspeed = 0
	else
		otherparts[p] = nil
		otherdata[p] = nil
	end
end

local function bindchar(p, char)
	unbindchar(p)
	local list, entry = {}, {}
	local isme = p == plr
	if isme then mychar, myparts = char, list else otherparts[p], otherdata[p] = list, entry end
	local function reg(d)
		if d:IsA("BasePart") then
			list[#list + 1] = d
			if d.Name == "HumanoidRootPart" then
				if isme then myroot = d else entry.root = d end
			end
		elseif d:IsA("Humanoid") then
			if isme then myhum = d else entry.hum = d end
		end
	end
	for _, d in char:GetDescendants() do reg(d) end
	charconns[p] = {char.DescendantAdded:Connect(reg)}
end

local function capturelobby()
	if myroot and myroot.Parent and not lobbypos and myroot.Position.Y < 1000 then
		lobbypos = myroot.Position
	end
end

local function hookplayer(p)
	if p.Character then bindchar(p, p.Character) end
	plrconns[p] = {
		p.CharacterAdded:Connect(function(char)
			bindchar(p, char)
			if p == plr then
				bagfull, lastbag, respawnt = false, 0, 0
				safepos, aliveapplied, pendingfling, flingattempts = nil, false, false, 0
				farmstartwait, farmstarted = nil, false
				clearstate()
				task.delay(0.3, capturelobby)
				task.delay(0.5, function()
					if undermap and enabled then
						if isalive() then applyalivestate() else applydeadstate() end
					end
				end)
			end
		end),
		p.CharacterRemoving:Connect(function() unbindchar(p) end),
	}
end

for _, p in players:GetPlayers() do hookplayer(p) end
addconn(players.PlayerAdded:Connect(hookplayer))
addconn(players.PlayerRemoving:Connect(function(p)
	unbindchar(p)
	local c = plrconns[p]
	if c then for i = 1, #c do c[i]:Disconnect() end plrconns[p] = nil end
end))

task.spawn(function()
	local rem = rs:WaitForChild("Remotes", 15)
	local gp = rem and rem:WaitForChild("Gameplay", 15)
	local ev = gp and gp:WaitForChild("PlayerDataChanged", 15)
	if ev and ev:IsA("RemoteEvent") and running then
		addconn(ev.OnClientEvent:Connect(function(data)
			if type(data) ~= "table" then return end
			local nr, nd = {}, {}
			for _, info in pairs(data) do
				if type(info) == "table" and info.UserId then
					nr[info.UserId] = info.Role
					nd[info.UserId] = info.Dead
				end
			end
			roles, dead = nr, nd
		end))
	end
end)

isalive = function()
	if not mychar or not myhum or not myroot or not myhum.Parent or not myroot.Parent or myhum.Health <= 0 then
		return false
	end
	local av = plr:FindFirstChild("Alive") or mychar:FindFirstChild("Alive")
	if av and av:IsA("BoolValue") then return av.Value == true end
	local aa = plr:GetAttribute("Alive")
	if aa == nil then aa = mychar:GetAttribute("Alive") end
	return aa == true
end

local function zeroandplace(cf)
	if not myroot or not myroot.Parent then return end
	myroot.CFrame = cf
	myroot.AssemblyLinearVelocity = Vector3.zero
	myroot.AssemblyAngularVelocity = Vector3.zero
end

applydeadstate = function()
	if myroot and myroot.Parent then
		local p = myroot.Position
		if not lobbypos and p.Y < 1000 then lobbypos = p end
		local base = lobbypos or p
		safepos = Vector3.new(base.X, base.Y + safezoneoffset, base.Z)
		curpos, holdpos = nil, nil
		zeroandplace(CFrame.new(safepos))
	end
	targetcoin, targetpart, holdt, undermaphase, returnpos, clustermode, aliveapplied = nil, nil, 0, "approach", nil, false, false
end

applyalivestate = function()
	local pos = myroot and myroot.Position
	if pos and (not holdpos or pos.Y > holdpos.Y) then arenapos = pos end
	local base = arenapos or lobbypos or pos
	if base then
		local target = Vector3.new(base.X, base.Y + yoffset, base.Z)
		curpos, holdpos = target, target
		zeroandplace(CFrame.new(target) * CFrame.Angles(math.rad(90), 0, 0))
	end
	lastscant, undermaphase, returnpos, clustermode, targetcoin, targetpart, holdt, aliveapplied = 0, "approach", nil, false, nil, nil, 0, true
end

mksection("farm")
local togglesw = mkswitch("Автосбор", enabled, function(v) setenabled(v) end)
local modetabs = mktabs({{label = "Обычный", value = "normal"}, {label = "Под землей", value = "under"}}, "normal", function(v) setmode(v == "under") end)

mksection("after full bag")
local resettabs = mktabs({{label = "Авто-Ресет", value = "reset"}, {label = "Флинг мардера", value = "fling"}}, resetmode, function(v) setresetmode(v) end)
mktabs({
	{label = "1 Skid", value = 1},
	{label = "2 Shh", value = 2},
	{label = "3 Yeet", value = 3},
	{label = "4 Click", value = 4},
}, flingmode, function(v) flingmode = v end)
mktabs({
	{label = "Обычный", value = "default"},
	{label = "Мгновенный", value = "instant"},
	{label = "Вниз", value = "down"},
}, flingdir, function(v) flingdir = v end)

mksection("protection")
mkswitch("Обход игроков", avoidplayers, function(v) avoidplayers = v lastscant = 0 end)
mkswitch("Анти-АФК", antiafk, function(v) antiafk = v end)
mkswitch("Анти-Флинг", antifling, function(v) antifling = v end)

mksection("tuning")
mkinput("Скорость", function() return speed end, function(n) speed = math.clamp(n, 4, 300) return speed end)
mkinput("Радиус игроков", function() return avoidradius end, function(n) avoidradius = math.clamp(n, 2, 200) lastscant = 0 return avoidradius end)
mkinput("Макс. игроков", function() return maxplayers end, function(n) maxplayers = math.clamp(math.floor(n), 1, 30) lastscant = 0 return maxplayers end)
mkinput("Смещение Y", function() return yoffset end, function(n)
	yoffset = math.clamp(n, -25, 5)
	if undermap and enabled and isalive() and arenapos then
		holdpos = Vector3.new(arenapos.X, arenapos.Y + yoffset, arenapos.Z)
		curpos = nil
	end
	targetcoin, targetpart, holdt, lastscant = nil, nil, 0, 0
	return yoffset
end)

local function setcollapsed(v)
	collapsed = v
	minbtn.Text = collapsed and "+" or "—"
	tween:Create(frame, theme.tmed, {Size = collapsed and UDim2.fromOffset(316, 46) or UDim2.fromOffset(316, 468)}):Play()
end

modechip.MouseButton1Click:Connect(function()
	setcollapsed(not collapsed)
end)

minbtn.MouseButton1Click:Connect(function()
	setcollapsed(not collapsed)
end)

setenabled = function(v)
	enabled = v
	togglesw.set(v)
	islanddot.BackgroundColor3 = v and theme.success or theme.muted
	islanddotwrap.BackgroundColor3 = v and theme.success or theme.off
	islandbadge.Text = v and (undermap and "UNDER" or "FARM") or "IDLE"
	islandbadge.TextColor3 = v and theme.success or theme.accent
	if not v then
		clearstate()
		holdpos, pendingfling = nil, false
		if undermap and arenapos then zeroandplace(CFrame.new(arenapos)) end
	else
		farmstarted, farmstartwait = false, nil
		if undermap then
			if isalive() then applyalivestate() else applydeadstate() end
		end
	end
end

setmode = function(under)
	local was = undermap
	undermap = under
	modetabs.set(under and "under" or "normal")
	islandbadge.Text = enabled and (under and "UNDER" or "FARM") or "IDLE"
	curpos, undermaphase, returnpos, clustermode, targetcoin, targetpart, holdt, aliveapplied = nil, "approach", nil, false, nil, nil, 0, false
	farmstartwait, farmstarted = nil, false
	if under and not was and enabled then
		if isalive() then applyalivestate() else applydeadstate() end
	elseif not under and was then
		safepos, holdpos = nil, nil
		if enabled and isalive() and arenapos then
			zeroandplace(CFrame.new(arenapos))
			curpos = arenapos
		end
	end
end

setresetmode = function(m)
	resetmode = m
	resettabs.set(m)
end

addconn(plr.Idled:Connect(function()
	if not antiafk then return end
	local cam = workspace.CurrentCamera
	local cf = cam and cam.CFrame or CFrame.new()
	vu:Button2Down(Vector2.zero, cf)
	task.wait(0.8)
	vu:Button2Up(Vector2.zero, cf)
end))

local drag, dstart, spos = false
addconn(frame.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		drag, dstart, spos = true, inp.Position, frame.Position
	end
end))
addconn(uis.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		drag = false
	end
end))
addconn(uis.InputChanged:Connect(function(inp)
	if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
		local d = inp.Position - dstart
		frame.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X, spos.Y.Scale, spos.Y.Offset + d.Y)
	end
end))

local function shutdown()
	if not running then return end
	running, enabled, antiafk, antifling, pendingfling = false, false, false, false, false
	clearstate()
	holdpos = nil
	for _, list in pairs({conns}) do for i = 1, #list do list[i]:Disconnect() end end
	for _, map in ipairs({charconns, plrconns, contconns}) do
		for _, list in pairs(map) do for i = 1, #list do list[i]:Disconnect() end end
		table.clear(map)
	end
	for _, t in ipairs({otherparts, otherdata, otherroots, myparts, coins, coinparts, containers, failed, conns}) do table.clear(t) end
	if gui.Parent then gui:Destroy() end
end

closebtn.MouseButton1Click:Connect(shutdown)
addconn(plr:GetAttributeChangedSignal("coinhubsid"):Connect(function()
	if plr:GetAttribute("coinhubsid") ~= sid then shutdown() end
end))

local function validpart(p)
	return p and p.Parent and (p.Transparency < 1 or p:FindFirstChildOfClass("TouchTransmitter") ~= nil)
end

local function getpart(coin)
	if coin:GetAttribute("Collected") == true then return nil end
	local cached = coinparts[coin]
	if validpart(cached) then return cached end
	local found
	if coin:IsA("BasePart") then
		if validpart(coin) then found = coin end
	elseif coin:IsA("Model") then
		local vis
		for _, d in coin:GetDescendants() do
			if d:IsA("BasePart") then
				if d:FindFirstChildOfClass("TouchTransmitter") then found = d break end
				if d.Transparency < 1 then vis = vis or d end
			end
		end
		found = found or vis
	end
	coinparts[coin] = found
	return found
end

local function dropcoin(obj) coins[obj], coinparts[obj], failed[obj] = nil, nil, nil end
local function addcoin(obj) if obj:IsA("BasePart") or obj:IsA("Model") then coins[obj] = true end end

local function dropcontainer(c)
	containers[c] = nil
	local list = contconns[c]
	if list then for i = 1, #list do list[i]:Disconnect() end contconns[c] = nil end
end

local function addcontainer(c)
	if containers[c] then return end
	containers[c] = true
	for _, ch in c:GetChildren() do addcoin(ch) end
	contconns[c] = {
		c.ChildAdded:Connect(addcoin),
		c.ChildRemoved:Connect(dropcoin),
		c.AncestryChanged:Connect(function() if not c:IsDescendantOf(workspace) then dropcontainer(c) end end),
	}
end

local function track(obj)
	local n = normname(obj.Name)
	if n == "coincontainer" then addcontainer(obj) elseif names[n] then addcoin(obj) end
end

for _, obj in workspace:GetDescendants() do track(obj) end
addconn(workspace.DescendantAdded:Connect(track))

local function snapshotroots()
	table.clear(otherroots)
	for _, entry in otherdata do
		local r, h = entry.root, entry.hum
		if r and r.Parent and (not h or h.Health > 0) then otherroots[#otherroots + 1] = r.Position end
	end
end

local function countplayers(pos, r2)
	local n = 0
	for i = 1, #otherroots do
		local d = otherroots[i] - pos
		if d:Dot(d) <= r2 then n += 1 end
	end
	return n
end

local function countnearbycoins(pos, exclude, now)
	local n, r2 = 0, clusterradius * clusterradius
	for coin in coins do
		if coin ~= exclude and coin.Parent and coin:IsDescendantOf(workspace) then
			local ft = failed[coin]
			if not ft or ft <= now then
				local p = getpart(coin)
				if p then
					local d = p.Position - pos
					if d:Dot(d) <= r2 then n += 1 end
				end
			end
		end
	end
	return n
end

local function nearestcoin(origin)
	local now = workspace:GetServerTimeNow()
	if avoidplayers then snapshotroots() end
	local r2 = avoidradius * avoidradius
	local best, bestpart, bestnear, bestdist = nil, nil, math.huge, math.huge
	for coin in coins do
		if coin.Parent and coin:IsDescendantOf(workspace) then
			local ft = failed[coin]
			if not ft or ft <= now then
				failed[coin] = nil
				local p = getpart(coin)
				if p then
					local pos = p.Position
					local near = avoidplayers and countplayers(pos, r2) or 0
					if not avoidplayers or near < maxplayers then
						local d = pos - origin
						local dsq = d:Dot(d)
						if near < bestnear or (near == bestnear and dsq < bestdist) then
							best, bestpart, bestnear, bestdist = coin, p, near, dsq
						end
					end
				end
			end
		else
			dropcoin(coin)
		end
	end
	return best, bestpart
end

local function pulseisland()
	islandcoins.Text = tostring(totalcoins)
	tween:Create(islandcoins, theme.tfast, {TextColor3 = Color3.new(1, 1, 1)}):Play()
	task.delay(0.18, function()
		if running then tween:Create(islandcoins, theme.tmed, {TextColor3 = theme.gold}):Play() end
	end)
end

task.spawn(function()
	local rem = rs:WaitForChild("Remotes", 15)
	local gp = rem and rem:WaitForChild("Gameplay", 15)
	local ev = gp and gp:WaitForChild("CoinCollected", 15)
	if ev and ev:IsA("RemoteEvent") and running then
		addconn(ev.OnClientEvent:Connect(function(_, cur, max)
			local c, m = tonumber(cur), tonumber(max)
			if c then
				if c > lastbag then totalcoins += (c - lastbag) elseif c > 0 and c < lastbag then totalcoins += c end
				lastbag = c
			else
				totalcoins += 1
			end
			if m and m > 0 then maxbag = m end
			pulseisland()
			if c and m and m > 0 and c >= m then bagfull = true end
		end))
	end
end)

local function flipang()
	return math.random(1, 2) == 1 and 0 or math.pi
end

local function restorechar(char, hum, root)
	if not oldpos then return end
	local deadline = workspace:GetServerTimeNow() + 1.5
	repeat
		if not root or not root.Parent then break end
		root.CFrame = oldpos * CFrame.new(0, 0.5, 0)
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		for _, x in char:GetDescendants() do
			if x:IsA("BasePart") then
				x.AssemblyLinearVelocity = Vector3.zero
				x.AssemblyAngularVelocity = Vector3.zero
			end
		end
		task.wait()
	until not flingactive or (root.Position - oldpos.Position).Magnitude < 25 or workspace:GetServerTimeNow() > deadline
end

local function predictpos(part)
	local pos, vel = part.Position, part.AssemblyLinearVelocity
	if vel.Magnitude >= 1000 then return pos end
	local ping = math.clamp(plr:GetNetworkPing(), 0, 0.4)
	local flat = Vector3.new(vel.X, 0, vel.Z) * ping
	if flat.Magnitude > 25 then flat = flat.Unit * 25 end
	local dy = math.abs(vel.Y) > 2 and math.clamp(vel.Y * ping - 0.5 * workspace.Gravity * ping * ping, -25, 25) or 0
	return pos + flat + Vector3.new(0, dy, 0)
end

local flingmodes = {
	function(target, dur)
		local hum = mychar and mychar:FindFirstChildOfClass("Humanoid")
		local thum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		local troot = thum and thum.RootPart
		if not (hum and myroot and troot) then return end
		if myroot.AssemblyLinearVelocity.Magnitude < 50 then oldpos = myroot.CFrame end
		local prevh = workspace.FallenPartsDestroyHeight
		workspace.FallenPartsDestroyHeight = 0/0
		local t0 = workspace:GetServerTimeNow()
		local ang = 0
		repeat
			ang += 100
			local off = flingdir == "down" and Vector3.new(0, -1.5, 0) or Vector3.new(0, 1.5, 0)
			myroot.CFrame = CFrame.new(troot.Position + off) * CFrame.Angles(math.rad(ang), 0, 0)
			myroot.AssemblyLinearVelocity = flingdir == "down" and Vector3.new(0, -1e7, 0) or Vector3.new(1e7, 1e7, 1e7)
			task.wait()
		until not flingactive or troot.AssemblyLinearVelocity.Magnitude > 500 or workspace:GetServerTimeNow() - t0 > (dur or 2)
		workspace.FallenPartsDestroyHeight = prevh
		restorechar(mychar, hum, myroot)
	end,
	function(target, dur)
		local hum = mychar and mychar:FindFirstChildOfClass("Humanoid")
		local troot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and myroot and troot) then return end
		if myroot.AssemblyLinearVelocity.Magnitude < 50 then oldpos = myroot.CFrame end
		local t0 = workspace:GetServerTimeNow()
		repeat
			myroot.CFrame = CFrame.new(troot.Position) * CFrame.Angles(flipang(), flipang(), flipang())
			myroot.AssemblyAngularVelocity = Vector3.new(1e7, 1e7, 1e7)
			task.wait()
		until not flingactive or workspace:GetServerTimeNow() - t0 > math.min(dur or 1, 0.8)
		restorechar(mychar, hum, myroot)
	end,
	function(target, dur)
		local hum = mychar and mychar:FindFirstChildOfClass("Humanoid")
		local troot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and myroot and troot) then return end
		if myroot.AssemblyLinearVelocity.Magnitude < 50 then oldpos = myroot.CFrame end
		local thrust = Instance.new("BodyThrust")
		thrust.Force = flingdir == "down" and Vector3.new(9999, -9999, 9999) or Vector3.new(9999, 9999, 9999)
		thrust.Parent = myroot
		local t0 = workspace:GetServerTimeNow()
		while flingactive and workspace:GetServerTimeNow() - t0 < (dur or 2) and troot.Parent do
			myroot.CFrame = CFrame.new(predictpos(troot))
			thrust.Location = troot.Position
			runservice.Heartbeat:Wait()
		end
		thrust:Destroy()
		restorechar(mychar, hum, myroot)
	end,
	function(target, dur)
		local hum = mychar and mychar:FindFirstChildOfClass("Humanoid")
		local troot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and myroot and troot) then return end
		if myroot.AssemblyLinearVelocity.Magnitude < 50 then oldpos = myroot.CFrame end
		local t0 = workspace:GetServerTimeNow()
		while flingactive and workspace:GetServerTimeNow() - t0 < (dur or 2) and troot.Parent do
			myroot.CFrame = CFrame.new(predictpos(troot)) * troot.CFrame.Rotation
			myroot.AssemblyLinearVelocity = Vector3.new(0, flingdir == "down" and -1e6 or 1e6, 0)
			runservice.Heartbeat:Wait()
		end
		restorechar(mychar, hum, myroot)
	end,
}

flingmaruder = function()
	if not myroot or not myroot.Parent then return false end
	local target
	for _, p in players:GetPlayers() do
		if p ~= plr then
			local role = roles[p.UserId] or roles[p.Name]
			if role and ismaruder(role) and dead[p.UserId] ~= true then
				target = p
				break
			end
		end
	end
	local troot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not troot or not troot.Parent then return false end
	local was = flingactive
	flingactive = true
	local fn = flingmodes[flingmode]
	local ok = fn and pcall(fn, target, 2) or false
	if not was then flingactive = false end
	return ok
end

startfling = function() pendingfling, flingattempts, flingcooldown = true, 0, 0 end

tryfling = function(now)
	if not pendingfling or now < flingcooldown then return end
	flingcooldown = now + 0.25
	flingattempts += 1
	if flingmaruder() then pendingfling, flingattempts = false, 0 return end
	if flingattempts >= 3 then
		pendingfling, flingattempts = false, 0
		if myhum then myhum.Health = 0 end
		respawnt = now + 0.6
	end
end

local function cleanparts(list, forcezero)
	local i = 1
	while i <= #list do
		local p = list[i]
		if p.Parent then
			if p.CanCollide then p.CanCollide = false end
			if forcezero then p.AssemblyLinearVelocity = Vector3.zero p.AssemblyAngularVelocity = Vector3.zero end
			i += 1
		else
			local n = #list
			list[i] = list[n]
			list[n] = nil
		end
	end
end

addconn(runservice.Stepped:Connect(function()
	if noclip then cleanparts(myparts, false) end
	if antifling then
		for p, list in otherparts do
			cleanparts(list, false)
			local r = otherdata[p] and otherdata[p].root
			if r and r.Parent then
				local lv, av = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
				if lv:Dot(lv) > 2500 or av:Dot(av) > 2500 then
					r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
				end
			end
		end
		if myroot and myroot.Parent then
			local lv, av = myroot.AssemblyLinearVelocity, myroot.AssemblyAngularVelocity
			if lv:Dot(lv) > 6400 or av:Dot(av) > 6400 then
				myroot.AssemblyLinearVelocity, myroot.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			end
		end
	end
end))

addconn(runservice.Heartbeat:Connect(function(rawdt)
	local now = workspace:GetServerTimeNow()

	if now - laststatt >= 1 then
		laststatt = now
		local elapsed = math.max(1, now - starttime)
		local rate = math.floor((totalcoins / elapsed) * 60)
		islandtime.Text = fmttime(now - starttime)
		islandcoins.Text = tostring(totalcoins)
		ratechip.Text = tostring(rate) .. "/m"
		bagchip.Text = maxbag > 0 and string.format("BAG %d/%d", lastbag, maxbag) or ("BAG " .. tostring(lastbag))
		if enabled then
			local alpha = 0.55 + 0.45 * math.sin(now * 6)
			islandstroke.Transparency = alpha * 0.6
		else
			islandstroke.Transparency = 0.35
		end
	end

	local alive = isalive()
	if wasalive == nil then
		wasalive = alive
		if undermap and enabled then
			if alive then applyalivestate() else applydeadstate() end
		end
	elseif alive ~= wasalive then
		wasalive = alive
		if undermap and enabled then
			if alive then
				aliveapplied = false
				task.delay(0.4, function()
					if running and undermap and enabled and isalive() and not aliveapplied then applyalivestate() end
				end)
			else
				applydeadstate()
			end
		end
	end

	if not alive then
		clearstate()
		if undermap and safepos then zeroandplace(CFrame.new(safepos)) end
		return
	end

	if not enabled then
		clearstate()
		return
	end

	if bagfull then
		bagfull = false
		clearstate()
		if resetmode == "fling" then startfling() else
			if myhum then myhum.Health = 0 end
			respawnt = now + 0.8
		end
		return
	end

	if pendingfling then tryfling(now) return end
	if respawnt > 0 then if now < respawnt then return end respawnt = 0 end

	if undermap and myroot and myroot.Parent then
		noclip = true
		if arenapos and not targetcoin and undermaphase ~= "return" and holdpos and (myroot.Position - holdpos).Magnitude > 400 then
			arenapos, holdpos, curpos = myroot.Position, myroot.Position, myroot.Position
			zeroandplace(CFrame.new(holdpos) * CFrame.Angles(math.rad(90), 0, 0))
		end
		if not targetcoin and undermaphase ~= "return" and holdpos then
			zeroandplace(CFrame.new(holdpos) * CFrame.Angles(math.rad(90), 0, 0))
		end
	end

	if targetcoin then
		local crowded = false
		if now - lastcrowdt >= 0.15 and avoidplayers and targetpart then
			lastcrowdt = now
			snapshotroots()
			crowded = countplayers(targetpart.Position, avoidradius * avoidradius) >= maxplayers
		end
		if crowded or not targetcoin.Parent or not targetpart or targetcoin:GetAttribute("Collected") == true or not validpart(targetpart) then
			if undermap and not clustermode and undermaphase == "hold" then
				returnpos = curpos or (myroot and myroot.Position) or Vector3.zero
				undermaphase = "return"
			end
			targetcoin, targetpart, curpos, holdt, lastscant = nil, nil, nil, 0, 0
		elseif undermap and now - lastcrowdt < 0.05 then
			local hascluster = countnearbycoins(targetpart.Position, targetcoin, now) > 0
			if hascluster ~= clustermode then
				clustermode = hascluster
				if clustermode then undermaphase, curpos, holdt = "approach", myroot.Position, 0 end
			end
		end
	end

	if not targetcoin and undermaphase ~= "return" then
		if now - lastscant < 0.15 then return end
		lastscant = now
		if not farmstarted then
			farmstartwait = farmstartwait or (now + farmdelay)
			if now < farmstartwait then return end
			farmstarted, farmstartwait = true, nil
		end
		targetcoin, targetpart = nearestcoin(myroot.Position)
		if not targetcoin then clearstate() return end
		clustermode = undermap and countnearbycoins(targetpart.Position, targetcoin, now) > 0
		undermaphase, curpos, holdt = "approach", myroot.Position, 0
		lastcheckpos, lastcheckt, lastcrowdt = curpos, now, now
	end

	local dt = math.min(rawdt, 0.1)
	noclip = true
	curpos = curpos or myroot.Position
	if myhum.Sit then myhum.Sit = false end

	local useundermap = undermap and not clustermode
	local target
	if undermaphase == "return" then
		if returnpos then target = returnpos else undermaphase, lastscant = "approach", 0 end
	elseif useundermap and targetpart then
		local tp = targetpart.Position
		target = Vector3.new(tp.X, tp.Y + yoffset, tp.Z)
		if undermaphase == "hold" and now - lasttouch >= 0.1 then
			lasttouch = now
			firetouch(myroot, targetpart)
		end
	elseif targetpart then
		target = targetpart.Position
	end
	if not target then return end

	local dir = target - curpos
	local dist = dir.Magnitude
	local step = speed * dt
	curpos = dist <= step and target or (curpos + dir.Unit * step)

	if useundermap or undermaphase == "return" then
		zeroandplace(CFrame.new(curpos) * CFrame.Angles(math.rad(90), 0, 0))
	else
		local flat = Vector3.new(target.X, curpos.Y, target.Z)
		local fd = flat - curpos
		zeroandplace(fd:Dot(fd) > 0.0025 and CFrame.lookAt(curpos, flat) or (CFrame.new(curpos) * myroot.CFrame.Rotation))
	end

	local attarget = dist <= step + 0.5
	if useundermap and undermaphase == "approach" and attarget and targetpart then
		undermaphase, holdt, lastcheckt, lastcheckpos = "hold", 0, now, curpos
		return
	elseif useundermap and undermaphase == "return" and attarget then
		holdpos, undermaphase, curpos, returnpos, lastscant = curpos, "approach", nil, nil, 0
		return
	end

	local waiting = (not useundermap) or undermaphase == "hold"
	if waiting and attarget then
		holdt += dt
		if holdt >= 1.2 then
			if useundermap then returnpos, undermaphase = curpos, "return" end
			if targetcoin then failed[targetcoin] = now + 3 end
			targetcoin, targetpart, curpos, holdt, lastscant = nil, nil, nil, 0, 0
		end
	elseif waiting then
		holdt = 0
		if now - lastcheckt > 1 then
			if lastcheckpos and (myroot.Position - lastcheckpos):Dot(myroot.Position - lastcheckpos) < 2.25 then
				if useundermap then returnpos, undermaphase = curpos, "return" end
				if targetcoin then failed[targetcoin] = now + 3 end
				targetcoin, targetpart, curpos, lastscant = nil, nil, nil, 0
				return
			end
			lastcheckpos, lastcheckt = myroot.Position, now
		end
	end
end))

task.delay(0.5, capturelobby)
