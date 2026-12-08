-- Bagres Stats: contorno do erro de callFrame do servidor 42.22 ao remover objetos do mapa (desmontar, mato, barricada, lencol)
if not isServer() then return end

local vezes = {}
local function proteger(classe, nome)
    local cls = _G[classe]
    local mt = cls and cls.class and __classmetatables and __classmetatables[cls.class]
    local idx = mt and mt.__index
    local orig = idx and idx[nome]
    if not orig then print("[BagresStats] remocao: nao encontrado " .. classe .. "." .. nome) return end
    idx[nome] = function(...)
        local ok, r = pcall(orig, ...)
        if ok then return r end
        local k = classe .. "." .. nome
        vezes[k] = (vezes[k] or 0) + 1
        if vezes[k] <= 3 then print("[BagresStats] remocao contornada em " .. k .. ": " .. tostring(r)) end
        return nil
    end
end

proteger("IsoGridSquare", "transmitRemoveItemFromSquare")
proteger("IsoGridSquare", "transmitRemoveItemFromSquareOnClients")
proteger("IsoBarricade", "removePlank")
proteger("IsoCurtain", "removeSheet")
proteger("IsoDoor", "removeSheet")
proteger("IsoWindow", "removeSheet")
print("[BagresStats] remocao de objetos protegida")
