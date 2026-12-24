--[[
    ═══════════════════════════════════════════════════
    APL AUTO FARM HUB — GUI Control Panel (v2)
    Game   : Anime Pixel Legends (Roblox)
    Executor: Delta (Android) / kompatibel PC
    ───────────────────────────────────────────────────
    • GUI gelap glassmorphism, drag, minimize, ≡ button mobile
    • Toggle ON/OFF per fitur + input BannerId/MealId/Speed
    • Setting AUTO-SAVE ke file JSON (APL_Bot_Settings.json)
    • Otomasi HYBRID:
        - Remote game (ReplicatedStorage.Remotes): Claim, Story,
          Setting auto/speed/storyAuto, Roll (summon), Ramen,
          Raid, Rush, WorldBoss, Arena, Guild, Afk
        - UI tap fallback (VirtualInputManager + firetouchinterest)
          kalau remote tidak tersedia / konfigurasi kosong
    • Toast notification + status bar (taps/restart/claim/summon)
    ═══════════════════════════════════════════════════
]]

-- ================= SERVICES =================
local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")
local TS      = game:GetService("TweenService")
local Http    = game:GetService("HttpService")
local RS      = game:GetService("ReplicatedStorage")
local VUser   = game:GetService("VirtualUser")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer
while not LP do task.wait() end

-- ================= HUB STATE =================
local H = { alive = true, conns = {}, insts = {} }
getgenv().APL_HUB = H

function H.Unload()
    H.alive = false
    for _, c in ipairs(H.conns) do pcall(c.Disconnect, c) end
 for _, i in ipairs(H.insts) do pcall(i.Destroy, i) end
    getgenv().APL_HUB = nil
    print("[APL Hub] Unloaded.")
end

-- ================= SETTINGS (auto-save) =================
local CFG_FILE = "APL_Bot_Settings.json"
local S = {
    -- FARM
    AutoInfinite = true,    -- fire Setting "auto" (auto-special tiap wave)
    AutoStory    = true,    -- fire Setting "storyAuto" (auto-repeat story)
    RetryWipe    = true,    -- UI fallback: klik RETRY / BACK TO WAVE saat wipe
    ClaimAll     = true,    -- Claim remote + UI fallback
    FastSpeed    = false,   -- fire Setting "speed" dengan SpeedValue
    SpeedValue   = "2",     -- nilai speed (sesuai tombol di game)
    LoopDelay    = 1.5,
    -- SUMMON
    AutoSummon   = false,   -- OFF dulu biar gems aman
    BannerId     = "",      -- id banner (kosong = fallback UI: banner LIMITED)
    SummonBatch  = 10,      -- 1 / 10 / 50
    SummonDelay  = 60,
    -- FOOD (Kitchen/Ramen)
    AutoRamen    = false,
    MealId       = "",      -- id makanan (kosong = fallback UI: KITCHEN)
    RamenDelay   = 180,
    -- GUILD
    AutoGuild    = false,   -- checkin + claim + bossclaim
    -- BOSS & RAID
    AutoRaid       = false, -- Raid create+start (auto pick boss terkuat < power)
    RaidBoss       = "",    -- key boss raid (kosong = auto pick)
    RaidDelay      = 300,
    AutoWorldBoss  = false, -- WorldBoss fight (event boss)
    WorldBossDelay = 300,
    AutoRush       = false, -- Boss Rush start (farming gear)
    RushName       = "",    -- nama/id rush (kosong = rush pertama)
    RushDelay      = 300,
    AutoArena      = false, -- Arena find + fight lawan terlemah
    ArenaDelay     = 120,
    AutoGuildBoss  = false, -- Guild bossstart
    GuildBossDelay = 600,
    -- EXTRA
    AntiAfk      = true,    -- fire remote "Afk" + CaptureController
    Notify       = true,    -- toast notification
}

-- Load setting tersimpan
pcall(function()
    if isfile and readfile and isfile(CFG_FILE) then
        local t = Http:JSONDecode(readfile(CFG_FILE))
        for k, v in pairs(t) do
            if S[k] ~= nil and type(v) == type(S[k]) then S[k] = v end
        end
    end
end)

local function save()
    pcall(function()
        if writefile then writefile(CFG_FILE, Http:JSONEncode(S)) end
    end)
end

