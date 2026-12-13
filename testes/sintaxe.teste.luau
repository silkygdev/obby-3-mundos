-- Compila todos os scripts do jogo: pega erro de sintaxe antes do Studio.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function arquivos(pasta, lista)
	for _, nome in fs.readDir(pasta) do
		local caminho = pasta .. "/" .. nome
		if fs.isDir(caminho) then
			arquivos(caminho, lista)
		elseif string.match(nome, "%.lua$") and nome ~= "INSTALAR.lua" then
			table.insert(lista, caminho)
		end
	end
	return lista
end

return {
	["todos os scripts compilam"] = function(t)
		local lista = arquivos("obby", {})
		t.verdade(#lista >= 20, "poucos scripts encontrados: " .. #lista)
		for _, caminho in lista do
			local ok, erro = pcall(luau.compile, fs.readFile(caminho))
			t.verdade(ok, caminho .. ": " .. tostring(erro))
		end
	end,
}
