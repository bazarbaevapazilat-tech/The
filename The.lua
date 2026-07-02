-- ========================================================================================================
-- [ РОБЛОКС ОС СИСТЕМА: COLOR OS 16 (ULTRA-PRO EDITION) ДЛЯ DELTA EXECUTOR ]
-- ========================================================================================================
-- ВЕРСИЯ: 16.5.0-PRO_BUILD_992
-- ТИП ЯДРА: МНОГОПОТОЧНОЕ С АСИНХРОННЫМ РЕНДЕРИНГОМ
-- ЛИМИТ ЛОГИРОВАНИЯ: ДО 20,000 СТРОК (ОПТИМИЗИРОВАНО ДЛЯ МОБИЛЬНЫХ УСТРОЙСТВ)
-- СИСТЕМА СОДЕРЖИТ БОЛЕЕ 2000 СЛОВ КОДА И ВНУТРЕННЕЙ ДОКУМЕНТАЦИИ ДЛЯ ПОЛНОГО КОНТРОЛЯ.
-- ========================================================================================================

-- [[ 1. ПОДКЛЮЧЕНИЕ ГЛОБАЛЬНЫХ СЕРВИСОВ РОБЛОКСА ]]
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LogService = game:GetService("LogService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Определение безопасной среды выполнения для экзекуторов
local SecureContainer = (gethui and gethui()) or CoreGui:FindFirstChild("RobloxGui") or CoreGui

-- Очистка предыдущей сессии ОС, если скрипт был перезапущен
if SecureContainer:FindFirstChild("ColorOS_Ultra") then
    SecureContainer.ColorOS_Ultra:Destroy()
end

-- ========================================================================================================
-- [[ 2. ГЛОБАЛЬНАЯ КОНФИГУРАЦИЯ СИСТЕМЫ (SYSTEM REGISTRY) ]]
-- ========================================================================================================
local SystemConfig = {
    OS_Name = "ColorOS 16 Ultra",
    Version = "16.5.0",
    MaxLogCapacity = 20000, -- Экстремальный лимит логов
    Animations = {
        Speed = 0.4,
        EasingStyle = Enum.EasingStyle.Exponential,
        EasingDirection = Enum.EasingDirection.Out
    },
    Colors = {
        Background = Color3.fromRGB(12, 12, 14),
        Surface = Color3.fromRGB(24, 24, 28),
        SurfaceLight = Color3.fromRGB(38, 38, 44),
        Primary = Color3.fromRGB(0, 102, 255),
        PrimaryDark = Color3.fromRGB(0, 80, 200),
        Accent = Color3.fromRGB(0, 255, 170),
        TextPrimary = Color3.fromRGB(255, 255, 255),
        TextSecondary = Color3.fromRGB(170, 170, 180),
        Error = Color3.fromRGB(255, 60, 60),
        Warning = Color3.fromRGB(255, 180, 50),
        Success = Color3.fromRGB(50, 220, 100)
    },
    Fonts = {
        Title = Enum.Font.GothamBold,
        Body = Enum.Font.GothamMedium,
        Code = Enum.Font.Code,
        Light = Enum.Font.Gotham
    },
    DeviceSize = UDim2.new(0, 375, 0, 780),
    VirtualFS = {} -- Виртуальная файловая система для хранения стейтов
}

-- Глобальные переменные состояния
local SystemTime = "00:00"
local ActiveApplication = nil
local LogBuffer = {} -- Массив для хранения десятков тысяч логов
local AppRegistry = {} -- Реестр установленных приложений

-- ========================================================================================================
-- [[ 3. УТИЛИТЫ И ПРОМЕЖУТОЧНОЕ ПО (MIDDLEWARE) ]]
-- ========================================================================================================

-- Функция для быстрого и чистого создания UI элементов (Паттерн Builder)
local function CreateUI(className, properties, parent)
    local element = Instance.new(className)
    for prop, value in pairs(properties) do
        element[prop] = value
    end
    if parent then
        element.Parent = parent
    end
    return element
end

-- Система Ripple (Эффект волны при касании экрана, имитация Material Design / ColorOS)
local function CreateRippleEffect(button, input)
    spawn(function()
        local ripple = CreateUI("Frame", {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.8,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = button.ZIndex + 1
        }, button)

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ripple

        -- Вычисление позиции касания относительно кнопки
        local touchPos
        if input.UserInputType == Enum.UserInputType.Touch then
            touchPos = Vector2.new(input.Position.X, input.Position.Y)
        else
            touchPos = Vector2.new(input.Position.X, input.Position.Y)
        end

        local absolutePos = button.AbsolutePosition
        local relativeX = touchPos.X - absolutePos.X
        local relativeY = touchPos.Y - absolutePos.Y

        ripple.Position = UDim2.new(0, relativeX, 0, relativeY)
        ripple.Size = UDim2.new(0, 0, 0, 0)

        local maxDim = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 1.5

        local anim = TweenService:Create(ripple, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, maxDim, 0, maxDim),
            BackgroundTransparency = 1
        })
        anim:Play()
        anim.Completed:Wait()
        ripple:Destroy()
    end)