-- ================= REMOTE HELPERS (NON-BLOCKING: GUI langsung bangun) =================
local Remotes = nil
local RemotesFound = false
task.spawn(function()
    local okw, r = pcall(function() return RS:WaitForChild("Remotes", 30) end)
    Remotes = (okw and r) or RS:FindFirstChild("Remotes")
    RemotesFound = Remotes ~= nil
    if RemotesFound then
        print("[APL Hub] Folder Remotes ketemu — fitur remote AKTIF")
    else
        warn("[APL Hub] 'Remotes' nggak ketemu — pastikan game-nya ANIME PIXEL LEGENDS. Fitur remote mati, fallback UI tap tetap jalan.")
    end
end)

local function call(name, ...) -- RemoteFunction → return table hasil
    if not Remotes then return nil end
    local r = Remotes:FindFirstChild(name)
    if not (r and r:IsA("RemoteFunction")) then return nil end
    local okk, res = pcall(r.InvokeServer, r, ...)
    if okk and type(res) == "table" then return res end
    return nil
end

local function fire(name, ...) -- RemoteEvent → fire & forget
    if not Remotes then return end
    local r = Remotes:FindFirstChild(name)
    if r and r:IsA("RemoteEvent") then pcall(r.FireServer, r, ...) end
end

local function ok(res) return type(res) == "table" and res.ok ~= false end

-- ================= BOSS/RAID HELPERS (logika sama kayak hub di video) =================
local function getShared(name)
    local f = RS:FindFirstChild("Shared")
    local m = f and f:FindFirstChild(name)
    if m and m:IsA("ModuleScript") then
        local okk, res = pcall(require, m)
        if okk and res ~= nil then return res end
    end
    return nil
end

local function teamPower()
    local okk, p = pcall(function() return LP:GetAttribute("Power") end)
    return (okk and tonumber(p)) or 0
end

local function doWorldBoss()
    return ok(call("WorldBoss", "fight"))
end

local function doGuildBoss()
    return ok(call("Guild", "bossstart"))
end

local function doRaid()
    local Rd = getShared("Raid")
    local di, boss = 1, nil
    if Rd then
        if S.RaidBoss ~= "" and type(Rd.Bosses) == "table" and Rd.Bosses[S.RaidBoss] then
            boss = S.RaidBoss
        elseif type(Rd.List) == "table" and #Rd.List > 0 then
            boss = Rd.List[1]
            -- smart pick: boss ber-rec tertinggi yang masih <= power team
            if type(Rd.Rec) == "function" then
                local pw = teamPower()
                local best, bestRec, weakest, weakestRec = nil, -1, nil, math.huge
                for _, key in ipairs(Rd.List) do
                    local r
                    pcall(function() r = tonumber(Rd.Rec(key, di)) end)
                    if r == nil then pcall(function() r = tonumber(Rd:Rec(key, di)) end) end
                    r = r or 0
                    if r > 0 and r <= pw and r > bestRec then best, bestRec = key, r end
                    if r > 0 and r < weakestRec then weakest, weakestRec = key, r end
                end
                if best then boss = best elseif weakest then boss = weakest end
            end
        end
    end
    if boss == nil then return false end
    local res = call("Raid", "create", di, boss)
    if ok(res) then task.wait(0.5) res = call("Raid", "start") end
    return ok(res)
end

local function doRush()
    local BR = getShared("BossRush")
    local list = (BR and BR.Rushes) or {}
    local id
    for _, r in ipairs(list) do
        if S.RushName == "" or r.name == S.RushName or tostring(r.id) == S.RushName then id = r.id end
    end
    if id == nil then id = list[1] and list[1].id end
    if id == nil then return false end
    return ok(call("Rush", "start", id))
end

local function doArena()
    local res = call("Arena", "find")
    if not (ok(res) and type(res.list) == "table") then return false end
    if (tonumber(res.left) or 1) <= 0 then return false end
    local pw = teamPower()
    local best, bp
    for _, o in ipairs(res.list) do
        local p = tonumber(o.power) or math.huge
        if p <= pw and (bp == nil or p < bp) then best, bp = o, p end
    end
    if best == nil then return false end
    return ok(call("Arena", "fight", best.userId))
end

-- ================= UI TAP HELPERS (fallback) =================
local stats = { taps = 0, restarts = 0, claims = 0, summons = 0 }
local lastAction = "starting..."

