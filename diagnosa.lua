-- APL DIAGNOSA v2 - semua metode fetch + deteksi versi file
local URL = "https://cdn.jsdelivr.net/gh/mlff15kk-max/apl-auto-farm-bot@7b55a63df2f93f0c8b4bf8b22e56e2cd8046b87d/script.lua"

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
		f.Size = UDim2.fromOffset(340, 260)
		f.Position = UDim2.new(0.5, -170, 0.5, -130)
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
		t.Text = "[APL DIAGNOSA v2]\n\n" .. table.concat(report, "\n")
		t.TextColor3 = Color3.fromRGB(140, 255, 170)
		t.TextSize = 12
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Parent = f
	end)
	if not ok then warn("[DIAG2]\n" .. table.concat(report, "\n")) end
end

-- coba semua metode fetch, berhenti yang pertama berhasil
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
		log("fetch " .. name, "error: " .. tostring(res):sub(1, 80))
	end
end

try("colon", function() return game:HttpGet(URL) end)
try("cachebust", function() return game:HttpGet(URL .. "?x=" .. tostring(os.time())) end)
try("dotcall", function() return game.HttpGet(game, URL) end)

if not src then
	log("HASIL", "SEMUA FETCH GAGAL - masalah HTTP di executor")
	log("SOLUSI", "paste script langsung ke editor Delta")
	popup()
	return
end

-- deteksi versi: file fixed punya escape \n literal
local fixed = string.find(src, 'ini]\\n"', 1, true) ~= nil
log("versi file", fixed and "FIXED (baru)" or "LAMA/RUSAK (cache)")
log("30 char awal", string.sub(src, 1, 30))

local fn, cerr = loadstring(src)
if not fn then
	log("compile", "GAGAL: " .. tostring(cerr):sub(1, 120))
	popup()
	return
end
log("compile", "OK")
popup()

local okRun, runErr = pcall(fn)
if okRun then
	report[#report] = "run: SELESAI - tutup popup ini, cek panel APL Hub!"
else
	report[#report] = "run ERROR: " .. tostring(runErr):sub(1, 120)
end
popup()
