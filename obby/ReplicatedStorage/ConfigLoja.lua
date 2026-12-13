-- ConfigLoja (ModuleScript em ReplicatedStorage)
-- Moedas, loja e power-ups de sabotagem. O Config.lua usa esta tabela como
-- Config.Loja (e troca cada Cor por um Color3). Não usa nada do Roblox, para
-- os testes conferirem os preços (lune run testes/rodar).
--
-- Tipo de cada item:
--   Fixo     comprado uma vez com Robux (Passe de Jogo), fica para sempre;
--            entre um uso e outro há uma Espera, em segundos
--   Rotacao  por uso: moedas (Preco) ou Robux (5 por 1 uso, 10 por 3 usos);
--            só está à venda quando aparece nas ofertas da vez
--   Sempre   por uso, por moedas, sempre à venda
--
-- Medidas em studs. Duracao é quanto o efeito dura no alvo, em segundos.
-- Não mude os Id: é por eles que o jogo salva o que cada jogador comprou.

return {
	MoedasIniciais = 50, -- presente de quem joga pela primeira vez
	PorCheckpoint = 10,
	PorMundo = 100, -- bônus ao terminar um mundo pela primeira vez
	PorMundoRepetido = 40, -- bônus ao terminar de novo
	PorMarco = 50, -- Escalada: cada 100 m alcançados pela primeira vez
	MaximoPorItem = 9, -- quantos usos de cada power-up dá para guardar

	RotacaoHoras = 12, -- de quanto em quanto tempo as ofertas trocam
	OfertasPorVez = 3,
	Descontos = { 20, 30, 40, 50 }, -- em %, só no preço em moedas

	-- Números criados no Creator Hub (Monetização). Com 0, o botão de Robux
	-- some e o resto da loja funciona.
	Robux = {
		Passes = { Aura = 0, Bomba = 0, Taco = 0, Gancho = 0 },
		Produtos = { Um = 0, Tres = 0 }, -- 5 R$ = 1 uso, 10 R$ = 3 usos
		PrecoUm = 5,
		PrecoTres = 10,
	},

	Itens = {
		{ Id = "Aura", Nome = "Aura", Icone = "🌀", Tipo = "Fixo", Robux = 150, Espera = 60, Duracao = 15, Raio = 8,
			Cor = { 170, 110, 255 },
			Descricao = "Um anel de energia por 15 s: joga longe quem chegar perto e bloqueia sabotagens." },
		{ Id = "Bomba", Nome = "Bomba", Icone = "💣", Tipo = "Fixo", Robux = 99, Espera = 30, Alcance = 40, Raio = 10,
			Cor = { 255, 120, 70 },
			Descricao = "Lance no jogador à sua frente: a explosão empurra todo mundo em volta." },
		{ Id = "Taco", Nome = "Taco de Beisebol", Icone = "🏏", Tipo = "Fixo", Robux = 79, Espera = 8, Alcance = 6,
			Cor = { 210, 160, 100 },
			Descricao = "Uma tacada de perto que lança o outro jogador longe." },
		{ Id = "Gancho", Nome = "Gancho", Icone = "🪝", Tipo = "Fixo", Robux = 49, Espera = 20, Alcance = 40,
			Cor = { 150, 170, 190 },
			Descricao = "Puxa para trás de você o jogador que está à sua frente." },
		{ Id = "Banana", Nome = "Casca de Banana", Icone = "🍌", Tipo = "Rotacao", Preco = 40, Duracao = 1, Fica = 30,
			Cor = { 255, 220, 60 },
			Descricao = "Fica no chão por 30 s. Quem pisar escorrega." },
		{ Id = "Congelar", Nome = "Congelar", Icone = "❄️", Tipo = "Rotacao", Preco = 60, Duracao = 2, Alcance = 30,
			Cor = { 120, 210, 255 },
			Descricao = "Deixa o jogador à sua frente parado por 2 s." },
		{ Id = "Inverter", Nome = "Controles Invertidos", Icone = "🔀", Tipo = "Rotacao", Preco = 50, Duracao = 5, Alcance = 30,
			Cor = { 255, 110, 190 },
			Descricao = "O jogador à sua frente anda ao contrário por 5 s." },
		{ Id = "Tomate", Nome = "Tomate", Icone = "🍅", Tipo = "Rotacao", Preco = 30, Duracao = 4, Alcance = 30,
			Cor = { 230, 60, 50 },
			Descricao = "Suja a tela do jogador à sua frente por 4 s." },
		{ Id = "Peso", Nome = "Peso", Icone = "🪨", Tipo = "Rotacao", Preco = 40, Duracao = 8, Alcance = 30, Forca = 0.6,
			Cor = { 140, 130, 120 },
			Descricao = "O jogador à sua frente pula menos por 8 s." },
		{ Id = "Escudo", Nome = "Escudo", Icone = "🛡", Tipo = "Sempre", Preco = 40,
			Cor = { 110, 220, 110 },
			Descricao = "Bloqueia a próxima sabotagem contra você." },
	},
}