local function containsAny(text, keywords)
    text = string.lower(tostring(text or ""))
    for _, kw in ipairs(keywords) do
        if string.find(text, string.lower(kw), 1, true) then return true end
    end
    return false
end

local function tapInstance(inst)
    if not inst then return false end
    local okk
    -- 1) VirtualInputManager tap di tengah instance
    okk = pcall(function()
        local pos, size = inst.AbsolutePosition, inst.AbsoluteSize
        local x, y = pos.X + size.X / 2, pos.Y + size.Y / 2
        VIM:SendMouseMoveEvent(x, y, game)
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    -- 2) firetouchinterest fallback
    pcall(function()
        if firetouchinterest then
            firetouchinterest(inst, 0, 1)
            task.wait(0.05)
            firetouchinterest(inst, 0, 0)
        end
    end)
    -- 3) Fire signal langsung
    pcall(function() inst.MouseButton1Click:Fire() end)
    pcall(function() inst.Activated:Fire() end)
    if okk then stats.taps = stats.taps + 1 end
    return okk
end

local function findTextInstance(keywords)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local okList, list = pcall(function() return pg:GetDescendants() end)
    if not okList then return nil end
    for _, inst in ipairs(list) do
        local isButton, isLabel = false, false
        pcall(function() isButton = inst:IsA("GuiButton") end)
        pcall(function() isLabel = inst:IsA("TextLabel") end)
        local text = nil
        pcall(function() text = inst.Text end)
        if text and containsAny(text, keywords) then
            if isButton then return inst end
            if isLabel then
                local parent = inst.Parent
                local pOk = pcall(function() return parent and parent:IsA("GuiObject") end)
                if pOk and parent then return parent end
                return inst
            end
        end
    end
    return nil
end

local function clickText(keywords)
    local inst = findTextInstance(keywords)
    if inst then return tapInstance(inst) end
    return false
end

-- ================= GUI BUILD =================
-- Delta: gethui() bisa balik container yg nggak ke-render (GUI senyap).
-- CoreGui terbukti render di semua executor -> pakai langsung.
local HUI = game:GetService("CoreGui")

local ACCENT   = Color3.fromRGB(88, 101, 242)   -- blurple
local BG       = Color3.fromRGB(22, 22, 27)
local CARD     = Color3.fromRGB(31, 31, 39)
local STROKE   = Color3.fromRGB(58, 58, 70)
local TEXT     = Color3.fromRGB(235, 235, 240)
local MUTED    = Color3.fromRGB(150, 150, 165)

