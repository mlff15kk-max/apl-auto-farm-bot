--[[
    APL AUTO FARM HUB - encrypted payload (build 10)
    HttpGet Delta kepotong ~24KB -> payload dipecah per part (p1..p4), digabung di sini.
    Decrypt: XOR + base85 -> loadstring. Edit KEY/A85/BASE = rusak.
]]
local KEY = "APL-DELTA-2026-X"
local A85 = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvw"
local BASE = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@68e546c4d18bdaca33688974a90a47b452ddf859/p"
local NPART = 4

local B85 = ""
for i = 1, NPART do
    local ok, part = pcall(function() return game:HttpGet(BASE .. tostring(i) .. ".lua") end)
    if ok and type(part) == "string" then
        B85 = B85 .. part:gsub("%s", "")
    else
        warn("[APL] part " .. tostring(i) .. " fetch GAGAL: " .. tostring(part))
    end
end
warn("[APL] parts ok | b85=" .. #B85 .. " char")

local M = {}
for i = 1, #A85 do M[A85:sub(i, i)] = i - 1 end

local function _dec85(s)
    local out, i = {}, 1
    while i <= #s do
        local nc = #s - i + 1
        if nc > 4 then nc = 4 end
        local n = 0
        for j = 0, nc - 1 do
            n = n * 85 + (M[s:sub(i + j, i + j)] or 0)
        end
        local nb = 1
        if nc == 4 then nb = 3 elseif nc == 3 then nb = 2 end
        local b = table.create(nb)
        for k = nb, 1, -1 do
            b[k] = n % 256
            n = (n - n % 256) / 256
        end
        for k = 1, nb do
            out[#out + 1] = string.char(b[k])
        end
        i = i + nc
    end
    return table.concat(out)
end

local function _xor(data, key)
    local out, kl = table.create(#data), #key
    for i = 1, #data do
        out[i] = string.char(data:byte(i) ~ key:byte((i - 1) % kl + 1))
    end
    return table.concat(out)
end

local okD, src = pcall(function() return _xor(_dec85(B85), KEY) end)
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
