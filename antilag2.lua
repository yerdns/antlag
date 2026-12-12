--========================================================
-- YERDNA ANTI LAG 7.5 FREE (PET-SAFE)
-- STEAL A BRAINROT EDITION — VERSÃO GRATUITA, SEM KEY
-- Otimizador LOCAL (client-side / LocalScript)
--
-- • Sem tela de key, HWID, lista remota, arquivo salvo ou keys locais:
--   ao executar, o painel principal abre na hora.
-- • Pets/brainrots da esteira e das bases ficam 100% intactos: nada é
--   escondido, ancorado, desancorado, congelado, re-texturizado ou
--   desativado neles (scripts, animações, BillboardGui, ProximityPrompt,
--   ClickDetector). Proteção por nome (Brainrot, Pet, Conveyor, Esteira,
--   Belt, Track, Carpet, Animal, Rare, Legendary, Mythic, God, Secret...),
--   por modelo animado que não é jogador, por BillboardGui de renda
--   ("$/s"/raridade) e por ProximityPrompt de compra/roubo — inclusive
--   para pets que spawnam depois.
-- • Enfeites (árvores, pedras, cercas, plantas, postes, prédios
--   externos...) ficam invisíveis mas SÓLIDOS; portal/roleta/natal/lojas
--   escondidos; partículas, fumaça, luzes extras e sombras desligadas;
--   SmoothPlastic no resto. Chão, paredes das bases, esteira e
--   botões/pads funcionais continuam visíveis e sólidos.
-- • Botões: Otimização Extrema, Modo Massinha (FPS Máximo) e Limpar
--   Memória. Desligar restaura tudo (em lotes).
--
-- Atalho no PC: RightShift mostra/esconde o painel.
--========================================================

local antiLagStarted = false