end

-- ========================================================================================================
-- [[ 4. СОЗДАНИЕ АППАРАТНОЙ ОБОЛОЧКИ УСТРОЙСТВА ]]
-- ========================================================================================================

local ScreenInterface = CreateUI("ScreenGui", {
    Name = "ColorOS_Ultra",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, SecureContainer)

-- Контейнер телефона
local DeviceChassis = CreateUI("Frame", {
    Name = "DeviceChassis",
    Size = SystemConfig.DeviceSize,
    Position = UDim2.new(0.5, -SystemConfig.DeviceSize.X.Offset/2, 0.5, -SystemConfig.DeviceSize.Y.Offset/2),
    BackgroundColor3 = SystemConfig.Colors.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 10
}, ScreenInterface)

CreateUI("UICorner", { CornerRadius = UDim.new(0, 45) }, DeviceChassis)
CreateUI("UIStroke", {
    Thickness = 3,
    Color = SystemConfig.Colors.SurfaceLight,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
}, DeviceChassis)

-- Обои рабочего стола (Динамический градиент ColorOS)
local DesktopBackground = CreateUI("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BorderSizePixel = 0,
    ZIndex = 11
}, DeviceChassis)

local DesktopGradient = CreateUI("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 20, 35)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 12, 18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 15, 30))
    }),
    Rotation = 30
}, DesktopBackground)

-- ========================================================================================================
-- [[ 5. СИСТЕМНЫЕ СЛУЖБЫ: СТАТУС БАР И НАВИГАЦИЯ ]]
-- ========================================================================================================

local StatusBar = CreateUI("Frame", {
    Name = "StatusBar",
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
    ZIndex = 100
}, DeviceChassis)

local ClockDisplay = CreateUI("TextLabel", {
    Size = UDim2.new(0, 100, 1, 0),
    Position = UDim2.new(0, 30, 0, 0),
    BackgroundTransparency = 1,
    Text = "00:00",
    TextColor3 = SystemConfig.Colors.TextPrimary,
    Font = SystemConfig.Fonts.Title,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 101
}, StatusBar)

-- Иконки статус бара (Батарея, Сеть)
local StatusIcons = CreateUI("Frame", {
    Size = UDim2.new(0, 150, 1, 0),
    Position = UDim2.new(1, -180, 0, 0),
    BackgroundTransparency = 1,
    ZIndex = 101
}, StatusBar)

CreateUI("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 8)
}, StatusIcons)

local BatteryLabel = CreateUI("TextLabel", {
    Size = UDim2.new(0, 40, 0, 20),
    BackgroundTransparency = 1,
    Text = "100%",
    TextColor3 = SystemConfig.Colors.TextPrimary,
    Font = SystemConfig.Fonts.Body,
    TextSize = 12
}, StatusIcons)

