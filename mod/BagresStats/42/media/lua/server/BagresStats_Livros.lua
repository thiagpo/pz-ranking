-- Bagres Stats: livros de habilidade com chance igual entre volumes e habilidades nas tabelas de loot
local function catalogo()
    local porSkill, skillDe, todos = {}, {}, {}
    local lista = getScriptManager():getAllItems()
    for i = 0, lista:size() - 1 do
        local it = lista:get(i)
        if it:isItemType(ItemType.LITERATURE) and SkillBook[it:getSkillTrained()] then
            local skill, cheio = it:getSkillTrained(), it:getFullName()
            local nome = it:getModuleName() == "Base" and (cheio:gsub("^Base%.", "")) or cheio
            porSkill[skill] = porSkill[skill] or {}
            table.insert(porSkill[skill], nome)
            skillDe[nome] = skill
            skillDe[cheio] = skill
            table.insert(todos, nome)
        end
    end
    table.sort(todos)
    return porSkill, skillDe, todos
end

local function ajustar(items, porSkill, skillDe, todos)
    local total, skills, nSkills, outros = 0, {}, 0, {}
    for i = 1, #items - 1, 2 do
        local nome, peso = items[i], items[i + 1]
        local s = type(nome) == "string" and skillDe[nome]
        if s and type(peso) == "number" then
            total = total + peso
            if not skills[s] then skills[s] = true; nSkills = nSkills + 1 end
        else
            table.insert(outros, nome); table.insert(outros, peso)
        end
    end
    if nSkills == 0 then return 0 end
    -- 3+ habilidades = prateleira geral, recebe todos os livros; senao completa os 5 volumes das habilidades presentes
    local conjunto = {}
    if nSkills >= 3 then
        conjunto = todos
    else
        for s in pairs(skills) do
            for _, n in ipairs(porSkill[s]) do table.insert(conjunto, n) end
        end
    end
    local peso = total / #conjunto
    for i = #items, 1, -1 do items[i] = nil end
    for i = 1, #outros do items[i] = outros[i] end
    for _, n in ipairs(conjunto) do table.insert(items, n); table.insert(items, peso) end
    return 1
end

local visto = {}
local function varrer(t, porSkill, skillDe, todos)
    if type(t) ~= "table" or visto[t] then return 0 end
    visto[t] = true
    local n = 0
    if type(t.items) == "table" and not visto[t.items] then
        visto[t.items] = true
        n = n + ajustar(t.items, porSkill, skillDe, todos)
    end
    for k, v in pairs(t) do
        if k ~= "items" and type(v) == "table" then n = n + varrer(v, porSkill, skillDe, todos) end
    end
    return n
end

local function aplicar()
    local porSkill, skillDe, todos = catalogo()
    local n = 0
    local raizes = { SuburbsDistributions, ProceduralDistributions and ProceduralDistributions.list, BagsAndContainers, VehicleDistributions }
    for _, raiz in pairs(raizes) do
        n = n + varrer(raiz, porSkill, skillDe, todos)
    end
    print("[BagresStats] livros de habilidade uniformizados: " .. #todos .. " livros em " .. n .. " listas")
end

Events.OnPostDistributionMerge.Add(aplicar)
