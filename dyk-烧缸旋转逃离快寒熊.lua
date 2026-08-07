--hhhhhh我要叫烧缸爆弹
--hhhhhh

local frame = Instance.new("Frame")
    local size = math.random(3, 8)
    frame.Size = UDim2.new(0, size, 0, size)
    frame.Position = UDim2.new(math.random() / 1.5, 0, math.random() / 2, 0)
    frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    frame.BackgroundTransparency = math.random(30, 70) / 100
    frame.BorderSizePixel = 0
    frame.Active = false
    frame.Selectable = false
    frame.Parent = snowContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = frame

    local speed = 0.3 + math.random() * 1.5
    local drift = (math.random() - 0.5) * 1.5
    local rotationSpeed = (math.random() - 0.5) * 3

    return {
        Frame = frame,
        Speed = speed,
        Drift = drift,
        RotationSpeed = rotationSpeed,
    }
end

local function toggleSnow(enabled)
    Config.SnowEnabled = enabled

    if not enabled then
        snowRunning = false
        if snowThread then
            task.cancel(snowThread)
            snowThread = nil
        end
        for _, data in ipairs(snowParticles) do
            safeDestroy(data.Frame)
        end
        snowParticles = {}
        if snowContainer then
            safeDestroy(snowContainer)
            snowContainer = nil
        end
        return
    end

    if not window or not window.UIElements or not window.UIElements.Main then
        return
    end

    if snowContainer then
        safeDestroy(snowContainer)
        snowContainer = nil
        snowParticles = {}
    end

    snowContainer = Instance.new("Frame")
    snowContainer.Name = "SnowContainer"
    snowContainer.Size = UDim2.new(1, 0, 1, 0)
    snowContainer.BackgroundTransparency = 1
    snowContainer.ClipsDescendants = true
    snowContainer.ZIndex = 0
    snowContainer.Active = false
    snowContainer.Selectable = false
    snowContainer.Parent = window.UIElements.Main

    for i = 1, 60 do
        local particle = createSnowParticle()
        table.insert(snowParticles, particle)
    end

    snowRunning = true

    if snowThread then
        task.cancel(snowThread)
        snowThread = nil
    end

    snowThread = task.spawn(function()
        while snowRunning do
            for _, data in ipairs(snowParticles) do
                if data.Frame and data.Frame.Parent then
                    local x = data.Frame.Position.X.Scale + data.Drift * 0.002
                    local y = data.Frame.Position.Y.Scale + 0.005 * data.Speed

                    if y > 1 then
                        y = 0
                        x = math.random() / 1.5
                    end
                    if x > 1 then x = 0 end
                    if x < 0 then x = 1 end

                    data.Frame.Position = UDim2.new(x, 0, y, 0)
                    data.Frame.Rotation = data.Frame.Rotation + data.RotationSpeed
                end
            end
            task.wait(0.05)
        end
    end)
end
-- ==================== 雪花系统结束 ====================

