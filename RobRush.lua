--[[
    ROB RUSH -- PRO-KILO Hub
    Looty Sands / city. Rayfield Gen2.
]]

local VERSION = "1.0.0"
local HUBTAG = "[PK]"

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")
local Http = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local window

-- forward stubs (overwritten below; keeps config auto-load from hitting a nil)
function updateFovCircle() end
function applyGunMods() end
function applyFpsBoost() end
function refreshLabels() end
function setUiVisible() end
function setFreecam() end
function setUpside() end
function tryRespawn() end
function buildMobileButtons() end
function restoreCollide() end
function viewerSetVisible() end
function panelSetVisible() end
function sortBag() end
function fillPouch() end
function updateWhere() end
function unload() end

local COL = {
    criminal = Color3.fromHex("#FF4646"),
    police = Color3.fromHex("#50BEFF"),
    civilian = Color3.fromHex("#AAAAAA"),
    rich = Color3.fromHex("#FFDC00"),
    friend = Color3.fromHex("#78FFC8"),
}

local SANDS_PLACE = 106029229464386

--=============================================================
-- remotes / modules
--=============================================================
local function wfc(parent, name, t)
    if not parent then return nil end
    local ok, v = pcall(function() return parent:WaitForChild(name, t or 20) end)
    if ok then return v end
    return nil
end

local RRW = wfc(RS, "RobRushWeapons")
local RRC = wfc(RS, "RobRushCharacter")
local RRCars = wfc(RS, "RobRushCars")

local Combat = wfc(RRW, "Combat")
local Inventory = wfc(RRC, "Inventory")
local CharEvent = wfc(RRC, "CharacterEvent")
local FallEvent = wfc(RRC, "FallEvent")
local CarAction = wfc(RRCars, "CarAction")
local Bollards = wfc(RS, "RobRushBollards")

local function safeRequire(inst)
    if not inst then return nil end
    local ok, m = pcall(require, inst)
    if ok then return m end
    return nil
end

local Loot = safeRequire(wfc(RRC, "Loot"))
local GunFeel = safeRequire(wfc(RRW, "GunFeel"))
local WeaponCfg = safeRequire(wfc(RRW, "Config"))

local ITEMS = (Loot and Loot.ITEMS) or {}

local function decode(str)
    if Loot and Loot.decode then
        local ok, a, b, c = pcall(Loot.decode, str)
        if ok then return a, b, c end
    end
    return {}, 0, {}
end

local function sellPrice(id)
    if Loot and Loot.sellPrice then
        local ok, v = pcall(Loot.sellPrice, id)
        if ok then return v end
    end
    local it = ITEMS[id]
    return it and math.floor((it.value or 0) * 0.4) or 0
end

local function pocketCount(inst)
    if Loot and Loot.pockets then
        local ok, v = pcall(Loot.pockets, inst)
        if ok then return v end
    end
    return 1
end

--=============================================================
-- static data (node kinds + collections)
--=============================================================
local RAW_NODES = "death_bag|Bag|Open|||;vehicle_loot|Trunk|Open|||;jewelry_01|Jewelry|Steal|2,3|ring=3,earrings=3,necklace=2,watch=2,gemstone=1|;jewelry_02|Jewelry|Steal|2,3|ring=2,earrings=2,necklace=3,watch=3,gemstone=1|;jewelry_03|Jewelry|Steal|2,4|necklace=2,watch=2,gemstone=2|;rings|Jewelry|Steal|1,2|ring=1|;earrings|Jewelry|Steal|1,2|earrings=1|;watches|Jewelry|Steal|1,2|watch=1|;necklace|Jewelry|Steal|1,2|necklace=1|;crate_jewelry|Jewelry|Steal|3,4|ring=2,earrings=2,necklace=2,watch=2,gemstone=1|;shelving_electronics|Electronics Rack|Steal|2,3|laptop=2,phone=3,console=2,headphones=3,camera=1|;electronics_01|Electronics|Steal|1,2|laptop=1,phone=1,console=1,headphones=1,camera=1|;safe_01|Safe|Drill|3,4|ring=2,watch=2,gemstone=2,antique=2|cash=900,2400;atm|ATM|Drill|0,0||cash=300,900;bank_cash|Cash Pile|Grab|0,0||cash=10000,10000;bank_cash_1|Cash Pile|Grab|0,0||cash=10000,10000;crate_01|Crate|Open|2,3|antique=2,journal=2,toy=2,comics=2|;crate_02|Crate|Open|2,4|antique=3,journal=2,toy=2,comics=3|;shelving_01|Shelving|Steal|2,3|antique=2,journal=2,comics=2,toy=1|;shelving_02|Shelving|Steal|2,4|antique=3,comics=3,journal=2|;display_01|Display Case|Steal|2,3|baseball_card=3,comics=2,toy=2|;display_02|Display Case|Steal|3,4|baseball_card=3,comics=3,antique=2|;locker_01|Locker|Open|1,3|tactical=2,medical=2,junk=2|;locker_02|Locker|Open|2,3|tactical=3,medical=2,weapon_care=2|;toolbox_01|Toolbox|Open|1,2|junk=2,car_part=2|;toolbox_02|Toolbox|Open|2,3|car_part=3,junk=2|;fridge_01|Fridge|Open|1,2|stove=2|;stove_01|Stove|Steal|1,2|stove=3|;perfume_01|Perfume Display|Steal|2,3|perfume=3|;phone_01|Phone Store|Steal|2,3|phone=3|;weapon_rack|Weapon Rack|Steal|1,1|tactical=3,weapon_care=2|;vending_01|Vending Machine|Open|1,2|medical=3|;medcab_01|Medical Cabinet|Open|1,2|medical=3|;laptop_01|Laptop|Steal|1,1|laptop=1|;stash_01|Stash|Open|2,4|tactical=2,ring=1,cash_1=1|;register_01|Register|Steal|0,0||cash=400,1200;parking_meter|Parking Meter|Steal|0,0||cash=40,180;tip_jar|Tip Jar|Steal|0,0||cash=60,240;cash_register|Register|Steal|0,0||cash=400,1200"
local RAW_COLLS = "watches|Watches|0|watch_1,watch_2,watch_3;gold_earrings|Gold Earrings|0|earrings_1,earrings_3,earrings_4;rings|Rings|0|ring_1,ring_2,ring_4;necklaces|Necklaces|0|necklace_1,necklace_2,necklace_5;cheap_antiques|Cheap Antiques|0|antique_3,antique_5,antique_6;comics|Comic Books|0|comics_1,comics_2,comics_3;cards|Baseball Cards|1|baseball_card_1,baseball_card_2,baseball_card_3;cash_rings|Signet Rings|1|ring_3,ring_5,ring_6,ring_7;silver|Silver Set|1|necklace_4,earrings_2,watch_4,watch_5;gemstones|Special: Gemstones|1|gemstone_1,gemstone_2,gemstone_3,gemstone_4,gemstone_5;phones|Phones|1|phone_1,phone_3,phone_4;consoles|Consoles|1|console_1,console_2,console_3;cameras|Cameras|1|camera_1,camera_2,camera_3;gold_bars|Gold Bars|2|gold_1,antique_1,antique_2;luxury|Luxury Watches|2|watch_6;fine_jewelry|Fine Jewelry|2|necklace_6,earrings_5,earrings_6,ring_7;artifacts|Artifacts|2|antique_4,journal_1,journal_2;laptops|Laptops|2|laptop_1,laptop_2,laptop_3,laptop_4,laptop_5,laptop_6;rare_comics|Rare Comics|3|comics_4,comics_5;collectibles|Collectibles|3|toy_1,toy_2,baseball_card_6,blade_1,blade_2"

