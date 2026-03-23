-- ================================================================
--   BLOX FRUIT - ULTRA GRAPHICS V2  |  Tự động 100%
--   Nhập vào executor → chạy ngay, không cần làm gì thêm!
-- ================================================================

local Lighting     = game:GetService("Lighting")
local RunService   = game:GetService("RunService")
local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer  = Players.LocalPlayer

-- ================================================================
-- UTILS
-- ================================================================
local function safeTween(obj, t, props)
    if obj and obj.Parent then
        TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), props):Play()
    end
end

local function clearLighting()
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("BloomEffect")
        or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect")
        or v:IsA("DepthOfFieldEffect") or v:IsA("BlurEffect") then
            v:Destroy()
        end
    end
end

-- ================================================================
-- 1. ĐỊNH NGHĨA CÁC GIAI ĐOẠN BẦU TRỜI
-- ================================================================
--[[
    ClockTime:
      0-5   → Khuya / Ngân hà
      5-8   → Bình minh
      8-16  → Ban ngày
      16-19 → Hoàng hôn
      19-24 → Đêm / Trăng to
]]

local skyStages = {
    -- ══ KHUYA / NGÂN HÀ ══
    midnight = {
        clockTime     = 0,
        brightness    = 0.3,
        ambient       = Color3.fromRGB(8, 10, 30),
        outdoor       = Color3.fromRGB(15, 18, 55),
        exposure      = -0.6,
        fogEnd        = 800,
        fogColor      = Color3.fromRGB(5, 8, 22),
        atmo = { density=0.06, offset=0.05, color=Color3.fromRGB(20,30,80), decay=Color3.fromRGB(5,8,25), glare=0, haze=0.3 },
        bloom = { intensity=1.8, size=50, threshold=0.6 },
        sunray= { intensity=0, spread=0 },
        cc    = { brightness=-0.06, contrast=0.25, saturation=-0.15, tint=Color3.fromRGB(180,200,255) },
        sky = {
            up  = "rbxassetid://6444320450",
            dn  = "rbxassetid://6444320374",
            ft  = "rbxassetid://6444320405",
            bk  = "rbxassetid://6444320357",
            lt  = "rbxassetid://6444320432",
            rt  = "rbxassetid://6444320418",
            stars = 8000,
            moon  = 30,   -- Trăng rất to
            sun   = 5,
        },
    },

    -- ══ BÌNH MINH ══
    dawn = {
        clockTime     = 6,
        brightness    = 1.6,
        ambient       = Color3.fromRGB(180, 110, 60),
        outdoor       = Color3.fromRGB(220, 150, 80),
        exposure      = 0.2,
        fogEnd        = 2000,
        fogColor      = Color3.fromRGB(255, 180, 120),
        atmo = { density=0.4, offset=0.3, color=Color3.fromRGB(255,160,80), decay=Color3.fromRGB(120,50,20), glare=0.8, haze=2.5 },
        bloom = { intensity=1.4, size=45, threshold=0.75 },
        sunray= { intensity=0.5, spread=1 },
        cc    = { brightness=0.06, contrast=0.1, saturation=0.4, tint=Color3.fromRGB(255,230,200) },
        sky = {
            up  = "rbxassetid://159454301",
            dn  = "rbxassetid://159454296",
            ft  = "rbxassetid://159454300",
            bk  = "rbxassetid://159454299",
            lt  = "rbxassetid://159454298",
            rt  = "rbxassetid://159454297",
            stars = 500,
            moon  = 10,
            sun   = 12,
        },
    },

    -- ══ BAN NGÀY ══
    noon = {
        clockTime     = 13,
        brightness    = 3.2,
        ambient       = Color3.fromRGB(90, 110, 150),
        outdoor       = Color3.fromRGB(160, 185, 220),
        exposure      = 0.5,
        fogEnd        = 300000,
        fogColor      = Color3.fromRGB(200, 220, 255),
        atmo = { density=0.28, offset=0.22, color=Color3.fromRGB(190,210,255), decay=Color3.fromRGB(80,100,140), glare=0.45, haze=1.2 },
        bloom = { intensity=0.9, size=35, threshold=0.9 },
        sunray= { intensity=0.25, spread=0.7 },
        cc    = { brightness=0.04, contrast=0.12, saturation=0.28, tint=Color3.fromRGB(255,248,235) },
        sky = {
            up  = "rbxassetid://159454301",
            dn  = "rbxassetid://159454296",
            ft  = "rbxassetid://159454300",
            bk  = "rbxassetid://159454299",
            lt  = "rbxassetid://159454298",
            rt  = "rbxassetid://159454297",
            stars = 0,
            moon  = 5,
            sun   = 10,
        },
    },

    -- ══ HOÀNG HÔN ══
    dusk = {
        clockTime     = 18.5,
        brightness    = 1.2,
        ambient       = Color3.fromRGB(200, 90, 40),
        outdoor       = Color3.fromRGB(230, 120, 50),
        exposure      = 0.1,
        fogEnd        = 900,
        fogColor      = Color3.fromRGB(220, 110, 60),
        atmo = { density=0.55, offset=0.35, color=Color3.fromRGB(255,120,50), decay=Color3.fromRGB(100,30,10), glare=1.0, haze=3.5 },
        bloom = { intensity=1.6, size=55, threshold=0.65 },
        sunray= { intensity=0.7, spread=1.2 },
        cc    = { brightness=0.02, contrast=0.18, saturation=0.5, tint=Color3.fromRGB(255,210,160) },
        sky = {
            up  = "rbxassetid://159454301",
            dn  = "rbxassetid://159454296",
            ft  = "rbxassetid://159454300",
            bk  = "rbxassetid://159454299",
            lt  = "rbxassetid://159454298",
            rt  = "rbxassetid://159454297",
            stars = 800,
            moon  = 18,
            sun   = 8,
        },
    },

    -- ══ ĐÊM ══
    night = {
        clockTime     = 21,
        brightness    = 0.5,
        ambient       = Color3.fromRGB(15, 18, 45),
        outdoor       = Color3.fromRGB(25, 30, 75),
        exposure      = -0.4,
        fogEnd        = 600,
        fogColor      = Color3.fromRGB(10, 12, 35),
        atmo = { density=0.1, offset=0.06, color=Color3.fromRGB(30,45,100), decay=Color3.fromRGB(8,12,35), glare=0.05, haze=0.5 },
        bloom = { intensity=2.0, size=60, threshold=0.55 },
        sunray= { intensity=0, spread=0 },
        cc    = { brightness=-0.04, contrast=0.22, saturation=-0.1, tint=Color3.fromRGB(190,210,255) },
        sky = {
            up  = "rbxassetid://6444320450",
            dn  = "rbxassetid://6444320374",
            ft  = "rbxassetid://6444320405",
            bk  = "rbxassetid://6444320357",
            lt  = "rbxassetid://6444320432",
            rt  = "rbxassetid://6444320418",
            stars = 6000,
            moon  = 25,  -- Trăng to
            sun   = 4,
        },
    },
}

