local _0x1 = game:GetService(string.char(80,108,97,121,101,114,115))
local _0x2 = game:GetService(string.char(87,111,114,107,115,112,97,99,101))
local _0x3 = game:GetService(string.char(82,101,112,108,105,99,97,116,101,100,83,116,111,114,97,103,101))
local _0x4 = game:GetService(string.char(85,115,101,114,73,110,112,117,116,83,101,114,118,105,99,101))
local _0x5 = game:GetService(string.char(82,117,110,83,101,114,118,105,99,101))
local _0x6 = game:GetService(string.char(86,105,114,116,117,97,108,85,115,101,114))
local _0x7 = _0x1.LocalPlayer
local _0x8 = _0x7:WaitForChild(string.char(80,108,97,121,101,114,71,117,105))
local _0x9 = tostring(os.clock()) .. tostring(math.random(1000, 9999))
_0x7:SetAttribute(string.char(99,111,105,110,104,117,98,115,105,100), _0x9)
for _, _0xa in _0x8:GetChildren() do
	if _0xa:IsA(string.char(83,99,114,101,101,110,71,117,105)) and (_0xa.Name == string.char(67,111,105,110,72,117,98) or _0xa.Name == string.char(67,111,105,110,67,111,108,108,101,99,116,111,114,71,117,105)) then
		_0xa:Destroy()
	end
