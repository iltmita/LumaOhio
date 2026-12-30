-- Luma Hub Modular Loader (LumaOhio repo)
local Luma = loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/Library.luau?t=" .. tick()))()

if not Luma or not Luma.Window then
    warn("[Luma] Failed to load library")
    return
end

-- Load cores
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/ItemLooter.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/ChristmasFarm.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/TpToPlatoform.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/HpRescue.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/BankCash.luau?t=" .. tick()))()
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/ItemsOnSale.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/vehiclefarm%2Cluau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/invisiblity.luau?t=" .. tick()))()
end)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/EquipLogic.luau?t=" .. tick()))()
end)
end)

-- ========== Settings Save/Load ==========
local SETTINGS_FILE = "LumaHub_Settings.json"
local HttpService = game:GetService("HttpService")

local defaultSettings = {
    motion = true, speed = 1, glow = true, feedback = true,
    fontSize = Luma.DefaultFontSize or 13, accentIndex = 1, glass = 6,
    movable = true, sorting = false, hotkeyIndex = 1,
    notices = true, duration = 2,
    hpRescue = false, hpThreshold = 30,
    autoCollect = false, farmEnabled = false,
    bankCash = false,
    itemsOnSale = false,
    itemsOnSaleCount = 1,
    vehicleLockpick = false,
    invis = false,
}

