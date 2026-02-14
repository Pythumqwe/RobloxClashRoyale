local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Cards = require(ReplicatedStorage.Configs.Cards)
local Enums = require(ReplicatedStorage.Enums)
local Signal = require(ReplicatedStorage.Packages.Signal)
local CardStats = require(ReplicatedStorage.Configs.CardStats)

local PlacementService = Knit.CreateService {
    Name = "PlacementService",
    Client = {
        onPlaceCompleted = Knit.CreateSignal()
    }
}
PlacementService.onPlaceCompleted = Signal.new()
PlacementService.area = {
    blue = {},
    red = {}
}

function PlacementService:placeAt(
    player: Player,
    index: number,
    location: CFrame
): ()
    local DeckService = Knit.GetService("DeckService")
    local MatchService = Knit.GetService("MatchService")
    local EnergyService = Knit.GetService("EnergyService")

    if not MatchService.isStart then return end

    local activiyCards = DeckService:getActivityCards(player)
    local name = activiyCards[index]
    local unit = Cards[name].new(player)
    if not unit then return end

    -- TODO 驗證客戶端傳來的位置是否是合法的, 是否有足夠聖水, 如果沒有就觸發失敗的 onPlaceCompleted 事件
    -- 驗證能量足夠
    if not EnergyService:spendEnergy(player, CardStats[name].Cost) then
        self.Client.onPlaceCompleted:Fire(player, Enums.PlacementResult.Failed)
        self.onPlaceCompleted:Fire(player, index, Enums.PlacementResult.Failed)
        return
    end
    
    unit.model.Parent = workspace:WaitForChild("Arena"):WaitForChild("Units"):WaitForChild(player:GetAttribute("Team"))
    unit.model:SetAttribute("Team", player:GetAttribute("Team"))
    self.Client.onPlaceCompleted:Fire(player, Enums.PlacementResult.Success)
    self.onPlaceCompleted:Fire(player, index, Enums.PlacementResult.Success, unit)
    unit:placeAt(location)
end

function PlacementService:KnitInit()
    
end

function PlacementService:KnitStart()
    
end

function PlacementService.Client:placeAt(player: Player, index: number, location: Vector3)
    self.Server:placeAt(player, index, location)
end

return PlacementService