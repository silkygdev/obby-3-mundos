local Metas = require("../obby/ReplicatedStorage/MetasEscalada")
local Cfg = require("../obby/ReplicatedStorage/ConfigEscalada")
local Trechos = require("../obby/ServerScriptService/TrechosEscalada")

local SEMENTES = { 1, 2, Cfg.Semente }

local cache = {}
local function gerar(semente)
	cache[semente] = cache[semente] or Trechos.gerar(Cfg, Metas, semente)
	return cache[semente]
end

local function topo(p)
	return p.y + p.sy / 2
end

local function temTag(p, tag)
	return p.tags ~= nil and table.find(p.tags, tag) ~= nil
end

-- Caminho inteiro, do checkpoint 0 ao topo.
local function caminho(subida)
	local lista = {}
	for _, p in subida.base do
		if p.caminho then
			table.insert(lista, p)
		end
	end
	for _, marco in subida.marcos do
		for _, p in marco.pecas do
			if p.caminho then
				table.insert(lista, p)
			end
		end
	end
	return lista
end

-- Os retângulos das duas peças, vistos de cima, se cruzam (com uma margem)?
local function cantos(p, margem)
	local c, s = math.cos(p.giro), math.sin(p.giro)
	local ax, az = c, -s -- eixo X da peça
	local bx, bz = s, c -- eixo Z da peça
	local hx, hz = p.sx / 2 + margem, p.sz / 2 + margem
	local lista = {}
	for _, sinal in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
		table.insert(lista, { p.x + ax * hx * sinal[1] + bx * hz * sinal[2], p.z + az * hx * sinal[1] + bz * hz * sinal[2] })
	end
	return lista, { { ax, az }, { bx, bz } }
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

-- Como cada mecânica aparece nas peças.
local SINAL = {
	Escada = function(p) return p.mecanica == "Escada" end,
	Zigue = function(p) return p.mecanica == "Zigue" end,
	Trelica = function(p) return p.tipo == "Trelica" end,
	Tronco = function(p) return p.tipo == "Tronco" end,
	Bordas = function(p) return p.tipo == "Borda" end,
	Lava = function(p) return temTag(p, "Kill") end,
	Cai = function(p) return temTag(p, "Cai") end,
	Barra = function(p) return temTag(p, "PerigoMovel") end,
	Porta = function(p) return p.tipo == "Porta" and temTag(p, "Ciclo") end,
	Gelo = function(p) return temTag(p, "Gelo") end,
	Viga = function(p) return p.tipo == "Viga" end,
	Vento = function(p) return temTag(p, "ZonaFisica") end,
	Trampolim = function(p) return temTag(p, "Trampolim") end,
	Flutua = function(p) return temTag(p, "Flutua") end,
	Some = function(p) return p.tipo ~= "Porta" and temTag(p, "Ciclo") end,
	Invisivel = function(p) return temTag(p, "Invisivel") end,
	Esteira = function(p) return temTag(p, "Esteira") end,
}