end
local _0xb = true
local _0xc = false
local _0xd = false
local _0xe = true
local _0xf = 22
local _0x10 = false
local _0x11 = false
local _0x12 = nil
local _0x13 = nil
local _0x14 = nil
local _0x15 = nil
local _0x16 = nil
local _0x17 = nil
local _0x18 = 0
local _0x19 = os.clock()
local _0x1a = 0
local _0x1b = 0
local _0x1c = {}
local _0x1d = {}
local _0x1e = {}
local _0x1f = {}
local _0x20 = {}
local _0x21 = {}
local _0x22 = {[string.char(67,111,105,110,95,83,101,114,118,101,114)] = true, [string.char(67,111,105,110)] = true, [string.char(83,110,111,119,84,111,107,101,110)] = true, [string.char(84,111,107,101,110)] = true}
local _0x23 = Instance.new(string.char(83,99,114,101,101,110,71,117,105))
_0x23.Name = string.char(67,111,105,110,72,117,98)
_0x23.ResetOnSpawn = false
_0x23.Parent = _0x8
local _0x24 = Instance.new(string.char(70,114,97,109,101))
_0x24.Size = UDim2.new(0, 210, 0, 142)
_0x24.Position = UDim2.new(0.5, -105, 0, 60)
_0x24.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
_0x24.BorderSizePixel = 0
_0x24.Active = true
_0x24.Parent = _0x23
local _0x25 = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x25.CornerRadius = UDim.new(0, 8)
_0x25.Parent = _0x24
local _0x26 = Instance.new(string.char(85,73,83,116,114,111,107,101))
_0x26.Color = Color3.fromRGB(52, 58, 76)
_0x26.Thickness = 1
_0x26.Parent = _0x24
local _0x27 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x27.Size = UDim2.new(1, -38, 0, 24)
_0x27.Position = UDim2.new(0, 6, 0, 6)
_0x27.BackgroundColor3 = Color3.fromRGB(48, 52, 66)
_0x27.BorderSizePixel = 0
_0x27.Text = string.char(208,144,208,178,209,130,208,190,209,129,208,177,208,190,209,128,58,32,208,146,208,171,208,154,208,155)
_0x27.TextColor3 = Color3.fromRGB(240, 242, 248)
_0x27.Font = Enum.Font.GothamBold
_0x27.TextSize = 12
_0x27.Parent = _0x24
local _0x28 = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x28.CornerRadius = UDim.new(0, 6)
_0x28.Parent = _0x27
local _0x29 = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x29.Size = UDim2.new(0, 24, 0, 24)
_0x29.Position = UDim2.new(1, -30, 0, 6)
_0x29.BackgroundColor3 = Color3.fromRGB(48, 52, 66)
_0x29.BorderSizePixel = 0
_0x29.Text = string.char(215,150)
_0x29.TextColor3 = Color3.fromRGB(220, 224, 236)
_0x29.Font = Enum.Font.GothamBold
_0x29.TextSize = 14
_0x29.Parent = _0x24
local _0x2a = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x2a.CornerRadius = UDim.new(0, 6)
_0x2a.Parent = _0x29
local _0x2b = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x2b.Size = UDim2.new(1, -12, 0, 24)
_0x2b.Position = UDim2.new(0, 6, 0, 34)
_0x2b.BackgroundColor3 = Color3.fromRGB(48, 52, 66)
_0x2b.BorderSizePixel = 0
_0x2b.Text = string.char(208,144,208,189,209,130,208,184,45,208,144,208,164,208,154,58,32,208,146,208,171,208,154,208,155)
_0x2b.TextColor3 = Color3.fromRGB(240, 242, 248)
_0x2b.Font = Enum.Font.GothamBold
_0x2b.TextSize = 12
_0x2b.Parent = _0x24
local _0x2c = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x2c.CornerRadius = UDim.new(0, 6)
_0x2c.Parent = _0x2b
local _0x2d = Instance.new(string.char(84,101,120,116,66,117,116,116,111,110))
_0x2d.Size = UDim2.new(1, -12, 0, 24)
_0x2d.Position = UDim2.new(0, 6, 0, 62)
_0x2d.BackgroundColor3 = Color3.fromRGB(145, 76, 210)
_0x2d.BorderSizePixel = 0
_0x2d.Text = string.char(208,144,208,189,209,130,208,184,45,208,164,208,187,208,184,208,189,208,179,58,32,208,146,208,154,208,155)
_0x2d.TextColor3 = Color3.fromRGB(240, 242, 248)
_0x2d.Font = Enum.Font.GothamBold
_0x2d.TextSize = 12
_0x2d.Parent = _0x24
local _0x2e = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x2e.CornerRadius = UDim.new(0, 6)
_0x2e.Parent = _0x2d
local _0x2f = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x2f.Size = UDim2.new(0, 95, 0, 22)
_0x2f.Position = UDim2.new(0, 8, 0, 90)
_0x2f.BackgroundTransparency = 1
_0x2f.Text = string.char(208,161,208,186,208,190,209,128,208,190,209,129,209,130,209,140,58)
_0x2f.TextColor3 = Color3.fromRGB(185, 192, 212)
_0x2f.Font = Enum.Font.GothamMedium
_0x2f.TextSize = 12
_0x2f.TextXAlignment = Enum.TextXAlignment.Left
_0x2f.Parent = _0x24
local _0x30 = Instance.new(string.char(84,101,120,116,66,111,120))
_0x30.Size = UDim2.new(0, 96, 0, 22)
_0x30.Position = UDim2.new(1, -102, 0, 90)
_0x30.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
_0x30.BorderSizePixel = 0
_0x30.Text = tostring(_0xf)
_0x30.TextColor3 = Color3.fromRGB(240, 242, 248)
_0x30.Font = Enum.Font.GothamBold
_0x30.TextSize = 12
_0x30.ClearTextOnFocus = false
_0x30.Parent = _0x24
local _0x31 = Instance.new(string.char(85,73,67,111,114,110,101,114))
_0x31.CornerRadius = UDim.new(0, 5)
_0x31.Parent = _0x30
local _0x32 = Instance.new(string.char(84,101,120,116,76,97,98,101,108))
_0x32.Size = UDim2.new(1, -16, 0, 20)
_0x32.Position = UDim2.new(0, 8, 0, 116)
_0x32.BackgroundTransparency = 1
_0x32.Text = string.char(208,158,208,189,208,187,208,176,208,185,208,189,58,32,48,48,58,48,48,58,48,48,32,124,32,208,156,208,190,208,189,208,181,209,130,58,32,48)
_0x32.TextColor3 = Color3.fromRGB(170, 178, 200)
_0x32.Font = Enum.Font.GothamMedium
_0x32.TextSize = 11
_0x32.TextXAlignment = Enum.TextXAlignment.Center
_0x32.Parent = _0x24
local function _0x33(_0x34)
	_0x1c[#_0x1c + 1] = _0x34
	return _0x34
end
local function _0x35(_0x36)
	local _0x37 = math.floor(_0x36)
	local _0x38 = math.floor(_0x37 / 3600)
	local _0x39 = math.floor((_0x37 % 3600) / 60)
	local _0x3a = _0x37 % 60
	return string.format(string.char(37,48,50,100,58,37,48,50,100,58,37,48,50,100), _0x38, _0x39, _0x3a)
end
local function _0x3b(_0x3c, _0x3d)
	table.clear(_0x3d)
	if not _0x3c then return end
	for _, _0x3e in _0x3c:GetDescendants() do
		if _0x3e:IsA(string.char(66,97,115,101,80,97,114,116)) then
			_0x3d[#_0x3d + 1] = _0x3e
		end
	end
end
local function _0x3f(_0x40, _0x41)
	if _0x40 == _0x7 then
		_0x3b(_0x41, _0x21)
		_0x33(_0x41.DescendantAdded:Connect(function(_0x42)
			if _0x42:IsA(string.char(66,97,115,101,80,97,114,116)) then
				_0x21[#_0x21 + 1] = _0x42
			end
		end))
		return
	end
	local _0x43 = {}
	_0x3b(_0x41, _0x43)
	_0x20[_0x40] = _0x43
	_0x33(_0x41.DescendantAdded:Connect(function(_0x44)
		if _0x44:IsA(string.char(66,97,115,101,80,97,114,116)) then
			_0x43[#_0x43 + 1] = _0x44
		end
	end))
end
local function _0x45(_0x46)
	if _0x46.Character then
		_0x3f(_0x46, _0x46.Character)
	end
	_0x33(_0x46.CharacterAdded:Connect(function(_0x47)
		if _0x46 == _0x7 then
			_0x10 = false
			_0x1b = 0
			_0x12 = nil
			_0x13 = nil
			_0x11 = false
			_0x14 = nil
			_0x15 = nil
			_0x16 = nil
			_0x17 = nil
		end
		_0x3f(_0x46, _0x47)
	end))
	if _0x46 ~= _0x7 then
		_0x33(_0x46.CharacterRemoving:Connect(function()
			_0x20[_0x46] = nil
		end))
	end
end
for _, _0x48 in _0x1:GetPlayers() do
	_0x45(_0x48)
end
_0x33(_0x1.PlayerAdded:Connect(_0x45))
_0x33(_0x1.PlayerRemoving:Connect(function(_0x49)
	_0x20[_0x49] = nil
end))
local function _0x4a()
	if _0x12 and _0x12.IsPlaying then
		_0x12:Stop(0.15)
	end
end
local function _0x4b()
	_0x11 = false
	_0x14 = nil
	_0x15 = nil
	_0x16 = nil
	_0x17 = nil
	_0x4a()
end
local function _0x4c(_0x4d, _0x4e)
	if _0x13 ~= _0x4d or not _0x12 then
		_0x13 = _0x4d
		_0x12 = nil
		local _0x4f = _0x4e:FindFirstChildOfClass(string.char(65,110,105,109,97,116,111,114))
		if _0x4f then
			local _0x50 = _0x4d:FindFirstChild(string.char(65,110,105,109,97,116,101))
			local _0x51 = _0x50 and _0x50:FindFirstChild(string.char(119,97,108,107))
			local _0x52 = _0x51 and _0x51:FindFirstChildWhichIsA(string.char(65,110,105,109,97,116,105,111,110))
			if _0x52 then
				_0x12 = _0x4f:LoadAnimation(_0x52)
				_0x12.Looped = true
			end
		end
	end
	if _0x12 then
		if not _0x12.IsPlaying then
			_0x12:Play(0.12)
		end
		_0x12:AdjustSpeed(math.clamp(_0xf / 16, 0.5, 4))
	end
end
local function _0x53(_0x54)
	_0xc = _0x54
	_0x27.Text = _0x54 and string.char(208,144,208,178,209,130,208,190,209,129,208,177,208,190,209,128,58,32,208,146,208,154,208,155) or string.char(208,144,208,178,209,130,208,190,209,129,208,177,208,190,209,128,58,32,208,146,208,171,208,154,208,155)
	_0x27.BackgroundColor3 = _0x54 and Color3.fromRGB(46, 175, 110) or Color3.fromRGB(48, 52, 66)
	if not _0x54 then
		_0x4b()
	end
end
_0x27.MouseButton1Click:Connect(function()
	_0x53(not _0xc)
end)
_0x2b.MouseButton1Click:Connect(function()
	_0xd = not _0xd
	_0x2b.Text = _0xd and string.char(208,144,208,189,209,130,208,184,45,208,144,208,164,208,154,58,32,208,146,208,154,208,155) or string.char(208,144,208,189,209,130,208,184,45,208,144,208,164,208,154,58,32,208,146,208,171,208,154,208,155)
	_0x2b.BackgroundColor3 = _0xd and Color3.fromRGB(66, 122, 224) or Color3.fromRGB(48, 52, 66)
end)
_0x2d.MouseButton1Click:Connect(function()
	_0xe = not _0xe
	_0x2d.Text = _0xe and string.char(208,144,208,189,209,130,208,184,45,208,164,208,187,208,184,208,189,208,179,58,32,208,146,208,154,208,155) or string.char(208,144,208,189,209,130,208,184,45,208,164,208,187,208,184,208,189,208,179,58,32,208,146,208,171,208,154,208,155)
	_0x2d.BackgroundColor3 = _0xe and Color3.fromRGB(145, 76, 210) or Color3.fromRGB(48, 52, 66)
end)
_0x33(_0x7.Idled:Connect(function()
	if not _0xd then return end
	local _0x55 = _0x2.CurrentCamera
	_0x6:Button2Down(Vector2.new(0, 0), _0x55 and _0x55.CFrame or CFrame.new())
	task.wait(0.8)
	_0x6:Button2Up(Vector2.new(0, 0), _0x55 and _0x55.CFrame or CFrame.new())
end))
_0x30.FocusLost:Connect(function()
	local _0x56 = tonumber(_0x30.Text:gsub(string.char(44), string.char(46)))
	if _0x56 and _0x56 > 0 then
		_0xf = math.clamp(_0x56, 4, 300)
	end
	_0x30.Text = tostring(_0xf)
end)
local _0x57 = false
local _0x58
local _0x59
_0x33(_0x24.InputBegan:Connect(function(_0x5a)
	if _0x5a.UserInputType == Enum.UserInputType.MouseButton1 or _0x5a.UserInputType == Enum.UserInputType.Touch then
		_0x57 = true
		_0x58 = _0x5a.Position
		_0x59 = _0x24.Position
	end
end))
_0x33(_0x4.InputEnded:Connect(function(_0x5b)
	if _0x5b.UserInputType == Enum.UserInputType.MouseButton1 or _0x5b.UserInputType == Enum.UserInputType.Touch then
		_0x57 = false
	end
end))
_0x33(_0x4.InputChanged:Connect(function(_0x5c)
	if _0x57 and (_0x5c.UserInputType == Enum.UserInputType.MouseMovement or _0x5c.UserInputType == Enum.UserInputType.Touch) then
		local _0x5d = _0x5c.Position - _0x58
		_0x24.Position = UDim2.new(_0x59.X.Scale, _0x59.X.Offset + _0x5d.X, _0x59.Y.Scale, _0x59.Y.Offset + _0x5d.Y)
	end
end))
local function _0x5e()
	if not _0xb then return end
	_0xb = false
	_0xc = false
	_0xd = false
	_0xe = false
	_0x4b()
	for _, _0x5f in _0x1c do
		_0x5f:Disconnect()
	end
	table.clear(_0x1c)
	table.clear(_0x20)
	table.clear(_0x21)
	if _0x23.Parent then
		_0x23:Destroy()
	end
end
_0x29.MouseButton1Click:Connect(_0x5e)
_0x33(_0x7:GetAttributeChangedSignal(string.char(99,111,105,110,104,117,98,115,105,100)):Connect(function()
	if _0x7:GetAttribute(string.char(99,111,105,110,104,117,98,115,105,100)) ~= _0x9 then
		_0x5e()
	end
end))
_0x33(_0x5.Stepped:Connect(function()
	if _0x11 then
		for _0x60 = 1, #_0x21 do
			local _0x61 = _0x21[_0x60]
			if _0x61.Parent and _0x61.CanCollide then
				_0x61.CanCollide = false
			end
		end
	end
	if _0xe then
		for _, _0x62 in _0x20 do
			for _0x63 = 1, #_0x62 do
				local _0x64 = _0x62[_0x63]
				if _0x64.Parent then
					if _0x64.CanCollide then
						_0x64.CanCollide = false
					end
					if _0x64.AssemblyLinearVelocity.Magnitude > 50 or _0x64.AssemblyAngularVelocity.Magnitude > 50 then
						_0x64.AssemblyLinearVelocity = Vector3.zero
						_0x64.AssemblyAngularVelocity = Vector3.zero
					end
				end
			end
		end
		local _0x65 = _0x7.Character
		local _0x66 = _0x65 and _0x65:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
		if _0x66 and (_0x66.AssemblyLinearVelocity.Magnitude > 80 or _0x66.AssemblyAngularVelocity.Magnitude > 80) then
			_0x66.AssemblyLinearVelocity = Vector3.zero
			_0x66.AssemblyAngularVelocity = Vector3.zero
		end
	end
end))
local function _0x67()
	local _0x68 = _0x7.Character
	if not _0x68 then return nil, nil, nil end
	return _0x68, _0x68:FindFirstChildOfClass(string.char(72,117,109,97,110,111,105,100)), _0x68:FindFirstChild(string.char(72,117,109,97,110,111,105,100,82,111,111,116,80,97,114,116))
end
local function _0x69()
	local _0x6a, _0x6b, _0x6c = _0x67()
	if not _0x6b or not _0x6c or _0x6b.Health <= 0 then return false end
	local _0x6d = _0x7:FindFirstChild(string.char(65,108,105,118,101)) or _0x6a:FindFirstChild(string.char(65,108,105,118,101))
	if _0x6d and _0x6d:IsA(string.char(66,111,111,108,86,97,108,117,101)) and not _0x6d.Value then return false end
	local _0x6e = _0x7:GetAttribute(string.char(65,108,105,118,101))
	if _0x6e == nil then _0x6e = _0x6a:GetAttribute(string.char(65,108,105,118,101)) end
	if _0x6e == false then return false end
	return true
end
local function _0x6f(_0x70)
	if _0x70.Name == string.char(67,111,105,110,67,111,110,116,97,105,110,101,114) then
		_0x1d[_0x70] = true
	elseif _0x22[_0x70.Name] and (_0x70:IsA(string.char(66,97,115,101,80,97,114,116)) or _0x70:IsA(string.char(77,111,100,101,108))) then
		_0x1e[_0x70] = true
	end
end
local function _0x71(_0x72)
	_0x1d[_0x72] = nil
	_0x1e[_0x72] = nil
	_0x1f[_0x72] = nil
end
for _, _0x73 in _0x2:GetDescendants() do
	_0x6f(_0x73)
end
_0x33(_0x2.DescendantAdded:Connect(_0x6f))
_0x33(_0x2.DescendantRemoving:Connect(_0x71))
local function _0x74(_0x75)
	if _0x75:GetAttribute(string.char(67,111,108,108,101,99,116,101,100)) == true then return nil end
	if _0x75:IsA(string.char(66,97,115,101,80,97,114,116)) then
		if _0x75:FindFirstChildOfClass(string.char(84,111,117,99,104,84,114,97,110,115,109,105,116,116,101,114)) or _0x75.Transparency < 1 then
			return _0x75
		end
		return nil
	end
	if _0x75:IsA(string.char(77,111,100,101,108)) then
		local _0x76
		for _, _0x77 in _0x75:GetDescendants() do
			if _0x77:IsA(string.char(66,97,115,101,80,97,114,116)) then
				if _0x77:FindFirstChildOfClass(string.char(84,111,117,99,104,84,114,97,110,115,109,105,116,116,101,114)) then return _0x77 end
				if _0x77.Transparency < 1 then _0x76 = _0x76 or _0x77 end
			end
		end
		return _0x76
	end
	return nil
end
local function _0x78(_0x79)
	local _0x7a = os.clock()
	local _0x7b, _0x7c, _0x7d = nil, nil, math.huge
	local function _0x7e(_0x7f)
		if not _0x7f:IsDescendantOf(_0x2) then return end
		if (_0x1f[_0x7f] or 0) > _0x7a then return end
		local _0x80 = _0x74(_0x7f)
		if not _0x80 then return end
		local _0x81 = (_0x80.Position - _0x79).Magnitude
		if _0x81 < _0x7d then
			_0x7b, _0x7c, _0x7d = _0x7f, _0x80, _0x81
		end
	end
	for _0x82 in _0x1d do
		if _0x82:IsDescendantOf(_0x2) then
			for _, _0x83 in _0x82:GetChildren() do
				_0x7e(_0x83)
			end
		else
			_0x1d[_0x82] = nil
		end
	end
	for _0x84 in _0x1e do
		if _0x84:IsDescendantOf(_0x2) then
			_0x7e(_0x84)
		else
			_0x1e[_0x84] = nil
		end
	end
	return _0x7b, _0x7c, _0x7d
end
task.spawn(function()
	local _0x85 = _0x3:FindFirstChild(string.char(82,101,109,111,116,101,115)) or _0x3:WaitForChild(string.char(82,101,109,111,116,101,115), 15)
	if not _0x85 or not _0xb then return end
	local _0x86 = _0x85:FindFirstChild(string.char(71,97,109,101,112,108,97,121)) or _0x85:WaitForChild(string.char(71,97,109,101,112,108,97,121), 15)
	if not _0x86 or not _0xb then return end
	local _0x87 = _0x86:FindFirstChild(string.char(67,111,105,110,67,111,108,108,101,99,116,101,100)) or _0x86:WaitForChild(string.char(67,111,105,110,67,111,108,108,101,99,116,101,100), 15)
	if not _0x87 or not _0x87:IsA(string.char(82,101,109,111,116,101,69,118,101,110,116)) or not _0xb then return end
	_0x33(_0x87.OnClientEvent:Connect(function(_, _0x88, _0x89)
		local _0x8a = tonumber(_0x88)
		local _0x8b = tonumber(_0x89)
		if _0x8a then
			if _0x8a > _0x1b then
				_0x1a += (_0x8a - _0x1b)
			else
				_0x1a += 1
			end
			_0x1b = _0x8a
		else
			_0x1a += 1
		end
		if _0x8a and _0x8b and _0x8b > 0 and _0x8a >= _0x8b then
			_0x10 = true
		end
	end))
end)
task.spawn(function()
	while _0xb do
		_0x32.Text = string.char(208,158,208,189,208,187,208,176,208,185,208,189,58,32) .. _0x35(os.clock() - _0x19) .. string.char(32,124,32,208,156,208,190,208,189,208,181,209,130,58,32) .. tostring(_0x1a)
		task.wait(1)
	end
end)
while _0xb do
	local _0x8c = math.min(_0x5.Heartbeat:Wait(), 0.1)
	if _0xc and _0x69() then
		local _0x8d, _0x8e, _0x8f = _0x67()
		if _0x10 then
			_0x10 = false
			_0x4b()
			_0x8e.Health = 0
			task.wait(0.8)
		else
			if not _0x14 or not _0x15 or not _0x14:IsDescendantOf(_0x2) or not _0x74(_0x14) then
				_0x14, _0x15 = _0x78(_0x8f.Position)
				_0x16 = _0x8f.Position
				_0x17 = _0x16
				_0x18 = os.clock()
			end
			if _0x14 and _0x15 then
				_0x11 = true
				_0x4c(_0x8d, _0x8e)
				if not _0x16 then
					_0x16 = _0x8f.Position
				end
				if _0x8e.Sit then
					_0x8e.Sit = false
				end
				local _0x90 = _0x15.Position
				local _0x91 = _0x90 - _0x16
				local _0x92 = _0x91.Magnitude
				local _0x93 = _0xf * _0x8c
				_0x16 = _0x92 <= _0x93 and _0x90 or (_0x16 + _0x91.Unit * _0x93)
				local _0x94 = Vector3.new(_0x90.X, _0x16.Y, _0x90.Z)
				if (_0x94 - _0x16).Magnitude > 0.05 then
					_0x8f.CFrame = CFrame.lookAt(_0x16, _0x94)
				else
					_0x8f.CFrame = CFrame.new(_0x16) * (_0x8f.CFrame - _0x8f.CFrame.Position)
				end
				_0x8f.AssemblyLinearVelocity = Vector3.zero
				_0x8f.AssemblyAngularVelocity = Vector3.zero
				if os.clock() - _0x18 > 1 then
					if _0x17 and (_0x8f.Position - _0x17).Magnitude < 1.5 and _0x92 > 3 then
						_0x1f[_0x14] = os.clock() + 3
						_0x14 = nil
						_0x15 = nil
						_0x16 = nil
					else
						_0x17 = _0x8f.Position
						_0x18 = os.clock()
					end
				end
				if _0x92 <= _0x93 + 0.5 then
					_0x14 = nil
					_0x15 = nil
					_0x16 = nil
				end
			else
				_0x4b()
			end
		end
	else
		_0x4b()
	end
end