-- ================================================================
-- 2. LẤY GIAI ĐOẠN THEO GIỜ THỰC (giờ máy tính)
-- ================================================================
local function getCurrentStage()
    local hour = tonumber(os.date("%H"))
    if     hour >= 0  and hour < 5  then return skyStages.midnight
    elseif hour >= 5  and hour < 8  then return skyStages.dawn
    elseif hour >= 8  and hour < 16 then return skyStages.noon
    elseif hour >= 16 and hour < 19 then return skyStages.dusk
    else                                  return skyStages.night
    end
end

-- ================================================================
-- 3. ÁP DỤNG GIAI ĐOẠN BẦU TRỜI
-- ================================================================
local _sky, _atmo, _bloom, _sunray, _cc = nil, nil, nil, nil, nil

local function applySky(s)
    -- Tạo hoặc cập nhật Sky
    if not _sky or not _sky.Parent then
        _sky = Instance.new("Sky", Lighting)
    end
    _sky.SkyboxBk        = s.sky.bk
    _sky.SkyboxDn        = s.sky.dn
    _sky.SkyboxFt        = s.sky.ft
    _sky.SkyboxLf        = s.sky.lt
    _sky.SkyboxRt        = s.sky.rt
    _sky.SkyboxUp        = s.sky.up
    _sky.StarCount       = s.sky.stars
    _sky.MoonAngularSize = s.sky.moon
    _sky.SunAngularSize  = s.sky.sun

    -- Atmosphere
    if not _atmo or not _atmo.Parent then
        _atmo = Instance.new("Atmosphere", Lighting)
    end
    local a = s.atmo
    safeTween(_atmo, 6, {Density=a.density, Offset=a.offset, Color=a.color, Decay=a.decay, Glare=a.glare, Haze=a.haze})

    -- Bloom
    if not _bloom or not _bloom.Parent then
        _bloom = Instance.new("BloomEffect", Lighting)
    end
    safeTween(_bloom, 6, {Intensity=s.bloom.intensity, Size=s.bloom.size, Threshold=s.bloom.threshold})

    -- SunRays
    if not _sunray or not _sunray.Parent then
        _sunray = Instance.new("SunRaysEffect", Lighting)
    end
    safeTween(_sunray, 6, {Intensity=s.sunray.intensity, Spread=s.sunray.spread})

    -- ColorCorrection
    if not _cc or not _cc.Parent then
        _cc = Instance.new("ColorCorrectionEffect", Lighting)
    end
    safeTween(_cc, 6, {Brightness=s.cc.brightness, Contrast=s.cc.contrast, Saturation=s.cc.saturation, TintColor=s.cc.tint})

    -- Lighting tổng
    safeTween(Lighting, 6, {
        Brightness             = s.brightness,
        Ambient                = s.ambient,
        OutdoorAmbient         = s.outdoor,
        ExposureCompensation   = s.exposure,
        FogEnd                 = s.fogEnd,
        FogColor               = s.fogColor,
        ClockTime              = s.clockTime,
    })
