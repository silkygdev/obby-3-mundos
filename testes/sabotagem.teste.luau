local R = require("../obby/ServerScriptService/RegrasSabotagem")

local function v(x, y, z)
	return { X = x, Y = y, Z = z }
end

local ROTACAO = {
	Banana = { Preco = 40 },
	Congelar = { Preco = 60 },
	Inverter = { Preco = 50 },
	Tomate = { Preco = 30 },
	Peso = { Preco = 40 },
}

local function alvoComum()
	return { noHub = false, protegidoAte = 0, escudo = false, auraAte = 0 }
end

return {
	["queda numa plataforma de trecho anterior volta para esse trecho"] = function(t)
		t.igual(R.checkpointDepoisDaQueda(13, 9), 9)
	end,
	["queda numa plataforma à frente não sobe o checkpoint"] = function(t)
		t.igual(R.checkpointDepoisDaQueda(13, 15), 13)
	end,
	["queda no vazio volta 1, nunca abaixo de 0"] = function(t)
		t.igual(R.checkpointDepoisDaQueda(13, nil), 12)
		t.igual(R.checkpointDepoisDaQueda(0, nil), 0)
	end,
	["marcado dura o efeito mais 6 s"] = function(t)
		t.igual(R.marcadoAte(100, 5), 111)
	end,
	["não sabota no hub, protegido, com aura ou escudo"] = function(t)
		local a = alvoComum()
		a.noHub = true
		t.igual(select(2, R.podeSabotar(a, 50)), "hub")
		a = alvoComum()
		a.protegidoAte = 51
		t.igual(select(2, R.podeSabotar(a, 50)), "protegido")
		a = alvoComum()
		a.auraAte = 60
		t.igual(select(2, R.podeSabotar(a, 50)), "aura")
		a = alvoComum()
		a.escudo = true
		t.igual(select(2, R.podeSabotar(a, 50)), "escudo")
		t.igual(R.podeSabotar(alvoComum(), 50), true)
	end,
	["aura vem antes do escudo, para não gastar o escudo à toa"] = function(t)
		local a = alvoComum()
		a.auraAte = 60
		a.escudo = true
		t.igual(select(2, R.podeSabotar(a, 50)), "aura")
	end,
	["espera entre usos"] = function(t)
		t.igual(R.esperaAcabou(nil, 8, 0), true)
		t.igual(R.esperaAcabou(10, 8, 17), false)
		t.igual(R.esperaAcabou(10, 8, 18), true)
	end,
	["itens antigos viram moedas e os novos ficam"] = function(t)
		local moedas, restantes = R.itensAntigosEmMoedas({ SuperPulo = 2, Dobro = 1, Taco = 3 })
		t.igual(moedas, 180)
		t.igual(restantes.Taco, 3)
		t.igual(restantes.SuperPulo, nil)
		t.igual(restantes.Dobro, nil)
	end,
	["compra de Robux entrega o item pedido"] = function(t)
		local tipo, id, usos = R.entregaDeCompra("Tomate", 3, ROTACAO)
		t.igual(tipo, "item")
		t.igual(id, "Tomate")
		t.igual(usos, 3)
	end,
	["compra de Robux sem pedido válido vira moedas"] = function(t)
		local tipo, valor = R.entregaDeCompra(nil, 3, ROTACAO)
		t.igual(tipo, "moedas")
		t.igual(valor, 120)
		tipo, valor = R.entregaDeCompra("Aura", 1, ROTACAO)
		t.igual(tipo, "moedas")
		t.igual(valor, 40)
	end,
	["mira no mais perto à frente"] = function(t)
		local candidatos = {
			{ id = "longe", pos = v(0, 0, -20) },
			{ id = "perto", pos = v(1, 0, -5) },
			{ id = "atras", pos = v(0, 0, 2) },
			{ id = "fora", pos = v(0, 0, -50) },
		}
		t.igual(R.alvoMaisProximo(v(0, 0, 0), v(0, 0, -1), candidatos, 40, 60), "perto")
	end,
	["mira ignora quem está atrás ou longe demais"] = function(t)
		local candidatos = {
			{ id = "atras", pos = v(0, 0, 3) },
			{ id = "fora", pos = v(0, 0, -50) },
		}
		t.igual(R.alvoMaisProximo(v(0, 0, 0), v(0, 0, -1), candidatos, 40, 60), nil)
		t.igual(R.alvoMaisProximo(v(0, 0, 0), v(0, 0, -1), {}, 40, 60), nil)
	end,
	["recibo só é entregue com o save carregado e salvável"] = function(t)
		t.igual(R.respostaDoRecibo({ carregado = false, podeSalvar = false }), "esperar")
		t.igual(R.respostaDoRecibo({ carregado = true, podeSalvar = false }), "esperar")
		t.igual(R.respostaDoRecibo({ carregado = true, podeSalvar = true }), "entregar")
		t.igual(R.respostaDoRecibo({ carregado = true, podeSalvar = false, studio = true }), "entregar", "teste no Studio")
		t.igual(R.respostaDoRecibo({ carregado = false, podeSalvar = false, studio = true }), "esperar")
	end,
	["checkpoint refeito depois de sabotagem não paga de novo"] = function(t)
		t.igual(R.pagaCheckpoint(10, 9), true)
		t.igual(R.pagaCheckpoint(10, 13), false, "já tinha passado do 13")
		t.igual(R.pagaCheckpoint(14, 13), true)
	end,
}
