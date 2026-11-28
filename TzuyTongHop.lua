--[[
============================================================
  DARKWEN × TZUY — v5.7 ULTIMATE
  • 5 tầng tự execute + Anti-Kick/AFK/Lag/Spam
  • Auto Hop Loop + Server Finder + Visited
  • 🔔 Notification + toggle reset
  • 🎛 12 Toggle (6 cơ bản + 6 nâng cao)
  • 🌐 Song ngữ Việt/Anh + Header icon
============================================================
]]

local CORE = [==[
-- ============================================================
-- LOAD GUARD
-- ============================================================
local cloneref = cloneref or function(o) return o end
local env = (getgenv and getgenv()) or _G

local __loadKey = "__TzuyDW_LastLoad_" .. tostring(game.JobId)
local __now     = os.clock()
local __last    = env[__loadKey] or 0
if (__now - __last) < 5 then return end
env[__loadKey] = __now

if env.TzuyDW_Cleanup then pcall(env.TzuyDW_Cleanup) end

-- ============================================================
-- SERVICES
-- ============================================================
local Players          = cloneref(game:GetService("Players"))
local TeleportService  = cloneref(game:GetService("TeleportService"))
local HttpService      = cloneref(game:GetService("HttpService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local CoreGui          = cloneref(game:GetService("CoreGui"))
local Lighting         = cloneref(game:GetService("Lighting"))
local VirtualUser      = cloneref(game:GetService("VirtualUser"))
local RunService       = cloneref(game:GetService("RunService"))

local LocalPlayer = Players.LocalPlayer
local loadFn      = loadstring or load
local hasFS       = (writefile ~= nil) and (readfile ~= nil) and (isfile ~= nil)
local CONFIG_PATH = "TzuyDW/Config.json"
local CORE_FILE   = "TzuyDW/Core.lua"
local AUTOEXEC_PATHS = {
    "autoexec/TzuyDWHop.lua",
    "TzuyDW/autoexec.lua",
}
local AFK_CYCLE = 600

-- ============================================================
-- EXECUTOR DETECT
-- ============================================================
local ExecutorName = "Unknown"
pcall(function()
    ExecutorName = (identifyexecutor and identifyexecutor())
        or (getexecutorname and getexecutorname())
        or (fluxus and "Fluxus") or (syn and "Synapse")
        or (Krnl and "Krnl") or "Unknown"
end)

local function FindQueueAPI()
    local g = (getgenv and getgenv()) or _G
    local cands = {
        g and g.queue_on_teleport, g and g.queueonteleport,
        rawget(_G, "queue_on_teleport"), rawget(_G, "queueonteleport"),
        syn and syn.queue_on_teleport, fluxus and fluxus.queue_on_teleport,
        Krnl and Krnl.queue_on_teleport, Codex and Codex.queue_on_teleport,
        Hydrogen and Hydrogen.queue_on_teleport,
    }
    for _, fn in ipairs(cands) do
        if type(fn) == "function" then return fn end
    end
    return nil
end

local queueFn  = FindQueueAPI()
local req      = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
local hookMM   = hookmetamethod or (syn and syn.hookmetamethod)
local getName  = getnamecallmethod or (syn and syn.getnamecallmethod)
local checkCaller = checkcaller

local caps = {
    Queue     = queueFn ~= nil,
    WriteFile = type(writefile) == "function",
    ReadFile  = type(readfile) == "function",
    HttpGet   = type(game.HttpGet) == "function",
    GetHui    = type(gethui) == "function",
    HasReq    = req ~= nil,
    CanHookMM = (hookMM and getName) ~= nil,
    HasAutoExec = hasFS and (isfolder ~= nil or makefolder ~= nil),
}

local SELF_SRC = env.TzuyDW_CoreSrc
if not SELF_SRC or #SELF_SRC < 500 then
    pcall(function()
        if debug and debug.info then
            local s = debug.info(1, "s")
            if type(s) == "string" and #s > 500 then
                SELF_SRC = s
                env.TzuyDW_CoreSrc = s
            end
        end
    end)
end

local isResume   = env.TzuyDW_Resume == true
local resumeJSON = env.TzuyDW_ResumeJSON
env.TzuyDW_Resume     = nil
env.TzuyDW_ResumeJSON = nil

-- ============================================================
-- 🌐 BẢNG DỊCH VI / EN
-- ============================================================
local TRANS = {
    vi = {
        title         = "⚡ TZUY × DARKWEN",
        headerTitle   = "DARKWEN × TZUY v5.7",
        headerSub     = "AUTO HOP • ANTI-KICK • SONG NGỮ",
        statusFmt     = "Lưu:%d | Delay:%ds | Hop:%s",
        urlPh         = "⚠ Link Raw chính script (Pastebin/GitHub Raw)...",
        inputPh       = "Dán script (chạy khi vào server mới)...",
        addBtn        = "+ Lưu Chờ Hop",
        clearBtn      = "Xóa Tất Cả",
        features      = "🎛 TÍNH NĂNG (12) — 6 cơ bản + 6 nâng cao",
        delayLabel    = "Delay (s):",
        testBtn       = "🧪 Test Queue",
        hopBtn        = "🚀 Hop",
        saveSrcBtn    = "💾 Lưu Source Local",
        autoExecBtn   = "📁 Ghi AutoExec File",
        runQueueBtn   = "▶ Chạy Queue Ngay",
        bannerOk      = "🟢 Self-Reload: %s",
        bannerNo      = "🔴 KHÔNG có nguồn reload! Nhập URL hoặc bật AutoExec File",
        // Feature names
        antiKick      = "ANTI-KICK",
        antiAFK       = "Anti-AFK",
        antiLag       = "Anti-Lag",
        autoExecute   = "Auto Execute",
        autoExecFile  = "Auto-Exec File",
        autoHop       = "Auto Hop Loop",
        autoRejoin    = "Auto Rejoin",
        fullBright    = "Full Bright",
        hopNotify     = "Thông báo Hop",
        espPlayers    = "ESP Players",
        antiVoid      = "Anti Void",
        autoSave      = "Auto Save",
        // Prompt
        promptActive  = "✅ ĐANG HOẠT ĐỘNG",
        promptExec    = "🖥 ",
        promptScripts = "📦 %d script",
        promptNoReset = "🔄 KHÔNG RESET (Giữ config)",
        promptYesReset= "🔄 CÓ RESET (Xóa config + scripts)",
        promptApply   = "✔ Áp dụng & Đóng",
        promptCountdown = "⏱ Tự áp dụng sau %ds...",
        promptDoneYes = "🔄 ĐÃ RESET kịch bản về mặc định",
        promptDoneNo  = "✅ Giữ nguyên cấu hình hiện tại",
        // Toast
        toastFinding  = "🚀 Đang tìm server...",
        toastRejoin   = "🔄 Rejoin server hiện tại",
        toastHopped   = "✅ Hop → %s",
        // Diag
        diagTitle     = "🩺 CHẨN ĐOÁN",
    },
    en = {
        title         = "⚡ TZUY × DARKWEN",
        headerTitle   = "DARKWEN × TZUY v5.7",
        headerSub     = "AUTO HOP • ANTI-KICK • BILINGUAL",
        statusFmt     = "Saved:%d | Delay:%ds | Hop:%s",
        urlPh         = "⚠ Raw link to main script (Pastebin/GitHub Raw)...",
        inputPh       = "Paste script (runs when joining new server)...",
        addBtn        = "+ Save for Hop",
        clearBtn      = "Clear All",
        features      = "🎛 FEATURES (12) — 6 basic + 6 advanced",
        delayLabel    = "Delay (s):",
        testBtn       = "🧪 Test Queue",
        hopBtn        = "🚀 Hop",
        saveSrcBtn    = "💾 Save Source Local",
        autoExecBtn   = "📁 Write AutoExec File",
        runQueueBtn   = "▶ Run Queue Now",
        bannerOk      = "🟢 Self-Reload: %s",
        bannerNo      = "🔴 NO reload source! Enter URL or enable AutoExec File",
        antiKick      = "ANTI-KICK",
        antiAFK       = "Anti-AFK",
        antiLag       = "Anti-Lag",
        autoExecute   = "Auto Execute",
        autoExecFile  = "Auto-Exec File",
        autoHop       = "Auto Hop Loop",
        autoRejoin    = "Auto Rejoin",
        fullBright    = "Full Bright",
        hopNotify     = "Hop Notify",
        espPlayers    = "ESP Players",
        antiVoid      = "Anti Void",
        autoSave      = "Auto Save",
        promptActive  = "✅ ACTIVE",
        promptExec    = "🖥 ",
        promptScripts = "📦 %d scripts",
        promptNoReset = "🔄 NO RESET (Keep config)",
        promptYesReset= "🔄 RESET (Erase config + scripts)",
        promptApply   = "✔ Apply & Close",
        promptCountdown = "⏱ Auto-apply in %ds...",
        promptDoneYes = "🔄 RESET complete",
        promptDoneNo  = "✅ Configuration kept",
        toastFinding  = "🚀 Finding server...",
        toastRejoin   = "🔄 Rejoining current server",
        toastHopped   = "✅ Hopped → %s",
        diagTitle     = "🩺 DIAGNOSTICS",
    },
}

-- ============================================================
-- CONFIG (12 toggle + language)
-- ============================================================
local Config = {
    Language      = "vi",
    AntiKickTreo  = true,
    AntiAFK       = true,
    AntiLag       = false,
    AutoExecute   = true,
    AutoExecFile  = true,
    AutoHop       = false,
    AutoRejoin    = false,
    FullBright    = false,
    HopNotify     = false,
    ESPHighlight  = false,
    AntiVoid      = false,
    AutoSave      = false,
    HopDelay      = 10,
    MainScriptURL = "",
    Scripts       = {},
    Visited       = {},
}

local function T(key)
    local lang = TRANS[Config.Language] or TRANS.vi
    return lang[key] or key
end

-- ============================================================
-- HELPERS
-- ============================================================
local function DecodeSafe(s)
    if type(s) ~= "string" then return nil end
    local ok, r = pcall(HttpService.JSONDecode, HttpService, s)
    return ok and r or nil
end

local function Wrap(s)
    local n = 0
    while string.find(s, "]" .. string.rep("=", n) .. "]", 1, true) do
        n = n + 1
    end
    local eq = string.rep("=", n)
    return "[" .. eq .. "[" .. s .. "]" .. eq .. "]"
end

local function EscapeLuaString(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r")
    return s
end

-- ============================================================
-- TOAST
-- ============================================================
local function Toast(msg, color)
    local g = Instance.new("ScreenGui")
    g.Name = "TzuyDW_Toast"
    g.ResetOnSpawn = false
    pcall(function() g.Parent = (gethui and gethui()) or CoreGui end)
    if not g.Parent then return end
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 260, 0, 40)
    f.Position = UDim2.new(0.5, -130, 0, -50)
    f.BackgroundColor3 = color or Color3.fromRGB(60, 160, 100)
    f.BorderSizePixel = 0
    f.Parent = g
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -10, 1, 0); t.Position = UDim2.new(0, 5, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = msg
    t.TextColor3 = Color3.new(1, 1, 1)
    t.Font = Enum.Font.GothamBold; t.TextSize = 11
    t.TextWrapped = true
    t.Parent = f
    task.spawn(function()
        for i = 1, 20 do
            if not f.Parent then break end
            f.Position = UDim2.new(0.5, -130, 0, -50 + 100 * i / 20)
            task.wait(0.01)
        end
        task.wait(2)
        for i = 1, 15 do
            if not f.Parent then break end
            f.Position = UDim2.new(0.5, -130, 0, 50 - 110 * i / 15)
            task.wait(0.01)
        end
        if g then g:Destroy() end
    end)
end

-- ============================================================
-- LOAD CONFIG
-- ============================================================
local loaded
if isResume and resumeJSON then loaded = DecodeSafe(resumeJSON) end
if not loaded and hasFS then
    pcall(function()
        if isfile(CONFIG_PATH) then loaded = DecodeSafe(readfile(CONFIG_PATH)) end
    end)
end
if type(loaded) == "table" then
    Config.Language      = (loaded.Language == "en") and "en" or "vi"
    Config.AntiKickTreo  = (loaded.AntiKickTreo  ~= false)
    Config.AntiAFK       = (loaded.AntiAFK       ~= false)
    Config.AntiLag       = (loaded.AntiLag       == true)
    Config.AutoExecute   = (loaded.AutoExecute   ~= false)
    Config.AutoExecFile  = (loaded.AutoExecFile  ~= false)
    Config.AutoHop       = (loaded.AutoHop       == true)
    Config.AutoRejoin    = (loaded.AutoRejoin    == true)
    Config.FullBright    = (loaded.FullBright    == true)
    Config.HopNotify     = (loaded.HopNotify     == true)
    Config.ESPHighlight  = (loaded.ESPHighlight  == true)
    Config.AntiVoid      = (loaded.AntiVoid      == true)
    Config.AutoSave      = (loaded.AutoSave      == true)
    Config.HopDelay      = math.clamp(tonumber(loaded.HopDelay) or 10, 3, 600)
    Config.MainScriptURL = tostring(loaded.MainScriptURL or "")
    Config.Scripts       = type(loaded.Scripts) == "table" and loaded.Scripts or {}
    Config.Visited       = type(loaded.Visited) == "table" and loaded.Visited or {}
end

local resumeAutoHop = isResume and loaded and loaded.AutoHop == true
local ApplyReset, CleanupResetEffects

-- ============================================================
-- 🔔 STARTUP NOTIFICATION
-- ============================================================
local function ShowResetPrompt()
    local promptGui = Instance.new("ScreenGui")
    promptGui.Name = "TzuyDW_ResetPrompt"
    promptGui.ResetOnSpawn = false
    promptGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    promptGui.IgnoreGuiInset = true
    pcall(function() promptGui.Parent = (gethui and gethui()) or CoreGui end)
    if not promptGui.Parent then
        pcall(function() promptGui.Parent = LocalPlayer:WaitForChild("PlayerGui", 3) end)
    end
    if not promptGui.Parent then return end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 270, 0, 170)
    frame.Position = UDim2.new(1, 20, 1, -186)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    frame.BorderSizePixel = 0
    frame.Parent = promptGui
    local uc = Instance.new("UICorner"); uc.CornerRadius = UDim.new(0, 8); uc.Parent = frame
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(70, 130, 255); stroke.Thickness = 1.2; stroke.Parent = frame

    task.spawn(function()
        for i = 1, 18 do
            if not frame.Parent then break end
            frame.Position = UDim2.new(1, -286 + (18 - i), 1, -186)
            task.wait(0.008)
        end
        if frame.Parent then frame.Position = UDim2.new(1, -286, 1, -186) end
    end)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 26)
    header.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    header.BorderSizePixel = 0
    header.Parent = frame
    local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 8); hc.Parent = header
    local hcFix = Instance.new("Frame")
    hcFix.Size = UDim2.new(1, 0, 0, 10)
    hcFix.Position = UDim2.new(0, 0, 1, -10)
    hcFix.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    hcFix.BorderSizePixel = 0; hcFix.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -36, 1, 0); title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = T("title") .. " v5.7"
    title.TextColor3 = Color3.fromRGB(235, 240, 255)
    title.Font = Enum.Font.GothamBold; title.TextSize = 10
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(7, 7)
    dot.Position = UDim2.new(1, -18, 0.5, -3)
    dot.BackgroundColor3 = Color3.fromRGB(60, 220, 120)
    dot.BorderSizePixel = 0; dot.Parent = header
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot
    task.spawn(function()
        while dot.Parent do
            dot.BackgroundTransparency = 0
            task.wait(0.6)
            if not dot.Parent then break end
            dot.BackgroundTransparency = 0.6
            task.wait(0.6)
        end
    end)

    local statusBox = Instance.new("Frame")
    statusBox.Size = UDim2.new(1, -20, 0, 40); statusBox.Position = UDim2.new(0, 10, 0, 34)
    statusBox.BackgroundColor3 = Color3.fromRGB(30, 55, 38)
    statusBox.BorderSizePixel = 0; statusBox.Parent = frame
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 5); sc.Parent = statusBox

    local statusText = Instance.new("TextLabel")
    statusText.Size = UDim2.new(1, -14, 1, 0); statusText.Position = UDim2.new(0, 7, 0, 0)
    statusText.BackgroundTransparency = 1
    statusText.Text = T("promptActive") .. "\n" .. T("promptExec") .. tostring(ExecutorName)
        .. "  •  " .. string.format(T("promptScripts"), #Config.Scripts)
    statusText.TextColor3 = Color3.fromRGB(200, 255, 210)
    statusText.Font = Enum.Font.GothamBold; statusText.TextSize = 10
    statusText.TextXAlignment = Enum.TextXAlignment.Left
    statusText.TextYAlignment = Enum.TextYAlignment.Center
    statusText.TextWrapped = true
    statusText.Parent = statusBox

    local toggleRow = Instance.new("Frame")
    toggleRow.Size = UDim2.new(1, -20, 0, 34); toggleRow.Position = UDim2.new(0, 10, 0, 80)
    toggleRow.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    toggleRow.BorderSizePixel = 0; toggleRow.Parent = frame
    local trc = Instance.new("UICorner"); trc.CornerRadius = UDim.new(0, 5); trc.Parent = toggleRow

    local toggleLabel = Instance.new("TextLabel")
    toggleLabel.Size = UDim2.new(1, -70, 1, 0); toggleLabel.Position = UDim2.new(0, 8, 0, 0)
    toggleLabel.BackgroundTransparency = 1
    toggleLabel.Text = T("promptNoReset")
    toggleLabel.TextColor3 = Color3.fromRGB(200, 240, 200)
    toggleLabel.Font = Enum.Font.GothamBold; toggleLabel.TextSize = 10
    toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    toggleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    toggleLabel.Parent = toggleRow

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.fromOffset(52, 22); sw.Position = UDim2.new(1, -60, 0.5, -11)
    sw.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
    sw.BorderSizePixel = 0; sw.Text = ""; sw.AutoButtonColor = false
    sw.Parent = toggleRow
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(12, 0); swc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16); knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.BorderSizePixel = 0
    knob.Parent = sw
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(8, 0); kc.Parent = knob

    local willReset = false
    local function renderToggle()
        if willReset then
            sw.BackgroundColor3 = Color3.fromRGB(190, 70, 70)
            knob.Position = UDim2.new(1, -19, 0.5, -8)
            toggleLabel.Text = T("promptYesReset")
            toggleLabel.TextColor3 = Color3.fromRGB(255, 200, 200)
            stroke.Color = Color3.fromRGB(220, 90, 90)
        else
            sw.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            knob.Position = UDim2.new(0, 3, 0.5, -8)
            toggleLabel.Text = T("promptNoReset")
            toggleLabel.TextColor3 = Color3.fromRGB(200, 240, 200)
            stroke.Color = Color3.fromRGB(70, 130, 255)
        end
    end
    renderToggle()

    local done = false
    sw.MouseButton1Click:Connect(function() willReset = not willReset; renderToggle() end)

    local applyBtn = Instance.new("TextButton")
    applyBtn.Size = UDim2.new(1, -20, 0, 30); applyBtn.Position = UDim2.new(0, 10, 0, 122)
    applyBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 140)
    applyBtn.Text = T("promptApply")
    applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    applyBtn.Font = Enum.Font.GothamBold; applyBtn.TextSize = 11
    applyBtn.BorderSizePixel = 0; applyBtn.Parent = frame
    local abc = Instance.new("UICorner"); abc.CornerRadius = UDim.new(0, 5); abc.Parent = applyBtn
    applyBtn.MouseButton1Click:Connect(function() done = true end)

    local countdown = Instance.new("TextLabel")
    countdown.Size = UDim2.new(1, -20, 0, 12); countdown.Position = UDim2.new(0, 10, 1, -18)
    countdown.BackgroundTransparency = 1
    countdown.Text = string.format(T("promptCountdown"), 20)
    countdown.TextColor3 = Color3.fromRGB(160, 160, 170)
    countdown.Font = Enum.Font.Gotham; countdown.TextSize = 9
    countdown.TextXAlignment = Enum.TextXAlignment.Left
    countdown.Parent = frame

    task.spawn(function()
        local t0 = os.clock()
        while not done and (os.clock() - t0) < 20 do
            local remain = math.ceil(20 - (os.clock() - t0))
            if countdown.Parent then
                countdown.Text = string.format(T("promptCountdown"), remain)
            end
            task.wait(0.5)
        end
    end)

    local t0 = os.clock()
    while not done and (os.clock() - t0) < 20 do task.wait(0.05) end

    for i = 1, 15 do
        if frame.Parent then
            frame.Position = UDim2.new(1, -286 + i * 22, 1, -186)
        end
        task.wait(0.01)
    end
    pcall(function() promptGui:Destroy() end)

    if willReset then
        if CleanupResetEffects then pcall(CleanupResetEffects) end
        if ApplyReset then pcall(ApplyReset) end
        if env.TzuyDW_RefreshUI then pcall(env.TzuyDW_RefreshUI) end
        print("[TzuyDW] " .. T("promptDoneYes"))
    else
        print("[TzuyDW] " .. T("promptDoneNo"))
    end
