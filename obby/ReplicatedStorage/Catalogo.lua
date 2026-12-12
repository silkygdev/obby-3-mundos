-- Catalogo (ModuleScript em ReplicatedStorage)
-- Preços, ofertas da vez e efeitos ativos. O servidor e o cliente usam as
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

-- Lista de { Item, Desconto }. Cada rotação pega os próximos itens da fila:
-- nada se repete em seguida e todos passam pela promoção.
function Catalogo.ofertas()
	local rotacao = Catalogo.rotacao()
	local sorteio = Random.new(rotacao)
	local total = #loja.Itens
	local quantidade = math.min(loja.OfertasPorVez, total)
	local ofertas = {}
	for i = 1, quantidade do
		ofertas[i] = {
			Item = loja.Itens[(rotacao * quantidade + i - 1) % total + 1],
			Desconto = loja.Descontos[sorteio:NextInteger(1, #loja.Descontos)],
		}
	end
	return ofertas
end

-- Devolve o preço de agora e o desconto em % (0 = fora da promoção).
function Catalogo.preco(id)
	local item = porId[id]
	for _, oferta in ipairs(Catalogo.ofertas()) do
		if oferta.Item == item then
			return math.floor(item.Preco * (100 - oferta.Desconto) / 100 + 0.5), oferta.Desconto
		end
	end
	return item.Preco, 0
end

-- Segundos que faltam para o efeito acabar. 0 = inativo.
function Catalogo.restante(player, id)
	local fim = player:GetAttribute("Efeito_" .. id) or 0
	return math.max(fim - workspace:GetServerTimeNow(), 0)
end

function Catalogo.ativo(player, id)
	return Catalogo.restante(player, id) > 0
end

return Catalogo