local function loadSettings()
    if not isfile or not readfile then return defaultSettings end
    local ok, data = pcall(function()
        if isfile(SETTINGS_FILE) then
            return HttpService:JSONDecode(readfile(SETTINGS_FILE))
        end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(defaultSettings) do
            if data[k] == nil then data[k] = v end
        end
        return data
    end
    return defaultSettings
end

local function saveSettings(settings)
    if not writefile then return end
    pcall(function()
        writefile(SETTINGS_FILE, HttpService:JSONEncode(settings))
    end)
end

local settings = loadSettings()

-- ========== Platform ==========
local PLATFORM_POSITION = Vector3.new(0, 500, 0)
local PLATFORM_SIZE = Vector3.new(200, 2, 200)

local function createDefaultPlatform()
    local old = workspace:FindFirstChild("ScriptPlatform")
    if old then old:Destroy() end
    local platform = Instance.new("Part")
    platform.Name = "ScriptPlatform"
    platform.Size = PLATFORM_SIZE
    platform.Position = PLATFORM_POSITION
    platform.Anchored = true
    platform.CanCollide = true
    platform.CanTouch = false
    platform.CanQuery = false
    platform.Color = Color3.fromRGB(40, 40, 50)
    platform.Material = Enum.Material.SmoothPlastic
    platform.Transparency = 0.35
    platform.Parent = workspace
    return platform
end

createDefaultPlatform()

task.defer(function()
    if _G.teleportPlatformItems then _G.teleportPlatformItems()
    elseif _G.teleportWorkbench then _G.teleportWorkbench() end
end)

-- Build UI
local colors = {
    Color3.fromRGB(178,126,255), Color3.fromRGB(103,173,255),
    Color3.fromRGB(82,221,210), Color3.fromRGB(248,163,120),
    Color3.fromRGB(249,125,179), Color3.fromRGB(194,199,219)
}
local tones = {
    Color3.fromRGB(84,224,255), Color3.fromRGB(151,212,255),
    Color3.fromRGB(156,246,167), Color3.fromRGB(255,215,132),
    Color3.fromRGB(179,135,255), Color3.fromRGB(139,157,184)
}

local ui = Luma.Window("Luma Hub", colors[settings.accentIndex] or colors[1])
local main = ui:Tab("Home", "grid")
local interface = ui:Tab("Interface", "layout")
local items = ui:Tab("Items", "layers")
local events = ui:Tab("Events", "spark")
local teleports = ui:Tab("Teleports", "map")
local farm = ui:Tab("Autofarm", "zap")
local dealer = ui:Tab("Dealer", "cart")
local about = ui:Tab("About", "info")
main:Dashboard()

_G.LumaHubNotify = function(msg) ui:Notify(tostring(msg)) end
_G.LumaHubHide = function() ui:Collapse(true) end
_G.LumaHubShow = function() ui:Collapse(false) end

ui:SetMotion(settings.motion)
ui:SetSpeed(settings.speed)
ui:SetOutline(settings.glow)
ui:SetFeedback(settings.feedback)
ui:SetFontSize(settings.fontSize)
ui:SetAccent(colors[settings.accentIndex] or colors[1], tones[settings.accentIndex] or tones[1])
ui:SetGlass(settings.glass / 100)
ui:SetMovable(settings.movable)
ui:SetSorting(settings.sorting)
ui:SetNotifications(settings.notices)
ui:SetDuration(settings.duration)
local keys = {Enum.KeyCode.RightShift, Enum.KeyCode.LeftAlt, Enum.KeyCode.F4}
ui:SetHotkey(keys[settings.hotkeyIndex] or keys[1])

-- === Changelog ===
main:Section("Changelog")
task.spawn(function()
    local ok, text = pcall(function()
        return game:HttpGet("https://raw.githubusercontent.com/iltmita/LumaOhio/refs/heads/main/Changelog.txt?t=" .. tick())
    end)
    if ok and text and #text > 5 then
        local lines = {}
        for line in text:gmatch("[^\r\n]+") do
            local trimmed = line:match("^%s*(.-)%s*$")
            if trimmed and #trimmed > 0 then lines[#lines + 1] = trimmed end
        end
        if #lines > 0 then
            for i = 1, math.min(#lines, 12) do main:Info(lines[i], "") end
            if #lines > 12 then main:Info(("... +%d more"):format(#lines - 12), "") end
        else main:Info("Changelog is empty", "") end
    else main:Info("Could not load changelog", "") end
end)

-- === Interface ===
interface:Section("Behavior")
local motion = interface:Toggle("Animations", settings.motion, function(v)
    settings.motion = v; ui:SetMotion(v); saveSettings(settings)
end)
local speed = interface:Slider("Animation Speed", 0.4, 2, settings.speed, 0.1, function(v)
    settings.speed = v; ui:SetSpeed(v); saveSettings(settings)
end, "×")
local glow = interface:Toggle("Border Glow", settings.glow, function(v)
    settings.glow = v; ui:SetOutline(v); saveSettings(settings)
end)
local feedback = interface:Toggle("Click Effect", settings.feedback, function(v)
    settings.feedback = v; ui:SetFeedback(v); saveSettings(settings)
end)
interface:Button("Replay Animation", function() motion:Set(true); ui:Replay() end, true)

interface:Section("Appearance")
local fontSize = interface:Slider("Font Size", 12, 17, settings.fontSize, 1, function(v)
    settings.fontSize = v; ui:SetFontSize(v); saveSettings(settings)
end, " px")
ui:OnFontStep(function(delta) fontSize:Set(fontSize:Get() + delta) end)
local palette = interface:Palette("Accent", colors, settings.accentIndex, function(c, i)
    settings.accentIndex = i; ui:SetAccent(c, tones[i]); saveSettings(settings)
end)
local glass = interface:Slider("Transparency", 0, 32, settings.glass, 1, function(v)
    settings.glass = v; ui:SetGlass(v / 100); saveSettings(settings)
end, "%")
interface:Button("Reset Accent", function() palette:Set(1) end)

interface:Section("Presets")
local function apply(i, rate, alpha)
    motion:Set(true); glow:Set(true); palette:Set(i); speed:Set(rate); glass:Set(alpha)
end
local function preset(name, i, rate, alpha)
    interface:Button(name, function() apply(i, rate, alpha); ui:Notify("Preset: " .. name) end, false, colors[i], tones[i])
end
preset("Violet", 1, 1, 6)
preset("Ice", 2, 0.8, 12)
preset("Mint", 3, 1.2, 8)
preset("Peach", 4, 0.6, 14)
preset("Fuchsia", 5, 1.6, 4)
preset("Graphite", 6, 1, 0)

interface:Section("Settings")
local move = interface:Toggle("Draggable Window", settings.movable, function(v)
    settings.movable = v; ui:SetMovable(v); saveSettings(settings)
end)
local sort = interface:Toggle("Reorder Tabs", settings.sorting, function(v)
    settings.sorting = v; ui:SetSorting(v); saveSettings(settings)
    if v then ui:Notify("Drag a tab up or down") end
end)
local hotkey = interface:Dropdown("Collapse Hotkey", {"Right Shift", "Left Alt", "F4"}, settings.hotkeyIndex, function(_, i)
    settings.hotkeyIndex = i; ui:SetHotkey(keys[i]); saveSettings(settings)
end)
interface:Button("Center Window", function() ui:Center() end)
interface:Button("Reset Tab Order", function() ui:ResetTabs() end)
interface:Button("Collapse Menu", function() ui:Collapse(true) end)

interface:Section("Notifications")
local notices = interface:Toggle("Notifications", settings.notices, function(v)
    settings.notices = v; ui:SetNotifications(v); saveSettings(settings)
end)
local duration = interface:Slider("Duration", 1, 8, settings.duration, 1, function(v)
    settings.duration = v; ui:SetDuration(v); saveSettings(settings)
end, " s")
interface:Button("Show Example", function() notices:Set(true); ui:Notify("Menu ready") end)

-- === Items ===
local autoToggle, searchBox
local staticCount = 0

local function rebuildItems(query)
    query = string.lower(query or "")
    local current = items:GetElements()
    if #current > staticCount then items:RemoveLast(#current - staticCount) end

    local itemList = _G.WANTED_ITEMS or WANTED_ITEMS or {}
    local matches = {}
    for _, name in ipairs(itemList) do
        if query == "" or string.find(string.lower(name), query, 1, true) then
            matches[#matches + 1] = name
        end
    end

    if #matches > 0 then
        items:Section(query == "" and "All Items" or ("Found: " .. #matches))
        for _, name in ipairs(matches) do
            items:Toggle(name, (_G.selectedItems and _G.selectedItems[name]) == true, function(v)
                if not _G.selectedItems then _G.selectedItems = {} end
                if v then _G.selectedItems[name] = true else _G.selectedItems[name] = nil end
            end)
        end
    else
        items:Section("Nothing found")
    end
    items:Relayout(true)
    ui:Notify(query == "" and "Showing all items" or ("Found: " .. #matches))
end

local function buildStaticControls()
    items:Section("Controls")
    autoToggle = items:Toggle("Auto Collect", settings.autoCollect, function(v)
        settings.autoCollect = v; _G.autoEnabled = v; saveSettings(settings)
        ui:Notify(v and "Auto Collect ON" or "Auto Collect OFF")
    end)
    items:Button("Select All", function()
        if not _G.selectedItems then _G.selectedItems = {} end
        local itemList = _G.WANTED_ITEMS or WANTED_ITEMS or {}
        for _, name in ipairs(itemList) do _G.selectedItems[name] = true end
        ui:Notify("All selected")
    end)
    items:Button("Clear All", function()
        _G.selectedItems = {}; ui:Notify("Selection cleared")
    end)
    items:Button("Valuable Only", function()
        _G.selectedItems = {}
        local top = _G.TOP_VALUE_ITEMS or TOP_VALUE_ITEMS or {}
        for _, name in ipairs(top) do _G.selectedItems[name] = true end
        autoToggle:Set(true); ui:Notify("Valuables + Auto Collect")
    end)
    items:Section("Search")
    searchBox = items:Textbox("Search Items", "", "Type item name...", function(text)
        rebuildItems(text)
    end)
end

buildStaticControls()
staticCount = #items:GetElements()
rebuildItems("")

-- === Events ===
events:Section("Christmas Farm")
local farmToggle = events:Toggle("Enable Farm", settings.farmEnabled, function(v)
    settings.farmEnabled = v; _G.autoFarmEnabled = v; saveSettings(settings)
    if v then
        if _G.startGiftFarm then _G.startGiftFarm() end
        ui:Notify("Farm enabled")
    else
        if _G.stopGiftFarm then _G.stopGiftFarm() end
        ui:Notify("Farm disabled")
    end
end)
events:Info("Platform", "ScriptPlatform (shared)")
events:Info("Hotkey", "F8 to disable")

-- === Teleports ===
teleports:Section("Platform")
teleports:Info("Position", "0, 500, 0")
teleports:Button("Teleport to Platform", function()
    local char = game:GetService("Players").LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(PLATFORM_POSITION + Vector3.new(0, 5, 0))
        ui:Notify("Teleported to Platform")
    end
end)
teleports:Button("Recreate Platform", function()
    createDefaultPlatform(); ui:Notify("Platform recreated")
end)

teleports:Section("Locations")
local TELEPORTS = {
    {"Jewelry Cave", 1715, 15, -728},
    {"Jewelry", 1611, 9, -695},
    {"Armory", 1566, 6, -612},
    {"Bank", 1087, 8, -412},
    {"Black Market", 714, -20, -111},
    {"Police Station", 603, 9, -841},
    {"Military Base", 470, 15, -1386},
}
local function teleportToPos(x, y, z)
    local char = game:GetService("Players").LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = CFrame.new(x, y, z)
end
for _, data in ipairs(TELEPORTS) do
    local name, x, y, z = data[1], data[2], data[3], data[4]
    teleports:Button(name, function()
        teleportToPos(x, y, z)
        ui:Notify("Teleported to " .. name)
    end)
end

teleports:Section("HP Rescue")
local hpToggle = teleports:Toggle("Enable HP Rescue", settings.hpRescue, function(v)
    settings.hpRescue = v; _G.hpRescueEnabled = v; saveSettings(settings)
    ui:Notify(v and "HP Rescue ON" or "HP Rescue OFF")
end)
local hpSlider = teleports:Slider("HP Threshold", 5, 150, settings.hpThreshold, 5, function(v)
    settings.hpThreshold = v; _G.hpThreshold = v; saveSettings(settings)
end, " HP")




-- Apply saved functional settings
_G.autoEnabled = settings.autoCollect
_G.autoFarmEnabled = settings.farmEnabled
_G.hpRescueEnabled = settings.hpRescue
_G.hpThreshold = settings.hpThreshold
_G.bankCashEnabled = settings.bankCash

_G.dealerBuyCount = settings.itemsOnSaleCount or 1
_G.vehicleLockpickEnabled = settings.vehicleLockpick
_G.invisEnabled = settings.invis


-- === Autofarm ===
farm:Section("Vehicle Farm")
local vlToggle = farm:Toggle("Auto Lockpick Vehicles", settings.vehicleLockpick, function(v)
    settings.vehicleLockpick = v
    _G.vehicleLockpickEnabled = v
    saveSettings(settings)
    ui:Notify(v and "Vehicle Farm ON" or "Vehicle Farm OFF")
end)

farm:Section("Invisibility")
farm:Info("Note", "Only works with firearms and throwables. Melee does not work.")
local invisToggle = farm:Toggle("Enable Invisibility (T)", settings.invis, function(v)
    settings.invis = v
    _G.invisEnabled = v
    saveSettings(settings)
    ui:Notify(v and "Invisibility enabled (press T)" or "Invisibility disabled")
end)

farm:Section("Bank Cash")
local bankToggle = farm:Toggle("Auto Bank Cash", settings.bankCash, function(v)
    settings.bankCash = v
    _G.bankCashEnabled = v
    saveSettings(settings)
    ui:Notify(v and "Bank Cash ON" or "Bank Cash OFF")
end)

-- === Dealer (Mobile Dealer) ===
dealer:Section("Mobile Dealer")
local dealerCount = dealer:Slider("Buy Amount", 1, 5, settings.itemsOnSaleCount or 1, 1, function(v)
    settings.itemsOnSaleCount = v
    _G.dealerBuyCount = v
    saveSettings(settings)
end)

local dealerStaticCount = 0
local dealerSearchQuery = ""

local function rebuildDealerList(query)
    query = string.lower(query or dealerSearchQuery or "")
    dealerSearchQuery = query
    local current = dealer:GetElements()
    if #current > dealerStaticCount then
        dealer:RemoveLast(#current - dealerStaticCount)
    end
    if not _G.getItemsOnSale then
        dealer:Section("Core not loaded")
        dealer:Relayout(true)
        return
    end
    local items = _G.getItemsOnSale()
    local matches = {}
    for _, model in ipairs(items) do
        if query == "" or string.find(string.lower(model.Name), query, 1, true) then
            matches[#matches + 1] = model
        end
    end
    if #matches == 0 then
        dealer:Section(query == "" and "No items found" or "Nothing found")
    else
        dealer:Section(query == "" and ("Available (" .. #matches .. ")") or ("Found: " .. #matches))
        for _, model in ipairs(matches) do
            dealer:Button(model.Name, function()
                if _G.buyItemOnSale then
                    task.spawn(function() _G.buyItemOnSale(model) end)
                end
            end)
        end
    end
    dealer:Relayout(true)
end

dealer:Section("Search")
local dealerSearchBox = dealer:Textbox("Search Items", "", "Type item name...", function(text)
    rebuildDealerList(text)
end)

dealer:Button("Refresh List", function()
    rebuildDealerList(dealerSearchQuery)
    ui:Notify("Dealer list refreshed")
end)

dealerStaticCount = #dealer:GetElements()
task.delay(1.5, function() rebuildDealerList("") end)

-- === About ===
about:Info("Hub", "Luma Hub")
about:Info("Items", "Search + Auto Collect")
about:Info("Events", "Christmas Farm")
about:Info("Money", "Bank Cash")
about:Info("Settings", "Saved to file")

ui:OnReset(function()
    settings = defaultSettings
    saveSettings(settings)
    apply(1, 1, 6)
    ui:ResetTabs()
    move:Set(true); feedback:Set(true); notices:Set(true); sort:Set(false); hotkey:Set(1)
    ui:Center(); duration:Set(2); fontSize:Set(Luma.DefaultFontSize or 13)
    if autoToggle then autoToggle:Set(false) end
    if farmToggle then farmToggle:Set(false) end
    if hpToggle then hpToggle:Set(false) end
    if hpSlider then hpSlider:Set(30) end
    if bankToggle then bankToggle:Set(false) end
    _G.selectedItems = {}
    if searchBox then searchBox:Set("") end
    rebuildItems("")
    main:Select()
    ui:Notify("Settings reset")
end)

task.delay(1, function()
    if rebuildItems then rebuildItems("") end
end)

print("[Luma Hub] Ready (LumaOhio)")
