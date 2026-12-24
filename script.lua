--[[
    APL AUTO FARM HUB - encrypted payload (build 12)
    Skeleton = build 4 (proven compile di Delta). HEX dipecah per part (p1..p5).
    Decrypt: XOR + hex -> loadstring.
]]
local KEY = "APL-DELTA-2026-X"
local BASE = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@50c330712590911b11fd888ad43e4df6db363a63/p"
local NP = 5

local HEX = game:HttpGet(BASE .. "1.lua")
for i = 2, NP do
    HEX = HEX .. game:HttpGet(BASE .. tostring(i) .. ".lua")
end
HEX = HEX:gsub("%s", "")

local function _unhex(h)
    return (h:gsub("%x%x", function(c)
        return string.char(tonumber(c, 16))
    end))
end

local function _xor(data, key)
    local out, kl = table.create(#data), #key
    for i = 1, #data do
        out[i] = string.char(data:byte(i) ~ key:byte((i - 1) % kl + 1))
    end
    return table.concat(out)
end

local okD, src = pcall(function()
    return _xor(_unhex(HEX), KEY)
end)
if not okD then
    warn("[APL] decrypt error: " .. tostring(src))
    return
end
local fn, cerr = loadstring(src)
if not fn then
    warn("[APL] compile error: " .. tostring(cerr))
    return
end
fn()
