--[[
    APL BISECT v1 — fitur-per-fitur bisect + persistence check
    Panel di PlayerGui (DisplayOrder 999999). 6 kotak: tiap kotak nambah 1 fitur.
    Kotak yang HILANG = fitur pembunuh render.
]]

local LP = game:GetService("Players").LocalPlayer
local PG = LP:FindFirstChildOfClass("PlayerGui")
if not PG then
    PG = Instance.new("PlayerGui")
    PG.Parent = LP
end

local lines = {}
local label = nil

local function repaint()
    pcall(function()
        if label and label.Parent then
            label.Text = "APL BISECT\n" .. table.concat(lines, "\n")
        end
    end)
end

local function add(s)
    table.insert(lines, s)
    pcall(print, "[BISECT] " .. s)
    repaint()
end

-- ===== Panel hasil =====
local psg = Instance.new("ScreenGui")
psg.Name = "APL_BISECT"
psg.ResetOnSpawn = false
psg.IgnoreGuiInset = true
psg.DisplayOrder = 999999
psg.Parent = PG

local pf = Instance.new("Frame")
pf.Size = UDim2.fromOffset(366, 178)
pf.AnchorPoint = Vector2.new(0.5, 0)
pf.Position = UDim2.new(0.5, 0, 0, 6)
pf.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
pf.BorderSizePixel = 0
pf.Parent = psg
local pst = Instance.new("UIStroke")
pst.Color = Color3.fromRGB(255, 190, 40)
pst.Thickness = 2
pst.Parent = pf
local pco = Instance.new("UICorner")
pco.CornerRadius = UDim.new(0, 10)
pco.Parent = pf

label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -16, 1, -16)
label.Position = UDim2.fromOffset(8, 8)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(240, 240, 245)
label.TextSize = 11
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.TextWrapped = true
label.Text = "APL BISECT"
label.Parent = pf

-- ===== Kotak fitur =====
local function box(tag, col, xpos, ypos, opts)
    local ok, err = pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = tag
        g.ResetOnSpawn = false
        g.DisplayOrder = 999998
        g.IgnoreGuiInset = true
        if opts and opts.sib then g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end
        g.Parent = PG
        local fr = Instance.new("Frame")
        fr.Size = UDim2.fromOffset(172, 62)
        fr.Position = UDim2.fromOffset(xpos, ypos)
        fr.BackgroundColor3 = col
        fr.BorderSizePixel = 0
        if opts and opts.clip then
            fr.ClipsDescendants = true
            fr.Active = true
        end
        fr.Parent = g
        if opts and opts.pill then
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(1, 0)
            c.Parent = fr
        end
        if opts and opts.stroke then
            local s2 = Instance.new("UIStroke")
            s2.Color = Color3.fromRGB(255, 255, 255)
            s2.Thickness = 2
            s2.Parent = fr
        end
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 1, 0)
        t.BackgroundTransparency = 1
        t.Text = tag
        t.TextColor3 = Color3.new(0, 0, 0)
        t.TextSize = 12
        t.Font = Enum.Font.GothamBold
        t.Parent = fr
        if opts and opts.scroll then
            local sf = Instance.new("ScrollingFrame")
            sf.Size = UDim2.new(1, -8, 1, -8)
            sf.Position = UDim2.fromOffset(4, 4)
            sf.BackgroundTransparency = 1
            sf.CanvasSize = UDim2.new()
            sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
            sf.ScrollBarThickness = 2
            sf.Parent = fr
            local ll = Instance.new("UIListLayout")
            ll.Padding = UDim.new(0, 4)
            ll.Parent = sf
            for i2 = 1, 3 do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 16)
                row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                row.BackgroundTransparency = 0.6
                row.BorderSizePixel = 0
                row.Parent = sf
            end
        end
    end)
    add(tag .. ": " .. (ok and "built" or ("ERR " .. tostring(err))))
end

box("B1_plain", Color3.fromRGB(0, 220, 90), 8, 196, nil)
box("B2_pill", Color3.fromRGB(255, 205, 0), 186, 196, { pill = true })
box("B3_stroke", Color3.fromRGB(255, 150, 40), 8, 266, { stroke = true })
box("B4_clip", Color3.fromRGB(255, 70, 70), 186, 266, { clip = true })
box("B5_sibpill", Color3.fromRGB(190, 110, 255), 8, 336, { sib = true, pill = true })
box("B6_scroll", Color3.fromRGB(60, 200, 255), 186, 336, { scroll = true, clip = true })

-- ===== Execute payload build 8 =====
add("--- payload build 8 ---")
local SHA = "b9390a2fd4927ff22615d3f4b4e13c3bd31a58e8"
local URL = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@" .. SHA .. "/script.lua"
local okF, src = pcall(function() return game:HttpGet(URL) end)
if okF and (type(src) == "string") and (#src > 500) then
    local fn2, cerr = loadstring(src)
    if fn2 then
        local okR, rerr = pcall(fn2)
        add("run: " .. (okR and "OK" or ("ERR " .. tostring(rerr))))
    else
        add("compile ERR: " .. tostring(cerr))
    end
else
    add("fetch GAGAL: " .. tostring(src))
end

-- ===== Persistence check 10 detik =====
task.wait(10)
local function chk(nm)
    local a = game:GetService("CoreGui"):FindFirstChild(nm)
    local b = PG:FindFirstChild(nm)
    local t = a or b
    if not t then return nm .. ": HILANG" end
    return nm .. ": hidup | parent=" .. t.Parent.Name ..
        " | enabled=" .. tostring(t.Enabled) .. " | desc=" .. tostring(#t:GetDescendants())
end
add(chk("APL_Hub"))
add(chk("P1_CORE"))
add(chk("P4_PLAYER_CLONE"))
add(chk("B2_pill"))
add(chk("B6_scroll"))
add("=== BACA: kotak yg hilang = fitur pembunuh ===")