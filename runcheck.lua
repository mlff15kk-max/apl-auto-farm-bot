--[[
    APL RUNCHECK v1 — sinkron penuh (tanpa task.spawn)
    Jawab final: run payload, instance APL_Hub, live-test pindah PlayerGui.
]]

local lines = {}
local label = nil

local function repaint()
    pcall(function()
        if label and label.Parent then
            label.Text = "APL RUNCHECK\n" .. table.concat(lines, "\n")
        end
    end)
end

local function add(s)
    table.insert(lines, s)
    pcall(print, "[RC] " .. s)
    repaint()
end

local LP = game:GetService("Players").LocalPlayer

local okp = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "APL_RUNCHECK"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 9997
    sg.Parent = game:GetService("CoreGui")
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(360, 250)
    f.AnchorPoint = Vector2.new(0.5, 0)
    f.Position = UDim2.new(0.5, 0, 0, 8)
    f.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    f.BorderSizePixel = 0
    f.Parent = sg
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(255, 190, 40)
    st.Thickness = 2
    st.Parent = f
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 1, -16)
    label.Position = UDim2.fromOffset(8, 8)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.TextWrapped = true
    label.Parent = f
end)
if not okp then return end

-- 1-2. fetch (sinkron)
local SHA = "7a38eab62caabbfb7180a57501b1af88e105e919"
local URL = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@" .. SHA .. "/script.lua"
local okF, src = pcall(function() return game:HttpGet(URL) end)
if not okF or type(src) ~= "string" or #src < 500 then
    add("FETCH GAGAL: " .. tostring(src))
    return
end
add("1. Fetch OK: " .. tostring(#src) .. " char")

-- 3. compile (sinkron)
local fn, cerr = loadstring(src)
if not fn then
    add("2. COMPILE GAGAL: " .. tostring(cerr))
    return
end
add("2. Compile OK")

-- 4. run SINKRON (kalau nyangkut, panel berhenti di baris ini = hang)
add("3. Run payload (sinkron)...")
local okR, runErr = pcall(fn)
add("4. Run: " .. (okR and "OK" or ("ERROR -> " .. tostring(runErr))))

-- 5. inspeksi instance
task.wait(2)
local cg = game:GetService("CoreGui"):FindFirstChild("APL_Hub")
if cg then
    add("5. APL_Hub ADA di CoreGui | Enabled: " .. tostring(cg.Enabled) ..
        " | descendant: " .. tostring(#cg:GetDescendants()))
else
    add("5. APL_Hub TIDAK ADA di CoreGui")
end
local ah = nil
if getgenv then ah = getgenv().APL_HUB end
add("6. getgenv().APL_HUB: " .. (ah and "ada" or "nil"))

-- 7. LIVE-TEST: kalau hub ada tapi user buta CoreGui -> pindah ke PlayerGui
if cg then
    add("7. Hub belum keliatan? tunggu 3 detik...")
    task.wait(3)
    local pg = LP and LP:FindFirstChildOfClass("PlayerGui")
    if pg then
        cg.Parent = pg
        add("8. Hub DIPINDAHKAN ke PlayerGui. KELIATAN sekarang?")
    else
        add("8. PlayerGui nggak ketemu, hub tetap di CoreGui")
    end
end

-- 9. remotes
local okw, r = pcall(function()
    return game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 15)
end)
add("9. Remotes: " .. ((okw and r) and "KETEMU" or "nggak ketemu 15s"))
add("=== RUNCHECK SELESAI ===")