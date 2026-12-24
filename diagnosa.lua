-- APL DIAGNOSA v3 - deteksi build + verifikasi panel APL_Hub
local URL = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@d02c6e9dc9521b1d03e44d9b84ff07f3ae28e7a2/script.lua"

local report = {}
local function log(k, v) table.insert(report, k .. ": " .. tostring(v)) end

local function popup()
	local ok = pcall(function()
		local cg = game:GetService("CoreGui")
		local old = cg:FindFirstChild("APL_DIAG")
		if old then old:Destroy() end
		local sg = Instance.new("ScreenGui")
		sg.Name = "APL_DIAG"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 99999
		sg.IgnoreGuiInset = true
		sg.Parent = cg
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(340, 300)
		f.Position = UDim2.new(0.5, -170, 0.5, -150)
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
		t.Text = "[APL DIAGNOSA v3]\n" .. table.concat(report, "\n")
		t.TextColor3 = Color3.fromRGB(140, 255, 170)
		t.TextSize = 12
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Parent = f
	end)
	if not ok then warn("[DIAG3]\n" .. table.concat(report, "\n")) end
end

-- cek apakah ScreenGui APL_Hub beneran ada di tree
local function cekPanel()
	local found = nil
	local function scan(parent, depth)
		if found or depth > 3 then return end
		local okc, kids = pcall(function() return parent:GetChildren() end)
		if not okc then return end
		for _, c in ipairs(kids) do
			if c.Name == "APL_Hub" then found = c return end
			scan(c, depth + 1)
		end
	end
	pcall(function() scan(game:GetService("CoreGui"), 0) end)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = lp and lp:FindFirstChild("PlayerGui")
		if pg then scan(pg, 0) end
	end)
	return found
end

local src = nil
local function try(name, f)
	if src then return end
	local ok, res = pcall(f)
	if ok and type(res) == "string" and #res > 100 then
		src = res
		log("fetch " .. name, "OK, " .. #res .. " char")
	elseif ok then
		log("fetch " .. name, "balasan aneh: " .. type(res))
	else
		log("fetch " .. name, "error: " .. tostring(res):sub(1, 60))
	end
end

try("colon", function() return game:HttpGet(URL) end)
try("cachebust", function() return game:HttpGet(URL .. "?x=" .. tostring(os.time())) end)

if not src then
	log("HASIL", "SEMUA FETCH GAGAL")
	log("SOLUSI", "paste script langsung ke editor Delta")
	popup()
	return
end

-- deteksi build: marker dulu, fallback ukuran file
local build = string.match(src, "build (%d+)")
local n = #src
if build then
	log("build", build .. (build == "3" and " = FIX CoreGui (benar)" or " = LAMA"))
elseif n == 47354 then
	log("build", "fix CoreGui (pra-marker) - AMAN")
elseif n == 47611 then
	log("build", "LAMA (gethui bug, panel invisible)")
else
	log("build", "tak dikenal (n=" .. n .. ")")
end
log("ukuran", n)
log("awal", (string.gsub(string.sub(src, 1, 24), "%c", "")))

local fn, cerr = loadstring(src)
if not fn then
	log("compile", "GAGAL: " .. tostring(cerr):sub(1, 100))
	popup()
	return
end

local okRun, runErr = pcall(fn)
log("run", okRun and "SELESAI" or ("ERROR: " .. tostring(runErr):sub(1, 100)))

local hub = cekPanel()
if hub then
	local en = "?"
	pcall(function() en = tostring(hub.Enabled) end)
	log("panel APL_Hub", "ADA | parent=" .. hub.Parent.Name .. " | Enabled=" .. en)
	log("KESIMPULAN", "GUI kebuat! Kalau nggak keliatan, tutup popup ini")
else
	log("panel APL_Hub", "TIDAK ADA di CoreGui/PlayerGui")
	log("KESIMPULAN", "payload gak bikin GUI atau error di tengah jalan")
end
popup()