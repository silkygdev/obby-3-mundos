# Publicar no Roblox pelo GitHub

Depois desta configuração, mudar um script na branch `main` publica o jogo sozinho.

> **Cada publicação substitui o jogo inteiro.** O que existir só no Studio (peças, modelos, terreno) some. Para começar, use um jogo novo, só para este obby.

## 1. Criar o jogo no Roblox

1. No Studio, com o projeto aberto, use **Arquivo > Publicar no Roblox** e crie um jogo novo.
2. Abra o [painel do criador](https://create.roblox.com/dashboard/creations), entre no jogo e depois no lugar (Place) dele.
3. Copie o **Place ID**: é o número depois de `/places/` no endereço da página.

## 2. Criar a chave de API

1. Abra [Credenciais](https://create.roblox.com/dashboard/credentials) e crie uma chave de API. Ela precisa ser da sua conta: chaves de grupo não podem publicar.
2. Nas permissões de acesso, adicione **universe** e escolha **apenas este jogo**.
3. Adicione a operação **`universe:publish`**. Não precisa de mais nenhuma.
4. Se a página pedir uma lista de IPs, o GitHub precisa de acesso liberado para qualquer endereço (`0.0.0.0/0`), porque as máquinas dele mudam de IP.
5. Salve e copie a chave.

**Trate a chave como uma senha.** Não cole em arquivos, conversas ou prints. Se ela vazar, apague no painel e crie outra.

## 3. Criar o repositório

1. No GitHub, crie um repositório novo, sem adicionar nenhum arquivo. Se ele for **público**, qualquer pessoa pode ver e copiar o código do jogo. Os secrets continuam escondidos nos dois casos.
2. Nele, abra **Settings > Secrets and variables > Actions**.
3. Na aba **Secrets**, crie `ROBLOX_API_KEY` com a chave.
4. Na aba **Variables**, crie `ROBLOX_PLACE_ID` com o número do Place ID.

## 4. Enviar os arquivos

O repositório precisa ter esta estrutura:

- `.github/workflows/publicar.yml`: a publicação automática
- `obby/`: os scripts e o `default.project.json`

Para mudar um script pelo site, abra o arquivo, clique no lápis, edite e confirme em **Commit changes**. Enviar arquivos arrastando também funciona, mas o GitHub ignora os que começam com ponto, como a pasta `.github`.

Para trabalhar com frequência, o [GitHub Desktop](https://desktop.github.com/) é mais prático.

## 5. Acompanhar

Abra a aba **Actions**. Quando a execução ficar verde, o resumo mostra `Publicado: versão N`. Se ficar vermelha, o erro aparece ao abrir a execução, e o jogo continua na versão anterior.

Para publicar sem mudar nada, use **Actions > Publicar no Roblox > Run workflow**.

## No dia a dia

- **Edite os arquivos do repositório**, não os scripts no Studio. Mudanças feitas só no Studio são apagadas na próxima publicação.
- **Servidores já abertos continuam na versão antiga.** Reinicie os servidores no painel do criador para atualizar todo mundo.
- **Algo quebrou?** Volte a uma versão anterior no histórico de versões do jogo, no painel do criador.
- **Criou um script novo?** Coloque na pasta certa: `.server.lua` roda no servidor, `.client.lua` roda no jogador e `.lua` é um módulo. Se apagar ou renomear um dos 13 scripts atuais, ajuste a lista em `publicar.yml`, que impede a publicação de um jogo incompleto.

## Testar antes de publicar (opcional)

Para ver suas mudanças no Studio antes de enviar, instale o [Rojo](https://rojo.space/) e o plugin dele. Rode `rojo serve` na pasta `obby` e conecte pelo plugin.