end

print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("⚡ TZUY × DARKWEN v5.7 ULTIMATE đã khởi động / started")
print("🌐 Language: " .. Config.Language:upper())
print("✅ TRẠNG THÁI: ĐANG HOẠT ĐỘNG / ACTIVE")
print("🖥 Executor: " .. tostring(ExecutorName))
print("📦 Scripts đã lưu / saved: " .. #Config.Scripts)
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

-- ============================================================
-- SAVE CONFIG
-- ============================================================
local saving, queuedSave = false, false
local function SaveConfig()
    if not hasFS then return end
    if saving then queuedSave = true; return end
    saving = true
    task.spawn(function()
        repeat
            queuedSave = false
            task.wait(0.05)
            pcall(function()
                if isfolder and not isfolder("TzuyDW") then makefolder("TzuyDW") end
                writefile(CONFIG_PATH, HttpService:JSONEncode(Config))
            end)
        until not queuedSave
        saving = false
    end)
end

-- ============================================================
-- WRITE AUTO-EXEC
-- ============================================================
local function WriteAutoExec()
    if not hasFS then return false end
    if not SELF_SRC or #SELF_SRC < 500 then return false end
    if not Config.AutoExecFile then
        for _, p in ipairs(AUTOEXEC_PATHS) do
            pcall(function() if delfile and isfile(p) then delfile(p) end end)
        end
        return true
    end
    local loader = "getgenv().TzuyDW_CoreSrc=" .. Wrap(SELF_SRC)
        .. "\n;(loadstring or load)(getgenv().TzuyDW_CoreSrc)()"
    local wrote = false
    for _, path in ipairs(AUTOEXEC_PATHS) do
        local ok = pcall(function()
            local folder = path:match("^(.-)/[^/]+$")
            if folder and makefolder and isfolder then
                if not isfolder(folder) then makefolder(folder) end
            end
            writefile(path, loader)
        end)
        if ok then wrote = true end
    end
    return wrote
end

-- ============================================================
-- BUILD PAYLOAD
-- ============================================================
local function BuildResumeJSON() return HttpService:JSONEncode(Config) end

local function BuildPayload()
    local header = table.concat({
        "getgenv().TzuyDW_Resume=true",
        "getgenv().TzuyDW_ResumeJSON=" .. Wrap(BuildResumeJSON()),
    }, "\n")
    local url = tostring(Config.MainScriptURL or ""):match("^%s*(.-)%s*$")
    if url ~= "" and url:match("^https?://") then
        return header .. '\npcall(function() loadstring(game:HttpGet("' .. EscapeLuaString(url) .. '"))() end)', "url"
    end
    if hasFS and isfile(CORE_FILE) then
        local ok, content = pcall(readfile, CORE_FILE)
        if ok and type(content) == "string" and #content > 500 then
            return header .. '\npcall(function() loadstring(readfile("' .. EscapeLuaString(CORE_FILE) .. '"))() end)', "file"
        end
    end
    if SELF_SRC and #SELF_SRC > 500 then
        return header .. "\ngetgenv().TzuyDW_CoreSrc=" .. Wrap(SELF_SRC)
            .. "\n;(loadstring or load)(getgenv().TzuyDW_CoreSrc)()", "env"
    end
    return nil, nil
end

if hasFS and SELF_SRC and #SELF_SRC > 500 then
    task.spawn(function()
        pcall(function()
            if isfolder and not isfolder("TzuyDW") then makefolder("TzuyDW") end
            if not isfile or not isfile(CORE_FILE) or readfile(CORE_FILE) ~= SELF_SRC then
                writefile(CORE_FILE, SELF_SRC)
            end
        end)
    end)
end

-- ============================================================
-- QUEUE ENGINE
-- ============================================================
local lastQueueTime, QUEUE_COOLDOWN = 0, 4
local hasQueuedThisHop, lastQueueSource = false, "none"

local function QueueForNextServer(force)
    if not Config.AutoExecute or not queueFn then return false end
    if hasQueuedThisHop and not force then return true end
    local now = os.clock()
    if (now - lastQueueTime) < QUEUE_COOLDOWN then return true end
    local payload, srcType = BuildPayload()
    if not payload then lastQueueSource = "none"; return false end
    hasQueuedThisHop = true; lastQueueTime = now; lastQueueSource = srcType or "none"
    for _ = 1, 5 do
        if pcall(queueFn, payload) then
            task.delay(25, function()
                if hasQueuedThisHop and (os.clock() - lastQueueTime) >= 20 then
                    hasQueuedThisHop = false
                end
            end)
            return true
        end
        task.wait(0.1)
    end
    hasQueuedThisHop = false; lastQueueSource = "none"
    return false
end

-- ============================================================
-- VISITED
-- ============================================================
local function MarkVisited(id)
    table.insert(Config.Visited, id)
    while #Config.Visited > 300 do table.remove(Config.Visited, 1) end
end
local function IsVisited(id)
    for _, v in ipairs(Config.Visited) do if v == id then return true end end
    return false
end
pcall(MarkVisited, game.JobId)

-- ============================================================
-- HTTP / FIND SERVER
-- ============================================================
local function HttpGet(url)
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and res and res.Success and res.Body then return res.Body end
        return nil
    end
    if game.HttpGet then
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok then return body end
    end
    return nil
end

local function FetchServers(cursor)
    local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
    if cursor then url = url .. "&cursor=" .. cursor end
    local body = HttpGet(url)
    if not body then return nil end
    return DecodeSafe(body)
end

local function FindServer()
    local candidates, cursor = {}, nil
    for _ = 1, 5 do
        local data = FetchServers(cursor)
        if not data or type(data.data) ~= "table" then break end
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and type(s.playing) == "number"
                and type(s.maxPlayers) == "number"
                and s.playing < s.maxPlayers and not IsVisited(s.id) then
                table.insert(candidates, s)
            end
        end
        if #candidates >= 10 or not data.nextPageCursor then break end
        cursor = data.nextPageCursor
    end
    if #candidates == 0 then return nil end
    table.sort(candidates, function(a, b) return a.playing < b.playing end)
    return candidates[math.random(1, math.min(3, #candidates))].id
end

-- ============================================================
-- HOP ENGINE
-- ============================================================
local hopping, alive = false, true

local function HopOnce()
    if not queueFn then return false end
    local payload = BuildPayload()
    local hasAutoExec = Config.AutoExecFile and hasFS and SELF_SRC
    if not payload and not hasAutoExec then
        warn("[TzuyDW] Cannot HOP: missing reload source!")
        return false
    end
    if Config.HopNotify then Toast(T("toastFinding"), Color3.fromRGB(60, 130, 220)) end
    if Config.AutoExecFile then pcall(WriteAutoExec) end
    SaveConfig()
    local id = FindServer()
    if not id then
        if Config.HopNotify then Toast(T("toastRejoin"), Color3.fromRGB(180, 90, 220)) end
        return pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
    MarkVisited(id); SaveConfig()
    if Config.HopNotify then
        Toast(string.format(T("toastHopped"), tostring(id):sub(1, 8)), Color3.fromRGB(60, 160, 100))
    end
    return pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer) end)
end

local function HopLoop()
    while hopping and alive do
        task.wait(Config.HopDelay)
        if not hopping or not alive then break end
        local ok = HopOnce()
        task.wait(ok and 15 or 3)
    end
end

local refreshButtons, renderSwitches = nil, {}

local function StartHop()
    if hopping or not queueFn then return end
    local payload = BuildPayload()
    local hasAutoExec = Config.AutoExecFile and hasFS and SELF_SRC
    if not payload and not hasAutoExec then return end
    hopping = true; Config.AutoHop = true; SaveConfig()
    if Config.AutoExecFile then pcall(WriteAutoExec) end
    if refreshButtons then refreshButtons() end
    task.spawn(HopLoop)
end

local function StopHop()
    hopping = false; Config.AutoHop = false; SaveConfig()
    if refreshButtons then refreshButtons() end
end

-- ============================================================
-- RUN QUEUE
-- ============================================================
local function RunQueue()
    local guardKey = "__TzuyDW_QueueRan_" .. tostring(game.JobId)
    if env[guardKey] then return end
    env[guardKey] = true
    for _, item in ipairs(Config.Scripts) do
        if not alive then return end
        local code = (type(item) == "table" and item.code) or item
        if type(code) == "string" and code:match("%S") then
            local ok, fn = pcall(loadFn, code)
            if ok and type(fn) == "function" then task.spawn(function() pcall(fn) end) end
            task.wait(0.2)
        end
    end
end

local function ForceRunQueue()
    for _, item in ipairs(Config.Scripts) do
        local code = (type(item) == "table" and item.code) or item
        if type(code) == "string" and code:match("%S") then
            local ok, fn = pcall(loadFn, code)
            if ok and type(fn) == "function" then task.spawn(function() pcall(fn) end) end
            task.wait(0.2)
        end
    end
end

-- ============================================================
-- ANTI-AFK / ANTI-LAG
-- ============================================================
local function PulseAntiAFK()
    if not Config.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end

local function ApplyAntiLag()
    if not Config.AntiLag then return end
    task.spawn(function()
        pcall(function()
            if settings and settings().Rendering then
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end
        end)
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") then v.Enabled = false end
            end
        end)
    end)
end

-- ============================================================
-- ANTI-KICK
-- ============================================================
local function InstallKickGuard()
    if env.TzuyDW_KickHooked or not caps.CanHookMM then return end
    local ok = pcall(function()
        local original
        original = hookMM(game, "__namecall", function(self, ...)
            if env.TzuyDW_AntiKickOn and self == LocalPlayer then
                local method = getName()
                if method == "Kick" or method == "kick" then
                    if not (checkCaller and checkCaller()) then return nil end
                end
            end
            return original(self, ...)
        end)
    end)
    if ok then env.TzuyDW_KickHooked = true end
end
env.TzuyDW_AntiKickOn = Config.AntiKickTreo

-- ============================================================
-- HOOK TELEPORT
-- ============================================================
local function HookTeleportService()
    local function GetOriginal(fn)
        local cur = fn
        while type(cur) == "function" and cur.__TzuyDW_Wrapped do cur = cur.__TzuyDW_Original end
        return cur
    end
    for _, name in ipairs({"Teleport", "TeleportToPlaceInstance"}) do
        pcall(function()
            local current = TeleportService[name]
            if type(current) ~= "function" then return end
            local original = GetOriginal(current)
            local wrapper = function(self, ...)
                if not hasQueuedThisHop then QueueForNextServer(false) end
                return original(self, ...)
            end
            wrapper.__TzuyDW_Wrapped = true
            wrapper.__TzuyDW_Original = original
            TeleportService[name] = wrapper
        end)
    end
end

-- ============================================================
-- UI HELPERS
-- ============================================================
local connections, instances = {}, {}
local function Track(c) table.insert(connections, c); return c end
local function TrackInst(i) table.insert(instances, i); return i end
local function Cleanup()
    alive = false; hopping = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for _, i in ipairs(instances) do pcall(function() i:Destroy() end) end
    table.clear(connections); table.clear(instances)
end
env.TzuyDW_Cleanup = Cleanup

local function Make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return TrackInst(o)
end

local function Round(o, r) Make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    Track(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = target.Position
            Track(input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end))
        end
    end))
    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

