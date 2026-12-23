--[[
    CoinHub v4
    - Underground hold fixed (no falling → no death)
    - Role tracking via PlayerDataChanged remote
    - Fling maruder: pull self to maruder, launch them off the map
]]

-- ============================================================================
-- SERVICES
-- ============================================================================
local players    = game:GetService("Players")
local workspace  = game:GetService("Workspace")
local rs         = game:GetService("ReplicatedStorage")
local uis        = game:GetService("UserInputService")
local runservice = game:GetService("RunService")
local tween      = game:GetService("TweenService")
local vu         = game:GetService("VirtualUser")

local plr  = players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")

local sid = tostring(os.clock()) .. tostring(math.random(1000, 9999))
plr:SetAttribute("coinhubsid", sid)

for _, old in pgui:GetChildren() do
    if old:IsA("ScreenGui") and (old.Name == "CoinHub" or old.Name == "CoinCollectorGui" or old.Name == "CoinHubLoading") then
        old:Destroy()
    end
end

-- ============================================================================
-- CONFIG
-- ============================================================================
local running      = true
local enabled      = false
local undermap     = false
local avoidplayers = true
local antiafk      = false
local antifling    = true
local speed        = 28
local avoidradius  = 10
local maxplayers   = 1
local yoffset      = -6
local safezoneoffset = 2000
local clusterradius  = 3
local resetmode    = "reset"

-- ============================================================================
-- STATE
-- ============================================================================
local bagfull      = false
local noclip       = false
local collapsed    = false
local walktrack    = nil
local lobbypos     = nil
local arenapos     = nil
local holdpos      = nil
local curchar      = nil
local lastanimspeed = 0
local mychar       = nil
local myhum        = nil
local myroot       = nil
local targetcoin   = nil
local targetpart   = nil
local curpos       = nil
local lastcheckpos = nil
local lastcheckt   = 0
local holdt        = 0
local lastscant    = 0
local lastcrowdt   = 0
local laststatt    = 0
local respawnt     = 0
local starttime    = os.clock()
local totalcoins   = 0
local lastbag      = 0
local undermapPhase = "approach"
local returnpos    = nil
local clustermode  = false
local safepos      = nil
local wasalive     = nil
local aliveApplied = false

local conns      = {}
local charconns  = {}
local plrconns   = {}
local contconns  = {}
local containers = {}
local coins      = {}
local coinparts  = {}
local failed     = {}
local otherparts = {}
local otherdata  = {}
local otherroots = {}
local myparts    = {}
local names = {Coin_Server = true, Coin = true, SnowToken = true, Token = true}

-- role tracking
local roles = {}
local dead  = {}

-- ============================================================================
-- COLORS
-- ============================================================================
local C_PANEL    = Color3.fromRGB(22, 25, 33)
local C_PANEL2   = Color3.fromRGB(28, 32, 42)
local C_STROKE   = Color3.fromRGB(50, 56, 72)
local C_TEXT     = Color3.fromRGB(240, 242, 248)
local C_MUTED    = Color3.fromRGB(140, 150, 170)
local C_ACCENT   = Color3.fromRGB(74, 158, 255)
local C_SUCCESS  = Color3.fromRGB(46, 175, 110)
local C_OFF      = Color3.fromRGB(44, 48, 62)

-- ============================================================================
-- LOADING SCREEN
-- ============================================================================
local loadgui = Instance.new("ScreenGui")
loadgui.Name = "CoinHubLoading"
loadgui.IgnoreGuiInset = true
loadgui.DisplayOrder = 100
loadgui.ResetOnSpawn = false
loadgui.Parent = pgui

local loadbg = Instance.new("Frame")
loadbg.Size = UDim2.new(1, 0, 1, 0)
loadbg.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
loadbg.BorderSizePixel = 0
loadbg.Parent = loadgui

local loadtitle = Instance.new("TextLabel")
loadtitle.Size = UDim2.new(0, 320, 0, 70)
loadtitle.Position = UDim2.new(0.5, -160, 0.5, -110)
loadtitle.BackgroundTransparency = 1
loadtitle.Text = "CoinHub"
loadtitle.TextColor3 = C_TEXT
loadtitle.Font = Enum.Font.GothamBlack
loadtitle.TextSize = 52
loadtitle.Parent = loadbg

local loadsub = Instance.new("TextLabel")
loadsub.Size = UDim2.new(0, 320, 0, 24)
loadsub.Position = UDim2.new(0.5, -160, 0.5, -26)
loadsub.BackgroundTransparency = 1
loadsub.Text = "Загрузка..."
loadsub.TextColor3 = C_MUTED
loadsub.Font = Enum.Font.GothamMedium
loadsub.TextSize = 15
loadsub.Parent = loadbg

local loadbarBg = Instance.new("Frame")
loadbarBg.Size = UDim2.new(0, 260, 0, 5)
loadbarBg.Position = UDim2.new(0.5, -130, 0.5, 10)
loadbarBg.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
loadbarBg.BorderSizePixel = 0
loadbarBg.Parent = loadbg
local loadbarBgC = Instance.new("UICorner")
loadbarBgC.CornerRadius = UDim.new(1, 0)
loadbarBgC.Parent = loadbarBg

