local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Timer = require(ReplicatedStorage.Utils.Timer)
local Enums = require(ReplicatedStorage.Enums)
local Queue = require(ReplicatedStorage.Utils.Queue)
local Cards = require(ReplicatedStorage.Configs.Cards)
local Signal = require(ReplicatedStorage.Packages.Signal)

local PREPARE_TIME = 10
local MATCH_TIME = 180
local OVERTIME = 120

local MatchService = Knit.CreateService {
    Name = "MatchService",
    Client = {
        onPrepare = Knit.CreateSignal(),
        onGameBegan = Knit.CreateSignal()
    }
}

MatchService.players = {}
MatchService.isStart = false
MatchService.matchTimer = Timer.new(180)

-- SIGNAL
MatchService.onPrepare = Signal.new()
MatchService.onGameBegan = Signal.new()

MatchService.blue = {
    player = nil :: Player, 
    units = {}
}

MatchService.red = {
    player = nil :: Player,
    units = {}
}

-- 初始化遊戲資訊
function MatchService:prepare(): ()   
    self.blue.player = self.players[1]
    self.red.player = self.players[2]

    self.blue.player:SetAttribute("Team", Enums.TeamType.Blue)
    self.red.player:SetAttribute("Team", Enums.TeamType.Red)

    self.onPrepare:Fire(self.blue.player, self.red.player) -- Server <-> Server
    self.Client.onPrepare:Fire(self.players[1], Enums.TeamType.Blue)
    self.Client.onPrepare:Fire(self.players[2], Enums.TeamType.Red)
    
    self.blue.player.Team = Teams.Blue
    self.red.player.Team = Teams.Red

    task.delay(PREPARE_TIME, function()
        self:begin()
    end)
end


-- 返回該隊伍的資訊
function MatchService:info(player: Player): typeof(MatchService.red)
    return self.blue.player == player 
        and self.blue
        or self.red
end


-- 取得玩家隊伍名稱
function MatchService:getPlayerTeam(player: Player): string
    return self.blue.player == player and "Blue" or "Red"
end


-- 開始遊戲
function MatchService:begin()
    self.isStart = true
    self.matchTimer:Start()

    self.Client.onGameBegan:Fire(self.blue.player)
    self.Client.onGameBegan:Fire(self.red.player)
    self.onGameBegan:Fire()
end


function MatchService:KnitInit(): ()
    
end


function MatchService:KnitStart(): ()
    local playerAddedConnection

    playerAddedConnection = Players.PlayerAdded:Connect(function(player)
        table.insert(self.players, player)

        if #self.players == 2 then
            playerAddedConnection:Disconnect()
            self:prepare()
        end
    end)
end


function MatchService.Client:isGameStart()
    return self.Server.isStart
end


return MatchService