end

-- ================================================================
-- 4. THIẾT LẬP LIGHTING LẦN ĐẦU (tức thì, không tween)
-- ================================================================
local function initLighting()
    clearLighting()

    Lighting.GlobalShadows    = true
    Lighting.ShadowSoftness   = 0.3
    Lighting.GeographicLatitude = 23.5
    Lighting.FogStart         = 1

    _sky    = Instance.new("Sky",               Lighting)
    _atmo   = Instance.new("Atmosphere",        Lighting)
    _bloom  = Instance.new("BloomEffect",       Lighting)
    _sunray = Instance.new("SunRaysEffect",     Lighting)
    _cc     = Instance.new("ColorCorrectionEffect", Lighting)

    local dof = Instance.new("DepthOfFieldEffect", Lighting)
    dof.FarIntensity  = 0.04
    dof.NearIntensity = 0
    dof.FocusDistance = 55
    dof.InFocusRadius = 40

    local s = getCurrentStage()
    -- Áp dụng ngay không tween
    _sky.SkyboxBk = s.sky.bk ; _sky.SkyboxDn = s.sky.dn
    _sky.SkyboxFt = s.sky.ft ; _sky.SkyboxLf = s.sky.lt
    _sky.SkyboxRt = s.sky.rt ; _sky.SkyboxUp = s.sky.up
    _sky.StarCount       = s.sky.stars
    _sky.MoonAngularSize = s.sky.moon
    _sky.SunAngularSize  = s.sky.sun

    _atmo.Density = s.atmo.density ; _atmo.Offset = s.atmo.offset
    _atmo.Color   = s.atmo.color   ; _atmo.Decay  = s.atmo.decay
    _atmo.Glare   = s.atmo.glare   ; _atmo.Haze   = s.atmo.haze

    _bloom.Intensity  = s.bloom.intensity
    _bloom.Size       = s.bloom.size
    _bloom.Threshold  = s.bloom.threshold

    _sunray.Intensity = s.sunray.intensity
    _sunray.Spread    = s.sunray.spread

    _cc.Brightness = s.cc.brightness ; _cc.Contrast  = s.cc.contrast
    _cc.Saturation = s.cc.saturation ; _cc.TintColor = s.cc.tint

    Lighting.Ambient             = s.ambient
    Lighting.OutdoorAmbient      = s.outdoor
    Lighting.Brightness          = s.brightness
    Lighting.ExposureCompensation = s.exposure
    Lighting.FogEnd              = s.fogEnd
    Lighting.FogColor            = s.fogColor
    Lighting.ClockTime           = s.clockTime
