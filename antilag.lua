--========================================================
-- YERDNA ANTI LAG 7.8 FPS EXTREMO
-- STEAL A BRAINROT EDITION + SISTEMA DE KEY
-- Otimizador LOCAL (client-side / LocalScript)
--
-- 7.0 — SISTEMA DE KEY:
--  • Ao executar, abre PRIMEIRO a tela de Key (escura, arrastável).
--  • Validação por lista local e/ou lista remota (game:HttpGet),
--    com tempo limite e fallback seguro se a internet falhar.
--  • Key validada é salva (writefile/readfile/isfile, com pcall)
--    e verificada de novo sozinha na próxima execução.
--  • Botões: Verificar Key, Copiar Link da Key, Resetar key salva e Fechar.
--  • O Anti-Lag inteiro fica dentro de StartAntiLag(): NENHUM loop,
--    evento ou varredura existe antes da key ser aceita.
--  • No painel principal, o botão "KEY" apaga a key salva (2 cliques).
--
-- Mantido da 6.3: painel (FPS/Ping/Memória/Otimizados), Otimização
-- Extrema, Limpar Memória, pets parados congelados, máquinas e efeitos
-- removidos, pet na mão sem travar, coleta instantânea e oponentes com
-- animação de andar e hitbox intactas.
--
-- 7.1 — ESTRUTURAS PESADAS DO MAPA:
--  • Portal/Trade Plaza, Roleta/Spin Wheel, Natal/decorações e Lojas
--    ficam invisíveis, sem colisão, sem efeitos/luzes/GUIs de superfície.
--  • Só scripts que rodam no CLIENTE e sem interação ao lado são
--    desativados (desativar, não destruir: o botão restaura tudo).
--  • Personagens, Tools, mochila, pets liberados, ProximityPrompts e o
--    chão onde se pisa nunca são tocados. Mesma fila em lotes.
--  • Card OTIMIZADOS mostra também quantos itens do mapa foram limpos.
--
-- 7.2 — LIMPEZA COMPLETA + MODO MASSINHA:
--  • Estruturas: 100% dos descendentes ocultos (inclusive placas, textos
--    3D, adornos, Tools de vitrine e NPCs de loja). Chão sob você fica
--    invisível mas continua sólido.
--  • Reaplicação periódica (o jogo não consegue "re-acender" nada) e
--    ocultação imediata, com limite por frame, do que chega por streaming.
--  • BillboardGui/SurfaceGui no Workspace presos (Adornee) a uma
--    estrutura também são desligados.
--  • Botão "Modo Massinha (FPS Máximo)": SmoothPlastic, sem texturas,
--    decals nem SurfaceAppearance, iluminação/atmosfera no mínimo.
--    Funciona sozinho ou junto com a Otimização Extrema; desligar um
--    não desfaz o que o outro ainda precisa.
--
-- 7.3 — PLANOS E PRAZO DA KEY:
--  • Planos 1 Dia (1D), 1 Semana (7D), 1 Mês (30D) e Permanente (PERM).
--  • Lista remota com KEY|EXPIRACAO_UNIX|PLANO|HWID|STATUS (ou JSON),
--    gerada pelo Gerador de Keys (YerdnaKeyGenerator.html).
--  • Prazo comparado com a hora do SERVIDOR do Roblox.
--  • Painel mostra "Plano: 1 Semana | Expira em: 6d 14h".
--  • Ao expirar (ou se a key for revogada/removida da lista), o
--    Anti-Lag é desligado, tudo é restaurado e a tela de key volta.
--
-- 7.4 — CORREÇÃO DO SISTEMA DE KEY:
--  • Causa principal: com RemoteKeysURL vazio, keys do Gerador nunca
--    eram encontradas e a mensagem era só "inválida". Agora a tela diz
--    exatamente o motivo (link vazio, link não-RAW, JSON inválido, key
--    não encontrada, expirada, HWID, erro de conexão).
--  • Comparação tolerante: ignora espaços, quebras, BOM, maiúsculas,
--    hífens trocados por travessão (celular) e O/0, I/1.
--  • Link pastebin.com/XXXX ou github.com/.../blob/... vira RAW sozinho.
--  • HttpGet com fallback para request/http_request/syn.request.
--  • Debug = true imprime no F9 o que foi digitado e o que foi baixado,
--    e libera a MasterKey de teste.
--  • Erro ao abrir o painel aparece na tela de key (antes sumia).
--
-- 7.5 PET-SAFE — VARIAÇÃO QUE PRESERVA PETS/BRAINROTS E ESTEIRA:
--  • Pets da esteira e das bases ficam 100% intactos: nada é escondido,
--    ancorado, desancorado, congelado, re-texturizado ou desativado neles
--    (scripts, animações, BillboardGui, ProximityPrompt, ClickDetector).
--  • Proteção automática por: nome (Brainrot, Pet, Conveyor, Esteira,
--    Belt, Track, Carpet, Animal, Rare, Legendary, Mythic, God, Secret...),
--    modelo animado que não é jogador (Humanoid/AnimationController),
--    BillboardGui com renda/preço ("$/s", raridade) e ProximityPrompt de
--    compra/roubo. Pets que spawnam depois também são protegidos.
--  • Enfeites (árvores, pedras, cercas, plantas, postes, prédios
--    externos...) ficam invisíveis mas continuam SÓLIDOS (ninguém cai).
--  • Botões, pads, chão e peças com toque/prompt nunca são escondidos.
--  • Luzes extras desligadas fora dos pets. Sistema de Key inalterado.
--
-- 7.6 — KEY E HWID CORRIGIDOS:
--  • HWID: lê ClientId do Roblox, gethwid() e get_hwid() e aceita a key
--    se o HWID cadastrado bater com QUALQUER um (troca de executor ou
--    falha de um método não bloqueia mais o cliente).
--  • Comparação normalizada: maiúsculas, sem espaços, \r\n, aspas,
--    chaves e hífens. HWID "*", vazio, ANY ou QUALQUER = qualquer aparelho.
--  • keys.txt: formato KEY|EXPIRACAO|PLANO|HWID|STATUS lido por POSIÇÃO;
--    status active/ativo/ativa liberam (antes "ativo" virava HWID).
--  • VERIFICAR KEY sempre baixa a lista de novo (URL única + no-cache).
--  • RESETAR KEY SALVA apaga o arquivo e o estado na hora.
--  • Tela mostra o HWID do aparelho e o motivo real de cada recusa.
--
-- 7.7 FPS EXTREMO — ESTEIRA ESCONDIDA, BASES NORMAIS:
--  • Pets/brainrots da ESTEIRA (dentro de Conveyor/Esteira/Belt/Track/
--    Carpet, ou andando fora de qualquer base) ficam invisíveis:
--    Transparency = 1, Decal/Texture/BillboardGui/Highlight/partículas/
--    luzes desligados e animação de andar parada (Animator). Colisão,
--    ancoragem, scripts e ProximityPrompt NÃO são tocados (comprar
--    continua funcionando pelo prompt).
--  • Pet que entra na mão/personagem/mochila de alguém (ou é soldado a
--    um jogador) volta ao original NA HORA; quando solta, some de novo.
--  • Pets dentro das BASES (Plot/Base) continuam 100% protegidos; pet
--    que sai da esteira e entra na base é restaurado sozinho.
--  • Bases (Plot/Base): nada fica invisível nem sem colisão; lá dentro
--    só sombras e partículas pesadas são desligadas (lasers/Beam, luzes
--    e materiais ficam como estão).
--  • Resto do mapa: estruturas, enfeites de evento, árvores, pedras,
--    cercas, plantas, postes, nuvens, efeitos, luzes, PostEffects,
--    sombras, terreno e materiais (SmoothPlastic) — em lotes.
--  • Status do painel mostra quantos pets da esteira estão ocultos.
--  • Key já conectada: RemoteKeysURL do GitHub e Debug = false.
--
-- 7.8 — PET NA MÃO SEMPRE VISÍVEL (seu e do inimigo):
--  • Pet que entra no personagem/mochila, é soldado a alguém (inclusive
--    solda cujo alvo é definido depois), está grudado/perto de um
--    personagem ou tem prompt ativado volta 100% ao original: todas as
--    peças, decals, GUIs, efeitos, luzes, material/textura,
--    SurfaceAppearance e animações (cópia própria dos valores originais,
--    então mesmo sem registro principal ele volta a aparecer; peças que
--    já eram invisíveis no jogo continuam invisíveis).
--  • Na mão: Anchored = false e Massless = true só nas peças do pet;
--    CanCollide = false só no SEU pet. Corpo, Humanoid, HumanoidRootPart,
--    Animator, Animate e Tools dos jogadores nunca são desativados.
--  • Pet liberado nunca é re-ocultado pela fila, pelo streaming, pela
--    reaplicação periódica nem pelo Massinha enquanto estiver na mão,
--    soldado ou perto de alguém (checado antes de cada ocultação).
--
-- Atalho no PC: RightShift mostra/esconde o painel.
--========================================================

