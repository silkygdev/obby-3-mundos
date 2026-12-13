-- RegrasSabotagem (ModuleScript em ServerScriptService)
-- As contas da sabotagem, sem nada do Roblox, para os testes rodarem no Lune.
-- O Poderes e a Loja usam estas regras.

local RegrasSabotagem = {}

local MARCA_EXTRA = 6 -- segundos que o jogador fica marcado depois do efeito
local MOEDAS_POR_USO = 40 -- compra de Robux que não achou o item escolhido

-- Preço cheio dos power-ups antigos, que viram moedas na troca.
local ANTIGOS = {
	Velocidade = 40,
	SuperPulo = 50,
	PuloDuplo = 60,
	QuedaLenta = 45,
	PassoFirme = 40,
	Escudo = 35,
	Dobro = 80,
	PularFase = 120,
}
RegrasSabotagem.ANTIGOS = ANTIGOS

-- Checkpoint de quem caiu marcado. Com trecho: o da plataforma onde caiu, se
-- for anterior. Sem trecho (vazio, lava): volta 1. Nunca sobe.
function RegrasSabotagem.checkpointDepoisDaQueda(atual, trechoPisado)
	if trechoPisado then
		return math.min(atual, trechoPisado)
	end
	return math.max(atual - 1, 0)
end

function RegrasSabotagem.marcadoAte(agora, duracaoEfeito)
	return agora + (duracaoEfeito or 0) + MARCA_EXTRA
end

-- alvo = { noHub, protegidoAte, escudo, auraAte }. O escudo é o último a ser
-- olhado: ele é o único que se gasta.
function RegrasSabotagem.podeSabotar(alvo, agora)
	if alvo.noHub then
		return false, "hub"
	elseif (alvo.protegidoAte or 0) > agora then
		return false, "protegido"
	elseif (alvo.auraAte or 0) > agora then
		return false, "aura"
	elseif alvo.escudo then
		return false, "escudo"
	end
	return true
end

function RegrasSabotagem.esperaAcabou(ultimoUso, espera, agora)
	return ultimoUso == nil or agora - ultimoUso >= espera
end

-- Devolve as moedas dos itens antigos e o que sobra (só itens novos).
function RegrasSabotagem.itensAntigosEmMoedas(itens)
	local moedas, restantes = 0, {}
	for id, quantos in pairs(itens or {}) do
		if ANTIGOS[id] then
			moedas += ANTIGOS[id] * quantos
		else
			restantes[id] = quantos
		end
	end
	return moedas, restantes
end

-- O que entregar quando o Roblox confirma um produto de Robux.
function RegrasSabotagem.entregaDeCompra(pedido, usos, itensRotacao)
	if pedido and itensRotacao[pedido] then
		return "item", pedido, usos
	end
	return "moedas", MOEDAS_POR_USO * usos
end

-- Compra de Robux: só entrega com o save do jogador carregado e salvável.
-- Senão o Roblox manda o recibo de novo depois. No Studio não há DataStore:
-- basta estar carregado, para dar para testar.
function RegrasSabotagem.respostaDoRecibo(estado)
	if estado.carregado and (estado.podeSalvar or estado.studio) then
		return "entregar"
	end
	return "esperar"
end

-- Moedas de checkpoint só para um índice além do maior já pago nesta volta
-- pelo mundo: quem é derrubado e refaz o caminho não ganha de novo.
function RegrasSabotagem.pagaCheckpoint(indice, pagoAte)
	return indice > (pagoAte or 0)
end

-- O candidato mais perto dentro do alcance e de um cone de `angulo` graus à
-- frente. Só usa .X/.Y/.Z, para funcionar com Vector3 e com tabelas.
function RegrasSabotagem.alvoMaisProximo(origem, frente, candidatos, alcance, angulo)
	local fx, fz = frente.X, frente.Z
	local tamanho = math.sqrt(fx * fx + fz * fz)
	if tamanho > 0 then
		fx, fz = fx / tamanho, fz / tamanho
	end
	local limite = math.cos(math.rad(angulo))
	local melhor, melhorDistancia = nil, math.huge
	for _, c in candidatos do
		local dx, dy, dz = c.pos.X - origem.X, c.pos.Y - origem.Y, c.pos.Z - origem.Z
		local distancia = math.sqrt(dx * dx + dy * dy + dz * dz)
		local plano = math.sqrt(dx * dx + dz * dz)
		local cosseno = plano > 0 and (dx * fx + dz * fz) / plano or 1
		if distancia <= alcance and cosseno >= limite and distancia < melhorDistancia then
			melhor, melhorDistancia = c.id, distancia
		end
	end
	return melhor
end

return RegrasSabotagem
