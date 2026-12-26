-- Gravital Hub | By Slap_BroBR
-- LocalScript: StarterPlayer > StarterPlayerScripts (recomendado) | Keys: RightShift hub, F fly, N noclip (change in Settings)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
-- Se o Hub já está vivo (script em StarterGui roda de novo ao renascer), não recria
local existing = playerGui:FindFirstChild("GravitalHub")
if existing and existing:FindFirstChildOfClass("LocalScript") then return end

for _, name in ipairs({"GravityModificator", "GravityModificatorHub", "GravitalHub"}) do
	local old = playerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

local W, H = 540, 350
local BG = Color3.fromRGB(113, 83, 158)
local CARD = Color3.fromRGB(238, 231, 251)
local TEXT = Color3.fromRGB(48, 29, 78)
local MUTED = Color3.fromRGB(111, 88, 145)
local VIOLET = Color3.fromRGB(151, 108, 225)
local ON = Color3.fromRGB(126, 78, 207)
local white = Color3.new(1, 1, 1)

-- Helpers ----------------------------------------------------
local function make(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end
local function tween(obj, time, props, style, dir)
	TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad,
		dir or Enum.EasingDirection.Out), props):Play()
end
local function corner(obj, r)
	make("UICorner", {CornerRadius = UDim.new(0, r or 10)}, obj)
end
local function stroke(obj, color, transparency)
	make("UIStroke", {Color = color, Thickness = 1.5, Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, obj)
end
local function frame(parent, x, y, w, h, color, radius)
	local f = make("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color, BorderSizePixel = 0}, parent)
	corner(f, radius)
	return f
end
local function label(parent, text, x, y, w, h, size, color, align)
	return make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h), Font = Enum.Font.GothamBold, Text = text, TextSize = size,
		TextColor3 = color or TEXT, TextXAlignment = align or Enum.TextXAlignment.Left}, parent)
end
local function button(parent, text, x, y, w, h, color)
	local b = make("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color or CARD, BackgroundTransparency = 0.08, Font = Enum.Font.GothamBold, Text = text,
		TextSize = 13, TextColor3 = TEXT, AutoButtonColor = false}, parent)
	corner(b, 8)
	local zoom = make("UIScale", {}, b)
	b.MouseButton1Down:Connect(function() tween(zoom, 0.08, {Scale = 0.94}) end)
	local function rest() tween(zoom, 0.2, {Scale = 1}, Enum.EasingStyle.Back) end
	b.MouseButton1Up:Connect(rest)
	b.MouseLeave:Connect(rest)
	return b
end
-- Galaxy window ------------------------------------
local gui = make("ScreenGui", {Name = "GravitalHub", ResetOnSpawn = false,
	DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)

local function getViewportSize()
	local camera = workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(W, H)
end
-- Compatível com execução por executor: não depende do objeto global `script`.

local connections = {}
local function connect(signal, fn) table.insert(connections, signal:Connect(fn)) end
gui.Destroying:Connect(function()
	for _, c in ipairs(connections) do c:Disconnect() end
end)

local panel = make("CanvasGroup", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.fromRGB(226, 215, 246), BackgroundTransparency = 0.035, BorderSizePixel = 0,
	GroupTransparency = 1}, gui)
corner(panel, 18)
stroke(panel, VIOLET)
local panelGradient = make("UIGradient", {Rotation = 35, Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(247, 243, 255)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(226, 213, 249)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 183, 237)),
})}, panel)

-- nebulae and stars
for _, n in ipairs({{430, 60, Color3.fromRGB(202, 177, 245)}, {170, 320, Color3.fromRGB(177, 158, 232)}}) do
	for i = 1, 6 do
		local d = i * 36
		local glow = frame(panel, n[1], n[2], d, d, n[3], d)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.BackgroundTransparency = 0.96
	end
end
local random = Random.new()
-- Poucas estrelas estáticas: reduz objetos e animações para aliviar o celular.
for i = 1, 14 do
	local s = random:NextInteger(1, 2)
	local star = frame(panel, random:NextInteger(0, W), random:NextInteger(0, H), s, s, white, s)
	star.BackgroundTransparency = random:NextNumber(0.35, 0.7)
end

-- Gravital Hub icon supplied by the user
local GRAVITAL_ICON = "rbxassetid://70546154935237"
-- Download the transparent icon atlas from this repository and cache it locally.
local ICON_ATLAS_URL = "https://raw.githubusercontent.com/AGuyThatMakeVMs/Gravital-Hub/main/icons/atlas.b64"
local ICON_ATLAS_PATH = "GravitalHubIcons.png"
local iconAsset
local function decodeBase64(data)
 local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
 data = data:gsub("[^" .. chars .. "=]", "")
 return (data:gsub(".", function(x)
  if x == "=" then return "" end
  local r, f = "", (chars:find(x, 1, true) or 1) - 1
  for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i-1) > 0 and "1" or "0") end
  return r
 end):gsub("%d%d%d%d%d%d%d%d", function(x)
  local c = 0
  for i = 1, 8 do c = c + (x:sub(i,i) == "1" and 2^(8-i) or 0) end
  return string.char(c)
 end))
