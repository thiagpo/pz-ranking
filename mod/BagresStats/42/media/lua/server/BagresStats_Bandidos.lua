-- Bagres Stats: bandidos (mod Bandits) sem armas de fogo; quem ficaria desarmado recebe uma arma branca.
-- Clas hostis atacam em grupos de pelo menos GRUPO_MIN pessoas.
local GRUPO_MIN = 15
local RESERVA = { "Base.BaseballBat", "Base.Crowbar", "Base.Machete", "Base.HandAxe", "Base.PipeWrench", "Base.LeadPipe", "Base.MeatCleaver", "Base.Hammer" }

local function escolher(id)
    local h = 0
    for i = 1, #id do h = (h * 31 + id:byte(i)) % 1000003 end
    return RESERVA[h % #RESERVA + 1]
end

local function desarmar()
    local fogo, branca = 0, 0
    for id, b in pairs(BanditCustom.banditData or {}) do
        b.weapons = b.weapons or {}
        if b.weapons.primary or b.weapons.secondary then
            fogo = fogo + 1
            b.weapons.primary, b.weapons.secondary = nil, nil
            if b.ammo then b.ammo.primary, b.ammo.secondary = nil, nil end
            if not b.weapons.melee then b.weapons.melee = escolher(id); branca = branca + 1 end
        end
    end
    print("[BagresStats] bandidos sem armas de fogo: " .. fogo .. " (" .. branca .. " receberam arma branca)")
end

local function reforcar()
    local mult = (SandboxVars and SandboxVars.Bandits and SandboxVars.Bandits.General_SpawnMultiplier) or 1
    local minimo, n = math.ceil(GRUPO_MIN / mult), 0
    for _, clan in pairs(BanditCustom.clanData or {}) do
        local sp = clan.spawn
        if sp and not sp.friendly and not sp.wanderer then
            sp.groupMin = math.max(tonumber(sp.groupMin) or 1, minimo)
            sp.groupMax = math.max(tonumber(sp.groupMax) or 1, sp.groupMin)
            n = n + 1
        end
    end
    print("[BagresStats] clas hostis com grupo minimo " .. GRUPO_MIN .. ": " .. n)
end

local function instalar()
    if not BanditCustom or BanditCustom.bagresSemFogo then return end
    BanditCustom.bagresSemFogo = true
    local carregar = BanditCustom.Load
    BanditCustom.Load = function(...)
        local r = carregar(...)
        desarmar()
        reforcar()
        return r
    end
    for _ in pairs(BanditCustom.banditData or {}) do desarmar() reforcar() break end
end

instalar()
Events.OnGameBoot.Add(instalar)
Events.OnServerStarted.Add(instalar)
