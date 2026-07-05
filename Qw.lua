-- УНИВЕРСАЛЬНЫЙ СПАВНЕР МАШИНЫ
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

-- Функция создания машины с нуля (без загрузки моделей)
local function createCustomCar(position)
    local car = Instance.new("Model")
    car.Name = "UniversalCar"
    
    -- ГЛАВНЫЕ ЧАСТИ
    local chassis = Instance.new("Part")
    chassis.Size = Vector3.new(6, 1.5, 12)
    chassis.Position = position
    chassis.BrickColor = BrickColor.new("Bright red")
    chassis.Material = Enum.Material.SmoothPlastic
    chassis.Anchored = false
    chassis.CanCollide = true
    chassis.Parent = car
    
    -- Кабина
    local cabin = Instance.new("Part")
    cabin.Size = Vector3.new(5, 1.5, 4)
    cabin.Position = position + Vector3.new(0, 1.75, -2)
    cabin.BrickColor = BrickColor.new("White")
    cabin.Material = Enum.Material.SmoothPlastic
    cabin.Anchored = false
    cabin.CanCollide = true
    cabin.Parent = car
    
    -- Крыша
    local roof = Instance.new("Part")
    roof.Size = Vector3.new(5, 0.8, 3.5)
    roof.Position = position + Vector3.new(0, 3, -2)
    roof.BrickColor = BrickColor.new("White")
    roof.Material = Enum.Material.SmoothPlastic
    roof.Anchored = false
    roof.CanCollide = true
    roof.Parent = car
    
    -- Бампер
    local bumper = Instance.new("Part")
    bumper.Size = Vector3.new(5, 0.8, 1)
    bumper.Position = position + Vector3.new(0, 0.3, 6.5)
    bumper.BrickColor = BrickColor.new("Dark grey")
    bumper.Material = Enum.Material.SmoothPlastic
    bumper.Anchored = false
    bumper.CanCollide = true
    bumper.Parent = car
    
    -- КОЛЁСА
    local wheelPositions = {
        {-2.8, -0.8, -4.5},
        {2.8, -0.8, -4.5},
        {-2.8, -0.8, 4.5},
        {2.8, -0.8, 4.5}
    }
    
    local wheels = {}
    for i, pos in ipairs(wheelPositions) do
        local wheel = Instance.new("Part")
        wheel.Size = Vector3.new(1.8, 1.8, 1.8)
        wheel.Position = position + Vector3.new(pos[1], pos[2], pos[3])
        wheel.BrickColor = BrickColor.new("Black")
        wheel.Material = Enum.Material.SmoothPlastic
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Orientation = Vector3.new(0, 0, 90)
        wheel.Anchored = false
        wheel.CanCollide = true
        wheel.Parent = car
        table.insert(wheels, wheel)
    end
    
    -- ФАРЫ
    local lightPositions = {{-1.8, 0.5, 6.2}, {1.8, 0.5, 6.2}}
    for _, pos in ipairs(lightPositions) do
        local light = Instance.new("Part")
        light.Size = Vector3.new(0.8, 0.5, 0.8)
        light.Position = position + Vector3.new(pos[1], pos[2], pos[3])
        light.BrickColor = BrickColor.new("Bright yellow")
        light.Material = Enum.Material.Neon
        light.Anchored = false
        light.CanCollide = true
        light.Parent = car
    end
    
    -- ЗАДНИЕ ФОНАРИ
    local tailPositions = {{-1.8, 0.5, -6.2}, {1.8, 0.5, -6.2}}
    for _, pos in ipairs(tailPositions) do
        local tail = Instance.new("Part")
        tail.Size = Vector3.new(0.8, 0.5, 0.8)
        tail.Position = position + Vector3.new(pos[1], pos[2], pos[3])
        tail.BrickColor = BrickColor.new("Bright red")
        tail.Material = Enum.Material.Neon
        tail.Anchored = false
        tail.CanCollide = true
        tail.Parent = car
    end
    
    -- СВАРКА ВСЕХ ЧАСТЕЙ
    local parts = car:GetChildren()
    for i = 2, #parts do
        local weld = Instance.new("Weld")
        weld.Part0 = chassis
        weld.Part1 = parts[i]
        weld.C0 = chassis.CFrame:Inverse() * parts[i].CFrame
        weld.Parent = chassis
    end
    
    -- СИДЕНЬЕ
    local seat = Instance.new("Seat")
    seat.Size = Vector3.new(3, 1, 2.5)
    seat.Position = position + Vector3.new(0, 1.5, -1)
    seat.BrickColor = BrickColor.new("Dark grey")
    seat.Material = Enum.Material.SmoothPlastic
    seat.Anchored = false
    seat.CanCollide = true
    seat.Parent = car
    
    local seatWeld = Instance.new("Weld")
    seatWeld.Part0 = chassis
    seatWeld.Part1 = seat
    seatWeld.C0 = chassis.CFrame:Inverse() * seat.CFrame
    seatWeld.Parent = chassis
    
    car.PrimaryPart = chassis
    return car, chassis, seat
end