local function new(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props or {}) do i[k] = v end
    if parent then i.Parent = parent end
    H.insts[#H.insts + 1] = i
    return i
end
local function corner(p, r) new("UICorner", { CornerRadius = (r == "pill") and UDim.new(1, 0) or UDim.new(0, r or 8) }, p) end
local function stroke(p, c, t) new("UIStroke", { Color = c or STROKE, Thickness = 1, Transparency = t or 0.25 }, p) end
local function tween(i, t, props)
    local tw = TS:Create(i, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function conn(sig, f)
    local c = sig:Connect(function(...) pcall(f, ...) end)
    H.conns[#H.conns + 1] = c
    return c
end

-- Bersihkan instance build lama biar nggak numpuk
for _, nm in ipairs({ "APL_Hub", "P1_CORE", "P2_CORE_CLONE", "P3_PLAYER", "P4_PLAYER_CLONE" }) do
    pcall(function()
        local o1 = HUI:FindFirstChild(nm)
        if o1 then o1:Destroy() end
        local pgc = LP and LP:FindFirstChildOfClass("PlayerGui")
        if pgc then
            local o2 = pgc:FindFirstChild(nm)
            if o2 then o2:Destroy() end
        end
    end)
end

-- Hub pindah ke PlayerGui (CoreGui cuma jadi rumah probe pembanding)
local PG = LP and LP:FindFirstChildOfClass("PlayerGui")
if not PG then
    PG = Instance.new("PlayerGui")
    PG.Parent = LP
end
local GUI_HOME = PG or HUI

local Gui = new("ScreenGui", {
    Name = "APL_Hub", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 99999,
}, GUI_HOME)

-- Watchdog: tiap 3 detik pastikan hub masih punya container
task.spawn(function()
    while H.alive do
        task.wait(3)
        if not Gui.Parent then
            pcall(function() Gui.Parent = GUI_HOME end)
            pcall(print, "[APL] watchdog: hub re-parented")
        end
    end
end)

-- Self-healing: kalau container lepas (game/anti-cheat nyabut), kabur ke PlayerGui
Gui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        task.spawn(function()
            task.wait(0.5)
            if Gui.Parent then return end
            local pg = LP and LP:FindFirstChildOfClass("PlayerGui")
            if pg then pcall(function() Gui.Parent = pg end) end
        end)
    end
end)

-- ---------- Window ----------
local Win = new("Frame", {
    Size = UDim2.fromOffset(340, 460), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = BG,
    BorderSizePixel = 0, Active = true, ClipsDescendants = true,
}, Gui)
corner(Win, 12) stroke(Win)

-- Big invisible drag zone (render paling bawah, tombol & konten di atasnya)
local dragZone = new("Frame", {
    Size = UDim2.new(1, 0, 1, -50), BackgroundTransparency = 1,
    ZIndex = 1, Active = true,
}, Win)

-- Title bar
local Top = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, ZIndex = 2 }, Win)
new("TextLabel", {
    Text = "APL Auto Farm Hub", Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = TEXT, BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -110, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, Top)

-- Window buttons: minimize (–) & hide (×) — pojok kanan atas, target besar (40px)
local minimized = false
local FULL_SIZE = UDim2.fromOffset(340, 460)

local btnMin = new("TextButton", {
    Text = "–", Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = MUTED,
    BackgroundColor3 = CARD, Size = UDim2.fromOffset(40, 40),
    Position = UDim2.new(1, -104, 0, 6), AutoButtonColor = false, ZIndex = 3,
}, Top)
corner(btnMin, "pill")

local btnHide = new("TextButton", {
    Text = "×", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = TEXT,
    BackgroundColor3 = CARD, Size = UDim2.fromOffset(40, 40),
    Position = UDim2.new(1, -48, 0, 6), AutoButtonColor = false, ZIndex = 3,
}, Top)
corner(btnHide, "pill")
stroke(btnHide, Color3.fromRGB(255, 90, 90), 0.35)

btnMin.MouseButton1Click:Connect(function()
    minimized = not minimized
    tween(Win, 0.25, { Size = minimized and UDim2.fromOffset(340, 42) or FULL_SIZE })
end)
btnHide.MouseButton1Click:Connect(function() Win.Visible = false end)

-- Drag (mouse + touch) via drag zone besar
do
    local dragging, dragStart, startPos
    conn(dragZone.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, Win.Position
        end
    end)
    conn(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            Win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    conn(UIS.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ---------- Mobile ≡ toggle button ----------
if UIS.TouchEnabled and not UIS.KeyboardEnabled then
    local Tog = new("TextButton", {
        Text = "≡", Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = TEXT,
        BackgroundColor3 = CARD, Size = UDim2.fromOffset(46, 46),
        Position = UDim2.new(0, 12, 1, -58), AutoButtonColor = false, ZIndex = 99,
    }, Gui)
    corner(Tog, "pill") stroke(Tog, ACCENT, 0.4)
    do
        local dragging, dragStart, startPos, moved
        conn(Tog.InputBegan, function(i)
            if i.UserInputType == Enum.UserInputType.Touch then
                dragging, moved, dragStart, startPos = true, false, i.Position, Tog.Position
            end
        end)
        conn(UIS.InputChanged, function(i)
            if dragging and i.UserInputType == Enum.UserInputType.Touch then
                local d = i.Position - dragStart
                if d.Magnitude > 6 then moved = true end
                Tog.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        conn(UIS.InputEnded, function(i)
            if i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
        Tog.MouseButton1Click:Connect(function()
            if moved then return end
            Win.Visible = not Win.Visible
        end)
    end
end

-- ---------- Keyboard toggle (PC): RightShift ----------
conn(UIS.InputBegan, function(i)
    if i.KeyCode == Enum.KeyCode.RightShift then Win.Visible = not Win.Visible end
end)

-- Anti-hilang: kalau ada yang destroy Win, bangun ulang lewat ≡
Win.DescendantAdded:Connect(function(d)
    if d.Name == "Win_Killed" then
        Win.Visible = true
    end
end)

-- ---------- Render probes (build 7): 4 kotak warna di 4 pojok ----------
-- P1: CoreGui sederhana | P2: CoreGui + clone style hub (pill+clip+sibling)
-- P3: PlayerGui sederhana | P4: PlayerGui + clone style hub
local function probe(tagName, parent, col, pos, cloneStyle)
    local sgProps = { Name = tagName, ResetOnSpawn = false, DisplayOrder = 99998, IgnoreGuiInset = true }
    if cloneStyle then sgProps.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end
    local sg = new("ScreenGui", sgProps, parent)
    local fProps = {
        Size = UDim2.fromOffset(170, 54), Position = pos,
        BackgroundColor3 = col, BorderSizePixel = 0, Active = true,
    }
    if cloneStyle then fProps.ClipsDescendants = true end
    local f = new("Frame", fProps, sg)
    if cloneStyle then corner(f, "pill") stroke(f, Color3.fromRGB(255, 255, 255), 0.2) end
    new("TextLabel", {
        Text = tagName, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        TextColor3 = Color3.new(0, 0, 0), TextSize = 13,
        Font = Enum.Font.GothamBold, ZIndex = 2,
    }, f)
    return sg
end

local pgProbe = LP and LP:FindFirstChildOfClass("PlayerGui")
probe("P1_CORE", HUI, Color3.fromRGB(0, 220, 90), UDim2.new(0, 10, 0, 80), false)
probe("P2_CORE_CLONE", HUI, Color3.fromRGB(255, 205, 0), UDim2.new(1, -180, 0, 80), true)
if pgProbe then
    probe("P3_PLAYER", pgProbe, Color3.fromRGB(70, 150, 255), UDim2.new(0, 10, 1, -130), false)
    probe("P4_PLAYER_CLONE", pgProbe, Color3.fromRGB(255, 85, 165), UDim2.new(1, -180, 1, -130), true)
end

-- ---------- Content ----------
local Content = new("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -92),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Win)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Content)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) }, Content)

local order = 0
local function nextOrder() order = order + 1 return order end

local function addSection(text)
    new("TextLabel", {
        Text = string.upper(text), Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = MUTED, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = nextOrder(),
    }, Content)
end

-- Toggle row
local function addToggle(label, key, descText)
    local h = descText and 56 or 44
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = CARD,
        BorderSizePixel = 0, LayoutOrder = nextOrder(),
    }, Content)
    corner(row, 10)
    new("TextLabel", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = TEXT,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, descText and 6 or 0),
        Size = UDim2.new(1, -70, 0, descText and 18 or h),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    if descText then
        new("TextLabel", {
            Text = descText, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = MUTED,
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 26),
            Size = UDim2.new(1, -70, 0, 24), TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
        }, row)
    end
    -- switch
    local sw = new("Frame", {
        Size = UDim2.fromOffset(40, 22), AnchorPoint = Vector2.new(1, descText and 0 or 0.5),
        Position = UDim2.new(1, -12, 0, descText and 10 or 0), BackgroundColor3 = Color3.fromRGB(55, 55, 66),
        BorderSizePixel = 0,
    }, row)
    corner(sw, "pill")
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = Color3.fromRGB(235, 235, 240),
        BorderSizePixel = 0, ZIndex = 2,
    }, sw)
    corner(knob, "pill")
    local function paint()
        local on = S[key]
        tween(sw, 0.2, { BackgroundColor3 = on and ACCENT or Color3.fromRGB(55, 55, 66) })
        tween(knob, 0.2, { Position = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
    end
    local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, row)
    hit.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        paint(); save()
        if S.Notify and toastRef then toastRef(label, S[key] and "AKTIF" or "MATI") end
    end)
    paint()
    return row
end

-- TextBox row (untuk BannerId / MealId / SpeedValue)
local function addInput(label, key, placeholder)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = CARD,
        BorderSizePixel = 0, LayoutOrder = nextOrder(),
    }, Content)
    corner(row, 10)
    new("TextLabel", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = TEXT,
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0, 90, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local box = new("TextBox", {
        Text = tostring(S[key] or ""), PlaceholderText = placeholder,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = TEXT,
        PlaceholderColor3 = MUTED, BackgroundColor3 = Color3.fromRGB(42, 42, 52),
        Position = UDim2.new(1, -118, 0.5, -13), Size = UDim2.fromOffset(106, 26),
        ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    corner(box, 8)
    box.FocusLost:Connect(function()
        S[key] = box.Text
        save()
    end)
    return row
end

-- Button row
local function addButton(text, fn, color)
    local b = new("TextButton", {
        Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundColor3 = color or ACCENT, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 36), LayoutOrder = nextOrder(),
        AutoButtonColor = false,
    }, Content)
    corner(b, 10)
    b.MouseButton1Click:Connect(function() task.spawn(fn) end)
    return b
end

-- ---------- Toasts ----------
local Toasts = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56),
    Size = UDim2.fromOffset(300, 0), BackgroundTransparency = 1,
    AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 10,
}, Gui)
new("UIListLayout", {
    Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Toasts)

local toastN = 0
function toastRef(title, text)
    if not S or not S.Notify then return end
    toastN = toastN + 1
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = -toastN, ZIndex = 10,
    }, Toasts)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = CARD, BorderSizePixel = 0, ZIndex = 11,
    }, holder)
    corner(f, 10) stroke(f, ACCENT, 0.5)
    new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
    new("TextLabel", {
        RichText = true, Text = "<b>" .. title .. "</b> — " .. text,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = TEXT,
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
    }, f)
    task.delay(3.5, function()
        tween(f, 0.3, { BackgroundTransparency = 1 })
        task.delay(0.35, function() pcall(function() holder:Destroy() end) end)
    end)
