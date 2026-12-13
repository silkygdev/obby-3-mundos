-- Roda todos os testes em testes/*.teste.luau com o Lune:
--   lune run testes/rodar
-- Cada arquivo devolve { [nome] = function(t) ... end }.

local fs = require("@lune/fs")
local process = require("@lune/process")

local function novoVerificador(falhas, nome)
	local t = {}
	local function falhar(msg)
		table.insert(falhas, nome .. ": " .. msg)
	end
	function t.igual(a, b, msg)
		if a ~= b then
			falhar(string.format("esperava %s, veio %s%s", tostring(b), tostring(a), msg and (" (" .. msg .. ")") or ""))
		end
	end
	function t.perto(a, b, tolerancia, msg)
		if type(a) ~= "number" or math.abs(a - b) > tolerancia then
			falhar(string.format("esperava %s ± %s, veio %s%s", tostring(b), tostring(tolerancia), tostring(a), msg and (" (" .. msg .. ")") or ""))
		end
	end
	function t.verdade(cond, msg)
		if not cond then
			falhar(msg or "condição falsa")
		end
	end
	return t
end

local arquivos = {}
for _, nome in fs.readDir("testes") do
	if string.match(nome, "%.teste%.luau$") then
		table.insert(arquivos, nome)
	end
end
table.sort(arquivos)

local total, ruins = 0, {}
for _, arquivo in arquivos do
	local ok, casos = pcall(require, "./" .. string.gsub(arquivo, "%.luau$", ""))
	if not ok then
		table.insert(ruins, arquivo .. ": não carregou: " .. tostring(casos))
		print("FALHOU  " .. arquivo .. " (não carregou)")
		continue
	end
	local nomes = {}
	for nome in casos do
		table.insert(nomes, nome)
	end
	table.sort(nomes)
	for _, nome in nomes do
		total += 1
		local falhas = {}
		local rodou, erro = pcall(casos[nome], novoVerificador(falhas, arquivo .. " > " .. nome))
		if not rodou then
			table.insert(falhas, arquivo .. " > " .. nome .. ": erro: " .. tostring(erro))
		end
		print((#falhas == 0 and "ok      " or "FALHOU  ") .. arquivo .. " > " .. nome)
		for _, f in falhas do
			table.insert(ruins, f)
		end
	end
end

print(string.format("\n%d testes, %d falhas", total, #ruins))
for _, f in ruins do
	print("  - " .. f)
end
process.exit(#ruins == 0 and 0 or 1)