end
local function loadIconAtlas()
 if not (writefile and (getcustomasset or getsynasset)) then return nil end
 local ok, asset = pcall(function()
  if not (isfile and isfile(ICON_ATLAS_PATH)) then
   local encoded = game:HttpGet(ICON_ATLAS_URL)
   local bytes = decodeBase64(encoded)
   if #bytes < 100 then error("Icon atlas download failed") end
   writefile(ICON_ATLAS_PATH, bytes)
  end
  return (getcustomasset or getsynasset)(ICON_ATLAS_PATH)
 end)
 if ok then return asset end
 warn("[Gravital Hub] Icon atlas unavailable: " .. tostring(asset))
 return nil
end
iconAsset = loadIconAtlas()
local ICON_CELLS = {
 Home = Vector2.new(8, 8), Settings = Vector2.new(80, 8),
 Player = Vector2.new(152, 8), Visual = Vector2.new(8, 80),
 Effects = Vector2.new(80, 80), Close = Vector2.new(152, 80),
 Minimize = Vector2.new(8, 152), Search = Vector2.new(80, 152),
 Reset = Vector2.new(152, 152)
}
local function addAtlasIcon(parent, name, x, y, size, z)
 if not iconAsset then return nil end
 local offset = ICON_CELLS[name]
 if not offset then return nil end
 return make("ImageLabel", {Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(size,size),
  BackgroundTransparency=1, Image=iconAsset, ImageRectOffset=offset,
  ImageRectSize=Vector2.new(64,64), ScaleType=Enum.ScaleType.Fit, ZIndex=z or 3}, parent)
end

local function addGravitalIcon(parent, x, y, size, zIndex)
	-- Prioriza o atlas local, pois alguns clientes/executores não carregam o asset ID.
	local icon = addAtlasIcon(parent, "Home", x, y, size, zIndex or 5)
	if icon then return icon end
	-- Fallback visível caso o download do atlas também falhe.
	return make("TextLabel", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1, Text = "G", Font = Enum.Font.GothamBlack,
		TextSize = math.floor(size * 0.78), TextColor3 = white,
		TextStrokeColor3 = Color3.fromRGB(83, 52, 135), TextStrokeTransparency = 0.15,
		ZIndex = zIndex or 5
	}, parent)
end

local header = frame(panel, 0, 0, W, 48, Color3.fromRGB(91, 61, 139))
header.BackgroundTransparency = 0.02
make("UIGradient", {Rotation = 0, Color = ColorSequence.new(
	Color3.fromRGB(125, 91, 181), Color3.fromRGB(76, 48, 120))}, header)
header.Active = true
addGravitalIcon(header, 13, 7, 34, 3)
local headerTitle = label(header, "Gravital Hub", 55, 0, 260, 48, 20, white)
headerTitle.TextStrokeTransparency = 0.82
local minimizeBtn = button(header, "", W - 76, 8, 32, 32, Color3.fromRGB(207, 184, 244))
minimizeBtn.Text = ""
minimizeBtn.TextTransparency = 1
minimizeBtn.TextColor3 = Color3.fromRGB(67, 43, 101)
corner(minimizeBtn, 10)
stroke(minimizeBtn, Color3.fromRGB(255, 255, 255), 0.24)
make("UIGradient", {Rotation = 90, Color = ColorSequence.new(
	Color3.fromRGB(250, 245, 255), Color3.fromRGB(177, 145, 222))}, minimizeBtn)
-- Chevron drawn with UI frames so it renders consistently on mobile fonts.
local chevronLeft = make("Frame", {Position = UDim2.fromOffset(9, 14), Size = UDim2.fromOffset(9, 2.5),
	Rotation = 45, BackgroundColor3 = Color3.fromRGB(67, 43, 101), BorderSizePixel = 0}, minimizeBtn)
corner(chevronLeft, 2)
local chevronRight = make("Frame", {Position = UDim2.fromOffset(15, 14), Size = UDim2.fromOffset(9, 2.5),
	Rotation = -45, BackgroundColor3 = Color3.fromRGB(67, 43, 101), BorderSizePixel = 0}, minimizeBtn)
corner(chevronRight, 2)
local closeBtn = button(header, "", W - 40, 8, 32, 32, Color3.fromRGB(207, 184, 244))
closeBtn.Text = ""
closeBtn.TextTransparency = 1
closeBtn.TextColor3 = Color3.fromRGB(67, 43, 101)
corner(closeBtn, 10)
stroke(closeBtn, Color3.fromRGB(255, 255, 255), 0.24)
make("UIGradient", {Rotation = 90, Color = ColorSequence.new(
	Color3.fromRGB(250, 245, 255), Color3.fromRGB(177, 145, 222))}, closeBtn)
local closeLineA = make("Frame", {Position = UDim2.fromOffset(9, 15), Size = UDim2.fromOffset(14, 2.5),
	Rotation = 45, BackgroundColor3 = Color3.fromRGB(67, 43, 101), BorderSizePixel = 0}, closeBtn)
corner(closeLineA, 2)
local closeLineB = make("Frame", {Position = UDim2.fromOffset(9, 15), Size = UDim2.fromOffset(14, 2.5),
	Rotation = -45, BackgroundColor3 = Color3.fromRGB(67, 43, 101), BorderSizePixel = 0}, closeBtn)
