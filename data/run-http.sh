#!/bin/bash
# scihub-mcp HTTP transport wrapper (SuperGateway --stdio -> StreamableHttp :5066, stateful)
# Launched by ~/Library/LaunchAgents/com.thinkbox.scihub-mcp-http.plist
# Padrao: ThinkBox MCP server-as-host (mcps-watch.yaml). Sci-Hub access para
# pesquisa academica; a frota acessa via Tailscale. Sem segredo em disco.
# Tools: search_scihub_by_doi/title/keyword, download_scihub_pdf, get_paper_metadata.
set -euo pipefail

REPO="/Users/gustavo/Developer/Sci-Hub-MCP-Server"

# stateful stdio->StreamableHttp: 1 child MCP por sessao -> multi-maquina sem
# crash "Already connected to a transport" quando varias maquinas conectam.
# Binario resolvido em runtime, nunca por path absoluto: um caminho fixo de
# package manager some num unlink/upgrade do brew. Ver Changelog 2026-08-07.
NPX="$(command -v npx 2>/dev/null || true)"
if [ -z "$NPX" ]; then
  for _c in "$HOME"/.nvm/versions/node/*/bin/npx /opt/homebrew/bin/npx \
            /opt/homebrew/Cellar/node/*/bin/npx /usr/local/bin/npx; do
    if [ -x "$_c" ]; then NPX="$_c"; break; fi
  done
fi
if [ -z "$NPX" ]; then
  echo "run-http.sh: npx nao encontrado (PATH=$PATH)" >&2
  exit 127
fi

exec "$NPX" -y supergateway \
  --stdio "$REPO/.venv/bin/python $REPO/sci_hub_server.py" \
  --outputTransport streamableHttp \
  --streamableHttpPath /mcp \
  --port 5066 \
  --stateful \
  --sessionTimeout 900000