local NODES = {}
for entry in RAW_NODES:gmatch("[^;]+") do
    local f = {}
    for part in (entry .. "|"):gmatch("([^|]*)|") do f[#f + 1] = part end
    local groups, total = {}, 0
    if f[5] and f[5] ~= "" then
        for g in f[5]:gmatch("[^,]+") do
            local k, w = g:match("^(.-)=(%d+)$")
            if k then groups[#groups + 1] = { k, tonumber(w) }; total = total + tonumber(w) end
        end
    end
    local cash
    if f[6] and f[6] ~= "" then
        local a, b = f[6]:match("^(%d+),(%d+)$")
        if a then cash = { tonumber(a), tonumber(b) } end
    end
    NODES[f[1]] = { name = f[2], action = f[3], groups = groups, weight = total, cash = cash }
end

local COLLS = {}
for entry in RAW_COLLS:gmatch("[^;]+") do
    local f = {}
    for part in (entry .. "|"):gmatch("([^|]*)|") do f[#f + 1] = part end
    local items = {}
    for id in (f[4] or ""):gmatch("[^,]+") do items[#items + 1] = id end
    COLLS[#COLLS + 1] = { id = f[1], name = f[2], tier = tonumber(f[3]) or 0, items = items }
end

-- item group -> collection members
local GROUP_OF = {}
for id, it in pairs(ITEMS) do
    if it.group then GROUP_OF[id] = it.group end
end

local function nodeValue(kind)
    local n = NODES[kind]
    if not n then return 0 end
    if n.cash then return math.floor((n.cash[1] + n.cash[2]) / 2) end
    if n.weight > 0 then
        local best = 0
        for _, g in ipairs(n.groups) do
            local sum, cnt = 0, 0
            for id, it in pairs(ITEMS) do
                if it.group == g[1] then sum = sum + (it.value or 0); cnt = cnt + 1 end
            end
            if cnt > 0 then best = best + (sum / cnt) * g[2] end
        end
        return math.floor(best)
    end
    return 0
end

local function nodeChanceFor(kind, wanted)
    local n = NODES[kind]
    if not n or n.weight <= 0 then return 0 end
    local hit = 0
    for _, g in ipairs(n.groups) do
        for _, itemId in ipairs(wanted) do
            if GROUP_OF[itemId] == g[1] then hit = hit + g[2]; break end
        end
    end
    return hit / n.weight
end

--=============================================================
-- helpers
--=============================================================
local function getChar(plr)
    local c = plr and plr.Character
    if not c or not c.Parent then return nil end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    return c, hum
end

local function localChar()
    return getChar(LP)
end

local function w2s(pos)
    local cam = workspace.CurrentCamera
    if not cam then return Vector2.zero, false end
    local sp, on = cam:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on and sp.Z > 0
end

-- off-screen safe variant: WorldToScreenPoint keeps usable coordinates even
-- when the point sits outside the viewport, which is what an FOV check wants
local function w2sRaw(pos)
    local cam = workspace.CurrentCamera
    if not cam then return Vector2.zero, false end
    local sp, on = cam:WorldToScreenPoint(pos)
    return Vector2.new(sp.X, sp.Y), sp.Z > 0
end

local function fmtMoney(n)
    n = math.floor(tonumber(n) or 0)
    if n >= 1e9 then return string.format("%.1fB", n / 1e9) end
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(n)
end

local function invDecode(inst)
    if not inst then return {}, 0, {} end
    return decode(inst:GetAttribute("RRInv"))
end

local function invValue(inst)
    local cells, n, counts = invDecode(inst)
    local total = 0
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" then
            local it = ITEMS[id]
            if it then total = total + (it.value or 0) * (counts[i] or 1) end
        end
    end
    local cash = inst:GetAttribute("RRCash")
    if type(cash) == "number" then total = total + cash end
    return total
end

local function bestGun(inst)
    local cells, n, counts = invDecode(inst)
    local bestId, bestV = nil, -1
    for i = 1, n do
        local id = cells[i]
        local it = id and ITEMS[id]
        if it and it.kind == "weapon" and (it.value or 0) > bestV then
            bestV = it.value or 0
            bestId = id
        end
    end
    return bestId, bestV
end

local function roleOf(char, plr)
    local r = char and char:GetAttribute("RRRole")
    if not r and plr then r = plr:GetAttribute("RRRole") end
    if not r and char then
        if char:GetAttribute("RRKind") then r = "Civilian" end
    end
    return r
end

local function roleColor(role)
    if role == "Criminal" then return COL.criminal end
    if role == "Police" then return COL.police end
    return COL.civilian
end

local function findInInv(pred)
    local cells, n, counts = invDecode(LP)
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" and pred(id, counts[i] or 1) then return i, id end
    end
    return nil
end

local function findInPockets(pred)
    local cells, n, counts = decode(LP:GetAttribute("RRPockets"))
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" and pred(id, counts[i] or 1) then return i, id end
    end
    return nil
end

local function isMedicine(id)
    local it = ITEMS[id]
    return it and (it.kind == "medicine" or (it.heal or 0) > 0)
end

local function isPlate(id)
    local it = ITEMS[id]
    return it and (it.kind == "plate" or (it.restore or 0) > 0)
end

local function currentCar()
    local char, hum = localChar()
    local seat = hum and hum.SeatPart
    if not seat then return nil, nil end
    local node = seat
    local best = nil
    while node and node ~= workspace do
        if node:IsA("Model") then best = node end
        node = node.Parent
    end
    return best, seat
end

local hitCooldown = 0
local function notify(title, content)
    if os.clock() - hitCooldown < 0.25 then return end
    hitCooldown = os.clock()
    pcall(function()
        if window and window.Notify then window:Notify({ title = title, content = content, duration = 4 }) end
    end)
end

--=============================================================
-- state
--=============================================================
local S = {
    sa = false, saPart = "Head", saFov = 150, saDist = 200, saCircle = false, saVisible = true, saStand = true,
    saDebug = false,
    as = false, asRoles = {}, asDist = 40,
    tPlayers = true, tNPCs = true, tCiv = false,
    noRecoil = false, noShake = false, noSpread = false, rapid = false, fullAuto = false, instantReload = false,
    vPlayers = true, vNPCs = true, vCiv = false,
    lootESP = false, lootMin = 0, lootDist = 300,
    richYellow = false, rainbow = false, hideNames = false, richVal = 100000,
    arrowSize = 14, arrowDist = 32, fpsBoost = false, espScale = 100,
    containerESP = false, hideEmpty = false, wBags = true, wCargo = true, wPC = true, wCash = true,
    cargoDist = 1500, bagDist = 1000, minPrice = 1000, contDist = 300,
    cargoMin = 0, bagMin = 0, contMin = 0,
    lblHighlight = true, lblName = true, lblRole = true, lblDist = true, lblHealth = true,
    lblGun = false, lblVal = false, lblArrow = false, lblPink = false, lblMax = 600,
    noFall = false, noclip = false, speed = false, extraSpeed = 8, instantRespawn = false,
    autoHeal = false, healBelow = 60, autoArmor = false, armorBelow = 100,
    upside = false, sinkDepth = 2, mobileBtns = false,
    carBoost = false, carMult = 1.5, heliBoost = false, fastReverse = false, safeExit = false, autoGate = false,
    autoLootBags = false, autoLootBoxes = false, lootCats = { Medicine = true, ["Armor Plates"] = true, Guns = true, Ammo = true },
    lootMinRarity = 1, autoRefill = false,
    collESP = false, collCats = {}, collSets = {}, collChance = 1, collPanel = false, collIcon = 40,
    freecam = false, fcSpeed = 40, spectate = nil,
}

local CONN = {}
local function track(conn)
    CONN[#CONN + 1] = conn
    return conn
end

local function saLog(msg, ...)
    if not S.saDebug then return end
    if select("#", ...) > 0 then
        local ok, s = pcall(string.format, msg, ...)
        msg = ok and s or msg
    end
    pcall(function() print("[ProKilo SA] " .. tostring(msg)) end)
end

--=============================================================
-- rayfield
--=============================================================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

window = Rayfield:CreateWindow({
    name = "ROB RUSH",
    subtitle = "PRO-KILO Hub  v" .. VERSION,
    configuration = { autoSave = true, autoLoad = true, fileName = "ProKilo_RobRush" },
    sidebarLayout = true,
})

local REG = {}
local function reg(flag, elem, kind)
    REG[flag] = { e = elem, k = kind or "plain" }
end

local function mkToggle(tab, props)
    local flag = props.flag
    local e = tab:CreateToggle(props)
    if flag then reg(flag, e) end
    return e
end

local function mkSlider(tab, props)
    local e = tab:CreateSlider(props)
    if props.flag then reg(props.flag, e) end
    return e
end

local function mkDrop(tab, props)
    local e = tab:CreateDropdown(props)
    if props.flag then reg(props.flag, e, "drop") end
    return e
end

local function mkInput(tab, props)
    local e = tab:CreateInput(props)
    if props.flag then reg(props.flag, e) end
    return e
end

local function mkKey(tab, props)
    local e = tab:CreateKeybind(props)
    if props.flag then reg(props.flag, e, "key") end
    return e
end

local function mkColor(tab, props)
    local e = tab:CreateColorPicker(props)
    if props.flag then reg(props.flag, e, "color") end
    return e
end

-- key gates
local GATES = {}
local function gate(flag)
    GATES[flag] = GATES[flag] or { key = nil, down = false, on = false }
    return GATES[flag]
end
local function gateActive(flag)
    local g = GATES[flag]
    if not g then return false end
    if g.on or g.down then return true end
    if g.key and UIS:IsKeyDown(g.key) then return true end
    return false
end

--=============================================================
-- sidebar
--=============================================================
window:CreateSection({ name = "COMBAT" })
local tabCombat = window:CreateTab({ name = "Combat", icon = "crosshair" })
local tabVisual = window:CreateTab({ name = "Visuals", icon = "eye" })

window:CreateSection({ name = "CHARACTER" })
local tabInfo = window:CreateTab({ name = "Players Info", icon = "users" })
local tabPlayer = window:CreateTab({ name = "Player", icon = "user" })
local tabVehicle = window:CreateTab({ name = "Vehicle", icon = "car" })

window:CreateSection({ name = "ITEMS" })
local tabInv = window:CreateTab({ name = "Inventory", icon = "backpack" })
local tabColl = window:CreateTab({ name = "Collection", icon = "gem" })

window:CreateSection({ name = "SETTINGS" })
local tabSet = window:CreateTab({ name = "Settings", icon = "settings" })

--=============================================================
-- COMBAT
--=============================================================
tabCombat:CreateSection({ name = "Silent Aim", icon = "globe" })

mkToggle(tabCombat, {
    name = "Silent Aim", flag = "sa", value = false,
    callback = function(v) S.sa = v end,
})

mkDrop(tabCombat, {
    name = "Aim Part", flag = "saPart",
    options = { "Head", "Torso", "Root", "Closest" },
    value = "Head",
    callback = function(v)
        S.saPart = (type(v) == "table") and (v[1] or "Head") or v
    end,
})

mkSlider(tabCombat, {
    name = "FOV", flag = "saFov", range = { 0, 600 }, increment = 5, value = 150, suffix = "px",
    callback = function(v) S.saFov = v; updateFovCircle() end,
})

mkSlider(tabCombat, {
    name = "Max Distance", flag = "saDist", range = { 0, 1000 }, increment = 5, value = 200, suffix = " studs",
    callback = function(v) S.saDist = v end,
})

mkToggle(tabCombat, {
    name = "Show FOV Circle", flag = "saCircle", value = false,
    callback = function(v) S.saCircle = v; updateFovCircle() end,
})

mkToggle(tabCombat, {
    name = "Visible Only", flag = "saVisible", value = true,
    callback = function(v) S.saVisible = v end,
})

mkToggle(tabCombat, {
    name = "Standing Targets First", flag = "saStand", value = true,
    callback = function(v) S.saStand = v end,
})

mkToggle(tabCombat, {
    name = "Debug (Output Log)", flag = "saDebug", value = false,
    callback = function(v) S.saDebug = v end,
})

tabCombat:CreateSection({ name = "Auto Shoot", icon = "globe" })

mkToggle(tabCombat, {
    name = "Auto Shoot", flag = "as", value = false,
    callback = function(v) S.as = v end,
})

mkKey(tabCombat, {
    name = "Auto Shoot Key", flag = "asKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("asKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
    end,
})

mkDrop(tabCombat, {
    name = "Auto Shoot Roles (none = auto by my role)", flag = "asRoles",
    options = { "Criminal", "Police", "Civilian" }, multiSelect = true, placeholder = "Auto",
    callback = function(v) S.asRoles = v or {} end,
})

mkSlider(tabCombat, {
    name = "Auto Shoot Max Distance", flag = "asDist", range = { 0, 500 }, increment = 5, value = 40, suffix = " studs",
    callback = function(v) S.asDist = v end,
})

tabCombat:CreateSection({ name = "Targets", icon = "globe" })

mkToggle(tabCombat, {
    name = "Players", flag = "tPlayers", value = true,
    callback = function(v) S.tPlayers = v end,
})

mkToggle(tabCombat, {
    name = "NPCs", flag = "tNPCs", value = true,
    callback = function(v) S.tNPCs = v end,
})

mkToggle(tabCombat, {
    name = "Civilians", flag = "tCiv", value = false,
    callback = function(v) S.tCiv = v end,
})

mkToggle(tabCombat, {
    name = "Hub Team Up", flag = "teamup", value = false,
    callback = function(v)
        if v then
            local msg = HUBTAG .. " " .. (LP.Team and "" or "")
            local ok = pcall(function()
                RS.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(HUBTAG, "All")
            end)
            if not ok then
                pcall(function()
                    game:GetService("TextChatService").ChatInputBarConfiguration.TargetTextChannel:SendAsync(HUBTAG)
                end)
            end
            notify("Hub Team Up", "Tag " .. HUBTAG .. " sent to chat.")
        end
    end,
})

tabCombat:CreateSection({ name = "Gun", icon = "globe" })

mkToggle(tabCombat, {
    name = "No Recoil", flag = "noRecoil", value = false,
    callback = function(v) S.noRecoil = v; applyGunMods() end,
})

mkToggle(tabCombat, {
    name = "No Camera Shake", flag = "noShake", value = false,
    callback = function(v) S.noShake = v; applyGunMods() end,
})

mkToggle(tabCombat, {
    name = "No Spread", flag = "noSpread", value = false,
    callback = function(v) S.noSpread = v; applyGunMods() end,
})

mkToggle(tabCombat, {
    name = "Rapid Fire x2", flag = "rapid", value = false,
    callback = function(v) S.rapid = v; applyGunMods() end,
})

mkToggle(tabCombat, {
    name = "Full Auto All Guns", flag = "fullAuto", value = false,
    callback = function(v) S.fullAuto = v; applyGunMods() end,
})

mkToggle(tabCombat, {
    name = "Instant Reload (test)", flag = "instantReload", value = false,
    callback = function(v) S.instantReload = v; applyGunMods() end,
})

--=============================================================
-- VISUALS
--=============================================================
tabVisual:CreateSection({ name = "Players", icon = "globe" })

mkToggle(tabVisual, {
    name = "Players", flag = "vPlayers", value = true,
    callback = function(v) S.vPlayers = v end,
})

mkToggle(tabVisual, {
    name = "NPCs", flag = "vNPCs", value = true,
    callback = function(v) S.vNPCs = v end,
})

mkToggle(tabVisual, {
    name = "Civilians", flag = "vCiv", value = false,
    callback = function(v) S.vCiv = v end,
})

tabVisual:CreateSection({ name = "Loot", icon = "globe" })

mkToggle(tabVisual, {
    name = "Loot ESP", flag = "lootESP", value = false,
    callback = function(v) S.lootESP = v end,
})

mkSlider(tabVisual, {
    name = "Min Price", flag = "lootMin", range = { 0, 200000 }, increment = 50, value = 0, suffix = "$",
    callback = function(v) S.lootMin = v end,
})

mkSlider(tabVisual, {
    name = "Loot Distance", flag = "lootDist", range = { 50, 2000 }, increment = 10, value = 300, suffix = "m",
    callback = function(v) S.lootDist = v end,
})

tabVisual:CreateSection({ name = "Colors & Filters", icon = "globe" })

mkToggle(tabVisual, {
    name = "Rich = Yellow (carried value filter)", flag = "richYellow", value = false,
    callback = function(v) S.richYellow = v end,
})

mkToggle(tabVisual, {
    name = "Rainbow = Richest Player", flag = "rainbow", value = false,
    callback = function(v) S.rainbow = v end,
})

mkToggle(tabVisual, {
    name = "Hide Names (hub users)", flag = "hideNames", value = false,
    callback = function(v) S.hideNames = v end,
})

mkSlider(tabVisual, {
    name = "Rich Value ($)", flag = "richVal", range = { 1000, 1000000 }, increment = 1000, value = 100000, suffix = "$",
    callback = function(v) S.richVal = v end,
})

mkColor(tabVisual, {
    name = "Criminal Color", flag = "colCriminal", color = COL.criminal,
    callback = function(c) COL.criminal = c end,
})

mkColor(tabVisual, {
    name = "Police Color", flag = "colPolice", color = COL.police,
    callback = function(c) COL.police = c end,
})

mkColor(tabVisual, {
    name = "Civilian Color", flag = "colCivilian", color = COL.civilian,
    callback = function(c) COL.civilian = c end,
})

mkColor(tabVisual, {
    name = "Rich Color", flag = "colRich", color = COL.rich,
    callback = function(c) COL.rich = c end,
})

mkColor(tabVisual, {
    name = "Friend Color", flag = "colFriend", color = COL.friend,
    callback = function(c) COL.friend = c end,
})

mkSlider(tabVisual, {
    name = "Arrow Size", flag = "arrowSize", range = { 4, 40 }, increment = 1, value = 14, suffix = "px",
    callback = function(v) S.arrowSize = v end,
})

mkSlider(tabVisual, {
    name = "Arrow Distance From Centre", flag = "arrowDist", range = { 10, 60 }, increment = 1, value = 32, suffix = "%",
    callback = function(v) S.arrowDist = v end,
})

tabVisual:CreateSection({ name = "Performance", icon = "globe" })

mkToggle(tabVisual, {
    name = "FPS Boost", flag = "fpsBoost", value = false,
    callback = function(v) S.fpsBoost = v; applyFpsBoost() end,
})

mkSlider(tabVisual, {
    name = "ESP Text Size", flag = "espScale", range = { 50, 200 }, increment = 5, value = 100, suffix = "%",
    callback = function(v) S.espScale = v end,
})

tabVisual:CreateSection({ name = "World", icon = "globe" })

mkToggle(tabVisual, {
    name = "Container ESP", flag = "containerESP", value = false,
    callback = function(v) S.containerESP = v end,
})

mkToggle(tabVisual, {
    name = "Hide Empty", flag = "hideEmpty", value = false,
    callback = function(v) S.hideEmpty = v end,
})

mkToggle(tabVisual, {
    name = "Death Bags", flag = "wBags", value = true,
    callback = function(v) S.wBags = v end,
})

mkToggle(tabVisual, {
    name = "Cargo", flag = "wCargo", value = true,
    callback = function(v) S.wCargo = v end,
})

mkToggle(tabVisual, {
    name = "Hack PCs (USB)", flag = "wPC", value = true,
    callback = function(v) S.wPC = v end,
})

mkToggle(tabVisual, {
    name = "Exchange Cash Pile ($)", flag = "wCash", value = true,
    callback = function(v) S.wCash = v end,
})

mkSlider(tabVisual, {
    name = "Cargo Distance", flag = "cargoDist", range = { 100, 5000 }, increment = 50, value = 1500, suffix = "m",
    callback = function(v) S.cargoDist = v end,
})

mkSlider(tabVisual, {
    name = "Death Bag Distance", flag = "bagDist", range = { 100, 5000 }, increment = 50, value = 1000, suffix = "m",
    callback = function(v) S.bagDist = v end,
})

mkSlider(tabVisual, {
    name = "Cargo Min Price", flag = "cargoMin", range = { 0, 500000 }, increment = 500, value = 0, suffix = "$",
    callback = function(v) S.cargoMin = v end,
})

mkSlider(tabVisual, {
    name = "Death Bag Min Price", flag = "bagMin", range = { 0, 500000 }, increment = 500, value = 0, suffix = "$",
    callback = function(v) S.bagMin = v end,
})

mkSlider(tabVisual, {
    name = "Container Min Price", flag = "contMin", range = { 0, 200000 }, increment = 100, value = 0, suffix = "$",
    callback = function(v) S.contMin = v end,
})

mkSlider(tabVisual, {
    name = "Container Distance", flag = "contDist", range = { 50, 2000 }, increment = 10, value = 300, suffix = "m",
    callback = function(v) S.contDist = v end,
})

tabVisual:CreateSection({ name = "Labels", icon = "globe" })

mkToggle(tabVisual, {
    name = "Highlight", flag = "lblHighlight", value = true,
    callback = function(v) S.lblHighlight = v end,
})

mkToggle(tabVisual, {
    name = "Name", flag = "lblName", value = true,
    callback = function(v) S.lblName = v end,
})

mkToggle(tabVisual, {
    name = "Role", flag = "lblRole", value = true,
    callback = function(v) S.lblRole = v end,
})

mkToggle(tabVisual, {
    name = "Distance", flag = "lblDist", value = true,
    callback = function(v) S.lblDist = v end,
})

mkToggle(tabVisual, {
    name = "Health", flag = "lblHealth", value = true,
    callback = function(v) S.lblHealth = v end,
})

mkToggle(tabVisual, {
    name = "Best Gun Icon", flag = "lblGun", value = false,
    callback = function(v) S.lblGun = v; refreshLabels() end,
})

mkToggle(tabVisual, {
    name = "Carried Value ($)", flag = "lblVal", value = false,
    callback = function(v) S.lblVal = v; refreshLabels() end,
})

mkToggle(tabVisual, {
    name = "Off-screen Arrows", flag = "lblArrow", value = false,
    callback = function(v) S.lblArrow = v end,
})

mkToggle(tabVisual, {
    name = "Pink = Looking At Me (200m)", flag = "lblPink", value = false,
    callback = function(v) S.lblPink = v end,
})

mkSlider(tabVisual, {
    name = "Max Distance", flag = "lblMax", range = { 100, 2000 }, increment = 10, value = 600, suffix = "m",
    callback = function(v) S.lblMax = v end,
})

--=============================================================
-- PLAYERS INFO
--=============================================================
tabInfo:CreateSection({ name = "Inventory Viewer", icon = "globe" })

local viewerToggle = mkToggle(tabInfo, {
    name = "Show Inventory Viewer (drag panel)", flag = "invViewer", value = false,
    callback = function(v) S.invViewer = v; viewerSetVisible(v) end,
})

mkKey(tabInfo, {
    name = "Inventory Viewer", flag = "invKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("invKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
    end,
})

local viewDrop
viewDrop = mkDrop(tabInfo, {
    name = "View Player", flag = "viewPlayer",
    options = { "Auto (closest to crosshair)" }, value = "Auto (closest to crosshair)",
    callback = function(v) S.viewTarget = (type(v) == "table") and v[1] or v end,
})

tabInfo:CreateSection({ name = "Camera", icon = "globe" })

local freecamToggle = mkToggle(tabInfo, {
    name = "Freecam (WASD/E/Q, Shift fast, hold RMB look)", flag = "freecam", value = false,
    callback = function(v) S.freecam = v; setFreecam(v) end,
})

mkSlider(tabInfo, {
    name = "Freecam Speed", flag = "fcSpeed", range = { 10, 200 }, increment = 5, value = 40,
    callback = function(v) S.fcSpeed = v end,
})

mkKey(tabInfo, {
    name = "Freecam Key", flag = "fcKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("fcKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
        if state == true then
            pcall(function() freecamToggle:Set(true) end)
        end
    end,
})

local specDrop
specDrop = mkDrop(tabInfo, {
    name = "Spectate Player", flag = "spectate",
    options = { "None" }, value = "None",
    callback = function(v)
        local name = (type(v) == "table") and v[1] or v
        S.spectate = (name and name ~= "None") and Players:FindFirstChild(name) or nil
    end,
})

mkToggle(tabInfo, {
    name = "Spectate (hold RMB to orbit)", flag = "specOn", value = false,
    callback = function(v) S.specOn = v end,
})

--=============================================================
-- PLAYER
--=============================================================
tabPlayer:CreateSection({ name = "Movement", icon = "globe" })

mkToggle(tabPlayer, {
    name = "No Fall Damage", flag = "noFall", value = false,
    callback = function(v) S.noFall = v end,
})

mkToggle(tabPlayer, {
    name = "Noclip", flag = "noclip", value = false,
    callback = function(v) S.noclip = v; if not v then restoreCollide() end end,
})

tabPlayer:CreateButton({
    name = "Unstuck (short warp out of wall)",
    callback = function()
        local char = localChar()
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame = root.CFrame + Vector3.new(0, 4, 0) end
    end,
})

mkToggle(tabPlayer, {
    name = "Speed Boost", flag = "speed", value = false,
    callback = function(v) S.speed = v end,
})

mkSlider(tabPlayer, {
    name = "Extra Speed", flag = "extraSpeed", range = { 0, 100 }, increment = 1, value = 8, suffix = " stud/s",
    callback = function(v) S.extraSpeed = v end,
})

mkKey(tabPlayer, {
    name = "Speed Boost Key", flag = "speedKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("speedKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
    end,
})

tabPlayer:CreateSection({ name = "Respawn", icon = "globe" })

mkToggle(tabPlayer, {
    name = "Instant Respawn", flag = "instantRespawn", value = false,
    callback = function(v) S.instantRespawn = v; if v then tryRespawn() end end,
})

tabPlayer:CreateSection({ name = "Survival (from pouch)", icon = "globe" })

mkToggle(tabPlayer, {
    name = "Auto Heal (AFAK)", flag = "autoHeal", value = false,
    callback = function(v) S.autoHeal = v end,
})

mkSlider(tabPlayer, {
    name = "Heal Below", flag = "healBelow", range = { 10, 100 }, increment = 1, value = 60, suffix = "%",
    callback = function(v) S.healBelow = v end,
})

mkToggle(tabPlayer, {
    name = "Auto Armor (Plate)", flag = "autoArmor", value = false,
    callback = function(v) S.autoArmor = v end,
})

mkSlider(tabPlayer, {
    name = "Armor Below", flag = "armorBelow", range = { 10, 100 }, increment = 1, value = 100, suffix = "%",
    callback = function(v) S.armorBelow = v end,
})

tabPlayer:CreateText({
    name = "",
    text = "Server needs the full use time: AFAK 4s, plate 2.3s",
})

tabPlayer:CreateSection({ name = "Upside Down", icon = "globe" })

tabPlayer:CreateText({
    name = "",
    text = "Risky: upside-down/head-in-ground is what other players see",
})

mkToggle(tabPlayer, {
    name = "Upside Down (head in ground)", flag = "upside", value = false,
    callback = function(v) S.upside = v; setUpside(v) end,
})

mkKey(tabPlayer, {
    name = "Upside Down Key", flag = "upsideKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("upsideKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
    end,
})

mkSlider(tabPlayer, {
    name = "Sink Depth", flag = "sinkDepth", range = { 0, 8 }, increment = 0.5, value = 2,
    callback = function(v) S.sinkDepth = v end,
})

mkToggle(tabPlayer, {
    name = "On-screen Buttons (mobile)", flag = "mobileBtns", value = false,
    callback = function(v) S.mobileBtns = v; buildMobileButtons(v) end,
})

tabPlayer:CreateText({
    name = "",
    text = "Upside Down + Noclip buttons on screen. Drag to move",
})

--=============================================================
-- VEHICLE
--=============================================================
tabVehicle:CreateSection({ name = "Vehicle", icon = "globe" })

mkToggle(tabVehicle, {
    name = "Car Boost", flag = "carBoost", value = false,
    callback = function(v) S.carBoost = v end,
})

mkSlider(tabVehicle, {
    name = "Car Speed", flag = "carMult", range = { 1.0, 3.0 }, increment = 0.1, value = 1.5, suffix = "x",
    callback = function(v) S.carMult = v end,
})

tabVehicle:CreateText({
    name = "",
    text = "Grip x10 + car speed below. Re-enter car",
})

mkToggle(tabVehicle, {
    name = "Heli Boost (fast up/down, stable hover)", flag = "heliBoost", value = false,
    callback = function(v) S.heliBoost = v end,
})

mkToggle(tabVehicle, {
    name = "Fast Reverse", flag = "fastReverse", value = false,
    callback = function(v) S.fastReverse = v end,
})

mkToggle(tabVehicle, {
    name = "Safe Car Exit (stop car first, test)", flag = "safeExit", value = false,
    callback = function(v) S.safeExit = v end,
})

mkToggle(tabVehicle, {
    name = "Auto Open/Close My Gate", flag = "autoGate", value = false,
    callback = function(v) S.autoGate = v end,
})

tabVehicle:CreateText({
    name = "",
    text = "Above 1.5x the server may kick you out of the car",
})

--=============================================================
-- INVENTORY
--=============================================================
tabInv:CreateSection({ name = "Bag", icon = "globe" })

tabInv:CreateText({
    name = "",
    text = "Weapons, gear, meds, plates, ammo, valuables, cash",
})

tabInv:CreateButton({
    name = "Sort Bag",
    callback = function() sortBag() end,
})

mkKey(tabInv, {
    name = "Sort Bag Key", flag = "sortKey", value = Enum.KeyCode.None,
    callback = function(key, state)
        local g = gate("sortKey")
        g.key = key
        if state == true then g.down = true
        elseif state == false then g.down = false
        else g.on = not g.on end
    end,
})

tabInv:CreateSection({ name = "Auto Loot", icon = "globe" })

mkToggle(tabInv, {
    name = "Auto Loot Opened Death Bags", flag = "autoLootBags", value = false,
    callback = function(v) S.autoLootBags = v end,
})

mkToggle(tabInv, {
    name = "Auto Loot Opened Boxes", flag = "autoLootBoxes", value = false,
    callback = function(v) S.autoLootBoxes = v end,
})

mkDrop(tabInv, {
    name = "Loot Categories", flag = "lootCats",
    options = { "Medicine", "Armor Plates", "Guns", "Ammo", "Valuables", "Cash" },
    multiSelect = true, value = { "Medicine", "Armor Plates", "Guns", "Ammo" },
    callback = function(v)
        S.lootCats = {}
        for _, c in ipairs(v or {}) do S.lootCats[c] = true end
    end,
})

mkSlider(tabInv, {
    name = "Loot Min Rarity (1 grey - 5 red)", flag = "lootMinRarity", range = { 1, 6 }, increment = 1, value = 1,
    callback = function(v) S.lootMinRarity = v end,
})

tabInv:CreateSection({ name = "Pouch", icon = "globe" })

local POUCH_OPTIONS = { "None" }
local POUCH_IDS = {}
for id, it in pairs(ITEMS) do
    if it.kind == "medicine" or it.kind == "plate" or (it.heal or 0) > 0 or (it.restore or 0) > 0 then
        POUCH_OPTIONS[#POUCH_OPTIONS + 1] = it.name
        POUCH_IDS[it.name] = id
    end
end
table.sort(POUCH_OPTIONS, function(a, b)
    if a == "None" then return true end
    if b == "None" then return false end
    return a < b
end)
S.pouchPick = { [1] = nil, [2] = nil, [3] = nil }

for i = 1, 3 do
    mkDrop(tabInv, {
        name = "Pouch " .. i, flag = "pouch" .. i,
        options = POUCH_OPTIONS, value = "None",
        callback = function(v)
            local name = (type(v) == "table") and v[1] or v
            S.pouchPick[i] = (name and name ~= "None") and POUCH_IDS[name] or nil
        end,
    })
end

mkToggle(tabInv, {
    name = "Auto Refill Pouch", flag = "autoRefill", value = false,
    callback = function(v) S.autoRefill = v end,
})

tabInv:CreateButton({
    name = "Fill Pouch Now",
    callback = function() fillPouch() end,
})

--=============================================================
-- COLLECTION
--=============================================================
local COLL_NAMES = {}
for _, c in ipairs(COLLS) do COLL_NAMES[#COLL_NAMES + 1] = c.name end

local CAT_OPTIONS = {}
do
    local seen = {}
    for id, it in pairs(ITEMS) do
        if it.group and not seen[it.group] then
            seen[it.group] = true
            CAT_OPTIONS[#CAT_OPTIONS + 1] = it.group
        end
    end
    table.sort(CAT_OPTIONS)
end

tabColl:CreateSection({ name = "Collection ESP", icon = "globe" })

mkToggle(tabColl, {
    name = "Collection ESP", flag = "collESP", value = false,
    callback = function(v) S.collESP = v end,
})

mkDrop(tabColl, {
    name = "Wanted Categories", flag = "collCats",
    options = CAT_OPTIONS, multiSelect = true, placeholder = "none = all",
    callback = function(v) S.collCats = v or {} end,
})

mkDrop(tabColl, {
    name = "Wanted Sets (none = all)", flag = "collSets",
    options = COLL_NAMES, multiSelect = true, placeholder = "none = all",
    callback = function(v) S.collSets = v or {} end,
})

mkSlider(tabColl, {
    name = "Container Min Chance", flag = "collChance", range = { 0, 100 }, increment = 1, value = 1, suffix = "%",
    callback = function(v) S.collChance = v end,
})

tabColl:CreateText({
    name = "",
    text = "Pink * = collection piece (loot) or container that can drop one (chance per search)",
})

mkToggle(tabColl, {
    name = "Collection Panel (icons, faded = missing)", flag = "collPanel", value = false,
    callback = function(v) S.collPanel = v; panelSetVisible(v) end,
})

mkSlider(tabColl, {
    name = "Panel Icon Size", flag = "collIcon", range = { 16, 96 }, increment = 2, value = 40, suffix = "px",
    callback = function(v) S.collIcon = v end,
})

tabColl:CreateText({
    name = "",
    text = "Panel shows wanted sets/categories (none = Special), Green = in bag, blue = at home. Drag to move, [-] = compact.",
})

tabColl:CreateSection({ name = "Where To Find", icon = "globe" })

local whereCat, whereSet, whereOut

whereCat = mkDrop(tabColl, {
    name = "Category", flag = "whereCat",
    options = CAT_OPTIONS, placeholder = "pick a category",
    callback = function(v)
        local cat = (type(v) == "table") and v[1] or v
        pcall(function() whereSet:Set("", true) end)
        updateWhere(nil, cat)
    end,
})

whereSet = mkDrop(tabColl, {
    name = "Sets", flag = "whereSet",
    options = COLL_NAMES, placeholder = "pick a set",
    callback = function(v)
        local name = (type(v) == "table") and v[1] or v
        for _, c in ipairs(COLLS) do
            if c.name == name then updateWhere(c, nil); return end
        end
        updateWhere(nil, nil)
    end,
})

whereOut = tabColl:CreateText({ name = "", text = "Pick a set or category to see where it drops." })

--=============================================================
-- SETTINGS
--=============================================================
tabSet:CreateSection({ name = "Script", icon = "globe" })

mkKey(tabSet, {
    name = "Toggle UI", flag = "uiKey", value = Enum.KeyCode.RightControl,
    callback = function(key, state)
        if state == false or state == nil then
            if key and (key == Enum.KeyCode.RightControl or key == Enum.KeyCode.LeftControl or true) then
                if not S.lastToggle or os.clock() - S.lastToggle > 0.2 then
                    S.lastToggle = os.clock()
                    setUiVisible(not S.uiVisible)
                end
            end
        end
    end,
})

tabSet:CreateText({ name = "", text = "Version " .. VERSION })

mkToggle(tabSet, {
    name = "Auto Close UI After Load", flag = "autoClose", value = false,
    callback = function(v) S.autoClose = v end,
})

tabSet:CreateButton({
    name = "Back to Looty Sands",
    callback = function()
        if game.PlaceId == SANDS_PLACE then
            notify("Travel", "You are already in Looty Sands.")
            return
        end
        pcall(function() game:GetService("TeleportService"):Teleport(SANDS_PLACE, LP) end)
    end,
})

tabSet:CreateButton({
    name = "Export Config (copy)",
    callback = function()
        local out = {}
        for flag, r in pairs(REG) do
            local ok, v = pcall(function() return r.e.value end)
            if ok and v ~= nil then
                if typeof(v) == "Color3" then
                    out[flag] = { __color = { v.R, v.G, v.B } }
                elseif typeof(v) == "EnumItem" then
                    out[flag] = { __enum = v.Name }
                elseif typeof(v) == "table" then
                    local t = {}
                    for i, x in ipairs(v) do t[i] = tostring(x) end
                    out[flag] = t
                elseif typeof(v) == "boolean" or typeof(v) == "number" or typeof(v) == "string" then
                    out[flag] = v
                end
            end
        end
        local ok, json = pcall(function() return Http:JSONEncode(out) end)
        if not ok then return end
        local fn = setclipboard or toclipboard
        if fn then pcall(fn, json) end
        if S.configInput then pcall(function() S.configInput:Set(json) end) end
        notify("Config", "Copied to clipboard.")
    end,
})

S.configInput = mkInput(tabSet, {
    name = "", flag = "configText", value = "",
    placeholder = "Paste config here", clearOnClick = false,
    callback = function() end,
})

tabSet:CreateButton({
    name = "Import Config",
    callback = function()
        local raw = S.configInput and S.configInput.value or ""
        if type(raw) ~= "string" or raw == "" then return end
        local ok, data = pcall(function() return Http:JSONDecode(raw) end)
        if not ok or type(data) ~= "table" then
            notify("Config", "Invalid config.")
            return
        end
        local n = 0
        for flag, v in pairs(data) do
            local r = REG[flag]
            if r then
                local value = v
                if type(v) == "table" and v.__color then
                    value = Color3.new(v.__color[1], v.__color[2], v.__color[3])
                elseif type(v) == "table" and v.__enum then
                    value = Enum.KeyCode[v.__enum]
                end
                local good = pcall(function() r.e:Set(value) end)
                if good then n = n + 1 end
            end
        end
        notify("Config", "Imported " .. n .. " settings.")
    end,
})

tabSet:CreateText({ name = "", text = "Export / Import settings" })

tabSet:CreateButton({
    name = "Unload",
    callback = function() unload() end,
})

--=============================================================
-- shared caches
--=============================================================
local DRAW = false
pcall(function()
    local d = Drawing.new("Text")
    d:Remove()
    DRAW = true
end)

S.uiVisible = true

local txtPool, sqPool, linePool, triPool = {}, {}, {}, {}
local tUsed, sUsed, lUsed, trUsed = 0, 0, 0, 0

local function poolText()
    if not DRAW then return nil end
    tUsed = tUsed + 1
    local d = txtPool[tUsed]
    if not d then
        d = Drawing.new("Text")
        d.Center = true
        d.Outline = true
        d.Font = 2
        d.OutlineColor = Color3.new(0, 0, 0)
        txtPool[tUsed] = d
    end
    return d
end

local function poolSquare()
    if not DRAW then return nil end
    sUsed = sUsed + 1
    local d = sqPool[sUsed]
    if not d then
        d = Drawing.new("Square")
        d.Thickness = 1
        d.Filled = false
        sqPool[sUsed] = d
    end
    return d
end

local function poolLine()
    if not DRAW then return nil end
    lUsed = lUsed + 1
    local d = linePool[lUsed]
    if not d then
        d = Drawing.new("Line")
        d.Thickness = 1
        linePool[lUsed] = d
    end
    return d
end

local function poolTri()
    if not DRAW then return nil end
    trUsed = trUsed + 1
    local d = triPool[trUsed]
    if not d then
        d = Drawing.new("Triangle")
        d.Filled = true
        triPool[trUsed] = d
    end
    return d
end

local function flushPools()
    for i = tUsed + 1, #txtPool do txtPool[i].Visible = false end
    for i = sUsed + 1, #sqPool do sqPool[i].Visible = false end
    for i = lUsed + 1, #linePool do linePool[i].Visible = false end
    for i = trUsed + 1, #triPool do triPool[i].Visible = false end
    tUsed, sUsed, lUsed, trUsed = 0, 0, 0, 0
end

local function setText(elem, txt)
    if not elem then return end
    pcall(function() elem:Set(txt) end)
    pcall(function() elem.text = txt end)
    pcall(function() elem.Text = txt end)
end

local chars = {}
local containers = {}
local highlights = {}
local fovCircle = nil

local function refreshChars()
    local list, seen = {}, {}
    local rej = { notModel = 0, noHum = 0, dead = 0, noPart = 0, self_ = 0 }
    local function add(m, plr)
        if not m or seen[m] then return end
        if m == LP.Character or plr == LP then rej.self_ = rej.self_ + 1; return end
        if not m:IsA("Model") then rej.notModel = rej.notModel + 1; return end
        if not m:IsDescendantOf(workspace) then rej.notModel = rej.notModel + 1; return end
        local hum = m:FindFirstChildWhichIsA("Humanoid")
        if not hum then rej.noHum = rej.noHum + 1; return end
        local st = m:GetAttribute("RRState")
        if st == "Dead" or hum.Health <= 0 then rej.dead = rej.dead + 1; return end
        if not (m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")) then
            rej.noPart = rej.noPart + 1
            return
        end
        seen[m] = true
        list[#list + 1] = { char = m, hum = hum, plr = plr }
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then add(plr.Character, plr) end
    end
    for _, tag in ipairs({ "RRCharacter", "RRAimAssistTarget" }) do
        for _, m in ipairs(CS:GetTagged(tag)) do
            add(m, Players:GetPlayerFromCharacter(m))
        end
    end
    -- tags are unreliable on some servers: sweep workspace, including one
    -- level of folders (character containers)
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") then
            add(m, Players:GetPlayerFromCharacter(m))
        elseif m:IsA("Folder") then
            for _, c in ipairs(m:GetChildren()) do
                if c:IsA("Model") then add(c, Players:GetPlayerFromCharacter(c)) end
            end
        end
    end
    if S.saDebug and #list ~= #chars then
        saLog("tracked %d chars (rejected: %d no-humanoid, %d dead, %d no-part)",
            #list, rej.noHum, rej.dead, rej.noPart)
    end
    chars = list
end

--=============================================================
-- gun modules
--=============================================================
local gfOrig = {}
local cfgBase = {}

function applyGunMods()
    if GunFeel then
        -- recoil
        if S.noRecoil then
            if not gfOrig.recoilShot then
                gfOrig.recoilShot = GunFeel.recoilShot
                GunFeel.recoilShot = function() end
            end
            if not gfOrig.recoilStep then
                gfOrig.recoilStep = GunFeel.recoilStep
                GunFeel.recoilStep = function() end
            end
        else
            if gfOrig.recoilShot then GunFeel.recoilShot = gfOrig.recoilShot; gfOrig.recoilShot = nil end
            if gfOrig.recoilStep then GunFeel.recoilStep = gfOrig.recoilStep; gfOrig.recoilStep = nil end
        end

        -- camera shake
        if S.noShake then
            if not gfOrig.pointKick then
                gfOrig.pointKick = GunFeel.pointKick
                GunFeel.pointKick = function() end
            end
            if not gfOrig.bodyKick then
                gfOrig.bodyKick = GunFeel.bodyKick
                GunFeel.bodyKick = function() end
            end
        else
            if gfOrig.pointKick then GunFeel.pointKick = gfOrig.pointKick; gfOrig.pointKick = nil end
            if gfOrig.bodyKick then GunFeel.bodyKick = gfOrig.bodyKick; gfOrig.bodyKick = nil end
        end

        -- spread: flatten the pellet pattern to a single direction
        if S.noSpread then
            if not gfOrig.noSpreadShot then
                gfOrig.noSpreadShot = GunFeel.computeShot
                GunFeel.computeShot = function(...)
                    local r = gfOrig.noSpreadShot(...)
                    if type(r) == "table" then
                        r.spreadX = 0
                        r.spreadY = 0
                        if r.pellets then
                            for i = 1, #r.pellets do r.pellets[i] = r.dir end
                        end
                    end
                    return r
                end
            end
        elseif gfOrig.noSpreadShot then
            if GunFeel.computeShot ~= gfOrig.noSpreadShot then
                GunFeel.computeShot = gfOrig.noSpreadShot
            end
            gfOrig.noSpreadShot = nil
        end
    end

    if WeaponCfg then
        for key, v in pairs(WeaponCfg) do
            if type(v) == "table" and type(v.rr) == "table" and v.rr.cd then
                local base = cfgBase[key]
                if not base then
                    base = { cd = v.rr.cd, mode = v.mode, reload = v.reloadTime }
                    cfgBase[key] = base
                end
                v.rr.cd = S.rapid and (base.cd / 2) or base.cd
                if S.fullAuto and base.mode then v.mode = "auto" end
                if not S.fullAuto and base.mode then v.mode = base.mode end
                if base.reload then
                    v.reloadTime = S.instantReload and 0.1 or base.reload
                end
            end
        end
    end
end

--=============================================================
-- fps boost
--=============================================================
local fpsSaved = nil

function applyFpsBoost()
    local L = game:GetService("Lighting")
    if S.fpsBoost then
        fpsSaved = fpsSaved or {}
        for _, obj in ipairs(L:GetChildren()) do
            if obj:IsA("PostEffect") or obj:IsA("Sky") or obj:IsA("Atmosphere") then
                if fpsSaved[obj] == nil then fpsSaved[obj] = obj.Enabled end
                pcall(function() obj.Enabled = false end)
            end
        end
        if fpsSaved.shadows == nil then fpsSaved.shadows = L.GlobalShadows end
        L.GlobalShadows = false
    elseif fpsSaved then
        for obj, v in pairs(fpsSaved) do
            if typeof(obj) == "Instance" then pcall(function() obj.Enabled = v end) end
        end
        L.GlobalShadows = fpsSaved.shadows ~= false
        fpsSaved = nil
    end
end

--=============================================================
-- fov circle
--=============================================================
function updateFovCircle()
    if not DRAW then return end
    if not fovCircle then
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1.5
        fovCircle.NumSides = 72
        fovCircle.Filled = false
        fovCircle.Color = Color3.fromHex("#FF4646")
    end
    fovCircle.Visible = S.saCircle
end

function refreshLabels()
    -- label caches are rebuilt every 0.5s anyway
end

--=============================================================
-- ui visibility
--=============================================================
local function findRfGui()
    for _, g in ipairs(CoreGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text == "ROB RUSH" then return g end
            end
        end
    end
    return nil
end

function setUiVisible(v)
    S.uiVisible = v
    local done = false
    if window then
        if window.SetVisible then done = pcall(function() window:SetVisible(v) end) end
        if not done and window.Toggle and not v then pcall(function() window:Toggle() end) end
    end
    local g = findRfGui()
    if g then g.Enabled = v end
end

--=============================================================
-- respawn / noclip / camera / misc
--=============================================================
function tryRespawn()
    if not CharEvent then return end
    pcall(function() CharEvent:FireServer("respawn") end)
end

local origCollide = {}

function restoreCollide()
    local char = localChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            local o = origCollide[p]
            if o ~= nil then p.CanCollide = o end
        end
    end
    origCollide = {}
end

local fcState = { cf = CFrame.new(), active = false }

function setFreecam(v)
    local cam = workspace.CurrentCamera
    if v then
        fcState.cf = cam.CFrame
        fcState.active = true
        cam.CameraType = Enum.CameraType.Scriptable
    else
        fcState.active = false
        cam.CameraType = Enum.CameraType.Custom
        local _, hum = localChar()
        if hum then cam.CameraSubject = hum end
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
end

local upState = { autoRot = nil }

function setUpside(v)
    local _, hum = localChar()
    if hum then
        if v then
            upState.autoRot = hum.AutoRotate
            hum.AutoRotate = false
        else
            if upState.autoRot ~= nil then hum.AutoRotate = upState.autoRot end
        end
    end
end

--=============================================================
-- mobile buttons
--=============================================================
local mobileGui = nil

function buildMobileButtons(v)
    if mobileGui then mobileGui:Destroy(); mobileGui = nil end
    if not v then return end
    local g = Instance.new("ScreenGui")
    g.Name = "PK_MobileButtons"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    pcall(function() g.Parent = CoreGui end)
    if not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(220, 48)
    frame.Position = UDim2.new(0, 24, 0.6, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = g
    g.ResetOnSpawn = false

    local function mkBtn(x, label, get, set)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(104, 40)
        b.Position = UDim2.fromOffset(x, 4)
        b.BackgroundColor3 = Color3.fromHex("#1c1714")
        b.BackgroundTransparency = 0.15
        b.TextColor3 = Color3.fromHex("#f0d9b5")
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 14
        b.Text = label
        b.AutoButtonColor = false
        b.Parent = frame
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = b
        b.MouseButton1Click:Connect(function() set(not get()) end)
        return b
    end

    mkBtn(0, "Upside Down", function() return S.upside end, function(v) S.upside = v; setUpside(v) end)
    mkBtn(112, "Noclip", function() return S.noclip end, function(v)
        S.noclip = v
        if not v then restoreCollide() end
    end)

    -- drag
    local dragging, startPos, startInput = false, nil, nil
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = frame.Position
            startInput = input.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    mobileGui = g
end

--=============================================================
-- inventory viewer panel
--=============================================================
local viewerGui, viewerRows = nil, {}
S.invViewer = false
S.viewTarget = "Auto (closest to crosshair)"

local function newPanel(name, title, pos)
    local g = Instance.new("ScreenGui")
    g.Name = name
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    pcall(function() g.Parent = CoreGui end)
    if not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end

    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(300, 360)
    f.Position = pos or UDim2.new(0, 40, 0, 200)
    f.BackgroundColor3 = Color3.fromHex("#1c1714")
    f.BackgroundTransparency = 0.1
    f.BorderSizePixel = 0
    f.Active = true
    f.Parent = g
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = f

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 0, 34)
    t.Position = UDim2.fromOffset(12, 4)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 15
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextColor3 = Color3.fromHex("#f0d9b5")
    t.Text = title
    t.Parent = f

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -16, 1, -46)
    scroll.Position = UDim2.fromOffset(8, 40)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.CanvasSize = UDim2.new()
    scroll.Parent = f

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 3)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    -- drag
    local dragging, startPos, startInput = false, nil, nil
    t.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startPos = f.Position
            startInput = input.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local d = input.Position - startInput
            f.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    g.Enabled = false
    return g, scroll, layout
end

local viewerScroll, viewerLayout
do
    viewerGui, viewerScroll, viewerLayout = newPanel("PK_InvViewer", "INVENTORY VIEWER")
end

function viewerSetVisible(v)
    if viewerGui then viewerGui.Enabled = v end
end

local function viewerTarget()
    if S.viewTarget and S.viewTarget ~= "Auto (closest to crosshair)" then
        local p = Players:FindFirstChild(S.viewTarget)
        if p then return p end
    end
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local best, bestD = nil, 1e9
    for _, e in ipairs(chars) do
        if e.plr and e.char.PrimaryPart then
            local sp, on = w2s(e.char.PrimaryPart.Position)
            if on then
                local d = (sp - center).Magnitude
                if d < bestD then best, bestD = e.plr, d end
            end
        end
    end
    return best
end

local function refreshViewer()
    if not S.invViewer or not viewerScroll then return end
    local plr = viewerTarget()
    for _, row in ipairs(viewerRows) do row:Destroy() end
    viewerRows = {}
    if not plr then
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 22)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextColor3 = Color3.fromHex("#8c8279")
        l.Text = "No target"
        l.Parent = viewerScroll
        viewerRows[#viewerRows + 1] = l
        return
    end
    local cells, n, counts = invDecode(plr)
    local order = 1
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" then
            local it = ITEMS[id] or { name = id, value = 0, rarity = 1 }
            local row = Instance.new("TextLabel")
            row.Size = UDim2.new(1, -6, 0, 24)
            row.BackgroundColor3 = Color3.fromHex("#28211d")
            row.BackgroundTransparency = 0.4
            row.BorderSizePixel = 0
            row.Font = Enum.Font.GothamMedium
            row.TextSize = 13
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextColor3 = roleColor(nil)
            row.Text = string.format("  %s%s   $%s", it.name or id, (counts[i] or 1) > 1 and (" x" .. counts[i]) or "", fmtMoney((it.value or 0) * (counts[i] or 1)))
            row.LayoutOrder = order
            order = order + 1
            row.Parent = viewerScroll
            viewerRows[#viewerRows + 1] = row
        end
    end
    if #viewerRows == 0 then
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 22)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextColor3 = Color3.fromHex("#8c8279")
        l.Text = plr.Name .. " - empty"
        l.Parent = viewerScroll
        viewerRows[#viewerRows + 1] = l
    end
    viewerScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(#viewerRows * 27, 1))
end

--=============================================================
-- collection panel
--=============================================================
local collGui, collScroll, collLayout
S.collPanel = false

do
    collGui, collScroll, collLayout = newPanel("PK_CollPanel", "COLLECTION", UDim2.new(0, 40, 0, 560))
end

function panelSetVisible(v)
    if collGui then collGui.Enabled = v end
end

local collRows = {}

local function wantedItems()
    -- returns item id -> true, plus set name list
    local set = {}
    local anySet = #S.collSets == 0
    for _, c in ipairs(COLLS) do
        local want = anySet
        if not anySet then
            for _, nm in ipairs(S.collSets) do if nm == c.name then want = true break end end
        end
        if want then
            for _, id in ipairs(c.items) do set[id] = true end
        end
    end
    if #S.collCats > 0 then
        local filtered = {}
        for id in pairs(set) do
            local it = ITEMS[id]
            for _, cat in ipairs(S.collCats) do
                if it and it.group == cat then filtered[id] = true break end
            end
        end
        set = filtered
    end
    return set
end

local function refreshCollPanel()
    if not S.collPanel or not collScroll then return end
    for _, row in ipairs(collRows) do row:Destroy() end
    collRows = {}
    local cells, n, counts = invDecode(LP)
    local inBag = {}
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" then inBag[id] = (inBag[id] or 0) + (counts[i] or 1) end
    end
    local anySet = #S.collSets == 0
    local order = 1
    for _, c in ipairs(COLLS) do
        local want = anySet
        if not anySet then
            for _, nm in ipairs(S.collSets) do if nm == c.name then want = true break end end
        end
        if want then
            local have, total = 0, #c.items
            local missing = {}
            for _, id in ipairs(c.items) do
                if inBag[id] then have = have + 1 else missing[#missing + 1] = (ITEMS[id] and ITEMS[id].name) or id end
            end
            local row = Instance.new("TextLabel")
            row.Size = UDim2.new(1, -6, 0, math.clamp(S.collIcon, 18, 96))
            row.BackgroundColor3 = Color3.fromHex("#28211d")
            row.BackgroundTransparency = 0.5
            row.BorderSizePixel = 0
            row.Font = Enum.Font.GothamMedium
            row.TextSize = math.clamp(math.floor(S.collIcon * 0.38), 11, 20)
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextColor3 = have >= total and Color3.fromHex("#7CF97C") or Color3.fromHex("#C7BFAF")
            row.Text = string.format("  " .. (have >= total and "● " or "○ ") .. "%s  %d/%d%s", c.name, have, total, #missing > 0 and ("   [-]" .. table.concat(missing, ", ")) or "")
            row.LayoutOrder = order
            row.Parent = collScroll
            collRows[#collRows + 1] = row
            order = order + 1
        end
    end
    collScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(#collRows * (math.clamp(S.collIcon, 18, 96) + 3), 1))
end

--=============================================================
-- where to find
--=============================================================
local whereElem = whereOut

function updateWhere(coll, cat)
    local wanted = {}
    if coll then
        wanted = coll.items
    elseif cat then
        for id, it in pairs(ITEMS) do
            if it.group == cat then wanted[#wanted + 1] = id end
        end
    else
        setText(whereElem, "Pick a set or category to see where it drops.")
        return
    end
    local lines = {}
    for kind, n in pairs(NODES) do
        local ch = nodeChanceFor(kind, wanted)
        if ch > 0.001 then
            lines[#lines + 1] = string.format("%s  ->  %d%%", n.name, math.floor(ch * 100 + 0.5))
        end
    end
    table.sort(lines)
    setText(whereElem, #lines > 0 and table.concat(lines, "\n") or "No known source.")
end

--=============================================================
-- bag sort / pouch
--=============================================================
local KIND_ORDER = {
    weapon = 1, ammo = 2, vest = 3, backpack = 4, belt = 5,
    medicine = 6, plate = 7, grenade = 8,
}

local function itemRank(id)
    local it = ITEMS[id]
    if not it then return 50 end
    return KIND_ORDER[it.kind] or 20
end

local sorting = false

function sortBag()
    if sorting or not Inventory then return end
    sorting = true
    local slots = LP:GetAttribute("RRSlots") or 0
    local cells, n = invDecode(LP)
    if n == 0 then n = slots end
    local list, desired = {}, {}
    for i = 1, n do
        list[i] = (cells[i] and cells[i] ~= "") and cells[i] or ""
        desired[i] = list[i]
    end
    table.sort(desired, function(a, b)
        if a == "" then return false end
        if b == "" then return true end
        local ra, rb = itemRank(a), itemRank(b)
        if ra ~= rb then return ra < rb end
        return (ITEMS[a] and ITEMS[a].value or 0) > (ITEMS[b] and ITEMS[b].value or 0)
    end)
    for i = 1, n do
        if list[i] ~= desired[i] and desired[i] ~= "" then
            local j = nil
            for k = i + 1, n do
                if list[k] == desired[i] then j = k break end
            end
            if j then
                pcall(function() Inventory:FireServer("move", j, i) end)
                list[j], list[i] = list[i], list[j]
                task.wait(0.12)
            end
        end
    end
    sorting = false
    notify("Bag", "Sorted.")
end

function fillPouch()
    if not Inventory then return end
    local pockets = pocketCount(LP)
    local pc = decode(LP:GetAttribute("RRPockets"))
    for idx = 1, pockets do
        if not pc[idx] or pc[idx] == "" then
            local want = S.pouchPick[idx]
            local slot
            if want then
                slot = findInInv(function(id) return id == want end)
            end
            if not slot then
                slot = findInInv(function(id) return isMedicine(id) end)
            end
            if slot then
                pcall(function() Inventory:FireServer("pocket", slot, idx) end)
                task.wait(0.25)
            end
        end
    end
    notify("Pouch", "Refilled.")
end

--=============================================================
-- target selection
--=============================================================
local AIM_CANDIDATES = {
    Head = { "Head" },
    Torso = { "UpperTorso", "Torso" },
    Root = { "HumanoidRootPart" },
    Closest = { "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart" },
}
local AIM_FALLBACK = { "Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart" }

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

-- glass is decorative in this game: bullets pass through it, so visibility
-- checks and redirected casts must not stop on it either
local function isGlass(inst)
    if not inst then return false end
    if inst.Material == Enum.Material.Glass then return true end
    local ok, has = pcall(function() return CS:HasTag(inst, "RRGlass") end)
    return ok and has == true
end

local function canSee(from, part, myChar, theirChar)
    local delta = part.Position - from
    local dist = delta.Magnitude
    if dist < 0.01 then return true end
    local dir = delta.Unit
    local ignore = { theirChar }
    if myChar then ignore[#ignore + 1] = myChar end

    for _ = 1, 5 do
        rayParams.FilterDescendantsInstances = ignore
        local hit = workspace:Raycast(from, dir * dist, rayParams)
        if not hit then return true end
        if hit.Instance:IsDescendantOf(theirChar) then return true end
        if not isGlass(hit.Instance) then return false end
        ignore[#ignore + 1] = hit.Instance
    end
    return false
end

-- resolves a hittable part on the character; when needVis is set it walks
-- down the fallback list until a part with clear line of sight is found
local function resolvePart(char, mode, eye, myChar, needVis)
    local names = AIM_CANDIDATES[mode] or AIM_CANDIDATES.Head
    local order, seen = {}, {}
    local function push(nm)
        if not seen[nm] then
            seen[nm] = true
            order[#order + 1] = nm
        end
    end
    for _, nm in ipairs(names) do push(nm) end
    for _, nm in ipairs(AIM_FALLBACK) do push(nm) end

    local function valid(nm)
        local p = char:FindFirstChild(nm)
        if p and p:IsA("BasePart") then return p end
        return nil
    end

    if mode == "Closest" then
        local best, bestD = nil, nil
        for _, nm in ipairs(order) do
            local p = valid(nm)
            if p then
                local d = (p.Position - eye).Magnitude
                if not bestD or d < bestD then best, bestD = p, d end
            end
        end
        if best and (not needVis or canSee(eye, best, myChar, char)) then return best end
        if not needVis then return best end
    end

    for _, nm in ipairs(order) do
        local p = valid(nm)
        if p then
            if not needVis or canSee(eye, p, myChar, char) then
                return p
            end
        end
    end
    return nil
end

local function passTarget(e)
    local role = roleOf(e.char, e.plr)
    if e.plr then
        if not S.tPlayers then return false end
    else
        if not S.tNPCs then return false end
        if role == "Civilian" and not S.tCiv then return false end
    end
    return true
end

local tc = { t = 0, tgt = nil }

local function getTarget()
    local now = os.clock()
    if now - tc.t < 0.02 then return tc.tgt end
    tc.t = now
    tc.tgt = nil

    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local eye = cam.CFrame.Position
    local myChar = LP.Character

    local nTracked, nFiltered = #chars, 0

    local function pick(needVis)
        local cands = {}
        for _, e in ipairs(chars) do
            if passTarget(e) then
                local part = resolvePart(e.char, S.saPart, eye, myChar, false)
                if part then
                    local dist = (part.Position - eye).Magnitude
                    if dist <= S.saDist then
                        local sp, on = w2sRaw(part.Position)
                        if on then
                            local d = (sp - center).Magnitude
                            if d <= S.saFov then
                                local standing = e.char:GetAttribute("RRCrouch") ~= true
                                cands[#cands + 1] = {
                                    e = e,
                                    score = d + ((S.saStand and not standing) and 2000 or 0) + dist * 0.05,
                                }
                            end
                        end
                    end
                end
            end
        end

        table.sort(cands, function(a, b) return a.score < b.score end)
        local limit = math.min(#cands, 8)
        for i = 1, limit do
            local e = cands[i].e
            local part = resolvePart(e.char, S.saPart, eye, myChar, needVis)
            if part then
                return {
                    part = part,
                    char = e.char,
                    plr = e.plr,
                    pos = part.Position,
                    dist = (part.Position - eye).Magnitude,
                }, #cands
            end
        end
        return nil, #cands
    end

    for _, e in ipairs(chars) do
        if passTarget(e) then nFiltered = nFiltered + 1 end
    end

    local needVis = S.saVisible ~= false
    local t, nCands = pick(needVis)
    if not t and needVis then
        -- nothing with clear line of sight: fall back to the nearest candidate
        -- anyway, the pellet ray handles the geometry
        t, nCands = pick(false)
    end
    tc.tgt = t

    if S.saDebug and not t then
        saLog("no target: %d tracked, %d pass filter, %d in fov/distance", nTracked, nFiltered, nCands or 0)
    end
    return t
end

--=============================================================
-- silent aim
-- GunFeel.castPellet is the single funnel every pellet goes through:
--   local at = shot.origin + dir * shot.start
--   return cast(at, dir * shot.range, shot.params), at
-- redirecting that ray makes the game itself report the target part and the
-- target's real position in the payload, so origin stays genuine and the
-- server sees an ordinary hit
--=============================================================
local function patchShoot(args, t)
    if type(args[3]) == "table" then
        local n = #args[3]
        if n < 1 then return end
        local pos, parts, cars = table.create(n), table.create(n), table.create(n)
        for i = 1, n do
            pos[i] = t.pos
            parts[i] = t.part
            cars[i] = false
        end
        args[3], args[4], args[5] = pos, parts, cars
    else
        args[3], args[4], args[5] = t.pos, t.part, nil
    end
end

local function ownPart(inst, t)
    return typeof(inst) == "Instance" and (inst == t.part or inst:IsDescendantOf(t.char))
end

local function shotHitsTarget(args, t)
    local inst = args[4]
    if type(inst) == "table" then
        for i = 1, #inst do
            if ownPart(inst[i], t) then return true end
        end
    elseif ownPart(inst, t) then
        return true
    end
    return false
end

local shotHook = nil
local saSawShot = false

local function installSilentAim()
    if shotHook then return end
    if not GunFeel then
        GunFeel = safeRequire(wfc(RRW, "GunFeel", 0))
    end
    if not GunFeel then
        saLog("GunFeel not loaded - silent aim unavailable")
        return
    end
    if type(GunFeel.castPellet) ~= "function" then
        saLog("castPellet missing - silent aim unavailable")
        return
    end
    if not gfOrig.castPellet then gfOrig.castPellet = GunFeel.castPellet end
    local base = gfOrig.castPellet

    shotHook = function(shot, dir)
        if S.sa and type(shot) == "table" and typeof(dir) == "Vector3" and shot.params then
            local t = getTarget()
            if t then
                local origin = shot.origin + dir * shot.start
                local delta = t.pos - origin
                if delta.Magnitude > 0.5 then
                    local ray = delta.Unit * shot.range
                    local hit = workspace:Raycast(origin, ray, shot.params)
                    -- glass does not stop bullets in this game; walk past it
                    local guard = 0
                    while hit and guard < 4 and isGlass(hit.Instance) do
                        guard = guard + 1
                        local extra = RaycastParams.new()
                        extra.FilterType = shot.params.FilterType
                        extra.RespectCanCollide = shot.params.RespectCanCollide
                        extra.CollisionGroup = shot.params.CollisionGroup
                        local list = table.clone(shot.params.FilterDescendantsInstances)
                        list[#list + 1] = hit.Instance
                        extra.FilterDescendantsInstances = list
                        hit = workspace:Raycast(origin, ray, extra)
                    end
                    if hit and hit.Instance and hit.Instance:IsDescendantOf(t.char) then
                        saLog("aim %s.%s (%.0f studs)", t.char.Name, hit.Instance.Name, delta.Magnitude)
                        return hit, origin
                    end
                    saLog("aim blocked for %s.%s", t.char.Name, t.part.Name)
                end
            elseif S.saDebug then
                saLog("pellet cast, no target")
            end
        end
        return base(shot, dir)
    end

    GunFeel.castPellet = shotHook
    saLog("castPellet hook installed")
end

--=============================================================
-- namecall hook (silent aim / safe exit / fall damage)
--=============================================================
local HOOKOLD = nil

local function initHooks()
    if not hookmetamethod or not getnamecallmethod or not checkcaller then return end
    local ok = pcall(function()
        HOOKOLD = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if checkcaller() then return HOOKOLD(self, ...) end

            if method == "FireServer" then
                if self == FallEvent and S.noFall then
                    return
                end
                local args = { ... }
                if self == Combat and args[1] == "shoot" then
                    if S.saDebug and S.sa then
                        local a4 = args[4]
                        if type(a4) == "table" then
                            local names = {}
                            for i = 1, #a4 do
                                names[i] = typeof(a4[i]) == "Instance" and a4[i].Name or "nil"
                            end
                            saLog("shoot payload -> %s", table.concat(names, ", "))
                        elseif typeof(a4) == "Instance" then
                            saLog("shoot payload -> %s", a4.Name)
                        else
                            saLog("shoot payload -> no instance")
                        end
                    end
                    -- the direction is already steered upstream; if the real
                    -- pellets still did not land on the target (wall, glass,
                    -- geometry) force the payload onto it
                    if S.sa then
                        local t = getTarget()
                        if t and not shotHitsTarget(args, t) then
                            patchShoot(args, t)
                            saLog("payload patch -> %s.%s", t.char.Name, t.part.Name)
                            return HOOKOLD(self, table.unpack(args, 1, 5))
                        end
                    end
                elseif self == CarAction and args[1] == "exit" and S.safeExit then
                    local car = currentCar()
                    if car and car.PrimaryPart then
                        local root = car.PrimaryPart
                        task.spawn(function()
                            for _ = 1, 24 do
                                pcall(function()
                                    root.AssemblyLinearVelocity = Vector3.zero
                                    root.AssemblyAngularVelocity = Vector3.zero
                                end)
                                task.wait()
                            end
                        end)
                    end
                end
            end
            return HOOKOLD(self, ...)
        end)
    end)
    if not ok then HOOKOLD = nil end
end

initHooks()
installSilentAim()

--=============================================================
-- debug: what the server actually accepted
--=============================================================
if Combat then
    track(Combat.OnClientEvent:Connect(function(kind, victim, dmg, pos, hitKind, shooter)
        if kind ~= "hit" or shooter ~= LP then return end
        saLog("server hit %s %s dmg=%s at %s", tostring(victim), tostring(hitKind), tostring(dmg), tostring(pos))
    end))
end

--=============================================================
-- auto loot (container events)
--=============================================================
local function categoryOf(id)
    local it = ITEMS[id]
    if not it then return "Valuables" end
    if it.kind == "medicine" then return "Medicine" end
    if it.kind == "plate" then return "Armor Plates" end
    if it.kind == "weapon" then return "Guns" end
    if it.kind == "ammo" then return "Ammo" end
    if id == "cash_1" then return "Cash" end
    return "Valuables"
end

local looting = false

local function autoLoot(node, payload)
    if looting or not Inventory then return end
    local kind = node:GetAttribute("Kind") or ""
    local isBag = (kind == "death_bag") or node.Name:lower():find("bag") ~= nil
    if isBag and not S.autoLootBags then return end
    if not isBag and not S.autoLootBoxes then return end

    local cells, n, counts = decode(payload)
    if n == 0 then return end
    looting = true
    local any = false
    for _, c in pairs(S.lootCats) do any = true break end
    for i = 1, n do
        local id = cells[i]
        if id and id ~= "" then
            local it = ITEMS[id] or {}
            local cat = categoryOf(id)
            local okCat = (not any) or S.lootCats[cat]
            local okRar = (it.rarity or 1) >= S.lootMinRarity
            if okCat and okRar then
                pcall(function() Inventory:FireServer("take", node, i) end)
                task.wait(0.07)
            end
        end
    end
    looting = false
end

if Inventory then
    track(Inventory.OnClientEvent:Connect(function(verb, node, info, payload)
        if verb ~= "container" or typeof(node) ~= "Instance" then return end
        if type(payload) == "string" then
            local cells, n, counts = decode(payload)
            local val = 0
            for i = 1, n do
                local id = cells[i]
                local it = id and ITEMS[id]
                if it then val = val + (it.value or 0) * (counts[i] or 1) end
            end
            containers[node] = { t = os.clock(), n = n, cells = cells, info = info, val = val }
            if info == nil or (type(info) == "table" and info.state ~= "closed") then
                task.spawn(function() autoLoot(node, payload) end)
            end
        end
    end))
end

--=============================================================
-- loops
--=============================================================
local lastNoclip = 0
local lastSpeed = 0
local lastRespawn = 0
local lastHeal = 0
local lastArmor = 0
local lastGate = 0
local lastRefresh = 0
local lastMarker = 0
local lastViewer = 0
local lastPanel = 0
local lastRefill = 0
local sortHeld = false
local m1down = false

local function setMouseDown(down)
    local ok = pcall(function()
        local p = UIS:GetMouseLocation()
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, down, game, 0)
    end)
    if ok then m1down = down end
end

local function releaseMouse()
    if m1down then setMouseDown(false) end
end

local function gateHeld(flag)
    local g = GATES[flag]
    return g and (g.on or g.down)
end

-- weapon mods initial
applyGunMods()

-- ------------------------------------------------
-- world markers
-- ------------------------------------------------
local markers = {}

local function addMarker(inst, text, color, maxDist, price)
    if not inst or not inst.Parent then return end
    markers[#markers + 1] = { inst = inst, text = text, color = color, maxDist = maxDist, price = price or 0 }
end

local function rebuildMarkers()
    markers = {}

    if S.lootESP then
        for _, inst in ipairs(CS:GetTagged("RRLootNode")) do
            local model = inst
            if not inst:IsA("Model") then model = inst.Parent end
            if model and model:IsA("Model") then
                local kind = inst:GetAttribute("Kind") or model:GetAttribute("Kind")
                if kind then
                    local n = NODES[kind]
                    local val = nodeValue(kind)
                    if val >= S.lootMin then
                        local nm = (n and n.name) or model.Name
                        addMarker(model, string.format("%s  $%s", nm, fmtMoney(val)), Color3.fromHex("#FFD37A"), S.lootDist, val)
                    end
                end
            end
        end
    end

    if S.wBags then
        local root = workspace:FindFirstChild("RRDeathBags")
        if root then
            for _, d in ipairs(root:GetChildren()) do
                if d:IsA("Model") then
                    local known = containers[d]
                    local val = known and known.val or nil
                    if not val or val >= S.bagMin then
                        addMarker(d, val and ("Bag  $" .. fmtMoney(val)) or "Bag", Color3.fromHex("#FF9E9E"), S.bagDist, 0)
                    end
                end
            end
        end
    end

    if S.wCargo then
        for _, v in ipairs(CS:GetTagged("RRCargoVan")) do
            if v:IsA("Model") then
                local cash = v:GetAttribute("RRVanCash") or 0
                if cash >= S.cargoMin then
                    addMarker(v, "Cargo  $" .. fmtMoney(cash), Color3.fromHex("#9ED8FF"), S.cargoDist, cash)
                end
            end
        end
        for _, v in ipairs(CS:GetTagged("RRCargoTrunk")) do
            if v:IsA("Model") then
                local cnt = v:GetAttribute("RRTrunkCount") or 0
                addMarker(v, "Trunk x" .. tostring(cnt), Color3.fromHex("#9ED8FF"), S.cargoDist, 0)
            end
        end
    end

    if S.wPC then
        local root = workspace:FindFirstChild("RRComputers")
        if root then
            for _, v in ipairs(root:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("RRHack", true) then
                    addMarker(v, "PC (USB)", Color3.fromHex("#B6FFB6"), S.contDist, 0)
                end
            end
        end
    end

    if S.collESP then
        local wantedSet = wantedItems()
        local wantedList = {}
        for id in pairs(wantedSet) do wantedList[#wantedList + 1] = id end
        if #wantedList > 0 then
            for _, inst in ipairs(CS:GetTagged("RRLootNode")) do
                local model = inst
                if not inst:IsA("Model") then model = inst.Parent end
                if model and model:IsA("Model") then
                    local kind = inst:GetAttribute("Kind") or model:GetAttribute("Kind") or ""
                    local ch = nodeChanceFor(kind, wantedList)
                    if ch > 0 and ch * 100 >= S.collChance then
                        local n = NODES[kind]
                        addMarker(model, string.format("* %s  %d%%", (n and n.name) or model.Name, math.floor(ch * 100 + 0.5)),
                            Color3.fromHex("#FF6FD8"), S.lootDist, 0)
                    end
                end
            end
        end
    end

    if S.wCash then
        for _, inst in ipairs(CS:GetTagged("RRLootNode")) do
            local model = inst
            if not inst:IsA("Model") then model = inst.Parent end
            if model and model:IsA("Model") then
                local kind = inst:GetAttribute("Kind") or model:GetAttribute("Kind") or ""
                if kind == "bank_cash" or kind == "bank_cash_1" then
                    addMarker(model, "Cash Pile  $10K", Color3.fromHex("#FFE066"), S.lootDist, 10000)
                elseif kind == "atm" then
                    addMarker(model, "ATM  $600", Color3.fromHex("#FFE066"), S.lootDist, 600)
                end
            end
        end
    end

    if S.containerESP then
        for node, info in pairs(containers) do
            if node.Parent and os.clock() - info.t < 60 then
                if not (S.hideEmpty and info.n == 0) and (info.val or 0) >= S.contMin then
                    local pos = (node:IsA("Model") and node:GetPivot().Position) or (node.Position or Vector3.zero)
                    local d = (pos - (workspace.CurrentCamera.CFrame.Position)).Magnitude
                    if d <= S.contDist then
                        addMarker(node, string.format("Box  %d  $%s", info.n, fmtMoney(info.val or 0)), Color3.fromHex("#D4B6FF"), S.contDist, 0)
                    end
                end
            elseif not node.Parent then
                containers[node] = nil
            end
        end
    end
end

-- ------------------------------------------------
-- player esp
-- ------------------------------------------------
local richCache = {}
local richest = nil

local function updateRich()
    richest = nil
    local best = -1
    local now = os.clock()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local c = richCache[plr]
            if not c or now - c.t > 1.5 then
                local v = 0
                local ok = pcall(function() v = invValue(plr) end)
                richCache[plr] = { v = ok and v or 0, t = now }
                c = richCache[plr]
            end
            if c.v > best then best, richest = c.v, plr end
        end
    end
end

local hubSet = {}

local function drawPlayerEsp()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local myChar = LP.Character
    local myPos = myChar and myChar:FindFirstChild("HumanoidRootPart")
    myPos = myPos and myPos.Position or Vector3.zero
    local scale = S.espScale / 100
    local baseSize = math.floor(14 * scale)
    local t = os.clock()

    for _, e in ipairs(chars) do
        local role = roleOf(e.char, e.plr)
        -- filter
        local keep
        if e.plr then keep = S.vPlayers else keep = S.vNPCs end
        if keep and e.plr == nil and role == "Civilian" and not S.vCiv then keep = false end
        if keep then
            local root = e.char:FindFirstChild("HumanoidRootPart")
            local head = e.char:FindFirstChild("Head")
            local pos = root and root.Position or (e.char.PrimaryPart and e.char.PrimaryPart.Position)
            if pos then
                local dist = (pos - myPos).Magnitude / 3.571
                if dist <= S.lblMax then
                    local pHead = head and head.Position or (pos + Vector3.new(0, 1.5, 0))
                    local sp, on = w2s(pos)
                    local spHead, onHead = w2s(pHead + Vector3.new(0, 0.9, 0))
                    local dirty = false

                    if S.lblHighlight then
                        local h = highlights[e.char]
                        if not h then
                            h = Instance.new("Highlight")
                            h.FillTransparency = 0.72
                            h.OutlineTransparency = 0.15
                            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            h.Parent = e.char
                            highlights[e.char] = h
                        end
                        h.FillColor = roleColor(role)
                        h.OutlineColor = roleColor(role)
                        h.Enabled = on and dist <= S.lblMax
                    elseif highlights[e.char] then
                        highlights[e.char]:Destroy()
                        highlights[e.char] = nil
                    end

                    if on and onHead then
                        local h = math.abs(spHead.Y - sp.Y)
                        local w = h * 0.52
                        local box = poolSquare()
                        if box then
                            box.Visible = true
                            box.Filled = false
                            box.Color = roleColor(role)
                            box.Thickness = 1
                            box.Size = Vector2.new(w, math.max(h, 6))
                            box.Position = Vector2.new(sp.X - w / 2, math.min(sp.Y, spHead.Y))
                        end

                        if S.lblHealth and e.hum then
                            local hp = math.clamp(e.hum.Health / math.max(e.hum.MaxHealth, 1), 0, 1)
                            local bh = math.max(h, 6)
                            local back = poolSquare()
                            if back then
                                back.Visible = true
                                back.Filled = true
                                back.Color = Color3.fromHex("#12100e")
                                back.Size = Vector2.new(3, bh)
                                back.Position = Vector2.new(sp.X - w / 2 - 5, math.min(sp.Y, spHead.Y))
                            end
                            local fill = poolSquare()
                            if fill then
                                fill.Visible = true
                                fill.Filled = true
                                fill.Color = Color3.fromHex("#4BE04B")
                                fill.Size = Vector2.new(3, math.max(bh * hp, 1))
                                fill.Position = Vector2.new(sp.X - w / 2 - 5, math.min(sp.Y, spHead.Y) + (bh - bh * hp))
                            end
                        end

                        local nameY = math.min(sp.Y, spHead.Y) - 6
                        local value = 0
                        if e.plr and richCache[e.plr] then value = richCache[e.plr].v end
                        local isRich = S.richYellow and value >= S.richVal
                        local isTop = S.rainbow and e.plr and e.plr == richest
                        local nmColor = roleColor(role)
                        if isRich then nmColor = COL.rich end
                        if isTop then
                            nmColor = Color3.fromHSV((t * 0.6) % 1, 1, 1)
                        end

                        local nm = e.plr and e.plr.DisplayName or (e.char:GetAttribute("DisplayName") or e.char.Name)
                        if S.hideNames and e.plr and hubSet[e.plr.UserId] then nm = "???" end

                        if S.lblName then
                            local txt = poolText()
                            if txt then
                                txt.Visible = true
                                txt.Text = nm
                                txt.Color = nmColor
                                txt.Size = baseSize
                                txt.Position = Vector2.new(sp.X, nameY)
                            end
                            nameY = nameY - baseSize - 2
                        end

                        if S.lblRole and role then
                            local txt = poolText()
                            if txt then
                                txt.Visible = true
                                txt.Text = role
                                txt.Color = roleColor(role)
                                txt.Size = baseSize - 2
                                txt.Position = Vector2.new(sp.X, nameY)
                            end
                            nameY = nameY - baseSize - 1
                        end

                        if S.lblDist then
                            local txt = poolText()
                            if txt then
                                txt.Visible = true
                                txt.Text = string.format("%dm", math.floor(dist))
                                txt.Color = Color3.fromHex("#E8E8E8")
                                txt.Size = baseSize - 2
                                txt.Position = Vector2.new(sp.X, math.min(sp.Y, spHead.Y) + math.max(h, 6) + 2)
                            end
                        end

                        if S.lblGun and e.plr then
                            local gid, gv = bestGun(e.plr)
                            if gid then
                                local txt = poolText()
                                if txt then
                                    txt.Visible = true
                                    txt.Text = "★ " .. ((ITEMS[gid] and ITEMS[gid].name) or gid)
                                    txt.Color = Color3.fromHex("#FFB86B")
                                    txt.Size = baseSize - 3
                                    txt.Position = Vector2.new(sp.X, math.min(sp.Y, spHead.Y) + math.max(h, 6) + baseSize)
                                end
                            end
                        end

                        if S.lblVal and e.plr then
                            local txt = poolText()
                            if txt then
                                txt.Visible = true
                                txt.Text = "$" .. fmtMoney(value)
                                txt.Color = isRich and COL.rich or Color3.fromHex("#C7BFAF")
                                txt.Size = baseSize - 3
                                txt.Position = Vector2.new(sp.X, math.min(sp.Y, spHead.Y) + math.max(h, 6) + (S.lblGun and baseSize * 2 or baseSize))
                            end
                        end

                        if S.lblPink and e.plr and root then
                            local toMe = (myPos - root.Position)
                            local look = root.CFrame.LookVector
                            if toMe.Magnitude < 200 and toMe.Unit:Dot(look) > 0.985 then
                                local txt = poolText()
                                if txt then
                                    txt.Visible = true
                                    txt.Text = "LOOKING"
                                    txt.Color = Color3.fromHex("#FF6FD8")
                                    txt.Size = baseSize - 3
                                    txt.Position = Vector2.new(sp.X, nameY)
                                end
                            end
                        end

                        -- offscreen arrow
                        if S.lblArrow and not (sp.X > 0 and sp.X < vp.X and sp.Y > 0 and sp.Y < vp.Y) then
                            local dir = (sp - center)
                            if dir.Magnitude < 1 then dir = Vector2.new(0, 1) end
                            dir = dir.Unit
                            local radius = math.min(vp.X, vp.Y) * (S.arrowDist / 100)
                            local p = center + dir * radius
                            local perp = Vector2.new(-dir.Y, dir.X)
                            local sz = S.arrowSize
                            local tri = poolTri()
                            if tri then
                                tri.Visible = true
                                tri.Color = roleColor(role)
                                tri.PointA = p + dir * sz
                                tri.PointB = p - dir * (sz * 0.6) + perp * sz * 0.6
                                tri.PointC = p - dir * (sz * 0.6) - perp * sz * 0.6
                            end
                        end
                    end
                end
            end
        end
    end

    -- clean highlights for missing chars
    for c, h in pairs(highlights) do
        if not c.Parent then h:Destroy(); highlights[c] = nil end
    end
end

-- ------------------------------------------------
-- marker render
-- ------------------------------------------------
local function drawMarkers()
    local cam = workspace.CurrentCamera
    if not cam then return end
    for _, m in ipairs(markers) do
        if m.inst.Parent then
            local pos = (m.inst:IsA("Model") and m.inst:GetPivot().Position) or m.inst.Position
            if pos then
                local dist = (pos - cam.CFrame.Position).Magnitude
                if dist <= (m.maxDist or 300) then
                    local sp, on = w2s(pos)
                    if on then
                        local d = poolText()
                        if d then
                            d.Visible = true
                            d.Text = m.text
                            d.Color = m.color
                            d.Size = math.floor(13 * (S.espScale / 100))
                            d.Position = Vector2.new(sp.X, sp.Y)
                        end
                    end
                end
            end
        end
    end
end

-- ------------------------------------------------
-- heartbeat logic
-- ------------------------------------------------
track(Run.Heartbeat:Connect(function(dt)
    local now = os.clock()

    if now - lastRefresh > 0.4 then
        lastRefresh = now
        refreshChars()
        if GunFeel then
            if not shotHook then
                pcall(installSilentAim)
            elseif GunFeel.castPellet ~= shotHook then
                GunFeel.castPellet = shotHook
            end
        end
        if S.rainbow or S.richYellow then updateRich() end
    end

    if now - lastMarker > 1.0 then
        lastMarker = now
        rebuildMarkers()
    end

    -- noclip
    if S.noclip then
        local char = localChar()
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    if origCollide[p] == nil then origCollide[p] = p.CanCollide end
                    p.CanCollide = false
                end
            end
        end
    end

    -- speed
    if now - lastSpeed > 0.2 then
        lastSpeed = now
        local char, hum = localChar()
        if char and hum then
            local want = S.speed or gateActive("speedKey")
            if want then
                hum.WalkSpeed = 16 + S.extraSpeed
            end
        end
    end

    -- respawn
    if S.instantRespawn and now - lastRespawn > 1.2 then
        lastRespawn = now
        local char, hum = localChar()
        if not char or not hum or hum.Health <= 0 then
            tryRespawn()
        end
    end

    -- auto heal
    if S.autoHeal and now - lastHeal > 0.35 then
        local char, hum = localChar()
        if char and hum and hum.Health > 0 and hum.Health / math.max(hum.MaxHealth, 1) * 100 < S.healBelow then
            local idx = findInPockets(isMedicine)
            local where = "pocket"
            if not idx then idx = findInInv(isMedicine); where = "inv" end
            if idx and now - (S.lastHealAt or 0) > 4.1 then
                S.lastHealAt = now
                pcall(function() Inventory:FireServer("use", where, idx) end)
            end
        end
    end

    -- auto armor
    if S.autoArmor and now - lastArmor > 0.35 then
        local cur = LP:GetAttribute("RRArmor") or 0
        local max = LP:GetAttribute("RRArmorMax") or 0
        if max > 0 and (cur / max) * 100 < S.armorBelow then
            local idx = findInPockets(isPlate)
            local where = "pocket"
            if not idx then idx = findInInv(isPlate); where = "inv" end
            if idx and now - (S.lastArmorAt or 0) > 2.4 then
                S.lastArmorAt = now
                pcall(function() Inventory:FireServer("use", where, idx) end)
            end
        end
    end

    -- auto refill
    if S.autoRefill and now - lastRefill > 2.5 then
        lastRefill = now
        local pockets = pocketCount(LP)
        local pc = decode(LP:GetAttribute("RRPockets"))
        for i = 1, pockets do
            if not pc[i] or pc[i] == "" then
                local slot = findInInv(isMedicine) or findInInv(isPlate)
                if slot then
                    pcall(function() Inventory:FireServer("pocket", slot, i) end)
                end
                break
            end
        end
    end

    -- vehicle boosts
    if S.carBoost or S.fastReverse or S.heliBoost then
        local car, seat = currentCar()
        local root = car and (car.PrimaryPart or (seat and seat.AssemblyRootPart))
        if root and root:IsA("BasePart") then
            local v = root.AssemblyLinearVelocity
            local look = root.CFrame.LookVector
            local heli = car and CS:HasTag(car, "RRHeli")
            local vert = Vector3.new(v.X, 0, v.Z)

            if heli and S.heliBoost then
                if UIS:IsKeyDown(Enum.KeyCode.Space) then
                    root.AssemblyLinearVelocity = v + Vector3.yAxis * (dt * 160)
                elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                    root.AssemblyLinearVelocity = v - Vector3.yAxis * (dt * 120)
                elseif v.Y > 0.5 then
                    root.AssemblyLinearVelocity = Vector3.new(v.X, v.Y * 0.92, v.Z)
                end
            elseif not heli then
                if S.carBoost then
                    local cap = 270 * S.carMult
                    local throttle = UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up)
                    if throttle and vert.Magnitude < cap then
                        root.AssemblyLinearVelocity = v + look * (dt * 90 * S.carMult)
                    elseif vert.Magnitude > cap then
                        local clamped = vert.Unit * cap
                        root.AssemblyLinearVelocity = Vector3.new(clamped.X, v.Y, clamped.Z)
                    end
                end
                if S.fastReverse then
                    local back = UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down)
                    if back and vert.Magnitude < 270 * S.carMult then
                        root.AssemblyLinearVelocity = root.AssemblyLinearVelocity - look * (dt * 80)
                    end
                end
            end
        end
    end

    -- auto gate
    if S.autoGate and Bollards and now - lastGate > 0.6 then
        lastGate = now
        local char = localChar()
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            for _, b in ipairs(CS:GetTagged("RRBollards")) do
                local bp = (b:IsA("BasePart") and b.Position) or (b:IsA("Model") and b:GetPivot().Position)
                if bp and (bp - root.Position).Magnitude < 60 then
                    if (b:GetAttribute("RRBollardCooldown") or 0) - workspace:GetServerTimeNow() <= 0 then
                        pcall(function() Bollards:FireServer() end)
                        break
                    end
                end
            end
        end
    end

    -- sort key
    local sortActive = gateActive("sortKey")
    if sortActive and not sortHeld then
        sortHeld = true
        task.spawn(sortBag)
    elseif not sortActive then
        sortHeld = false
    end

    -- auto shoot
    if S.as then
        local g = GATES.asKey
        local active = (not g or not g.key) and true or gateActive("asKey")
        if active then
            local t = getTarget()
            if t and t.dist <= S.asDist then
                local role = roleOf(t.char, t.plr)
                local ok = #S.asRoles == 0
                for _, r in ipairs(S.asRoles) do
                    if r == role then ok = true break end
                end
                if ok and not LP:GetAttribute("RRMenuOpen") then
                    if not m1down then setMouseDown(true) end
                else
                    releaseMouse()
                end
            else
                releaseMouse()
            end
        else
            releaseMouse()
        end
    else
        releaseMouse()
    end

    -- panels
    if now - lastViewer > 0.6 then
        lastViewer = now
        local wantViewer = S.invViewer or gateActive("invKey")
        viewerSetVisible(wantViewer)
        if wantViewer then refreshViewer() end
        if S.collPanel and now - lastPanel > 0.9 then
            lastPanel = now
            refreshCollPanel()
        end
    end
end))

-- ------------------------------------------------
-- render (esp, camera, upside down)
-- ------------------------------------------------
local camBind
local function renderStep(dt)
    if S.freecam then
        local cam = workspace.CurrentCamera
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
            local d = UIS:GetMouseDelta()
            fcState.cf = fcState.cf * CFrame.fromEulerAnglesYXZ(-d.Y * 0.004, -d.X * 0.004, 0)
        else
            UIS.MouseBehavior = Enum.MouseBehavior.Default
        end
        local move = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + fcState.cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - fcState.cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + fcState.cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - fcState.cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.E) then move = move + Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then move = move - Vector3.yAxis end
        if move.Magnitude > 0 then
            local sp = S.fcSpeed * (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 4 or 1)
            fcState.cf = fcState.cf + move.Unit * sp * dt
        end
        cam.CFrame = fcState.cf
        cam.CameraType = Enum.CameraType.Scriptable
    elseif S.specOn and S.spectate then
        local cam = workspace.CurrentCamera
        local _, hum = getChar(S.spectate)
        if hum then
            cam.CameraSubject = hum
            cam.CameraType = Enum.CameraType.Custom
        end
    end

    if S.upside or gateActive("upsideKey") then
        local char, hum = localChar()
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local cam = workspace.CurrentCamera
                local look = cam.CFrame.LookVector
                local yaw = math.atan2(-look.X, -look.Z)
                root.CFrame = CFrame.new(root.Position - Vector3.new(0, S.sinkDepth, 0)) * CFrame.fromEulerAnglesYXZ(math.pi, yaw, 0)
            end
        end
    end

    if DRAW then
        drawPlayerEsp()
        drawMarkers()
        if fovCircle then
            local cam = workspace.CurrentCamera
            fovCircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
            fovCircle.Radius = S.saFov
            fovCircle.Visible = S.saCircle
        end
        flushPools()
    end
end

camBind = Run:BindToRenderStep("PK_RENDER", Enum.RenderPriority.Camera.Value + 2, renderStep)

--=============================================================
-- dropdown refresh (players join/leave)
--=============================================================
task.spawn(function()
    while true do
        task.wait(5)
        local opts = { "Auto (closest to crosshair)" }
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then opts[#opts + 1] = p.Name end
        end
        pcall(function() viewDrop:Refresh(opts) end)
        pcall(function()
            local s = { "None" }
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then s[#s + 1] = p.Name end
            end
            specDrop:Refresh(s)
        end)
    end
end)

--=============================================================
-- chat tag detection
--=============================================================
pcall(function()
    local ev = RS.DefaultChatSystemChatEvents.OnMessageDoneFiltering
    track(ev.OnClientEvent:Connect(function(msg)
        if type(msg) ~= "table" then return end
        local speaker = msg.FromSpeaker
        local text = msg.Message or ""
        local plr = Players:FindFirstChild(speaker)
        if plr and tostring(text):find(HUBTAG, 1, true) then
            hubSet[plr.UserId] = true
        end
    end))
end)

--=============================================================
-- unload
--=============================================================
function unload()
    -- restore camera / char
    pcall(function() setFreecam(false) end)
    pcall(function() setUpside(false) end)
    pcall(function() restoreCollide() end)
    pcall(function() releaseMouse() end)
    pcall(function() applyFpsBoost() end)

    -- restore gun modules
    if GunFeel then
        for k, fn in pairs(gfOrig) do pcall(function() GunFeel[k] = fn end) end
        for k in pairs(gfOrig) do gfOrig[k] = nil end
    end
    shotHook = nil
    if WeaponCfg then
        for key, base in pairs(cfgBase) do
            local v = WeaponCfg[key]
            if type(v) == "table" then
                if v.rr then v.rr.cd = base.cd end
                if base.mode then v.mode = base.mode end
                if base.reload then v.reloadTime = base.reload end
            end
        end
    end

    -- unhook
    if HOOKOLD and hookmetamethod then
        pcall(function() hookmetamethod(game, "__namecall", HOOKOLD) end)
        HOOKOLD = nil
    end

    pcall(function() Run:UnbindFromRenderStep("PK_RENDER") end)

    for i = #CONN, 1, -1 do
        pcall(function() CONN[i]:Disconnect() end)
        CONN[i] = nil
    end

    for _, list in ipairs({ txtPool, sqPool, linePool, triPool }) do
        for _, d in ipairs(list) do pcall(function() d:Remove() end) end
    end
    if fovCircle then pcall(function() fovCircle:Remove() end) end
    for c, h in pairs(highlights) do pcall(function() h:Destroy() end) end

    if mobileGui then mobileGui:Destroy() end
    if viewerGui then viewerGui:Destroy() end
    if collGui then collGui:Destroy() end

    pcall(function() if Rayfield and Rayfield.Destroy then Rayfield:Destroy() end end)
    pcall(function() if window and window.Destroy then window:Destroy() end end)
    pcall(function() local g = findRfGui(); if g then g:Destroy() end end)
end

--=============================================================
-- startup
--=============================================================
if window then
    pcall(function()
        window:Notify({
            title = "ROB RUSH",
            content = "PRO-KILO " .. VERSION .. " loaded. RightControl toggles the UI.",
            duration = 6,
        })
    end)
end

if S.autoClose then
    task.delay(1, function() setUiVisible(false) end)
end

