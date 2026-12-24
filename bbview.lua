--[[
    APL BLACKBOX VIEWER — baca APL_blackbox.log, tampilin di panel besar.
    Jalankan setlah restart buat lihat aksi terakhir sebelum client tumbang.
]]
local lines = {}
local label = nil
local LP = game:GetService("Players").LocalPlayer
local PG = LP:FindFirstChildOfClass("PlayerGui")

local okp = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "APL_BBVIEW"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.Parent = PG
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(400, 380)
    f.AnchorPoint = Vector2.new(0.5, 0)
    f.Position = UDim2.new(0.5, 0, 0, 4)
    f.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    f.BorderSizePixel = 0
    f.Parent = sg
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(255, 80, 80)
    st.Thickness = 2
    st.Parent = f
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -14, 1, -14)
    label.Position = UDim2.fromOffset(7, 7)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 200, 120)
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.TextWrapped = true
    label.Text = "APL BLACKBOX"
    label.Parent = f
end)
if not okp then return end

local function add(s)
    table.insert(lines, s)
    pcall(function()
        if label and label.Parent then
            label.Text = "=== BLACKBOX (bottom = terakhir) ===\n" ..
                table.concat(lines, "\n")
        end
    end)
end

if not (isfile and readfile) then
    add("Executor TIDAK punya readfile — blackbox nggak kebaca!")
    return
end
if not isfile("APL_blackbox.log") then
    add("APL_blackbox.log BELUM ADA — build 15 belum pernah jalan?")
    add("Jalankan build 15 dulu, tunggu restart, baru viewer ini.")
    return
end

local ok, txt = pcall(function() return readfile("APL_blackbox.log") end)
if not ok then
    add("readfile ERR: " .. tostring(txt))
    return
end

local all = {}
for ln in txt:gmatch("[^\n]+") do table.insert(all, ln) end
add("total baris: " .. #all)
-- tampilkan semua (viewer panel gedhe, teks di-scroll lewat truncation bawah)
local START = math.max(1, #all - 40)
for i = START, #all do
    add(all[i])
end
add("=== SELESAI — screenshot panel ini ===")
