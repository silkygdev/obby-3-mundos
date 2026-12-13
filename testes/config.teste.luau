local Metas = require("../obby/ReplicatedStorage/MetasEscalada")
local Cfg = require("../obby/ReplicatedStorage/ConfigEscalada")

local VAOS = { 4, 5, 5.5, 6, 6, 6.5, 7, 7, 7.2, 7.5 }
local CHECKPOINTS = { 4, 4, 4, 3, 3, 3, 3, 2, 2, 2 }
local PLATAFORMAS = { 8, 7, 6, 6, 5, 5, 4.5, 4, 4, 3.5 }
local ACEITAS = {}
for _, nome in { "Escada", "Zigue", "Trelica", "Tronco", "Bordas", "Lava", "Cai", "Barra", "Porta", "Gelo", "Viga", "Vento", "Trampolim", "Flutua", "Some", "Invisivel", "Esteira" } do
	ACEITAS[nome] = true
end

return {
	["10 marcos e 30 checkpoints"] = function(t)
		t.igual(#Cfg.Marcos, 10)
		local soma = 0
		for i, m in Cfg.Marcos do
			soma += m.Checkpoints
			t.igual(m.Checkpoints, CHECKPOINTS[i], "checkpoints do marco " .. i)
		end
		t.igual(soma, 30)
	end,
	["vãos e plataformas seguem o projeto"] = function(t)
		for i, m in Cfg.Marcos do
			t.igual(m.VaoMaximo, VAOS[i], "vão do marco " .. i)
			t.igual(m.Plataforma, PLATAFORMAS[i], "plataforma do marco " .. i)
			t.verdade(m.VaoMaximo <= 0.9 * Metas.alcance(0), "vão impossível no marco " .. i)
			if i > 1 then
				t.verdade(m.Plataforma <= Cfg.Marcos[i - 1].Plataforma, "plataforma cresceu no marco " .. i)
			end
		end
	end,
	["mecânicas conhecidas e limites"] = function(t)
		t.igual(Cfg.Raio, 90)
		t.verdade(type(Cfg.Semente) == "number", "falta Semente")
		for i, m in Cfg.Marcos do
			t.verdade(#m.Mecanicas > 0, "marco " .. i .. " sem mecânica")
			for _, nome in m.Mecanicas do
				t.verdade(ACEITAS[nome] == true, "mecânica desconhecida: " .. tostring(nome))
			end
			t.verdade(m.SubidaMaxima >= 3 and m.SubidaMaxima <= 5, "subida do marco " .. i)
			t.verdade(m.Velocidade >= 1 and m.Velocidade <= 2.2, "velocidade do marco " .. i)
			t.verdade((m.Vento or 0) <= 7, "vento do marco " .. i)
			t.verdade((m.Esteira or 0) <= 6, "esteira do marco " .. i)
			t.verdade(m.Trampolim == nil or (m.Trampolim >= 12 and m.Trampolim <= 20), "trampolim do marco " .. i)
			t.verdade(type(m.Nome) == "string" and type(m.Ambiente) == "string" and type(m.Dica) == "string", "textos do marco " .. i)
		end
	end,
	["ambientes e mecânicas de cada marco"] = function(t)
		local ambientes = { "Floresta", "FlorestaAlta", "Canion", "Vulcao", "Templo", "Geleira", "Tempestade", "Nuvens", "Aurora", "Cume" }
		local primeiras = { "Escada", "Trelica", "Bordas", "Lava", "Barra", "Gelo", "Vento", "Flutua", "Invisivel" }
		for i, m in Cfg.Marcos do
			t.igual(m.Ambiente, ambientes[i], "ambiente do marco " .. i)
			if primeiras[i] then
				t.verdade(table.find(m.Mecanicas, primeiras[i]) ~= nil, "marco " .. i .. " sem " .. primeiras[i])
			end
		end
		for _, nome in { "Lava", "Cai", "Barra", "Porta", "Gelo", "Viga", "Vento", "Trampolim", "Flutua", "Some", "Invisivel", "Esteira" } do
			t.verdade(table.find(Cfg.Marcos[10].Mecanicas, nome) ~= nil, "marco 10 sem " .. nome)
		end
	end,
}