end

-- ---------- Status bar ----------
local Status = new("Frame", {
    Position = UDim2.new(0, 0, 1, -42), Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(28, 28, 34), BorderSizePixel = 0,
}, Win)
local statusText = new("TextLabel", {
    Text = "APL Hub: starting...", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = Color3.fromRGB(120, 230, 150), BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 1, -8),
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
}, Status)

-- =========================================================
--                  SUSUN MENU (KONTEN)
-- =========================================================
addSection("⚔ Farm")
addToggle("Auto Specials", "AutoInfinite", "Fire remote Setting 'auto' — skill auto tiap wave")
addToggle("Auto Story Repeat", "AutoStory", "Fire Setting 'storyAuto' — story di-repeat otomatis")
addToggle("Auto Retry Wipe", "RetryWipe", "Klik RETRY / BACK TO WAVE pas team wipe (UI fallback)")
addToggle("Auto Claim", "ClaimAll", "Claim all + daily (remote & UI fallback)")
addToggle("Fast Speed", "FastSpeed", "Pakai nilai SpeedValue di bawah")
addInput("Speed Value", "SpeedValue", "cth: 2 / 3")

addSection("🎲 Summon")
addToggle("Auto Summon", "AutoSummon", "Roll banner otomatis (isi BannerId biar presisi)")
addInput("Banner ID", "BannerId", "kosong = banner LIMITED")
addSection("🍜 Food / Kitchen")
addToggle("Auto Cook Ramen", "AutoRamen", "Cook+eat otomatis (isi MealId biar presisi)")
addInput("Meal ID", "MealId", "kosong = fallback KITCHEN")

