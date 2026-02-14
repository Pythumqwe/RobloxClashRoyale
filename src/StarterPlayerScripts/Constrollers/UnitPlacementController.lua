local Player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Enums = require(ReplicatedStorage.Enums)
local CardStats = require(ReplicatedStorage.Configs.CardStats)

local mouse = Player:GetMouse()

local UnitPlacementController = Knit.CreateController {Name = "UnitPlacementController"}

UnitPlacementController.previewModel = nil :: Model
UnitPlacementController.playerTeam = Enums.TeamType.Undefinded :: string
UnitPlacementController.previewRotation = 0 :: number
UnitPlacementController.cellSize = 4 :: number
UnitPlacementController.previewModelSize = 0 :: number
UnitPlacementController.arena = workspace:WaitForChild("Arena") :: Model
UnitPlacementController.grid = {} :: {}


-- 檢查遊戲是不是開始了
function UnitPlacementController:isGameStart(): boolean
    if self.playerTeam then return true end
    return false
end



-- 返回該玩家的隊伍區域的原點
function UnitPlacementController:origin(): Part
    if not self:isGameStart() then
        return
    end

    local side: Model = self.arena:WaitForChild(self.playerTeam .. "Side")
    local origin: Part = side:FindFirstChild("0")
    
    return origin
end


-- 設定預覽的模型
function UnitPlacementController:setup(model: Model, unitSize: number): ()
    if not self:isGameStart() then return end

    self.previewModel = model:Clone()
    self.previewModel:FindFirstChild("Humanoid"):Destroy()
    
    for _, part: Part in self.previewModel:QueryDescendants("BasePart") do
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.Transparency = 0.7
        part.Anchored = true
    end

    self.previewModel.Parent = workspace
    self.previewModelSize = unitSize
end



-- 預覽模型的中心以及占用的格子
function UnitPlacementController:displayCenter(unitSize: number): ()
    if not self:isGameStart() or not self.previewModel then return end

    local center: Part = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("Range"):Clone()
    local pivot = self.previewModel:GetPivot()
    
    local duration = 0.8
    local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
    local down = TweenService:Create(center.SelectionBox, info, {Transparency = 1})
    local up = TweenService:Create(center.SelectionBox, info, {Transparency = 0})

    up:Play()
    down.Completed:Connect(function()
        up:Play()
    end)
    up.Completed:Connect(function()
        down:Play()
    end)
    
    local x = pivot.Position.X
    local z = pivot.Position.Z
    local y = self:origin().Position.Y + self:origin().Size.Y / 2

    center.Size = Vector3.new(center.Size.X * unitSize, center.Size.Y, center.Size.Z * unitSize)
    center.Position = Vector3.new(x, y, z)
    center.Parent = self.previewModel
end


-- 改變是否顯示不可放置的區域
function UnitPlacementController:setUnplaceableAreaVisable(state: boolean)
    local unplaceableArea = self.playerTeam == Enums.TeamType.Blue 
        and workspace:WaitForChild("Arena"):WaitForChild("RedSide"):WaitForChild("UnplaceableArea")
        or workspace:WaitForChild("Arena"):WaitForChild("BlueSide"):WaitForChild("UnplaceableArea")
    
    unplaceableArea.SelectionBox.Visible = state
end


-- 取消預覽
function UnitPlacementController:cancel(): ()
    if self.previewModel then
        self.previewModel:Destroy()
    end

    self.previewModel = nil
    self.previewRotation = 0
    self.previewModelSize = 0
end


-- 滑鼠點擊檢查
function UnitPlacementController:raycast(): RaycastResult
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {self.previewModel}
    params.CollisionGroup = "PlacementRaycast"

    local mouseLocation = UserInputService:GetMouseLocation()
    local camera = workspace.CurrentCamera
    local ray = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)

    local distance = 500
    return workspace:Raycast(ray.Origin, ray.Direction * distance, params)
end


-- 將世界座標轉為格子索引
function UnitPlacementController:raycastResultToGrid(raycastResult: RaycastResult): {x: number, z: number}
    local origin = self:origin()
    local localPos = origin.CFrame:PointToObjectSpace(raycastResult.Position)

    return {
        x = math.round(-localPos.X / self.cellSize),
        z = math.round(-localPos.Z / self.cellSize)
    }
end

function UnitPlacementController:isRaycastOnTop(raycastResult: RaycastResult): boolean
    return raycastResult.Normal.Y > 0.9
end


-- 將滑鼠 raycast 的結果對齊格子
function UnitPlacementController:alignment(raycastResult: RaycastResult, unitSize: number): Vector3
    local origin = self:origin()

    local maxGrid = {x = 17, z = 13}
    local grid = self:raycastResultToGrid(raycastResult)
    local radius = (unitSize - 1) / 2
    local clampX = math.clamp(grid.x, radius, maxGrid.x - radius)
    local clampZ = math.clamp(grid.z, radius, maxGrid.z - radius)
    local alignedLocalPosition = Vector3.new(-clampX * self.cellSize, 0, -clampZ * self.cellSize)
    local world = origin.CFrame:PointToWorldSpace(alignedLocalPosition)

    return world
