-- TrechosEscalada (ModuleScript em ServerScriptService)
-- Desenha a subida de 1 km como uma lista de peças em números, sem criar nada
-- no jogo: o Fase_Escalada transforma a lista em Parts. Assim os testes
-- (lune run testes/rodar) conferem que todo salto é possível.
--
-- Coordenadas relativas à origem da Escalada. Cada peça:
--   { tipo, mecanica, x, y, z, sx, sy, sz, giro, caminho?, tags?, atributos? }
-- y é o centro. O giro deixa o eixo Z da peça ao longo do caminho, com a
-- frente (LookVector) apontando para onde o jogador vai: sz é o comprimento
-- e sx a largura.

local Trechos = {}

local ESPESSURA = 1.5
local RAIO_IDEAL = 60 -- o caminho tende a voltar para esta distância do eixo
local RAIO_MINIMO = 30
local VAO_MINIMO = 1.5
local PECAS_POR_TRECHO = { 4, 7 }

local function rad(graus)
	return graus * math.pi / 180
end

local function topo(p)
	return p.y + p.sy / 2
end

-- Mecânicas de cada trecho. Cada uma diz como são as peças do caminho e o que
-- vai em volta delas. `n` é a posição da peça dentro do trecho (1, 2, ...).
--   comprimento, largura: tamanho da peça (largura mínima = Plataforma)
--   desvio(n): graus para os lados em relação ao rumo do trecho
--   reto: o trecho inteiro segue o mesmo rumo
--   subida: subida maior que a normal (treliça, trampolim)
local MECANICAS = {}

MECANICAS.Escada = {
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = m.Plataforma, largura = m.Plataforma }
	end,
}

MECANICAS.Zigue = {
	desvio = function(n)
		return (math.floor((n - 1) / 3) % 2 == 0) and 35 or -35
	end,
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = m.Plataforma, largura = m.Plataforma }
	end,
}

MECANICAS.Tronco = {
	peca = function(m, n)
		return { tipo = "Tronco", comprimento = 10, largura = m.Plataforma }
	end,
}

-- Bordas presas em paredes dos dois lados: o caminho vai de um lado ao outro.
MECANICAS.Bordas = {
	reto = true,
	desvio = function(n)
		-- A primeira sai reta, para não voltar por cima da peça anterior.
		if n == 1 then
			return 0
		end
		return n % 2 == 0 and 60 or -60
	end,
	peca = function(m, n)
		return { tipo = "Borda", comprimento = m.Plataforma, largura = m.Plataforma, parede = true }
	end,
}

MECANICAS.Lava = {
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = m.Plataforma + 1, largura = m.Plataforma + 2, lava = n % 2 == 1 }
	end,
}

MECANICAS.Cai = {
	peca = function(m, n)
		return {
			tipo = "Degrau",
			comprimento = m.Plataforma,
			largura = m.Plataforma,
			tags = { "Cai" },
			atributos = { Atraso = math.max(0.35, 0.8 / m.Velocidade), Volta = 3 },
		}
	end,
}

-- Plataforma larga com uma barra girando baixa: pule a barra.
MECANICAS.Barra = {
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = 12, largura = 12, barra = true }
	end,
}

MECANICAS.Porta = {
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = 12, largura = m.Plataforma, porta = true }
	end,
}

MECANICAS.Gelo = {
	reto = true,
	peca = function(m, n)
		return { tipo = "Gelo", comprimento = 14, largura = m.Plataforma, tags = { "Gelo" } }
	end,
}

MECANICAS.Viga = {
	peca = function(m, n)
		return { tipo = "Viga", comprimento = 12, largura = 1.5 }
	end,
}

MECANICAS.Vento = {
	reto = true,
	vento = true,
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = m.Plataforma + 2, largura = m.Plataforma }
	end,
}

MECANICAS.Trampolim = {
	peca = function(m, n)
		if n % 2 == 1 then
			return {
				tipo = "Trampolim",
				comprimento = m.Plataforma,
				largura = m.Plataforma,
				tags = { "Trampolim" },
				atributos = { Altura = m.Trampolim or 14 },
			}
		end
		return { tipo = "Degrau", comprimento = m.Plataforma, largura = m.Plataforma }
	end,
	-- Depois de um trampolim o próximo pouso pode ficar bem mais alto.
	subidaDepois = function(m, anterior)
		if anterior.tipo == "Trampolim" then
			return (m.Trampolim or 14) * 0.6
		end
		return nil
	end,
}