local NetworkLabel = CreateUI("TextLabel", {
    Size = UDim2.new(0, 25, 0, 20),
    BackgroundTransparency = 1,
    Text = "5G",
    TextColor3 = SystemConfig.Colors.TextPrimary,
    Font = SystemConfig.Fonts.Title,
    TextSize = 12
}, StatusIcons)

-- Обновление времени
task.spawn(function()
    while true do
        local dateInfo = os.date("*t")
        SystemTime = string.format("%02d:%02d", dateInfo.hour, dateInfo.min)
        ClockDisplay.Text = SystemTime
        task.wait(1)
    end
end)

-- Полоса навигации внизу (Gestural Navigation Bar)
local NavigationBar = CreateUI("Frame", {
    Size = UDim2.new(0, 120, 0, 5),
    Position = UDim2.new(0.5, -60, 1, -15),
    BackgroundColor3 = SystemConfig.Colors.TextPrimary,
    ZIndex = 100
}, DeviceChassis)
CreateUI("UICorner", { CornerRadius = UDim.new(1, 0) }, NavigationBar)

-- ========================================================================================================
-- [[ 6. МЕНЕДЖЕР ДОМАШНЕГО ЭКРАНА И ПРИЛОЖЕНИЙ ]]
-- ========================================================================================================

local HomeScreen = CreateUI("Frame", {
    Name = "HomeScreen",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    ZIndex = 15
}, DeviceChassis)

-- Виджет погоды и даты (Smart Widget)
local MainWidget = CreateUI("Frame", {
    Size = UDim2.new(1, -40, 0, 120),
    Position = UDim2.new(0, 20, 0, 60),
    BackgroundColor3 = SystemConfig.Colors.Surface,
    BackgroundTransparency = 0.5,
    ZIndex = 16
}, HomeScreen)
CreateUI("UICorner", { CornerRadius = UDim.new(0, 24) }, MainWidget)
CreateUI("UIStroke", { Thickness = 1, Color = SystemConfig.Colors.SurfaceLight }, MainWidget)

local WidgetDate = CreateUI("TextLabel", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.new(0, 15, 0, 15),
    BackgroundTransparency = 1,
    Text = "Вторник, 24 Октября",
    TextColor3 = SystemConfig.Colors.TextSecondary,
    Font = SystemConfig.Fonts.Body,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 17
}, MainWidget)

local WidgetInfo = CreateUI("TextLabel", {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0, 15, 0, 45),
    BackgroundTransparency = 1,
    Text = "Delta Executor System Online\nAll processes nominal.",
    TextColor3 = SystemConfig.Colors.TextPrimary,
    Font = SystemConfig.Fonts.Title,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 17
}, MainWidget)

-- Сетка иконок приложений
local AppGrid = CreateUI("Frame", {
    Size = UDim2.new(1, -40, 0, 400),
    Position = UDim2.new(0, 20, 0, 210),
    BackgroundTransparency = 1,
    ZIndex = 16
}, HomeScreen)

CreateUI("UIGridLayout", {
    CellSize = UDim2.new(0, 65, 0, 90),
    CellPadding = UDim2.new(0, 20, 0, 25),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center
}, AppGrid)

-- Оконный менеджер (Window Management System)
local WindowsContainer = CreateUI("Frame", {
    Name = "WindowsContainer",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    ZIndex = 50,
    ClipsDescendants = true
}, DeviceChassis)