local loadbarFill = Instance.new("Frame")
loadbarFill.Size = UDim2.new(0, 0, 1, 0)
loadbarFill.BackgroundColor3 = C_ACCENT
loadbarFill.BorderSizePixel = 0
loadbarFill.Parent = loadbarBg
local loadbarFillC = Instance.new("UICorner")
loadbarFillC.CornerRadius = UDim.new(1, 0)
loadbarFillC.Parent = loadbarFill

task.spawn(function()
    for i = 0, 100 do
        loadbarFill.Size = UDim2.new(i / 100, 0, 1, 0)
        task.wait(0.018)
    end
    loadsub.Text = "Готово"
    task.wait(0.35)
    local ti = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    tween:Create(loadbg, ti, {BackgroundTransparency = 1}):Play()
    tween:Create(loadtitle, ti, {TextTransparency = 1}):Play()
    tween:Create(loadsub, ti, {TextTransparency = 1}):Play()
    tween:Create(loadbarBg, ti, {BackgroundTransparency = 1}):Play()
    tween:Create(loadbarFill, ti, {BackgroundTransparency = 1}):Play()
    task.wait(0.55)
    loadgui:Destroy()
end)

-- ============================================================================
-- MAIN GUI
-- ============================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "CoinHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = pgui

local function mkcorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = p
end

local function mkstroke(p, color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or C_STROKE
    s.Thickness = thick or 1
    s.Parent = p
    return s
end

local function mkbtn(parent, text, pos, size, bg, cb)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = bg
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = C_TEXT
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.AutoButtonColor = false
    b.Parent = parent
    mkcorner(b, 6)
    if cb then
        b.MouseButton1Click:Connect(function() cb(b) end)
    end
    return b
end

-- dynamic island
local island = Instance.new("Frame")
island.Name = "DynamicIsland"
island.Size = UDim2.new(0, 220, 0, 30)
island.Position = UDim2.new(0.5, -110, 0, 12)
island.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
island.BorderSizePixel = 0
island.Parent = gui
mkcorner(island, 15)
mkstroke(island, Color3.fromRGB(42, 48, 62), 1)

local islandDot = Instance.new("Frame")
islandDot.Size = UDim2.new(0, 7, 0, 7)
islandDot.Position = UDim2.new(0, 10, 0.5, -3.5)
islandDot.BackgroundColor3 = Color3.fromRGB(100, 110, 130)
islandDot.BorderSizePixel = 0
islandDot.Parent = island
mkcorner(islandDot, 4)

local islandTime = Instance.new("TextLabel")
islandTime.Size = UDim2.new(0.5, -14, 1, 0)
islandTime.Position = UDim2.new(0, 22, 0, 0)
islandTime.BackgroundTransparency = 1
islandTime.Text = "00:00:00"
islandTime.TextColor3 = Color3.fromRGB(200, 210, 230)
islandTime.Font = Enum.Font.GothamBold
islandTime.TextSize = 13
islandTime.TextXAlignment = Enum.TextXAlignment.Left
islandTime.Parent = island

local islandCoins = Instance.new("TextLabel")
islandCoins.Size = UDim2.new(0.5, -8, 1, 0)
islandCoins.Position = UDim2.new(0.5, 0, 0, 0)
islandCoins.BackgroundTransparency = 1
islandCoins.Text = "0 монет"
islandCoins.TextColor3 = Color3.fromRGB(255, 200, 60)
islandCoins.Font = Enum.Font.GothamBold
islandCoins.TextSize = 13
islandCoins.TextXAlignment = Enum.TextXAlignment.Right
islandCoins.Parent = island

-- main frame
local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 260, 0, 340)
frame.Position = UDim2.new(0.5, -130, 0, 52)
frame.BackgroundColor3 = C_PANEL
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
mkcorner(frame, 10)
mkstroke(frame, C_STROKE, 1)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundTransparency = 1
header.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "CoinHub"
title.TextColor3 = C_TEXT
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minbtn = mkbtn(header, "-", UDim2.new(1, -56, 0, 5), UDim2.new(0, 22, 0, 24), C_OFF)
minbtn.TextSize = 14

local closebtn = mkbtn(header, "×", UDim2.new(1, -30, 0, 5), UDim2.new(0, 22, 0, 24), C_OFF)
closebtn.TextSize = 14

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -34)
body.Position = UDim2.new(0, 0, 0, 34)
body.BackgroundTransparency = 1
body.Parent = frame

local layoutY = 0
local function nextY(h, gap)
    gap = gap or 4
    local y = layoutY
    layoutY = layoutY + h + gap
    return y
end

local toggle = mkbtn(body, "Автосбор: ВЫКЛ", UDim2.new(0, 8, 0, nextY(28, 6)), UDim2.new(1, -16, 0, 28), C_OFF)

local modeRowY = nextY(24, 6)
local modeNormalBtn = mkbtn(body, "Обычный", UDim2.new(0, 8, 0, modeRowY), UDim2.new(0.5, -10, 0, 24), C_OFF)
local modeUnderBtn  = mkbtn(body, "Под землей", UDim2.new(0.5, 2, 0, modeRowY), UDim2.new(0.5, -10, 0, 24), C_OFF)

local resetRowY = nextY(24, 6)
local resetResetBtn = mkbtn(body, "Авто-Ресет", UDim2.new(0, 8, 0, resetRowY), UDim2.new(0.5, -10, 0, 24), C_ACCENT)
local resetFlingBtn = mkbtn(body, "Флинг мардера", UDim2.new(0.5, 2, 0, resetRowY), UDim2.new(0.5, -10, 0, 24), C_OFF)