-- СИСТЕМА УПРАВЛЕНИЯ
local function setupCarControls(car, chassis, seat)
    local player = game.Players.LocalPlayer
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Посадка в машину
    humanoid.Sit = true
    character:MoveTo(seat.Position)
    wait(0.3)
    humanoid.SeatPart = seat
    
    -- Параметры управления
    local speed = 0
    local maxSpeed = 150
    local acceleration = 15
    local brakeForce = 30
    local turnSpeed = 4
    local isDriving = true
    
    -- Подъем машины
    local raiseTween = game:GetService("TweenService"):Create(
        chassis,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad),
        {Position = chassis.Position + Vector3.new(0, 5, 0)}
    )
    raiseTween:Play()
    wait(0.5)
    
    -- Основной цикл
    game:GetService("RunService").RenderStepped:Connect(function()
        if not isDriving then return end
        if not chassis or not chassis.Parent then return end
        if not humanoid or humanoid.SeatPart ~= seat then
            isDriving = false
            return
        end
        
        local uis = game:GetService("UserInputService")
        local moveZ = 0
        local turn = 0
        
        if uis:IsKeyDown(Enum.KeyCode.W) then moveZ = -1 end
        if uis:IsKeyDown(Enum.KeyCode.S) then moveZ = 1 end
        if uis:IsKeyDown(Enum.KeyCode.A) then turn = -1 end
        if uis:IsKeyDown(Enum.KeyCode.D) then turn = 1 end
        
        -- ДВИЖЕНИЕ
        if moveZ ~= 0 then
            speed = speed + (acceleration * moveZ * 0.1)
        else
            speed = speed * 0.97 -- Трение
        end
        
        speed = math.clamp(speed, -brakeForce, maxSpeed)
        
        -- ПОВОРОТ
        if math.abs(speed) > 0.5 then
            local turnAngle = turn * turnSpeed * (math.abs(speed) / maxSpeed) * 0.05
            chassis.CFrame = chassis.CFrame * CFrame.Angles(0, turnAngle, 0)
        end
        
        -- ПЕРЕМЕЩЕНИЕ
        local moveVector = chassis.CFrame.LookVector * speed * 0.1
        chassis.CFrame = chassis.CFrame + moveVector
        
        -- ГРАВИТАЦИЯ И ФИЗИКА
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
        raycastParams.FilterDescendantsInstances = {car}
        
        local rayOrigin = chassis.Position + Vector3.new(0, 10, 0)
        local hit = workspace:Raycast(rayOrigin, Vector3.new(0, -20, 0), raycastParams)
        
        if hit then
            local groundY = hit.Position.Y + 1.5
            local currentY = chassis.Position.Y
            
            if currentY > groundY + 0.5 then
                chassis.CFrame = chassis.CFrame - Vector3.new(0, 0.8, 0)
            elseif currentY < groundY - 0.5 then
                chassis.CFrame = chassis.CFrame + Vector3.new(0, 0.8, 0)
            end
        end
        
        -- Синхронизация игрока
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            rootPart.CFrame = chassis.CFrame * CFrame.new(0, 2.5, -1)
        end
    end)
    
    -- ВЫХОД ИЗ МАШИНЫ
    game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.E and humanoid and humanoid.SeatPart == seat then
            isDriving = false
            humanoid.Sit = false
            humanoid.SeatPart = nil
            
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            if rootPart then
                rootPart.CFrame = chassis.CFrame * CFrame.new(0, 3, 10)
            end
            
            -- Удаление машины через 5 секунд
            game:GetService("Debris"):AddItem(car, 5)
            print("🚗 Выход из машины... Машина удалится через 5 секунд")
        end
    end)
end

-- GUI КНОПКА
local function createButton()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CarSpawnerGUI"
    screenGui.Parent = player:WaitForChild("PlayerGui")
    
    -- Фон кнопки
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 65)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame
    
    -- Сама кнопка
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 1, -10)
    button.Position = UDim2.new(0, 5, 0, 5)
    button.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
    button.Text = "🚗 СОЗДАТЬ МАШИНУ"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 18
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = button
    
    -- Анимация при наведении
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(80, 180, 255)
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
    end)
    
    return button
end

-- ГЛАВНАЯ ФУНКЦИЯ СПАВНА
local function spawnCar()
    local character = player.Character
    if not character then 
        warn("Персонаж не найден!")
        return 
    end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then 
        warn("RootPart не найден!")
        return 
    end
    
    -- Позиция спавна (перед игроком)
    local spawnPos = rootPart.Position + rootPart.CFrame.LookVector * 10
    spawnPos = Vector3.new(spawnPos.X, spawnPos.Y + 2, spawnPos.Z)
    
    -- Создаём машину
    local car, chassis, seat = createCustomCar(spawnPos)
    car.Parent = workspace
    
    print("🚗 Машина создана! Садимся...")
    
    -- Управление
    wait(0.5)
    setupCarControls(car, chassis, seat)
end

-- АКТИВАЦИЯ
local button = createButton()
button.MouseButton1Click:Connect(function()
    spawnCar()
    button.Text = "✅ МАШИНА ГОТОВА!"
    wait(2)
    button.Text = "🚗 СОЗДАТЬ МАШИНУ"
end)

print("✅ Универсальный спавнер машин загружен!")
print("Нажмите кнопку в левом верхнем углу чтобы создать машину")
print("Управление: W - вперёд, S - назад, A/D - поворот, E - выход")