--========================================================
-- CONFIGURAÇÃO DO SISTEMA DE KEY  (edite aqui)
--========================================================
local KEY_CONFIG = {
    -- Link que o usuário abre para pegar a key (botão "Copiar Link da Key")
    KeyLink = "https://SEU-SITE-AQUI.com/key",

    -- Keys válidas direto no código. Valor pode ser:
    --   false                      → permanente
    --   "AAAA-MM-DD"               → vale até 23:59:59 UTC desse dia
    --   1767225600 (número)        → timestamp Unix de expiração
    --   { exp = 1767225600, plan = "7D", hwid = "*" } → completo
    LocalKeys = {
        ["YERDNA-TESTE-2026"]   = "2026-12-31",
        ["YERDNA-VIP-LIFETIME"] = false,
        ["YERDNA-9SJE-USBE-ZXFN"] = false, -- key permanente da Dra. Andrade
        ["YERDNA-1D-6NH4-M7DM"] = "2026-12-01", -- 1 dia (vale até 01/12/2026)
        ["YERDNA-7D-26F4-8RDX"] = "2026-12-07", -- 1 semana (vale até 07/12/2026)
        ["YERDNA-30D-ZUF8-PMN4"] = "2026-12-30", -- 1 mês (vale até 30/12/2026)
        ["YERDNA-VIP-E8WW-X22D"] = false, -- permanente
    },

    -- Lista remota. SEM ESTE LINK, KEYS DO GERADOR NÃO FUNCIONAM (a não
    -- ser que você cole elas em LocalKeys — o Gerador exporta nesse
    -- formato também). Cole o link da lista exportada pelo Gerador:
    -- pastebin.com/raw/... ou raw.githubusercontent.com/... (links
    -- pastebin.com/XXXX e github.com/.../blob/... são convertidos). Aceita:
    --  • texto, uma key por linha (linhas com # são ignoradas):
    --      KEY|EXPIRACAO|PLANO|HWID|STATUS
    --      YERDNA-7D-AB12-CD34-EF56|1767225600|7D|*|active
    --      YERDNA-PERM-....|0|PERM|*|active        (0 = permanente)
    --    HWID "*" = qualquer aparelho. STATUS "revoked" bloqueia a key.
    --    Formatos antigos (KEY  ou  KEY|2026-12-31) continuam valendo.
    --  • JSON: {"keys": {"KEY": {"exp": 1767225600, "plan": "7D", "hwid": "*", "status": "active"}}}
    --    ou os antigos {"keys": {"KEY": "2026-12-31"}} / {"keys": ["KEY"]}
    RemoteKeysURL = "https://raw.githubusercontent.com/yerdns/antlag/refs/heads/main/keys.txt",

    -- Com o Anti-Lag aberto, a lista remota é consultada de novo a cada
    -- X minutos: key revogada ou apagada da lista é bloqueada na hora.
    -- Falha de rede nessa checagem NÃO bloqueia (o prazo continua valendo).
    RemoteRecheckMinutes = 10,

    -- DIAGNÓSTICO: true = imprime tudo no console (F9) e aceita a MasterKey.
    -- Em produção fica false (a MasterKey abaixo NÃO funciona com false).
    Debug     = false,
    MasterKey = "YERDNA-MASTER-TESTE", -- só vale com Debug = true ("" desliga)

    RemoteTimeout     = 8,   -- segundos esperando a lista remota
    OfflineGraceHours = 24,  -- se a lista remota cair, aceita a key SALVA
                             -- validada online nas últimas X horas
    SaveFile = "YerdnaAntiLag_key.json",
}

--========================================================
-- SERVIÇOS USADOS PELA TELA DE KEY
--========================================================
local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local KeyPlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--========================================================
-- SALVAMENTO LOCAL DA KEY (compatível com vários executores)
-- Se o executor não tiver writefile/readfile/isfile, tudo continua
-- funcionando — só não salva (a key é pedida a cada execução).
--========================================================
local function isFn(value)
    return typeof(value) == "function"
end

local KeyStorage = {}

function KeyStorage.available()
    return isFn(writefile) and isFn(readfile) and isFn(isfile)
end

-- expiresAt = 0 no arquivo significa PERMANENTE.
-- O arquivo NUNCA guarda HWID para validar: o HWID é sempre lido do
-- aparelho na hora e a key é sempre conferida de novo na lista remota.
function KeyStorage.save(key, license)
    if not KeyStorage.available() then
        return false
    end
    local data = HttpService:JSONEncode({
        key = key,
        validatedAt = os.time(),
        userId = LocalPlayer.UserId,
        plan = license and license.plan or nil,
        expiresAt = license and license.expiresAt or 0,
    })
    return (pcall(writefile, KEY_CONFIG.SaveFile, data))
end

function KeyStorage.load()
    if not KeyStorage.available() then
        return nil
    end
    local okExists, exists = pcall(isfile, KEY_CONFIG.SaveFile)
    if not okExists or not exists then
        return nil
    end
    local okRead, content = pcall(readfile, KEY_CONFIG.SaveFile)
    if not okRead or type(content) ~= "string" or content == "" then
        return nil
    end
    local okJson, data = pcall(HttpService.JSONDecode, HttpService, content)
    if not okJson or type(data) ~= "table" or type(data.key) ~= "string" then
        return nil
    end
    -- Key salva de outra conta não é reaproveitada
    if data.userId and data.userId ~= LocalPlayer.UserId then
        return nil
    end
    return data
end

function KeyStorage.clear()
    if not KeyStorage.available() then
        return false
    end
    local okExists, exists = pcall(isfile, KEY_CONFIG.SaveFile)
    if not okExists or not exists then
        return true
    end
    if isFn(delfile) and pcall(delfile, KEY_CONFIG.SaveFile) then
        return true
    end
    return (pcall(writefile, KEY_CONFIG.SaveFile, "")) -- fallback: esvazia
end

--========================================================
-- VALIDAÇÃO DA KEY
--========================================================
local function trim(text)
    return (string.gsub(string.gsub(text, "^%s+", ""), "%s+$", ""))
end

-- Normaliza a key: maiúsculas e só letras, números e hífen.
-- Remove espaços, quebras de linha, espaço não-separável e caracteres
-- invisíveis que às vezes vêm junto ao copiar/colar (principalmente no celular).
local function normalizeKey(text)
    if type(text) ~= "string" then
        return ""
    end
    return (string.gsub(string.upper(text), "[^%w%-]", ""))
end

-- Forma usada para COMPARAR keys: só letras e números, maiúsculas, com
-- O→0 e I→1. Assim "yerdna–7d–ab12…" (travessão do celular), espaços,
-- quebras de linha e confusão O/0, I/1 não fazem a key falhar.
-- (O Gerador nunca usa 0, O, 1 nem I nos blocos aleatórios.) Função pura.
local function canonicalKey(text)
    if type(text) ~= "string" then
        return ""
    end
    local alnum = string.gsub(string.upper(text), "[^%w]", "")
    return (string.gsub(alnum, "[OI]", { O = "0", I = "1" }))
end

--========================================================
-- PLANOS DE VENDA
-- O código do plano é o mesmo do prefixo da key (YERDNA-7D-...).
--========================================================
local PLANS = {
    ["1D"]   = { name = "1 Dia" },
    ["7D"]   = { name = "1 Semana" },
    ["30D"]  = { name = "1 Mês" },
    ["PERM"] = { name = "Permanente" },
}

-- Status que bloqueiam a key na lista remota (maiúsculas)
-- Status (comparados depois de normalizeStatus: maiúsculas, só letras/números)
local BLOCKED_STATUS = {
    REVOKED = true, BANNED = true, BLOCKED = true, DISABLED = true, INACTIVE = true,
    SUSPENDED = true, OFF = true, FALSE = true, ["0"] = true,
    REVOGADA = true, REVOGADO = true, BANIDA = true, BANIDO = true,
    BLOQUEADA = true, BLOQUEADO = true, INATIVA = true, INATIVO = true,
    DESATIVADA = true, DESATIVADO = true, SUSPENSA = true, SUSPENSO = true,
}
local ACTIVE_STATUS = {
    ACTIVE = true, ATIVO = true, ATIVA = true, OK = true, ON = true, ENABLED = true,
    TRUE = true, ["1"] = true, YES = true, SIM = true, LIBERADO = true, LIBERADA = true,
}

-- "Active", " ativo\r", "\"ATIVO\"" → "ATIVO". Função pura.
local function normalizeStatus(value)
    if value == nil or value == false then
        return ""
    end
    return (string.gsub(string.upper(tostring(value)), "[^%w]", ""))
end

local function planName(code)
    local plan = code and PLANS[code]
    if plan then
        return plan.name
    end
    return (type(code) == "string" and code ~= "") and code or "Personalizado"
end

-- Plano pelo prefixo da key: "YERDNA-7D-AB12-..." → "7D". Função pura.
local function planFromKey(key)
    local code = string.match(key, "^YERDNA%-(%w+)%-")
    if code and PLANS[code] then
        return code
    end
    return nil
end

-- Dias desde 1970-01-01 no calendário civil (UTC). Função pura.
local function daysFromCivil(y, m, d)
    if m <= 2 then
        y -= 1
    end
    local era = (if y >= 0 then y else y - 399) // 400
    local yoe = y - era * 400
    local mp = (m + 9) % 12
    local doy = (153 * mp + 2) // 5 + d - 1
    local doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468
end

-- Expiração da lista → (válida?, timestampUnix ou nil = permanente).
-- Aceita: timestamp Unix (número ou texto), "AAAA-MM-DD" (vale até
-- 23:59:59 UTC desse dia, igual às versões antigas), e para permanente:
-- vazio, false, 0, "0", "PERM", "NEVER", "LIFETIME", "PERMANENTE".
local PERMANENT_WORDS = {
    PERM = true, NEVER = true, LIFETIME = true, PERMANENTE = true,
    NUNCA = true, VITALICIO = true, ["*"] = true, ["-"] = true,
}

local function parseExpiration(value)
    if value == nil or value == false or value == 0 then
        return true, nil
    end
    if type(value) == "number" then
        if value ~= value or value < 0 then -- NaN / negativo
            return false, nil
        end
        if value > 100000000000 then -- veio em MILISSEGUNDOS (Date.now()): converte
            value = value // 1000
        end
        if value > 4102444800 then -- depois de 2100: lixo
            return false, nil
        end
        return true, math.floor(value)
    end
    if type(value) ~= "string" then
        return false, nil
    end
    local text = string.upper(trim(value))
    if text == "" or text == "0" or PERMANENT_WORDS[text] then
        return true, nil
    end
    if string.match(text, "^%d+$") then
        local n = tonumber(text)
        if n and n > 100000000000 then -- milissegundos → segundos
            n = n // 1000
        end
        if n and n <= 4102444800 then
            return true, n
        end
        return false, nil
    end
    local y, m, d = string.match(text, "^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if y then
        y, m, d = tonumber(y), tonumber(m), tonumber(d)
        if m >= 1 and m <= 12 and d >= 1 and d <= 31 then
            return true, daysFromCivil(y, m, d) * 86400 + 86399
        end
    end
    return false, nil
end

-- "6d 14h", "5h 12m", "12m 30s", "40s". Função pura.
local function formatRemaining(seconds)
    seconds = math.max(0, math.floor(seconds))
    local d = seconds // 86400
    local h = (seconds % 86400) // 3600
    local m = (seconds % 3600) // 60
    local s = seconds % 60
    if d > 0 then
        return string.format("%dd %dh", d, h)
    elseif h > 0 then
        return string.format("%dh %dm", h, m)
    elseif m > 0 then
        return string.format("%dm %ds", m, s)
    end
    return string.format("%ds", s)
end

-- "07/12/2026 18:30 UTC". Usa só "!*t" (formato que o Roblox garante).
local function formatDateUtc(timestamp)
    local t = os.date("!*t", timestamp)
    return string.format("%02d/%02d/%04d %02d:%02d UTC", t.day, t.month, t.year, t.hour, t.min)
end

-- Hora do SERVIDOR do Roblox (não dá para burlar mudando o relógio do PC).
-- Se não estiver disponível, usa o relógio local.
local function nowUnix()
    local ok, t = pcall(function()
        return workspace:GetServerTimeNow()
    end)
    if ok and type(t) == "number" and t > 1000000000 then
        return math.floor(t)
    end
    return os.time()
end

--========================================================
-- HWID (PC E MOBILE)
-- Lê TODOS os identificadores disponíveis e aceita a key se o HWID da
-- lista bater com QUALQUER um deles. Assim, se num dia o executor falhar
-- em um método (ou o cliente trocar de executor no mesmo aparelho), a
-- key continua valendo pelo outro.
--  1) RbxAnalyticsService:GetClientId()  — do Roblox, igual em qualquer
--     executor do mesmo aparelho (principal: é o que o botão copia)
--  2) gethwid()   — do executor, se existir
--  3) get_hwid()  — do executor, se existir
-- Cada chamada é protegida por pcall: nil, erro ou valor estranho são
-- ignorados sem quebrar o script.
--========================================================

