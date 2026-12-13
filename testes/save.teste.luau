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
		t.igual(novo.moedas, 500)
		t.igual(novo.itens.SuperPulo, 2)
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
}
