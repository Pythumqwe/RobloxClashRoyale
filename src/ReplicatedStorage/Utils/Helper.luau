local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Enums = require(ReplicatedStorage.Enums)
local Helper = {}

function Helper.opponentTeam(player: Player): string
    return player:GetAttribute("Team") == Enums.TeamType.Blue
        and Enums.TeamType.Red
        or Enums.TeamType.Blue
end

function Helper.opponentSide(player: Player): string
    return Helper.opponentTeam(player) .. "Side"
end

function Helper.troopPlaceAnimation(model: Model, location: CFrame, andThen: () -> ()): ()
    for _, part in model:QueryDescendants("BasePart") do
        if part:HasTag("DetectPart") then continue end
        part.CollisionGroup = "Unit"
        part.Anchored = false
    end

    local primaryPart = model.PrimaryPart
    primaryPart.Anchored = true
    primaryPart.CFrame = location + Vector3.new(0, 30, 0)

    local tween = TweenService:Create(primaryPart, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {CFrame = location})
    tween:Play()
    tween.Completed:Wait()  
    primaryPart.Anchored = false
    andThen()
end

return Helper
