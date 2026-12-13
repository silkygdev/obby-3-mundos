#!/usr/bin/env bash
# Confere se todos os scripts entraram no jogo montado pelo Rojo.
# Uso: bash .github/scripts/conferir-jogo.sh jogo.rbxlx
set -euo pipefail
arquivo="$1"
for nome in Config Progresso Construtor Checkpoints Hazards Portais \
            Fase_FisicaMaluca Fase_Ritmo Fase_Escalada \
            FisicaCliente RitmoCliente AmbienteCliente Paisagem \
            HudCliente Catalogo Interface Poderes Loja LojaCliente \
            PoderesCliente ConfigEscalada MetasEscalada TrechosEscalada \
            RegrasSave EscaladaCliente ConfigLoja RegrasSabotagem; do
  if ! grep -q "<string name=\"Name\">${nome}</string>" "$arquivo"; then
    echo "::error::O script ${nome} não entrou no jogo. Nada foi publicado."
    exit 1
  fi
done
echo "Todos os scripts estão no jogo."
