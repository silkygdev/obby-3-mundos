local RegrasSave = require("../obby/ServerScriptService/RegrasSave")

local function antigo()
	return {
		melhor = { Escalada = 12, Fisica = 3 },
		concluidos = { Escalada = true, Fisica = true },
		moedas = 500,
		itens = { SuperPulo = 2 },
	}
end

return {
	["save antigo recomeça a Escalada e mantém o resto"] = function(t)
		local novo = RegrasSave.converter(antigo())
		t.igual(novo.melhor.Escalada, nil)
		t.igual(novo.concluidos.Escalada, nil)
		t.igual(novo.melhor.Fisica, 3)
		t.igual(novo.concluidos.Fisica, true)
		t.igual(novo.moedas, 600, "SuperPulo antigo virou 100 moedas")
		t.igual(novo.itens.SuperPulo, nil)
		t.igual(novo.versaoEscalada, 2)
	end,
	["converter duas vezes dá o mesmo resultado"] = function(t)
		local uma = RegrasSave.converter(antigo())
		uma.melhor.Escalada = 5 -- jogou a subida nova depois da conversão
		local duas = RegrasSave.converter(uma)
		t.igual(duas.melhor.Escalada, 5)
		t.igual(duas.versaoEscalada, 2)
	end,
	["save novo não muda"] = function(t)
		local novo = RegrasSave.converter({ versaoEscalada = 2, melhor = { Escalada = 7 }, concluidos = { Escalada = true } })
		t.igual(novo.melhor.Escalada, 7)
		t.igual(novo.concluidos.Escalada, true)
	end,
	["save vazio funciona"] = function(t)
		local novo = RegrasSave.converter({})
		t.igual(novo.versaoEscalada, 2)
	end,
	["não altera a tabela de entrada"] = function(t)
		local entrada = antigo()
		RegrasSave.converter(entrada)
		t.igual(entrada.melhor.Escalada, 12)
		t.igual(entrada.concluidos.Escalada, true)
		t.igual(entrada.versaoEscalada, nil)
	end,
	["prêmio só no marco novo"] = function(t)
		local recorde, ganho = RegrasSave.premioDeMarco(3, 3, 50, false)
		t.igual(recorde, 3)
		t.igual(ganho, 0)
		recorde, ganho = RegrasSave.premioDeMarco(3, 4, 50, true)
		t.igual(recorde, 4)
		t.igual(ganho, 100)
		recorde, ganho = RegrasSave.premioDeMarco(5, nil, 50, false)
		t.igual(recorde, 5)
		t.igual(ganho, 0)
		recorde, ganho = RegrasSave.premioDeMarco(5, 2, 50, false)
		t.igual(recorde, 5, "recomeçar não baixa o recorde")
		t.igual(ganho, 0)
		recorde, ganho = RegrasSave.premioDeMarco(0, 1, 50, false)
		t.igual(recorde, 1)
		t.igual(ganho, 50)
	end,
	["empacotar guarda versão e recorde dentro de melhor"] = function(t)
		local pacote = RegrasSave.empacotar({
			melhor = { Escalada = 9 }, concluidos = {}, marcos = { Escalada = 4 }, moedas = 10, itens = {}, versaoEscalada = 2,
		})
		t.igual(pacote.melhor._versaoEscalada, 2)
		t.igual(pacote.melhor._marcosEscalada, 4)
		t.igual(pacote.marcos.Escalada, 4)
		t.igual(pacote.versaoEscalada, 2)
	end,
	["servidor antigo que apaga os campos novos não zera a subida nova"] = function(t)
		local pacote = RegrasSave.empacotar({
			melhor = { Escalada = 9 }, concluidos = { Escalada = true }, marcos = { Escalada = 4 }, moedas = 10, itens = {}, versaoEscalada = 2,
		})
		-- O código antigo salva só melhor, concluidos, moedas e itens.
		local regravado = { melhor = pacote.melhor, concluidos = pacote.concluidos, moedas = pacote.moedas, itens = pacote.itens }
		local novo = RegrasSave.converter(regravado)
		t.igual(novo.melhor.Escalada, 9, "progresso da subida nova")
		t.igual(novo.concluidos.Escalada, true)
		t.igual(novo.marcos.Escalada, 4, "recorde recuperado")
		t.igual(novo.versaoEscalada, 2)
		t.igual(novo.melhor._versaoEscalada, nil, "marcas internas saem de melhor")
		t.igual(novo.melhor._marcosEscalada, nil)
	end,
	["recorde nunca baixa ao juntar as duas cópias"] = function(t)
		local novo = RegrasSave.converter({
			versaoEscalada = 2, marcos = { Escalada = 6 }, melhor = { _versaoEscalada = 2, _marcosEscalada = 3 },
		})
		t.igual(novo.marcos.Escalada, 6)
	end,
	["itens antigos viram moedas uma vez só"] = function(t)
		local novo = RegrasSave.converter({ moedas = 500, itens = { SuperPulo = 2 } })
		t.igual(novo.moedas, 600)
		t.igual(next(novo.itens), nil, "sem itens antigos")
		t.igual(novo.versaoPoderes, 2)
		local denovo = RegrasSave.converter(novo)
		t.igual(denovo.moedas, 600, "não paga duas vezes")
	end,
	["servidor antigo que regrava só melhor não paga de novo"] = function(t)
		local d = RegrasSave.converter({ moedas = 500, itens = { SuperPulo = 2 } })
		local pacote = RegrasSave.empacotar(d)
		t.igual(pacote.melhor._versaoPoderes, 2)
		-- O código antigo salva itens antigos de novo e esquece versaoPoderes.
		local regravado = { melhor = pacote.melhor, concluidos = {}, moedas = pacote.moedas, itens = { Dobro = 1 } }
		local novo = RegrasSave.converter(regravado)
		t.igual(novo.versaoPoderes, 2)
		t.igual(novo.moedas, 600, "não converte de novo")
		t.igual(novo.melhor._versaoPoderes, nil)
	end,
}