corner(closeLineB, 2)

-- Tabs -------------------------------------------------------
local pages, tabButtons = {}, {}
local sidebar = frame(panel, 10, 58, 116, 282, Color3.fromRGB(187, 164, 222), 12)
sidebar.BackgroundTransparency = 0.10
stroke(sidebar, Color3.fromRGB(255, 255, 255), 0.68)

local highlight = frame(panel, 16, 66, 104, 38, VIOLET, 9)
make("UIGradient", {Rotation = 0, Color = ColorSequence.new(
	Color3.fromRGB(181, 145, 245), Color3.fromRGB(119, 83, 195))}, highlight)
stroke(highlight, Color3.fromRGB(255, 255, 255), 0.65)
frame(highlight, 6, 10, 3, 18, white, 2)

local current
local function selectTab(name)
	if current == name then return end
	current = name
	for n, page in pairs(pages) do
		page.Visible = n == name
		tween(tabButtons[n].button, 0.2, {TextColor3 = n == name and TEXT or MUTED})
	end
	tween(highlight, 0.3, {Position = UDim2.fromOffset(16, tabButtons[name].y)}, Enum.EasingStyle.Back)
	pages[name].Position = UDim2.fromOffset(160, 56)
	tween(pages[name], 0.25, {Position = UDim2.fromOffset(136, 56)})
end

local function newTab(name, i)
	local y = 66 + (i - 1) * 46
	local b = button(panel, name, 16, y, 104, 38)
	b.BackgroundTransparency = 1
	b.TextColor3 = MUTED
	b.TextSize = 14
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.ZIndex = 2
	make("UIPadding", {PaddingLeft = UDim.new(0, 34)}, b)
	addAtlasIcon(b, name, 8, 10, 18, 4)
	tabButtons[name] = {button = b, y = y}
	b.Activated:Connect(function() selectTab(name) end)
	local page = make("ScrollingFrame", {Position = UDim2.fromOffset(136, 56), Size = UDim2.fromOffset(398, 286),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = VIOLET,
		Active = true, ScrollingEnabled = true, ElasticBehavior = Enum.ElasticBehavior.Always,
		Visible = false, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0)}, panel)
	make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
	pages[name] = page
	return page
end

-- Controls --------------------------------------------------
local resets, respawns = {}, {}
local drag -- {input, move, finish}
local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end
local function row(page, h)
	local f = frame(page, 0, 0, 388, h, CARD)
	f.BackgroundTransparency = 0.055
	f.LayoutOrder = #page:GetChildren()
	stroke(f, Color3.fromRGB(255, 255, 255), 0.72)
	return f
end

local function toggle(page, name, apply)
	local card, on = row(page, 40), false
	label(card, name, 14, 0, 260, 40, 14)
	local b = button(card, "OFF", 314, 7, 62, 26, BG)
	local function set(v)
		on = v
		b.Text = on and "ON" or "OFF"
		tween(b, 0.2, {BackgroundColor3 = on and ON or BG})
		apply(on)
	end
	b.Activated:Connect(function() set(not on) end)
	table.insert(resets, function() if on then set(false) end end)
	table.insert(respawns, function() if on then apply(true) end end)
	return {set = set, get = function() return on end}
end

local function action(page, name, fn)
	local card = row(page, 40)
	local b = button(card, name, 6, 5, 376, 30, VIOLET)
	b.Activated:Connect(function() fn(b) end)
end

local function slider(page, name, min, max, getDefault, apply)
	local card = row(page, 62)
	label(card, name, 14, 4, 240, 24, 14)
	local valueText = label(card, "", 254, 4, 120, 24, 14, Color3.fromRGB(130, 210, 255), Enum.TextXAlignment.Right)
	local hit = make("TextButton", {Position = UDim2.fromOffset(16, 30), Size = UDim2.fromOffset(356, 28),
		BackgroundTransparency = 1, Text = ""}, card)
	local track = frame(hit, 0, 11, 356, 6, BG, 3)
	local fill = frame(track, 0, 0, 0, 6, VIOLET, 3)
	local knob = frame(track, 0, 3, 16, 16, TEXT, 8)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	local value
	local function show(v)
		local a = math.clamp((v - min) / (max - min), 0, 1)
		valueText.Text = tostring(math.floor(v + 0.5))
		fill.Size = UDim2.fromScale(a, 1)
		knob.Position = UDim2.fromScale(a, 0.5)
	end
	local function fromPos(pos)
		local a = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		value = math.floor(min + a * (max - min) + 0.5)
		show(value)
		apply(value)
	end
	hit.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		page.ScrollingEnabled = false
		drag = {input = input, move = fromPos, finish = function() page.ScrollingEnabled = true end}
		fromPos(input.Position)
	end)
	show(getDefault())
	table.insert(resets, function()
		if value then
			value = nil
			apply(getDefault())
		end
		show(getDefault())
	end)
	table.insert(respawns, function()
		if value then apply(value) else show(getDefault()) end
	end)
	return {get = function() return value or getDefault() end, reset = function() value = nil; show(getDefault()); apply(getDefault()) end}
end

