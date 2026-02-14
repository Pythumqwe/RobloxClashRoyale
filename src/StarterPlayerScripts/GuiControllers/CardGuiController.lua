local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Queue = require(ReplicatedStorage.Utils.Queue)
local Enumerable = require(ReplicatedStorage.Utils.Enumerable.Enumerable)
local Pooler = require(ReplicatedStorage.Packages.pooler)
local Enums = require(ReplicatedStorage.Enums)
local CardStats = require(ReplicatedStorage.Configs.CardStats)

local UIHoverSound = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Sounds"):WaitForChild("Gui"):WaitForChild("CardHoverSound")
local UIHoverSoundPool = Pooler.new(UIHoverSound, {size = 10})

local CardGuiController = Knit.CreateController {
    Name = "CardGuiController"
}

-- LOGIC:
CardGuiController.deck = Queue.new()
CardGuiController.currentCards = {}

-- SIGNAL:


-- UI:
CardGuiController.controlGui = Players.LocalPlayer.PlayerGui:WaitForChild("ControlGui") :: ScreenGui
CardGuiController.cards = {} :: {ImageButton}
CardGuiController.display = {} :: {}


function CardGuiController.display.smoothPosition(frame: ImageButton, newPosition: UDim2, duration: number): ()
    local tweenInfo = TweenInfo.new(duration)
    local tween = TweenService:Create(frame, tweenInfo, {Position = newPosition})
    tween:Play()
end


function CardGuiController:isSelected(): boolean
    return self.controlGui:WaitForChild("CardSelectBar"):GetAttribute("CurrentIndex") ~= -1
end


function CardGuiController:selectedCard(): ImageButton
    local cardSelectBar = self.controlGui:WaitForChild("CardSelectBar")
    local index = cardSelectBar:GetAttribute("CurrentIndex")

    return cardSelectBar:FindFirstChild(index)
end


function CardGuiController:updateCurrentCards(): ()
    local index = self.controlGui:WaitForChild("CardSelectBar"):GetAttribute("CurrentIndex")
    local nextCard = self.deck:dequeue()
    
    self.deck:enqueue(self.currentCards[index])
    self.currentCards[index] = nextCard
end


function CardGuiController:select(card: ImageButton): ()
    local index = card:GetAttribute("Index")
    self.controlGui:WaitForChild("CardSelectBar"):SetAttribute("CurrentIndex", index)
end


function CardGuiController:unselect(): ()
    self.controlGui:WaitForChild("CardSelectBar"):SetAttribute("CurrentIndex", -1)
end


function CardGuiController:refreshGui(): ()
    for i, card: ImageButton in self.cards do
        
        card.NameFrame.Label.Text = self.currentCards[i]
        card.CostFrame.Label.Text = CardStats[self.currentCards[i]].Cost
    end

    self.controlGui:WaitForChild("CardSelectBar"):WaitForChild("NextCard").Text = self.deck:peek()
end


function CardGuiController:initGuiAnimation(): ()
    local cardSelectBar = self.controlGui:WaitForChild("CardSelectBar")

    for _, card: ImageButton in self.cards do
        card.MouseEnter:Connect(function(x, y)
            self.display.smoothPosition(card, UDim2.fromScale(card.Position.X.Scale, -0.1), 0.1)

            local hoverSound: Sound = UIHoverSoundPool:Get()
            hoverSound.Parent = card
            hoverSound:Play()
            hoverSound.Ended:Wait()
            UIHoverSoundPool:Return(hoverSound)
        end)

        card.MouseLeave:Connect(function(x, y)
            if self:selectedCard() == card then
                return
            end

            self.display.smoothPosition(card, UDim2.fromScale(card.Position.X.Scale, 0.034), 0.1)
        end)
    end
    
    cardSelectBar:GetAttributeChangedSignal("CurrentIndex"):Connect(function()
        for _, card: ImageButton in self.cards do
            if self:selectedCard() == card then
                continue
            end

            self.display.smoothPosition(card, UDim2.fromScale(card.Position.X.Scale, 0.034), 0.1)
        end
    end)
end


function CardGuiController:initData(deckService): ()
    local cardSelectBar = self.controlGui:WaitForChild("CardSelectBar")

    table.insert(self.cards, cardSelectBar:WaitForChild("1"))
    table.insert(self.cards, cardSelectBar:WaitForChild("2"))
    table.insert(self.cards, cardSelectBar:WaitForChild("3"))
    table.insert(self.cards, cardSelectBar:WaitForChild("4"))

    deckService:getDeck():andThen(function(deck)
        self.deck = Queue.new(deck)

        for i = 1, 4 do
            local a = self.deck:dequeue()
            table.insert(self.currentCards, a)
        end

        self:refreshGui()
    end)
end


function CardGuiController:initGuiLogic(placementService): ()
    local function initPressLogic()
        for name, card: ImageButton in self.cards do
            card.MouseButton1Click:Connect(function() self:select(card) end)
        end
    end

    local function initCancelLogic()
        UserInputService.InputBegan:Connect(function(input, event)
            if event then return end
            if input.KeyCode ~= Enum.KeyCode.Q then return end
            if not self:isSelected() then return end

            self:unselect()
        end)
    end

    local function initCardDisplay()
        placementService.onPlaceCompleted:Connect(function(result)
            if result == Enums.PlacementResult.Failed then return end
      
            self:updateCurrentCards()
            self:refreshGui()
            self:unselect()
        end)
    end

    initCancelLogic()
    initPressLogic()
    initCardDisplay()
end


function CardGuiController:KnitInit()
    
end


function CardGuiController:KnitStart()
    local PlacementService = Knit.GetService("PlacementService")
    local MatchService = Knit.GetService("MatchService")
    local DeckService = Knit.GetService("DeckService")
    
    MatchService.onGameBegan:Connect(function()
        self:initData(DeckService)
        self:initGuiAnimation()
        self:initGuiLogic(PlacementService)
    end)
end


return CardGuiController