end

-- ================================================================
-- 5. VÒNG LẶP TỰ ĐỘNG ĐỔI BẦU TRỜI THEO GIỜ MÁY TÍNH
-- ================================================================
local lastStage = nil
task.spawn(function()
    while true do
        local stage = getCurrentStage()
        if stage ~= lastStage then
            lastStage = stage
            applySky(stage)
        end
        task.wait(60) -- Kiểm tra mỗi 1 phút
    end
end)

-- ================================================================
-- 6. NÂNG TERRAIN / NƯỚC
-- ================================================================
local function upgradeTerrain()
    local T = workspace.Terrain
    T.WaterColor        = Color3.fromRGB(18, 80, 140)
    T.WaterTransparency = 0.07
    T.WaterWaveSize     = 1.2
    T.WaterWaveSpeed    = 14
    T.WaterReflectance  = 0.75
end

-- ================================================================
-- 7. HIỆU ỨNG LÁ CÂY ĐUNG ĐƯA
-- ================================================================
local function addLeafWind(part)
    -- Chỉ xử lý các part có tên liên quan đến cây
    local name = part.Name:lower()
    local isLeaf = name:find("leaf") or name:find("leaves") or name:find("tree")
                or name:find("bush") or name:find("plant") or name:find("foliage")
                or name:find("branch") or name:find("grass")
    if not isLeaf then return end
    if not part:IsA("BasePart") and not part:IsA("UnionOperation") then return end

    local origin = part.CFrame
    local amp    = math.random(2, 5) * 0.01   -- biên độ ngẫu nhiên
    local freq   = math.random(8, 18) * 0.1   -- tần số ngẫu nhiên
    local offset = math.random(0, 628) * 0.01 -- lệch pha

    task.spawn(function()
        while part and part.Parent do
            local t = tick()
            local angle = math.sin(t * freq + offset) * amp
            part.CFrame = origin * CFrame.Angles(angle * 0.6, angle, angle * 0.4)
            RunService.Heartbeat:Wait()
        end
    end)
end

local function scanAndWindLeaves()
    -- Quét workspace tìm cây
    for _, obj in ipairs(workspace:GetDescendants()) do
        addLeafWind(obj)
    end
    -- Lắng nghe thêm object mới (cây spawn sau)
    workspace.DescendantAdded:Connect(function(obj)
        task.wait(0.5)
        addLeafWind(obj)
    end)
    print("[UltraGraphics] ✅ Hiệu ứng lá cây đã bật!")
end

