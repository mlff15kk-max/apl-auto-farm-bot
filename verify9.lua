--[[
    APL VERIFY9 — deteksi truncation / compile / run / wipe + fallback raw
    Panel di PlayerGui (terbukti render). Semua stage sinkron.
]]

local lines = {}
local label = nil
local LP = game:GetService("Players").LocalPlayer
local PG = LP:FindFirstChildOfClass("PlayerGui")
if not PG then
    PG = Instance.new("PlayerGui")
    PG.Parent = LP
end

local okp = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "APL_VERIFY9"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.Parent = PG
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(380, 300)
    f.AnchorPoint = Vector2.new(0.5, 0)
    f.Position = UDim2.new(0.5, 0, 0, 6)
    f.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    f.BorderSizePixel = 0
    f.Parent = sg
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(255, 190, 40)
    st.Thickness = 2
    st.Parent = f
    local co = Instance.new("UICorner")
    co.CornerRadius = UDim.new(0, 10)
    co.Parent = f
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 1, -16)
    label.Position = UDim2.fromOffset(8, 8)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.TextWrapped = true
    label.Text = "APL VERIFY9"
    label.Parent = f
end)
if not okp then return end

local function repaint()
    pcall(function()
        if label and label.Parent then
            label.Text = "APL VERIFY9\n" .. table.concat(lines, "\n")
        end
    end)
end

local function add(s)
    table.insert(lines, s)
    pcall(print, "[V9] " .. s)
    repaint()
end

local SHA9 = "c761d806f5ec4f09927fcd301a5cd08807fd7aa7"
local BASE = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@" .. SHA9 .. "/"
local URL_ENC = BASE .. "script.lua"
local URL_RAW = BASE .. "script_raw.lua"

local function hubState(tag)
    local cg = game:GetService("CoreGui"):FindFirstChild("APL_Hub")
    local pg = PG:FindFirstChild("APL_Hub")
    local h = cg or pg
    if not h then
        add(tag .. "APL_Hub: TIDAK ADA")
        return false
    end
    local where = "CoreGui"
    if pg then where = "PlayerGui" end
    add(tag .. "APL_Hub: ADA | " .. where ..
        " | enabled=" .. tostring(h.Enabled) ..
        " | desc=" .. tostring(#h:GetDescendants()))
    return true
end

-- A. fetch encoded (build 9)
local okF, src = pcall(function() return game:HttpGet(URL_ENC) end)
if (not okF) or (type(src) ~= "string") then
    add("A. fetch GAGAL: " .. tostring(src))
    src = nil
else
    add("A. fetch: " .. tostring(#src) .. " char | ekor: ..." .. src:sub(-20))
end

-- B. compile loader
local fn = nil
if src and (#src > 1000) then
    local f2, cerr = loadstring(src)
    if f2 then
        fn = f2
        add("B. compile: OK")
    else
        add("B. compile ERR: " .. tostring(cerr):sub(1, 170))
    end
else
    add("B. skip (fetch jelek)")
end

-- C. run loader (error decrypt/loadstring/runtime kebuka di sini)
local ranOK = false
if fn then
    add("C. run...")
    local okR, rerr = pcall(fn)
    if okR then
        ranOK = true
        add("C. run: OK")
    else
        add("C. run ERR: " .. tostring(rerr):sub(1, 170))
    end
else
    add("C. skip")
end

task.wait(3)
local hub1 = hubState("D(+3s). ")

-- Fallback: source mentah (tanpa encode) kalau jalur encoded gagal
if (not ranOK) or (not hub1) then
    add("--- fallback script_raw ---")
    local okR2, raw = pcall(function() return game:HttpGet(URL_RAW) end)
    if okR2 and (type(raw) == "string") and (#raw > 1000) then
        add("R. fetch raw: " .. tostring(#raw) .. " char")
        local f3, c3 = loadstring(raw)
        if f3 then
            add("R. compile raw: OK")
            local ok3, e3 = pcall(f3)
            add("R. run raw: " .. (ok3 and "OK" or ("ERR " .. tostring(e3):sub(1, 150))))
        else
            add("R. compile raw ERR: " .. tostring(c3):sub(1, 150))
        end
    else
        add("R. fetch raw GAGAL: " .. tostring(raw))
    end
    task.wait(3)
    hubState("S(+3s). ")
end

-- W. deteksi wiping: masih hidup nggak setelah 15 detik?
task.wait(12)
hubState("W(+15s). ")
local tog = nil
if PG:FindFirstChild("APL_Hub") then
    for _, d in ipairs(PG.APL_Hub:GetDescendants()) do
        if d.Name == "Tog" then tog = d end
    end
end
if tog then
    add("T. Tombol ≡ ada: visible=" .. tostring(tog.Visible))
end
add("=== VERIFY9 SELESAI ===")