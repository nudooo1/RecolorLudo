local CoreGui, Players = game:GetService("CoreGui"), game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function cleanText(str)
	if type(str) ~= "string" or str == "" then return str end
	if string.find(string.lower(str), "made%s*by") then
		return string.gsub(str, "([Mm][Aa][Dd][Ee]%s*[Bb][Yy]%s*:?%s*).*", "%1Ludoo00o")
	end
	str = string.gsub(str, "[Vv][Ee][Ss][Tt][Aa]", "Ludo")
	str = string.gsub(str, "[Vv][Oo][Ii][Dd][Ss][Cc][Oo][Pp][Ee]", "Ludo")
	str = string.gsub(str, "[Ff][Ee][Aa][Rr]%s*[Ll][Uu][Dd][Oo]", "Ludoo00o")
	return string.gsub(str, "[Ff][Ee][Aa][Rr]%s*", "")
end

local function fixIntro(parent)
	if not parent or parent:GetAttribute("LudoIntro") then return end
	local letters = {}
	for _, c in ipairs(parent:GetChildren()) do
		if c:IsA("TextLabel") and #c.Text == 1 and string.match(c.Text, "%a") then
			table.insert(letters, c)
		end
	end
	if #letters >= 5 then
		parent:SetAttribute("LudoIntro", true)
		table.sort(letters, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
		local word = {"L", "U", "D", "O"}
		for i, lbl in ipairs(letters) do
			local function sync()
				if word[i] then lbl.Text = word[i] else lbl.Text = ""; lbl.Visible = false end
			end
			sync()
			lbl:GetPropertyChangedSignal("Text"):Connect(sync)
		end
	end
end

local function makeCircleButton(obj)
	if not obj or not obj.Parent or obj:FindFirstChild("LudoBadge") then return end
	pcall(function()
		obj.ImageTransparency = 1
		obj.BackgroundTransparency = 1
		obj.BorderSizePixel = 0
	end)
	local oldStroke = obj:FindFirstChildOfClass("UIStroke")
	if oldStroke then oldStroke.Enabled = false end

	local badge = Instance.new("Frame")
	badge.Name, badge.Size, badge.AnchorPoint, badge.Position = "LudoBadge", UDim2.new(0, 52, 0, 52), Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
	badge.BackgroundColor3, badge.BorderSizePixel, badge.Active, badge.ZIndex = Color3.fromRGB(16, 16, 20), 0, false, (obj.ZIndex or 1) + 5
	badge.Parent = obj

	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
	local grad = Instance.new("UIGradient", badge)
	grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 58, 72)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 14))})
	grad.Rotation = 135

	local stroke = Instance.new("UIStroke", badge)
	stroke.Thickness, stroke.Color, stroke.Transparency = 2, Color3.fromRGB(230, 230, 245), 0.2

	local lbl = Instance.new("TextLabel", badge)
	lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 1
	lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.Active, lbl.ZIndex = "Ludo", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 14, false, badge.ZIndex + 1
end

local function onDescendant(obj)
	if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
		local function updateTxt()
			local cleaned = cleanText(obj.Text)
			if obj.Text ~= cleaned then obj.Text = cleaned end
		end
		updateTxt()
		obj:GetPropertyChangedSignal("Text"):Connect(updateTxt)
		if #obj.Text == 1 then task.defer(function() fixIntro(obj.Parent) end) end
	elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		local fullName = obj:GetFullName()
		if string.find(fullName, "RobloxGui") or string.find(fullName, "TopBar") then return end

		task.delay(0.2, function()
			if not obj or not obj.Parent then return end
			local lowerName = string.lower(obj.Name)
			local isNamedTarget = string.find(lowerName, "vesta", 1, true) or string.find(lowerName, "voidscope", 1, true)

			-- Hanya izinkan fallback posisi pojok kiri atas jika berada di luar PlayerGui (misalnya CoreGui / container script)
			local inPlayerGui = LocalPlayer and obj:IsDescendantOf(LocalPlayer)
			local pos = obj.AbsolutePosition
			local sz = obj.AbsoluteSize
			local isTopLeftScriptBtn = (not inPlayerGui)
				and obj.Image ~= ""
				and pos.X >= 0 and pos.X < 180
				and pos.Y >= 0 and pos.Y < 140
				and sz.X >= 70 and sz.X <= 260
				and sz.Y >= 24 and sz.Y <= 95

			if isNamedTarget or isTopLeftScriptBtn then
				makeCircleButton(obj)
			end
		end)
	end
end

local function watch(root)
	if not root then return end
	for _, d in ipairs(root:GetDescendants()) do onDescendant(d) end
	root.DescendantAdded:Connect(onDescendant)
end

watch(CoreGui)
if LocalPlayer then
	watch(LocalPlayer:FindFirstChild("PlayerGui"))
	LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "PlayerGui" then watch(child) end
	end)
end

local ok, err = pcall(function()
	local src = game:HttpGet("https://raw.githubusercontent.com/99xcr/vs/refs/heads/main/VoidscopeRecolor-1.lua")
	local fn = loadstring(src)
	if fn then fn() end
end)

if not ok then
	warn("[Ludo Wrapper] Gagal memuat script utama: " .. tostring(err))
end