addSection("🛡️ Guild & Anti-AFK")
addToggle("Auto Guild Claim", "AutoGuild", "checkin + claim + bossclaim tiap 10 mnt")
addToggle("Anti AFK", "AntiAfk", "Fire remote 'Afk' + CaptureController")
addToggle("Notifikasi Toast", "Notify", "Muncul popup saat aksi penting")

addSection("👹 Boss & Raid")
addToggle("Auto Raid", "AutoRaid", "Raid create+start — auto pick boss terkuat di bawah power kamu")
addInput("Raid Boss", "RaidBoss", "kosong = auto pick")
addToggle("Auto World Boss", "AutoWorldBoss", "WorldBoss fight — event boss besar (Krampus dll)")
addToggle("Auto Boss Rush", "AutoRush", "Rush start — sumber gear/farming")
addInput("Rush Name", "RushName", "kosong = rush pertama")
addToggle("Auto Arena", "AutoArena", "Cari lawan terlemah di bawah power, fight otomatis")
addToggle("Auto Guild Boss", "AutoGuildBoss", "Guild bossstart tiap 10 menit")

addSection("⚡ Aksi Cepat")
addButton("🎁 Claim Sekarang", function()
    local r = call("Claim", "all")
    call("Claim", "daily")
    call("Claim", "offline")
    call("Claim", "bonus")
    call("Claim", "group")
    stats.claims = stats.claims + 1
    lastAction = "Claim manual"
    toastRef("Claim", ok(r) and "Remote OK" or "UI fallback...")
    if not ok(r) then clickText({ "CLAIM ALL", "CLAIM", "COLLECT" }) end
end)
addButton("🎲 Summon Sekarang (x10)", function()
    if S.BannerId ~= "" then
        local r = call("Roll", S.SummonBatch, S.BannerId, nil, nil, nil)
        stats.summons = stats.summons + 1
        toastRef("Summon", ok(r) and "Remote OK" or "Remote gagal — cek BannerId")
    else
        clickText({ "SUMMON" }) task.wait(0.8)
        clickText({ "LIMITED" }) task.wait(0.6)
        if not clickText({ "X10", "x10" }) then clickText({ "SUMMON", "PULL" }) end
        task.wait(0.8) clickText({ "CONFIRM", "OK", "YES" })
        task.wait(0.6) clickText({ "CLOSE", "BACK" })
        stats.summons = stats.summons + 1
        toastRef("Summon", "UI fallback dijalankan")
    end
end, Color3.fromRGB(120, 90, 220))
addButton("🌍 World Boss Now", function()
    local done = doWorldBoss()
    lastAction = done and "World Boss joined" or "World Boss rejected/busy"
    toastRef("World Boss", done and "Joined!" or "Belum ready / sedang busy")
end, Color3.fromRGB(210, 130, 60))
addButton("🎮 Arena Now", function()
    local done = doArena()
    lastAction = done and "Arena: fighting" or "Arena: skip"
    toastRef("Arena", done and "Fight lawan terlemah dimulai" or "Fight habis / semua terlalu kuat")
end, Color3.fromRGB(70, 160, 210))
addButton("🗑️ Unload Hub", function()
    toastRef("Hub", "Unload...")
    task.wait(0.5)
    H.Unload()
end, Color3.fromRGB(200, 70, 70))