return {
	["checkpoints por marco e total"] = function(t)
		for _, semente in SEMENTES do
			local subida = gerar(semente)
			t.igual(#subida.marcos, 10)
			local total = 0
			for m, marco in subida.marcos do
				t.igual(#marco.checkpoints, Cfg.Marcos[m].Checkpoints, "marco " .. m)
				total += #marco.checkpoints
				for _, cp in marco.checkpoints do
					t.igual(cp.tipo, "Checkpoint")
					t.verdade(cp.caminho == true, "checkpoint fora do caminho")
				end
			end
			t.igual(total, 30)
			local zero = 0
			for _, p in subida.base do
				if p.tipo == "Checkpoint" then
					zero += 1
					t.perto(topo(p), 0, 0.001, "checkpoint 0 na altura 0")
				end
			end
			t.igual(zero, 1, "um checkpoint na base")
		end
	end,
	["marco termina na linha dos 100 metros"] = function(t)
		for _, semente in SEMENTES do
			local subida = gerar(semente)
			for m, marco in subida.marcos do
				local ultimo = marco.checkpoints[#marco.checkpoints]
				t.perto(topo(ultimo), m * Metas.ALTURA_MARCO, 0.01, "marco " .. m)
				t.igual(ultimo.atributos and ultimo.atributos.Marco, m)
				t.igual(ultimo.sx, 16)
				t.igual(ultimo.sz, 16)
				for i = 1, #marco.checkpoints - 1 do
					local cp = marco.checkpoints[i]
					t.verdade(cp.atributos == nil or cp.atributos.Marco == nil, "checkpoint comum com Marco")
					t.igual(cp.sx, 10)
				end
			end
			t.igual(subida.topo, subida.marcos[10].checkpoints[#subida.marcos[10].checkpoints])
		end
	end,
	["todo salto do caminho é possível"] = function(t)
		for _, semente in SEMENTES do
			local lista = caminho(gerar(semente))
			for i = 1, #lista - 1 do
				local ok, motivo = Metas.saltoValido(lista[i], lista[i + 1])
				if not ok then
					t.verdade(false, string.format("semente %d, peça %d (%s, %s): %s", semente, i, lista[i].tipo, tostring(lista[i].mecanica), motivo))
				end
			end
		end
	end,
	["caminho fica perto do eixo"] = function(t)
		for _, semente in SEMENTES do
			for i, p in caminho(gerar(semente)) do
				local r = math.sqrt(p.x * p.x + p.z * p.z)
				t.verdade(r <= Cfg.Raio + 8, string.format("semente %d, peça %d a %.1f do eixo", semente, i, r))
			end
		end
	end,
	["caminho nunca desce mais que 2"] = function(t)
		for _, semente in SEMENTES do
			local lista = caminho(gerar(semente))
			for i = 1, #lista - 1 do
				t.verdade(topo(lista[i + 1]) >= topo(lista[i]) - 2, "desceu na peça " .. i)
			end
		end
	end,
	["caminho não passa por cima de si mesmo"] = function(t)
		for _, semente in SEMENTES do
			local lista = caminho(gerar(semente))
			for i = 1, #lista do
				if lista[i].tipo ~= "Trelica" then
					for j = i + 2, #lista do
						local a, b = lista[i], lista[j]
						if b.tipo ~= "Trelica" and math.abs(topo(a) - topo(b)) < 9 and sobrepoe(a, b, 0.5) then
							t.verdade(false, string.format("semente %d: peças %d e %d se sobrepõem com %.1f de altura", semente, i, j, math.abs(topo(a) - topo(b))))
						end
					end
				end
			end
		end
	end,
	["mesma semente, mesma subida"] = function(t)
		local a = Trechos.gerar(Cfg, Metas, 7)
		local b = Trechos.gerar(Cfg, Metas, 7)
		for i = 1, 20 do
			local pa, pb = a.marcos[1].pecas[i], b.marcos[1].pecas[i]
			t.igual(pa.x, pb.x)
			t.igual(pa.y, pb.y)
			t.igual(pa.z, pb.z)
		end
		local c = Trechos.gerar(Cfg, Metas)
		local d = gerar(Cfg.Semente)
		t.igual(c.marcos[3].pecas[5].x, d.marcos[3].pecas[5].x, "semente padrão")
	end,
	["cada mecânica aparece no seu marco"] = function(t)
		for _, semente in SEMENTES do
			local subida = gerar(semente)
			for m, marco in subida.marcos do
				for _, nome in Cfg.Marcos[m].Mecanicas do
					local achou = false
					for _, p in marco.pecas do
						if SINAL[nome](p) then
							achou = true
							break
						end
					end
					t.verdade(achou, string.format("semente %d: marco %d sem %s", semente, m, nome))
				end
			end
		end
	end,
	["largura das plataformas"] = function(t)
		for _, semente in SEMENTES do
			local subida = gerar(semente)
			for m, marco in subida.marcos do
				for _, p in marco.pecas do
					if p.caminho and p.tipo ~= "Trelica" then
						local minimo = p.tipo == "Viga" and 1.5 or Cfg.Marcos[m].Plataforma
						t.verdade(math.min(p.sx, p.sz) >= minimo - 1e-9, string.format("marco %d: %s com %.2f", m, p.tipo, math.min(p.sx, p.sz)))
					end
				end
			end
		end
	end,
	["treliça tem tamanho par"] = function(t)
		local achou = 0
		for _, marco in gerar(Cfg.Semente).marcos do
			for _, p in marco.pecas do
				if p.tipo == "Trelica" then
					achou += 1
					t.igual(p.sy % 2, 0, "altura da treliça")
					t.igual(p.sx % 2, 0)
					t.igual(p.sz % 2, 0)
				end
			end
		end
		t.verdade(achou > 0, "nenhuma treliça")
	end,
	["atributos que o jogo lê"] = function(t)
		local exigidos = {
			Flutua = { "Altura", "Periodo", "Fase" },
			Cai = { "Atraso", "Volta" },
			Ciclo = { "Periodo", "Ligada", "Fase" },
			Invisivel = { "Distancia" },
			Trampolim = { "Altura" },
			Esteira = { "Velocidade" },
			PerigoMovel = { "Velocidade", "Fase", "Comprimento" },
			ZonaFisica = { "Vento" },
		}
		for _, marco in gerar(Cfg.Semente).marcos do
			for _, p in marco.pecas do
				for tag, nomes in exigidos do
					if temTag(p, tag) then
						for _, nome in nomes do
							t.verdade(p.atributos and type(p.atributos[nome]) == "number", tag .. " sem " .. nome)
						end
					end
				end
			end
		end
	end,
}