layoutY = layoutY + 4

local optAvoid = mkbtn(body, "Обход игроков: ВКЛ", UDim2.new(0, 8, 0, nextY(24, 4)), UDim2.new(1, -16, 0, 24), Color3.fromRGB(38, 158, 182))
local optAfk   = mkbtn(body, "Анти-АФК: ВЫКЛ",     UDim2.new(0, 8, 0, nextY(24, 4)), UDim2.new(1, -16, 0, 24), C_OFF)
local optFling = mkbtn(body, "Анти-Флинг: ВКЛ",     UDim2.new(0, 8, 0, nextY(24, 4)), UDim2.new(1, -16, 0, 24), Color3.fromRGB(145, 76, 210))

layoutY = layoutY + 4

local function mkinput(label, getter, setter)
    local y = nextY(20, 2)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 120, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C_MUTED
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = body

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 92, 0, 20)
    box.Position = UDim2.new(1, -104, 0, y)
    box.BackgroundColor3 = C_PANEL2
    box.BorderSizePixel = 0
    box.Text = tostring(getter())
    box.TextColor3 = C_TEXT
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.ClearTextOnFocus = false
    box.Parent = body
    mkcorner(box, 5)

    box.FocusLost:Connect(function()
        local raw = box.Text:gsub(",", ".")
        local n = tonumber(raw)
        if n and n == n then
            box.Text = tostring(setter(n))
        else
            box.Text = tostring(getter())
        end
    end)
    return box
end

mkinput("Скорость:", function() return speed end, function(n)
    speed = math.clamp(n, 4, 300)
    return speed
end)

mkinput("Радиус игроков:", function() return avoidradius end, function(n)
    avoidradius = math.clamp(n, 2, 200)
    lastscant = 0
    return avoidradius
end)

mkinput("Макс. игроков:", function() return maxplayers end, function(n)
    maxplayers = math.clamp(math.floor(n), 1, 30)
    lastscant = 0
    return maxplayers
end)

mkinput("Смещение Y:", function() return yoffset end, function(n)
    yoffset = math.clamp(n, -25, 5)
    if undermap and enabled and isalive and isalive() and arenapos then
        holdpos = Vector3.new(arenapos.X, arenapos.Y + yoffset, arenapos.Z)
        curpos = nil
    end
    targetcoin = nil
    targetpart = nil
    holdt = 0
    lastscant = 0
    return yoffset
end)

local statlbl = Instance.new("TextLabel")
statlbl.Size = UDim2.new(1, -16, 0, 20)
statlbl.Position = UDim2.new(0, 8, 0, layoutY + 2)
statlbl.BackgroundTransparency = 1
statlbl.Text = "Онлайн: 00:00:00 | Монет: 0"
statlbl.TextColor3 = C_MUTED
statlbl.Font = Enum.Font.GothamMedium
statlbl.TextSize = 10
statlbl.TextXAlignment = Enum.TextXAlignment.Center
statlbl.Parent = body

frame.Size = UDim2.new(0, 260, 0, 34 + layoutY + 24)

-- ============================================================================
-- HELPERS
-- ============================================================================
local function addconn(c)
    conns[#conns + 1] = c
    return c
end

local function fmttime(sec)
    local s = math.floor(sec)
    return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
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
    undermapPhase = "approach"
    returnpos = nil
    clustermode = false
    stopwalk()
end

-- ============================================================================
-- CHARACTER BINDING
-- ============================================================================
local function unbindchar(p)
    local list = charconns[p]
    if list then
        for i = 1, #list do list[i]:Disconnect() end
        charconns[p] = nil
    end
    if p == plr then
        table.clear(myparts)
        mychar = nil
        myhum = nil
        myroot = nil
        walktrack = nil
        curchar = nil
        lastanimspeed = 0
    else
        otherparts[p] = nil
        otherdata[p] = nil
    end
end

local function bindchar(p, char)
    unbindchar(p)
    local list = {}
    local entry = {}
    local isme = p == plr
    if isme then
        mychar = char
        myparts = list
    else
        otherparts[p] = list
        otherdata[p] = entry
    end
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

local isalive
local applyalivestate
local applydeadstate

local function captureLobby()
    if myroot and myroot.Parent then
        local pos = myroot.Position
        if not lobbypos and pos.Y < 1000 then
            lobbypos = pos
        end
    end
end

local function hookplayer(p)
    if p.Character then bindchar(p, p.Character) end
    local pconns = {}
    plrconns[p] = pconns
    pconns[1] = p.CharacterAdded:Connect(function(char)
        bindchar(p, char)
        if p == plr then
            bagfull = false
            lastbag = 0
            respawnt = 0
            safepos = nil
            aliveApplied = false
            clearstate()
            task.delay(0.3, captureLobby)
            task.defer(function()
                task.wait(0.5)
                if undermap and enabled then
                    if isalive and isalive() then
                        applyalivestate()
                    else
                        applydeadstate()
                    end
                end
            end)
        end
    end)
    pconns[2] = p.CharacterRemoving:Connect(function()
        unbindchar(p)
    end)
end

for _, p in players:GetPlayers() do hookplayer(p) end
addconn(players.PlayerAdded:Connect(hookplayer))
addconn(players.PlayerRemoving:Connect(function(p)
    unbindchar(p)
    local pconns = plrconns[p]
    if pconns then
        for i = 1, #pconns do pconns[i]:Disconnect() end
        plrconns[p] = nil
    end
end))

-- ============================================================================
-- ROLE TRACKING — PlayerDataChanged remote
-- ============================================================================
task.spawn(function()
    local rem = rs:FindFirstChild("Remotes") or rs:WaitForChild("Remotes", 15)
    if not rem or not running then return end
    local gp = rem:FindFirstChild("Gameplay") or rem:WaitForChild("Gameplay", 15)
    if not gp or not running then return end
    local ev = gp:FindFirstChild("PlayerDataChanged") or gp:WaitForChild("PlayerDataChanged", 15)
    if not ev or not ev:IsA("RemoteEvent") or not running then return end
    addconn(ev.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then return end
        local newr, newd = {}, {}
        for _, info in pairs(data) do
            if type(info) == "table" and info.UserId then
                newr[info.UserId] = info.Role
                newd[info.UserId] = info.Dead
            end
        end
        roles, dead = newr, newd
    end))
end)

