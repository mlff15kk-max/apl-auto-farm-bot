-- APL DIAGNOSTIC - cek tiap tahap: fetch / compile / run
local URL = "https://raw.githubusercontent.com/mlff15kk-max/apl-auto-farm-bot/main/script.lua"

local report = {}
local function log(k, v) table.insert(report, k .. ": " .. tostring(v)) end

local function popup()
	local ok = pcall(function()
		local sg = Instance.new("ScreenGui")
		sg.Name = "APL_DIAG"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 99999
		sg.IgnoreGuiInset = true
		sg.Parent = game:GetService("CoreGui")
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(330, 240)
		f.Position = UDim2.new(0.5, -165, 0.5, -120)
		f.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
		f.BorderSizePixel = 0
		f.Active = true
		f.Draggable = true
		f.Parent = sg
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -16, 1, -16)
		t.Position = UDim2.fromOffset(8, 8)
		t.BackgroundTransparency = 1
		t.Text = "[APL DIAGNOSA]\n\n" .. table.concat(report, "\n")
		t.TextColor3 = Color3.fromRGB(140, 255, 170)
		t.TextSize = 12
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Parent = f
	end)
	if not ok then warn("[DIAG] popup gagal, lihat console:\n" .. table.concat(report, "\n")) end
end

-- TAHAP 1: executor dasar
log("1. loadstring", type(loadstring))
log("1. game:HttpGet", type(game.HttpGet))

-- TAHAP 2: fetch script utama (coba banyak metode)
local src = nil
if type(game.HttpGet) == "function" then
	local ok, res = pcall(function() return game:HttpGet(URL) end)
	log("2. HttpGet ok", ok)
	if ok and type(res) == "string" then src = res end
elseif type(game.HttpGet) == "table" then
	local ok, res = pcall(function() return game.HttpGet(URL) end)
	log("2. HttpGet(fn) ok", ok)
	if ok and type(res) == "string" then src = res end
end
if src == nil and type(http_request) == "function" then
	local ok, res = pcall(function() return http_request({ Url = URL, Method = "GET" }).Body end)
	log("2. http_request ok", ok)
	if ok and type(res) == "string" then src = res end
end
if src then
	log("2. panjang fetch", #src)
	log("2. 30 char pertama", string.sub(src, 1, 30))
else
	log("2. FETCH GAGAL total", "semua metode kosong/nil")
	popup()
	return
end

-- TAHAP 3: compile loader
local fn, cerr = loadstring(src)
log("3. compile loader", fn and "OK" or ("GAGAL: " .. tostring(cerr)))
if not fn then popup() return end

-- TAHAP 4: jalankan loader (tidak di-pcall biar error aslinya keliatan)
log("4. run loader...", "menjalankan")
popup()
local okRun, runErr = pcall(fn)
report[#report] = "4. run loader: " .. (okRun and "SELESAI" or ("ERROR: " .. tostring(runErr)))
popup()
