local Metas = require("../obby/ReplicatedStorage/MetasEscalada")

local function peca(x, z, topo, sx, sz, extra)
	local p = { tipo = "Plataforma", x = x, y = topo - 0.5, z = z, sx = sx or 4, sy = 1, sz = sz or 4, giro = 0, caminho = true }
	for k, v in extra or {} do
		p[k] = v
	end
	return p
end

return {
	["metros arredonda para baixo e nunca é negativo"] = function(t)
		t.igual(Metas.metros(357.15), 100)
		t.igual(Metas.metros(-5), 0)
	end,
	["constantes"] = function(t)
		t.perto(Metas.ALTURA_MARCO, 357.142857, 0.0001)
		t.igual(Metas.TOTAL_MARCOS, 10)
		t.igual(Metas.METROS_POR_STUD, 0.28)
	end,
	["faixa da altura vai de 1 a 10"] = function(t)
		t.igual(Metas.faixaDaAltura(0), 1)
		t.igual(Metas.faixaDaAltura(-20), 1)
		t.igual(Metas.faixaDaAltura(Metas.ALTURA_MARCO * 3 + 1), 4)
		t.igual(Metas.faixaDaAltura(99999), 10)
	end,
	["alcance do pulo padrão"] = function(t)
		t.perto(Metas.alcance(0), 8.67, 0.05)
		t.perto(Metas.alcance(5), 6.73, 0.05)
		t.igual(Metas.alcance(8), 0)
		t.perto(Metas.alcance(0, 9), 4.88, 0.05)
	end,
	["vão entre peças alinhadas e giradas"] = function(t)
		t.perto(Metas.vaoEntre(peca(0, 0, 0), peca(10, 0, 0)), 6, 1e-6)
		local a = peca(0, 0, 0)
		local b = peca(10, 0, 0)
		a.giro, b.giro = math.pi / 4, math.pi / 4
		t.perto(Metas.vaoEntre(a, b), 10 - 4 * math.sqrt(2), 1e-6)
	end,
	["salto plano respeita 90% do alcance"] = function(t)
		t.verdade(Metas.saltoValido(peca(0, 0, 0), peca(11.8, 0, 0)), "vão 7,8 deveria valer")
		t.verdade(not Metas.saltoValido(peca(0, 0, 0), peca(11.9, 0, 0)), "vão 7,9 não deveria valer")
	end,
	["vento contra encurta o salto"] = function(t)
		local origem = peca(0, 0, 0, 4, 4, { atributos = { Vento = 7 } })
		local ok, motivo = Metas.saltoValido(origem, peca(8.5, 0, 0))
		t.verdade(not ok, "vão 4,5 com vento 7 não deveria valer")
		t.verdade(type(motivo) == "string", "deveria explicar o motivo")
	end,
	["esteira contra encurta o salto"] = function(t)
		local origem = peca(0, 0, 0, 4, 4, { tags = { "Esteira" }, atributos = { Velocidade = 6 } })
		t.verdade(not Metas.saltoValido(origem, peca(11, 0, 0)), "vão 7 com esteira 6 não deveria valer")
	end,
	["trampolim alcança mais longe"] = function(t)
		local origem = peca(0, 0, 0, 4, 4, { tags = { "Trampolim" }, atributos = { Altura = 16 } })
		t.verdade(Metas.saltoValido(origem, peca(13, 0, 5)), "vão 9 subindo 5 com trampolim 16 deveria valer")
	end,
	["treliça precisa encostar"] = function(t)
		local trelica = peca(0, 0, 20, 2, 2)
		trelica.tipo = "Trelica"
		t.verdade(Metas.saltoValido(peca(3.4, 0, 0), trelica), "encostada deveria valer")
		t.verdade(not Metas.saltoValido(peca(5, 0, 0), trelica), "longe da treliça não deveria valer")
	end,
	["gelo precisa de pista para pegar velocidade"] = function(t)
		local curto = peca(0, 0, 0, 6, 6, { tags = { "Gelo" } })
		local longo = peca(0, 0, 0, 14, 6, { tags = { "Gelo" } })
		t.verdade(not Metas.saltoValido(curto, peca(8, 0, 0)), "gelo de 6 não deveria valer")
		t.verdade(Metas.saltoValido(longo, peca(12, 0, 0)), "gelo de 14 deveria valer")
	end,
	["sorteador é determinístico e respeita os limites"] = function(t)
		local a, b = Metas.sorteador(42), Metas.sorteador(42)
		for i = 1, 200 do
			local x, y = a(3, 7), b(3, 7)
			t.igual(x, y, "sequência " .. i)
			t.verdade(x >= 3 and x <= 7, "fora dos limites: " .. x)
		end
		t.verdade(Metas.sorteador(1)(0, 1) ~= Metas.sorteador(2)(0, 1), "sementes diferentes deveriam variar")
	end,
	["ponto perto da barra"] = function(t)
		t.verdade(Metas.pertoDaBarra(5, 0, 0, 12, 2), "na barra")
		t.verdade(not Metas.pertoDaBarra(0, 5, 0, 12, 2), "ao lado da barra")
		t.verdade(Metas.pertoDaBarra(0, 5, math.pi / 2, 12, 2), "barra girada")
		t.verdade(not Metas.pertoDaBarra(9, 0, 0, 12, 2), "passou da ponta")
		t.verdade(Metas.pertoDaBarra(-7.5, 0, 0, 12, 2), "na ponta, com tolerância")
	end,
	["ângulo da barra pelo relógio"] = function(t)
		t.perto(Metas.anguloBarra(1, 90, 0), math.pi / 2, 1e-9)
		t.perto(Metas.anguloBarra(0, 90, 45), math.pi / 4, 1e-9)
		t.perto(Metas.anguloBarra(5, 90, 0), math.pi / 2, 1e-9, "dá a volta")
	end,
}