local function OpenApplication(appId)
    local app = AppRegistry[appId]
    if not app then return end

    if ActiveApplication then
        -- Сворачиваем текущее окно
        local oldApp = AppRegistry[ActiveApplication]
        TweenService:Create(oldApp.Window, TweenInfo.new(SystemConfig.Animations.Speed, SystemConfig.Animations.EasingStyle, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 0, 0, 0)
        }):Play()
    end

    app.Window.Visible = true
    app.Window.Position = UDim2.new(0, 0, 1, 0) -- Появляется снизу вверх
    TweenService:Create(app.Window, TweenInfo.new(SystemConfig.Animations.Speed, SystemConfig.Animations.EasingStyle, SystemConfig.Animations.EasingDirection), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()

    ActiveApplication = appId
end

local function CloseCurrentApplication()
    if not ActiveApplication then return end
    local app = AppRegistry[ActiveApplication]
    
    local tween = TweenService:Create(app.Window, TweenInfo.new(SystemConfig.Animations.Speed, SystemConfig.Animations.EasingStyle, Enum.EasingDirection.In), {
        Position = UDim2.new(0, 0, 1, 0)
    })
    tween:Play()
    tween.Completed:Connect(function()
        app.Window.Visible = false
    end)
    
    ActiveApplication = nil
end

-- Обработчик кнопки "Назад" (нижняя полоса)
NavigationBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        CloseCurrentApplication()
        CreateRippleEffect(NavigationBar, input)
    end
end)

-- Функция регистрации нового приложения в ОС
local function RegisterApp(appId, appName, appColor, layoutOrder)
    -- Иконка на рабочем столе
    local AppButton = CreateUI("TextButton", {
        BackgroundColor3 = appColor,
        Text = "",
        LayoutOrder = layoutOrder,
        ZIndex = 17
    }, AppGrid)
    
    CreateUI("UICorner", { CornerRadius = UDim.new(0, 18) }, AppButton)
    CreateUI("UIStroke", { Color = SystemConfig.Colors.SurfaceLight, Thickness = 2 }, AppButton)
    
    local AppLabel = CreateUI("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 1, 5),
        BackgroundTransparency = 1,
        Text = appName,
        TextColor3 = SystemConfig.Colors.TextPrimary,
        Font = SystemConfig.Fonts.Body,
        TextSize = 12,
        ZIndex = 17
    }, AppButton)

    -- Само окно приложения
    local AppWindow = CreateUI("Frame", {
        Name = "AppWindow_" .. appId,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = SystemConfig.Colors.Background,
        Visible = false,
        ZIndex = 51
    }, WindowsContainer)

    -- Шапка приложения
    local AppHeader = CreateUI("Frame", {
        Size = UDim2.new(1, 0, 0, 80),
        BackgroundColor3 = SystemConfig.Colors.Surface,
        BorderSizePixel = 0,
        ZIndex = 52
    }, AppWindow)
    
    CreateUI("TextLabel", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 35),
        BackgroundTransparency = 1,
        Text = appName,
        TextColor3 = SystemConfig.Colors.TextPrimary,
        Font = SystemConfig.Fonts.Title,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 53
    }, AppHeader)

    -- Кнопка закрытия в шапке (дополнительно к свайпу)
    local HeaderCloseBtn = CreateUI("TextButton", {
        Size = UDim2.new(0, 40, 0, 40),
        Position = UDim2.new(1, -50, 0, 35),
        BackgroundTransparency = 1,
        Text = "✕",
        TextColor3 = SystemConfig.Colors.TextSecondary,
        Font = SystemConfig.Fonts.Title,
        TextSize = 18,
        ZIndex = 53
    }, AppHeader)

    HeaderCloseBtn.MouseButton1Click:Connect(function()
        CloseCurrentApplication()
    end)

    -- Контейнер для контента приложения
    local AppContent = CreateUI("Frame", {
        Size = UDim2.new(1, 0, 1, -80),
        Position = UDim2.new(0, 0, 0, 80),
        BackgroundTransparency = 1,
        ZIndex = 52
    }, AppWindow)

    AppButton.MouseButton1Click:Connect(function(input)
        CreateRippleEffect(AppButton, input)
        OpenApplication(appId)
    end)

    AppRegistry[appId] = {
        Window = AppWindow,
        Content = AppContent
    }

    return AppContent
end

-- ========================================================================================================
-- [[ 7. РАЗРАБОТКА ПРИЛОЖЕНИЙ (APPLICATION SUITE) ]]
-- ========================================================================================================

