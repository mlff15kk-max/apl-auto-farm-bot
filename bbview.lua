--[[
    APL BLACKBOX VIEWER v2 — warna per jenis baris + umur dari heartbeat.
    Jalankan kapan aja (bot jalan atau habis restart) buat lihat jejak.
    R = refresh ulang log, X = tutup panel.
]]
local LP = game:GetService("Players").LocalPlayer
local PG = LP:FindFirstChildOfClass("PlayerGui")

-- bersihkan viewer lama biar nggak numpuk
pcall(function()
    local old = PG:FindFirstChild("APL_BBVIEW")
    if old then old:Destroy() end
end)

local okp, sg, headL, contL, btnR, btnX = pcall(function()
    local sg = Instance.new("ScreenGui")
    sg.Name = "APL_BBVIEW"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999
    sg.Parent = PG

    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(410, 450)
    f.AnchorPoint = Vector2.new(0.5, 0)
    f.Position = UDim2.new(0.5, 0, 0, 4)
    f.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    f.BorderSizePixel = 0
    f.Parent = sg
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(255, 80, 80)
    st.Thickness = 2
    st.Parent = f

    local headL = Instance.new("TextLabel")
    headL.Size = UDim2.new(1, -76, 0, 34)
    headL.Position = UDim2.fromOffset(8, 5)
    headL.BackgroundTransparency = 1
    headL.TextColor3 = Color3.fromRGB(134, 239, 172)
    headL.TextSize = 10
    headL.TextXAlignment = Enum.TextXAlignment.Left
    headL.TextYAlignment = Enum.TextYAlignment.Top
    headL.TextWrapped = true
    headL.Text = "APL BLACKBOX v2 - loading..."
    headL.Parent = f

    local contL = Instance.new("TextLabel")
    contL.Size = UDim2.new(1, -16, 1, -48)
    contL.Position = UDim2.fromOffset(8, 42)
    contL.BackgroundTransparency = 1
    contL.TextSize = 9
    contL.TextXAlignment = Enum.TextXAlignment.Left
    contL.TextYAlignment = Enum.TextYAlignment.Bottom
    contL.TextWrapped = true
    contL.RichText = true
    contL.Text = ""
    contL.Parent = f

    local function mkBtn(txt, xoff, col)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(30, 26)
        b.Position = UDim2.fromOffset(xoff, 6)
        b.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        b.TextColor3 = col
        b.TextSize = 14
        b.Font = Enum.Font.GothamBold
        b.Text = txt
        b.BorderSizePixel = 0
        b.ZIndex = 5
        b.Parent = f
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        return b
    end
    local btnR = mkBtn("R", 410 - 72, Color3.fromRGB(134, 239, 172))
    local btnX = mkBtn("X", 410 - 38, Color3.fromRGB(255, 120, 120))
    return sg, headL, contL, btnR, btnX
end)

if not okp or not sg then
    warn("[BBView] GUI gagal dibangun")
    return
end

local function esc(s)
    s = tostring(s)
    s = s:gsub("&", "&amp;")
    s = s:gsub("<", "&lt;")
    s = s:gsub(">", "&gt;")
    return s
end

local function colorFor(s)
    local t = string.lower(s)
    if string.find(t, "err", 1, true) or string.find(t, "disabled", 1, true) then return "#ff6b6b" end
    if string.find(t, "-> ok", 1, true) or string.find(t, "claim cycle", 1, true) then return "#86efac" end
    if string.find(t, "skip claim", 1, true) then return "#fbbf24" end
    if string.find(t, "boot", 1, true) then return "#67e8f9" end
    if string.find(t, "hb alive", 1, true) or string.find(t, "delay", 1, true) then return "#8b95a5" end
    if string.find(t, "call ", 1, true) then return "#fde047" end
    if string.find(t, "fire ", 1, true) then return "#a5b4fc" end
    return "#d1d5db"
end

local function refresh()
    if not (isfile and readfile) then
        headL.Text = "Executor TIDAK punya readfile - blackbox nggak kebaca!"
        contL.Text = ""
        return
    end
    if not isfile("APL_blackbox.log") then
        headL.Text = "APL_blackbox.log BELUM ADA - jalankan bot dulu, tunggu restart, baru viewer ini."
        contL.Text = ""
        return
    end
    local ok, txt = pcall(function() return readfile("APL_blackbox.log") end)
    if not ok then
        headL.Text = "readfile ERR: " .. tostring(txt)
        return
    end
    local all = {}
    for ln in tostring(txt):gmatch("[^\n]+") do table.insert(all, ln) end

    -- info: boot terakhir + umur client dari heartbeat (hb alive N = N x 5 detik)
    local lastBoot = "?"
    local umur = nil
    for i = #all, 1, -1 do
        if lastBoot == "?" then
            local b = all[i]:match("BOOT (%S+)")
            if b then lastBoot = b end
        end
        if not umur then
            local n = all[i]:match("hb alive (%d+)")
            if n then umur = tonumber(n) * 5 end
        end
        if lastBoot ~= "?" and umur then break end
    end
    local head = "total: " .. #all .. " baris | boot: " .. lastBoot
    if umur then head = head .. " | umur tercatat ~" .. umur .. "s" end
    headL.Text = head

    -- render 40 baris terakhir; baris paling akhir ditandai merah
    local START = math.max(1, #all - 39)
    local parts = {}
    for i = START, #all do
        local line = all[i]
        local col = colorFor(line)
        if i == #all then
            col = "#ff6b6b"
            line = line .. "  << TERAKHIR"
        end
        table.insert(parts, "<font color=\"" .. col .. "\">" .. esc(line) .. "</font>")
    end
    pcall(function() contL.Text = table.concat(parts, "\n") end)
end

pcall(function()
    btnR.MouseButton1Click:Connect(function() refresh() end)
end)
pcall(function()
    btnX.MouseButton1Click:Connect(function() pcall(function() sg:Destroy() end) end)
end)

refresh()
