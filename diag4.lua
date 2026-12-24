--[[
    APL DIAG v4 — stage-by-stage test (build 4)
    Hasil muncul di panel CORE (tengah) + panel PLAYER (bawah) + console.
]]

local lines = {}
local labels = {}
local sgs = {}

if getgenv and getgenv().APL_DIAG_PANELS then
    for _, old in ipairs(getgenv().APL_DIAG_PANELS) do
        pcall(function() old:Destroy() end)
    end
end

local function repaint()
    local txt = "APL DIAG v4\n" .. table.concat(lines, "\n")
    for _, t in pairs(labels) do
        pcall(function() if t and t.Parent then t.Text = txt end end)
    end
end

local function add(s)
    table.insert(lines, s)
    pcall(print, "[DIAG] " .. s)
    repaint()
end

local function mkPanel(tagName, parent, col, pos, anchor)
    local ok, t = pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "APL_DIAG_" .. tagName
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 9998
        sg.Parent = parent
        table.insert(sgs, sg)
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(344, 316)
        f.AnchorPoint = anchor
        f.Position = pos
        f.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
        f.BorderSizePixel = 0
        f.Parent = sg
        local st = Instance.new("UIStroke")
        st.Color = col
        st.Thickness = 2
        st.Parent = f
        local co = Instance.new("UICorner")
        co.CornerRadius = UDim.new(0, 10)
        co.Parent = f
        local lb = Instance.new("TextLabel")
        lb.Size = UDim2.new(1, -16, 1, -16)
        lb.Position = UDim2.fromOffset(8, 8)
        lb.BackgroundTransparency = 1
        lb.TextColor3 = Color3.fromRGB(235, 235, 240)
        lb.TextSize = 12
        lb.TextXAlignment = Enum.TextXAlignment.Left
        lb.TextYAlignment = Enum.TextYAlignment.Top
        lb.TextWrapped = true
        lb.Text = "[PANEL " .. tagName .. "]"
        lb.Parent = f
        return lb
    end)
    if ok then table.insert(labels, t) end
    return ok
end

if getgenv then getgenv().APL_DIAG_PANELS = sgs end

-- ===== Stage 0: panel render proof =====
local LP = game:GetService("Players").LocalPlayer
local cgOK = mkPanel("CORE", game:GetService("CoreGui"), Color3.fromRGB(0, 210, 90),
    UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

local pg = nil
if LP then
    pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then
        pg = Instance.new("PlayerGui")
        pg.Parent = LP
    end
end
local pgOK = false
if pg then
    pgOK = mkPanel("PLAYER", pg, Color3.fromRGB(80, 160, 255),
        UDim2.fromScale(0.5, 0.99), Vector2.new(0.5, 1))
end

add("0. Panel CoreGui: " .. (cgOK and "built" or "GAGAL") ..
    " | PlayerGui: " .. (pgOK and "built" or (pg and "GAGAL" or "no PlayerGui")))

local okx, exname = pcall(function() return identifyexecutor() end)
add("0b. Executor: " .. tostring(okx and exname or "n/a"))

-- ===== Stage 1: LocalPlayer =====
add("1. LocalPlayer: " .. (LP and ("OK (" .. tostring(LP.Name) .. ")") or "NIL — payload nyangkut di baris 29!"))

-- ===== Stage 2: fetch =====
local SHA = "7a38eab62caabbfb7180a57501b1af88e105e919"
local URL_JS = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@" .. SHA .. "/script.lua"
local URL_RAW = "https://raw.githubusercontent.com/mlff15kk-max/apl-auto-farm-bot/" .. SHA .. "/script.lua"

local function tryFetch(url, tag)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if not ok then
        add(tag .. ": HTTP GAGAL -> " .. tostring(res))
        return nil
    end
    if type(res) ~= "string" then
        add(tag .. ": bukan string (" .. type(res) .. ")")
        return nil
    end
    add(tag .. ": OK " .. tostring(#res) .. " char | awal: " .. res:sub(1, 30))
    return res
end

local src = tryFetch(URL_JS, "2a jsDelivr")
if (not src) or #src < 500 then
    local alt = tryFetch(URL_RAW, "2b raw.github")
    if alt and ((not src) or #alt > #src) then src = alt end
end

if (not src) or #src < 500 then
    add("!! KESIMPULAN: fetch gagal/konten rusak. Masalah di HTTP/hosting, BUKAN kode.")
    add("=== DIAG SELESAI ===")
    return
end

-- ===== Stage 3: compile =====
local fn, cerr = loadstring(src)
if not fn then
    add("3. COMPILE GAGAL: " .. tostring(cerr))
    add("=== DIAG SELESAI ===")
    return
end
add("3. Compile: OK")

-- ===== Stage 4: run (spawn, biar nggak blok diagnosa kalau nyangkut) =====
task.spawn(function()
    local okR, runErr = pcall(fn)
    add("4. Run payload: " .. (okR and "OK" or ("ERROR -> " .. tostring(runErr))))
    task.wait(1.5)
    local hub = game:GetService("CoreGui"):FindFirstChild("APL_Hub")
    if hub then
        add("5. APL_Hub ADA di CoreGui. Kalau keliatan = masalah RENDER CoreGui.")
    else
        add("5. APL_Hub TIDAK ADA di CoreGui = payload nggak selesai bangun GUI.")
    end
    local ah = nil
    if getgenv then ah = getgenv().APL_HUB end
    add("5b. getgenv().APL_HUB: " .. (ah and "ada (payload jalan)" or "nil"))
end)

-- ===== Stage 6: remotes =====
task.spawn(function()
    local okw, r = pcall(function()
        return game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 20)
    end)
    add("6. Remotes: " .. ((okw and r) and "KETEMU (game APL)" or "nggak ketemu 20 detik"))
    add("=== SELESAI — screenshot panel ini ===")
end)