-- ============================================================================
-- WALK ANIMATION
-- ============================================================================
local function playwalk(char, hum)
    if curchar ~= char or not walktrack then
        curchar = char
        walktrack = nil
        lastanimspeed = 0
        local animator = hum:FindFirstChildOfClass("Animator")
        local animscript = animator and char:FindFirstChild("Animate")
        local walkfolder = animscript and animscript:FindFirstChild("walk")
        local walkanim = walkfolder and walkfolder:FindFirstChildWhichIsA("Animation")
        if walkanim then
            walktrack = animator:LoadAnimation(walkanim)
            walktrack.Looped = true
        end
    end
    if walktrack then
        local aspd = math.clamp(speed / 16, 0.5, 4)
        if not walktrack.IsPlaying then
            walktrack:Play(0.12)
            walktrack:AdjustSpeed(aspd)
            lastanimspeed = aspd
        elseif aspd ~= lastanimspeed then
            walktrack:AdjustSpeed(aspd)
            lastanimspeed = aspd
        end
    end
end

-- ============================================================================
-- ALIVE / DEAD STATE
-- ============================================================================
isalive = function()
    if not mychar or not myhum or not myroot or not myhum.Parent or not myroot.Parent or myhum.Health <= 0 then
        return false
    end
    local av = plr:FindFirstChild("Alive") or mychar:FindFirstChild("Alive")
    if av and av:IsA("BoolValue") then
        return av.Value == true
    end
    local aa = plr:GetAttribute("Alive")
    if aa == nil then aa = mychar:GetAttribute("Alive") end
    return aa == true
end

applydeadstate = function()
    if myroot and myroot.Parent then
        local p = myroot.Position
        if not lobbypos and p.Y < 1000 then
            lobbypos = p
        end
        local base = lobbypos or p
        safepos = Vector3.new(base.X, base.Y + safezoneoffset, base.Z)
        curpos = nil
        holdpos = nil
        myroot.CFrame = CFrame.new(safepos)
        myroot.AssemblyLinearVelocity = Vector3.zero
        myroot.AssemblyAngularVelocity = Vector3.zero
    end
    targetcoin = nil
    targetpart = nil
    holdt = 0
    undermapPhase = "approach"
    returnpos = nil
    clustermode = false
    aliveApplied = false
end

applyalivestate = function()
    local pos = myroot and myroot.Position
    if pos then
        if not holdpos or pos.Y > holdpos.Y then
            arenapos = pos
        end
    end
    local base = arenapos or lobbypos or pos
    if myroot and myroot.Parent and base then
        local target = Vector3.new(base.X, base.Y + yoffset, base.Z)
        myroot.CFrame = CFrame.new(target)
        curpos = target
        holdpos = target
        myroot.AssemblyLinearVelocity = Vector3.zero
        myroot.AssemblyAngularVelocity = Vector3.zero
    end
    lastscant = 0
    undermapPhase = "approach"
    returnpos = nil
    clustermode = false
    targetcoin = nil
    targetpart = nil
    holdt = 0
    aliveApplied = true
end

-- ============================================================================
-- TOGGLE HANDLERS
-- ============================================================================
local function setenabled(v)
    enabled = v
    toggle.Text = v and "Автосбор: ВКЛ" or "Автосбор: ВЫКЛ"
    toggle.BackgroundColor3 = v and C_SUCCESS or C_OFF
    islandDot.BackgroundColor3 = v and C_SUCCESS or Color3.fromRGB(100, 110, 130)
    if not v then
        clearstate()
        holdpos = nil
        if undermap and arenapos and myroot and myroot.Parent then
            myroot.CFrame = CFrame.new(arenapos)
            myroot.AssemblyLinearVelocity = Vector3.zero
            myroot.AssemblyAngularVelocity = Vector3.zero
        end
    else
        if undermap then
            if isalive() then
                applyalivestate()
            else
                applydeadstate()
            end
        end
    end
end

toggle.MouseButton1Click:Connect(function()
    setenabled(not enabled)
end)

