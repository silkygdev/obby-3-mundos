-- RegrasSave (ModuleScript em ServerScriptService)
-- Regras do salvamento que não dependem do Roblox, para os testes
-- (lune run testes/rodar) conferirem.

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

function RegrasSave.converter(salvo)
	local novo = copiar(salvo)
	if (novo.versaoEscalada or 1) < VERSAO_ESCALADA then
		if novo.melhor then
			novo.melhor.Escalada = nil
		end
		if novo.concluidos then
			novo.concluidos.Escalada = nil
		end
		novo.versaoEscalada = VERSAO_ESCALADA
	end
	return novo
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
