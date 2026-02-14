local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Queue = require(ReplicatedStorage.Utils.Queue)
local Enums = require(ReplicatedStorage.Enums)

local DeckService = Knit.CreateService {
    Name = "DeckService",
    Client = {},
}

DeckService.blue = {
    deck = {},
    rotatingCards = Queue.new(),
    activityCards = {},
    player = nil :: Player
}

DeckService.red = {
    deck = {},
    rotatingCards = Queue.new(),
    activityCards = {},
    player = nil :: Player
}

-- 初始化玩家手牌
function DeckService:initData(blue: Player, red: Player)
    -- TODO 後續從 DataStore2 取得玩家卡牌
    local test = {"MiniPekka", "MiniPekka", "Knight", "Knight", "MiniPekka", "Knight", "Knight", "Knight"}

    self.blue.player = blue
    self.red.player = red

    self.blue.deck = table.clone(test)
    self.red.deck = table.clone(test)

    self.blue.rotatingCards = Queue.new(table.clone(self.blue.deck))
    self.red.rotatingCards = Queue.new(table.clone(self.red.deck))
    
    for _ = 1, 4 do
        table.insert(self.blue.activityCards, self.blue.rotatingCards:dequeue())
        table.insert(self.red.activityCards, self.red.rotatingCards:dequeue())
    end
end


-- 取得該玩家的牌組
function DeckService:getDeck(player: Player)
    return self.blue.player == player
        and self.blue.deck
        or self.red.deck
end


-- 取得玩家手牌
function DeckService:getActivityCards(player: Player)
    return self.blue.player == player
        and self.blue.activityCards
        or self.red.activityCards
end


-- 更新玩家手牌
function DeckService:updateDeck(player: Player, index: number)
    local side = player == self.blue.player and self.blue or self.red
    local placed = side.activityCards[index]

    side.activityCards[index] = side.rotatingCards:dequeue()
    side.rotatingCards:enqueue(placed)
end


function DeckService:KnitInit()
    
end

function DeckService:KnitStart()
    local MatchService = Knit.GetService("MatchService")
    local PlacementService = Knit.GetService("PlacementService")

    MatchService.onPrepare:Connect(function(blue: Player, red: Player)
        self:initData(blue, red)
    end)

    PlacementService.onPlaceCompleted:Connect(function(player: Player, index: number, result: string)
        if result == Enums.PlacementResult.Failed then return end
        self:updateDeck(player, index)
    end)
end

function DeckService.Client:getDeck(player: Player)
    return self.Server:getDeck(player)
end

return DeckService