-- Character and original values -----------------------------
local original = {walk = 16, jump = 50, usePower = false, hip = 2}
local function getHumanoid()
	return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function saveOriginals()
	local h = getHumanoid()
	if h then original = {walk = h.WalkSpeed, jump = h.JumpPower, usePower = h.UseJumpPower, hip = h.HipHeight} end
end
saveOriginals()

local camera = workspace.CurrentCamera
local saved = {gravity = workspace.Gravity, fov = camera.FieldOfView, zoom = player.CameraMaxZoomDistance}
local light = {}
for _, k in ipairs({"Brightness", "Ambient", "OutdoorAmbient", "ClockTime", "GlobalShadows", "FogEnd"}) do
	light[k] = Lighting[k]
end

local tabHome = newTab("Home", 1)
local tabPlayer = newTab("Player", 2)
local tabVisual = newTab("Visual", 3)
local tabEffects = newTab("Effects", 4)
local tabConfig = newTab("Settings", 5)

-- Home
local welcome = row(tabHome, 84)
local avatar = make("ImageLabel", {Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(60, 60),
	BackgroundColor3 = BG, BorderSizePixel = 0,
	Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"}, welcome)
corner(avatar, 30)
label(welcome, "Welcome,", 86, 18, 280, 20, 13, MUTED)
label(welcome, player.DisplayName, 86, 40, 280, 26, 20)
local statValues = {}
local statRow = row(tabHome, 66)
statRow.BackgroundTransparency = 1
for i, name in ipairs({"FPS", "Ping", "Players", "Session"}) do
	local box = frame(statRow, (i - 1) * 98, 0, 94, 66, CARD)
	box.BackgroundTransparency = 0.25
	label(box, name, 0, 8, 94, 18, 12, MUTED, Enum.TextXAlignment.Center)
	statValues[name] = label(box, "--", 0, 30, 94, 28, 18, TEXT, Enum.TextXAlignment.Center)
end
local credit = row(tabHome, 40)
label(credit, "Gravital Hub by Slap_BroBR", 0, 0, 388, 40, 13, MUTED, Enum.TextXAlignment.Center)

-- Player
local walkEnabled, jumpEnabled, gravityEnabled = false, false, false
local walkValue, jumpValue, gravityValue = original.walk, original.jump, workspace.Gravity
local walkSlider = slider(tabPlayer, "Walk Speed", 0, 200, function() return original.walk end, function(v)
	walkValue = v
	local h = getHumanoid()
	if h and walkEnabled then h.WalkSpeed = v end
end)
local walkToggle = toggle(tabPlayer, "Enable custom Walk Speed", function(on)
	walkEnabled = on
	local h = getHumanoid()
	if h then h.WalkSpeed = on and walkValue or original.walk end
end)
local jumpSlider = slider(tabPlayer, "Jump Power", 0, 200, function() return original.jump end, function(v)
	jumpValue = v
	local h = getHumanoid()
	if h and jumpEnabled then h.UseJumpPower = true; h.JumpPower = v end
end)
local jumpToggle = toggle(tabPlayer, "Enable custom Jump Power", function(on)
	jumpEnabled = on
	local h = getHumanoid()
	if h then h.UseJumpPower = on and true or original.usePower; h.JumpPower = on and jumpValue or original.jump end
end)
local infinite = false
toggle(tabPlayer, "Infinite Jump", function(on) infinite = on end)
connect(UIS.JumpRequest, function()
	local h = infinite and getHumanoid()
	if h and h.Health > 0 and not h.PlatformStand then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
action(tabPlayer, "Sit", function()
	local h = getHumanoid()
	if h then h.Sit = true end
end)

-- Visual
slider(tabVisual, "Field of View", 40, 120, function() return saved.fov end, function(v)
	camera.FieldOfView = v
end)
slider(tabVisual, "Max Camera Zoom", 10, 500, function() return saved.zoom end, function(v)
	player.CameraMaxZoomDistance = v
end)
local function effect(name, on, build)
	local root = getRoot()
	if not root then return end
	for _, d in ipairs(root:GetChildren()) do
		if d.Name == name then d:Destroy() end
	end
	if on then build(root) end
end
toggle(tabEffects, "Galaxy Trail", function(on)
	effect("GM_Trail", on, function(root)
		local a0 = make("Attachment", {Name = "GM_Trail", Position = Vector3.new(0, 1, 0)}, root)
		local a1 = make("Attachment", {Name = "GM_Trail", Position = Vector3.new(0, -1, 0)}, root)
		make("Trail", {Name = "GM_Trail", Attachment0 = a0, Attachment1 = a1, Lifetime = 0.6,
			Color = ColorSequence.new(VIOLET, Color3.fromRGB(60, 170, 255)),
			Transparency = NumberSequence.new(0.1, 1), LightEmission = 1}, root)
	end)
end)
toggle(tabEffects, "Star Sparkles", function(on)
	effect("GM_Sparkles", on, function(root)
		make("Sparkles", {Name = "GM_Sparkles", SparkleColor = VIOLET}, root)
	end)
end)

-- World
local gravitySlider = slider(tabPlayer, "Gravity", 0, 500, function() return saved.gravity end, function(v)
	gravityValue = v
	if gravityEnabled then workspace.Gravity = v end
end)
local gravityToggle = toggle(tabPlayer, "Enable custom Gravity", function(on)
	gravityEnabled = on
	workspace.Gravity = on and gravityValue or saved.gravity
end)
action(tabPlayer, "Reset Speed, Jump & Gravity", function()
	walkToggle.set(false); jumpToggle.set(false); gravityToggle.set(false)
	walkSlider.reset(); jumpSlider.reset(); gravitySlider.reset()
end)
slider(tabVisual, "Time of Day", 0, 24, function() return light.ClockTime end, function(v)
	Lighting.ClockTime = v
end)
toggle(tabVisual, "Fullbright", function(on)
	local gray = Color3.fromRGB(180, 180, 180)
	Lighting.Brightness = on and 2 or light.Brightness
	Lighting.Ambient = on and gray or light.Ambient
	Lighting.OutdoorAmbient = on and gray or light.OutdoorAmbient
	if on then Lighting.GlobalShadows = false else Lighting.GlobalShadows = light.GlobalShadows end
end)
local atmosphereDensity
toggle(tabVisual, "No Fog", function(on)
	Lighting.FogEnd = on and 100000 or light.FogEnd
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		if on then
			atmosphereDensity = atmosphere.Density
			atmosphere.Density = 0
		elseif atmosphereDensity then
			atmosphere.Density = atmosphereDensity
		end
	end
end)

-- More: Player
slider(tabPlayer, "Hip Height", 0, 30, function() return original.hip end, function(v)
	local h = getHumanoid()
	if h then h.HipHeight = v end
end)
local autoJump = false
toggle(tabPlayer, "Auto Jump", function(on) autoJump = on end)
action(tabPlayer, "Respawn", function()
	local h = getHumanoid()
	if h then h.Health = 0 end
end)

-- More: Visual
toggle(tabEffects, "Character Glow", function(on)
	effect("GM_Light", on, function(root)
		make("PointLight", {Name = "GM_Light", Color = VIOLET, Range = 18, Brightness = 3}, root)
	end)
end)
local outline
local function setOutline(on)
	if outline then outline:Destroy() outline = nil end
	if on and player.Character then
		outline = make("Highlight", {Adornee = player.Character, FillTransparency = 0.8,
			FillColor = VIOLET, OutlineColor = VIOLET}, player.Character)
	end
end
local rainbow = false
toggle(tabEffects, "Rainbow Outline", function(on)
	rainbow = on
	setOutline(on)
end)

-- More: World
local colors = make("ColorCorrectionEffect", {Name = "GravitalColors"}, Lighting)
gui.Destroying:Connect(function() colors:Destroy() end)
slider(tabEffects, "Saturation", -100, 100, function() return 0 end, function(v)
	colors.Saturation = v / 100
end)
slider(tabEffects, "Contrast", -50, 100, function() return 0 end, function(v)
	colors.Contrast = v / 100
end)

connect(RunService.Heartbeat, function()
	local h = getHumanoid()
	if autoJump and h and not h.PlatformStand and h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
	if rainbow and outline then
		local color = Color3.fromHSV((os.clock() * 0.2) % 1, 0.7, 1)
		outline.FillColor = color
		outline.OutlineColor = color
	end
end)

-- Settings: hub size
local sizes = {1, 0.85, 0.7}
local sizeIndex, userScale = 1, 1
local resizeHub -- set after the window code
action(tabConfig, "Hub Size: 100%", function(b)
	sizeIndex = sizeIndex % #sizes + 1
	userScale = sizes[sizeIndex]
	b.Text = "Hub Size: " .. math.floor(userScale * 100 + 0.5) .. "%"
	resizeHub()
end)

-- Ping and FPS
local hud = frame(gui, 0, 0, 112, 20, BG, 6)
hud.AnchorPoint = Vector2.new(0.5, 0.5)
hud.Position = UDim2.new(1, -64, 0, 18)
hud.Active = true
hud.BackgroundTransparency = 0.25
local hudText = label(hud, "-- FPS  -- ms", 0, 0, 112, 20, 11, TEXT, Enum.TextXAlignment.Center)
local frames, elapsed, session = 0, 0, 0

-- Settings
toggle(tabConfig, "Hide Ping and FPS", function(on) hud.Visible = not on end)
action(tabConfig, "Reset All", function()
	for _, fn in ipairs(resets) do fn() end
end)

connect(RunService.RenderStepped, function(dt)
	frames += 1
	elapsed += dt
	if elapsed < 0.5 then return end
	session += elapsed
	local fps = math.floor(frames / elapsed + 0.5)
	frames, elapsed = 0, 0
	local ok, ping = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if not ok then ping = player:GetNetworkPing() * 2000 end
	hudText.Text = string.format("%d FPS  %d ms", fps, math.floor(ping + 0.5))
	statValues.FPS.Text = tostring(fps)
	statValues.Ping.Text = math.floor(ping + 0.5) .. " ms"
	statValues.Players.Text = tostring(#Players:GetPlayers())
	statValues.Session.Text = math.floor(session / 60) .. " min"
end)

-- Open, close and drag -----------------------------------
local openBtn = make("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 42, 0.5, 0),
	Size = UDim2.fromOffset(62, 62), BackgroundColor3 = Color3.fromRGB(151, 111, 224),
	Text = "", AutoButtonColor = false, Visible = false, ZIndex = 20}, gui)
make("UIGradient", {Rotation = 45, Color = ColorSequence.new(
	Color3.fromRGB(220, 199, 255), Color3.fromRGB(105, 68, 190))}, openBtn)
corner(openBtn, 31)
stroke(openBtn, Color3.fromRGB(255, 255, 255), 0.02)
make("UIStroke", {Color = Color3.fromRGB(166, 124, 238), Thickness = 5, Transparency = 0.72}, openBtn)
addGravitalIcon(openBtn, 9, 9, 44, 21)
local openGlow = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.18, 1.18), BackgroundTransparency = 1, ZIndex = 19}, openBtn)
corner(openGlow, 40)
stroke(openGlow, Color3.fromRGB(205, 178, 255), 0.58)
openBtn.MouseEnter:Connect(function()
	tween(openBtn, 0.18, {Rotation = 8, Size = UDim2.fromOffset(66, 66)})
end)
openBtn.MouseLeave:Connect(function()
	tween(openBtn, 0.18, {Rotation = 0, Size = UDim2.fromOffset(62, 62)})
end)