local function CreateUI()
    window = WindUI:CreateWindow({
        Title = "dyk雷霆旋转追人bear",
        Author = "UI美化",
        Folder = "TTK_DYKPRO",
        Size = UDim2.new(0, CONFIG.WINDOW_WIDTH, 0, CONFIG.WINDOW_HEIGHT),
        Resizable = true,
        Transparent = false,
        AutoScale = true,
        Topbar = {
            Height = 44,
            ButtonsType = "Default",
        },
        Background = CONFIG.BG_IMAGE,
        BackgroundTransparency = CONFIG.BG_TRANSPARENCY,
        KeySystem = nil,
        IgnoreAlerts = true,
    })

    task.wait(0.1)
    if window then
        window:SetBackgroundImageTransparency(Config.UITransparency)
    end

    -- ==================== 功能标签页 ====================
    local funcTab = window:Tab({
        Title = "这是一个功能",
        IconThemed = true,
    })

    local funcSection = funcTab:Section({
        Title = "功能控制",
        Box = true,
        Opened = true,
    })

    -- 主开关：无敌肺活量
    local mainToggle = funcSection:Toggle({
        Title = "无敌肺活量",
        Desc = "...",
        Value = Config.LoopEnabled,
        Callback = function(value)
            -- 如果跳跃控制开启，禁止手动切换
            if Config.JumpControlEnabled then
                window:Notify({
                    Title = "提示",
                    Content = "请先关闭快捷键再手动切换",
                    Duration = 2,
                })
                -- 恢复开关状态
                task.spawn(function()
                    mainToggle:Set(Config.LoopEnabled)
                end)
                return
            end
            
            Config.LoopEnabled = value
            if value then
                StartLoop()
            else
                StopLoop()
            end
        end,
    })

    -- 快捷键开关：跳跃控制
    local hotkeyToggle = funcSection:Toggle({
        Title = "快捷键",
        Desc = "跳一下",
        Value = Config.JumpControlEnabled,
        Callback = function(value)
            Config.JumpControlEnabled = value
            
            if value then
                -- 开启跳跃控制时，自动开启主功能（如果未开启）
                if not Config.LoopEnabled then
                    Config.LoopEnabled = true
                    StartLoop()
                    mainToggle:Set(true)
                end
                SetupJumpControl()
                window:Notify({
                    Title = "快捷键已开启",
                    Content = "按跳跃键切换功能开关",
                    Duration = 2,
                })
            else
                -- 关闭跳跃控制
                if jumpConnection then
                    jumpConnection:Disconnect()
                    jumpConnection = nil
                end
                isJumpControlActive = false
                window:Notify({
                    Title = "快捷键已关闭",
                    Content = "跳跃控制已禁用",
                    Duration = 2,
                })
            end
        end,
    })

    -- ==================== UI美化标签页 ====================
    local uiTab = window:Tab({
        Title = "UI美化",
        IconThemed = true,
    })

    local uiSection = uiTab:Section({
        Title = "UI设置",
        Box = true,
        Opened = true,
    })

    uiSection:Slider({
        Title = "UI透明度",
        Desc = "调整UI背景透明度（背景图同步变化）",
        Value = {
            Min = 0,
            Max = 0.8,
            Default = Config.UITransparency,
        },
        Step = 0.01,
        IsTooltip = true,
        Callback = function(value)
            Config.UITransparency = value
            if window then
                window:SetBackgroundTransparency(value)
                window:SetBackgroundImageTransparency(value)
            end
        end,
    })

    uiSection:Slider({
        Title = "窗口宽度",
        Desc = "调整窗口宽度",
        Value = {
            Min = 400,
            Max = 1000,
            Default = CONFIG.WINDOW_WIDTH,
        },
        Step = 10,
        IsTooltip = true,
        Callback = function(value)
            if window then
                local currentSize = window.UIElements.Main.Size
                window:SetSize(UDim2.new(0, value, 0, currentSize.Y.Offset))
                CONFIG.WINDOW_WIDTH = value
            end
        end,
    })

    uiSection:Slider({
        Title = "窗口高度",
        Desc = "调整窗口高度",
        Value = {
            Min = 300,
            Max = 900,
            Default = CONFIG.WINDOW_HEIGHT,
        },
        Step = 10,
        IsTooltip = true,
        Callback = function(value)
            if window then
                local currentSize = window.UIElements.Main.Size
                window:SetSize(UDim2.new(0, currentSize.X.Offset, 0, value))
                CONFIG.WINDOW_HEIGHT = value
            end
        end,
    })

    uiSection:Toggle({
        Title = "雪花效果",
        Desc = "显示飘雪特效",
        Value = Config.SnowEnabled,
        Callback = function(value)
            toggleSnow(value)
        end,
    })

    local bgSection = uiTab:Section({
        Title = "自定义背景",
        Box = true,
        Opened = true,
    })

    bgInput = bgSection:Input({
        Title = "背景图链接",
        Desc = "输入新链接后点击下方按钮应用",
        Placeholder = "https://example.com/image.png",
        Value = "",
        Callback = function(value) end,
    })

    bgSection:Button({
        Title = "应用背景图",
        Desc = "使用输入框中的链接更换背景",
        Callback = function()
            local value = bgInput and bgInput.Value or ""
            if value and value ~= "" then
                if window then
                    window:SetBackgroundImage(value)
                    window:SetBackgroundImageTransparency(Config.UITransparency)
                    window:Notify({
                        Title = "背景已更新",
                        Content = "已更换为用户自定义背景图",
                        Duration = 2,
                    })
                end
            else
                window:Notify({
                    Title = "错误",
                    Content = "请输入有效的图片链接",
                    Duration = 2,
                })
            end
        end,
    })

    bgSection:Button({
        Title = "恢复默认背景",
        Desc = "恢复为脚本默认背景图",
        Callback = function()
            if bgInput then
                bgInput:Set("")
            end
            if window then
                window:SetBackgroundImage(DEFAULT_BG_IMAGE)
                window:SetBackgroundImageTransparency(Config.UITransparency)
                window:Notify({
                    Title = "背景已恢复",
                    Content = "已恢复默认背景图",
                    Duration = 1.5,
                })
            end
        end,
    })

    bgSection:Button({
        Title = "清除背景图",
        Desc = "切换为纯色背景",
        Callback = function()
            if bgInput then
                bgInput:Set("")
            end
            if window then
                window:SetBackgroundImage("")
                window:SetBackgroundImageTransparency(Config.UITransparency)
                window:Notify({
                    Title = "背景已清除",
                    Content = "已切换为纯色背景",
                    Duration = 1.5,
                })
            end
        end,
    })

    -- 初始化雪花
    task.spawn(function()
        task.wait(0.5)
        if Config.SnowEnabled then
            toggleSnow(true)
        end
    end)

    task.wait(0.5)
    window:SetBackgroundTransparency(Config.UITransparency)
    window:SetBackgroundImageTransparency(Config.UITransparency)

    return window
end

pcall(CreateUI)