local COLOR_OK, COLOR_OFF = Color3.fromRGB(60, 160, 100), Color3.fromRGB(80, 80, 92)
local COLOR_BG, COLOR_PANEL = Color3.fromRGB(24, 24, 30), Color3.fromRGB(34, 34, 42)
local COLOR_DANGER = Color3.fromRGB(190, 70, 70)
local COLOR_ON_TXT, COLOR_OFF_TXT = Color3.fromRGB(100, 255, 140), Color3.fromRGB(150, 150, 165)

-- Registry dịch
local translated = {}
local function RegLabel(obj, key, prefix, suffix)
    table.insert(translated, { obj = obj, key = key, prefix = prefix or "", suffix = suffix or "" })
end
local function ApplyLanguage()
    for _, r in ipairs(translated) do
        if r.obj and r.obj.Parent then
            r.obj.Text = r.prefix .. T(r.key) .. r.suffix
        end
    end
end

-- ══════════════════════════════════════════════════════════════
-- 6 TÍNH NĂNG NÂNG CAO
-- ══════════════════════════════════════════════════════════════
local autoRejoinConn
local function SetAutoRejoin(on)
    if autoRejoinConn then pcall(function() autoRejoinConn:Disconnect() end); autoRejoinConn = nil end
    if not on then return end
    autoRejoinConn = TeleportService.TeleportInitFailed:Connect(function(plr)
        if plr == LocalPlayer and Config.AutoRejoin then
            task.wait(2)
            pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
        end
    end)