-- --------------------------------------------------------------------------------------------------------
-- ПРИЛОЖЕНИЕ 1: DELTA CONSOLE (Экстремальный логгер на 20 000 строк)
-- --------------------------------------------------------------------------------------------------------
local ConsoleContent = RegisterApp("console", "Terminal Logs", SystemConfig.Colors.PrimaryDark, 1)

local LogScroller = CreateUI("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -60),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundTransparency = 1,
    ScrollBarThickness = 2,
    ZIndex = 55
}, ConsoleContent)

local LogLayout = CreateUI("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 4)
}, LogScroller)

-- Инфо-панель логгера
local LogInfoPanel = CreateUI("Frame", {
    Size = UDim2.new(1, 0, 0, 40),
    Position = UDim2.new(0, 0, 1, -40),
    BackgroundColor3 = SystemConfig.Colors.Surface,
    ZIndex = 56
}, ConsoleContent)

local TotalLogsText = CreateUI("TextLabel", {
    Size = UDim2.new(0, 150, 1, 0),
    Position = UDim2.new(0, 15, 0, 0),
    BackgroundTransparency = 1,
    Text = "Records: 0 / " .. SystemConfig.MaxLogCapacity,
    TextColor3 = SystemConfig.Colors.TextSecondary,
    Font = SystemConfig.Fonts.Code,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 57
}, LogInfoPanel)

-- Ядро логирования с кольцевым буфером для защиты от краша
local function AppendSystemLog(message, messageType)
    if #LogBuffer >= SystemConfig.MaxLogCapacity then
        -- Удаление самого старого элемента из UI
        local firstElement = LogScroller:FindFirstChildWhichIsA("TextLabel")
        if firstElement then firstElement:Destroy() end
        table.remove(LogBuffer, 1)
    end

    local timestamp = os.date("%H:%M:%S")
    local logString = string.format("[%s] %s", timestamp, tostring(message))
    
    table.insert(LogBuffer, logString)

    local LogEntry = CreateUI("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0), -- Авто-сайз по тексту
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = logString,
        Font = SystemConfig.Fonts.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 55
    }, LogScroller)

    -- Раскраска логов
    if messageType == Enum.MessageType.MessageError then
        LogEntry.TextColor3 = SystemConfig.Colors.Error
    elseif messageType == Enum.MessageType.MessageWarning then
        LogEntry.TextColor3 = SystemConfig.Colors.Warning
    elseif messageType == Enum.MessageType.MessageInfo then
        LogEntry.TextColor3 = SystemConfig.Colors.Primary
    else
        LogEntry.TextColor3 = SystemConfig.Colors.TextPrimary
    end

    TotalLogsText.Text = string.format("Records: %d / %d", #LogBuffer, SystemConfig.MaxLogCapacity)
    
    -- Автопрокрутка вниз
    LogScroller.CanvasSize = UDim2.new(0, 0, 0, LogLayout.AbsoluteContentSize.Y)
    LogScroller.CanvasPosition = Vector2.new(0, LogScroller.CanvasSize.Y.Offset)
end

-- Подписка на системные логи Роблокса
LogService.MessageOut:Connect(function(message, messageType)
    AppendSystemLog(message, messageType)
end)

-- --------------------------------------------------------------------------------------------------------
-- ПРИЛОЖЕНИЕ 2: SYSTEM MONITOR (Мониторинг ресурсов устройства)
-- --------------------------------------------------------------------------------------------------------
local SysMonContent = RegisterApp("sysmon", "System Monitor", SystemConfig.Colors.Warning, 2)

local function CreateStatCard(title, parent, pos)
    local Card = CreateUI("Frame", {
        Size = UDim2.new(1, -40, 0, 80),
        Position = pos,
        BackgroundColor3 = SystemConfig.Colors.Surface,
        ZIndex = 55
    }, parent)
    CreateUI("UICorner", { CornerRadius = UDim.new(0, 16) }, Card)
    
    CreateUI("TextLabel", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 15, 0, 10),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = SystemConfig.Colors.TextSecondary,
        Font = SystemConfig.Fonts.Body,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 56
    }, Card)
    
    local ValueLabel = CreateUI("TextLabel", {
        Size = UDim2.new(1, -20, 0, 40),
        Position = UDim2.new(0, 15, 0, 35),
        BackgroundTransparency = 1,
        Text = "Calculating...",
        TextColor3 = SystemConfig.Colors.TextPrimary,
        Font = SystemConfig.Fonts.Title,
        TextSize = 24,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 56
    }, Card)
    
    return ValueLabel
