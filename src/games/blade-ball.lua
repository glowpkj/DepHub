local State = {
    PlaceId = game.PlaceId,
    UniverseId = game.GameId,
    Destroyed = false,
}

function State:Destroy()
    self.Destroyed = true
end

return State