end

local originalLighting
local function SetFullBright(on)
    pcall(function()
        if on then
            if not originalLighting then
                originalLighting = {
                    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
                    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
                    GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd,
                }
            end
            Lighting.Ambient = Color3.fromRGB(180, 180, 180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            Lighting.Brightness = 2; Lighting.ClockTime = 12
            Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
        else
            if originalLighting then
                Lighting.Ambient = originalLighting.Ambient
                Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
                Lighting.Brightness = originalLighting.Brightness
                Lighting.ClockTime = originalLighting.ClockTime
                Lighting.GlobalShadows = originalLighting.GlobalShadows
                Lighting.FogEnd = originalLighting.FogEnd
                originalLighting = nil
            end
        end
    end)
end

local function SetHopNotify(_) end

local espConns, espHighlights = {}, {}
local function SetESP(on)
    for _, c in ipairs(espConns) do pcall(function() c:Disconnect() end) end
    espConns = {}
    for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
    espHighlights = {}
    if not on then return end
    local function addESP(plr)
        if plr == LocalPlayer then return end
        local char = plr.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        if espHighlights[plr] and espHighlights[plr].Parent then return end
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(255, 60, 60)
        h.OutlineColor = Color3.fromRGB(255, 255, 255)
        h.FillTransparency = 0.5; h.Parent = char
        espHighlights[plr] = h
    end
    for _, plr in ipairs(Players:GetPlayers()) do addESP(plr) end
    table.insert(espConns, Players.PlayerAdded:Connect(function(plr)
        table.insert(espConns, plr.CharacterAdded:Connect(function()
            task.wait(0.5)
            if Config.ESPHighlight then addESP(plr) end
        end))
    end))
end

local antiVoidConn
local function SetAntiVoid(on)
    if antiVoidConn then pcall(function() antiVoidConn:Disconnect() end); antiVoidConn = nil end
    if not on then return end
    antiVoidConn = RunService.Heartbeat:Connect(function()
        if not Config.AntiVoid then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.Position.Y < -500 then
            pcall(function() hrp.CFrame = CFrame.new(0, 50, 0) end)
        end
    end)
end

local autoSaveThread
local function SetAutoSave(on)
    if autoSaveThread then pcall(function() task.cancel(autoSaveThread) end); autoSaveThread = nil end
    if not on then return end
    autoSaveThread = task.spawn(function()
        while Config.AutoSave do
            task.wait(30)
            if Config.AutoSave then SaveConfig() end
        end
    end)
end

CleanupResetEffects = function()
    pcall(function() if hopping then StopHop() end end)
    pcall(function() SetAutoRejoin(false) end)
    pcall(function() SetFullBright(false) end)
    pcall(function() SetESP(false) end)
    pcall(function() SetAntiVoid(false) end)
    pcall(function() SetAutoSave(false) end)
end

ApplyReset = function()
    Config = {
        Language = Config.Language, -- giữ ngôn ngữ
        AntiKickTreo = true, AntiAFK = true, AntiLag = false,
        AutoExecute = true, AutoExecFile = true, AutoHop = false,
        AutoRejoin = false, FullBright = false, HopNotify = false,
        ESPHighlight = false, AntiVoid = false, AutoSave = false,
        HopDelay = 10, MainScriptURL = "", Scripts = {}, Visited = {},
    }
    resumeAutoHop = false; loaded = nil
    if hasFS then
        pcall(function()
            if isfile and delfile and isfile(CONFIG_PATH) then delfile(CONFIG_PATH) end
        end)
    end
end

-- ══════════════════════════════════════════════════════════════
-- TOGGLE ROW (hỗ trợ dịch)
-- ══════════════════════════════════════════════════════════════
local function SwitchRow(parent, icon, labelKey, configKey, onChange)
    local row = Make("Frame", {
        Size = UDim2.new(0, 163, 0, 40),
        BackgroundColor3 = COLOR_PANEL,
        BorderSizePixel = 0,
    }, parent)
    Round(row, 6)

    local lbl = Make("TextLabel", {
        Size = UDim2.new(0, 91, 1, 0), Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1,
        Text = icon .. " " .. T(labelKey),
        TextColor3 = Color3.fromRGB(240, 240, 245),
        Font = Enum.Font.GothamBold, TextSize = 9,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    RegLabel(lbl, labelKey, icon .. " ")

    local stateText = Make("TextLabel", {
        Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(0, 97, 0, 0),
        BackgroundTransparency = 1, Text = "OFF",
        TextColor3 = COLOR_OFF_TXT,
        Font = Enum.Font.GothamBold, TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Center,
    }, row)

    local sw = Make("TextButton", {
        Size = UDim2.fromOffset(42, 20),
        Position = UDim2.new(0, 117, 0.5, -10),
        BackgroundColor3 = COLOR_OFF, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false,
    }, row)
    Round(sw, 10)

    local knob = Make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, sw)
    Round(knob, 8)

    local function render()
        local on = Config[configKey] == true
        sw.BackgroundColor3 = on and COLOR_OK or COLOR_OFF
        knob.Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        stateText.Text = on and "ON" or "OFF"
        stateText.TextColor3 = on and COLOR_ON_TXT or COLOR_OFF_TXT
    end

    Track(sw.Activated:Connect(function()
        Config[configKey] = not (Config[configKey] == true)
        SaveConfig()
        if onChange then onChange(Config[configKey]) end
        render()
    end))

    table.insert(renderSwitches, render)
    render()
    return row
end

-- ============================================================
-- MAIN UI
-- ============================================================
local screenGui = Make("ScreenGui", {
    Name = "TzuyDW_UI", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() screenGui.Parent = (gethui and gethui()) or CoreGui end)
if not screenGui.Parent then screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- TOP BAR
local topBar = Make("Frame", {
    Size = UDim2.new(0, 200, 0, 30), Position = UDim2.new(0.5, -100, 0, 10),
    BackgroundColor3 = Color3.fromRGB(30, 30, 38), BorderSizePixel = 0,
}, screenGui)
Round(topBar, 999)
Make("UIStroke", { Color = Color3.fromRGB(85, 130, 255), Thickness = 1.2 }, topBar)

local topBtn = Make("TextButton", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
    Text = "⚡ TZUY × DARKWEN",
    TextColor3 = Color3.fromRGB(235, 240, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, topBar)
RegLabel(topBtn, "title")

-- MAIN FRAME
local mainFrame = Make("Frame", {
    Size = UDim2.new(0, 600, 0, 660),
    Position = UDim2.new(0.5, -300, 0.5, -330),
    BackgroundColor3 = COLOR_BG,
    BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
}, screenGui)
Round(mainFrame, 8)

-- TITLE BAR
local titleBar = Make("Frame", {
    Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = COLOR_PANEL, BorderSizePixel = 0,
}, mainFrame)

local statusLabel = Make("TextLabel", {
    Size = UDim2.new(1, -160, 1, 0), Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1, Text = "TzuyDW",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)

-- Language button
local langBtn = Make("TextButton", {
    Size = UDim2.new(0, 50, 0, 24), Position = UDim2.new(1, -108, 0.5, -12),
    BackgroundColor3 = Color3.fromRGB(60, 90, 140),
    Text = (Config.Language == "vi") and "🇻🇳 VI" or "🇺🇸 EN",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 10,
}, titleBar)
Round(langBtn, 5)
Track(langBtn.MouseButton1Click:Connect(function()
    Config.Language = (Config.Language == "vi") and "en" or "vi"
    langBtn.Text = (Config.Language == "vi") and "🇻🇳 VI" or "🇺🇸 EN"
    ApplyLanguage()
    if UpdateStatus then UpdateStatus() end
    if UpdateBanner then UpdateBanner() end
    SaveConfig()
end))

local diagBtn = Make("TextButton", {
    Size = UDim2.new(0, 30, 0, 24), Position = UDim2.new(1, -70, 0.5, -12),
    BackgroundColor3 = Color3.fromRGB(70, 90, 140),
    Text = "🩺", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 12,
}, titleBar)
Round(diagBtn, 5)

local closeBtn = Make("TextButton", {
    Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -32, 0.5, -12),
    BackgroundColor3 = Color3.fromRGB(48, 48, 60),
    Text = "X", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 12,
}, titleBar)
Round(closeBtn, 6)

MakeDraggable(topBar, topBar)
MakeDraggable(titleBar, mainFrame)

Track(topBtn.MouseButton1Click:Connect(function()
    mainFrame.Position = UDim2.new(0.5, -300, 0, math.clamp(topBar.Position.Y.Offset + 38, 10, 400))
    mainFrame.Visible = true; topBar.Visible = false
    for _, r in ipairs(renderSwitches) do r() end
end))
Track(closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false; topBar.Visible = true
end))

local body = Make("Frame", {
    Size = UDim2.new(1, 0, 1, -34), Position = UDim2.new(0, 0, 0, 34),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, mainFrame)

-- ══════════════════════════════════════════════════════════════
-- HEADER BANNER (icons + title + subtitle)
-- ══════════════════════════════════════════════════════════════
local headerBanner = Make("Frame", {
    Size = UDim2.new(1, -20, 0, 46),
    Position = UDim2.new(0, 10, 0, 6),
    BackgroundColor3 = Color3.fromRGB(35, 45, 75),
    BorderSizePixel = 0,
}, body)
Round(headerBanner, 8)
Make("UIStroke", { Color = Color3.fromRGB(85, 130, 255), Thickness = 1 }, headerBanner)

-- Left: icon cluster
Make("TextLabel", {
    Size = UDim2.new(0, 100, 1, 0), Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    Text = "⚡🎮🌐",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left,
}, headerBanner)

-- Center: main title
local headerTitleLabel = Make("TextLabel", {
    Size = UDim2.new(1, -210, 0, 20), Position = UDim2.new(0, 110, 0, 6),
    BackgroundTransparency = 1,
    Text = T("headerTitle"),
    TextColor3 = Color3.fromRGB(200, 220, 255),
    Font = Enum.Font.GothamBold, TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
}, headerBanner)
RegLabel(headerTitleLabel, "headerTitle")

local headerSubLabel = Make("TextLabel", {
    Size = UDim2.new(1, -210, 0, 14), Position = UDim2.new(0, 110, 0, 26),
    BackgroundTransparency = 1,
    Text = T("headerSub"),
    TextColor3 = Color3.fromRGB(140, 180, 240),
    Font = Enum.Font.Gotham, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, headerBanner)
RegLabel(headerSubLabel, "headerSub")

-- Right: version + status dot
Make("TextLabel", {
    Size = UDim2.new(0, 80, 0, 16), Position = UDim2.new(1, -90, 0, 6),
    BackgroundTransparency = 1,
    Text = "🟢 ONLINE",
    TextColor3 = Color3.fromRGB(100, 255, 140),
    Font = Enum.Font.GothamBold, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Right,
}, headerBanner)

Make("TextLabel", {
    Size = UDim2.new(0, 80, 0, 14), Position = UDim2.new(1, -90, 0, 26),
    BackgroundTransparency = 1,
    Text = "v5.7",
    TextColor3 = Color3.fromRGB(200, 200, 220),
    Font = Enum.Font.Gotham, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Right,
}, headerBanner)

-- URL Box (shifted down 52)
local urlBox = Make("TextBox", {
    Size = UDim2.new(0, 340, 0, 26), Position = UDim2.new(0, 10, 0, 60),
    BackgroundColor3 = Color3.fromRGB(38, 38, 46),
    PlaceholderText = T("urlPh"),
    Text = Config.MainScriptURL,
    TextColor3 = Color3.fromRGB(200, 255, 200),
    Font = Enum.Font.Gotham, TextSize = 11,
    ClearTextOnFocus = false,
}, body)
Round(urlBox, 5)
Track(urlBox.FocusLost:Connect(function()
    Config.MainScriptURL = tostring(urlBox.Text or ""):match("^%s*(.-)%s*$")
    SaveConfig()
end))

local inputBox = Make("TextBox", {
    Size = UDim2.new(0, 340, 0, 70), Position = UDim2.new(0, 10, 0, 92),
    BackgroundColor3 = Color3.fromRGB(38, 38, 46),
    PlaceholderText = T("inputPh"),
    Text = "", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Code, TextSize = 11,
    TextWrapped = true, MultiLine = true, ClearTextOnFocus = false,
}, body)
Round(inputBox, 5)
RegLabel(inputBox, "inputPh") -- placeholder update không tự động, chỉ text — placeholder skip

local addBtn = Make("TextButton", {
    Size = UDim2.new(0, 165, 0, 28), Position = UDim2.new(0, 10, 0, 170),
    BackgroundColor3 = Color3.fromRGB(0, 140, 255),
    Text = T("addBtn"), TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, body)
Round(addBtn, 5)
RegLabel(addBtn, "addBtn")

local clearBtn = Make("TextButton", {
    Size = UDim2.new(0, 165, 0, 28), Position = UDim2.new(0, 185, 0, 170),
    BackgroundColor3 = COLOR_DANGER,
    Text = T("clearBtn"), TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, body)
Round(clearBtn, 5)
RegLabel(clearBtn, "clearBtn")

-- Section header 12 features
local featuresHeader = Make("TextLabel", {
    Size = UDim2.new(0, 340, 0, 16), Position = UDim2.new(0, 10, 0, 204),
    BackgroundTransparency = 1,
    Text = T("features"),
    TextColor3 = Color3.fromRGB(140, 180, 255),
    Font = Enum.Font.GothamBold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, body)
RegLabel(featuresHeader, "features")

-- Toggle scroll grid
local toggleScroll = Make("ScrollingFrame", {
    Size = UDim2.new(0, 340, 0, 260), Position = UDim2.new(0, 10, 0, 222),
    BackgroundColor3 = Color3.fromRGB(26, 26, 32),
    BorderSizePixel = 0, ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, body)
Round(toggleScroll, 5)
Make("UIGridLayout", {
    CellSize = UDim2.new(0, 163, 0, 40),
    CellPadding = UDim2.new(0, 6, 0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    FillDirectionMaxCells = 2,
}, toggleScroll)
Make("UIPadding", {
    PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
}, toggleScroll)

-- 12 TOGGLE
SwitchRow(toggleScroll, "🛡", "antiKick", "AntiKickTreo", function(v)
    env.TzuyDW_AntiKickOn = v
    if v then InstallKickGuard() end
end).LayoutOrder = 1

SwitchRow(toggleScroll, "💤", "antiAFK", "AntiAFK", function(v)
    if v then PulseAntiAFK() end
end).LayoutOrder = 2

SwitchRow(toggleScroll, "⚡", "antiLag", "AntiLag", function(v)
    if v then ApplyAntiLag() end
end).LayoutOrder = 3

SwitchRow(toggleScroll, "🔄", "autoExecute", "AutoExecute", function() UpdateStatus() end).LayoutOrder = 4

SwitchRow(toggleScroll, "📁", "autoExecFile", "AutoExecFile", function()
    pcall(WriteAutoExec)
end).LayoutOrder = 5

SwitchRow(toggleScroll, "🚀", "autoHop", "AutoHop", function(v)
    if v then StartHop() else StopHop() end
    UpdateStatus()
end).LayoutOrder = 6

SwitchRow(toggleScroll, "🔁", "autoRejoin", "AutoRejoin", SetAutoRejoin).LayoutOrder = 7
SwitchRow(toggleScroll, "☀", "fullBright", "FullBright", SetFullBright).LayoutOrder = 8
SwitchRow(toggleScroll, "🔔", "hopNotify", "HopNotify", SetHopNotify).LayoutOrder = 9
SwitchRow(toggleScroll, "👁", "espPlayers", "ESPHighlight", SetESP).LayoutOrder = 10
SwitchRow(toggleScroll, "🕳", "antiVoid", "AntiVoid", SetAntiVoid).LayoutOrder = 11
SwitchRow(toggleScroll, "💾", "autoSave", "AutoSave", SetAutoSave).LayoutOrder = 12

-- Delay row
local delayLabel = Make("TextLabel", {
    Size = UDim2.new(0, 80, 0, 28), Position = UDim2.new(0, 10, 0, 490),
    BackgroundTransparency = 1, Text = T("delayLabel"),
    TextColor3 = Color3.fromRGB(200, 200, 210),
    Font = Enum.Font.Gotham, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, body)
RegLabel(delayLabel, "delayLabel")

local delayBox = Make("TextBox", {
    Size = UDim2.new(0, 60, 0, 28), Position = UDim2.new(0, 90, 0, 490),
    BackgroundColor3 = Color3.fromRGB(38, 38, 46),
    Text = tostring(Config.HopDelay),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
    ClearTextOnFocus = false,
}, body)
Round(delayBox, 5)
Track(delayBox.FocusLost:Connect(function()
    local n = tonumber(delayBox.Text) or 10
    Config.HopDelay = math.clamp(n, 3, 600)
    delayBox.Text = tostring(Config.HopDelay)
    SaveConfig(); UpdateStatus()
end))

local testBtn = Make("TextButton", {
    Size = UDim2.new(0, 158, 0, 28), Position = UDim2.new(0, 158, 0, 490),
    BackgroundColor3 = Color3.fromRGB(60, 90, 140),
    Text = T("testBtn"), TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, body)
Round(testBtn, 5)
RegLabel(testBtn, "testBtn")
Track(testBtn.MouseButton1Click:Connect(function()
    hasQueuedThisHop = false; lastQueueTime = 0
    if QueueForNextServer(true) then
        testBtn.Text = "✅ " .. lastQueueSource
        testBtn.BackgroundColor3 = COLOR_OK
    else
        testBtn.Text = "❌ FAIL"; testBtn.BackgroundColor3 = COLOR_DANGER
    end
end))

local hopOnceBtn = Make("TextButton", {
    Size = UDim2.new(0, 92, 0, 28), Position = UDim2.new(0, 258, 0, 490),
    BackgroundColor3 = Color3.fromRGB(180, 90, 220),
    Text = T("hopBtn"), TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, body)
Round(hopOnceBtn, 5)
RegLabel(hopOnceBtn, "hopBtn")
Track(hopOnceBtn.MouseButton1Click:Connect(function()
    hopOnceBtn.Text = "⏳..."
    task.spawn(function()
        HopOnce()
        task.wait(2)
        if hopOnceBtn and hopOnceBtn.Parent then hopOnceBtn.Text = T("hopBtn") end
    end)
end))

local saveSrcBtn = Make("TextButton", {
    Size = UDim2.new(0, 165, 0, 26), Position = UDim2.new(0, 10, 0, 524),
    BackgroundColor3 = Color3.fromRGB(70, 90, 140),
    Text = T("saveSrcBtn"),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 10,
}, body)
Round(saveSrcBtn, 5)
RegLabel(saveSrcBtn, "saveSrcBtn")
Track(saveSrcBtn.MouseButton1Click:Connect(function()
    if not hasFS then saveSrcBtn.Text = "❌ No writefile"; return end
    if not SELF_SRC or #SELF_SRC < 500 then saveSrcBtn.Text = "❌ No capture"; return end
    local ok = pcall(function()
        if makefolder and not isfolder("TzuyDW") then makefolder("TzuyDW") end
        writefile(CORE_FILE, SELF_SRC)
    end)
    saveSrcBtn.Text = ok and ("✅ " .. tostring(#SELF_SRC) .. "B") or "❌ Error"
end))

local autoExecBtn = Make("TextButton", {
    Size = UDim2.new(0, 165, 0, 26), Position = UDim2.new(0, 185, 0, 524),
    BackgroundColor3 = Color3.fromRGB(180, 90, 220),
    Text = T("autoExecBtn"),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 10,
}, body)
Round(autoExecBtn, 5)
RegLabel(autoExecBtn, "autoExecBtn")
Track(autoExecBtn.MouseButton1Click:Connect(function()
    local ok = WriteAutoExec()
    autoExecBtn.Text = ok and "✅ Done" or "❌ Error"
end))

local runBtn = Make("TextButton", {
    Size = UDim2.new(0, 340, 0, 26), Position = UDim2.new(0, 10, 0, 558),
    BackgroundColor3 = Color3.fromRGB(0, 160, 140),
    Text = T("runQueueBtn"),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 11,
}, body)
Round(runBtn, 5)
RegLabel(runBtn, "runQueueBtn")
Track(runBtn.MouseButton1Click:Connect(function() task.spawn(ForceRunQueue) end))

local banner = Make("TextLabel", {
    Size = UDim2.new(0, 340, 0, 34), Position = UDim2.new(0, 10, 0, 592),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    TextColor3 = Color3.fromRGB(200, 220, 240),
    Font = Enum.Font.GothamBold, TextSize = 10,
    TextWrapped = true,
}, body)
Round(banner, 5)

local function UpdateBanner()
    local hasURL  = Config.MainScriptURL:match("^https?://") ~= nil
    local hasAEF  = Config.AutoExecFile and hasFS and SELF_SRC
    local hasFile = hasFS and isfile(CORE_FILE)
    local hasEnv  = SELF_SRC and #SELF_SRC > 500
    local parts = {}
    if hasAEF then table.insert(parts, "📁AutoExec") end
    if hasURL then table.insert(parts, "🌐URL") end
    if queueFn then table.insert(parts, "📡Queue") end
    if hasFile then table.insert(parts, "💾File") end
    if hasEnv then table.insert(parts, "🟠env") end
    if #parts == 0 then
        banner.Text = T("bannerNo")
        banner.BackgroundColor3 = Color3.fromRGB(90, 30, 30)
    else
        banner.Text = string.format(T("bannerOk"), table.concat(parts, " + "))
        banner.BackgroundColor3 = Color3.fromRGB(30, 80, 50)
    end
end
UpdateBanner()
Track(urlBox.FocusLost:Connect(UpdateBanner))

local function UpdateStatus()
    if not statusLabel then return end
    local name = ExecutorName
    if #name > 12 then name = name:sub(1, 12) .. "…" end
    statusLabel.Text = string.format(T("statusFmt"),
        #Config.Scripts, Config.HopDelay, hopping and "ON" or "OFF") .. " | " .. name
end

-- RIGHT LIST
local listFrame = Make("ScrollingFrame", {
    Size = UDim2.new(0, 234, 0, 620), Position = UDim2.new(0, 356, 0, 6),
    BackgroundColor3 = Color3.fromRGB(31, 31, 37),
    BorderSizePixel = 0, ScrollBarThickness = 4,
}, body)
Round(listFrame, 5)
Make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)
Make("UIPadding", {
    PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
}, listFrame)

local function RefreshList()
    for _, child in ipairs(listFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for i, item in ipairs(Config.Scripts) do
        local name = (type(item) == "table" and item.name) or ("Script " .. i)
        local row = Make("Frame", {
            Size = UDim2.new(1, -6, 0, 28), LayoutOrder = i,
            BackgroundColor3 = Color3.fromRGB(44, 44, 54), ClipsDescendants = true,
        }, listFrame)
        Round(row, 4)
        Make("TextLabel", {
            Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 7, 0, 0),
            BackgroundTransparency = 1, Text = i .. ". " .. name,
            TextColor3 = Color3.fromRGB(225, 225, 225),
            Font = Enum.Font.Code, TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local del = Make("TextButton", {
            Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(1, -24, 0.5, -10),
            BackgroundColor3 = COLOR_DANGER,
            Text = "X", TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold, TextSize = 11,
        }, row)
        Round(del, 4)
        Track(del.MouseButton1Click:Connect(function()
            table.remove(Config.Scripts, i)
            SaveConfig(); RefreshList(); UpdateStatus()
        end))
    end
    listFrame.CanvasSize = UDim2.new(0, 0, 0, (#Config.Scripts * 32) + 8)
end

Track(addBtn.MouseButton1Click:Connect(function()
    local raw = inputBox.Text
    if raw and raw:match("%S") then
        local ok, fn = pcall(loadFn, raw)
        if not ok or type(fn) ~= "function" then
            addBtn.Text = "❌ Syntax"
            task.delay(1.5, function()
                if addBtn and addBtn.Parent then addBtn.Text = T("addBtn") end
            end)
            return
        end
        table.insert(Config.Scripts, { name = "Script " .. (#Config.Scripts + 1), code = raw })
        SaveConfig(); RefreshList(); UpdateStatus()
        inputBox.Text = ""
    end
end))

Track(clearBtn.MouseButton1Click:Connect(function()
    Config.Scripts = {}
    SaveConfig(); RefreshList(); UpdateStatus()
end))

refreshButtons = function()
    UpdateStatus()
    for _, r in ipairs(renderSwitches) do r() end
    UpdateBanner()
end

-- Diagnostics (dùng T())
local function ShowDiag()
    local lines = {
        "🖥 Executor: " .. ExecutorName,
        "🌐 Language: " .. Config.Language:upper(),
        "📡 Queue: " .. (caps.Queue and "✅" or "❌") .. "  |  💾 FS: " .. (caps.WriteFile and "✅" or "❌"),
        "🌐 HttpGet: " .. (caps.HttpGet and "✅" or "❌") .. "  |  🛡 HookMM: " .. (caps.CanHookMM and "✅" or "❌"),
        "📦 Source: " .. (SELF_SRC and #SELF_SRC .. "B" or "❌"),
        "",
        "Tầng reload / Reload tiers:",
        (Config.AutoExecFile and hasFS and SELF_SRC and "✅ AutoExec" or "  ❌ AutoExec"),
        (Config.MainScriptURL:match("^https?://") and "✅ URL Raw" or "  ❌ URL Raw"),
        (queueFn and "✅ Queue" or "  ❌ Queue"),
        (hasFS and isfile(CORE_FILE) and "✅ File backup" or "  ❌ File backup"),
        (SELF_SRC and #SELF_SRC > 500 and "✅ env.CORE" or "  ❌ env.CORE"),
    }
    local p = Make("Frame", {
        Size = UDim2.new(0, 500, 0, 20 + #lines * 16 + 45),
        Position = UDim2.new(0.5, -250, 0.5, -180),
        BackgroundColor3 = Color3.fromRGB(28, 28, 34),
        BorderSizePixel = 0, ZIndex = 100,
    }, screenGui)
    Round(p, 8)
    Make("UIStroke", {
        Color = caps.Queue and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 80, 80),
        Thickness = 2,
    }, p)
    Make("TextLabel", {
        Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 0, 8),
        BackgroundTransparency = 1, Text = T("diagTitle"),
        TextColor3 = Color3.fromRGB(255, 200, 200),
        Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, p)
    Make("TextLabel", {
        Size = UDim2.new(1, -20, 0, #lines * 16), Position = UDim2.new(0, 10, 0, 34),
        BackgroundTransparency = 1, Text = table.concat(lines, "\n"),
        TextColor3 = Color3.fromRGB(200, 220, 255),
        Font = Enum.Font.Code, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, p)
    local cb = Make("TextButton", {
        Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 1, -34),
        BackgroundColor3 = Color3.fromRGB(80, 80, 100),
        Text = "OK", TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold, TextSize = 11,
    }, p)
    Round(cb, 5)
    Track(cb.MouseButton1Click:Connect(function() p:Destroy() end))
end
Track(diagBtn.MouseButton1Click:Connect(ShowDiag))

Track(LocalPlayer.OnTeleport:Connect(function(state)
    if not Config.AutoExecute then hasQueuedThisHop = false; return end
    if state == Enum.TeleportState.Started or state == Enum.TeleportState.WaitingForServer then
        QueueForNextServer(false)
    elseif state == Enum.TeleportState.Failed then
        hasQueuedThisHop = false
        if Config.AntiKickTreo then QueueForNextServer(true) end
    end
end))
Track(TeleportService.TeleportInitFailed:Connect(function(p)
    if p == LocalPlayer then
        hasQueuedThisHop = false
        if Config.AutoExecute and Config.AntiKickTreo then QueueForNextServer(true) end
    end
end))

-- ============================================================
-- BOOT
-- ============================================================
HookTeleportService()
RefreshList()
UpdateStatus()
ApplyLanguage()

if Config.AntiKickTreo then InstallKickGuard() end
if Config.AutoExecFile then pcall(WriteAutoExec) end
if Config.AutoRejoin then pcall(function() SetAutoRejoin(true) end) end
if Config.FullBright then pcall(function() SetFullBright(true) end) end
if Config.ESPHighlight then pcall(function() SetESP(true) end) end
if Config.AntiVoid then pcall(function() SetAntiVoid(true) end) end
if Config.AutoSave then pcall(function() SetAutoSave(true) end) end

task.spawn(function()
    while alive do
        task.wait(AFK_CYCLE)
        if alive then PulseAntiAFK() end
    end
end)
Track(LocalPlayer.Idled:Connect(PulseAntiAFK))

if Config.AntiLag then ApplyAntiLag() end

task.spawn(function()
    task.wait(1.5)
    if #Config.Scripts > 0 then RunQueue() end
    if resumeAutoHop and not hopping then StartHop() end
end)

UpdateStatus()

env.TzuyDW_RefreshUI = function()
    if urlBox and urlBox.Parent then urlBox.Text = Config.MainScriptURL end
    if delayBox and delayBox.Parent then delayBox.Text = tostring(Config.HopDelay) end
    if inputBox and inputBox.Parent then inputBox.Text = "" end
    RefreshList(); UpdateBanner()
    for _, r in ipairs(renderSwitches) do r() end
    ApplyLanguage()
    UpdateStatus()
end

task.spawn(ShowResetPrompt)
]==]

-- ============================================================
-- WRAPPER
-- ============================================================
local env = (getgenv and getgenv()) or _G
env.TzuyDW_CoreSrc = CORE

if writefile then
    pcall(function()
        if makefolder and not isfolder("TzuyDW") then makefolder("TzuyDW") end
        local path = "TzuyDW/Core.lua"
        if not isfile or not isfile(path) then
            writefile(path, CORE)
        end
    end)
end

;(loadstring or load)(CORE)()