end


-- 預覽模行旋轉
function UnitPlacementController:rotate(): ()
    if not self:isGameStart() then return end

    local numValue = Instance.new("NumberValue")
    local originRotation = self.previewRotation
    local duration = 0.1
    local degree = 90

    local connection
    connection = numValue:GetPropertyChangedSignal("Value"):Connect(function()
        local num = numValue.Value
        self.previewRotation = originRotation + num * math.rad(degree)
    end)

    local rotation = TweenService:Create(numValue, TweenInfo.new(duration), {Value = 1})

    rotation.Completed:Once(function()
        connection:Disconnect()
        numValue:Destroy()
        rotation:Destroy()
    end)

    rotation:Play()
end


-- 初始化可放置位置的矩陣
function UnitPlacementController:initGrid(): ()
    local z = 13
    local x = 17

    -- init
    for i = 0, z do
        self.grid[i] = {}
        for j = 0, x do
            self.grid[i][j] = 0
        end
    end

    -- kingTower
    for i = 0, 3 do
        for j = 7, 10 do
            self.grid[i][j] = -1
        end
    end
    
    -- right, left tower
    for i = 4, 6 do
        for j = 2, 4 do
            self.grid[i][j] = -1
        end

        for j = 13, 15 do
            self.grid[i][j] = -1
        end
    end
end


-- 檢查 n x n 的範圍內有沒有其他障礙
function UnitPlacementController:hasObs(x: number, z: number, unitSize: number): boolean
    local radius = (unitSize - 1) / 2

    for _z = z - radius, z + radius do
        for _x = x - radius, x + radius do
            if not self.grid[_z] then return true end
            if not self.grid[_z][_x] then return true end
            if self.grid[_z][_x] ~= 0 then return true end
        end
    end

    return false
end


-- 放置單位
function UnitPlacementController:placeAt(placementService, cardGuiController): ()
    local index = cardGuiController.controlGui:WaitForChild("CardSelectBar"):GetAttribute("CurrentIndex")
    local location = self.previewModel:GetPivot()
    placementService:placeAt(index, location)
end


-- 每桢更新預覽模型位置
function UnitPlacementController:updatePreview(): ()
    if not self:isGameStart() or not self.previewModel then return end

    local result = self:raycast()

    if not result then return end
    if not result.Instance:HasTag(self.playerTeam .. "SideGrid") then return end
    if not self:isRaycastOnTop(result) then return end
    
    local grid = self:raycastResultToGrid(result)
    if self:hasObs(grid.x, grid.z, self.previewModelSize) then return end

    local height = self.previewModel:GetExtentsSize().Y
    local align = self:alignment(result, self.previewModelSize) + Vector3.new(0, height / 2, 0) + Vector3.new(0, self:origin().Size.Y / 2, 0)
    local final = CFrame.new(align) * CFrame.Angles(0, self.previewRotation, 0)

    self.previewModel:PivotTo(final)
end


-- 設定卡片選擇時的事件
function UnitPlacementController:setupCardInput(CardGuiController): ()
    local cardSelectBar = CardGuiController.controlGui:WaitForChild("CardSelectBar")
    cardSelectBar:GetAttributeChangedSignal("CurrentIndex"):Connect(function()
        self:cancel()
        
        local index = cardSelectBar:GetAttribute("CurrentIndex")
        if index == -1 then 
            self:setUnplaceableAreaVisable(false) 
            return 
        end

        local name = CardGuiController.currentCards[index]
        local stats = CardStats[name]

        self:setup(ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Previews"):WaitForChild(name), stats.UnitSize)
        self:displayCenter(self.previewModelSize)
        self:setUnplaceableAreaVisable(true)
    end)
end


function UnitPlacementController:KnitInit()
    self:initGrid()
end


function UnitPlacementController:KnitStart()
    local CardGuiController = Knit.GetController("CardGuiController")
    local MatchService = Knit.GetService("MatchService")
    local PlacementService = Knit.GetService("PlacementService")

    RunService.RenderStepped:Connect(function(deltaTime)
        self:updatePreview()
    end)

    MatchService.onPrepare:Connect(function(team)
        self.playerTeam = team
    end)

    mouse.Button1Down:Connect(function()
        if not self:isGameStart() or not self.previewModel then return end
        self:placeAt(PlacementService, CardGuiController)
        
        local connection
        connection = PlacementService.onPlaceCompleted:Connect(function(success)
            connection:Disconnect()
            if success == Enums.PlacementResult.Failed then warn("Not Enough Energy") return end
            
            self:cancel()
            self:setUnplaceableAreaVisable(false)
        end)       
    end)

    UserInputService.InputBegan:Connect(function(input, event)
        if event then return end

        if input.KeyCode == Enum.KeyCode.R then
            self:rotate()
        end

        if input.KeyCode == Enum.KeyCode.Q then
            self:cancel()
        end
    end)

    self:setupCardInput(CardGuiController)
end

return UnitPlacementController