MECANICAS.Flutua = {
	peca = function(m, n, sortear)
		return {
			tipo = "Nuvem",
			comprimento = m.Plataforma,
			largura = m.Plataforma,
			tags = { "Flutua" },
			atributos = { Altura = 1.5, Periodo = 4 / m.Velocidade, Fase = sortear(0, 1) },
		}
	end,
}

MECANICAS.Some = {
	peca = function(m, n)
		return {
			tipo = "Nuvem",
			comprimento = m.Plataforma,
			largura = m.Plataforma,
			tags = { "Ciclo" },
			atributos = { Periodo = 4 / m.Velocidade, Ligada = 0.6, Fase = (n % 3) / 3 },
		}
	end,
}

MECANICAS.Invisivel = {
	peca = function(m, n)
		return {
			tipo = "Cristal",
			comprimento = m.Plataforma,
			largura = m.Plataforma,
			tags = { "Invisivel" },
			atributos = { Distancia = 14 },
		}
	end,
}

MECANICAS.Esteira = {
	reto = true,
	peca = function(m, n)
		return {
			tipo = "Esteira",
			comprimento = 10,
			largura = m.Plataforma,
			tags = { "Esteira" },
			atributos = { Velocidade = m.Esteira or 5 },
		}
	end,
}

-- A treliça é tratada à parte: sobe reto e sai para uma plataforma no alto.
MECANICAS.Trelica = {
	trelica = true,
	peca = function(m, n)
		return { tipo = "Degrau", comprimento = m.Plataforma, largura = m.Plataforma }
	end,
}

-- Ponto dentro de uma caixa girada em volta de Y.
local function dentro(zona, p)
	local c, s = math.cos(zona.giro), math.sin(zona.giro)
	local dx, dz = p.x - zona.x, p.z - zona.z
	local lx = dx * c - dz * s
	local lz = dx * s + dz * c
	return math.abs(lx) <= zona.sx / 2 and math.abs(lz) <= zona.sz / 2
		and math.abs(topo(p) - zona.y) <= zona.sy / 2
end

-- Os retângulos das duas peças, vistos de cima, se cruzam (com uma margem)?
local function cantos(p, margem)
	local c, s = math.cos(p.giro), math.sin(p.giro)
	local hx, hz = p.sx / 2 + margem, p.sz / 2 + margem
	local lista = {}
	for _, sinal in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
		local a, b = hx * sinal[1], hz * sinal[2]
		table.insert(lista, { p.x + c * a + s * b, p.z - s * a + c * b })
	end
	return lista, { { c, -s }, { s, c } }
end

local function sobrepoe(a, b, margem)
	local ca, ea = cantos(a, margem)
	local cb, eb = cantos(b, margem)
	for _, eixos in { ea, eb } do
		for _, e in eixos do
			local minA, maxA, minB, maxB = math.huge, -math.huge, math.huge, -math.huge
			for _, v in ca do
				local d = v[1] * e[1] + v[2] * e[2]
				minA, maxA = math.min(minA, d), math.max(maxA, d)
			end
			for _, v in cb do
				local d = v[1] * e[1] + v[2] * e[2]
				minB, maxB = math.min(minB, d), math.max(maxB, d)
			end
			if maxA < minB or maxB < minA then
				return false
			end
		end
	end
	return true
end

-- Espaço para a cabeça: uma peça não pode ficar logo acima ou abaixo de outra.
local ALTURA_LIVRE = 10

-- MONTAGEM --------------------------------------------------------------------