-- =========================================================
--                   BOT LOOPS
-- =========================================================

-- Loop 1: FARM (setting auto + retry wipe)
task.spawn(function()
    while H.alive do
        if S.AutoInfinite then fire("Setting", "auto", true) end
        if S.AutoStory then fire("Setting", "storyAuto", true) end
        if S.FastSpeed and S.SpeedValue ~= "" then fire("Setting", "speed", S.SpeedValue) end
        if S.RetryWipe then
            local did = clickText({ "RETRY", "TRY AGAIN", "BACK TO WAVE", "DEFEAT", "YOU DIED", "REVIVE" })
            if did then
                stats.restarts = stats.restarts + 1
                lastAction = "Restart wipe"
            end
        end
        task.wait(math.max(0.5, S.LoopDelay))
    end
end)

-- Loop 2: CLAIM (remote + UI fallback)
task.spawn(function()
    while H.alive do
        if S.ClaimAll then
            local r = call("Claim", "all")
            local d = call("Claim", "daily")
            call("Claim", "offline")
            call("Claim", "bonus")
            call("Claim", "group")
            if ok(r) or ok(d) then
                stats.claims = stats.claims + 1
                lastAction = "Claim (remote)"
            else
                local did = clickText({ "CLAIM ALL", "CLAIM", "COLLECT", "FREE", "DAILY" })
                if did then
                    stats.claims = stats.claims + 1
                    lastAction = "Claim (UI)"
                end
            end
        end
        task.wait(25)
    end
end)

-- Loop 3: SUMMON
task.spawn(function()
    while H.alive do
        if S.AutoSummon then
            if S.BannerId ~= "" then
                local r = call("Roll", S.SummonBatch, S.BannerId, nil, nil, nil)
                if ok(r) then
                    stats.summons = stats.summons + 1
                    lastAction = "Summon (remote)"
                    if S.Notify then toastRef("Summon", "Roll x" .. tostring(S.SummonBatch) .. " OK") end
                end
            else
                if clickText({ "SUMMON" }) then
                    task.wait(0.8)
                    clickText({ "LIMITED" })
                    task.wait(0.6)
                    if not clickText({ "X10", "x10" }) then clickText({ "SUMMON", "PULL" }) end
                    task.wait(0.8)
                    clickText({ "CONFIRM", "OK", "YES" })
                    task.wait(0.6)
                    clickText({ "CLOSE", "BACK" })
                    stats.summons = stats.summons + 1
                    lastAction = "Summon (UI)"
                end
            end
        end
        task.wait(math.max(10, S.SummonDelay))
    end
end)

