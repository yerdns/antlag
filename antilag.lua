--[[
    🕷️ YERDNA ANTI-LAG V2 🕷️
    Steal a Brainrot / Roube um Brainrot — PC e Mobile (client-side)
    L = esconder/mostrar a GUI inteira (a otimização continua ligada)
]]

---------------------------------------------------------------------
-- CONFIGURAÇÃO
---------------------------------------------------------------------
local KEY_CONFIG = {
    Enabled = true,
    -- Arquivo de texto no GitHub, uma key por linha:
    --   KEY         -> livre, funciona em qualquer aparelho
    --   KEY:HWID    -> só funciona no aparelho com esse HWID
    --   # ou --     -> comentário (linhas vazias também são ignoradas)
    RemoteKeysURL = "https://raw.githubusercontent.com/yerdns/antlag/refs/heads/main/keys.txt",
    KeyFileName = "yerdna_key.txt",
    DiscordLink = "https://discord.gg/SEU_CONVITE",
}

local CONFIG = {
    FrameBudget    = 0.003, -- segundos de trabalho por frame
    HeldInterval   = 0.1,   -- checagem de pet na mão
    PetInterval    = 0.5,   -- checagem de pet que mudou de área
    CheckInterval  = 5,     -- reaplica o que o jogo desfez
    SweepInterval  = 30,    -- varredura completa
    PlotInterval   = 20,    -- atualização da área das bases
    PlotMargin     = 4,     -- folga em volta das bases (studs)
    SettleTime     = 10,    -- boneco parado por esse tempo é NPC, não pet da esteira
    MiddleMargin   = 30,    -- folga do meio do mapa além das bases (studs)
    FloorMinSize   = 12,    -- largura mínima para contar como chão
    -- Nomes das pastas que guardam as bases
    PlotContainers = { "Plots", "Bases", "PlayerPlots", "PlayerBases", "Lotes" },
    -- Sempre tratado como esteira
    BeltWords = { "movinganimal", "movingbrainrot", "conveyor", "esteira" },
    -- Sempre escondido fora das bases, mesmo sendo largo e plano
    ClutterWords = {
        "machine", "maquina", "máquina", "fuse", "craft",
        "shop", "loja", "stall", "vendor", "merchant", "npc",
        "tradeplaza", "trade plaza", "portal",
        "christmas", "xmas", "natal", "tree", "arvore", "árvore", "gift", "ornament",
        "wheel", "roulette", "roleta",
    },
    FloorWords = { "baseplate", "floor", "ground", "road", "grass", "chao", "chão" },
    -- Partes funcionais das bases: os efeitos delas são preservados
    FunctionalWords = { "laser", "lock", "door", "porta", "gate", "pad", "button", "hitbox" },
}

---------------------------------------------------------------------
-- SERVIÇOS E RECARGA
---------------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end

local GUI_NAME = "YERDNA ANTI-LAG V2"
local GLOBAL_KEY = "YERDNA_ANTILAG_V2"

local env = _G
pcall(function()
    if type(getgenv) == "function" then
        env = getgenv()
    end
end)

-- Encerra (e restaura) a execução anterior antes de começar
local previous = env[GLOBAL_KEY]
if type(previous) == "table" and type(previous.Cleanup) == "function" then
    pcall(previous.Cleanup)
end

local Session = { Alive = true }
env[GLOBAL_KEY] = Session

local connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    connections[#connections + 1] = connection
    return connection
end

-- Tudo começa DESLIGADO: nada no mapa muda até o primeiro clique
local State = {
    Belt = false,    -- pets e itens da esteira
    Middle = false,  -- estruturas e props do meio do mapa
    Effects = false, -- efeitos dos pets
    Gray = false,    -- pets cinza
    Freeze = false,  -- pets parados dentro das bases
    Clay = false,    -- modo massinha
    Light = false,   -- sombras, pós-efeitos e água
    Prompts = false, -- balões de prompt do meio do mapa
}

local function anyActive()
    for _, enabled in pairs(State) do
        if enabled then
            return true
        end
    end
    return false
end

local PET_GRAY = Color3.fromRGB(130, 130, 130)

---------------------------------------------------------------------
-- REGISTRO DE PROPRIEDADES (permite desfazer tudo)
---------------------------------------------------------------------
local records = {}   -- [Instance] = { [prop] = { o = original, v = aplicado } }
local detached = {}  -- [SurfaceAppearance] = parent original

-- O original também vai em atributos, para clones feitos pelo jogo serem recuperáveis
local MARK = "YAL"
local CLONE_ATTR = {
    Transparency = "YAL_T", Color = "YAL_C", Material = "YAL_M", TextureID = "YAL_X",
}
-- Nestas, o primeiro backup nunca é sobrescrito
local KEEP_FIRST = { Color = true, Material = true, TextureID = true }

local function sameValue(prop, a, b)
    if prop == "Color" then
        local function byte(x)
            return math.floor(x * 255 + 0.5)
        end
        return byte(a.R) == byte(b.R) and byte(a.G) == byte(b.G) and byte(a.B) == byte(b.B)
    end
    return a == b
end

local function setProp(inst, prop, value)
    local current = inst[prop]
    if sameValue(prop, current, value) then
        return
    end
    local record = records[inst]
    if not record then
        record = {}
        records[inst] = record
    end
    local entry = record[prop]
    if not entry then
        entry = { o = current, v = value }
        record[prop] = entry
    elseif prop == "Transparency" then
        entry.o = math.min(entry.o, current)
    elseif not KEEP_FIRST[prop] then
        entry.o = current -- o jogo mexeu no valor depois de nós
    end
    local attribute = CLONE_ATTR[prop]
    if attribute then
        inst:SetAttribute(MARK, true)
        inst:SetAttribute(attribute, prop == "Material" and entry.o.Name or entry.o)
    end
    inst[prop] = value
end

local function restoreProp(inst, prop)
    local record = records[inst]
    local entry = record and record[prop]
    if not entry then
        return
    end
    record[prop] = nil
    if next(record) == nil then
        records[inst] = nil
    end
    pcall(function()
        if sameValue(prop, inst[prop], entry.v) then
            inst[prop] = entry.o
        end
        if CLONE_ATTR[prop] then
            inst:SetAttribute(CLONE_ATTR[prop], nil)
        end
        if not records[inst] and inst:GetAttribute(MARK) then
            inst:SetAttribute(MARK, nil)
        end
    end)
end

-- Clone de um objeto alterado por nós: recupera os valores originais
local function recoverClone(inst)
    if records[inst] or not inst:GetAttribute(MARK) then
        return
    end
    local record = {}
    for prop, attribute in pairs(CLONE_ATTR) do
        local original = inst:GetAttribute(attribute)
        if original ~= nil then
            if prop == "Material" then
                original = Enum.Material[original]
            end
            record[prop] = { o = original, v = inst[prop] }
        end
    end
    if next(record) ~= nil then
        records[inst] = record
    end
end

local function apply(inst, prop, value, wanted)
    if wanted then
        local entry = records[inst] and records[inst][prop]
        if entry and not sameValue(prop, entry.v, value) then
            restoreProp(inst, prop) -- outro modo usava esta propriedade
        end
        setProp(inst, prop, value)
    else
        restoreProp(inst, prop)
    end
end

local function restoreInstance(inst)
    local record = records[inst]
    if not record then
        return
    end
    local props = {}
    for prop in pairs(record) do
        props[#props + 1] = prop
    end
    for _, prop in ipairs(props) do
        restoreProp(inst, prop)
    end
end

local function reattach(appearance)
    local parent = detached[appearance]
    detached[appearance] = nil
    if parent then
        pcall(function()
            appearance.Parent = parent
        end)
    end
end

---------------------------------------------------------------------
-- TIPOS E NOMES
---------------------------------------------------------------------
local KIND = {}
local function defineKind(kind, classes)
    for _, class in ipairs(classes) do
        KIND[class] = kind
    end
end
defineKind("part", {
    "Part", "MeshPart", "WedgePart", "CornerWedgePart", "TrussPart", "UnionOperation",
    "IntersectOperation", "Seat", "VehicleSeat", "SpawnLocation",
})
defineKind("effect", {
    "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles",
    "PointLight", "SpotLight", "SurfaceLight", "Highlight",
})
defineKind("box", { "SelectionBox", "Explosion" })
defineKind("gui", { "BillboardGui", "SurfaceGui" })
defineKind("decal", { "Decal", "Texture" })
defineKind("prompt", { "ProximityPrompt" })
defineKind("mesh", { "SpecialMesh" })
defineKind("appearance", { "SurfaceAppearance" })
defineKind("clothes", { "Shirt", "Pants", "ShirtGraphic" })
defineKind("rig", { "Humanoid", "AnimationController" })
defineKind("post", {
    "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "SunRaysEffect",
    "DepthOfFieldEffect", "Clouds",
})
defineKind("atmosphere", { "Atmosphere" })

local function wordMatcher(words)
    local cache = {}
    return function(name)
        local result = cache[name]
        if result == nil then
            result = false
            local lowered = string.lower(name)
            for _, word in ipairs(words) do
                if string.find(lowered, word, 1, true) then
                    result = true
                    break
                end
            end
            cache[name] = result
        end
        return result
    end
end
local isBeltName = wordMatcher(CONFIG.BeltWords)
local isClutterName = wordMatcher(CONFIG.ClutterWords)
local isFloorName = wordMatcher(CONFIG.FloorWords)
local isFunctionalName = wordMatcher(CONFIG.FunctionalWords)

---------------------------------------------------------------------
-- BASES (PLOTS)
---------------------------------------------------------------------
local plotContainers = {} -- [Instance] = true
local plotBoxes = {}      -- { cf, half }
local plotFloors = {}     -- [plot] = altura do chão
local groundY = nil
local middle = nil         -- { center, radius }: círculo que contém todas as bases

local function worldExtents(part)
    local cf, size = part.CFrame, part.Size
    local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
    local abs = math.abs
    return abs(r.X) * size.X + abs(u.X) * size.Y + abs(l.X) * size.Z,
        abs(r.Y) * size.X + abs(u.Y) * size.Y + abs(l.Y) * size.Z,
        abs(r.Z) * size.X + abs(u.Z) * size.Y + abs(l.Z) * size.Z
end

-- Topo da peça larga mais baixa da base = nível do chão
local function findPlotFloor(plot)
    local candidates, largest = {}, 0
    for _, inst in ipairs(plot:GetDescendants()) do
        if KIND[inst.ClassName] == "part" and inst.CanCollide then
            local x, y, z = worldExtents(inst)
            if y <= math.min(x, z) and math.min(x, z) >= CONFIG.FloorMinSize then
                candidates[#candidates + 1] = { area = x * z, top = inst.Position.Y + y / 2 }
                largest = math.max(largest, x * z)
            end
        end
    end
    local lowest
    for _, item in ipairs(candidates) do
        if item.area >= largest * 0.5 and (not lowest or item.top < lowest) then
            lowest = item.top
        end
    end
    return lowest
end

local function insideBox(box, position)
    local point = box.cf:PointToObjectSpace(position)
    return math.abs(point.X) <= box.half.X + CONFIG.PlotMargin
        and math.abs(point.Z) <= box.half.Z + CONFIG.PlotMargin
end

local function refreshPlots()
    local containers, plots = {}, {}
    for _, name in ipairs(CONFIG.PlotContainers) do
        local container = Workspace:FindFirstChild(name, true)
        if container and (container:IsA("Folder") or container:IsA("Model")) then
            containers[container] = true
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Model") then
                    plots[#plots + 1] = child
                end
            end
        end
    end
    if #plots == 0 then
        -- Sem pasta conhecida: aceita modelos soltos "Plot1", "Base 2"...
        local function collect(parent)
            for _, child in ipairs(parent:GetChildren()) do
                local name = string.lower(child.Name)
                if child:IsA("Model")
                    and (string.match(name, "^plot[%s_%-]*%d*$") or string.match(name, "^base[%s_%-]*%d*$")) then
                    containers[child] = true
                    plots[#plots + 1] = child
                end
            end
        end
        collect(Workspace)
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA("Folder") or child:IsA("Model") then
                collect(child)
            end
        end
    end

    local boxes, floors, floorCache = {}, {}, {}
    local sum, measured = Vector3.new(0, 0, 0), 0
    for _, plot in ipairs(plots) do
        local ok, cf, size = pcall(plot.GetBoundingBox, plot)
        if ok and size.Magnitude > 1 then
            boxes[#boxes + 1] = { cf = cf, half = size / 2 }
            sum = sum + cf.Position
            measured = measured + 1
        end
        local floor = plotFloors[plot] or findPlotFloor(plot)
        floorCache[plot] = floor
        if floor then
            floors[#floors + 1] = floor
        end
        task.wait()
    end
    -- Caixa que cobre o centro do mapa está distorcida por peça solta: ignora
    if #boxes >= 4 then
        local center = sum / #boxes
        for index = #boxes, 1, -1 do
            if insideBox(boxes[index], center) then
                table.remove(boxes, index)
            end
        end
    end
    local area = nil
    if #boxes >= 2 then
        local center, radius = sum / measured, 0
        for _, box in ipairs(boxes) do
            local offset = box.cf.Position - center
            local corner = math.sqrt(box.half.X ^ 2 + box.half.Z ^ 2)
            radius = math.max(radius, math.sqrt(offset.X ^ 2 + offset.Z ^ 2) + corner)
        end
        area = { center = center, radius = radius + CONFIG.MiddleMargin }
    end
    table.sort(floors)
    plotContainers, plotBoxes, plotFloors, middle = containers, boxes, floorCache, area
    groundY = floors[math.ceil(#floors / 2)]
end

---------------------------------------------------------------------
-- CLASSIFICAÇÃO DE ÁREA
---------------------------------------------------------------------
local petModels = {} -- [Model] = última área conhecida (false = ainda não vista)
local rigMotion = {} -- [Model] = { origin, since, fresh, moved, settled }
local frozen = {}    -- [Model] = dados do pet congelado na base
local heldRoots = {} -- [Model ou peça] = último instante em que estava na mão

local function positionOf(inst)
    local current = inst
    while current and current ~= Workspace do
        if current:IsA("BasePart") then
            return current.Position
        elseif current:IsA("Attachment") then
            return current.WorldPosition
        elseif current:IsA("Model") then
            return current:GetPivot().Position
        end
        current = current.Parent
    end
    return nil
end

-- Separa pet da esteira de NPC do meio: o pet anda, o NPC fica parado
local function rigZone(model, clutterAbove)
    if clutterAbove then
        return "middle"
    end
    local motion = rigMotion[model]
    if motion and (motion.moved or (motion.fresh and not motion.settled)) then
        return "belt"
    elseif isClutterName(model.Name) or (motion and motion.settled) then
        return "middle"
    end
    return "unsure" -- acabou de ser visto: a próxima checagem decide
end

-- Áreas: "char", "held", "plot", "belt" (esteira), "middle" (meio do mapa),
-- "unsure" (boneco ainda não identificado), "outer" (cenário distante), "other" ou nil (fora do Workspace)
-- Retorna também: é entulho conhecido?, modelo do pet
local function classify(inst)
    local belt, clutter, inPlot, pet, held, char = false, false, false, nil, false, false
    local current = inst
    while current and current ~= Workspace do
        if heldRoots[current] then
            held = true
        end
        if plotContainers[current] then
            inPlot = true
        end
        local isPet = petModels[current] ~= nil
        if isPet then
            pet = current
            clutter = false -- o nome do próprio pet não o transforma em loja ou máquina
        end
        if current:IsA("Model") and Players:GetPlayerFromCharacter(current) then
            char = true
            if isPet then
                pet = nil
            end
        elseif current:IsA("Camera") or current:IsA("Terrain") then
            return "other", false, nil
        end
        local name = current.Name
        belt = belt or isBeltName(name)
        clutter = clutter or (not isPet and isClutterName(name))
        current = current.Parent
    end
    if not current then
        return nil, false, nil
    end
    if held then
        return "held", false, pet
    elseif char then
        return "char", false, pet
    elseif inPlot then
        return "plot", false, pet
    elseif belt then
        return "belt", clutter, pet
    end
    local position = positionOf(pet or inst)
    if position then
        for _, box in ipairs(plotBoxes) do
            if insideBox(box, position) then
                return "plot", false, pet
            end
        end
    end
    -- Sem bases identificadas, só esconde o que o nome confirma
    if next(plotContainers) == nil and not clutter
        and not (pet and isClutterName(pet.Name)) then
        return "other", false, pet
    end
    if middle and position and not clutter and not pet then
        local offset = position - middle.center
        if offset.X ^ 2 + offset.Z ^ 2 > middle.radius ^ 2 then
            return "outer", false, nil
        end
    end
    if pet then
        return rigZone(pet, clutter), clutter, pet
    end
    return "middle", clutter, nil
end

-- Cada botão de limpeza responde só pela sua área
local function isCleared(zone)
    return (State.Belt and zone == "belt") or (State.Middle and zone == "middle")
end

local function isFloor(part)
    if isFloorName(part.Name) then
        return true
    end
    if not part.CanCollide then
        local record = records[part]
        if not (record and record.CanCollide) then
            return false
        end
    end
    local x, y, z = worldExtents(part)
    if math.min(x, z) < CONFIG.FloorMinSize then
        return false
    end
    if not groundY then
        return y <= math.min(x, z)
    end
    return part.Position.Y + y / 2 <= groundY + 3
end

-- Só tira a colisão de objeto pequeno acima do chão (nunca de piso ou muro)
local function canLoseCollision(part)
    if not groundY then
        return false
    end
    local x, y, z = worldExtents(part)
    return math.max(x, y, z) < 60 and part.Position.Y + y / 2 > groundY + 2
end

local function isFunctional(inst)
    local current = inst
    while current and current ~= Workspace and not plotContainers[current] do
        if petModels[current] ~= nil then
            return false
        end
        if isFunctionalName(current.Name) then
            return true
        end
        current = current.Parent
    end
    return false
end

local function isWeldedToCharacter(part)
    local assembly = part.AssemblyRootPart
    if not assembly then
        return false
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and root.AssemblyRootPart == assembly then
            return true
        end
    end
    return false
end

---------------------------------------------------------------------
-- PROCESSAMENTO (idempotente: aplica OU desfaz conforme o State)
---------------------------------------------------------------------
local handlers = {}

function handlers.part(part)
    local zone, clutter, pet = classify(part)
    local record = records[part]
    local hiddenByUs = record ~= nil and record.Transparency ~= nil
    local hide = isCleared(zone)
        and (hiddenByUs or part.Transparency < 1)
        and (clutter or pet ~= nil or not isFloor(part))

    apply(part, "Transparency", 1, hide)
    apply(part, "CanCollide", false, hide and canLoseCollision(part))
    apply(part, "Massless", true, zone == "held" and anyActive())

    if zone == "held" and anyActive() and isWeldedToCharacter(part) then
        apply(part, "Anchored", false, true) -- nunca prende quem está carregando
    else
        local anchoredByUs = record ~= nil and record.Anchored ~= nil and record.Anchored.v == true
        apply(part, "Anchored", true, zone == "plot" and pet ~= nil and frozen[pet] ~= nil
            and (anchoredByUs or part.AssemblyRootPart == part)
            and not isWeldedToCharacter(part))
    end

    apply(part, "CastShadow", false, State.Light or (State.Effects and pet ~= nil))

    local clay = State.Clay and zone ~= nil and zone ~= "char" and zone ~= "other"
    local gray = State.Gray and pet ~= nil and zone ~= nil and (hiddenByUs or part.Transparency < 1)
    local special = part.Material == Enum.Material.ForceField or part.Material == Enum.Material.Neon
    apply(part, "Material", Enum.Material.SmoothPlastic, gray or (clay and not special))
    apply(part, "Reflectance", 0, clay or gray)
    apply(part, "Color", PET_GRAY, gray)
    if part.ClassName == "MeshPart" then
        apply(part, "TextureID", "", clay or gray)
    elseif part.ClassName == "UnionOperation" or part.ClassName == "IntersectOperation" then
        apply(part, "UsePartColor", true, gray) -- sem isso a união ignora Color
    end
end

function handlers.effect(effect)
    local zone = classify(effect)
    local wanted = (State.Effects and zone ~= nil and not (zone == "plot" and isFunctional(effect)))
        or isCleared(zone)
    if effect.ClassName == "Highlight" and effect.Adornee then
        wanted = State.Effects
    end
    apply(effect, "Enabled", false, wanted)
    if wanted and effect.ClassName == "ParticleEmitter" then
        effect:Clear()
    end
end

function handlers.box(box)
    local zone = classify(box)
    apply(box, "Visible", false,
        State.Effects and not (zone == "plot" and isFunctional(box)))
end

function handlers.gui(gui)
    local host = gui.Adornee or gui
    local zone, _, pet = classify(host)
    local wanted = isCleared(zone)
    if not wanted and State.Effects and pet then
        -- Brilho = só imagem. Nome, preço e renda (texto) ficam visíveis.
        wanted = gui:FindFirstChildWhichIsA("ImageLabel", true) ~= nil
            and gui:FindFirstChildWhichIsA("TextLabel", true) == nil
            and gui:FindFirstChildWhichIsA("GuiButton", true) == nil
    end
    apply(gui, "Enabled", false, wanted)
end

function handlers.decal(decal)
    local zone, _, pet = classify(decal)
    local clay = State.Clay and decal.ClassName == "Texture" and (zone == "plot" or zone == "held")
    apply(decal, "Transparency", 1, isCleared(zone) or clay
        or (State.Gray and pet ~= nil and zone ~= nil))
end

-- Só esconde o balão: a tecla continua funcionando no PC
function handlers.prompt(prompt)
    local zone = classify(prompt)
    apply(prompt, "Style", Enum.ProximityPromptStyle.Custom,
        State.Prompts and (zone == "belt" or zone == "middle" or zone == "unsure"))
end

-- Massinha vale para o cenário todo; Pets Cinza, só para pets
local function wantsNoTexture(inst)
    local zone, _, pet = classify(inst)
    return (State.Clay and zone ~= nil and zone ~= "char" and zone ~= "other")
        or (State.Gray and pet ~= nil and zone ~= nil)
end

function handlers.mesh(mesh)
    apply(mesh, "TextureId", "", wantsNoTexture(mesh))
end

function handlers.appearance(appearance)
    if wantsNoTexture(appearance) then
        detached[appearance] = appearance.Parent
        appearance.Parent = nil
    end
end

function handlers.clothes(clothes)
    local zone, _, pet = classify(clothes)
    local prop = clothes.ClassName == "Shirt" and "ShirtTemplate"
        or clothes.ClassName == "Pants" and "PantsTemplate" or "Graphic"
    apply(clothes, prop, "", State.Gray and pet ~= nil and zone ~= nil)
end

-- Devolve as SurfaceAppearance que nenhum modo ativo quer guardadas
local function reattachUnwanted()
    local list = {}
    for appearance, parent in pairs(detached) do
        if not parent:IsDescendantOf(Workspace) or not wantsNoTexture(parent) then
            list[#list + 1] = appearance
        end
    end
    for _, appearance in ipairs(list) do
        reattach(appearance)
    end
end

function handlers.rig(rig, fresh)
    local model = rig.Parent
    if model and model:IsA("Model") and model ~= Workspace
        and not Players:GetPlayerFromCharacter(model) and petModels[model] == nil then
        petModels[model] = false
        rigMotion[model] = { since = os.clock(), fresh = fresh == true }
        return model
    end
    return nil
end

function handlers.post(effect)
    apply(effect, "Enabled", false, State.Light)
end

function handlers.atmosphere(atmosphere)
    apply(atmosphere, "Density", 0, State.Light)
end

local function process(inst)
    local handler = handlers[KIND[inst.ClassName]]
    if handler then
        recoverClone(inst)
        return handler(inst, true) -- só handlers.rig devolve algo: o pet recém-identificado
    end
    return nil
end

local grassChanged, grassOriginal = false, true
local function applyWorld()
    pcall(function()
        apply(Lighting, "GlobalShadows", false, State.Light)
    end)
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, prop in ipairs({ "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance" }) do
            pcall(apply, terrain, prop, 0, State.Light)
        end
        -- Grama do terreno: só alguns executores permitem
        if State.Light ~= grassChanged and type(sethiddenproperty) == "function" then
            if State.Light then
                pcall(function()
                    grassOriginal = gethiddenproperty(terrain, "Decoration") ~= false
                end)
            end
            grassChanged = State.Light
            pcall(sethiddenproperty, terrain, "Decoration", not State.Light and grassOriginal)
        end
    end
end

---------------------------------------------------------------------
-- FILAS (novos objetos primeiro, varredura depois)
---------------------------------------------------------------------
local function newQueue()
    return { head = 1, tail = 0, items = {}, queued = {} }
end
local fastQueue, slowQueue = newQueue(), newQueue()

local function push(queue, inst)
    if KIND[inst.ClassName] and not queue.queued[inst] then
        queue.queued[inst] = true
        queue.tail = queue.tail + 1
        queue.items[queue.tail] = inst
    end
end

local function pop(queue)
    if queue.head > queue.tail then
        return nil
    end
    local inst = queue.items[queue.head]
    queue.items[queue.head] = nil
    queue.queued[inst] = nil
    queue.head = queue.head + 1
    return inst
end

local function pushTree(queue, root)
    push(queue, root)
    for _, inst in ipairs(root:GetDescendants()) do
        push(queue, inst)
    end
end

local function processTree(root)
    pcall(process, root)
    for _, inst in ipairs(root:GetDescendants()) do
        pcall(process, inst)
    end
end

local function fullSweep(petsFirst)
    applyWorld()
    reattachUnwanted()
    local all = Workspace:GetDescendants()
    for _, inst in ipairs(all) do
        if KIND[inst.ClassName] == "rig" then
            pcall(handlers.rig, inst) -- identifica os pets antes de tratar as peças
        end
    end
    if petsFirst then
        for model in pairs(petModels) do
            pushTree(fastQueue, model)
        end
    end
    for _, inst in ipairs(all) do
        push(slowQueue, inst)
    end
    pushTree(slowQueue, Lighting)
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        for _, inst in ipairs(playerGui:GetDescendants()) do
            local kind = KIND[inst.ClassName]
            if kind == "gui" or kind == "effect" or kind == "box" then
                push(slowQueue, inst)
            end
        end
    end
end

---------------------------------------------------------------------
-- CONGELAR PETS NA BASE
---------------------------------------------------------------------
local function thawPet(model)
    local data = frozen[model]
    if not data then
        return
    end
    frozen[model] = nil
    for _, connection in ipairs(data.connections) do
        pcall(connection.Disconnect, connection)
    end
    processTree(model) -- solta as peças antes de voltar a animar
    for _, animate in ipairs(data.scripts) do
        pcall(function()
            animate.Enabled = true
        end)
    end
    for track, info in pairs(data.tracks) do
        pcall(function()
            track:Play(0.1, info.weight, info.speed)
        end)
    end
end

local function freezePet(model)
    if frozen[model] then
        return
    end
    local data = { origin = model:GetPivot().Position, connections = {}, scripts = {}, tracks = {} }
    frozen[model] = data

    local function listen(signal, callback)
        data.connections[#data.connections + 1] = signal:Connect(callback)
    end
    local function stopTrack(track)
        pcall(function()
            if track.Looped then
                -- Guarda para tocar de novo ao descongelar
                data.tracks[track] = {
                    speed = track.Speed ~= 0 and track.Speed or 1,
                    weight = track.WeightTarget > 0 and track.WeightTarget or 1,
                }
            end
            track:Stop(0)
        end)
    end
    local function inspect(inst)
        if inst:IsA("Animator") then
            listen(inst.AnimationPlayed, stopTrack)
            for _, track in ipairs(inst:GetPlayingAnimationTracks()) do
                stopTrack(track)
            end
        elseif inst.Name == "Animate" and inst:IsA("LocalScript") and inst.Enabled then
            data.scripts[#data.scripts + 1] = inst
            inst.Enabled = false
        end
    end
    for _, inst in ipairs(model:GetDescendants()) do
        pcall(inspect, inst)
    end
    listen(model.DescendantAdded, function(inst)
        pcall(inspect, inst)
    end)
    -- Foi para o personagem, para a mochila ou saiu da base: solta na hora
    listen(model.AncestryChanged, function()
        if frozen[model] == data and classify(model) ~= "plot" then
            thawPet(model)
        end
    end)
    processTree(model)
end

local function thawAll()
    local list = {}
    for model in pairs(frozen) do
        list[#list + 1] = model
    end
    for _, model in ipairs(list) do
        thawPet(model)
    end
end

---------------------------------------------------------------------
-- PET NA MÃO
---------------------------------------------------------------------
local function heldRootOf(part, character)
    local nearest = nil
    local current = part.Parent
    while current and current ~= Workspace and current ~= character do
        if petModels[current] ~= nil then
            return current
        end
        if plotContainers[current] then
            break
        end
        if not nearest and current:IsA("Model") then
            nearest = current
        end
        current = current.Parent
    end
    return nearest or part
end

local function markHeld(root, now)
    local isNew = heldRoots[root] == nil
    heldRoots[root] = now
    local current = root
    while current and current ~= Workspace do
        if frozen[current] then
            thawPet(current)
        end
        current = current.Parent
    end
    if isNew then
        processTree(root) -- volta a aparecer na hora, sem esperar a fila
    end
end

local function updateHeld()
    local now = os.clock()
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, part in ipairs(root:GetConnectedParts(true)) do
                local record = records[part]
                local anchoredByUs = record and record.Anchored and record.Anchored.v == true
                if anchoredByUs or not part.Anchored then
                    local loose = not part:IsDescendantOf(character)
                    local model = part:FindFirstAncestorOfClass("Model")
                    if loose or (model ~= character and not part:FindFirstAncestorOfClass("Accessory")) then
                        markHeld(heldRootOf(part, character), now)
                    end
                end
            end
            -- Pet que segue o ladrão sem estar soldado
            if player:GetAttribute("Stealing") then
                local near = {}
                for model, zone in pairs(petModels) do
                    if zone ~= "plot" and model.Parent and (model:GetPivot().Position - root.Position).Magnitude <= 10 then
                        near[#near + 1] = model
                    end
                end
                for _, model in ipairs(near) do
                    markHeld(model, now)
                end
            end
        end
    end
    -- Pet congelado que o jogo moveu: solta até ele parar de novo
    local moved = {}
    for model, data in pairs(frozen) do
        if (model:GetPivot().Position - data.origin).Magnitude > 2 then
            moved[#moved + 1] = model
        end
    end
    for _, model in ipairs(moved) do
        thawPet(model)
    end
    local released = {}
    for root, seen in pairs(heldRoots) do
        if now - seen > 0.6 then
            released[#released + 1] = root
        end
    end
    for _, root in ipairs(released) do
        heldRoots[root] = nil
        pushTree(fastQueue, root)
    end
end

-- Pet comprado anda da esteira até a base: reavalia ao trocar de área
-- Posição de uma peça real: o pivô pode não acompanhar modelos sem PrimaryPart
local function trackMotion(model)
    local motion = rigMotion[model]
    if not motion or motion.moved then
        return
    end
    local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
    if not part then
        return
    end
    motion.origin = motion.origin or part.Position
    if (part.Position - motion.origin).Magnitude > 1 then
        motion.moved = true
    elseif os.clock() - motion.since > CONFIG.SettleTime then
        motion.settled = true
    end
end

local lastPositions = {} -- [Model] = posição na checagem anterior
local function updatePets()
    local gone, changed, still = {}, {}, {}
    for model, lastZone in pairs(petModels) do
        if not model:IsDescendantOf(Workspace) or Players:GetPlayerFromCharacter(model) then
            gone[#gone + 1] = model
        else
            trackMotion(model)
            local zone, _, topPet = classify(model)
            local position = model:GetPivot().Position
            local last = lastPositions[model]
            lastPositions[model] = position
            -- Só congela pet parado: o recém-comprado ainda está andando até o lugar
            if State.Freeze and zone == "plot" and topPet == model and not frozen[model]
                and last and (position - last).Magnitude < 0.5 then
                still[#still + 1] = model
            end
            if zone ~= lastZone then
                changed[model] = zone
            end
        end
    end
    for _, model in ipairs(gone) do
        petModels[model] = nil
        rigMotion[model] = nil
        lastPositions[model] = nil
        thawPet(model)
    end
    for model, zone in pairs(changed) do
        petModels[model] = zone or false
        pushTree(fastQueue, model)
    end
    local started = os.clock()
    for _, model in ipairs(still) do
        if State.Freeze and Session.Alive and heldRoots[model] == nil then
            freezePet(model)
        end
        if os.clock() - started > CONFIG.FrameBudget then
            task.wait()
            started = os.clock()
        end
    end
end

-- Descarta registros mortos e reaplica o que o jogo alterou
local function checkRecords()
    local list = {}
    for inst in pairs(records) do
        list[#list + 1] = inst
    end
    local started = os.clock()
    for _, inst in ipairs(list) do
        if not Session.Alive then
            return
        end
        local record = records[inst]
        if record then
            if not inst:IsDescendantOf(game) then
                restoreInstance(inst)
            else
                for prop, entry in pairs(record) do
                    if not sameValue(prop, inst[prop], entry.v) then
                        push(fastQueue, inst)
                        break
                    end
                end
            end
        end
        if os.clock() - started > CONFIG.FrameBudget / 2 then
            RunService.Heartbeat:Wait()
            started = os.clock()
        end
    end
    reattachUnwanted()
    applyWorld()
end

---------------------------------------------------------------------
-- LOOPS
---------------------------------------------------------------------
local function every(interval, callback)
    task.spawn(function()
        while Session.Alive do
            task.wait(interval)
            if Session.Alive and anyActive() then
                pcall(callback)
            end
        end
    end)
end

local function setOption(name, enabled)
    local wasActive = anyActive()
    State[name] = enabled
    task.spawn(function()
        if name == "Freeze" and not enabled then
            thawAll()
        end
        if not wasActive then
            pcall(refreshPlots) -- parado, o script não acompanha as bases
        end
        if not Session.Alive then
            return
        end
        if name == "Freeze" and enabled then
            fullSweep(true)
            pcall(updatePets)
            return
        end
        if not anyActive() then
            table.clear(heldRoots)
        end
        fullSweep(true)
        if not anyActive() then
            table.clear(petModels)
            table.clear(rigMotion)
            table.clear(lastPositions)
        end
    end)
end

local JOINTS = { Weld = true, WeldConstraint = true, Motor6D = true, RigidConstraint = true }

local function startOptimizer()
    pcall(refreshPlots)
    if not Session.Alive then
        return
    end

    -- Com tudo desligado, os eventos não fazem nada
    connect(Workspace.DescendantAdded, function(inst)
        if not anyActive() then
            return
        end
        if State.Freeze and JOINTS[inst.ClassName] then
            task.defer(function()
                if Session.Alive then
                    pcall(updateHeld) -- pet acabou de ser soldado em alguém
                end
            end)
        end
        push(fastQueue, inst)
        if KIND[inst.ClassName] == "rig" then
            -- Identifica o pet antes de a fila tratar as peças dele
            task.defer(function()
                local ok, model = pcall(handlers.rig, inst, true)
                if ok and model then
                    pushTree(fastQueue, model)
                end
            end)
        end
    end)
    connect(Workspace.DescendantRemoving, function(inst)
        -- Saiu do mapa (mochila, pool...): devolve o original
        if records[inst] then
            task.defer(function()
                if records[inst] and not inst:IsDescendantOf(Workspace) then
                    restoreInstance(inst)
                end
            end)
        end
    end)
    connect(Lighting.DescendantAdded, function(inst)
        if anyActive() then
            push(fastQueue, inst)
        end
    end)
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        connect(playerGui.DescendantAdded, function(inst)
            local kind = KIND[inst.ClassName]
            if anyActive() and (kind == "gui" or kind == "effect" or kind == "box") then
                push(fastQueue, inst)
            end
        end)
    end

    task.spawn(function()
        while Session.Alive do
            local started = os.clock()
            repeat
                local inst = pop(fastQueue) or pop(slowQueue)
                if not inst then
                    break
                end
                local ok, newPet = pcall(process, inst)
                if ok and newPet then
                    pushTree(fastQueue, newPet)
                end
            until os.clock() - started > CONFIG.FrameBudget
            task.wait()
        end
    end)

    if anyActive() then
        fullSweep(true) -- o usuário clicou enquanto o script carregava
    end
    every(CONFIG.HeldInterval, updateHeld)
    every(CONFIG.PetInterval, updatePets)
    every(CONFIG.CheckInterval, checkRecords)
    every(CONFIG.PlotInterval, refreshPlots)
    every(CONFIG.SweepInterval, fullSweep)
end

---------------------------------------------------------------------
-- LIMPEZA COMPLETA
---------------------------------------------------------------------
local screenGui = nil
local openPanel = nil -- reabre o painel se estiver minimizado
local mainPanel = nil -- painel principal já criado
local requestKey      -- abre a tela de key

function Session.Cleanup()
    if not Session.Alive then
        return
    end
    Session.Alive = false
    for name in pairs(State) do
        State[name] = false
    end
    pcall(thawAll)
    pcall(applyWorld)
    for _, connection in ipairs(connections) do
        pcall(connection.Disconnect, connection)
    end
    table.clear(connections)
    if screenGui then
        pcall(screenGui.Destroy, screenGui)
        screenGui = nil
    end
    local list = {}
    for inst in pairs(records) do
        list[#list + 1] = inst
    end
    for index, inst in ipairs(list) do
        restoreInstance(inst)
        if index % 400 == 0 then
            task.wait()
        end
    end
    list = {}
    for appearance in pairs(detached) do
        list[#list + 1] = appearance
    end
    for _, appearance in ipairs(list) do
        reattach(appearance)
    end
    table.clear(petModels)
    table.clear(rigMotion)
    table.clear(heldRoots)
    if env[GLOBAL_KEY] == Session then
        env[GLOBAL_KEY] = nil
    end
end

---------------------------------------------------------------------
-- KEY SYSTEM
---------------------------------------------------------------------
local KeySystem = {}

local KEY_MESSAGES = {
    empty = "Digite a sua key",
    invalid = "Key inválida",
    hwid = "Key vinculada a outro dispositivo (HWID)",
    connection = "Erro ao conectar no servidor de keys",
}

local function trim(value)
    return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normalizeHWID(value)
    return (string.lower(tostring(value or "")):gsub("%s+", ""))
end

local cachedHWID = nil
local function GetHWID()
    if cachedHWID then
        return cachedHWID
    end
    local sources = {
        function() return game:GetService("RbxAnalyticsService"):GetClientId() end,
        function() return gethwid() end,
        function() return get_hwid() end,
    }
    for _, source in ipairs(sources) do
        local ok, value = pcall(source)
        value = ok and normalizeHWID(value) or ""
        if value ~= "" then
            cachedHWID = value
            return value
        end
    end
    return ""
end

local function fetchKeys()
    local url = KEY_CONFIG.RemoteKeysURL .. "?t=" .. tostring(os.time())
    local sources = {
        function() return game.HttpGet(game, url) end,
        function() return game:HttpGet(url) end,
        function()
            local send = request or http_request or (syn and syn.request)
            local response = send({ Url = url, Method = "GET" })
            return response.StatusCode == 200 and response.Body or nil
        end,
    }
    for _, source in ipairs(sources) do
        local ok, body = pcall(source)
        -- Página de erro ("404: Not Found" ou HTML) não é lista de keys
        if ok and type(body) == "string" and trim(body) ~= ""
            and not string.find(body, "^%s*%d%d%d:%s") and not string.find(body, "^%s*<") then
            return body
        end
    end
    return nil
end

-- Retorna: aprovada?, motivo ("empty", "invalid", "hwid" ou "connection")
function KeySystem.Validate(key)
    key = trim(key)
    if key == "" then
        return false, "empty"
    end
    local body = fetchKeys()
    if not body then
        return false, "connection"
    end
    body = string.gsub(body, "^\239\187\191", "") -- BOM de alguns editores
    local hwid = GetHWID()
    local reason = "invalid"
    for line in string.gmatch(body, "[^\r\n]+") do
        line = trim(line)
        local isComment = string.sub(line, 1, 1) == "#" or string.sub(line, 1, 2) == "--"
        if line ~= "" and not isComment then
            local separator = string.find(line, ":", 1, true)
            local name = trim(separator and string.sub(line, 1, separator - 1) or line)
            if name == key then
                if not separator then
                    return true
                end
                -- A mesma key pode aparecer em várias linhas, uma por aparelho
                local allowed = normalizeHWID(string.sub(line, separator + 1))
                if allowed ~= "" and allowed == hwid then
                    return true
                end
                reason = "hwid"
            end
        end
    end
    return false, reason
end

function KeySystem.Load()
    local ok, value = pcall(function()
        return readfile(KEY_CONFIG.KeyFileName)
    end)
    value = ok and trim(value) or ""
    return value ~= "" and value or nil
end

function KeySystem.Save(key)
    return (pcall(function()
        writefile(KEY_CONFIG.KeyFileName, trim(key))
    end))
end

function KeySystem.Delete()
    local deleted = pcall(function()
        delfile(KEY_CONFIG.KeyFileName)
    end)
    if not deleted and KeySystem.Load() then
        KeySystem.Save("") -- executor sem delfile
    end
end

local function copyText(text)
    return pcall(function()
        setclipboard(text)
    end) or pcall(function()
        toclipboard(text)
    end)
end

---------------------------------------------------------------------
-- INTERFACE
---------------------------------------------------------------------
local RED = Color3.fromRGB(255, 25, 25)
local DARK_RED = Color3.fromRGB(160, 0, 0)
local BLACK = Color3.fromRGB(14, 14, 18)
local PANEL = Color3.fromRGB(24, 24, 30)
local OFF = Color3.fromRGB(48, 48, 56)
local WHITE = Color3.fromRGB(240, 240, 240)
local GRAY = Color3.fromRGB(150, 150, 160)

local function create(class, props, parent)
    local inst = Instance.new(class)
    for prop, value in pairs(props) do
        inst[prop] = value
    end
    inst.Parent = parent
    return inst
end

local function round(parent, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function label(parent, text, position, size, props)
    local inst = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = position,
        Size = size,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = WHITE,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    for prop, value in pairs(props or {}) do
        inst[prop] = value
    end
    return inst
end

local function animatedBorder(parent)
    local stroke = create("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
    local gradient = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, RED),
            ColorSequenceKeypoint.new(0.35, BLACK),
            ColorSequenceKeypoint.new(0.65, DARK_RED),
            ColorSequenceKeypoint.new(1, RED),
        }),
    }, stroke)
    TweenService:Create(gradient,
        TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
        { Rotation = 360 }):Play()
end

-- Arraste por mouse e toque. Retorna função que diz se houve arraste.
local function makeDraggable(handle, target)
    local dragInput, startInput, startPosition
    local moved = false
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput, startInput, startPosition = input, input.Position, target.Position
            moved = false
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if not dragInput then
            return
        end
        local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if isMouse or input == dragInput then
            local delta = input.Position - startInput
            if delta.Magnitude > 6 then
                moved = true
            end
            if moved then
                target.Position = UDim2.new(
                    startPosition.X.Scale, startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
            end
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if dragInput and (input == dragInput or (input.UserInputType == Enum.UserInputType.MouseButton1
            and dragInput.UserInputType == Enum.UserInputType.MouseButton1)) then
            dragInput = nil
        end
    end)
    return function()
        return moved
    end
end

local function mountGui()
    screenGui = create("ScreenGui", {
        Name = GUI_NAME,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, nil)
    local hosts = {
        function() return gethui() end,
        function() return game:GetService("CoreGui") end,
        function() return LocalPlayer:WaitForChild("PlayerGui", 10) end,
    }
    for _, host in ipairs(hosts) do
        local ok = pcall(function()
            screenGui.Parent = host()
        end)
        if ok and screenGui.Parent then
            break
        end
    end
end

local function newWindow(height, title, subtitle)
    local window = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(310, height),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
        Active = true,
    }, screenGui)
    round(window, 12)
    animatedBorder(window)
    local camera = Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    create("UIScale", {
        Scale = math.clamp(math.min(1, (viewport.Y - 30) / height), 0.5, 1),
    }, window)

    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
        Active = true,
    }, window)
    round(header, 12)
    create("Frame", {
        Position = UDim2.new(0, 10, 1, -2),
        Size = UDim2.new(1, -20, 0, 2),
        BackgroundColor3 = RED,
        BorderSizePixel = 0,
    }, header)
    label(header, title, UDim2.fromOffset(12, 6), UDim2.new(1, -80, 0, 20),
        { TextColor3 = RED, TextSize = 14, Font = Enum.Font.GothamBlack })
    label(header, subtitle, UDim2.fromOffset(12, 26), UDim2.new(1, -80, 0, 14),
        { TextColor3 = GRAY, TextSize = 11, Font = Enum.Font.Gotham })

    -- Teias nos cantos
    label(window, "🕸️", UDim2.new(0, 4, 1, -34), UDim2.fromOffset(30, 30),
        { TextSize = 24, TextTransparency = 0.6 })
    label(window, "🕸️", UDim2.new(1, -34, 1, -34), UDim2.fromOffset(30, 30),
        { TextSize = 24, TextTransparency = 0.6 })
    label(window, "🕷️ yerdna 🕸️ L: ocultar/mostrar", UDim2.new(0, 0, 1, -26), UDim2.new(1, 0, 0, 20),
        { TextColor3 = DARK_RED, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center })

    local function headerButton(text, offset, callback)
        local button = create("TextButton", {
            Position = UDim2.new(1, offset, 0, 10),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = BLACK,
            AutoButtonColor = true,
            Font = Enum.Font.GothamBold,
            Text = text,
            TextColor3 = RED,
            TextSize = 14,
        }, header)
        round(button, 8)
        connect(button.Activated, callback)
    end
    makeDraggable(header, window)
    return window, headerButton
end

local function actionButton(parent, text, callback, props)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = DARK_RED,
        AutoButtonColor = true,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = WHITE,
        TextSize = 13,
    }, parent)
    for prop, value in pairs(props or {}) do
        button[prop] = value
    end
    round(button, 8)
    connect(button.Activated, function()
        callback(button)
    end)
    return button
end

local toggleRenders = {}
local function toggleRow(parent, order, title, description, stateName)
    local row = create("TextButton", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = PANEL,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    round(row, 8)
    label(row, title, UDim2.fromOffset(10, 6), UDim2.new(1, -70, 0, 18))
    label(row, description, UDim2.fromOffset(10, 25), UDim2.new(1, -70, 0, 14),
        { TextColor3 = GRAY, TextSize = 10, Font = Enum.Font.Gotham })
    local track = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(44, 22),
        BorderSizePixel = 0,
    }, row)
    round(track, 11)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, track)
    round(knob, 9)

    local function render(duration)
        local on = State[stateName]
        local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(track, info, { BackgroundColor3 = on and RED or OFF }):Play()
        TweenService:Create(knob, info, { Position = UDim2.new(0, on and 24 or 2, 0.5, 0) }):Play()
    end
    render(0)
    toggleRenders[#toggleRenders + 1] = render
    connect(row.Activated, function()
        setOption(stateName, not State[stateName])
        render(0.18)
    end)
end

local function memoryMb()
    local ok, value = pcall(function()
        return game:GetService("Stats"):GetTotalMemoryUsageMb()
    end)
    return ok and math.floor(value) or 0
end

local function buildMain()
    local window, headerButton = newWindow(530, "🕷️ YERDNA ANTI-LAG V2 🕷️", "Steal a Brainrot • limpeza extrema")

    -- Botão flutuante (reabre no celular)
    local bubble = create("TextButton", {
        Position = UDim2.new(0, 14, 0.4, 0),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = BLACK,
        Text = "🕷️",
        TextSize = 24,
        Visible = false,
    }, screenGui)
    round(bubble, 23)
    animatedBorder(bubble)
    local wasDragged = makeDraggable(bubble, bubble)
    openPanel = function()
        bubble.Visible = false
        window.Visible = true
    end
    mainPanel = {
        Open = openPanel,
        Hide = function()
            openPanel = nil -- a tecla L não pode reabrir o painel bloqueado
            bubble.Visible = false
            window.Visible = false
        end,
    }
    connect(bubble.Activated, function()
        if not wasDragged() then
            mainPanel.Open()
        end
    end)
    headerButton("–", -68, function()
        window.Visible = false
        bubble.Visible = true
    end)
    headerButton("X", -36, function()
        task.spawn(Session.Cleanup)
    end)

    local status = label(window, "Carregando...", UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 18),
        { TextColor3 = WHITE, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center })
    local list = create("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 78),
        Size = UDim2.new(1, -20, 1, -112),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = RED,
    }, window)
    create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    toggleRow(list, 1, "🕷️ Limpar Esteira", "Só os pets e itens da esteira", "Belt")
    toggleRow(list, 2, "🕸️ Limpar Meio", "Máquinas, lojas, portal, árvore, roleta e enfeites", "Middle")
    toggleRow(list, 3, "🕷️ Remover efeitos dos pets", "Partículas, luzes, brilhos e trilhas", "Effects")
    toggleRow(list, 4, "🕸️ Pets Cinza", "Todos os pets em cinza sólido, sem textura", "Gray")
    toggleRow(list, 5, "🕷️ Congelar Pets na Base", "Para os pets das bases; na mão, solta", "Freeze")
    toggleRow(list, 6, "🕸️ Modo massinha", "Remove texturas e reflexos do cenário", "Clay")
    toggleRow(list, 7, "🕷️ Otimização extrema", "Sombras, pós-efeitos e água", "Light")
    toggleRow(list, 8, "🕸️ Ocultar prompts do meio", "No celular, impede comprar na esteira", "Prompts")
    actionButton(list, "🧹 LIMPAR MEMÓRIA", function(button)
        local before = memoryMb()
        button.Text = "Limpando..."
        task.spawn(function()
            pcall(checkRecords)
            pcall(function()
                collectgarbage("collect") -- só alguns executores permitem
            end)
            task.wait(0.5)
            if Session.Alive then
                button.Text = string.format("Memória: %d → %d MB", before, memoryMb())
                task.wait(2)
                if Session.Alive then
                    button.Text = "🧹 LIMPAR MEMÓRIA"
                end
            end
        end)
    end, { LayoutOrder = 9 })
    if KEY_CONFIG.Enabled then
        actionButton(list, "🔑 TROCAR / RESETAR KEY", function()
            KeySystem.Delete()
            -- Sem key aprovada nada fica ligado: desfaz tudo e volta ao início
            for name in pairs(State) do
                State[name] = name == "Freeze"
            end
            setOption("Freeze", false)
            for _, render in ipairs(toggleRenders) do
                render(0)
            end
            mainPanel.Hide()
            requestKey("Key removida. Digite uma nova key.")
        end, { LayoutOrder = 10, BackgroundColor3 = PANEL })
    end

    local frames, last = 0, os.clock()
    connect(RunService.RenderStepped, function()
        frames = frames + 1
        local now = os.clock()
        if now - last >= 1 then
            local pending = (fastQueue.tail - fastQueue.head + 1) + (slowQueue.tail - slowQueue.head + 1)
            status.Text = string.format("FPS %d  •  Bases %d  •  %s", math.floor(frames / (now - last) + 0.5),
                #plotBoxes, pending > 0 and ("Fila " .. pending) or (anyActive() and "Ativo 🕷️" or "Tudo desligado"))
            frames, last = 0, now
        end
    end)
end

local function showKeyWindow(initialMessage, onSuccess)
    local firstConnection = #connections + 1
    local window, headerButton = newWindow(326, "🕷️ YERDNA KEY SYSTEM 🕷️", "🕸️ Verificação de acesso")
    headerButton("X", -36, function()
        task.spawn(Session.Cleanup)
    end)
    local box = create("TextBox", {
        Position = UDim2.fromOffset(14, 62),
        Size = UDim2.new(1, -28, 0, 38),
        BackgroundColor3 = PANEL,
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        PlaceholderText = "Cole sua key aqui",
        PlaceholderColor3 = GRAY,
        Text = "",
        TextColor3 = WHITE,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, window)
    round(box, 8)
    local status = label(window, initialMessage or "Cole sua key e toque em Verificar",
        UDim2.fromOffset(14, 236), UDim2.new(1, -28, 0, 46), {
            TextColor3 = initialMessage and RED or GRAY,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
    local function setStatus(text, color)
        status.Text = text
        status.TextColor3 = color
    end

    local ownConnections = {}
    local function close()
        for _, connection in ipairs(ownConnections) do
            pcall(connection.Disconnect, connection)
            local index = table.find(connections, connection)
            if index then
                table.remove(connections, index)
            end
        end
        window:Destroy()
    end

    local busy = false
    actionButton(window, "Verificar Key", function()
        if busy then
            return
        end
        busy = true
        setStatus("Verificando...", GRAY)
        local key = box.Text
        local valid, reason = KeySystem.Validate(key)
        busy = false
        if not Session.Alive then
            return
        end
        if not valid then
            setStatus(KEY_MESSAGES[reason], RED)
            return
        end
        KeySystem.Save(key)
        close()
        onSuccess()
    end, { Position = UDim2.fromOffset(14, 108), Size = UDim2.new(1, -28, 0, 38) })
    actionButton(window, "Copiar Discord / Pegar Key", function()
        if copyText(KEY_CONFIG.DiscordLink) then
            setStatus("Link do Discord copiado!", WHITE)
        else
            setStatus("Abra no navegador: " .. KEY_CONFIG.DiscordLink, WHITE)
        end
    end, { Position = UDim2.fromOffset(14, 152), Size = UDim2.new(1, -28, 0, 36), BackgroundColor3 = PANEL })
    actionButton(window, "Copiar meu HWID", function()
        local hwid = GetHWID()
        if hwid == "" then
            setStatus("Este executor não informa o HWID", RED)
        elseif copyText(hwid) then
            setStatus("HWID copiado!", WHITE)
        else
            setStatus("Seu HWID: " .. hwid, WHITE)
        end
    end, { Position = UDim2.fromOffset(14, 194), Size = UDim2.new(1, -28, 0, 36), BackgroundColor3 = PANEL })

    for index = firstConnection, #connections do
        ownConnections[#ownConnections + 1] = connections[index]
    end
end

-- Só chama onSuccess com uma key aprovada
local function login(onSuccess)
    local message = nil
    local saved = KeySystem.Load()
    if saved then
        local valid, reason = KeySystem.Validate(saved)
        if not Session.Alive then
            return
        end
        if valid then
            onSuccess()
            return
        end
        -- Falha de internet não apaga a key; só key recusada pelo servidor
        if reason ~= "connection" then
            KeySystem.Delete()
        end
        message = KEY_MESSAGES[reason]
    end
    showKeyWindow(message, onSuccess)
end

---------------------------------------------------------------------
-- INÍCIO
---------------------------------------------------------------------
mountGui()

-- L esconde/mostra tudo; os toggles e loops continuam rodando
connect(UserInputService.InputBegan, function(input, gameProcessed)
    if gameProcessed or input.KeyCode ~= Enum.KeyCode.L
        or UserInputService:GetFocusedTextBox() or not screenGui then
        return
    end
    screenGui.Enabled = not screenGui.Enabled
    if screenGui.Enabled and openPanel then
        openPanel()
    end
end)

local function start()
    if mainPanel then
        openPanel = mainPanel.Open -- voltou da troca de key: reaproveita o painel
        openPanel()
        return
    end
    buildMain()
    startOptimizer()
    print("[YERDNA ANTI-LAG V2] Carregado, tudo desligado. Bases encontradas: " .. #plotBoxes)
    if #plotBoxes == 0 then
        warn("[YERDNA ANTI-LAG V2] Nenhuma base identificada: a limpeza vai esconder só objetos reconhecidos pelo nome.")
    end
end

requestKey = function(message)
    showKeyWindow(message, start)
end

if KEY_CONFIG.Enabled then
    task.spawn(login, start)
else
    start()
end
