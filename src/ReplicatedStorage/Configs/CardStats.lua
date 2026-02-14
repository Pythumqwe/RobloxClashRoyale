local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enums = require(ReplicatedStorage.Enums)

return {
    Knight = {
        Cost = 3,
        Attack = 202,
        Health = 1766,
        Interval = 1.2,
        UnitSize = 1,
        DeployTime = 1,
        Speed = Enums.SpeedType.Medium,
        MoveType = Enums.UnitMoveType.Ground,
        TargetType = Enums.UnitTargetType.Ground,
        UnitType = Enums.UnitType.Troop,

        Model = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("Knight"),
        PreviewModel = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Previews"):WaitForChild("Knight"),
    },
    MiniPekka = {
        Cost = 4,
        Attack = 755,
        Health = 1390,
        Interval = 1.6,
        UnitSize = 1,
        DeployTime = 1,
        Speed = Enums.SpeedType.Fast,
        MoveType = Enums.UnitMoveType.Ground,
        TargetType = Enums.UnitTargetType.Ground,
        UnitType = Enums.UnitType.Troop,

        Model = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("MiniPekka"),
        PreviewModel = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Previews"):WaitForChild("MiniPekka"),
    }
}