-- Loop 4: FOOD / RAMEN
task.spawn(function()
    while H.alive do
        if S.AutoRamen then
            if S.MealId ~= "" then
                local r = call("Ramen", "cook", S.MealId, 1)
                if ok(r) then lastAction = "Cook ramen (remote)" end
                call("Ramen", "eat", S.MealId, false)
            else
                if clickText({ "KITCHEN" }) then
                    task.wait(0.8)
                    clickText({ "COOK", "CRAFT" })
                    task.wait(0.8)
                    clickText({ "CLAIM", "COLLECT", "USE" })
                    task.wait(0.4)
                    clickText({ "CLOSE", "BACK" })
                    lastAction = "Cook (UI)"
                end
            end
        end
        task.wait(math.max(30, S.RamenDelay))
    end
end)

-- Loop 5: GUILD
task.spawn(function()
    while H.alive do
        if S.AutoGuild then
            call("Guild", "checkin")
            call("Guild", "claim")
            call("Guild", "bossclaim")
            lastAction = "Guild claim"
        end
        task.wait(600)
    end
end)

-- Loop 6: RAID
task.spawn(function()
    task.wait(5)
    while H.alive do
        if S.AutoRaid then
            local done = doRaid()
            lastAction = done and "Raid started" or "Raid busy/refused"
            if S.Notify and done then toastRef("Raid", "Boss raid dimulai") end
        end
        task.wait(math.max(30, S.RaidDelay))
    end
end)

-- Loop 7: WORLD BOSS
task.spawn(function()
    task.wait(10)
    while H.alive do
        if S.AutoWorldBoss then
            local done = doWorldBoss()
            lastAction = done and "World Boss joined" or "World Boss busy"
            if S.Notify and done then toastRef("World Boss", "Joined world boss!") end
        end
        task.wait(math.max(30, S.WorldBossDelay))
    end
end)

-- Loop 8: BOSS RUSH
task.spawn(function()
    task.wait(15)
    while H.alive do
        if S.AutoRush then
            local done = doRush()
            lastAction = done and "Boss Rush started" or "Rush busy/refused"
            if S.Notify and done then toastRef("Boss Rush", "Dimulai") end
        end
        task.wait(math.max(30, S.RushDelay))
    end
end)

-- Loop 9: ARENA
task.spawn(function()
    task.wait(20)
    while H.alive do
        if S.AutoArena then
            local done = doArena()
            lastAction = done and "Arena: fight" or "Arena: skip (habis/terlalu kuat)"
        end
        task.wait(math.max(30, S.ArenaDelay))
    end
end)

-- Loop 10: GUILD BOSS
task.spawn(function()
    task.wait(25)
    while H.alive do
        if S.AutoGuildBoss then
            local done = doGuildBoss()
            lastAction = done and "Guild boss started" or "Guild boss busy"
        end
        task.wait(math.max(60, S.GuildBossDelay))
    end
end)

-- Loop 11: ANTI-AFK
task.spawn(function()
    while H.alive do
        if S.AntiAfk then
            fire("Afk") -- remote anti-afk bawaan game
            pcall(function() VUser:CaptureController() end)
        end
        task.wait(60)
    end
end)

-- Loop 12: STATUS BAR update
task.spawn(function()
    while H.alive do
        pcall(function()
            statusText.Text = string.format(
                "%s\nTaps:%d Restart:%d Claim:%d Summon:%d\nRemotes: %s",
                lastAction, stats.taps, stats.restarts, stats.claims, stats.summons,
                RemotesFound and "OK" or "TIDAK KETEU (game beda?)"
            )
        end)
        task.wait(2)
    end
end)

print("[APL Hub] GUI Control Panel aktif — RightShift (PC) / ≡ (HP) untuk show-hide.")
toastRef("APL Hub", "Bot aktif & farming loop jalan")