local function criarGerador(cfg, Metas, sortear)
	local G = {}
	local pecas -- lista do marco atual
	local anterior -- última peça do caminho
	local zonas = {}
	local recentes = {} -- últimas peças do caminho, para não empilhar umas sobre as outras

	local function adicionar(p)
		table.insert(pecas, p)
		return p
	end

	-- Peça com o eixo Z ao longo do rumo θ (frente para onde se anda).
	local function novaPeca(dados, x, z, topoY, theta)
		return {
			tipo = dados.tipo,
			mecanica = dados.mecanica,
			x = x,
			y = topoY - (dados.altura or ESPESSURA) / 2,
			z = z,
			sx = dados.largura,
			sy = dados.altura or ESPESSURA,
			sz = dados.comprimento,
			giro = -theta - math.pi / 2,
			caminho = dados.caminho ~= false,
			tags = dados.tags and table.clone(dados.tags) or nil,
			atributos = dados.atributos and table.clone(dados.atributos) or nil,
		}
	end

	-- Rumo que segue a volta da montanha e corrige a distância do eixo.
	local function rumoDaVolta(x, z)
		local raio = math.sqrt(x * x + z * z)
		local angulo = math.atan2(z, x)
		local tangente = angulo + math.pi / 2 -- sentido anti-horário
		local correcao = math.clamp((raio - RAIO_IDEAL) / 25, -1, 1) * rad(45)
		return tangente + correcao
	end

	-- Põe uma peça depois da anterior, no rumo θ, com o vão pedido. Diminui o
	-- vão até o salto ficar possível.
	function G.colocar(dados, theta, vao, subida)
		-- No gelo o jogador só ganha velocidade em linha reta: sai quase pela frente.
		if anterior.tags and table.find(anterior.tags, "Gelo") then
			local frente = -anterior.giro - math.pi / 2
			local diferenca = (theta - frente + math.pi) % (2 * math.pi) - math.pi
			theta = frente + math.clamp(diferenca, -rad(20), rad(20))
		end
		local alvoTopo = topo(anterior) + subida
		local dx, dz = math.cos(theta), math.sin(theta)
		local tentativa = vao
		local voltas = 0
		while true do
			local p = novaPeca(dados, 0, 0, alvoTopo, theta)
			-- O vão depende só da direção: mede com distância 100 e corrige.
			p.x, p.z = anterior.x + dx * 100, anterior.z + dz * 100
			local excesso = Metas.vaoEntre(anterior, p) - tentativa
			p.x, p.z = p.x - dx * excesso, p.z - dz * excesso
			for _, zona in zonas do
				if G.dentro(zona, p) then
					p.atributos = p.atributos or {}
					p.atributos.Vento = p.atributos.Vento or zona.atributos.Vento
				end
			end
			local livre = true
			if p.tipo ~= "Trelica" then
				for i = 1, #recentes - 1 do -- a última é a anterior, vizinha de propósito
					local outra = recentes[i]
					if outra.tipo ~= "Trelica" and math.abs(topo(outra) - topo(p)) < ALTURA_LIVRE and sobrepoe(outra, p, 1) then
						livre = false
						break
					end
				end
			end
			if not livre then
				-- Gira o rumo para longe e tenta de novo, com o vão original.
				voltas += 1
				theta += rad(25) * (voltas % 2 == 1 and voltas or -voltas)
				dx, dz = math.cos(theta), math.sin(theta)
				tentativa = vao
				if voltas > 14 then
					error("TrechosEscalada: sem lugar livre para a próxima peça")
				end
			elseif Metas.saltoValido(anterior, p) then
				anterior = adicionar(p)
				table.insert(recentes, p)
				if #recentes > 12 then
					table.remove(recentes, 1)
				end
				return p
			else
				tentativa *= 0.85
			end
			if tentativa < 0.3 then
				error(string.format("TrechosEscalada: salto impossível depois de %s (subida %.2f)", tostring(anterior.tipo), subida))
			end
		end
	end

	function G.inicio(base)
		anterior = base
		recentes = { base }
	end

	function G.ultima()
		return anterior
	end

	function G.usarLista(lista)
		pecas = lista
	end

	function G.enfeitesDa(p, dados, m)
		local theta = -p.giro - math.pi / 2
		local fx, fz = math.cos(theta), math.sin(theta) -- frente
		local lx, lz = -fz, fx -- lado esquerdo
		local t = topo(p)
		if dados.lava then
			-- Lava no lado de fora da montanha: pouse do lado de dentro.
			local fora = (p.x * lx + p.z * lz) > 0 and 1 or -1
			local largura = p.sx / 2 - 0.3
			adicionar({
				tipo = "Lava", mecanica = "Lava",
				x = p.x + lx * fora * (p.sx / 4 + 0.15), y = t + 0.3, z = p.z + lz * fora * (p.sx / 4 + 0.15),
				sx = largura, sy = 0.6, sz = p.sz - 0.4, giro = p.giro, tags = { "Kill" },
			})
		end
		if dados.barra then
			adicionar({
				tipo = "Barra", mecanica = "Barra",
				x = p.x, y = t + 1.6, z = p.z, sx = 11, sy = 0.8, sz = 0.8, giro = p.giro,
				tags = { "PerigoMovel" },
				atributos = { Velocidade = 90 * m.Velocidade, Fase = sortear(0, 360), Comprimento = 11 },
			})
		end
		if dados.porta then
			adicionar({
				tipo = "Porta", mecanica = "Porta",
				x = p.x, y = t + 4.5, z = p.z, sx = p.sx, sy = 9, sz = 1, giro = p.giro,
				tags = { "Ciclo" },
				atributos = { Periodo = 4 / m.Velocidade, Ligada = 0.5, Fase = sortear(0, 1) },
			})
		end
		if dados.parede then
			-- Parede do lado para onde a borda se afastou do meio do corredor.
			local lado = dados.lado or 1
			adicionar({
				tipo = "Parede", mecanica = "Bordas",
				x = p.x + lx * lado * (p.sx / 2 + 1), y = t + 3, z = p.z + lz * lado * (p.sx / 2 + 1),
				sx = 2, sy = 16, sz = p.sz + 2, giro = p.giro,
			})
		end
	end

	-- Uma zona de vento que cobre as peças do trecho, numa caixa alinhada ao rumo.
	function G.zonaDeVento(lista, theta, forca)
		local primeira, ultima = lista[1], lista[#lista]
		local dx, dz = ultima.x - primeira.x, ultima.z - primeira.z
		local comprimento = math.sqrt(dx * dx + dz * dz) + primeira.sz / 2 + ultima.sz / 2 + 1
		local largura = 0
		for _, p in lista do
			largura = math.max(largura, p.sx)
		end
		local baixo, alto = topo(primeira) - 1, topo(ultima) + 12
		local zona = {
			tipo = "Zona", mecanica = "Vento",
			x = (primeira.x + ultima.x) / 2, y = (baixo + alto) / 2, z = (primeira.z + ultima.z) / 2,
			sx = largura + 4, sy = alto - baixo, sz = comprimento, giro = -theta - math.pi / 2,
			tags = { "ZonaFisica" }, atributos = { Vento = forca },
		}
		table.insert(zonas, zona)
		return adicionar(zona)
	end

	function G.zonas()
		return zonas
	end

	G.rumoDaVolta = rumoDaVolta
	G.dentro = dentro
	return G
end

function Trechos.gerar(cfg, Metas, semente)
	local sortear = Metas.sorteador(semente or cfg.Semente)
	local G = criarGerador(cfg, Metas, sortear)
	local subida = { base = {}, marcos = {} }

	-- Checkpoint 0, no vale, com o topo na altura 0.
	local zero = {
		tipo = "Checkpoint", x = RAIO_IDEAL, y = -ESPESSURA / 2, z = 0,
		sx = 16, sy = ESPESSURA, sz = 16, giro = -math.pi, caminho = true,
	}
	table.insert(subida.base, zero)
	G.inicio(zero)

	for m, marco in cfg.Marcos do
		local lista = {}
		local checkpoints = {}
		G.usarLista(lista)
		local base = (m - 1) * Metas.ALTURA_MARCO
		local qualMecanica = 0

		for s = 1, marco.Checkpoints do
			local alvo = base + s * Metas.ALTURA_MARCO / marco.Checkpoints
			local ultimoCheckpoint = s == marco.Checkpoints

			while alvo - topo(G.ultima()) > marco.SubidaMaxima do
				qualMecanica = qualMecanica % #marco.Mecanicas + 1
				local nome = marco.Mecanicas[qualMecanica]
				local mec = MECANICAS[nome]
				local quantas = math.floor(sortear(PECAS_POR_TRECHO[1], PECAS_POR_TRECHO[2] + 0.999))
				local anterior = G.ultima()
				local rumoTrecho = G.rumoDaVolta(anterior.x, anterior.z)
				if mec.reto then
					-- Trecho reto corta a volta por dentro, para não se afastar do eixo.
					rumoTrecho += rad(25)
				end
				local doTrecho = {}

				if mec.trelica and alvo - topo(anterior) > 14 + marco.SubidaMaxima then
					-- Treliça encostada na peça anterior, subindo de 12 a 24.
					local altura = math.min(24, math.max(12, alvo - topo(anterior) - marco.SubidaMaxima))
					-- A TrussPart do Roblox só aceita tamanhos pares: altura + 1 par.
					altura = math.floor(sortear(12, altura) / 2) * 2 + 1
					local trelica = G.colocar({
						tipo = "Trelica", mecanica = "Trelica", comprimento = 2, largura = 2,
						altura = altura + 1,
					}, rumoTrecho, 0.2, altura)
					trelica.caminho = true
					G.colocar({
						tipo = "Degrau", mecanica = "Trelica", comprimento = marco.Plataforma, largura = marco.Plataforma,
					}, rumoTrecho, 0.2, 0)
				else
					for n = 1, quantas do
						local restante = alvo - topo(G.ultima())
						if restante <= marco.SubidaMaxima then
							break
						end
						local dados = (mec.trelica and MECANICAS.Escada or mec).peca(marco, n, sortear)
						dados.mecanica = nome
						local theta
						if mec.reto then
							theta = rumoTrecho
						else
							theta = G.rumoDaVolta(G.ultima().x, G.ultima().z)
						end
						local desvio = mec.desvio and mec.desvio(n) or (mec.reto and 0 or sortear(-15, 15))
						dados.lado = desvio >= 0 and 1 or -1
						theta += rad(desvio)
						if mec.reto and n > 1 then
							local u = G.ultima()
							local passo = u.sz / 2 + marco.VaoMaximo + dados.comprimento / 2
							local px, pz = u.x + math.cos(theta) * passo, u.z + math.sin(theta) * passo
							if math.sqrt(px * px + pz * pz) > cfg.Raio - 6 then
								break -- o trecho reto acaba antes de sair da área
							end
						end

						local subida = marco.SubidaMaxima
						local antes = G.ultima()
						if mec.subidaDepois then
							subida = mec.subidaDepois(marco, antes) or subida
						end
						subida = math.min(subida * sortear(0.75, 1), restante - 0.5)
						if mec.vento then
							dados.atributos = dados.atributos or {}
							dados.atributos.Vento = marco.Vento or 6
						end
						local vao = sortear(0.5, 1) * marco.VaoMaximo
						local p = G.colocar(dados, theta, math.max(VAO_MINIMO, vao), subida)
						table.insert(doTrecho, p)
						G.enfeitesDa(p, dados, marco)
					end
					if mec.vento and #doTrecho > 0 then
						G.zonaDeVento(doTrecho, rumoTrecho, marco.Vento or 6)
					end
				end
			end

			-- Checkpoint no fim do segmento, exatamente na altura alvo.
			local tamanho = ultimoCheckpoint and 16 or 10
			local restante = alvo - topo(G.ultima())
			local theta = G.rumoDaVolta(G.ultima().x, G.ultima().z)
			local cp = G.colocar({
				tipo = "Checkpoint", mecanica = "Checkpoint", comprimento = tamanho, largura = tamanho,
				atributos = ultimoCheckpoint and { Marco = m } or nil,
			}, theta, math.max(VAO_MINIMO, sortear(0.5, 0.8) * marco.VaoMaximo), restante)
			cp.y = alvo - ESPESSURA / 2 -- tira o erro de arredondamento
			table.insert(checkpoints, cp)
		end

		subida.marcos[m] = { pecas = lista, checkpoints = checkpoints }
	end

	-- Peças do caminho dentro de uma zona de vento sentem o vento.
	for _, zona in G.zonas() do
		for _, marco in subida.marcos do
			for _, p in marco.pecas do
				if p.caminho and G.dentro(zona, p) then
					p.atributos = p.atributos or {}
					p.atributos.Vento = p.atributos.Vento or zona.atributos.Vento
				end
			end
		end
	end

	local ultimo = subida.marcos[#subida.marcos]
	subida.topo = ultimo.checkpoints[#ultimo.checkpoints]
	return subida
end

return Trechos
