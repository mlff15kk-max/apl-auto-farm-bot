--[[
    APL VERIFY11 — audit payload build 11 + klon badge identik
    Panel kuning = kanal bukti terbukti render. Jalankan payload di tengah script.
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
    sg.Name = "APL_VERIFY11"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.Parent = PG
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(392, 330)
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
    label.Text = "APL VERIFY11"
    label.Parent = f
end)
if not okp then return end

local function repaint()
    pcall(function()
        if label and label.Parent then
            label.Text = "APL VERIFY11\n" .. table.concat(lines, "\n")
        end
    end)
end

local function add(s)
    table.insert(lines, s)
    pcall(print, "[V11] " .. s)
    repaint()
end

-- ===== A. Run payload build 11 =====
local SHA = "6447eb49e6538b9b7674733988c38d95f81e7276"
local URL = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@" .. SHA .. "/script.lua"
local okF, src = pcall(function() return game:HttpGet(URL) end)
if okF and (type(src) == "string") and (#src > 500) then
    add("A. fetch loader: " .. #src .. " char")
    local fn, cerr = loadstring(src)
    if fn then
        add("B. compile: OK")
        local okR, rerr = pcall(fn)
        add("C. run: " .. (okR and "OK" or ("ERR " .. tostring(rerr):sub(1, 120))))
    else
        add("B. compile ERR: " .. tostring(cerr):sub(1, 140))
    end
else
    add("A. fetch GAGAL: " .. tostring(src))
end

task.wait(3)

-- ===== D. Audit instance =====
local function audit(nm)
    local pgx = PG:FindFirstChild(nm)
    local cgx = game:GetService("CoreGui"):FindFirstChild(nm)
    local t = pgx or cgx
    if not t then
        add(nm .. ": TIDAK ADA")
        return nil
    end
    add(nm .. ": ADA (" .. t.Parent.Name .. ") desc=" .. #t:GetDescendants() ..
        " enabled=" .. tostring(t.Enabled))
    return t
end

local hub = audit("APL_Hub")
local badge = audit("APL_BADGE")

if hub then
    for _, d in ipairs(hub:GetDescendants()) do
        if d:IsA("Frame") and d.Size == UDim2.fromOffset(340, 460) then
            add("Win: pos=" .. tostring(d.AbsolutePosition) ..
                " vis=" .. tostring(d.Visible) .. " clip=" .. tostring(d.ClipsDescendants))
        end
    end
end
if badge then
    for _, d in ipairs(badge:GetDescendants()) do
        if d:IsA("TextButton") then
            add("BadgePill: pos=" .. tostring(d.AbsolutePosition) ..
                " size=" .. tostring(d.AbsoluteSize) .. " vis=" .. tostring(d.Visible))
        end
    end
end

-- ===== E. Klon badge identik (uji render Side-by-side) =====
local cloneOK = pcall(function()
    local g = Instance.new("ScreenGui")
    g.Name = "APL_BADGE_CLONE"
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 99998
    g.Parent = PG
    local b = Instance.new("TextButton")
    b.Text = "KLOn OK"
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(10, 10, 14)
    b.BackgroundColor3 = Color3.fromRGB(120, 230, 150)
    b.Size = UDim2.fromOffset(96, 34)
    b.Position = UDim2.new(1, -110, 1, -90)
    b.AutoButtonColor = false
    b.Parent = g
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = b
end)
add("E. klon badge: " .. (cloneOK and "dibuat" or "ERR"))

-- ===== F. persistence +12s =====
task.wait(12)
local h2 = PG:FindFirstChild("APL_Hub")
local b2 = PG:FindFirstChild("APL_BADGE")
add("F(+12s) Hub: " .. (h2 and "hidup" or "HILANG"))
add("F(+12s) Badge: " .. (b2 and "hidup" or "HILANG"))

-- daftar isi PlayerGui (deteksi wiping massal)
local names = {}
for _, c in ipairs(PG:GetChildren()) do
    table.insert(names, c.Name)
end
add("G. PlayerGui: " .. table.concat(names, ", "):sub(1, 160))
add("=== VERIFY11 SELESAI — screenshot ini ===")