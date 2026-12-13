-- Catalogo (ModuleScript em ReplicatedStorage)
-- Preços, ofertas da vez e esperas. O servidor e o cliente usam as
-- mesmas contas, então a vitrine sempre mostra o preço que será cobrado.

local Config = require(script.Parent:WaitForChild("Config"))
local loja = Config.Loja

local Catalogo = {}

local porId = {}
for _, item in ipairs(loja.Itens) do
	porId[item.Id] = item
end

function Catalogo.item(id)
	return porId[id]
end

-- Número da rotação atual. Vem do relógio do servidor: é igual para todos.
function Catalogo.rotacao()
	return math.floor(workspace:GetServerTimeNow() / (loja.RotacaoHoras * 3600))
end

function Catalogo.segundosParaTrocar()
	local periodo = loja.RotacaoHoras * 3600
	return math.ceil(periodo - workspace:GetServerTimeNow() % periodo)
end

-- Itens de cada tipo (Fixo, Rotacao, Sempre), na ordem do Config.
local porTipo = {}
for _, item in ipairs(loja.Itens) do
	porTipo[item.Tipo] = porTipo[item.Tipo] or {}
	table.insert(porTipo[item.Tipo], item)
end

function Catalogo.doTipo(tipo)
	return porTipo[tipo] or {}
end

-- Lista de { Item, Desconto }, só com itens de rotação. Cada rotação pega os
-- próximos da fila: nada se repete em seguida e todos passam pela vitrine.
function Catalogo.ofertas()
	local rotacao = Catalogo.rotacao()
	local sorteio = Random.new(rotacao)
	local fila = Catalogo.doTipo("Rotacao")
	local total = #fila
	local quantidade = math.min(loja.OfertasPorVez, total)
	local ofertas = {}
	for i = 1, quantidade do
		ofertas[i] = {
			Item = fila[(rotacao * quantidade + i - 1) % total + 1],
			Desconto = loja.Descontos[sorteio:NextInteger(1, #loja.Descontos)],
		}
	end
	return ofertas
end

-- Preço em moedas agora e o desconto em % (0 = sem desconto). Fixos não têm
-- preço em moedas: devolve nil.
function Catalogo.preco(id)
	local item = porId[id]
	if not item or not item.Preco then
		return nil, 0
	end
	for _, oferta in ipairs(Catalogo.ofertas()) do
		if oferta.Item == item then
			return math.floor(item.Preco * (100 - oferta.Desconto) / 100 + 0.5), oferta.Desconto
		end
	end
	return item.Preco, 0
end

-- Se dá para comprar agora: fixos e "sempre" sim; rotação só na vitrine.
function Catalogo.aVenda(id)
	local item = porId[id]
	if not item then
		return false
	elseif item.Tipo ~= "Rotacao" then
		return true
	end
	for _, oferta in ipairs(Catalogo.ofertas()) do
		if oferta.Item == item then
			return true
		end
	end
	return false
end

-- Segundos que faltam até a hora guardada num atributo do jogador (por
-- exemplo "Espera_Taco" ou "MarcadoAte"). 0 = já passou.
function Catalogo.faltam(player, atributo)
	local fim = player:GetAttribute(atributo) or 0
	return math.max(fim - workspace:GetServerTimeNow(), 0)
end

return Catalogo