local openScale = make("UIScale", {}, openBtn)
local scale = make("UIScale", {Scale = 0.6}, panel)
local fitScale, isOpen, anim, restPosition = 1, true, 0, panel.Position

local function setOpen(open)
	if open == isOpen then return end
	isOpen = open
	anim += 1
	local id = anim
	if drag and drag.finish then drag.finish() end
	drag = nil
	if open then
		panel.Visible = true
		openBtn.Visible = false
		tween(panel, 0.4, {Position = restPosition, Rotation = 0, GroupTransparency = 0}, Enum.EasingStyle.Back)
		tween(scale, 0.4, {Scale = fitScale}, Enum.EasingStyle.Back)
	else
		restPosition = panel.Position
		tween(panel, 0.3, {Position = openBtn.Position, Rotation = -8, GroupTransparency = 1},
			Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		tween(scale, 0.3, {Scale = 0.1}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		task.delay(0.3, function()
			if id ~= anim then return end
			panel.Visible = false
			openBtn.Visible = true
			openScale.Scale = 0
			tween(openScale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
		end)
	end
end

local function startDrag(input, target, onTap)
	local start = input.Position
	local p, view = target.Position, getViewportSize()
	local center = Vector2.new(p.X.Scale * view.X + p.X.Offset, p.Y.Scale * view.Y + p.Y.Offset)
	local moved = false
	drag = {input = input,
		move = function(pos)
			local dx, dy = pos.X - start.X, pos.Y - start.Y
			if not moved and math.abs(dx) + math.abs(dy) < 8 then return end
			moved = true
			local screen, size = getViewportSize(), target.AbsoluteSize
			target.Position = UDim2.fromOffset(
				math.clamp(center.X + dx, size.X / 2, math.max(screen.X - size.X / 2, size.X / 2)),
				math.clamp(center.Y + dy, size.Y / 2, math.max(screen.Y - size.Y / 2, size.Y / 2)))
		end,
		finish = function()
			if not moved and onTap then task.defer(onTap) end
		end}
end
header.InputBegan:Connect(function(input)
	if isPress(input) then startDrag(input, panel) end
end)
openBtn.InputBegan:Connect(function(input)
	if isPress(input) then startDrag(input, openBtn, function() setOpen(true) end) end
end)
connect(UIS.InputChanged, function(input)
	if not drag then return end
	local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if mouse or input == drag.input then drag.move(input.Position) end
end)
connect(UIS.InputEnded, function(input)
	if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
		local done = drag
		drag = nil
		done.finish()
	end
end)
minimizeBtn.MouseEnter:Connect(function()
	tween(minimizeBtn, 0.16, {BackgroundColor3 = Color3.fromRGB(232, 218, 255), Rotation = -5})
end)
minimizeBtn.MouseLeave:Connect(function()
	tween(minimizeBtn, 0.18, {BackgroundColor3 = Color3.fromRGB(207, 184, 244), Rotation = 0})
end)
minimizeBtn.Activated:Connect(function()
	tween(minimizeBtn, 0.10, {Rotation = -18, Size = UDim2.fromOffset(29, 29)})
	task.delay(0.10, function()
		if minimizeBtn.Parent then tween(minimizeBtn, 0.22, {Rotation = 0, Size = UDim2.fromOffset(32, 32)}, Enum.EasingStyle.Back) end
	end)
	setOpen(false)
end)
closeBtn.Activated:Connect(function()
	for _, fn in ipairs(resets) do fn() end
	anim += 1
	tween(panel, 0.25, {GroupTransparency = 1, Rotation = 6})
	tween(scale, 0.25, {Scale = fitScale * 0.6})
	task.delay(0.3, function() gui:Destroy() end)
end)

local function fit()
	local screen = getViewportSize()
	if screen.X <= 0 or screen.Y <= 0 then return end
	fitScale = math.clamp(math.min(1, (screen.Y - 16) / H, (screen.X - 16) / W) * userScale, 0.35, 1)
	restPosition = UDim2.fromScale(0.5, 0.5)
	if isOpen then
		scale.Scale = fitScale
		panel.Position = restPosition
	end
end
resizeHub = function()
	local position = panel.Position
	fit()
	panel.Position = position
	tween(scale, 0.25, {Scale = fitScale}, Enum.EasingStyle.Back)
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), fit)
if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit) end