local function StartAntiLag()
    if antiLagStarted then
        return
    end
    antiLagStarted = true

    --========================================================
    -- SERVIÇOS
    --========================================================
    local Players                = game:GetService("Players")
    local Lighting               = game:GetService("Lighting")
    local Workspace              = game:GetService("Workspace")
    local RunService             = game:GetService("RunService")
    local Stats                  = game:GetService("Stats")
    local UserInputService       = game:GetService("UserInputService")
    local TweenService           = game:GetService("TweenService")
    local ProximityPromptService = game:GetService("ProximityPromptService")

    local Player    = Players.LocalPlayer
    local PlayerGui = Player:WaitForChild("PlayerGui")

    -- Fecha versões anteriores (o Destroying delas restaura tudo).
    -- (inclui a tela de key das versões pagas, se estiver aberta)
    for _, name in ipairs({
        "YerdnaKeySystem",
        "YerdnaAntiLag60", "YerdnaAntiLag61", "YerdnaAntiLag62", "YerdnaAntiLag63",
        "YerdnaAntiLag70", "YerdnaAntiLag71", "YerdnaAntiLag72", "YerdnaAntiLag73",
        "YerdnaAntiLag74", "YerdnaAntiLag75", "YerdnaAntiLag75Free",
    }) do
        local previous = PlayerGui:FindFirstChild(name)
        if previous then
            previous:Destroy()
        end
    end

    --========================================================
    -- CONFIGURAÇÃO
    --========================================================
    local CONFIG = {
        -- Efeitos visuais
        DisableParticles         = true,  -- ParticleEmitter, Trail, Beam, Fire, Smoke, Sparkles
        DisablePostEffects       = true,  -- Bloom, Blur, SunRays, ColorCorrection, DepthOfField
        DisableShadows           = true,  -- GlobalShadows + CastShadow das peças
        SmoothPlasticMaterials   = true,  -- troca todos os materiais por SmoothPlastic
        DisableTerrainDecoration = true,  -- grama animada e ondas da água

        -- Brainrots (pets) fora da mão dos jogadores
        -- PET-SAFE: brainrots NÃO são congelados nem ancorados nesta variação
        FreezeBrainrots      = false, -- (true na versão normal)
        AnchorBrainrots      = false, -- (true na versão normal)

        -- Proteção de pets/brainrots/esteira (PET-SAFE)
        ProtectPets = true,
        -- Palavra inteira do nome (CamelCase/_/espaço separam; aceita plural)
        PetKeywords = {
            "brainrot", "pet", "conveyor", "esteira", "belt", "track", "carpet",
            "animal", "rare", "legendary", "mythic", "god", "godly", "secret",
            "epic", "common", "uncommon",
        },
        -- Texto de BillboardGui que identifica pet (minúsculas, trecho)
        PetTextHints = {
            "/s", "legendary", "mythic", "secret", "brainrot god", "epic", "rare",
        },
        -- ActionText/ObjectText de ProximityPrompt de pet (minúsculas, trecho)
        PetPromptHints = {
            "steal", "roubar", "buy", "comprar", "purchase", "grab", "pegar",
            "collect", "coletar", "pick", "place", "colocar", "sell", "vender",
        },
        -- Dono da evidência (prompt/billboard) = Model pai; se ele for maior
        -- que isto, protege só a peça que segura o prompt/billboard.
        PetOwnerMaxDescendants = 400,
        PetTextWatchMax        = 600, -- máx. textos de billboard observados

        -- Peças funcionais: nunca escondidas nem sem colisão
        FunctionalKeywords = {
            "button", "pad", "collect", "claim", "lock", "laser", "sell",
            "spawn", "checkpoint", "floor", "ground", "baseplate", "door", "gate",
        },

        -- Enfeites estáticos: invisíveis, mas a colisão continua
        DecorKeywords = {
            "rock", "stone", "pedra", "fence", "cerca", "bush", "arbusto",
            "flower", "flor", "plant", "planta", "decor", "decoration", "deco",
            "enfeite", "building", "predio", "lamp", "lamppost", "streetlight",
            "poste", "cloud", "nuvem", "palm", "statue", "estatua", "leaves",
            "leaf", "trunk", "mountain", "montanha", "cactus", "mushroom",
        },
        DecorRemoveCollision = false, -- true = enfeites também sem colisão

        DisableLights = true, -- PointLight/SpotLight/SurfaceLight fora dos pets

        -- Máquinas do mapa / das bases
        HideMachines         = true,
        DisableMachineScripts = true, -- só scripts LOCAIS dentro de máquinas
        MachineKeywords = {
            "machine", "maquina", "máquina", -- conveyor/esteira: protegidos no PET-SAFE
            "upgrader", "craft", "fuse", "fusion", "fusao", "fusão",
            "generator", "gerador",
        },

        -- Estruturas pesadas do mapa (7.1)
        HideHeavyStructures     = true,
        DisableStructureScripts = true, -- só scripts de cliente sem prompt/botão ao lado
        -- Palavra INTEIRA do nome (CamelCase, _ e espaços separam; aceita plural)
        StructureTokenKeywords = {
            "trade", "portal", "plaza",
            "wheel", "roleta", "spin",
            "christmas", "tree", "natal", "xmas", "gift",
            "shop", "loja", "store", "merchant", "robux",
        },
        -- Trecho em qualquer lugar do nome (nomes colados, ex.: "christmastree")
        StructureSubstringKeywords = {
            "christmas", "xmas", "roleta", "merchant", "robux",
            "tradeplaza", "spinwheel",
        },
        -- Veto: um nome com qualquer uma destas palavras nunca vira estrutura
        StructureExcludeKeywords = {
            "plot", "base", "baseplate",
        },
        -- NPC (modelo com Humanoid) só vira estrutura pelo próprio nome
        -- se tiver uma destas palavras (brainrots na base ficam protegidos)
        StructureNpcKeywords = {
            "merchant", "shop", "loja", "store", "robux", "trade", "npc", "vendor",
        },
        KeepStructureFloorsVisible = false, -- true = chão das estruturas visível
        StructureEnforceInterval   = 2,     -- s entre reaplicações (jogo re-acendendo)
        StreamImmediatePerFrame    = 60,    -- itens de estrutura ocultos na hora por frame
        -- Proteção do chão (valores NÃO calibrados, em studs)
        FloorMinSpan       = 30, -- largura X e Z mínimas para ser "chão"
        FloorMaxThickness  = 6,  -- altura máxima para ser "chão"
        FloorProbeDistance = 10, -- raio para baixo a partir do HumanoidRootPart

        -- Modo Massinha (botão próprio no painel)
        PotatoMaterial = Enum.Material.SmoothPlastic,

        -- Pets na mão / perto do jogador
        CarryCheckInterval = 0.25, -- verificação dos poucos pets liberados (não do mapa)
        CarryGrace         = 2,    -- segundos fora da mão/longe antes de congelar de novo

        -- Fatiamento do trabalho (anti-engasgo)
        BatchSize    = 80,    -- objetos por lote
        MaxSliceTime = 0.002, -- no máximo 2 ms de trabalho por frame
        FpsInterval   = 0.5,
        StatsInterval = 1,
    }

    --========================================================
    -- CORES (tema escuro)
    --========================================================
    local C = {
        Bg      = Color3.fromRGB(14, 14, 18),
        Card    = Color3.fromRGB(24, 24, 31),
        Stroke  = Color3.fromRGB(52, 52, 64),
        Accent  = Color3.fromRGB(255, 60, 60),
        Text    = Color3.fromRGB(240, 240, 245),
        SubText = Color3.fromRGB(140, 140, 155),
        Green   = Color3.fromRGB(46, 204, 113),
        Yellow  = Color3.fromRGB(241, 196, 15),
        Red     = Color3.fromRGB(231, 76, 60),
    }

    --========================================================
    -- ESTADO
    --========================================================
    local enabled   = false
    local running   = true
    local restoring = false
    local potatoOn        = false -- Modo Massinha ligado
    local potatoRestoring = false
    local optimizedCount = 0
    local structureCount = 0 -- parte do optimizedCount que veio das estruturas do mapa
    local statusOverrideUntil = 0

    local WEAK = { __mode = "k" }
    local saved         = setmetatable({}, WEAK) -- [inst] = { propriedade = valor original }
    local processed     = setmetatable({}, WEAK) -- [inst] = true (já contado)
    local entityCache   = setmetatable({}, WEAK) -- [model] = true (brainrots congeláveis)
    local machineCache  = setmetatable({}, WEAK) -- [inst] = true/false
    local characters    = setmetatable({}, WEAK) -- [character] = true
    local animHooks     = setmetatable({}, WEAK) -- [animator] = conexão
    local carriedModels = setmetatable({}, WEAK) -- [model] = os.clock() da última vez na mão/perto
    local samplePart    = setmetatable({}, WEAK) -- [model] = uma BasePart do modelo (cache)
    local shownPrompts  = setmetatable({}, WEAK) -- [prompt] = { modelos liberados por ele }
    local structureCache   = setmetatable({}, WEAK) -- [inst] = true/false (nome é estrutura pesada)
    local interactionCache = setmetatable({}, WEAK) -- [container] = tem prompt/clique/botão?
    local floorProtected   = setmetatable({}, WEAK) -- [part] = true (chão pisado, nunca sem colisão)
    local structureMembers = setmetatable({}, WEAK) -- [inst] = true (reaplicação periódica)

    -- Modo Massinha: loja própria de valores originais, para ligar/desligar
    -- independente da Otimização Extrema. Quando os dois mexem na mesma
    -- propriedade, os dois guardam o MESMO original e quem desliga por
    -- último é quem restaura.
    local potatoSaved = setmetatable({}, WEAK) -- [inst] = { propriedade = original }
    local potatoDetached = {}                  -- [SurfaceAppearance] = pai original (forte: está sem pai)
    local potatoDetachedByParent = setmetatable({}, WEAK) -- [pai] = { SurfaceAppearance, ... }

    local connections = {}
    local backpackConnections = {}

    -- Fila de trabalho: objeto + flag "expandir filhos" (varredura incremental)
    local queue, queueExpand, qHead, qTail = {}, {}, 1, 0

    local EFFECT_CLASSES = {
        ParticleEmitter = true, Trail = true, Beam = true,
        Fire = true, Smoke = true, Sparkles = true,
    }

    local LIGHT_CLASSES = {
        PointLight = true, SpotLight = true, SurfaceLight = true,
    }

    local JOINT_CLASSES = {
        Weld = true, WeldConstraint = true, Motor6D = true,
        ManualWeld = true, Snap = true, RigidConstraint = true,
    }

    -- REGRA 2: objetos de interação que NUNCA são tocados
    local INTERACTION_CLASSES = {
        ProximityPrompt = true, ClickDetector = true, TouchTransmitter = true,
    }

    --========================================================
    -- UTILITÁRIOS (sem criar funções novas a cada chamada)
    --========================================================
    local function getP(obj, prop)
        return obj[prop]
    end

    local function setP(obj, prop, value)
        obj[prop] = value
    end

    -- Altera uma propriedade guardando o valor original.
    -- Se o Modo Massinha já mudou esta propriedade, o original verdadeiro
    -- está na loja dele (o valor atual já é o "otimizado").
    local function originalFrom(otherStore, prop, current)
        if otherStore and otherStore[prop] ~= nil then
            return otherStore[prop]
        end
        return current
    end

    local function setProp(obj, prop, value)
        local ok, current = pcall(getP, obj, prop)
        if not ok then
            return false
        end

        local store = saved[obj]
        if current == value then
            -- Já está no valor: só assume a posse se o Massinha mudou antes,
            -- para o desligar do Massinha não desfazer o que este modo quer.
            local other = potatoSaved[obj]
            if other and other[prop] ~= nil then
                if not store then
                    store = {}
                    saved[obj] = store
                end
                if store[prop] == nil then
                    store[prop] = other[prop]
                end
            end
            return false
        end

        if not store then
            store = {}
            saved[obj] = store
        end
        if store[prop] == nil then
            store[prop] = originalFrom(potatoSaved[obj], prop, current)
        end

        return (pcall(setP, obj, prop, value))
    end

    -- Mesmo contrato do setProp, na loja do Modo Massinha.
    local function setPotatoProp(obj, prop, value)
        local ok, current = pcall(getP, obj, prop)
        if not ok then
            return false
        end

        local store = potatoSaved[obj]
        if current == value then
            local other = saved[obj]
            if other and other[prop] ~= nil then
                if not store then
                    store = {}
                    potatoSaved[obj] = store
                end
                if store[prop] == nil then
                    store[prop] = other[prop]
                end
            end
            return false
        end

        if not store then
            store = {}
            potatoSaved[obj] = store
        end
        if store[prop] == nil then
            store[prop] = originalFrom(saved[obj], prop, current)
        end

        return (pcall(setP, obj, prop, value))
    end

    -- SurfaceAppearance não tem Enabled nem Transparency: o único jeito
    -- reversível é tirar do pai e guardar o pai para devolver depois.
    local function detachSurfaceAppearance(sa)
        local parent = sa.Parent
        if not parent or potatoDetached[sa] then
            return false
        end
        if not pcall(setP, sa, "Parent", nil) then
            return false
        end
        potatoDetached[sa] = parent
        local list = potatoDetachedByParent[parent]
        if not list then
            list = {}
            potatoDetachedByParent[parent] = list
        end
        list[#list + 1] = sa
        return true
    end

    -- Contador único de objetos (um objeto conta 1 vez, mesmo com 2 modos).
    -- mode: "main", "structure" (também é main) ou "potato".
    local function countChange(obj, mode)
        local flags = processed[obj]
        if not flags then
            flags = {}
            processed[obj] = flags
            optimizedCount += 1
        end
        if not flags[mode] then
            flags[mode] = true
            if mode == "structure" then
                structureCount += 1
            end
        end
    end

    local function clearCountModes(modes)
        for obj, flags in pairs(processed) do
            for mode in pairs(modes) do
                flags[mode] = nil
            end
            if next(flags) == nil then
                processed[obj] = nil
                optimizedCount -= 1
            end
        end
        if optimizedCount < 0 then
            optimizedCount = 0
        end
    end

    local function enqueue(obj, expand)
        qTail += 1
        queue[qTail] = obj
        queueExpand[qTail] = expand or false
    end

    local function resetQueue()
        queue, queueExpand, qHead, qTail = {}, {}, 1, 0
    end

    local function stopTracks(animator)
        local ok, tracks = pcall(animator.GetPlayingAnimationTracks, animator)
        if ok and tracks then
            for _, track in ipairs(tracks) do
                pcall(track.Stop, track, 0)
            end
        end
    end

    -- Para as animações e bloqueia novas (reversível, nada é destruído).
    local function blockAnimator(animator)
        stopTracks(animator)
        if animHooks[animator] then
            return false
        end
        local ok, conn = pcall(function()
            return animator.AnimationPlayed:Connect(function(track)
                if enabled then
                    track:Stop(0)
                end
            end)
        end)
        if ok then
            animHooks[animator] = conn
            return true
        end
        return false
    end

    --========================================================
    -- PERSONAGENS
    --========================================================
    local function getCharacterOf(obj)
        local a = obj
        while a and a ~= Workspace do
            if characters[a] then
                return a
            end
            if a.Parent == Workspace and a:IsA("Model") and Players:GetPlayerFromCharacter(a) then
                characters[a] = true
                return a
            end
            a = a.Parent
        end
        return nil
    end

    -- Peças do corpo (HumanoidRootPart, membros, acessórios): nunca tocadas.
    local function isBodyPart(part, char)
        if not char then
            return false
        end
        if part.Parent == char then
            return true
        end
        local accessory = part:FindFirstAncestorOfClass("Accessory")
        return accessory ~= nil and accessory:IsDescendantOf(char)
    end

    --========================================================
    -- PETS NA MÃO / LIBERADOS
    --========================================================
    local function getCarried(obj)
        local a = obj
        while a and a ~= Workspace do
            if carriedModels[a] then
                return a
            end
            a = a.Parent
        end
        return nil
    end

    -- Definida mais abaixo (seção ESTRUTURAS PESADAS).
    local getHeavyStructure

    local function isProtected(obj)
        if getCharacterOf(obj) then
            return true
        end
        -- Tool fora de personagem/mochila dentro de uma loja é item de vitrine:
        -- pode ser oculto. Qualquer outra Tool continua protegida.
        if (obj:IsA("Tool") or obj:FindFirstAncestorOfClass("Tool"))
            and not (getHeavyStructure and getHeavyStructure(obj)) then
            return true
        end
        local backpack = Player:FindFirstChildOfClass("Backpack")
        if backpack and obj:IsDescendantOf(backpack) then
            return true
        end
        return getCarried(obj) ~= nil
    end

    -- Peça segura para carregar.
    --  • Sempre: Anchored = false e Massless = true (não trava nem pesa o boneco).
    --  • Só no SEU pet (isLocal = true): CanCollide = false.
    --    Em pets de OPONENTES a colisão/hitbox nunca é alterada (combate intacto).
    -- Welds, Motor6D, Handle e TouchInterest não são tocados.
    local function makeCarrySafePart(part, isLocal)
        local store = saved[part]
        if store then
            store.Anchored = nil
            store.Massless = nil
            if isLocal then
                store.CanCollide = nil
            end
        end
        if part.Anchored then
            pcall(setP, part, "Anchored", false)
        end
        if not part.Massless then
            pcall(setP, part, "Massless", true)
        end
        if isLocal and part.CanCollide then
            pcall(setP, part, "CanCollide", false)
        end
    end

    -- Devolve ao ORIGINAL tudo o que o script alterou dentro de um objeto
    -- (material, transparência, animações bloqueadas...). Só aquele objeto.
    local function restoreSubtree(root)
        local function restoreOne(d)
            local store = saved[d]
            if store then
                for prop, value in pairs(store) do
                    pcall(setP, d, prop, value)
                end
                saved[d] = nil
            end
            local potatoStore = potatoSaved[d]
            if potatoStore then
                for prop, value in pairs(potatoStore) do
                    pcall(setP, d, prop, value)
                end
                potatoSaved[d] = nil
            end
            local detached = potatoDetachedByParent[d]
            if detached then
                for _, sa in ipairs(detached) do
                    if sa.Parent == nil then
                        pcall(setP, sa, "Parent", d)
                    end
                    potatoDetached[sa] = nil
                end
                potatoDetachedByParent[d] = nil
            end
            local hook = animHooks[d]
            if hook then
                hook:Disconnect()
                animHooks[d] = nil
            end
            entityCache[d] = nil
        end

        restoreOne(root)
        for _, d in ipairs(root:GetDescendants()) do
            restoreOne(d)
        end
    end

    local function releaseModel(model)
        restoreSubtree(model)
    end

    -- Marca o modelo como "liberado" (perto/na mão de alguém) e solta ele.
    -- carry = true → aplica também o ajuste de carregar (ver makeCarrySafePart).
    local function markCarried(model, carry, isLocal)
        local firstTime = carriedModels[model] == nil
        carriedModels[model] = os.clock()
        if firstTime then
            releaseModel(model)
        end
        if carry then
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("BasePart") then
                    makeCarrySafePart(d, isLocal)
                end
            end
        end
    end

    --========================================================
    -- BRAINROTS E MÁQUINAS
    --========================================================
    local function getEntity(obj)
        local a = obj
        while a and a ~= Workspace do
            if entityCache[a] then
                return a
            end
            a = a.Parent
        end
        return nil
    end

    -- Libera o brainrot dono de uma peça (se houver).
    local function releaseOwner(part, carry, isLocal)
        local model = getEntity(part) or getCarried(part)
        if model then
            markCarried(model, carry, isLocal)
        elseif carry then
            local store = saved[part]
            if store and store.Anchored ~= nil then
                makeCarrySafePart(part, isLocal)
            end
        end
    end

    local function registerEntity(model, rescan)
        if entityCache[model] or carriedModels[model] then
            return
        end
        if not model:IsDescendantOf(Workspace) or isProtected(model) then
            return
        end
        if Players:GetPlayerFromCharacter(model) then
            characters[model] = true
            return
        end
        for char in pairs(characters) do
            if char:IsDescendantOf(model) then
                return
            end
        end

        entityCache[model] = true

        -- Controlador chegou depois das peças: reprocessa só ESTE modelo.
        if rescan then
            enqueue(model, true)
        end
    end

    local function nameIsMachine(name)
        local n = string.lower(name)
        for _, keyword in ipairs(CONFIG.MachineKeywords) do
            if string.find(n, keyword, 1, true) then
                return true
            end
        end
        return false
    end

    local function getMachine(obj)
        local a = obj
        while a and a ~= Workspace do
            local cached = machineCache[a]
            if cached == nil then
                cached = (a:IsA("Model") or a:IsA("BasePart") or a:IsA("Folder"))
                    and nameIsMachine(a.Name)
                machineCache[a] = cached
            end
            if cached then
                return a
            end
            a = a.Parent
        end
        return nil
    end

    --========================================================
    -- ESTRUTURAS PESADAS DO MAPA (7.1)
    --========================================================

    -- "ChristmasTree_02" → { christmas, tree, 02 }. Função pura.
    local function tokenize(name)
        local spaced = string.gsub(name, "(%l)(%u)", "%1 %2")
        spaced = string.gsub(spaced, "(%u)(%u%l)", "%1 %2")
        spaced = string.gsub(spaced, "(%a)(%d)", "%1 %2")
        spaced = string.gsub(spaced, "(%d)(%a)", "%1 %2")
        local tokens = {}
        for token in string.gmatch(string.lower(spaced), "%w+") do
            tokens[token] = true
        end
        return tokens
    end

    local function tokensContain(tokens, keywords)
        for _, kw in ipairs(keywords) do
            if tokens[kw] or tokens[kw .. "s"] or tokens[kw .. "es"] then
                return true
            end
        end
        return false
    end

    -- Função pura: "structure" (portal/roleta/natal/loja), "decor" (enfeite
    -- estático) ou false, só pelo nome.
    local function nameStructureKind(name)
        local tokens = tokenize(name)
        if tokensContain(tokens, CONFIG.StructureExcludeKeywords) then
            return false
        end
        if tokensContain(tokens, CONFIG.StructureTokenKeywords) then
            return "structure"
        end
        local lower = string.lower(name)
        for _, kw in ipairs(CONFIG.StructureSubstringKeywords) do
            if string.find(lower, kw, 1, true) then
                return "structure"
            end
        end
        if tokensContain(tokens, CONFIG.DecorKeywords) then
            return "decor"
        end
        return false
    end


    -- Modelo com Humanoid/AnimationController (brainrot/NPC) nunca vira
    -- estrutura pelo PRÓPRIO nome (ex.: um brainrot chamado "Gift..." na base).
    -- Se estiver DENTRO de uma loja/estrutura, é escondido junto com ela.
    local function isCreatureModel(inst)
        return inst:IsA("Model")
            and (inst:FindFirstChildOfClass("Humanoid") ~= nil
                or inst:FindFirstChildOfClass("AnimationController") ~= nil)
    end

    local function nameIsShopNpc(name)
        return tokensContain(tokenize(name), CONFIG.StructureNpcKeywords)
    end

    -- Sobe por TODOS os ancestrais (não só o primeiro Model): pastas, peças
    -- e modelos. Cache por instância: cada nome é analisado uma vez só.
    getHeavyStructure = function(obj)
        local a = obj
        while a and a ~= Workspace do
            local cached = structureCache[a]
            if cached == nil then
                local candidate = a:IsA("Model") or a:IsA("BasePart") or a:IsA("Folder")
                if candidate and isCreatureModel(a) then
                    cached = nameIsShopNpc(a.Name) and nameStructureKind(a.Name) or false
                else
                    cached = candidate and nameStructureKind(a.Name) or false
                end
                structureCache[a] = cached
            end
            if cached then
                return a, cached -- segundo valor: "structure" ou "decor"
            end
            a = a.Parent
        end
        return nil, nil
    end

    --========================================================
    -- PET-SAFE: PROTEÇÃO DE PETS / BRAINROTS / ESTEIRA
    -- Um objeto é protegido se ELE ou QUALQUER ancestral:
    --  • tiver nome com PetKeywords (Brainrot, Pet, Conveyor, Esteira...);
    --  • for Model animado (Humanoid/AnimationController) que não é jogador;
    --  • tiver sido marcado por evidência (billboard "$/s"/raridade,
    --    prompt de compra/roubo, Humanoid chegando depois).
    -- Objeto protegido: nenhum modo mexe nele nem nos descendentes.
    --========================================================
    local petCache       = setmetatable({}, WEAK) -- [inst] = true/false (nome/animado)
    local petMarked      = setmetatable({}, WEAK) -- [inst] = true (por evidência)
    local funcCache      = setmetatable({}, WEAK) -- [inst] = true/false (nome funcional)
    local ownerSizeCache = setmetatable({}, WEAK) -- [model] = nº de descendentes
    local textWatch      = setmetatable({}, WEAK) -- [TextLabel] = conexão
    local textWatchCount = 0

    local function nameIsPet(name)
        return tokensContain(tokenize(name), CONFIG.PetKeywords)
    end

    -- Animado e não é personagem de jogador = pet/brainrot (ou NPC).
    local function isPetCreature(a)
        return isCreatureModel(a) and not Players:GetPlayerFromCharacter(a)
    end

    local function isPetProtected(obj)
        if not CONFIG.ProtectPets then
            return false
        end
        local a = obj
        while a and a ~= Workspace do
            if petMarked[a] then
                return true
            end
            local cached = petCache[a]
            if cached == nil then
                cached = ((a:IsA("Model") or a:IsA("Folder") or a:IsA("BasePart")) and nameIsPet(a.Name))
                    or isPetCreature(a)
                petCache[a] = cached and true or false
            end
            if cached then
                return true
            end
            a = a.Parent
        end
        return false
    end

    local function containsHint(text, hints)
        if type(text) ~= "string" or text == "" then
            return false
        end
        local lower = string.lower(text)
        for _, hint in ipairs(hints) do
            if string.find(lower, hint, 1, true) then
                return true
            end
        end
        return false
    end

    -- "$1.2K/s", "Legendary", "Brainrot God"... Função pura.
    local function textIsPetInfo(text)
        return containsHint(text, CONFIG.PetTextHints)
    end

    local function descendantCount(model)
        local n = ownerSizeCache[model]
        if n == nil then
            n = #model:GetDescendants()
            ownerSizeCache[model] = n
        end
        return n
    end

    -- Quem a evidência protege: o Model pai (se não for gigante, tipo a
    -- base inteira) ou só a peça que segura o prompt/billboard.
    local function ownerFor(inst)
        local model = inst:FindFirstAncestorOfClass("Model")
        if model and not Players:GetPlayerFromCharacter(model)
            and descendantCount(model) <= CONFIG.PetOwnerMaxDescendants then
            return model
        end
        return inst:FindFirstAncestorWhichIsA("BasePart")
    end

    -- Marca como pet e DESFAZ tudo o que já tinha sido mudado nele
    -- (material, transparência, efeitos, Massinha...).
    local function markPet(owner)
        if not owner or petMarked[owner] or getCharacterOf(owner) then
            return
        end
        petMarked[owner] = true
        restoreSubtree(owner)
    end

    local function watchLabelText(label)
        if textWatch[label] or textWatchCount >= CONFIG.PetTextWatchMax then
            return
        end
        local ok, conn = pcall(function()
            return label:GetPropertyChangedSignal("Text"):Connect(function()
                if textIsPetInfo(label.Text) then
                    local c = textWatch[label]
                    if c then
                        c:Disconnect()
                        textWatch[label] = nil
                        textWatchCount -= 1
                    end
                    markPet(ownerFor(label))
                end
            end)
        end)
        if ok then
            textWatch[label] = conn
            textWatchCount += 1
        end
    end

    -- Olha UM objeto procurando prova de que ele pertence a um pet.
    local function checkPetEvidence(obj, cls)
        if cls == "Humanoid" or cls == "AnimationController" then
            local model = obj:FindFirstAncestorOfClass("Model")
            if model and isPetCreature(model) then
                markPet(model)
            end
        elseif cls == "ProximityPrompt" then
            local okA, action = pcall(getP, obj, "ActionText")
            local okO, object = pcall(getP, obj, "ObjectText")
            if (okA and containsHint(action, CONFIG.PetPromptHints))
                or (okO and containsHint(object, CONFIG.PetPromptHints)) then
                markPet(ownerFor(obj))
            end
        elseif cls == "TextLabel" or cls == "TextButton" then
            if obj:FindFirstAncestorOfClass("BillboardGui") then
                local okT, text = pcall(getP, obj, "Text")
                if okT and textIsPetInfo(text) then
                    markPet(ownerFor(obj))
                else
                    watchLabelText(obj) -- o jogo pode preencher o texto depois
                end
            end
        end
    end

    -- Peça funcional: botão/pad/chão pelo nome, ou com toque/prompt/clique.
    local function isFunctionalPart(part)
        if part:FindFirstChildOfClass("TouchTransmitter")
            or part:FindFirstChildOfClass("ClickDetector")
            or part:FindFirstChildWhichIsA("ProximityPrompt", true) then
            return true
        end
        local a = part
        while a and a ~= Workspace do
            local cached = funcCache[a]
            if cached == nil then
                cached = tokensContain(tokenize(a.Name), CONFIG.FunctionalKeywords)
                funcCache[a] = cached
            end
            if cached then
                return true
            end
            a = a.Parent
        end
        return false
    end

    -- Tamanho da caixa alinhada aos eixos do mundo. Função pura.
    local function worldExtents(cf, size)
        local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
        return Vector3.new(
            math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z,
            math.abs(r.Y) * size.X + math.abs(u.Y) * size.Y + math.abs(l.Y) * size.Z,
            math.abs(r.Z) * size.X + math.abs(u.Z) * size.Y + math.abs(l.Z) * size.Z
        )
    end

    -- Placa larga e fina = chão (mesmo que o nome tenha "Shop"/"Plaza").
    local function isFloorLike(part)
        local ext = worldExtents(part.CFrame, part.Size)
        return ext.X >= CONFIG.FloorMinSpan
            and ext.Z >= CONFIG.FloorMinSpan
            and ext.Y <= CONFIG.FloorMaxThickness
    end

    -- Você está em cima desta peça agora? (nunca tira a colisão sob seus pés)
    local function supportsLocalPlayer(part)
        local char = Player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return false
        end
        local p, c = hrp.Position, part.Position
        local ext = worldExtents(part.CFrame, part.Size)
        local above = p.Y - (c.Y + ext.Y * 0.5)
        return math.abs(p.X - c.X) <= ext.X * 0.5 + 2
            and math.abs(p.Z - c.Z) <= ext.Z * 0.5 + 2
            and above >= -1 and above <= CONFIG.FloorProbeDistance
    end

    local function hasInteractionNear(container)
        if not container then
            return true
        end
        local cached = interactionCache[container]
        if cached == nil then
            cached = container:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
                or container:FindFirstChildWhichIsA("ClickDetector", true) ~= nil
                or container:FindFirstChildWhichIsA("GuiButton", true) ~= nil
            interactionCache[container] = cached
        end
        return cached
    end

    -- Scripts do servidor não podem ser parados pelo cliente: só mexemos
    -- em LocalScript e Script com RunContext = Client.
    local function isClientScript(s)
        if s.ClassName == "LocalScript" then
            return true
        end
        if s.ClassName ~= "Script" then
            return false
        end
        local ok, ctx = pcall(getP, s, "RunContext")
        return ok and ctx == Enum.RunContext.Client
    end

    -- Oculta UM objeto de uma estrutura. Chamado pela fila, pelo listener de
    -- streaming e pela reaplicação periódica (é idempotente).
    local function hideStructureObject(obj)
        structureMembers[obj] = true
        local cls = obj.ClassName

        if obj:IsA("BasePart") then
            if cls == "Terrain" then
                return false
            end
            -- Botão/pad/peça com toque ou prompt: continua visível e sólida
            if isFunctionalPart(obj) then
                return setProp(obj, "CastShadow", false)
            end
            local _, kind = getHeavyStructure(obj)
            local isDecor = kind == "decor"
            local floorLike = isFloorLike(obj)
            -- Chão (placa larga e fina), peça sob você ou já pisada, e
            -- enfeites (cercas/pedras): podem sumir, mas a colisão fica.
            local keepSolid = (isDecor and not CONFIG.DecorRemoveCollision)
                or floorProtected[obj] or floorLike or supportsLocalPlayer(obj)
            local keepVisible = (keepSolid and CONFIG.KeepStructureFloorsVisible)
                or (isDecor and floorLike) -- chão dentro de "decor": fica visível
            local a, b = false, false
            if not keepVisible then
                a = setProp(obj, "Transparency", 1)
            end
            if not keepSolid then
                b = setProp(obj, "CanCollide", false)
            end
            local c = setProp(obj, "CastShadow", false)
            return a or b or c
        elseif cls == "Decal" or cls == "Texture" then
            -- Decal continua visível em peça transparente: precisa do próprio Transparency.
            return setProp(obj, "Transparency", 1)
        elseif cls == "SurfaceGui" or cls == "BillboardGui" then
            return setProp(obj, "Enabled", false)
        elseif obj:IsA("GuiObject") then
            -- TextLabel/ImageLabel 3D dentro das placas
            return setProp(obj, "Visible", false)
        elseif obj:IsA("GuiBase3d") then
            -- SelectionBox, BoxHandleAdornment e outros adornos
            return setProp(obj, "Visible", false)
        elseif EFFECT_CLASSES[cls] then
            local changed = setProp(obj, "Enabled", false)
            if cls == "ParticleEmitter" or cls == "Trail" then
                pcall(obj.Clear, obj) -- some com o que já estava no ar
            end
            return changed
        elseif LIGHT_CLASSES[cls] or cls == "Highlight" then
            return setProp(obj, "Enabled", false)
        elseif cls == "Script" or cls == "LocalScript" then
            if CONFIG.DisableStructureScripts and isClientScript(obj)
                and not hasInteractionNear(obj.Parent) then
                return setProp(obj, "Enabled", false) or setProp(obj, "Disabled", true)
            end
            return false
        elseif cls == "Animator" then
            return blockAnimator(obj)
        elseif cls == "Sound" then
            return setProp(obj, "Volume", 0)
        end
        -- SurfaceAppearance: só desenha na própria MeshPart, que já está em
        -- Transparency = 1, então não sobra nada visível dela.

        return false
    end

    -- BillboardGui/SurfaceGui fora da estrutura, mas presos a ela por Adornee.
    local function isAdornedToStructure(gui)
        local ok, adornee = pcall(getP, gui, "Adornee")
        if not ok or typeof(adornee) ~= "Instance" then
            return false
        end
        return getHeavyStructure(adornee) ~= nil and not isProtected(adornee)
    end

    --========================================================
    -- MODO MASSINHA (um objeto)
    -- Personagens, Tools na mão, mochila e pets liberados nunca chegam aqui
    -- (isProtected é checado antes): rostos e roupas dos players ficam.
    --========================================================
    local function potatoObject(obj, cls)
        if obj:IsA("BasePart") then
            if cls == "Terrain" then
                return false
            end
            local a = setPotatoProp(obj, "Material", CONFIG.PotatoMaterial)
            local b = setPotatoProp(obj, "MaterialVariant", "")
            local c = setPotatoProp(obj, "Reflectance", 0)
            local d = false
            if cls == "MeshPart" then
                d = setPotatoProp(obj, "TextureID", "")
            end
            return a or b or c or d
        elseif cls == "SpecialMesh" then
            return setPotatoProp(obj, "TextureId", "")
        elseif cls == "Decal" or cls == "Texture" then
            return setPotatoProp(obj, "Transparency", 1)
        elseif cls == "SurfaceAppearance" then
            return detachSurfaceAppearance(obj)
        elseif obj:IsA("PostEffect") then
            return setPotatoProp(obj, "Enabled", false)
        elseif cls == "Atmosphere" then
            local a = setPotatoProp(obj, "Density", 0)
            local b = setPotatoProp(obj, "Haze", 0)
            local c = setPotatoProp(obj, "Glare", 0)
            return a or b or c
        elseif cls == "Clouds" then
            return setPotatoProp(obj, "Enabled", false)
        end
        return false
    end

    local function potatoGlobal()
        setPotatoProp(Lighting, "GlobalShadows", false)
        setPotatoProp(Lighting, "EnvironmentDiffuseScale", 0)
        setPotatoProp(Lighting, "EnvironmentSpecularScale", 0)

        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            setPotatoProp(terrain, "Decoration", false)
            setPotatoProp(terrain, "WaterWaveSize", 0)
            setPotatoProp(terrain, "WaterWaveSpeed", 0)
            setPotatoProp(terrain, "WaterReflectance", 0)
        end
    end

    --========================================================
    -- AÇÕES DE OTIMIZAÇÃO
    --========================================================
    local function hideMachineObject(obj)
        local cls = obj.ClassName

        if obj:IsA("BasePart") then
            if isFunctionalPart(obj) then
                return setProp(obj, "CastShadow", false)
            end
            local a = setProp(obj, "Transparency", 1)
            local b = setProp(obj, "CastShadow", false)
            return a or b
        elseif cls == "Decal" or cls == "Texture" then
            return setProp(obj, "Transparency", 1)
        elseif cls == "SurfaceGui" or cls == "BillboardGui" then
            return setProp(obj, "Enabled", false)
        elseif EFFECT_CLASSES[cls] or LIGHT_CLASSES[cls] or cls == "Highlight" then
            return setProp(obj, "Enabled", false)
        elseif cls == "LocalScript" and CONFIG.DisableMachineScripts then
            return setProp(obj, "Enabled", false) or setProp(obj, "Disabled", true)
        elseif cls == "Animator" then
            return blockAnimator(obj)
        elseif cls == "Sound" then
            return setProp(obj, "Volume", 0)
        end

        return false
    end

    -- Brainrots fora da mão: animações paradas e peças ancoradas.
    -- Scripts, Humanoids e Animators NÃO são destruídos nem desativados.
    local function freezeEntityObject(obj)
        -- Trava de segurança: nada dentro de personagem é congelado.
        if getCharacterOf(obj) then
            return false
        end

        if obj.ClassName == "Animator" then
            return blockAnimator(obj)

        elseif obj:IsA("BasePart") and CONFIG.AnchorBrainrots then
            -- Nunca ancorar uma peça que já esteja presa (solda) a um jogador:
            -- isso "penduraria" o personagem dele na peça ancorada.
            local root = obj.AssemblyRootPart
            if root and root ~= obj then
                local char = getCharacterOf(root)
                if char then
                    releaseOwner(obj, true, char == Player.Character)
                    return false
                end
            end
            return setProp(obj, "Anchored", true)
        end
        return false
    end

    local function optimizeGlobal()
        if CONFIG.DisableShadows then
            setProp(Lighting, "GlobalShadows", false)
        end

        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain and CONFIG.DisableTerrainDecoration then
            setProp(terrain, "Decoration", false)
            setProp(terrain, "WaterWaveSize", 0)
            setProp(terrain, "WaterWaveSpeed", 0)
            setProp(terrain, "WaterReflectance", 0)
        end
    end

    --========================================================
    -- PROCESSADOR (um objeto).
    -- Retorna: mudouExtrema?, podeExpandirFilhos?, éEstrutura?, mudouMassinha?
    --========================================================
    local function processObject(obj)
        if (not enabled and not potatoOn) or obj.Parent == nil then
            return false, false
        end

        local cls = obj.ClassName

        -- PET-SAFE: procura prova de pet e, se o objeto pertence a um pet
        -- ou à esteira, não mexe nele nem nos descendentes.
        if CONFIG.ProtectPets then
            checkPetEvidence(obj, cls)
            if isPetProtected(obj) then
                return false, false
            end
        end

        -- REGRA 2: interação de coleta nunca é tocada
        if INTERACTION_CLASSES[cls] then
            return false, false
        end

        -- Personagens, Tools, mochila e pets liberados: ignorados
        -- (e a subárvore inteira deles não é varrida).
        if isProtected(obj) then
            if obj:IsA("BasePart") and getCarried(obj) then
                local char = getCharacterOf(obj)
                if char and not isBodyPart(obj, char) then
                    makeCarrySafePart(obj, char == Player.Character)
                end
            end
            return false, false
        end

        -- Modo Massinha: independente da Otimização Extrema
        local potatoChanged = false
        if potatoOn then
            potatoChanged = potatoObject(obj, cls)
        end
        if not enabled then
            return false, true, false, potatoChanged
        end

        local changed = false

        -- Estruturas pesadas do mapa (portal, roleta, natal, lojas).
        -- A fila expande TODOS os filhos de cada objeto, então 100% dos
        -- descendentes da estrutura passam por aqui, em lotes.
        if CONFIG.HideHeavyStructures and getHeavyStructure(obj) then
            return hideStructureObject(obj), true, true, potatoChanged
        end

        -- Placa/texto flutuante fora da estrutura, mas preso a ela (Adornee)
        if CONFIG.HideHeavyStructures and (cls == "BillboardGui" or cls == "SurfaceGui")
            and isAdornedToStructure(obj) then
            structureMembers[obj] = true
            return setProp(obj, "Enabled", false), true, true, potatoChanged
        end

        -- Máquinas
        if CONFIG.HideMachines and getMachine(obj) then
            return hideMachineObject(obj), true, false, potatoChanged
        end

        -- Detecção de brainrots
        if cls == "Model" then
            if obj:FindFirstChildOfClass("AnimationController") or obj:FindFirstChildOfClass("Humanoid") then
                registerEntity(obj, false)
            end
        elseif cls == "Humanoid" or cls == "AnimationController" then
            local model = obj:FindFirstAncestorOfClass("Model")
            if model then
                registerEntity(model, true)
            end
        end

        -- Congelamento visual dos brainrots
        if CONFIG.FreezeBrainrots and getEntity(obj) then
            changed = freezeEntityObject(obj) or changed
        end

        -- Efeitos, luzes extras, sombras e materiais
        if EFFECT_CLASSES[cls] then
            if CONFIG.DisableParticles then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif LIGHT_CLASSES[cls] then
            if CONFIG.DisableLights then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif obj:IsA("PostEffect") then
            if CONFIG.DisablePostEffects then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif obj:IsA("BasePart") and cls ~= "Terrain" then
            if CONFIG.DisableShadows then
                changed = setProp(obj, "CastShadow", false) or changed
            end
            if CONFIG.SmoothPlasticMaterials then
                changed = setProp(obj, "Material", Enum.Material.SmoothPlastic) or changed
                changed = setProp(obj, "Reflectance", 0) or changed
            end
        end

        return changed, true, false, potatoChanged
    end

    --========================================================
    -- TRABALHADOR EM LOTES (REGRA 3)
    -- Máx. BatchSize objetos OU MaxSliceTime por frame, depois task.wait().
    -- A varredura do mapa é incremental: cada objeto enfileira os próprios
    -- filhos (sem GetDescendants gigante).
    --========================================================
    task.spawn(function()
        while running do
            if (enabled or potatoOn) and qHead <= qTail then
                local start = os.clock()
                local count = 0

                while qHead <= qTail
                    and count < CONFIG.BatchSize
                    and os.clock() - start < CONFIG.MaxSliceTime do

                    local obj = queue[qHead]
                    local expand = queueExpand[qHead]
                    queue[qHead] = nil
                    queueExpand[qHead] = nil
                    qHead += 1
                    count += 1

                    if obj then
                        local ok, changed, canExpand, isStructure, potatoChanged = pcall(processObject, obj)
                        if ok then
                            if changed then
                                countChange(obj, "main")
                                if isStructure then
                                    countChange(obj, "structure")
                                end
                            end
                            if potatoChanged then
                                countChange(obj, "potato")
                            end
                            if expand and canExpand then
                                for _, child in ipairs(obj:GetChildren()) do
                                    enqueue(child, true)
                                end
                            end
                        end
                    end
                end

                if qHead > qTail then
                    resetQueue()
                end
                task.wait() -- devolve o frame para o jogo
            else
                task.wait(0.1)
            end
        end
    end)

    --========================================================
    -- EVENTOS LEVES (só enfileiram; nenhuma varredura aqui dentro)
    --========================================================

    -- Solda nova: confere SÓ as duas peças dela.
    local function jointParts(joint)
        if joint:IsA("RigidConstraint") then
            local a0, a1 = joint.Attachment0, joint.Attachment1
            return a0 and a0.Parent, a1 and a1.Parent
        end
        return joint.Part0, joint.Part1
    end

    local function checkJoint(joint)
        if not joint.Parent then
            return
        end
        local ok, a, b = pcall(jointParts, joint)
        if not ok or not a or not b then
            return
        end
        local charA, charB = getCharacterOf(a), getCharacterOf(b)
        local char = charA or charB
        if not char then
            return
        end
        local isLocal = char == Player.Character

        -- Libera o lado que não é corpo do personagem (o pet), esteja ele
        -- fora do personagem (só soldado) ou já dentro dele.
        if not isBodyPart(a, charA) then
            releaseOwner(a, true, isLocal)
        end
        if not isBodyPart(b, charB) then
            releaseOwner(b, true, isLocal)
        end
    end

    -- Peças de estrutura que chegam por streaming: até StreamImmediatePerFrame
    -- por frame são ocultas NA HORA (sem piscar na tela); o resto vai para a
    -- fila em lotes. O contador é zerado no Heartbeat.
    local immediateBudget = 0

    local function hideStreamedNow(obj)
        if CONFIG.ProtectPets then
            checkPetEvidence(obj, obj.ClassName)
            if isPetProtected(obj) then
                return
            end
        end
        if not getHeavyStructure(obj) or isProtected(obj) then
            return
        end
        if hideStructureObject(obj) then
            countChange(obj, "main")
            countChange(obj, "structure")
        end
    end

    connections.WorkspaceAdded = Workspace.DescendantAdded:Connect(function(obj)
        if JOINT_CLASSES[obj.ClassName] then
            task.defer(checkJoint, obj)          -- propriedades já definidas no próximo ciclo
            task.delay(0.1, checkJoint, obj)     -- segunda checagem barata
        end
        if not (enabled or potatoOn) then
            return
        end
        if enabled and CONFIG.HideHeavyStructures and not INTERACTION_CLASSES[obj.ClassName]
            and immediateBudget < CONFIG.StreamImmediatePerFrame then
            immediateBudget += 1
            pcall(hideStreamedNow, obj)
        end
        enqueue(obj, false) -- Massinha, brainrots, etc. (repetir é inofensivo)
    end)

    connections.LightingAdded = Lighting.DescendantAdded:Connect(function(obj)
        if enabled or potatoOn then
            enqueue(obj, false)
        end
    end)

    --========================================================
    -- PRÉ-LIBERAÇÃO PELO PROMPT (pegar fica instantâneo)
    -- Quando o prompt de um pet aparece, o pet já é desancorado e suas
    -- animações liberadas — antes mesmo de você apertar o botão.
    --========================================================
    local function entitiesForPrompt(prompt)
        local found = {}

        local direct = getEntity(prompt) or getCarried(prompt)
        if direct then
            found[1] = direct
            return found
        end

        -- Prompt no pedestal: procura o pet entre os vizinhos (poucos níveis)
        local a = prompt.Parent
        for _ = 1, 3 do
            if not a or a == Workspace then
                break
            end
            for _, child in ipairs(a:GetChildren()) do
                if entityCache[child] or carriedModels[child] then
                    found[#found + 1] = child
                end
            end
            if #found > 0 then
                break
            end
            a = a.Parent
        end

        return found
    end

    local function onPromptActivity(prompt)
        local models = entitiesForPrompt(prompt)
        if #models > 0 then
            shownPrompts[prompt] = models
            for _, model in ipairs(models) do
                markCarried(model, false, true)
            end
        end
    end

    connections.PromptShown = ProximityPromptService.PromptShown:Connect(onPromptActivity)
    connections.PromptHoldBegan = ProximityPromptService.PromptButtonHoldBegan:Connect(onPromptActivity)
    connections.PromptTriggered = ProximityPromptService.PromptTriggered:Connect(onPromptActivity)
    connections.PromptHidden = ProximityPromptService.PromptHidden:Connect(function(prompt)
        shownPrompts[prompt] = nil
    end)

    --========================================================
    -- PET/TOOL ENTRANDO NA MÃO DE QUALQUER JOGADOR OU NA SUA MOCHILA
    -- Só as peças DAQUELE objeto, na hora, sem esperar e sem varrer o mapa.
    --  • Tudo o que o script tinha alterado nele volta ao original.
    --  • Anchored = false e Massless = true.
    --  • CanCollide = false só no SEU pet (oponentes: hitbox intacta).
    --  • Humanoid, HumanoidRootPart, Animator e script Animate do
    --    personagem nunca são tocados (isBodyPart filtra o corpo).
    --========================================================
    local function makeContainerCarrySafe(container, char, isLocal)
        restoreSubtree(container)
        carriedModels[container] = nil

        if container:IsA("BasePart") and not isBodyPart(container, char) then
            makeCarrySafePart(container, isLocal)
        end
        for _, d in ipairs(container:GetDescendants()) do
            if d:IsA("BasePart") and not isBodyPart(d, char) then
                makeCarrySafePart(d, isLocal)
            end
        end
    end

    local characterConnections = setmetatable({}, WEAK) -- [player] = { conexões }

    local function hookCharacter(player, char)
        local old = characterConnections[player]
        if old then
            for _, conn in ipairs(old) do
                conn:Disconnect()
            end
        end

        local list = {}
        characterConnections[player] = list
        characters[char] = true

        local isLocal = player == Player

        -- O que já estiver equipado
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") or child:IsA("Model") then
                makeContainerCarrySafe(child, char, isLocal)
            end
        end

        -- Tool ou pet entrando na mão: corrige só ele
        table.insert(list, char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") or child:IsA("Model") then
                makeContainerCarrySafe(child, char, isLocal)
            end
        end))

        -- Peça que não é corpo chegando depois (streaming): corrige só ela
        table.insert(list, char.DescendantAdded:Connect(function(d)
            if d:IsA("BasePart") and not isBodyPart(d, char) then
                local store = saved[d]
                if store then
                    restoreSubtree(d)
                end
                makeCarrySafePart(d, isLocal)
            end
        end))
    end

    local function hookBackpack(backpack)
        for _, conn in ipairs(backpackConnections) do
            conn:Disconnect()
        end
        table.clear(backpackConnections)

        table.insert(backpackConnections, backpack.ChildAdded:Connect(function(child)
            makeContainerCarrySafe(child, nil, true)
        end))
    end

    local function trackPlayer(p)
        if p.Character then
            hookCharacter(p, p.Character)
        end
        table.insert(connections, p.CharacterAdded:Connect(function(char)
            hookCharacter(p, char)
        end))
    end

    for _, p in ipairs(Players:GetPlayers()) do
        trackPlayer(p)
    end
    table.insert(connections, Players.PlayerAdded:Connect(trackPlayer))
    table.insert(connections, Players.PlayerRemoving:Connect(function(p)
        local list = characterConnections[p]
        if list then
            for _, conn in ipairs(list) do
                conn:Disconnect()
            end
            characterConnections[p] = nil
        end
    end))

    local currentBackpack = Player:FindFirstChildOfClass("Backpack")
    if currentBackpack then
        hookBackpack(currentBackpack)
    end
    table.insert(connections, Player.ChildAdded:Connect(function(child)
        if child:IsA("Backpack") then
            hookBackpack(child)
        end
    end))

    --========================================================
    -- RESPALDO POR FRAME, PARA TODOS OS JOGADORES
    -- Custo: 1 leitura de propriedade por jogador (sem varreduras).
    -- Se o HumanoidRootPart de alguém estiver preso a uma peça ancorada
    -- (pet congelado), ela é liberada no mesmo frame — o oponente volta
    -- a se mover e a hitbox acompanha o personagem.
    --========================================================
    local rootCache = setmetatable({}, WEAK) -- [character] = HumanoidRootPart

    -- Chão sob VOCÊ: 1 raycast por frame. Se a peça embaixo teve a colisão
    -- tirada por este script, ela volta ao original e fica protegida.
    local floorParams = RaycastParams.new()
    floorParams.FilterType = Enum.RaycastFilterType.Exclude
    local probeChar = nil

    local function probeLocalFloor()
        local char = Player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return
        end
        if probeChar ~= char then
            probeChar = char
            floorParams.FilterDescendantsInstances = { char }
        end
        local result = Workspace:Raycast(hrp.Position, Vector3.new(0, -CONFIG.FloorProbeDistance, 0), floorParams)
        local part = result and result.Instance
        if not part or floorProtected[part] then
            return
        end
        local store = saved[part]
        if store and store.CanCollide ~= nil then
            -- Só a colisão volta; a peça continua invisível.
            floorProtected[part] = true
            pcall(setP, part, "CanCollide", store.CanCollide)
            store.CanCollide = nil
        end
    end

    connections.Heartbeat = RunService.Heartbeat:Connect(function()
        immediateBudget = 0
        if enabled and CONFIG.HideHeavyStructures then
            probeLocalFloor()
        end

        for char in pairs(characters) do
            if char.Parent then
                local hrp = rootCache[char]
                if not hrp or hrp.Parent ~= char then
                    hrp = char:FindFirstChild("HumanoidRootPart")
                    rootCache[char] = hrp
                end

                if hrp then
                    local root = hrp.AssemblyRootPart
                    if root and root ~= hrp and root.Anchored and not isBodyPart(root, char) then
                        releaseOwner(root, true, char == Player.Character)
                    end
                end
            end
        end
    end)

    --========================================================
    -- VERIFICAÇÃO DOS PETS LIBERADOS (só os poucos liberados, não o mapa)
    --========================================================
    local function isAttachedToCharacter(model)
        if getCharacterOf(model) or model:FindFirstAncestorOfClass("Tool") then
            return true
        end
        -- Confere a peça em cache primeiro; se não bater, percorre as poucas
        -- peças do próprio pet (nunca o mapa).
        local part = samplePart[model]
        if part and part.Parent and part:IsDescendantOf(model) then
            local root = part.AssemblyRootPart
            if root and getCharacterOf(root) then
                return true
            end
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                local root = d.AssemblyRootPart
                if root and getCharacterOf(root) then
                    samplePart[model] = d
                    return true
                end
            end
        end
        return false
    end

    task.spawn(function()
        while running do
            local now = os.clock()

            -- Pets com prompt visível continuam liberados
            for _, models in pairs(shownPrompts) do
                for _, model in ipairs(models) do
                    if carriedModels[model] then
                        carriedModels[model] = now
                    end
                end
            end

            for model, lastSeen in pairs(carriedModels) do
                if model.Parent == nil then
                    carriedModels[model] = nil
                elseif isAttachedToCharacter(model) then
                    carriedModels[model] = now
                elseif now - lastSeen > CONFIG.CarryGrace then
                    -- Solto e longe: volta a ser congelado (pela fila, em lotes)
                    carriedModels[model] = nil
                    if enabled and not isProtected(model) then
                        entityCache[model] = true
                        enqueue(model, true)
                    end
                end
            end

            task.wait(CONFIG.CarryCheckInterval)
        end
    end)

    --========================================================
    -- ATIVAR / RESTAURAR
    --========================================================
    local function activate()
        if enabled or restoring then
            return
        end
        enabled = true

        optimizeGlobal()

        -- Varredura incremental: só os filhos do topo; o resto vem em lotes.
        for _, child in ipairs(Workspace:GetChildren()) do
            enqueue(child, true)
        end
        for _, child in ipairs(Lighting:GetChildren()) do
            enqueue(child, true)
        end
    end

    -- (enqueueWholeMap, abaixo, faz o mesmo para o Modo Massinha)

    local function enqueueWholeMap()
        for _, child in ipairs(Workspace:GetChildren()) do
            enqueue(child, true)
        end
        for _, child in ipairs(Lighting:GetChildren()) do
            enqueue(child, true)
        end
    end

    -- Restauração também em lotes, para não travar ao desativar.
    -- Propriedades que o Modo Massinha (ligado) também quer ficam como estão:
    -- a loja dele guarda o mesmo original e restaura quando ele desligar.
    local function restore(onDone)
        enabled = false
        restoring = true
        resetQueue()

        for _, conn in pairs(animHooks) do
            conn:Disconnect()
        end

        -- Troca a tabela para não competir com novas otimizações
        local snapshot = {}
        for obj, props in pairs(saved) do
            snapshot[#snapshot + 1] = { obj, props }
        end
        saved = setmetatable({}, WEAK)

        table.clear(animHooks)
        clearCountModes({ main = true, structure = true })
        table.clear(entityCache)
        table.clear(machineCache)
        table.clear(structureCache)
        table.clear(interactionCache)
        table.clear(floorProtected)
        table.clear(structureMembers)
        table.clear(carriedModels)
        table.clear(shownPrompts)
        structureCount = 0

        task.spawn(function()
            for i, entry in ipairs(snapshot) do
                local obj, props = entry[1], entry[2]
                if obj.Parent then
                    local potatoStore = potatoOn and potatoSaved[obj]
                    for prop, value in pairs(props) do
                        if not (potatoStore and potatoStore[prop] ~= nil) then
                            pcall(setP, obj, prop, value)
                        end
                    end
                end
                if i % (CONFIG.BatchSize * 2) == 0 then
                    task.wait()
                end
            end
            restoring = false
            -- O Massinha continua ligado: repassa o mapa (o resetQueue acima
            -- pode ter cortado a varredura dele no meio).
            if potatoOn and running then
                enqueueWholeMap()
            end
            if onDone then
                onDone()
            end
        end)
    end

    --========================================================
    -- MODO MASSINHA: LIGAR / DESLIGAR
    --========================================================
    local function activatePotato()
        if potatoOn or potatoRestoring then
            return
        end
        potatoOn = true
        potatoGlobal()
        enqueueWholeMap()
    end

    -- Desliga em lotes. A loja NÃO é trocada de uma vez: cada entrada só sai
    -- quando é restaurada, para a Otimização Extrema (se ligada) poder
    -- assumir a posse das propriedades que ela também quer.
    local function restorePotato(onDone)
        potatoOn = false
        potatoRestoring = true
        if not enabled then
            resetQueue()
        end

        local objects = {}
        for obj in pairs(potatoSaved) do
            objects[#objects + 1] = obj
        end
        local detached = {}
        for sa, parent in pairs(potatoDetached) do
            detached[#detached + 1] = { sa, parent }
        end
        table.clear(potatoDetached)
        table.clear(potatoDetachedByParent)
        clearCountModes({ potato = true })

        task.spawn(function()
            local step = CONFIG.BatchSize * 2
            for i, obj in ipairs(objects) do
                local store = potatoSaved[obj]
                if store then
                    potatoSaved[obj] = nil
                    if obj.Parent then
                        local mainStore = enabled and saved[obj]
                        for prop, value in pairs(store) do
                            if not (mainStore and mainStore[prop] ~= nil) then
                                pcall(setP, obj, prop, value)
                            end
                        end
                    end
                end
                if i % step == 0 then
                    task.wait()
                end
            end
            for i, entry in ipairs(detached) do
                local sa, parent = entry[1], entry[2]
                if sa.Parent == nil and parent.Parent ~= nil then
                    pcall(setP, sa, "Parent", parent)
                end
                if i % step == 0 then
                    task.wait()
                end
            end
            potatoRestoring = false
            if onDone then
                onDone()
            end
        end)
    end

    --========================================================
    -- REAPLICAÇÃO PERIÓDICA DAS ESTRUTURAS
    -- Se o jogo re-acender luz, re-mostrar placa ou trocar a transparência,
    -- tudo volta a ficar oculto. Só percorre os objetos já marcados como
    -- estrutura (não o mapa), com no máximo MaxSliceTime por frame.
    --========================================================
    task.spawn(function()
        while running do
            task.wait(CONFIG.StructureEnforceInterval)
            if enabled and not restoring and CONFIG.HideHeavyStructures then
                local list = {}
                for obj in pairs(structureMembers) do
                    list[#list + 1] = obj
                end
                local start = os.clock()
                for _, obj in ipairs(list) do
                    if not enabled or not running then
                        break
                    end
                    if obj.Parent and not isProtected(obj) and not isPetProtected(obj) then
                        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                            pcall(setProp, obj, "Enabled", false)
                        else
                            pcall(hideStructureObject, obj)
                        end
                    end
                    if os.clock() - start >= CONFIG.MaxSliceTime then
                        task.wait()
                        start = os.clock()
                    end
                end
            end
        end
    end)

    --========================================================
    -- MÉTRICAS
    --========================================================
    local function getPing()
        local ok, value = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and value and value > 0 then
            return math.floor(value + 0.5)
        end

        ok, value = pcall(function()
            return Player:GetNetworkPing() * 1000
        end)
        if ok and value and value > 0 then
            return math.floor(value + 0.5)
        end

        return nil
    end

    local function getMemoryMb()
        local ok, value = pcall(function()
            return Stats:GetTotalMemoryUsageMb()
        end)
        if ok and value then
            return value
        end
        return gcinfo() / 1024
    end

    local function fpsColor(value)
        if value > 50 then
            return C.Green
        elseif value >= 30 then
            return C.Yellow
        end
        return C.Red
    end

    --========================================================
    -- INTERFACE (GUI)
    --========================================================
    local function create(className, props)
        local inst = Instance.new(className)
        for key, value in pairs(props) do
            if key ~= "Parent" then
                inst[key] = value
            end
        end
        if props.Parent then
            inst.Parent = props.Parent
        end
        return inst
    end

    local function corner(parent, radius)
        return create("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
    end

    local function stroke(parent, color, thickness, transparency)
        return create("UIStroke", {
            Color = color,
            Thickness = thickness or 1,
            Transparency = transparency or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = parent,
        })
    end

    local function addHover(button)
        button.MouseEnter:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0.15 }):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
        end)
    end

    local gui = create("ScreenGui", {
        Name = "YerdnaAntiLag75Free",
        ResetOnSpawn = false,
        DisplayOrder = 100,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui,
    })

    -- PAINEL PRINCIPAL
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(300, 390),
        Position = UDim2.new(0.5, -150, 0.5, -195),
        BackgroundColor3 = C.Bg,
        BorderSizePixel = 0,
        Active = true,
        Parent = gui,
    })
    corner(main, 14)
    stroke(main, C.Stroke, 1)

    -- CABEÇALHO (área de arrastar)
    local header = create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Active = true,
        Parent = main,
    })

    create("TextLabel", {
        Size = UDim2.new(1, -110, 0, 20),
        Position = UDim2.fromOffset(14, 9),
        BackgroundTransparency = 1,
        Text = "YERDNA ANTI-LAG",
        TextColor3 = C.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })

    create("TextLabel", {
        Size = UDim2.new(1, -110, 0, 14),
        Position = UDim2.fromOffset(14, 28),
        BackgroundTransparency = 1,
        Text = "v7.5 FREE  •  Steal a Brainrot",
        TextColor3 = C.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })

    local minimizeButton = create("TextButton", {
        Name = "Minimize",
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -40, 0, 10),
        BackgroundColor3 = C.Card,
        Text = "–",
        TextColor3 = C.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        AutoButtonColor = false,
        Parent = header,
    })
    corner(minimizeButton, 8)
    stroke(minimizeButton, C.Stroke, 1)
    addHover(minimizeButton)

    create("Frame", {
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.fromOffset(14, 48),
        BackgroundColor3 = C.Stroke,
        BorderSizePixel = 0,
        Parent = main,
    })

    -- GRADE DE MÉTRICAS (2 x 2)
    local grid = create("Frame", {
        Size = UDim2.new(1, -28, 0, 138),
        Position = UDim2.fromOffset(14, 60),
        BackgroundTransparency = 1,
        Parent = main,
    })
    create("UIGridLayout", {
        CellSize = UDim2.new(0.5, -5, 0, 64),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })

    local function createCard(titleText, order)
        local card = create("Frame", {
            BackgroundColor3 = C.Card,
            BorderSizePixel = 0,
            LayoutOrder = order,
            Parent = grid,
        })
        corner(card, 10)
        stroke(card, C.Stroke, 1, 0.3)

        create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 14),
            Position = UDim2.fromOffset(10, 9),
            BackgroundTransparency = 1,
            Text = titleText,
            TextColor3 = C.SubText,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = card,
        })

        return create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 28),
            Position = UDim2.fromOffset(10, 26),
            BackgroundTransparency = 1,
            Text = "--",
            TextColor3 = C.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 22,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = card,
        })
    end

    local fpsValue   = createCard("FPS", 1)
    local pingValue  = createCard("PING", 2)
    local memValue   = createCard("MEMÓRIA", 3)
    local countValue = createCard("OTIMIZADOS", 4)

    -- Detalhe no card: quantos itens vieram das estruturas do mapa
    local structureValue = create("TextLabel", {
        Size = UDim2.new(0, 70, 0, 14),
        Position = UDim2.new(1, -80, 0, 9),
        BackgroundTransparency = 1,
        Text = "MAPA 0",
        TextColor3 = C.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = countValue.Parent,
    })

    -- STATUS
    local statusLabel = create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.fromOffset(14, 206),
        BackgroundTransparency = 1,
        Text = "● Otimização desligada",
        TextColor3 = C.SubText,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = main,
    })

    -- BOTÃO ATIVAR / DESATIVAR
    local toggleButton = create("TextButton", {
        Name = "Toggle",
        Size = UDim2.new(1, -28, 0, 44),
        Position = UDim2.fromOffset(14, 232),
        BackgroundColor3 = C.Accent,
        Text = "ATIVAR OTIMIZAÇÃO EXTREMA",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = main,
    })
    corner(toggleButton, 10)
    addHover(toggleButton)

    -- BOTÃO MODO MASSINHA (toggle próprio, independente do principal)
    local potatoButton = create("TextButton", {
        Name = "PotatoMode",
        Size = UDim2.new(1, -28, 0, 40),
        Position = UDim2.fromOffset(14, 286),
        BackgroundColor3 = C.Card,
        Text = "",
        AutoButtonColor = false,
        Parent = main,
    })
    corner(potatoButton, 10)
    local potatoStroke = stroke(potatoButton, C.Stroke, 1)
    addHover(potatoButton)

    create("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = "Modo Massinha (FPS Máximo)",
        TextColor3 = C.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = potatoButton,
    })

    local potatoPill = create("TextLabel", {
        Size = UDim2.fromOffset(44, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = C.Stroke,
        Text = "OFF",
        TextColor3 = C.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        Parent = potatoButton,
    })
    corner(potatoPill, 11)

    -- BOTÃO LIMPAR MEMÓRIA
    local cleanButton = create("TextButton", {
        Name = "CleanMemory",
        Size = UDim2.new(1, -28, 0, 40),
        Position = UDim2.fromOffset(14, 336),
        BackgroundColor3 = C.Card,
        Text = "LIMPAR MEMÓRIA AGORA",
        TextColor3 = C.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        Parent = main,
    })
    corner(cleanButton, 10)
    stroke(cleanButton, C.Stroke, 1)
    addHover(cleanButton)

    -- PAINEL MINIMIZADO (pílula arrastável com FPS ao vivo)
    local mini = create("TextButton", {
        Name = "MiniPanel",
        Size = UDim2.fromOffset(170, 40),
        Position = main.Position,
        BackgroundColor3 = C.Bg,
        Text = "ANTI-LAG  •  -- FPS",
        TextColor3 = C.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Visible = false,
        Parent = gui,
    })
    corner(mini, 20)
    local miniStroke = stroke(mini, C.Accent, 1.5)

    --========================================================
    -- ARRASTAR (mouse + toque). Sem movimento = clique.
    --========================================================
    local function makeDraggable(handle, target, onClick)
        local dragging = false
        local moved = false
        local dragInput, dragType, startInputPos, startPos

        handle.InputBegan:Connect(function(input)
            local t = input.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragInput = input
                dragType = t
                startInputPos = input.Position
                startPos = target.Position
            end
        end)

        table.insert(connections, UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end
            local isMouse = dragType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            local isTouch = dragType == Enum.UserInputType.Touch and input == dragInput

            if isMouse or isTouch then
                local delta = input.Position - startInputPos
                if delta.Magnitude > 6 then
                    moved = true
                end
                if moved then
                    target.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + delta.X,
                        startPos.Y.Scale, startPos.Y.Offset + delta.Y
                    )
                end
            end
        end))

        table.insert(connections, UserInputService.InputEnded:Connect(function(input)
            if not dragging then
                return
            end
            local ended = (dragType == Enum.UserInputType.Touch and input == dragInput)
                or (dragType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseButton1)
            if ended then
                dragging = false
                if not moved and onClick then
                    onClick()
                end
            end
        end))
    end

    --========================================================
    -- MINIMIZAR / EXPANDIR
    --========================================================
    local function minimizePanel()
        mini.Position = main.Position
        main.Visible = false
        mini.Visible = true
    end

    local function expandPanel()
        main.Position = mini.Position
        mini.Visible = false
        main.Visible = true
    end

    makeDraggable(header, main)
    makeDraggable(mini, mini, expandPanel)
    minimizeButton.Activated:Connect(minimizePanel)

    table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if input.KeyCode == Enum.KeyCode.RightShift then
            if main.Visible then
                minimizePanel()
            else
                expandPanel()
            end
        end
    end))

    --========================================================
    -- STATUS E BOTÕES
    --========================================================
    local function showMessage(text, color, seconds)
        statusLabel.Text = text
        statusLabel.TextColor3 = color or C.Text
        statusOverrideUntil = os.clock() + (seconds or 4)
    end

    local function updateStatus()
        if os.clock() < statusOverrideUntil then
            return
        end
        if restoring or potatoRestoring then
            statusLabel.Text = "● Restaurando em lotes..."
            statusLabel.TextColor3 = C.Yellow
        elseif (enabled or potatoOn) and qHead <= qTail then
            statusLabel.Text = string.format("● Otimizando em lotes... %d na fila", qTail - qHead + 1)
            statusLabel.TextColor3 = C.Yellow
        elseif enabled and potatoOn then
            statusLabel.Text = "● Extrema + Massinha ATIVOS"
            statusLabel.TextColor3 = C.Green
        elseif enabled then
            statusLabel.Text = "● Otimização extrema ATIVA"
            statusLabel.TextColor3 = C.Green
        elseif potatoOn then
            statusLabel.Text = "● Modo Massinha ATIVO"
            statusLabel.TextColor3 = C.Green
        else
            statusLabel.Text = "● Otimização desligada"
            statusLabel.TextColor3 = C.SubText
        end
    end

    local function refreshToggle()
        if enabled then
            toggleButton.Text = "DESATIVAR OTIMIZAÇÃO"
            toggleButton.BackgroundColor3 = C.Green
            miniStroke.Color = C.Green
        else
            toggleButton.Text = "ATIVAR OTIMIZAÇÃO EXTREMA"
            toggleButton.BackgroundColor3 = C.Accent
            miniStroke.Color = C.Accent
        end
    end

    local function refreshPotato()
        if potatoOn then
            potatoPill.Text = "ON"
            potatoPill.TextColor3 = Color3.new(1, 1, 1)
            potatoPill.BackgroundColor3 = C.Green
            potatoStroke.Color = C.Green
        else
            potatoPill.Text = "OFF"
            potatoPill.TextColor3 = C.SubText
            potatoPill.BackgroundColor3 = C.Stroke
            potatoStroke.Color = C.Stroke
        end
    end

    -- Um modo não liga/desliga enquanto o outro ainda está restaurando
    -- (evita os dois disputarem o mesmo valor original).
    local potatoToggling = false
    potatoButton.Activated:Connect(function()
        if potatoToggling or potatoRestoring or restoring then
            return
        end
        potatoToggling = true

        if potatoOn then
            restorePotato(function()
                showMessage("● Modo Massinha desligado", C.SubText, 3)
            end)
        else
            activatePotato()
        end
        refreshPotato()
        updateStatus()

        task.wait(0.3)
        potatoToggling = false
    end)

    local toggling = false
    toggleButton.Activated:Connect(function()
        if toggling or restoring or potatoRestoring then
            return
        end
        toggling = true

        if enabled then
            restore(function()
                showMessage("● Restaurado", C.SubText, 3)
            end)
            refreshToggle()
            updateStatus()
        else
            activate()
            refreshToggle()
            updateStatus()
        end

        task.wait(0.3)
        toggling = false
    end)

    -- LIMPAR MEMÓRIA (em lotes)
    -- O Roblox não permite forçar o coletor de lixo. Este botão solta as
    -- referências do script a objetos destruídos e compacta a fila.
    local cleaning = false
    cleanButton.Activated:Connect(function()
        if cleaning then
            return
        end
        cleaning = true
        cleanButton.Text = "LIMPANDO..."

        local before = getMemoryMb()
        local released = 0

        -- Cada tabela é percorrida sem pausas (para não ser alterada no meio
        -- da varredura) e há um task.wait() entre uma tabela e outra.
        local function purge(tbl, onRemove)
            local dead = {}
            for obj, value in pairs(tbl) do
                if obj.Parent == nil then
                    dead[#dead + 1] = obj
                    if onRemove then
                        onRemove(value)
                    end
                end
            end
            for _, obj in ipairs(dead) do
                tbl[obj] = nil
            end
            released += #dead
            task.wait()
        end

        purge(saved)
        purge(processed)
        purge(entityCache)
        purge(machineCache)
        purge(structureCache)
        purge(interactionCache)
        purge(floorProtected)
        purge(structureMembers)
        purge(potatoSaved)
        purge(petCache)
        purge(petMarked)
        purge(funcCache)
        purge(ownerSizeCache)
        purge(textWatch, function(conn)
            conn:Disconnect()
            textWatchCount -= 1
        end)

        -- SurfaceAppearance tirada pelo Massinha cujo pai foi destruído
        local deadDetached = {}
        for sa, parent in pairs(potatoDetached) do
            if parent.Parent == nil then
                deadDetached[#deadDetached + 1] = sa
            end
        end
        for _, sa in ipairs(deadDetached) do
            potatoDetached[sa] = nil
        end
        released += #deadDetached
        purge(characters)
        purge(carriedModels)
        purge(samplePart)
        purge(animHooks, function(conn)
            conn:Disconnect()
        end)

        if qHead <= qTail then
            local newQueue, newExpand, n = {}, {}, 0
            for i = qHead, qTail do
                local obj = queue[i]
                if obj and obj.Parent then
                    n += 1
                    newQueue[n] = obj
                    newExpand[n] = queueExpand[i]
                else
                    released += 1
                end
            end
            queue, queueExpand, qHead, qTail = newQueue, newExpand, 1, n
        end

        task.wait(1.5)

        local after = getMemoryMb()
        showMessage(
            string.format("● Memória: %.0f → %.0f MB (%d refs liberadas)", before, after, released),
            C.Green,
            5
        )

        cleanButton.Text = "LIMPAR MEMÓRIA AGORA"
        cleaning = false
    end)

    --========================================================
    -- MONITOR DE FPS
    --========================================================
    local frames, elapsed = 0, 0

    connections.FPS = RunService.RenderStepped:Connect(function(dt)
        frames += 1
        elapsed += dt

        if elapsed >= CONFIG.FpsInterval then
            local fps = math.floor(frames / elapsed + 0.5)
            fpsValue.Text = tostring(fps)
            fpsValue.TextColor3 = fpsColor(fps)
            mini.Text = "ANTI-LAG  •  " .. fps .. " FPS"
            frames, elapsed = 0, 0
        end
    end)

    --========================================================
    -- MONITOR DE PING, MEMÓRIA E CONTADOR
    --========================================================
    task.spawn(function()
        while running do
            local ping = getPing()
            pingValue.Text = ping and (ping .. " ms") or "N/D"
            memValue.Text = string.format("%.0f MB", getMemoryMb())
            countValue.Text = tostring(optimizedCount)
            structureValue.Text = "MAPA " .. tostring(structureCount)
            updateStatus()
            task.wait(CONFIG.StatsInterval)
        end
    end)

    --========================================================
    -- LIMPEZA AO FECHAR
    --========================================================
    gui.Destroying:Connect(function()
        running = false

        for _, conn in pairs(textWatch) do
            conn:Disconnect()
        end
        table.clear(textWatch)
        textWatchCount = 0

        if enabled then
            restore()
        end
        if potatoOn then
            restorePotato()
        end

        for _, conn in pairs(connections) do
            conn:Disconnect()
        end
        for _, list in pairs(characterConnections) do
            for _, conn in ipairs(list) do
                conn:Disconnect()
            end
        end
        for _, conn in ipairs(backpackConnections) do
            conn:Disconnect()
        end
        table.clear(connections)
        table.clear(characterConnections)
        table.clear(backpackConnections)
    end)

    print("====================================")
    print(" YERDNA ANTI LAG 7.5 FREE (PET-SAFE)")
    print(" STEAL A BRAINROT EDITION")
    print(" SEM KEY - ANTI-LAG INICIADO")
    print("====================================")
end


StartAntiLag()