local function setmode(under)
    local wasUnder = undermap
    undermap = under
    modeNormalBtn.BackgroundColor3 = under and C_OFF or C_ACCENT
    modeUnderBtn.BackgroundColor3  = under and C_ACCENT or C_OFF
    curpos = nil
    undermapPhase = "approach"
    returnpos = nil
    clustermode = false
    targetcoin = nil
    targetpart = nil
    holdt = 0
    aliveApplied = false
    if under and not wasUnder then
        if enabled then
            if isalive() then
                applyalivestate()
            else
                applydeadstate()
            end
        end
    elseif not under and wasUnder then
        safepos = nil
        holdpos = nil
        if enabled and isalive() and myroot and arenapos then
            myroot.CFrame = CFrame.new(arenapos)
            myroot.AssemblyLinearVelocity = Vector3.zero
            myroot.AssemblyAngularVelocity = Vector3.zero
            curpos = arenapos
        end
    end
end

modeNormalBtn.MouseButton1Click:Connect(function() setmode(false) end)
modeUnderBtn.MouseButton1Click:Connect(function() setmode(true) end)

local function setresetmode(m)
    resetmode = m
    resetResetBtn.BackgroundColor3 = (m == "reset") and C_ACCENT or C_OFF
    resetFlingBtn.BackgroundColor3 = (m == "fling") and C_ACCENT or C_OFF
end

resetResetBtn.MouseButton1Click:Connect(function() setresetmode("reset") end)
resetFlingBtn.MouseButton1Click:Connect(function() setresetmode("fling") end)

optAvoid.MouseButton1Click:Connect(function()
    avoidplayers = not avoidplayers
    optAvoid.Text = avoidplayers and "Обход игроков: ВКЛ" or "Обход игроков: ВЫКЛ"
    optAvoid.BackgroundColor3 = avoidplayers and Color3.fromRGB(38, 158, 182) or C_OFF
    lastscant = 0
end)

optAfk.MouseButton1Click:Connect(function()
    antiafk = not antiafk
    optAfk.Text = antiafk and "Анти-АФК: ВКЛ" or "Анти-АФК: ВЫКЛ"
    optAfk.BackgroundColor3 = antiafk and Color3.fromRGB(66, 122, 224) or C_OFF
end)

optFling.MouseButton1Click:Connect(function()
    antifling = not antifling
    optFling.Text = antifling and "Анти-Флинг: ВКЛ" or "Анти-Флинг: ВЫКЛ"
    optFling.BackgroundColor3 = antifling and Color3.fromRGB(145, 76, 210) or C_OFF
end)

-- ============================================================================
-- ANTI-AFK
-- ============================================================================
addconn(plr.Idled:Connect(function()
    if not antiafk then return end
    local cam = workspace.CurrentCamera
    local cf = cam and cam.CFrame or CFrame.new()
    vu:Button2Down(Vector2.zero, cf)
    task.wait(0.8)
    vu:Button2Up(Vector2.zero, cf)
end))

-- ============================================================================
-- DRAG
-- ============================================================================
local drag, dstart, spos = false, nil, nil

addconn(frame.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        drag = true
        dstart = inp.Position
        spos = frame.Position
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

-- ============================================================================
-- COLLAPSE / SHUTDOWN
-- ============================================================================
minbtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    body.Visible = not collapsed
    frame.Size = UDim2.new(0, 260, 0, collapsed and 34 or (34 + layoutY + 24))
    minbtn.Text = collapsed and "+" or "-"
end)

local function shutdown()
    if not running then return end
    running = false
    enabled = false
    antiafk = false
    antifling = false
    clearstate()
    holdpos = nil
    for i = 1, #conns do conns[i]:Disconnect() end
    table.clear(conns)
    for _, list in charconns do
        for i = 1, #list do list[i]:Disconnect() end
    end
    table.clear(charconns)
    for _, list in plrconns do
        for i = 1, #list do list[i]:Disconnect() end
    end
    table.clear(plrconns)
    for _, list in contconns do
        for i = 1, #list do list[i]:Disconnect() end
    end
    table.clear(contconns)
    table.clear(otherparts)
    table.clear(otherdata)
    table.clear(otherroots)
    table.clear(myparts)
    table.clear(coins)
    table.clear(coinparts)
    table.clear(containers)
    table.clear(failed)
    if gui.Parent then gui:Destroy() end
end

closebtn.MouseButton1Click:Connect(shutdown)

addconn(plr:GetAttributeChangedSignal("coinhubsid"):Connect(function()
    if plr:GetAttribute("coinhubsid") ~= sid then
        shutdown()
    end
end))

-- ============================================================================
-- COIN TRACKING
-- ============================================================================
local function validpart(p)
    return p and p.Parent and (p.Transparency < 1 or p:FindFirstChildOfClass("TouchTransmitter") ~= nil)
end

local function getpart(coin)
    if coin:GetAttribute("Collected") == true then return nil end
    local cached = coinparts[coin]
    if validpart(cached) then return cached end
    local found
    if coin:IsA("BasePart") then
        if coin.Transparency < 1 or coin:FindFirstChildOfClass("TouchTransmitter") then
            found = coin
        end
    elseif coin:IsA("Model") then
        local vis
        for _, d in coin:GetDescendants() do
            if d:IsA("BasePart") then
                if d:FindFirstChildOfClass("TouchTransmitter") then
                    found = d
                    break
                end
                if d.Transparency < 1 then vis = vis or d end
            end
        end
        found = found or vis
    end
    coinparts[coin] = found
    return found
end

local function dropcoin(obj)
    coins[obj] = nil
    coinparts[obj] = nil
    failed[obj] = nil