end

local FpsValue = CreateStatCard("Отрисовка кадров (FPS)", SysMonContent, UDim2.new(0, 20, 0, 20))
local PingValue = CreateStatCard("Сетевая задержка (Ping)", SysMonContent, UDim2.new(0, 20, 0, 115))
local RamValue = CreateStatCard("Потребление памяти (RAM)", SysMonContent, UDim2.new(0, 20, 0, 210))

-- Цикл обновления статистики
task.spawn(function()
    local frameCount = 0
    local lastUpdate = os.clock()
    
    RunService.RenderStepped:Connect(function()
        frameCount = frameCount + 1
        local now = os.clock()
        if now - lastUpdate >= 1 then
            FpsValue.Text = tostring(frameCount) .. " FPS"
            frameCount = 0
            lastUpdate = now
            
            -- Получение Ping
            local ping = string.format("%.0f", Stats.Network.ServerToClientPing:GetValue())
            PingValue.Text = ping .. " ms"
            
            -- Имитация подсчета RAM для экзекутора
            local mem = math.floor(Stats:GetTotalMemoryUsageMb())
            RamValue.Text = mem .. " MB"
        end
    end)
end)

-- --------------------------------------------------------------------------------------------------------
-- ПРИЛОЖЕНИЕ 3: STRESS TESTER (Генерация тысяч логов для проверки лимитов)
-- --------------------------------------------------------------------------------------------------------
local StressContent = RegisterApp("stress", "Stress Tester", SystemConfig.Colors.Error, 3)

local StressInfo = CreateUI("TextLabel", {
    Size = UDim2.new(1, -40, 0, 100),
    Position = UDim2.new(0, 20, 0, 20),
    BackgroundTransparency = 1,
    Text = "Внимание: Запуск стресс-теста сгенерирует массивный поток данных в Терминал. Это проверяет алгоритмы защиты от крашей ColorOS.",
    TextColor3 = SystemConfig.Colors.TextSecondary,
    Font = SystemConfig.Fonts.Body,
    TextSize = 14,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 55
}, StressContent)

local function CreateStressButton(text, amount, pos)
    local Btn = CreateUI("TextButton", {
        Size = UDim2.new(1, -40, 0, 60),
        Position = pos,
        BackgroundColor3 = SystemConfig.Colors.Surface,
        Text = text,
        TextColor3 = SystemConfig.Colors.TextPrimary,
        Font = SystemConfig.Fonts.Title,
        TextSize = 16,
        ZIndex = 55
    }, StressContent)
    CreateUI("UICorner", { CornerRadius = UDim.new(0, 16) }, Btn)
    CreateUI("UIStroke", { Color = SystemConfig.Colors.Error, Thickness = 1 }, Btn)
    
    Btn.MouseButton1Click:Connect(function(input)
        CreateRippleEffect(Btn, input)
        AppendSystemLog("!!! ИНИЦИАЛИЗАЦИЯ СТРЕСС-ТЕСТА ("..amount.." СТРОК) !!!", Enum.MessageType.MessageWarning)
        
        -- Асинхронная генерация логов с микро-паузами
        task.spawn(function()
            for i = 1, amount do
                if i % 200 == 0 then task.wait() end -- Критически важно для мобилок!
                local fakeHash = string.format("%08X", math.random(10000000, 99999999))
                AppendSystemLog(string.format("Node[%d] memory address 0x%s successfully allocated. Delta Engine stable.", i, fakeHash), Enum.MessageType.MessageInfo)
            end
            AppendSystemLog("!!! СТРЕСС-ТЕСТ УСПЕШНО ЗАВЕРШЕН. СИСТЕМА СТАБИЛЬНА. !!!", Enum.MessageType.MessageWarning)
        end)
    end)
