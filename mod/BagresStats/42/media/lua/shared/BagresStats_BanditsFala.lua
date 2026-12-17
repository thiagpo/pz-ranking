-- Bagres Stats: Bandit.SayLocation quebra quando o bandido esta sem quadrado valido
local function instalar()
    if not Bandit or not Bandit.SayLocation or Bandit.bagresFala then return end
    Bandit.bagresFala = true
    local original = Bandit.SayLocation
    Bandit.SayLocation = function(bandit, targetSquare)
        if not bandit or not targetSquare or not bandit:getSquare() then return end
        return original(bandit, targetSquare)
    end
    print("[BagresStats] fala dos bandidos protegida")
end

Events.OnGameBoot.Add(instalar)
