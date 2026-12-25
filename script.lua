--[[
    APL AUTO FARM HUB - encrypted payload (build 14)
    HEX-only decode (XOR dibuang: operator ~ ditolak parser Delta).
]]
local BASE = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@4bc3cc847b91806cf696e2184c259de656b99715/p"
local NP = 7

local HEX = game:HttpGet(BASE .. "1.lua")
for i = 2, NP do
    HEX = HEX .. game:HttpGet(BASE .. tostring(i) .. ".lua")
end
HEX = HEX:gsub("%s", "")

local function _unhex(h)
    return (h:gsub("%x%x", function(c) return string.char(tonumber(c, 16)) end))
end

local okD, src = pcall(function() return _unhex(HEX) end)
if not okD then error("[APL] decode gagal: " .. tostring(src)) end

local fn, err = loadstring(src)
if not fn then error("[APL] loadstring gagal: " .. tostring(err)) end

local okR, runErr = pcall(fn)
if not okR then
    warn("[APL] runtime error: " .. tostring(runErr))
    pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "APL_ERROR"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 9999
        sg.Parent = game:GetService("CoreGui")
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(320, 150)
        f.Position = UDim2.new(0.5, -160, 0.5, -75)
        f.BackgroundColor3 = Color3.fromRGB(35, 12, 12)
        f.BorderSizePixel = 0
        f.Parent = sg
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -16, 1, -16)
        l.Position = UDim2.fromOffset(8, 8)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(255, 130, 130)
        l.TextSize = 13
        l.TextWrapped = true
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.Text = "[APL ERROR - screenshot ini]\n" .. tostring(runErr)
        l.Parent = f
    end)
end