-- ================================================================
-- 8. HIỆU ỨNG SKILL CHÂN THẬT
-- ================================================================
local function upgradeParticle(p)
    if p:IsA("ParticleEmitter") then
        p.LightEmission  = 1
        p.LightInfluence = 0
        p.Brightness     = 3
        -- Tăng size 1.8x
        local kps = p.Size.Keypoints
        local newKps = {}
        for _, kp in ipairs(kps) do
            newKps[#newKps+1] = NumberSequenceKeypoint.new(kp.Time, kp.Value * 1.8, kp.Envelope * 1.5)
        end
        pcall(function() p.Size = NumberSequence.new(newKps) end)
        -- Tăng tốc, thời gian sống
        p.Speed    = NumberRange.new(p.Speed.Min * 1.4, p.Speed.Max * 1.4)
        p.Lifetime = NumberRange.new(p.Lifetime.Min * 1.3, p.Lifetime.Max * 1.3)
        p.Rate     = math.min(p.Rate * 1.5, 500)
        -- Thêm Drag để hạt bay tự nhiên hơn
        p.Drag = 0.8
    end

    if p:IsA("PointLight") or p:IsA("SpotLight") then
        p.Brightness = math.clamp(p.Brightness * 3.5, 0, 25)
        p.Range      = math.clamp(p.Range * 2.5, 0, 90)
        p.Shadows    = true
    end

    if p:IsA("Trail") then
        p.LightEmission = 1
        local wKps = p.WidthScale.Keypoints
        local nw = {}
        for _, kp in ipairs(wKps) do
            nw[#nw+1] = NumberSequenceKeypoint.new(kp.Time, kp.Value * 1.6)
        end
        pcall(function() p.WidthScale = NumberSequence.new(nw) end)
    end

    if p:IsA("Beam") then
        p.LightEmission = 1
        p.Width0 = p.Width0 * 1.5
        p.Width1 = p.Width1 * 1.5
        p.Brightness = 2
    end

    if p:IsA("SelectionBox") then
        p.LineThickness = 0.08
    end
end

local function upgradeCharFX(char)
    -- Nâng cấp FX hiện có
    for _, d in ipairs(char:GetDescendants()) do
        upgradeParticle(d)
    end
    -- Lắng nghe FX mới spawn (skill mới bắn ra)
    char.DescendantAdded:Connect(function(d)
        task.wait(0.05)
        upgradeParticle(d)
    end)
end

-- ================================================================
-- 9. GLOW NHỊP ĐẬP CHO NHÂN VẬT
-- ================================================================
local function addGlow(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if hrp:FindFirstChild("UG_Glow") then hrp:FindFirstChild("UG_Glow"):Destroy() end

    local gl = Instance.new("PointLight", hrp)
    gl.Name       = "UG_Glow"
    gl.Color      = Color3.fromRGB(160, 210, 255)
    gl.Brightness = 4
    gl.Range      = 22
    gl.Shadows    = true

    task.spawn(function()
        while gl and gl.Parent do
            safeTween(gl, 1.1, {Brightness=6.5, Range=28})
            task.wait(1.15)
            safeTween(gl, 1.1, {Brightness=2.5, Range=16})
            task.wait(1.15)
        end
    end)
end

-- ================================================================
-- 10. THIẾT LẬP NHÂN VẬT
-- ================================================================
local function setupCharacter(char)
    task.wait(1.2)
    upgradeCharFX(char)
    addGlow(char)
end

LocalPlayer.CharacterAdded:Connect(setupCharacter)
if LocalPlayer.Character then
    setupCharacter(LocalPlayer.Character)
end

-- ================================================================
-- 11. NÂNG CẤP TẤT CẢ FX TRONG WORKSPACE (skill NPC, boss, v.v.)
-- ================================================================
task.spawn(function()
    -- Chạy 1 lần quét toàn bộ workspace
    for _, obj in ipairs(workspace:GetDescendants()) do
        pcall(upgradeParticle, obj)
    end
    -- Lắng nghe object mới
    workspace.DescendantAdded:Connect(function(obj)
        task.wait(0.03)
        pcall(upgradeParticle, obj)
    end)
end)

-- ================================================================
-- KHỞI CHẠY
-- ================================================================
print("╔══════════════════════════════════════════╗")
print("║  🔥  ULTRA GRAPHICS V2  -  BLOX FRUIT   ║")
print("║      Đang khởi động...                   ║")
print("╚══════════════════════════════════════════╝")

initLighting()
upgradeTerrain()
scanAndWindLeaves()

print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print(" ✅ Ánh sáng + Bầu trời theo giờ thực: BẬT")
print(" ✅ Trăng to / Ngân hà đêm khuya:       BẬT")
print(" ✅ Hiệu ứng lá cây đung đưa:            BẬT")
print(" ✅ Skill FX nâng cấp toàn bộ:           BẬT")
print(" ✅ Glow nhịp đập nhân vật:              BẬT")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print(" 🚀 Tất cả đã chạy tự động. GG!")