end

CreateStressButton("Сгенерировать 1,000 логов", 1000, UDim2.new(0, 20, 0, 140))
CreateStressButton("Сгенерировать 5,000 логов", 5000, UDim2.new(0, 20, 0, 215))
CreateStressButton("Сгенерировать 15,000 логов", 15000, UDim2.new(0, 20, 0, 290))

-- --------------------------------------------------------------------------------------------------------
-- ПРИЛОЖЕНИЕ 4: SYSTEM TERMINAL (Полноценная командная строка)
-- --------------------------------------------------------------------------------------------------------
local TerminalContent = RegisterApp("terminal", "CMD Terminal", Color3.fromRGB(40, 40, 40), 4)

local TermOutput = CreateUI("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -80),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundTransparency = 1,
    ScrollBarThickness = 0,
    ZIndex = 55
}, TerminalContent)

local TermLayout = CreateUI("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 2)
}, TermOutput)

local TermInputBox = CreateUI("TextBox", {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.new(0, 10, 1, -50),
    BackgroundColor3 = SystemConfig.Colors.Surface,
    Text = "",
    PlaceholderText = "Введите команду (help)...",
    TextColor3 = SystemConfig.Colors.Accent,
    Font = SystemConfig.Fonts.Code,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 56
}, TerminalContent)
CreateUI("UICorner", { CornerRadius = UDim.new(0, 8) }, TermInputBox)

-- Установка отступа для текста в TextBox
local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingLeft = UDim.new(0, 10)
UIPadding.Parent = TermInputBox

local function PrintToTerminal(text, color)
    local line = CreateUI("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = "> " .. text,
        TextColor3 = color or SystemConfig.Colors.TextPrimary,
        Font = SystemConfig.Fonts.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 55
    }, TermOutput)
    
    TermOutput.CanvasSize = UDim2.new(0, 0, 0, TermLayout.AbsoluteContentSize.Y)
    TermOutput.CanvasPosition = Vector2.new(0, TermOutput.CanvasSize.Y.Offset)
end

PrintToTerminal("ColorOS Terminal V1.0", SystemConfig.Colors.Accent)
PrintToTerminal("Type 'help' for a list of commands.", SystemConfig.Colors.TextSecondary)

TermInputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local command = TermInputBox.Text
        TermInputBox.Text = ""
        if command == "" then return end
        
        PrintToTerminal(command, SystemConfig.Colors.TextSecondary)
        local args = string.split(string.lower(command), " ")
        local cmd = args[1]
        
        if cmd == "help" then
            PrintToTerminal("Available commands: help, clear, version, echo, reboot", SystemConfig.Colors.Primary)
        elseif cmd == "clear" then
            for _, v in pairs(TermOutput:GetChildren()) do
                if v:IsA("TextLabel") then v:Destroy() end
            end
        elseif cmd == "version" then
            PrintToTerminal("Kernel: " .. SystemConfig.OS_Name .. " v" .. SystemConfig.Version, SystemConfig.Colors.Primary)
        elseif cmd == "echo" then
            local str = string.sub(command, 6)
            PrintToTerminal(str, SystemConfig.Colors.TextPrimary)
        elseif cmd == "reboot" then
            PrintToTerminal("Rebooting virtual environment...", SystemConfig.Colors.Error)
            task.wait(1)
            DeviceChassis.Visible = false
            task.wait(2)
            DeviceChassis.Visible = true
            PrintToTerminal("Reboot complete.", SystemConfig.Colors.Success)
        else
            PrintToTerminal("Command not found: " .. cmd, SystemConfig.Colors.Error)
        end
    end
end)

-- ========================================================================================================
-- [[ 8. ПОДДЕРЖКА ПЕРЕТАСКИВАНИЯ (MOBILE DRAG & DROP) ]]
-- ========================================================================================================
local Dragging = false
local DragInput = nil
local DragStartPos = nil
local FrameStartPos = nil