local function onCharacter(char)
	if not char:WaitForChild("Humanoid", 10) then return end
	char:WaitForChild("HumanoidRootPart", 10)
	task.wait()
	saveOriginals()
	for _, fn in ipairs(respawns) do fn() end
end
connect(player.CharacterAdded, onCharacter)

-- Noclip -----------------------------------------------------
local noclipParts = {}
local noclip = toggle(tabPlayer, "Noclip", function(on)
	if on then return end
	for part in pairs(noclipParts) do
		if part.Parent then part.CanCollide = true end
	end
	noclipParts = {}
end)
do
	local children = tabPlayer:GetChildren()
	children[#children].LayoutOrder = -1 -- Noclip logo abaixo do Fly
end
connect(RunService.Stepped, function()
	if not noclip.get() or not player.Character then return end
	for _, part in ipairs(player.Character:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			noclipParts[part] = true
			part.CanCollide = false
		end
	end
end)

-- Fly (janela separada) --------------------------------------
local flying, flySpeed = false, 60
local flyObjects = {}
local goUp, goDown = false, false

local flyWindow = frame(gui, 0, 0, 200, 182, Color3.fromRGB(222, 211, 242), 14)
flyWindow.BackgroundTransparency = 0.12
flyWindow.AnchorPoint = Vector2.new(0.5, 0.5)
flyWindow.Position = UDim2.new(1, -116, 0.45, 0)
flyWindow.Active = true
flyWindow.Visible = false
stroke(flyWindow, VIOLET)
local flyScale = make("UIScale", {}, flyWindow)
local flyHeader = frame(flyWindow, 0, 0, 200, 36, Color3.fromRGB(205, 188, 234), 14)
flyHeader.BackgroundTransparency = 1
flyHeader.Active = true
label(flyHeader, "Fly", 14, 0, 100, 36, 16)
local flyClose = button(flyHeader, "X", 166, 6, 26, 24)
local flyButton = button(flyWindow, "Fly: OFF", 10, 40, 180, 34)
local minus = button(flyWindow, "-", 10, 82, 40, 32)
local speedBox = make("TextBox", {Position = UDim2.fromOffset(56, 82), Size = UDim2.fromOffset(88, 32),
	BackgroundColor3 = CARD, Font = Enum.Font.GothamBold, Text = tostring(flySpeed),
	TextColor3 = TEXT, TextSize = 15}, flyWindow)
corner(speedBox, 8)
local plus = button(flyWindow, "+", 150, 82, 40, 32)
label(flyWindow, "Speed", 10, 116, 180, 16, 11, MUTED, Enum.TextXAlignment.Center)
local upButton = button(flyWindow, "Up", 10, 138, 87, 34)
local downButton = button(flyWindow, "Down", 103, 138, 87, 34)

local function setSpeed(v)
	flySpeed = math.clamp(math.floor(v), 10, 300)
	speedBox.Text = tostring(flySpeed)
end
minus.Activated:Connect(function() setSpeed(flySpeed - 10) end)
plus.Activated:Connect(function() setSpeed(flySpeed + 10) end)
speedBox.FocusLost:Connect(function() setSpeed(tonumber(speedBox.Text) or flySpeed) end)

local function hold(b, setter)
	local held
	b.InputBegan:Connect(function(input)
		if isPress(input) then
			held = input
			setter(true)
		end
	end)
	connect(UIS.InputEnded, function(input)
		if held and (input == held or input.UserInputType == Enum.UserInputType.MouseButton1) then
			held = nil
			setter(false)
		end
	end)
end
hold(upButton, function(v) goUp = v end)
hold(downButton, function(v) goDown = v end)

local function setFly(on)
	for _, obj in ipairs(flyObjects) do obj:Destroy() end
	flyObjects = {}
	local h, root = getHumanoid(), getRoot()
	if h then h.PlatformStand = false end
	flying = on and h ~= nil and root ~= nil
	if flying then
		local attachment = make("Attachment", {}, root)
		local velocity = make("LinearVelocity", {Attachment0 = attachment, MaxForce = 1e6,
			VectorVelocity = Vector3.zero}, root)
		local align = make("AlignOrientation", {Attachment0 = attachment,
			Mode = Enum.OrientationAlignmentMode.OneAttachment, RigidityEnabled = true,
			CFrame = root.CFrame}, root)
		flyObjects = {velocity, align, attachment}
		h.PlatformStand = true
	end
	flyButton.Text = flying and "Fly: ON" or "Fly: OFF"
	tween(flyButton, 0.2, {BackgroundColor3 = flying and ON or CARD})
end
flyButton.Activated:Connect(function() setFly(not flying) end)

connect(RunService.RenderStepped, function()
	if not flying then return end
	local h, velocity, align = getHumanoid(), flyObjects[1], flyObjects[2]
	if not h or not velocity or not velocity.Parent then return end
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local direction = h.MoveDirection
	if flat.Magnitude > 0.01 then
		direction += Vector3.new(0, look.Y * direction:Dot(flat.Unit), 0)
		align.CFrame = CFrame.lookAt(Vector3.zero, flat)
	end
	local typing = UIS:GetFocusedTextBox() ~= nil
	if goUp or (not typing and UIS:IsKeyDown(Enum.KeyCode.Space)) then direction += Vector3.yAxis end
	if goDown or (not typing and UIS:IsKeyDown(Enum.KeyCode.LeftControl)) then direction -= Vector3.yAxis end
	velocity.VectorVelocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
end)

local function showFly(show)
	flyWindow.Visible = show
	if show then
		local screen = getViewportSize()
		local size = math.min(1, (screen.Y - 16) / 182)
		if UIS.TouchEnabled then
			size = math.min(size, 0.85)
			flyWindow.Position = UDim2.new(1, -100, 0.38, 0) -- acima do botão de pulo
		end
		flyScale.Scale = size * 0.5
		tween(flyScale, 0.3, {Scale = size}, Enum.EasingStyle.Back)
	else
		goUp, goDown = false, false
		setFly(false)
	end
end
flyClose.Activated:Connect(function() showFly(false) end)
flyHeader.InputBegan:Connect(function(input)
	if isPress(input) then startDrag(input, flyWindow) end
end)
hud.InputBegan:Connect(function(input)
	if isPress(input) then startDrag(input, hud) end
end)
action(tabPlayer, "Open Fly Menu", function()
	showFly(true)
	if UIS.TouchEnabled then setOpen(false) end -- libera a tela no celular
end)
local children = tabPlayer:GetChildren()
children[#children].LayoutOrder = -2 -- Fly no topo
table.insert(resets, function() showFly(false) end)
table.insert(respawns, function() if flying then setFly(true) end end)

-- Effects extras ---------------------------------------------
local blur = make("BlurEffect", {Name = "GravitalBlur", Size = 0}, Lighting)
local bloom = make("BloomEffect", {Name = "GravitalBloom", Enabled = false, Intensity = 0.8, Size = 30}, Lighting)
gui.Destroying:Connect(function()
	setFly(false)
	noclip.set(false)
	blur:Destroy()
	bloom:Destroy()
end)
slider(tabEffects, "Blur", 0, 40, function() return 0 end, function(v) blur.Size = v end)
toggle(tabEffects, "Bloom", function(on) bloom.Enabled = on end)

-- Keybinds ---------------------------------------------------
local binds = {
	{name = "Open / Close Hub", key = Enum.KeyCode.RightShift, run = function() setOpen(not isOpen) end},
	{name = "Toggle Fly", key = Enum.KeyCode.F, run = function()
		if not flyWindow.Visible then showFly(true) end
		setFly(not flying)
	end},
	{name = "Toggle Noclip", key = Enum.KeyCode.N, run = function() noclip.set(not noclip.get()) end},
}
local waiting
local function section(text)
	local card = row(tabConfig, 24)
	card.BackgroundTransparency = 1
	label(card, text, 4, 0, 300, 24, 14, MUTED)
end
section("Keybinds (tap, then press a key)")
for _, bind in ipairs(binds) do
	local card = row(tabConfig, 40)
	label(card, bind.name, 14, 0, 220, 40, 14)
	local b = button(card, bind.key.Name, 260, 6, 116, 28, BG)
	b.Activated:Connect(function()
		if waiting then waiting.button.Text = waiting.bind.key.Name end
		waiting = {bind = bind, button = b}
		b.Text = "Press a key..."
	end)
end
connect(UIS.InputBegan, function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if waiting then
		if input.KeyCode ~= Enum.KeyCode.Backspace and input.KeyCode ~= Enum.KeyCode.Escape then waiting.bind.key = input.KeyCode end
		waiting.button.Text = waiting.bind.key.Name
		waiting = nil
		return
	end
	if UIS:GetFocusedTextBox() then return end
	for i, bind in ipairs(binds) do
		-- o atalho do Hub funciona mesmo se o Shift Lock usar a tecla
		if input.KeyCode == bind.key and (i == 1 or not processed) then bind.run() end
	end
end)

-- Fixed light-violet palette ---------------------------------
-- Gravital Hub keeps one consistent light-purple visual identity.

local function keepOnScreen()
	local view = getViewportSize()
	if view.X <= 0 or view.Y <= 0 then return end
	for _, target in ipairs({openBtn, flyWindow, hud}) do
		local p = target.Position
		local x = p.X.Scale * view.X + p.X.Offset
		local y = p.Y.Scale * view.Y + p.Y.Offset
		if x < 0 or x > view.X or y < 0 or y > view.Y then
			target.Position = UDim2.fromOffset(math.clamp(x, 30, view.X - 30), math.clamp(y, 20, view.Y - 20))
		end
	end
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), keepOnScreen)
if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), keepOnScreen) end

if player.Character then task.spawn(onCharacter, player.Character) end
selectTab("Home")
fit()
scale.Scale = fitScale * 0.6
tween(scale, 0.45, {Scale = fitScale}, Enum.EasingStyle.Back)
tween(panel, 0.3, {GroupTransparency = 0})