-- Forma de COMPARAR HWIDs: maiúsculas e só letras/números. Remove espaço,
-- \r, \n, aspas, chaves {} e hífens. Função pura.
local function normalizeHwid(value)
    if value == nil or value == false then
        return ""
    end
    return (string.gsub(string.upper(tostring(value)), "[^%w]", ""))
end

-- HWID da lista que libera qualquer aparelho: "*", vazio, ANY, ALL,
-- QUALQUER, TODOS (com ou sem aspas/espaços). Função pura.
local ANY_HWID_WORDS = { ANY = true, ALL = true, QUALQUER = true, TODOS = true }
local function isAnyHwid(value)
    local n = normalizeHwid(value)
    return n == "" or ANY_HWID_WORDS[n] == true
end

local HWID_SOURCES = {
    { "ClientId", function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end },
    { "gethwid", function()
        if isFn(gethwid) then
            return gethwid()
        end
        return nil
    end },
    { "get_hwid", function()
        if isFn(get_hwid) then
            return get_hwid()
        end
        return nil
    end },
}

-- Retorna { {source, raw, norm}, ... } sem repetidos; o 1º é o principal.
local function getHwidCandidates()
    local list, seen = {}, {}
    for _, entry in ipairs(HWID_SOURCES) do
        local ok, value = pcall(entry[2])
        if ok and (type(value) == "string" or type(value) == "number") then
            local raw = trim(tostring(value))
            local norm = normalizeHwid(raw)
            if #norm >= 4 and #norm <= 200 and not seen[norm] then
                seen[norm] = true
                list[#list + 1] = { source = entry[1], raw = raw, norm = norm }
            end
        end
    end
    return list
end

-- HWID principal (o que aparece na tela e é copiado), ou nil.
local function getHwid()
    local list = getHwidCandidates()
    return list[1] and list[1].raw or nil
end

-- O HWID cadastrado bate com algum identificador deste aparelho? Função pura.
local function hwidMatches(listHwid, candidates)
    local want = normalizeHwid(listHwid)
    for _, c in ipairs(candidates) do
        if c.norm == want then
            return true, c.source
        end
    end
    return false, nil
end

--========================================================
-- DIAGNÓSTICO (F9)
-- Com KEY_CONFIG.Debug = true, cada validação imprime no console:
-- o que foi digitado (com bytes invisíveis visíveis), a key
-- normalizada, a URL baixada, o começo do conteúdo e o resultado.
--========================================================
local function debugLog(...)
    if KEY_CONFIG.Debug then
        print("[Yerdna Key]", ...)
    end
end

-- Mostra caracteres invisíveis como \ddd (para achar espaço/quebra colados).
local function showBytes(text, maxLen)
    text = tostring(text)
    if #text > (maxLen or 200) then
        text = string.sub(text, 1, maxLen or 200) .. "..."
    end
    return (string.gsub(text, "[^\32-\126]", function(c)
        return "\\" .. string.byte(c)
    end))
end

-- Converte links comuns em link RAW (erro mais comum de configuração):
--   pastebin.com/ABC123                → pastebin.com/raw/ABC123
--   github.com/u/r/blob/main/keys.txt  → raw.githubusercontent.com/u/r/main/keys.txt
-- Função pura.
local function toRawUrl(url)
    url = trim(url or "")
    local pasteId = string.match(url, "^https?://pastebin%.com/(%w+)/?$")
    if pasteId and pasteId ~= "raw" then
        return "https://pastebin.com/raw/" .. pasteId
    end
    local user, repo, rest = string.match(url, "^https?://github%.com/([^/]+)/([^/]+)/blob/(.+)$")
    if user then
        return "https://raw.githubusercontent.com/" .. user .. "/" .. repo .. "/" .. rest
    end
    return url
end

-- GET sem cache. 1º request/http_request/syn.request com cabeçalhos
-- no-cache; se não existir ou falhar, game:HttpGet. Retorna: corpo ou nil, erro.
local NO_CACHE_HEADERS = {
    ["Cache-Control"] = "no-cache, no-store, max-age=0",
    ["Pragma"] = "no-cache",
}

local function httpGet(url)
    local errors = {}

    local req = (isFn(request) and request)
        or (isFn(http_request) and http_request)
        or (typeof(syn) == "table" and isFn(syn.request) and syn.request)
        or (typeof(http) == "table" and isFn(http.request) and http.request)
    if req then
        local okReq, res = pcall(req, { Url = url, Method = "GET", Headers = NO_CACHE_HEADERS })
        if okReq and type(res) == "table" then
            local code = tonumber(res.StatusCode)
            if type(res.Body) == "string" and (code == nil or (code >= 200 and code < 300)) then
                return res.Body, nil
            end
            if code == 404 then
                return nil, "HTTP 404: arquivo não encontrado (link errado?)"
            end
            errors[#errors + 1] = "request: HTTP " .. tostring(res.StatusCode)
        else
            errors[#errors + 1] = "request: " .. tostring(res)
        end
    end

    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(body) == "string" then
        return body, nil
    end
    errors[#errors + 1] = "HttpGet: " .. tostring(body)
    return nil, table.concat(errors, " | ")
end

-- Baixa com tempo limite (não trava a tela). Retorna: corpo ou nil, erro.
local function fetchRemote(url)
    local finished, result, failure = false, nil, nil

    task.spawn(function()
        result, failure = httpGet(url)
        finished = true
    end)

    local started = os.clock()
    while not finished and os.clock() - started < KEY_CONFIG.RemoteTimeout do
        task.wait(0.1)
    end
    if not finished then
        return nil, "tempo esgotado (" .. KEY_CONFIG.RemoteTimeout .. "s)"
    end
    return result, failure
end

-- Anti-cache: ?t=<hora>_<aleatório> (ou &t= se a URL já tiver
-- parâmetros). Cada VERIFICAR KEY gera uma URL nova: nem o executor nem a
-- CDN devolvem uma cópia guardada desta URL.
local function remoteListUrl()
    local url = toRawUrl(KEY_CONFIG.RemoteKeysURL)
    local separator = string.find(url, "?", 1, true) and "&" or "?"
    return url .. separator .. "t=" .. tostring(os.time()) .. "_" .. tostring(math.random(100000, 999999))
end

local function fetchRemoteList()
    local url = remoteListUrl()
    debugLog("Baixando lista:", url)
    local body, err = fetchRemote(url)
    if body then
        debugLog(string.format("Recebido %d bytes. Início: %s", #body, showBytes(body, 300)))
    else
        debugLog("Falha no download:", err)
    end
    return body, err
end

-- Valor de LocalKeys / JSON → registro
-- { exp = valor bruto, plan, hwid, status, display = key como escrita }
local function toRecord(value, display)
    if type(value) == "table" then
        return {
            exp = value.exp or value.expires or value.expiresAt,
            plan = type(value.plan) == "string" and string.upper(trim(value.plan)) or nil,
            hwid = type(value.hwid) == "string" and trim(value.hwid) or nil,
            status = type(value.status) == "string" and string.upper(trim(value.status)) or nil,
            display = display,
        }
    end
    return { exp = value, display = display }
end

-- Lista remota → { keys = { [CANÔNICA] = registro }, count = n } ou nil, erro.
-- Formatos (os mesmos que o Gerador exporta):
--  • Texto: KEY|EXPIRACAO_UNIX|PLANO|HWID|STATUS   (# = comentário)
--  • JSON:  {"keys": {"KEY": {"exp": 1767225600, "plan": "7D", "hwid": "*", "status": "active"}}}
--  • Antigos: KEY  /  KEY|2026-12-31  /  {"keys": {"KEY": "2026-12-31"}}  /  {"keys": ["KEY"]}
local function parseRemoteKeys(body)
    if type(body) ~= "string" then
        return nil, "Resposta vazia do banco de keys."
    end
    -- Remove BOM do UTF-8 e espaços nas pontas
    if string.sub(body, 1, 3) == "\239\187\191" then
        body = string.sub(body, 4)
    end
    body = trim(body)
    if body == "" then
        return nil, "A lista de keys no link está vazia."
    end

    local first = string.sub(body, 1, 1)
    if first == "<" then
        return nil, "O link não é RAW (veio uma página HTML). Use pastebin.com/raw/... ou raw.githubusercontent.com/..."
    end

    local keys, count = {}, 0
    local function add(rawKey, record)
        local canon = canonicalKey(rawKey)
        if canon ~= "" then
            if not keys[canon] then
                count += 1
            end
            record.display = normalizeKey(rawKey)
            keys[canon] = record
        end
    end

    if first == "{" or first == "[" then
        local okJson, data = pcall(HttpService.JSONDecode, HttpService, body)
        if not okJson or type(data) ~= "table" then
            return nil, "Formato JSON inválido na lista de keys."
        end
        local map = type(data.keys) == "table" and data.keys or data
        for k, v in pairs(map) do
            if type(k) == "number" and type(v) == "string" then
                add(v, { exp = false })
            elseif type(k) == "string" and k ~= "version" and k ~= "generated" then
                add(k, toRecord(v))
            end
        end
        return { keys = keys, count = count }, nil
    end

    -- \r\n, \n ou \r; espaços nas bordas; linhas vazias e # ignoradas.
    for line in string.gmatch(body, "[^\r\n]+") do
        line = trim(line)
        if line ~= "" and string.sub(line, 1, 1) ~= "#" then
            local fields = {}
            for field in string.gmatch(line .. "|", "([^|]*)|") do
                -- tira espaços e aspas das pontas de cada campo
                field = trim(field)
                field = string.gsub(field, "^[\"']+", "")
                field = string.gsub(field, "[\"']+$", "")
                fields[#fields + 1] = trim(field)
            end
            local record = { exp = fields[2] or "" }
            if #fields >= 5 then
                -- Formato oficial, POSICIONAL: KEY|EXPIRACAO|PLANO|HWID|STATUS
                local plan = string.upper(fields[3])
                record.plan = PLANS[plan] and plan or (plan ~= "" and plan or nil)
                record.hwid = fields[4]
                record.status = fields[5]
            else
                -- Linhas curtas/antigas: KEY, KEY|EXP, KEY|EXP|PLANO|HWID,
                -- KEY|EXP|HWID|STATUS... (campos reconhecidos pelo conteúdo)
                for i = 3, #fields do
                    local f = fields[i]
                    local upper = string.upper(f)
                    local st = normalizeStatus(f)
                    if f ~= "" then
                        if PLANS[upper] and not record.plan then
                            record.plan = upper
                        elseif BLOCKED_STATUS[st] or ACTIVE_STATUS[st] then
                            record.status = f
                        elseif not record.hwid then
                            record.hwid = f
                        end
                    end
                end
            end
            add(fields[1] or "", record)
        end
    end
    if count == 0 then
        return nil, "Nenhuma key reconhecida na lista (formato desconhecido)."
    end
    return { keys = keys, count = count }, nil
end

-- Decide se UM registro libera o acesso. Função pura (now e a lista de
-- HWIDs do aparelho são parâmetros). Permanente = expiração nil.
-- Retorna: ok, mensagem, licença { key, plan, expiresAt (nil = permanente), source }
local function evaluateRecord(key, record, now, hwidCandidates, source)
    local status = normalizeStatus(record.status)
    if status ~= "" then
        if BLOCKED_STATUS[status] then
            return false, "Key bloqueada/revogada na lista (status: " .. tostring(record.status) .. ").", nil
        end
        if not ACTIVE_STATUS[status] then
            return false, "Status desconhecido na lista: \"" .. tostring(record.status)
                .. "\" (use active ou ativo).", nil
        end
    end

    local okExp, expiresAt = parseExpiration(record.exp)
    if not okExp then
        return false, "Key com validade inválida na lista: " .. showBytes(record.exp, 40), nil
    end
    if expiresAt and now >= expiresAt then
        return false, "Key expirada em " .. formatDateUtc(expiresAt) .. ".", nil
    end

    if not isAnyHwid(record.hwid) then
        local candidates = hwidCandidates or {}
        if #candidates == 0 then
            return false, "Key presa a um HWID, mas este executor não informa nenhum HWID.", nil
        end
        if not hwidMatches(record.hwid, candidates) then
            return false, "HWID diferente do cadastrado. Seu HWID: " .. candidates[1].raw, nil
        end
    end

    local plan = record.plan
    if not (plan and plan ~= "") then
        plan = planFromKey(record.display or key) or (expiresAt == nil and "PERM" or nil)
    end
    local license = { key = key, plan = plan, expiresAt = expiresAt, source = source }
    return true, "Acesso liberado! Plano: " .. planName(plan), license
end

local function findLocalRecord(canon)
    for validKey, value in pairs(KEY_CONFIG.LocalKeys) do
        if canonicalKey(validKey) == canon then
            return toRecord(value, normalizeKey(validKey))
        end
    end
    return nil
end

local function expLog(record, now)
    local okExp, expiresAt = parseExpiration(record.exp)
    if not okExp then
        return "inválida"
    end
    if not expiresAt then
        return "PERMANENTE"
    end
    return string.format("%d (%s), agora %d, faltam %ds", expiresAt, formatDateUtc(expiresAt), now, expiresAt - now)
end

-- Retorna: ok, mensagem, salvarDeNovo, falhaDeRede, licença
local function validateKey(rawKey, saved)
    local display = normalizeKey(rawKey)
    local canon = canonicalKey(rawKey)
    local now = nowUnix()
    local hwids = getHwidCandidates() -- lido NA HORA, nunca do arquivo salvo

    debugLog("Digitado:", showBytes(rawKey, 120))
    debugLog("Normalizada:", display, "| comparação:", canon)
    debugLog("Agora (servidor):", now, "| os.time():", os.time())
    if #hwids == 0 then
        debugLog("HWIDs deste aparelho: nenhum método funcionou")
    end
    for i, c in ipairs(hwids) do
        debugLog(string.format("HWID %d (%s): %s  | comparação: %s", i, c.source, c.raw, c.norm))
    end

    if canon == "" then
        return false, "Cole uma key primeiro.", false, false, nil
    end
    if #canon > 200 then
        return false, "Key grande demais: copie só a key.", false, false, nil
    end

    -- 0) Key master de teste: SÓ funciona com Debug = true
    if KEY_CONFIG.Debug and KEY_CONFIG.MasterKey ~= "" and canonicalKey(KEY_CONFIG.MasterKey) == canon then
        warn("[Yerdna Key] KEY MASTER DE TESTE usada. Coloque Debug = false antes de distribuir!")
        return true, "Key master de teste (Debug ligado).", false, false,
            { key = canon, plan = "PERM", expiresAt = nil, source = "local" }
    end

    -- 1) Lista local (dentro do script)
    local localRecord = findLocalRecord(canon)
    if localRecord then
        debugLog("Encontrada em LocalKeys. Expiração:", expLog(localRecord, now))
        local ok, message, license = evaluateRecord(canon, localRecord, now, hwids, "local")
        debugLog("Resultado:", ok, message)
        return ok, message, ok, false, license
    end

    -- 2) Lista remota
    if trim(KEY_CONFIG.RemoteKeysURL) == "" then
        debugLog("RemoteKeysURL vazio: keys do Gerador só funcionam com o link RAW configurado.")
        return false, "Key não está no script e RemoteKeysURL está vazio (configure o link RAW da lista).",
            false, false, nil
    end

    local body, fetchErr = fetchRemoteList()
    if body then
        local list, parseErr = parseRemoteKeys(body)
        if not list then
            debugLog("Erro de formato:", parseErr)
            return false, parseErr, false, false, nil
        end
        debugLog("Keys lidas da lista:", list.count)
        local record = list.keys[canon]
        if not record then
            if KEY_CONFIG.Debug then
                local shown = 0
                for _, r in pairs(list.keys) do
                    shown += 1
                    debugLog("  na lista:", r.display)
                    if shown >= 5 then
                        break
                    end
                end
            end
            return false, string.format("Key não encontrada na lista (%d keys lidas). Exportou e salvou a lista?", list.count),
                false, false, nil
        end
        debugLog("Encontrada na lista. Expiração:", expLog(record, now),
            "| HWID da key:", record.hwid or "*", "→", isAnyHwid(record.hwid) and "qualquer aparelho" or normalizeHwid(record.hwid),
            "| Status:", record.status or "(vazio = ativo)")
        local ok, message, license = evaluateRecord(canon, record, now, hwids, "remote")
        debugLog("Resultado:", ok, message)
        return ok, message, ok, false, license
    end

    -- 3) Banco de keys fora do ar: só aceita a MESMA key salva,
    --    validada online nas últimas OfflineGraceHours e ainda no prazo.
    if saved and canonicalKey(saved.key) == canon and type(saved.validatedAt) == "number"
        and now - saved.validatedAt <= KEY_CONFIG.OfflineGraceHours * 3600 then
        local expiresAt = (type(saved.expiresAt) == "number" and saved.expiresAt > 0) and saved.expiresAt or nil
        if expiresAt and now >= expiresAt then
            return false, "Key expirada em " .. formatDateUtc(expiresAt) .. ".", false, false, nil
        end
        return true, "Banco de keys offline: usando key salva.", false, false,
            { key = canon, plan = saved.plan, expiresAt = expiresAt, source = "remote" }
    end

    return false, "Erro de conexão com o banco de keys: " .. tostring(fetchErr), false, true, nil
end

local function copyToClipboard(text)
    local fn = (isFn(setclipboard) and setclipboard)
        or (isFn(toclipboard) and toclipboard)
        or (isFn(set_clipboard) and set_clipboard)
        or (typeof(Clipboard) == "table" and isFn(Clipboard.set) and Clipboard.set)
    if fn then
        return (pcall(fn, text))
    end
    return false
end

--========================================================
-- ANTI-LAG (6.3 completo) — SÓ RODA DEPOIS DA KEY
--========================================================
local antiLagStarted = false
local RunKeySystem -- definida no fim (tela de key), usada para bloquear ao expirar

-- license = { key, plan, expiresAt (nil = permanente), source = "local"|"remote" }
local function StartAntiLag(license)
    if antiLagStarted then
        return
    end
    antiLagStarted = true
    license = license or { key = "", plan = nil, expiresAt = nil, source = "local" }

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
    for _, name in ipairs({ "YerdnaAntiLag60", "YerdnaAntiLag61", "YerdnaAntiLag62", "YerdnaAntiLag63", "YerdnaAntiLag70", "YerdnaAntiLag71", "YerdnaAntiLag72", "YerdnaAntiLag73", "YerdnaAntiLag74", "YerdnaAntiLag75", "YerdnaAntiLag76", "YerdnaAntiLag77", "YerdnaAntiLag78" }) do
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

        -- Brainrots: nunca ancorados (a posição deles vem do jogo).
        -- Os da esteira são ESCONDIDOS (HideConveyorPets), não congelados.
        FreezeBrainrots      = false,
        AnchorBrainrots      = false,

        -- 7.7: pets da ESTEIRA invisíveis / pets das BASES protegidos
        HideConveyorPets = true,  -- esconde pets dentro de ConveyorZoneKeywords
        HideLoosePets    = true,  -- esconde também pets ANIMADOS fora de qualquer base
                                  -- (andando da esteira até a base de quem comprou)
        ReleasePetOnPrompt = true, -- prompt do pet aparecer/segurar/ativar → pet original
        CarryNearRadius    = 7,    -- studs: pet a esta distância do HumanoidRootPart de
                                   -- QUALQUER jogador fica liberado (na mão/roubando)
        ProtectBasePets  = true,  -- pets dentro de BaseZoneKeywords: intocados
        ConveyorEnforceInterval = 0.5, -- s entre reaplicações nos pets da esteira
        -- Zona = Model/Folder ancestral com uma destas palavras no nome
        -- (palavra inteira; aceita plural). A zona MAIS PRÓXIMA do pet vale.
        ConveyorZoneKeywords = {
            "conveyor", "esteira", "belt", "track", "carpet", "moving", "walking",
        },
        BaseZoneKeywords = {
            "plot", "base", "podium", "pedestal", "slot",
        },
        -- Bases normais: dentro de BaseZoneKeywords nada some nem perde
        -- colisão; só sombras e partículas pesadas são desligadas.
        KeepBasesNormal   = true,
        BaseKeepMaterials = true, -- não troca material/reflexo nas bases
        BaseKeepLights    = true, -- luzes das bases continuam acesas
        BaseKeepBeams     = true, -- Beam das bases (lasers) continua visível
        DisableClouds     = true, -- Workspace.Terrain.Clouds desligado

        -- Palavra inteira do nome (CamelCase/_/espaço separam; aceita plural)
        PetKeywords = {
            "brainrot", "pet", "animal", "rare", "legendary", "mythic",
            "god", "godly", "secret", "epic", "common", "uncommon",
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
            "arvore", "pine", "grass", "pole", "lantern", "sign", "bench",
            "flag", "banner", "crate", "barrel", "umbrella", "balloon",
            "snow", "snowman", "candy", "ornament", "present", "wreath",
            "garland", "pumpkin", "halloween", "easter", "event", "scenery",
        },
        DecorRemoveCollision = false, -- true = enfeites também sem colisão

        DisableLights = true, -- PointLight/SpotLight/SurfaceLight fora dos pets

        -- Máquinas do mapa / das bases
        HideMachines         = true,
        DisableMachineScripts = true, -- só scripts LOCAIS dentro de máquinas
        MachineKeywords = {
            "machine", "maquina", "máquina", -- a esteira em si (piso) não é escondida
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
    local conveyorMembers  = setmetatable({}, WEAK) -- [inst] = true (peças de pets da esteira ocultas)
    local conveyorHidden   = setmetatable({}, WEAK) -- [raiz do pet] = true (pet da esteira oculto)
    -- 7.8: cópia própria dos valores ORIGINAIS de tudo o que foi escondido
    -- num pet (independente de saved/potatoSaved): garante a volta total.
    local petOriginal      = setmetatable({}, WEAK) -- [inst] = { propriedade = original }
    local heldCache        = setmetatable({}, WEAK) -- [raiz] = { os.clock(), liberado? }
    local pendingCarry     = setmetatable({}, WEAK) -- [container] = true (restauração agendada)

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

    -- Definidas mais abaixo (seções ESTRUTURAS PESADAS e PETS).
    local getHeavyStructure
    local petInfo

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

    -- Devolve ao ORIGINAL tudo o que o script alterou em UM objeto
    -- (material, transparência, animações bloqueadas...).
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

    -- O mesmo para um objeto e todos os descendentes dele.
    local function restoreSubtree(root)
        restoreOne(root)
        for _, d in ipairs(root:GetDescendants()) do
            restoreOne(d)
        end
    end

    -- 7.8: confere com a cópia própria (petOriginal) e devolve o que ainda
    -- estiver diferente do original (Transparency, Enabled, ...). Peça que
    -- já era invisível no jogo não tem registro aqui e continua como está.
    local function ensureOriginal(d)
        local orig = petOriginal[d]
        if orig then
            for prop, value in pairs(orig) do
                local ok, current = pcall(getP, d, prop)
                if ok and current ~= value then
                    pcall(setP, d, prop, value)
                end
            end
            petOriginal[d] = nil
        end
        conveyorMembers[d] = nil
    end

    -- Restauração COMPLETA de um pet e de todos os descendentes: Extrema,
    -- Massinha (material, textura, SurfaceAppearance), efeitos, GUIs,
    -- luzes, Highlight e animações (o bloqueio do Animator é desligado).
    local function restorePetFully(root)
        conveyorHidden[root] = nil
        heldCache[root] = nil
        restoreOne(root)
        ensureOriginal(root)
        for _, d in ipairs(root:GetDescendants()) do
            restoreOne(d)
            ensureOriginal(d)
        end
    end

    local function releaseModel(model)
        restorePetFully(model)
    end

    -- Peça do CORPO de algum jogador? (nunca recebe ajuste de carregar)
    local function isAnyBodyPart(part)
        local char = getCharacterOf(part)
        return char ~= nil and isBodyPart(part, char)
    end

    -- Marca o modelo como "liberado" (perto/na mão de alguém) e solta ele.
    -- carry = true → aplica também o ajuste de carregar (ver makeCarrySafePart).
    local function markCarried(model, carry, isLocal)
        if Players:GetPlayerFromCharacter(model) then
            return -- nunca um personagem inteiro
        end
        local firstTime = carriedModels[model] == nil
        carriedModels[model] = os.clock()
        if firstTime or conveyorHidden[model] then
            releaseModel(model)
        end
        if carry then
            if model:IsA("BasePart") and not isAnyBodyPart(model) then
                makeCarrySafePart(model, isLocal)
            end
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("BasePart") and not isAnyBodyPart(d) then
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
        if not model and petInfo then
            local _, root = petInfo(part)
            if root and not Players:GetPlayerFromCharacter(root) then
                model = root
            end
        end
        if model then
            markCarried(model, carry, isLocal)
        elseif carry then
            local store = saved[part]
            if store and store.Anchored ~= nil then
                makeCarrySafePart(part, isLocal)
            end
        end
    end

    --========================================================
    -- 7.8: PET NA MÃO / SOLDADO / PERTO DE ALGUÉM?
    -- Checado ANTES de cada ocultação (fila, streaming, reaplicação).
    -- Custo: 1 leitura de AssemblyRootPart + 1 distância por jogador,
    -- com cache de 0.25 s por pet.
    --========================================================
    local function firstPartOf(root)
        if root:IsA("BasePart") then
            return root
        end
        local part = samplePart[root]
        if part and part.Parent and part:IsDescendantOf(root) then
            return part
        end
        part = root:FindFirstChildWhichIsA("BasePart", true)
        samplePart[root] = part
        return part
    end

    -- Personagem ao qual o pet está preso (solda/Motor6D/RigidConstraint).
    local function attachedCharacterOf(root)
        local part = firstPartOf(root)
        if not part then
            return nil
        end
        local ok, assemblyRoot = pcall(getP, part, "AssemblyRootPart")
        if ok and assemblyRoot then
            return getCharacterOf(assemblyRoot)
        end
        return nil
    end

    -- Personagem a até CarryNearRadius studs do pet.
    local function nearCharacterOf(root)
        local part = firstPartOf(root)
        if not part then
            return nil
        end
        local pos = part.Position
        local radius = CONFIG.CarryNearRadius
        for char in pairs(characters) do
            if char.Parent then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - pos).Magnitude <= radius then
                    return char
                end
            end
        end
        return nil
    end

    -- true = pet está com alguém: é liberado (original) e NÃO pode sumir.
    local function checkPetHeld(root)
        if not root or Players:GetPlayerFromCharacter(root) then
            return false
        end
        if carriedModels[root] then
            return true
        end
        local now = os.clock()
        local cached = heldCache[root]
        if cached and now - cached[1] < 0.25 then
            return cached[2]
        end

        local char = getCharacterOf(root)
        local attached = char ~= nil
        if not char then
            char = attachedCharacterOf(root)
            attached = char ~= nil
        end
        if not char then
            char = nearCharacterOf(root)
        end
        local held = char ~= nil
        if held then
            markCarried(root, attached, char == Player.Character)
        end
        heldCache[root] = { now, held }
        return held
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
    -- 7.7: PETS DA ESTEIRA (ESCONDIDOS) x PETS DAS BASES (PROTEGIDOS)
    -- Raiz do pet = ancestral mais próximo (ou o próprio objeto) que:
    --  • tem nome com PetKeywords (Brainrot, Pet, Animal, Legendary...);
    --  • é Model animado (Humanoid/AnimationController) que não é jogador;
    --  • foi marcado por evidência (billboard "$/s"/raridade, prompt de
    --    compra/roubo, Humanoid chegando depois).
    -- Zona = Model/Folder mais próximo, da raiz para cima, com nome de
    -- esteira (ConveyorZoneKeywords) ou de base (BaseZoneKeywords).
    -- petInfo(obj) → "conveyor" (esconder), "base"/"safe" (não tocar)
    -- ou nil (não é pet), + a raiz.
    --========================================================
    local petCache       = setmetatable({}, WEAK) -- [inst] = true/false (nome/animado)
    local petMarked      = setmetatable({}, WEAK) -- [inst] = true (por evidência)
    local funcCache      = setmetatable({}, WEAK) -- [inst] = true/false (nome funcional)
    local ownerSizeCache = setmetatable({}, WEAK) -- [model] = nº de descendentes
    local textWatch      = setmetatable({}, WEAK) -- [TextLabel] = conexão
    local textWatchCount = 0
    local zoneCache       = setmetatable({}, WEAK) -- [inst] = "conveyor"/"base"/false (pelo nome)

    local function nameIsPet(name)
        return tokensContain(tokenize(name), CONFIG.PetKeywords)
    end

    -- Animado e não é personagem de jogador = pet/brainrot (ou NPC).
    local function isPetCreature(a)
        return isCreatureModel(a) and not Players:GetPlayerFromCharacter(a)
    end

    -- Zona pelo nome (só Model/Folder: peças chamadas "Base" dentro de um
    -- pet ou de uma árvore não viram zona). Função com cache.
    local function zoneOfName(a)
        local z = zoneCache[a]
        if z == nil then
            z = false
            if a:IsA("Model") or a:IsA("Folder") then
                local tokens = tokenize(a.Name)
                if tokensContain(tokens, CONFIG.ConveyorZoneKeywords) then
                    z = "conveyor"
                elseif tokensContain(tokens, CONFIG.BaseZoneKeywords) then
                    z = "base"
                end
            end
            zoneCache[a] = z
        end
        return z
    end

    -- Pastas ("Animals", "Brainrots") e zonas ("ConveyorAnimals",
    -- "AnimalPodiums") são CONTAINERS: só viram raiz se forem animadas.
    local function isPetRootCandidate(a)
        if petMarked[a] then
            return true
        end
        local cached = petCache[a]
        if cached == nil then
            cached = ((a:IsA("Model") or a:IsA("BasePart")) and not zoneOfName(a) and nameIsPet(a.Name))
                or isPetCreature(a)
            cached = cached and true or false
            petCache[a] = cached
        end
        return cached
    end

    local function nearestZone(obj)
        local a = obj
        while a and a ~= Workspace do
            local z = zoneOfName(a)
            if z then
                return z, a
            end
            a = a.Parent
        end
        return nil, nil
    end

    petInfo = function(obj)
        local root = nil
        local a = obj
        while a and a ~= Workspace do
            if isPetRootCandidate(a) then
                root = a
                break
            end
            a = a.Parent
        end
        if not root then
            return nil, nil
        end

        local creature = isPetCreature(root)
        local marked = petMarked[root] == true
        -- "PetShop" e afins: é estrutura, não pet (some junto com a loja)
        if not creature and not marked and getHeavyStructure(root) then
            return nil, nil
        end

        local zone = nearestZone(root)
        if zone == "base" then
            return (CONFIG.ProtectBasePets and "base" or nil), root
        end
        local hideable = creature or (root:IsA("Model") and nameIsPet(root.Name))
        if zone == "conveyor" then
            if CONFIG.HideConveyorPets and hideable then
                return "conveyor", root
            end
            return "safe", root -- marcado só por evidência (ex.: a própria esteira)
        end
        if CONFIG.HideConveyorPets and CONFIG.HideLoosePets and creature then
            return "conveyor", root -- brainrot andando fora de qualquer base
        end
        return (CONFIG.ProtectBasePets and "base" or nil), root
    end

    local function inBaseZone(obj)
        return CONFIG.KeepBasesNormal and nearestZone(obj) == "base"
    end

    -- Devolve ao original um pet da esteira que virou pet de base/na mão.
    local function releaseConveyorPet(root)
        restorePetFully(root)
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
        if petInfo(owner) == "conveyor" then
            enqueue(owner, true) -- pet da esteira: some por inteiro (em lotes)
        else
            -- Restaura o dono, mas não os brainrots da esteira dentro dele
            conveyorHidden[owner] = nil
            if petInfo(owner) ~= "conveyor" then
                restoreOne(owner)
                ensureOriginal(owner)
            end
            for _, d in ipairs(owner:GetDescendants()) do
                if petInfo(d) ~= "conveyor" then
                    restoreOne(d)
                    ensureOriginal(d)
                end
            end
        end
    end

    -- Labels de pets que já sumiram do jogo liberam vaga (no máx. a cada 5 s).
    local lastWatchSweep = 0
    local function sweepTextWatch()
        local now = os.clock()
        if now - lastWatchSweep < 5 then
            return
        end
        lastWatchSweep = now
        local dead = {}
        for label, conn in pairs(textWatch) do
            if label.Parent == nil then
                conn:Disconnect()
                dead[#dead + 1] = label
            end
        end
        for _, label in ipairs(dead) do
            textWatch[label] = nil
            textWatchCount -= 1
        end
    end

    local function watchLabelText(label)
        if textWatch[label] then
            return
        end
        if textWatchCount >= CONFIG.PetTextWatchMax then
            sweepTextWatch()
            if textWatchCount >= CONFIG.PetTextWatchMax then
                return
            end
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
                elseif petInfo(obj) ~= "conveyor" then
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
    local function potatoObject(obj, cls, inBase)
        if inBase and (cls == "Decal" or cls == "Texture" or cls == "SurfaceAppearance") then
            return false -- placas/indicadores das bases continuam legíveis
        end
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

    -- Esconde UM objeto de um pet da esteira (idempotente e reversível).
    -- Colisão, ancoragem, scripts, Humanoid e ProximityPrompt: intocados.
    -- Muda uma propriedade de pet guardando o original na cópia própria.
    -- Se já estava no valor (ex.: peça invisível de fábrica), não registra:
    -- na restauração ela continua como o jogo deixou.
    local function hidePetProp(obj, prop, value)
        local ok, current = pcall(getP, obj, prop)
        if not ok then
            return false
        end
        if current ~= value then
            local orig = petOriginal[obj]
            if not orig then
                orig = {}
                petOriginal[obj] = orig
            end
            if orig[prop] == nil then
                orig[prop] = current
            end
        end
        return setProp(obj, prop, value)
    end

    local function hideConveyorPetObject(obj, root)
        if getCharacterOf(obj) or getCarried(obj) then
            return false
        end
        -- Na mão, soldado ou perto de alguém: libera em vez de esconder
        if root and checkPetHeld(root) then
            return false
        end
        conveyorMembers[obj] = true
        if root then
            conveyorHidden[root] = true
            if root:IsA("Model") and not carriedModels[root] then
                entityCache[root] = true -- solda/mão → releaseOwner acha o pet
            end
        end

        local cls = obj.ClassName
        if obj:IsA("BasePart") then
            if cls == "Terrain" then
                return false
            end
            local a = hidePetProp(obj, "Transparency", 1)
            local b = hidePetProp(obj, "CastShadow", false)
            return a or b
        elseif cls == "Decal" or cls == "Texture" then
            return hidePetProp(obj, "Transparency", 1)
        elseif cls == "SurfaceGui" or cls == "BillboardGui" then
            return hidePetProp(obj, "Enabled", false)
        elseif EFFECT_CLASSES[cls] then
            local changed = hidePetProp(obj, "Enabled", false)
            if cls == "ParticleEmitter" or cls == "Trail" then
                pcall(obj.Clear, obj)
            end
            return changed
        elseif LIGHT_CLASSES[cls] or cls == "Highlight" then
            return hidePetProp(obj, "Enabled", false)
        elseif obj:IsA("GuiBase3d") then
            return hidePetProp(obj, "Visible", false)
        elseif cls == "Animator" then
            return blockAnimator(obj)
        elseif cls == "Humanoid" then
            -- nome flutuante do Humanoid (aparece mesmo com a peça invisível)
            return hidePetProp(obj, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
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

        -- 7.7: pets. Esteira → escondido; base → intocado.
        checkPetEvidence(obj, cls)
        local petKind, petRoot = petInfo(obj)
        if petKind == "conveyor" then
            if INTERACTION_CLASSES[cls] then
                return false, false -- prompt de compra continua funcionando
            end
            if isProtected(obj) then
                -- Na mão/mochila de alguém: fica original e carregável
                if obj:IsA("BasePart") and getCarried(obj) then
                    local char = getCharacterOf(obj)
                    if char and not isBodyPart(obj, char) then
                        makeCarrySafePart(obj, char == Player.Character)
                    end
                end
                return false, false
            end
            if not enabled then
                return false, false -- só a Otimização Extrema esconde pets
            end
            return hideConveyorPetObject(obj, petRoot), true, false, false
        elseif petKind then
            -- Pet de base (ou que acabou de chegar na base): original
            if petRoot and conveyorHidden[petRoot] then
                releaseConveyorPet(petRoot)
            end
            -- "safe" (marcado só por evidência na esteira): não mexe nele,
            -- mas os brainrots dentro dele ainda são avaliados.
            return false, petKind == "safe"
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

        -- 7.7: dentro das bases nada some nem perde colisão
        local inBase = inBaseZone(obj)

        -- Modo Massinha: independente da Otimização Extrema
        local potatoChanged = false
        if potatoOn then
            potatoChanged = potatoObject(obj, cls, inBase)
        end
        if not enabled then
            return false, true, false, potatoChanged
        end

        local changed = false

        if not inBase then
            -- Estruturas pesadas do mapa (portal, roleta, natal, lojas,
            -- enfeites). A fila expande TODOS os filhos de cada objeto,
            -- então 100% dos descendentes passam por aqui, em lotes.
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
            if CONFIG.DisableParticles and not (inBase and cls == "Beam" and CONFIG.BaseKeepBeams) then
                changed = setProp(obj, "Enabled", false) or changed
                if cls == "ParticleEmitter" or cls == "Trail" then
                    pcall(obj.Clear, obj)
                end
            end
        elseif LIGHT_CLASSES[cls] then
            if CONFIG.DisableLights and not (inBase and CONFIG.BaseKeepLights) then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif obj:IsA("PostEffect") then
            if CONFIG.DisablePostEffects then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif cls == "Clouds" then
            if CONFIG.DisableClouds then
                changed = setProp(obj, "Enabled", false) or changed
            end
        elseif obj:IsA("BasePart") and cls ~= "Terrain" then
            if CONFIG.DisableShadows then
                changed = setProp(obj, "CastShadow", false) or changed
            end
            if CONFIG.SmoothPlasticMaterials and not (inBase and CONFIG.BaseKeepMaterials) then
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
        checkPetEvidence(obj, obj.ClassName)
        local petKind, petRoot = petInfo(obj)
        if petKind == "conveyor" then
            -- Pet novo na esteira: some no MESMO frame em que aparece
            if not INTERACTION_CLASSES[obj.ClassName] and not isProtected(obj)
                and hideConveyorPetObject(obj, petRoot) then
                countChange(obj, "main")
            end
            return
        elseif petKind then
            if petRoot and conveyorHidden[petRoot] then
                releaseConveyorPet(petRoot)
            end
            return
        end
        if not getHeavyStructure(obj) or isProtected(obj) or inBaseZone(obj) then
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
            task.delay(0.5, checkJoint, obj)     -- alvo da solda definido depois
        end
        if not (enabled or potatoOn) then
            return
        end
        if enabled and (CONFIG.HideHeavyStructures or CONFIG.HideConveyorPets)
            and not INTERACTION_CLASSES[obj.ClassName]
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

        -- 7.8: o pet dono do prompt (esteira, base ou roubo)
        local _, petRoot = petInfo(prompt)
        if petRoot and not Players:GetPlayerFromCharacter(petRoot) then
            found[1] = petRoot
            return found
        end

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
                if entityCache[child] or carriedModels[child] or conveyorHidden[child] then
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
        if not CONFIG.ReleasePetOnPrompt then
            return
        end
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
        -- Restauração COMPLETA e marca como liberado (se ele sair do
        -- personagem soldado/na mão, continua protegido pelo CarryGrace).
        restorePetFully(container)
        if not Players:GetPlayerFromCharacter(container) then
            carriedModels[container] = os.clock()
        end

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

        -- Qualquer coisa que não é corpo chegando depois (pet montado aos
        -- poucos, streaming, decal/billboard/efeito novo): volta ao original
        -- na hora; o container inteiro (Tool/pet) é restaurado no próximo ciclo.
        table.insert(list, char.DescendantAdded:Connect(function(d)
            local top = d
            while top.Parent and top.Parent ~= char do
                top = top.Parent
            end
            if top.Parent ~= char then
                return
            end
            if top:IsA("Accessory") or top:IsA("Humanoid") or top:IsA("LuaSourceContainer") then
                return -- corpo/roupas/Animate: nunca mexe
            end
            if top:IsA("BasePart") and isBodyPart(top, char) then
                return
            end
            restoreOne(d)
            ensureOriginal(d)
            if d:IsA("BasePart") and not isBodyPart(d, char) then
                makeCarrySafePart(d, isLocal)
            end
            if (top:IsA("Tool") or top:IsA("Model")) and not pendingCarry[top] then
                pendingCarry[top] = true
                task.defer(function()
                    pendingCarry[top] = nil
                    if top.Parent == char then
                        makeContainerCarrySafe(top, char, isLocal)
                    end
                end)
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
                elseif isAttachedToCharacter(model) or nearCharacterOf(model) then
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
        table.clear(conveyorMembers)
        table.clear(conveyorHidden)
        table.clear(zoneCache)
        table.clear(petOriginal)
        table.clear(heldCache)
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
                    if obj.Parent and not isProtected(obj) and not petInfo(obj) and not inBaseZone(obj) then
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
    -- REAPLICAÇÃO NOS PETS DA ESTEIRA (7.7)
    -- Se o jogo re-mostrar um pet (fade de spawn, troca de visual), ele
    -- some de novo. Pet que virou pet de base volta ao original. Só
    -- percorre peças de pets já ocultos, com no máximo MaxSliceTime/frame.
    --========================================================
    task.spawn(function()
        while running do
            task.wait(CONFIG.ConveyorEnforceInterval)
            if enabled and not restoring and CONFIG.HideConveyorPets then
                local list = {}
                for obj in pairs(conveyorMembers) do
                    list[#list + 1] = obj
                end
                local start = os.clock()
                for _, obj in ipairs(list) do
                    if not enabled or not running then
                        break
                    end
                    if obj.Parent == nil then
                        conveyorMembers[obj] = nil
                    elseif not isProtected(obj) then
                        -- hideConveyorPetObject checa mão/solda/perto antes
                        local okInfo, kind, root = pcall(petInfo, obj)
                        if okInfo and kind == "conveyor" then
                            pcall(hideConveyorPetObject, obj, root)
                        elseif okInfo then
                            conveyorMembers[obj] = nil
                            if root and conveyorHidden[root] then
                                pcall(releaseConveyorPet, root)
                            else
                                pcall(restoreSubtree, obj)
                            end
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

    local function countHiddenConveyorPets()
        local n = 0
        for root in pairs(conveyorHidden) do
            if root.Parent and not carriedModels[root] then
                n += 1
            end
        end
        return n
    end
    local hiddenPetCount = 0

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
        Name = "YerdnaAntiLag78",
        ResetOnSpawn = false,
        DisplayOrder = 100,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui,
    })

    -- PAINEL PRINCIPAL
    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(300, 414),
        Position = UDim2.new(0.5, -150, 0.5, -207),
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
        Text = "v7.8 FPS EXTREMO  •  Steal a Brainrot",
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

    -- Botão KEY: apaga a key salva (pede confirmação com 2º clique)
    local keyResetButton = create("TextButton", {
        Name = "KeyReset",
        Size = UDim2.fromOffset(40, 28),
        Position = UDim2.new(1, -86, 0, 10),
        BackgroundColor3 = C.Card,
        Text = "KEY",
        TextColor3 = C.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = header,
    })
    corner(keyResetButton, 8)
    stroke(keyResetButton, C.Stroke, 1)
    addHover(keyResetButton)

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

    -- PLANO E TEMPO RESTANTE DA KEY
    local licenseLabel = create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.fromOffset(14, 206),
        BackgroundTransparency = 1,
        Text = "Plano: --",
        TextColor3 = C.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = main,
    })

    -- STATUS
    local statusLabel = create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.fromOffset(14, 230),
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
        Position = UDim2.fromOffset(14, 256),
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
        Position = UDim2.fromOffset(14, 310),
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
        Position = UDim2.fromOffset(14, 360),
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
            statusLabel.Text = string.format("● Extrema + Massinha • %d pets ocultos", hiddenPetCount)
            statusLabel.TextColor3 = C.Green
        elseif enabled then
            statusLabel.Text = string.format("● Extrema ATIVA • %d pets da esteira ocultos", hiddenPetCount)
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

    -- RESETAR KEY SALVA (pelo painel)
    local keyResetArmed = false
    keyResetButton.Activated:Connect(function()
        if not keyResetArmed then
            keyResetArmed = true
            keyResetButton.Text = "OK?"
            keyResetButton.TextColor3 = C.Yellow
            showMessage("● Clique de novo em OK? para apagar a key salva", C.Yellow, 3)
            task.delay(3, function()
                if keyResetArmed then
                    keyResetArmed = false
                    keyResetButton.Text = "KEY"
                    keyResetButton.TextColor3 = C.SubText
                end
            end)
            return
        end

        keyResetArmed = false
        keyResetButton.Text = "KEY"
        keyResetButton.TextColor3 = C.SubText
        if KeyStorage.clear() then
            showMessage("● Key salva apagada (será pedida na próxima execução)", C.SubText, 5)
        else
            showMessage("● Seu executor não salva arquivos", C.Yellow, 4)
        end
    end)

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
        purge(zoneCache)
        purge(conveyorMembers)
        purge(conveyorHidden)
        purge(petOriginal)
        purge(heldCache)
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
    -- LICENÇA: PLANO, TEMPO RESTANTE E BLOQUEIO
    --========================================================
    local lockedOut = false

    -- Desliga tudo (o Destroying do painel restaura o mapa em lotes),
    -- apaga a key salva e reabre a tela de key com o motivo.
    local function lockOut(reason)
        if lockedOut then
            return
        end
        lockedOut = true
        KeyStorage.clear()
        gui:Destroy()
        antiLagStarted = false
        if RunKeySystem then
            task.defer(RunKeySystem, reason)
        end
    end

    -- Retorna true se a licença acabou de expirar.
    local function refreshLicense()
        local name = planName(license.plan)
        if not license.expiresAt then
            licenseLabel.Text = "Plano: " .. name .. "  |  Sem expiração"
            licenseLabel.TextColor3 = C.Green
            return false
        end
        local left = license.expiresAt - nowUnix()
        if left <= 0 then
            return true
        end
        licenseLabel.Text = "Plano: " .. name .. "  |  Expira em: " .. formatRemaining(left)
        if left < 3600 then
            licenseLabel.TextColor3 = C.Red
        elseif left < 86400 then
            licenseLabel.TextColor3 = C.Yellow
        else
            licenseLabel.TextColor3 = C.Green
        end
        return false
    end

    -- Recheca a lista remota de tempos em tempos (revogação/remoção).
    if license.source == "remote" and KEY_CONFIG.RemoteKeysURL ~= "" then
        task.spawn(function()
            local interval = math.max(1, KEY_CONFIG.RemoteRecheckMinutes) * 60
            while running and not lockedOut do
                task.wait(interval)
                if not running or lockedOut then
                    break
                end
                local body = fetchRemoteList()
                -- Sem rede ou lista com defeito de formato: NÃO bloqueia
                -- (o prazo continua valendo); só bloqueia com lista válida.
                local list = body and parseRemoteKeys(body)
                if list then
                    local record = list.keys[license.key]
                    local ok, message = false, "Key removida da lista. Pegue uma nova."
                    if record then
                        ok, message = evaluateRecord(license.key, record, nowUnix(), getHwidCandidates(), "remote")
                    end
                    if not ok and running then
                        lockOut(message)
                        break
                    end
                end
            end
        end)
    end

    --========================================================
    -- MONITOR DE PING, MEMÓRIA E CONTADOR
    --========================================================
    task.spawn(function()
        while running do
            if refreshLicense() then
                lockOut("Sua key " .. planName(license.plan) .. " expirou. Pegue uma nova.")
                break
            end
            local ping = getPing()
            pingValue.Text = ping and (ping .. " ms") or "N/D"
            memValue.Text = string.format("%.0f MB", getMemoryMb())
            countValue.Text = tostring(optimizedCount)
            structureValue.Text = "MAPA " .. tostring(structureCount)
            hiddenPetCount = enabled and countHiddenConveyorPets() or 0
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
    print(" YERDNA ANTI LAG 7.8 FPS EXTREMO")
    print(" STEAL A BRAINROT EDITION")
    print(" KEY VALIDADA - ANTI-LAG INICIADO")
    print("====================================")
end

--========================================================
-- TELA DE KEY
--========================================================
-- reason (opcional): motivo do bloqueio, mostrado em vermelho
-- (ex.: key expirou). Com motivo, não tenta login automático.
RunKeySystem = function(reason)
    -- Fecha execuções anteriores (o Destroying delas restaura tudo)
    for _, name in ipairs({
        "YerdnaKeySystem", "YerdnaAntiLag60", "YerdnaAntiLag61",
        "YerdnaAntiLag62", "YerdnaAntiLag63", "YerdnaAntiLag70", "YerdnaAntiLag71", "YerdnaAntiLag72", "YerdnaAntiLag73", "YerdnaAntiLag74",
        "YerdnaAntiLag75", "YerdnaAntiLag75Free", "YerdnaAntiLag76", "YerdnaAntiLag77", "YerdnaAntiLag78",
    }) do
        local previous = KeyPlayerGui:FindFirstChild(name)
        if previous then
            previous:Destroy()
        end
    end

    local K = {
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

    local function make(className, props)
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

    local function round(parent, radius)
        make("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
    end

    local function outline(parent, color, thickness)
        return make("UIStroke", {
            Color = color,
            Thickness = thickness or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = parent,
        })
    end

    local function hover(button)
        button.MouseEnter:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0.15 }):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
        end)
    end

    local keyGui = make("ScreenGui", {
        Name = "YerdnaKeySystem",
        ResetOnSpawn = false,
        DisplayOrder = 101,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = KeyPlayerGui,
    })

    local window = make("Frame", {
        Size = UDim2.fromOffset(340, 340),
        Position = UDim2.new(0.5, -170, 0.5, -170),
        BackgroundColor3 = K.Bg,
        BorderSizePixel = 0,
        Active = true,
        Parent = keyGui,
    })
    round(window, 14)
    outline(window, K.Stroke, 1)

    -- Cabeçalho (área de arrastar)
    local header = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Active = true,
        Parent = window,
    })

    make("TextLabel", {
        Size = UDim2.new(1, -60, 0, 20),
        Position = UDim2.fromOffset(14, 9),
        BackgroundTransparency = 1,
        Text = "YERDNA ANTI-LAG",
        TextColor3 = K.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })

    make("TextLabel", {
        Size = UDim2.new(1, -60, 0, 14),
        Position = UDim2.fromOffset(14, 28),
        BackgroundTransparency = 1,
        Text = "Sistema de Key  •  v7.8",
        TextColor3 = K.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header,
    })

    local closeButton = make("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -40, 0, 10),
        BackgroundColor3 = K.Card,
        Text = "X",
        TextColor3 = K.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = header,
    })
    round(closeButton, 8)
    outline(closeButton, K.Stroke, 1)
    hover(closeButton)

    make("Frame", {
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.fromOffset(14, 48),
        BackgroundColor3 = K.Stroke,
        BorderSizePixel = 0,
        Parent = window,
    })

    make("TextLabel", {
        Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.fromOffset(14, 60),
        BackgroundTransparency = 1,
        Text = "Pegue sua key no link e cole abaixo.",
        TextColor3 = K.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = window,
    })

    -- Caixa da key
    local keyBox = make("TextBox", {
        Size = UDim2.new(1, -28, 0, 40),
        Position = UDim2.fromOffset(14, 84),
        BackgroundColor3 = K.Card,
        Text = "",
        PlaceholderText = "Cole sua key aqui...",
        PlaceholderColor3 = K.SubText,
        TextColor3 = K.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        ClearTextOnFocus = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = window,
    })
    round(keyBox, 10)
    local keyBoxStroke = outline(keyBox, K.Stroke, 1)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = keyBox,
    })

    keyBox.Focused:Connect(function()
        keyBoxStroke.Color = K.Accent
    end)

    -- HWID deste aparelho, sempre visível. É uma caixa de texto só-leitura:
    -- dá para selecionar e copiar à mão se o executor não tiver clipboard.
    local hwidInfo = make("TextBox", {
        Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.fromOffset(14, 128),
        BackgroundTransparency = 1,
        Text = "Seu HWID: lendo...",
        TextColor3 = K.SubText,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClearTextOnFocus = false,
        TextEditable = false,
        Parent = window,
    })

    -- Status
    -- Duas linhas com quebra: o motivo do erro aparece inteiro.
    local statusLabel = make("TextLabel", {
        Size = UDim2.new(1, -28, 0, 32),
        Position = UDim2.fromOffset(14, 148),
        BackgroundTransparency = 1,
        Text = "● Aguardando key",
        TextColor3 = K.SubText,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Parent = window,
    })

    -- Verificar
    local verifyButton = make("TextButton", {
        Size = UDim2.new(1, -28, 0, 42),
        Position = UDim2.fromOffset(14, 186),
        BackgroundColor3 = K.Accent,
        Text = "VERIFICAR KEY",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = window,
    })
    round(verifyButton, 10)
    hover(verifyButton)

    -- Copiar link / Resetar key salva
    local copyButton = make("TextButton", {
        Size = UDim2.new(0.5, -19, 0, 36),
        Position = UDim2.fromOffset(14, 240),
        BackgroundColor3 = K.Card,
        Text = "COPIAR LINK DA KEY",
        TextColor3 = K.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = window,
    })
    round(copyButton, 10)
    outline(copyButton, K.Stroke, 1)
    hover(copyButton)

    local resetButton = make("TextButton", {
        Size = UDim2.new(0.5, -19, 0, 36),
        Position = UDim2.new(0.5, 5, 0, 240),
        BackgroundColor3 = K.Card,
        Text = "RESETAR KEY SALVA",
        TextColor3 = K.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = window,
    })
    round(resetButton, 10)
    outline(resetButton, K.Stroke, 1)
    hover(resetButton)

    -- Copiar HWID (o cliente manda para o vendedor prender a key)
    local hwidButton = make("TextButton", {
        Size = UDim2.new(1, -28, 0, 36),
        Position = UDim2.fromOffset(14, 286),
        BackgroundColor3 = K.Card,
        Text = "COPIAR MEU HWID",
        TextColor3 = K.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = window,
    })
    round(hwidButton, 10)
    outline(hwidButton, K.Stroke, 1)
    hover(hwidButton)

    -- Arrastar (mouse + toque)
    local dragConnections = {}
    do
        local dragging, dragInput, dragType, startInputPos, startPos = false
        header.InputBegan:Connect(function(input)
            local t = input.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                dragging = true
                dragInput, dragType = input, t
                startInputPos, startPos = input.Position, window.Position
            end
        end)
        table.insert(dragConnections, UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end
            local isMouse = dragType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            local isTouch = dragType == Enum.UserInputType.Touch and input == dragInput
            if isMouse or isTouch then
                local delta = input.Position - startInputPos
                window.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end))
        table.insert(dragConnections, UserInputService.InputEnded:Connect(function(input)
            if dragging and (input == dragInput
                or (dragType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseButton1)) then
                dragging = false
            end
        end))
    end

    keyGui.Destroying:Connect(function()
        for _, conn in ipairs(dragConnections) do
            conn:Disconnect()
        end
    end)

    -- Lógica
    local busy = false
    local attemptToken = 0 -- cada validação tem um número; reset/nova tentativa invalida a anterior

    local function setStatus(text, color)
        statusLabel.Text = "● " .. text
        statusLabel.TextColor3 = color or K.SubText
    end

    -- HWID lido NA HORA (nunca do arquivo salvo)
    local function refreshHwidInfo()
        local hwid = getHwid()
        hwidInfo.Text = "Seu HWID: " .. (hwid or "não informado por este executor")
        return hwid
    end
    refreshHwidInfo()

    local function resetVerifyButton()
        verifyButton.Text = "VERIFICAR KEY"
        verifyButton.BackgroundColor3 = K.Accent
    end

    local function attempt(key, saved, isAutoLogin)
        if busy then
            return
        end
        busy = true
        attemptToken += 1
        local myToken = attemptToken
        refreshHwidInfo()
        verifyButton.Text = "VALIDANDO..."
        verifyButton.BackgroundColor3 = K.Card
        setStatus(isAutoLogin and "Validando key salva na lista atual..." or "Consultando a lista atual...", K.Yellow)

        task.spawn(function()
            -- Sempre consulta a lista remota de novo (URL nova a cada vez).
            local ok, message, shouldSave, networkFail, license = validateKey(key, saved)
            if not keyGui.Parent or myToken ~= attemptToken then
                return -- janela fechada ou key resetada durante a validação
            end

            if ok then
                if shouldSave then
                    KeyStorage.save(normalizeKey(key), license)
                end
                setStatus(message, K.Green)
                verifyButton.Text = "ACESSO LIBERADO!"
                verifyButton.BackgroundColor3 = K.Green
                keyBoxStroke.Color = K.Green

                task.wait(0.7)
                -- Só aqui o Anti-Lag começa a existir. Se ele der erro ao
                -- abrir, a tela de key mostra o motivo em vez de sumir.
                local okStart, startErr = pcall(StartAntiLag, license)
                if okStart then
                    keyGui:Destroy()
                    return
                end
                antiLagStarted = false
                warn("[Yerdna Anti-Lag] Erro ao abrir o painel:", startErr)
                setStatus("Key OK, mas o painel deu erro: " .. tostring(startErr), K.Red)
                verifyButton.Text = "TENTAR DE NOVO"
                verifyButton.BackgroundColor3 = K.Accent
                busy = false
                return
            end

            -- Falhou: mostra o MOTIVO REAL (inclusive no login automático).
            -- A key fica na caixa para tentar de novo depois que o
            -- vendedor corrigir a lista.
            if isAutoLogin and not networkFail then
                KeyStorage.clear() -- a key salva não passou na lista atual
                message = "Key salva recusada: " .. message
            end
            setStatus(message, K.Red)
            keyBoxStroke.Color = K.Red
            resetVerifyButton()
            busy = false
        end)
    end

    verifyButton.Activated:Connect(function()
        -- saved só serve de reserva se o banco de keys estiver fora do ar;
        -- a validação sempre tenta a lista remota primeiro.
        attempt(keyBox.Text, KeyStorage.load(), false)
    end)

    keyBox.FocusLost:Connect(function(enterPressed)
        keyBoxStroke.Color = K.Stroke
        if enterPressed then
            attempt(keyBox.Text, KeyStorage.load(), false)
        end
    end)

    copyButton.Activated:Connect(function()
        if copyToClipboard(KEY_CONFIG.KeyLink) then
            copyButton.Text = "LINK COPIADO!"
            copyButton.TextColor3 = K.Green
            setStatus("Link copiado! Cole no navegador.", K.Green)
        else
            -- Executor sem clipboard: mostra o link para copiar à mão
            keyBox.Text = KEY_CONFIG.KeyLink
            copyButton.Text = "LINK NA CAIXA"
            copyButton.TextColor3 = K.Yellow
            setStatus("Sem acesso ao clipboard: copie o link da caixa.", K.Yellow)
        end
        task.delay(2.5, function()
            if copyButton.Parent then
                copyButton.Text = "COPIAR LINK DA KEY"
                copyButton.TextColor3 = K.Text
            end
        end)
    end)

    -- Apaga o SaveFile e limpa o estado em memória NA HORA (cancela até
    -- uma validação em andamento). Não precisa reiniciar o jogo.
    resetButton.Activated:Connect(function()
        attemptToken += 1 -- resultado de validação em andamento será ignorado
        busy = false
        keyBox.Text = ""
        keyBoxStroke.Color = K.Stroke
        resetVerifyButton()
        refreshHwidInfo()

        if not KeyStorage.available() then
            setStatus("Seu executor não salva arquivos: nada salvo para apagar.", K.Yellow)
            return
        end
        KeyStorage.clear()
        if KeyStorage.load() == nil then
            setStatus("Key salva apagada. Cole uma key e clique em VERIFICAR KEY.", K.Green)
        else
            setStatus("Não foi possível apagar " .. KEY_CONFIG.SaveFile .. " (permissão do executor).", K.Red)
        end
    end)

    hwidButton.Activated:Connect(function()
        local hwid = refreshHwidInfo()
        if not hwid then
            setStatus("Este executor não informa HWID: peça uma key com HWID *.", K.Yellow)
            return
        end
        if copyToClipboard(hwid) then
            hwidButton.Text = "HWID COPIADO!"
            hwidButton.TextColor3 = K.Green
            setStatus("HWID copiado. Envie ao vendedor.", K.Green)
        else
            -- Não coloca na caixa da key (evita verificar o HWID como key):
            -- a linha "Seu HWID" é selecionável para copiar à mão.
            hwidButton.Text = "SEM CLIPBOARD"
            hwidButton.TextColor3 = K.Yellow
            setStatus("Sem clipboard: toque na linha \"Seu HWID\" e copie à mão.", K.Yellow)
        end
        task.delay(2.5, function()
            if hwidButton.Parent then
                hwidButton.Text = "COPIAR MEU HWID"
                hwidButton.TextColor3 = K.SubText
            end
        end)
    end)

    closeButton.Activated:Connect(function()
        keyGui:Destroy()
        print("[Yerdna Anti-Lag] Tela de key fechada. Nada foi executado.")
    end)

    -- Bloqueio (key expirou/revogada): mostra o motivo e pede key nova
    if reason then
        setStatus(reason, K.Red)
        keyBoxStroke.Color = K.Red
        return
    end

    -- Login automático com a key salva
    local saved = KeyStorage.load()
    if saved and saved.key ~= "" then
        keyBox.Text = saved.key
        attempt(saved.key, saved, true)
    elseif not KeyStorage.available() then
        setStatus("Seu executor não salva a key: será pedida sempre.", K.SubText)
    end
end

RunKeySystem()
