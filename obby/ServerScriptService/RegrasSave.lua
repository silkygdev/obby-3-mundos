-- RegrasSave (ModuleScript em ServerScriptService)
-- Regras do salvamento que não dependem do Roblox, para os testes
-- (lune run testes/rodar) conferirem.

-- No Roblox vem do script; no Lune (testes), do caminho do arquivo.
local RegrasSabotagem = require(script and script.Parent:WaitForChild("RegrasSabotagem") or "./RegrasSabotagem")

local RegrasSave = {}

-- A Escalada de 1 km substituiu a espiral antiga. Por decisão do dono do jogo,
-- quem tinha progresso na antiga recomeça do vale: os checkpoints antigos não
-- existem mais. Moedas, power-ups e os outros mundos não mudam.
local VERSAO_ESCALADA = 2

local function copiar(tabela)
	local copia = {}
	for chave, valor in pairs(tabela) do
		copia[chave] = type(valor) == "table" and copiar(valor) or valor
	end
	return copia
end

-- Servidores que ainda rodam a versão antiga do jogo salvam só melhor,
-- concluidos, moedas e itens. Por isso a versão e o recorde também vão dentro
-- de `melhor` (que o código antigo regrava inteiro), com nomes que não são
-- de mundo nenhum.
local VERSAO_EM_MELHOR = "_versaoEscalada"
local MARCOS_EM_MELHOR = "_marcosEscalada"
local PODERES_EM_MELHOR = "_versaoPoderes"

-- Os power-ups de ajuda viraram de sabotagem: quem tinha os antigos recebe o
-- preço cheio deles em moedas, uma vez só.
local VERSAO_PODERES = 2

function RegrasSave.converter(salvo)
	local novo = copiar(salvo)
	local melhor = novo.melhor or {}
	local versaoGuardada = melhor[VERSAO_EM_MELHOR]
	local marcosGuardados = melhor[MARCOS_EM_MELHOR]
	local poderesGuardados = melhor[PODERES_EM_MELHOR]
	melhor[VERSAO_EM_MELHOR] = nil
	melhor[MARCOS_EM_MELHOR] = nil
	melhor[PODERES_EM_MELHOR] = nil
	novo.versaoEscalada = math.max(novo.versaoEscalada or 1, versaoGuardada or 1)
	if marcosGuardados then
		novo.marcos = novo.marcos or {}
		novo.marcos.Escalada = math.max(novo.marcos.Escalada or 0, marcosGuardados)
	end
	if novo.versaoEscalada < VERSAO_ESCALADA then
		if novo.melhor then
			novo.melhor.Escalada = nil
		end
		if novo.concluidos then
			novo.concluidos.Escalada = nil
		end
		novo.versaoEscalada = VERSAO_ESCALADA
	end
	novo.versaoPoderes = math.max(novo.versaoPoderes or 1, poderesGuardados or 1)
	if novo.versaoPoderes < VERSAO_PODERES then
		local moedas, restantes = RegrasSabotagem.itensAntigosEmMoedas(novo.itens)
		if moedas > 0 then
			novo.moedas = (novo.moedas or 0) + moedas
		end
		novo.itens = restantes
		novo.versaoPoderes = VERSAO_PODERES
	end
	return novo
end

-- O que vai para o DataStore, com as cópias de segurança dentro de `melhor`.
function RegrasSave.empacotar(d)
	local melhor = copiar(d.melhor or {})
	melhor[VERSAO_EM_MELHOR] = d.versaoEscalada
	melhor[MARCOS_EM_MELHOR] = d.marcos and d.marcos.Escalada
	melhor[PODERES_EM_MELHOR] = d.versaoPoderes
	return {
		melhor = melhor,
		concluidos = d.concluidos,
		marcos = d.marcos,
		moedas = d.moedas,
		itens = d.itens,
		versaoEscalada = d.versaoEscalada,
		versaoPoderes = d.versaoPoderes,
	}
end

-- Recorde de marcos e moedas ao chegar a um checkpoint. `marco` é nil quando o
-- checkpoint não é a linha de um marco. O recorde nunca diminui, e cada marco
-- só dá moedas na primeira vez.
function RegrasSave.premioDeMarco(recorde, marco, porMarco, dobro)
	if not marco or marco <= recorde then
		return recorde, 0
	end
	return marco, porMarco * (dobro and 2 or 1)
end

return RegrasSave