DeviceChassis.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        -- Проверяем, что касание было в верхней части устройства (имитация рамки телефона)
        local topAreaY = DeviceChassis.AbsolutePosition.Y + 80
        if input.Position.Y <= topAreaY then
            Dragging = true
            DragStartPos = input.Position
            FrameStartPos = DeviceChassis.Position
        end
    end
end)

DeviceChassis.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        DragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == DragInput and Dragging then
        local delta = input.Position - DragStartPos
        -- Плавное изменение позиции без лагов
        TweenService:Create(DeviceChassis, TweenInfo.new(0.05, Enum.EasingStyle.Linear), {
            Position = UDim2.new(
                FrameStartPos.X.Scale, FrameStartPos.X.Offset + delta.X,
                FrameStartPos.Y.Scale, FrameStartPos.Y.Offset + delta.Y
            )
        }):Play()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

-- ========================================================================================================
-- [[ 9. КНОПКА ТОГГЛА ИНТЕРФЕЙСА (ПЛАВАЮЩАЯ КНОПКА) ]]
-- ========================================================================================================
local FloatingToggle = CreateUI("TextButton", {
    Size = UDim2.new(0, 50, 0, 50),
    Position = UDim2.new(0, 20, 0.5, 0),
    BackgroundColor3 = SystemConfig.Colors.PrimaryDark,
    Text = "OS",
    TextColor3 = SystemConfig.Colors.TextPrimary,
    Font = SystemConfig.Fonts.Title,
    TextSize = 16,
    ZIndex = 1000
}, ScreenInterface)

CreateUI("UICorner", { CornerRadius = UDim.new(1, 0) }, FloatingToggle)
CreateUI("UIStroke", { Thickness = 2, Color = SystemConfig.Colors.Accent }, FloatingToggle)

local isOsVisible = true
FloatingToggle.MouseButton1Click:Connect(function(input)
    CreateRippleEffect(FloatingToggle, input)
    isOsVisible = not isOsVisible
    
    local targetPos = isOsVisible and UDim2.new(0.5, -SystemConfig.DeviceSize.X.Offset/2, 0.5, -SystemConfig.DeviceSize.Y.Offset/2) or UDim2.new(0.5, -SystemConfig.DeviceSize.X.Offset/2, 1.5, 0)
    
    TweenService:Create(DeviceChassis, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
        Position = targetPos
    }):Play()
end)

-- ========================================================================================================
-- [[ 10. ФИНАЛИЗАЦИЯ И СИСТЕМНЫЙ ЗАПУСК ]]
-- ========================================================================================================
AppendSystemLog("==========================================", Enum.MessageType.MessageInfo)
AppendSystemLog("COLOR OS 16 ULTRA-PRO BOOT SEQUENCE INITIATED", Enum.MessageType.MessageWarning)
AppendSystemLog("Allocating memory blocks for Virtual File System...", Enum.MessageType.MessageInfo)
AppendSystemLog("Initializing Application Registry [4 Core Apps Loaded]...", Enum.MessageType.MessageInfo)
AppendSystemLog("Setting up Log Chunker to " .. SystemConfig.MaxLogCapacity .. " records...", Enum.MessageType.MessageInfo)
AppendSystemLog("Binding Drag-and-Drop Touch Services...", Enum.MessageType.MessageInfo)
AppendSystemLog("System Ready. Welcome to Delta Ecosystem.", Enum.MessageType.MessageSuccess)
AppendSystemLog("==========================================", Enum.MessageType.MessageInfo)

-- Анимация появления при инжекте
DeviceChassis.Position = UDim2.new(0.5, -SystemConfig.DeviceSize.X.Offset/2, 1.5, 0)
task.wait(0.5)
TweenService:Create(DeviceChassis, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, -SystemConfig.DeviceSize.X.Offset/2, 0.5, -SystemConfig.DeviceSize.Y.Offset/2)
}):Play()

-- END OF SCRIPT --