end

local function addcoin(obj)
    if obj:IsA("BasePart") or obj:IsA("Model") then
        coins[obj] = true
    end
end

local function dropcontainer(c)
    containers[c] = nil
    local list = contconns[c]
    if list then
        for i = 1, #list do list[i]:Disconnect() end
        contconns[c] = nil
    end
end

local function addcontainer(c)
    if containers[c] then return end
    containers[c] = true
    for _, ch in c:GetChildren() do addcoin(ch) end
    contconns[c] = {
        c.ChildAdded:Connect(addcoin),
        c.ChildRemoved:Connect(dropcoin),
        c.AncestryChanged:Connect(function()
            if not c:IsDescendantOf(workspace) then
                dropcontainer(c)
            end
        end),
    }
end

local function track(obj)
    local n = obj.Name
    if n == "CoinContainer" then
        addcontainer(obj)
    elseif names[n] then
        addcoin(obj)
    end
end

for _, obj in workspace:GetDescendants() do track(obj) end
addconn(workspace.DescendantAdded:Connect(track))

-- ============================================================================
-- PLAYER AVOIDANCE
-- ============================================================================
local function snapshotroots()
    table.clear(otherroots)
    for _, entry in otherdata do
        local r = entry.root
        local h = entry.hum
        if r and r.Parent and (not h or h.Health > 0) then
            otherroots[#otherroots + 1] = r.Position
        end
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
    local n = 0
    local r2 = clusterradius * clusterradius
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
    local now = os.clock()
    if avoidplayers then snapshotroots() end
    local r2 = avoidradius * avoidradius
    local best, bestpart
    local bestnear = math.huge
    local bestdist = math.huge
    for coin in coins do
        if coin.Parent and coin:IsDescendantOf(workspace) then
            local ft = failed[coin]
            if not ft or ft <= now then
                if ft then failed[coin] = nil end
                local p = getpart(coin)
                if p then
                    local pos = p.Position
                    local near = avoidplayers and countplayers(pos, r2) or 0
                    if not avoidplayers or near < maxplayers then
                        local d = pos - origin
                        local dsq = d:Dot(d)
                        if near < bestnear or (near == bestnear and dsq < bestdist) then
                            best = coin
                            bestpart = p
                            bestnear = near
                            bestdist = dsq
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

-- ============================================================================
-- BAG FULL REMOTE
-- ============================================================================
task.spawn(function()
    local rem = rs:FindFirstChild("Remotes") or rs:WaitForChild("Remotes", 15)
    if not rem or not running then return end
    local gp = rem:FindFirstChild("Gameplay") or rem:WaitForChild("Gameplay", 15)
    if not gp or not running then return end
    local ev = gp:FindFirstChild("CoinCollected") or gp:WaitForChild("CoinCollected", 15)
    if not ev or not ev:IsA("RemoteEvent") or not running then return end
    addconn(ev.OnClientEvent:Connect(function(_, cur, max)
        local c = tonumber(cur)
        local m = tonumber(max)
        if c then
            if c > lastbag then
                totalcoins += (c - lastbag)
            elseif c > 0 and c < lastbag then
                totalcoins += c
            end
            lastbag = c
        else
            totalcoins += 1
        end
        if c and m and m > 0 and c >= m then
            bagfull = true
        end
    end))
end)

-- ============================================================================
-- FLING MARUDER
-- ============================================================================
local function flingMaruder()
    if not myroot or not myroot.Parent then return false end

    -- 1. Find maruder via role table
    local maruderRoot, maruderHum, maruderName = nil, nil, nil

    for _, p in players:GetPlayers() do
        if p ~= plr and p.Character then
            local role = roles[p.UserId]
            if role and (role:lower():find("marud") or role:lower():find("maraud")) then
                local isDead = dead[p.UserId] == true
                local h = p.Character:FindFirstChildOfClass("Humanoid")
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r and r.Parent and (not h or h.Health > 0) and not isDead then
                    maruderRoot = r
                    maruderHum  = h
                    maruderName = p.Name
                    break
                end
            end
        end
    end

    -- Fallback: workspace name search
    if not maruderRoot then
        for _, obj in workspace:GetDescendants() do
            local nm = obj.Name:lower()
            if nm:find("marud") or nm:find("maraud") then
                if obj:IsA("BasePart") and obj.Parent then
                    maruderRoot = obj
                    break
                elseif obj:IsA("Model") then
                    local r = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                    if r then maruderRoot = r; break end
                end
            end
        end
    end

    if not maruderRoot or not maruderRoot.Parent then return false end

    -- 2. Pull self right next to maruder
    local marPos = maruderRoot.Position
    local pullPos = marPos + Vector3.new(0, 0, -3)
    myroot.CFrame = CFrame.new(pullPos)
    myroot.AssemblyLinearVelocity = Vector3.zero
    myroot.AssemblyAngularVelocity = Vector3.zero
    if myhum then myhum.Sit = false end

    -- 3. Launch maruder off the map
    local launchDir = (marPos - myroot.Position).Unit
    maruderRoot.AssemblyLinearVelocity = Vector3.new(
        launchDir.X * 400 + math.random(-100, 100),
        600,
        launchDir.Z * 400 + math.random(-100, 100)
    )
    maruderRoot.AssemblyAngularVelocity = Vector3.new(
        math.random(-100, 100),
        math.random(-100, 100),
        math.random(-100, 100)
    )
    if maruderHum then
        maruderHum.PlatformStand = true
    end

    print("[CoinHub] flung maruder:", maruderName or "unknown")
    return true
end

-- ============================================================================
-- STEPPED — NOCLIP + ANTIFLING
-- ============================================================================
addconn(runservice.Stepped:Connect(function()
    if noclip then
        local i = 1
        while i <= #myparts do
            local p = myparts[i]
            if p.Parent then
                if p.CanCollide then p.CanCollide = false end
                i += 1
            else
                local n = #myparts
                myparts[i] = myparts[n]
                myparts[n] = nil
            end
        end
    end

    if antifling then
        for p, list in otherparts do
            local i = 1
            while i <= #list do
                local pt = list[i]
                if pt.Parent then
                    if pt.CanCollide then pt.CanCollide = false end
                    i += 1
                else
                    local n = #list
                    list[i] = list[n]
                    list[n] = nil
                end
            end
            local entry = otherdata[p]
            local r = entry and entry.root
            if r and r.Parent then
                local lv = r.AssemblyLinearVelocity
                local av = r.AssemblyAngularVelocity
                if lv:Dot(lv) > 2500 or av:Dot(av) > 2500 then
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end

        if myroot and myroot.Parent then
            local lv = myroot.AssemblyLinearVelocity
            local av = myroot.AssemblyAngularVelocity
            if lv:Dot(lv) > 6400 or av:Dot(av) > 6400 then
                myroot.AssemblyLinearVelocity = Vector3.zero
                myroot.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end
end))

-- ============================================================================
-- MAIN HEARTBEAT LOOP
-- ============================================================================
addconn(runservice.Heartbeat:Connect(function(rawdt)
    local now = os.clock()

    if now - laststatt >= 1 then
        laststatt = now
        local tstr = fmttime(now - starttime)
        local cstr = tostring(totalcoins) .. " монет"
        statlbl.Text = "Онлайн: " .. tstr .. " | Монет: " .. tostring(totalcoins)
        islandTime.Text = tstr
        islandCoins.Text = cstr
    end

    -- DEAD / ALIVE STATE MACHINE
    local alive = isalive()

    if wasalive == nil then
        wasalive = alive
        if undermap and enabled then
            if alive then
                applyalivestate()
            else
                applydeadstate()
            end
        end
    elseif alive ~= wasalive then
        wasalive = alive
        if undermap and enabled then
            if alive then
                aliveApplied = false
                task.delay(0.4, function()
                    if running and undermap and enabled and isalive() and not aliveApplied then
                        applyalivestate()
                    end
                end)
            else
                applydeadstate()
            end
        end
    end

    -- UNDERGROUND: hold at safepos while dead
    if undermap and not alive then
        if safepos and myroot and myroot.Parent then
            myroot.CFrame = CFrame.new(safepos)
            myroot.AssemblyLinearVelocity = Vector3.zero
            myroot.AssemblyAngularVelocity = Vector3.zero
        end
        clearstate()
        return
    end

    -- NOT ENABLED
    if not enabled then
        if undermap and safepos and lobbypos and myroot and myroot.Parent and not alive then
            myroot.CFrame = CFrame.new(lobbypos)
            myroot.AssemblyLinearVelocity = Vector3.zero
            myroot.AssemblyAngularVelocity = Vector3.zero
            safepos = nil
        end
        clearstate()
        return
    end

    -- BAG FULL
    if bagfull then
        bagfull = false
        clearstate()
        if resetmode == "fling" then
            local ok = flingMaruder()
            if not ok and myhum then
                myhum.Health = 0
                respawnt = now + 0.8
            else
                respawnt = now + 0.5
            end
        else
            if myhum then myhum.Health = 0 end
            respawnt = now + 0.8
        end
        return
    end

    if respawnt > 0 then
        if now < respawnt then return end
        respawnt = 0
    end

    -- HARD HOLD under map while idle
    if undermap and enabled and alive and myroot and myroot.Parent then
        noclip = true

        if arenapos then
            local cur = myroot.Position
            if not targetcoin and undermapPhase ~= "return" then
                if holdpos and (cur - holdpos).Magnitude > 400 then
                    arenapos = cur
                    holdpos = Vector3.new(arenapos.X, arenapos.Y + yoffset, arenapos.Z)
                    curpos = holdpos
                    myroot.CFrame = CFrame.new(holdpos)
                    myroot.AssemblyLinearVelocity = Vector3.zero
                    myroot.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end

        if not targetcoin and undermapPhase ~= "return" and holdpos then
            myroot.CFrame = CFrame.new(holdpos)
            myroot.AssemblyLinearVelocity = Vector3.zero
            myroot.AssemblyAngularVelocity = Vector3.zero
        end
    end

    -- INVALIDATE TARGET
    if targetcoin then
        if not targetcoin.Parent or not targetpart or targetcoin:GetAttribute("Collected") == true or not validpart(targetpart) then
            if undermap and not clustermode and undermapPhase == "hold" then
                local base = curpos or (myroot and myroot.Position) or Vector3.zero
                returnpos = Vector3.new(base.X, base.Y + yoffset, base.Z)
                undermapPhase = "return"
            end
            targetcoin = nil
            targetpart = nil
            curpos = nil
            holdt = 0
            lastscant = 0
        else
            if now - lastcrowdt >= 0.15 then
                lastcrowdt = now
                if avoidplayers then
                    snapshotroots()
                    if countplayers(targetpart.Position, avoidradius * avoidradius) >= maxplayers then
                        if undermap and not clustermode and undermapPhase == "hold" then
                            local base = curpos or (myroot and myroot.Position) or Vector3.zero
                            returnpos = Vector3.new(base.X, base.Y + yoffset, base.Z)
                            undermapPhase = "return"
                        end
                        targetcoin = nil
                        targetpart = nil
                        curpos = nil
                        holdt = 0
                        lastscant = 0
                    end
                end
                if targetcoin and undermap then
                    local hascluster = countnearbycoins(targetpart.Position, targetcoin, now) > 0
                    if hascluster ~= clustermode then
                        clustermode = hascluster
                        if clustermode then
                            undermapPhase = "approach"
                            curpos = myroot.Position
                            holdt = 0
                        end
                    end
                end
            end
        end
    end

    -- SCAN NEW TARGET
    if not targetcoin and undermapPhase ~= "return" then
        if now - lastscant < 0.15 then return end
        lastscant = now
        targetcoin, targetpart = nearestcoin(myroot.Position)
        if targetcoin then
            clustermode = undermap and countnearbycoins(targetpart.Position, targetcoin, now) > 0
            undermapPhase = "approach"
            curpos = myroot.Position
            lastcheckpos = curpos
            lastcheckt = now
            lastcrowdt = now
            holdt = 0
        else
            clearstate()
            return
        end
    end

    -- MOVEMENT
    local dt = math.min(rawdt, 0.1)
    noclip = true
    playwalk(mychar, myhum)
    if not curpos then curpos = myroot.Position end
    if myhum.Sit then myhum.Sit = false end

    local useundermap = undermap and not clustermode

    local target
    if undermapPhase == "return" then
        if returnpos then
            target = returnpos
        else
            undermapPhase = "approach"
            lastscant = 0
        end
    elseif useundermap and undermapPhase == "approach" then
        if targetpart then
            local tp = targetpart.Position
            target = Vector3.new(tp.X, tp.Y + yoffset, tp.Z)
        end
    elseif useundermap and undermapPhase == "hold" then
        target = targetpart and targetpart.Position or nil
    else
        target = targetpart and targetpart.Position or nil
    end

    if not target then return end

    local dir = target - curpos
    local dist = dir.Magnitude
    local step = speed * dt
    curpos = dist <= step and target or (curpos + dir.Unit * step)

    if useundermap or undermapPhase == "return" then
        myroot.CFrame = CFrame.new(curpos)
        myroot.AssemblyLinearVelocity = Vector3.zero
        myroot.AssemblyAngularVelocity = Vector3.zero
    else
        local flat = Vector3.new(target.X, curpos.Y, target.Z)
        local fd = flat - curpos
        if fd:Dot(fd) > 0.0025 then
            myroot.CFrame = CFrame.lookAt(curpos, flat)
        else
            myroot.CFrame = CFrame.new(curpos) * myroot.CFrame.Rotation
        end
        myroot.AssemblyLinearVelocity = Vector3.zero
        myroot.AssemblyAngularVelocity = Vector3.zero
    end

    local at_target = dist <= step + 0.5

    if useundermap then
        if undermapPhase == "approach" then
            if at_target and targetpart then
                local tp = targetpart.Position
                myroot.CFrame = CFrame.new(tp)
                curpos = tp
                undermapPhase = "hold"
                holdt = 0
                lastcheckt = now
                lastcheckpos = tp
                myroot.AssemblyLinearVelocity = Vector3.zero
                myroot.AssemblyAngularVelocity = Vector3.zero
                return
            end
        elseif undermapPhase == "return" then
            if at_target then
                holdpos = curpos
                undermapPhase = "approach"
                curpos = nil
                returnpos = nil
                lastscant = 0
            end
        end
    end

    local waiting = (not useundermap) or undermapPhase == "hold"

    if waiting and at_target then
        holdt += dt
        if holdt >= 1.2 then
            if useundermap then
                local base = curpos or (myroot and myroot.Position) or Vector3.zero
                returnpos = Vector3.new(base.X, base.Y + yoffset, base.Z)
                undermapPhase = "return"
            end
            if targetcoin then failed[targetcoin] = now + 3 end
            targetcoin = nil
            targetpart = nil
            curpos = nil
            holdt = 0
            lastscant = 0
        end
    elseif waiting then
        holdt = 0
    end

    if waiting and not at_target then
        if now - lastcheckt > 1 then
            if lastcheckpos then
                local delta = myroot.Position - lastcheckpos
                if delta:Dot(delta) < 2.25 then
                    if useundermap then
                        local base = curpos or (myroot and myroot.Position) or Vector3.zero
                        returnpos = Vector3.new(base.X, base.Y + yoffset, base.Z)
                        undermapPhase = "return"
                    end
                    if targetcoin then failed[targetcoin] = now + 3 end
                    targetcoin = nil
                    targetpart = nil
                    curpos = nil
                    lastscant = 0
                    return
                end
            end
            lastcheckpos = myroot.Position
            lastcheckt = now
        end
    end
end))

-- initial lobby capture
task.delay(0.5, captureLobby)

-- ============================================================================
-- READY
-- ============================================================================
