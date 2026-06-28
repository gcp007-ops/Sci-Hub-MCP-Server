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
exec /opt/homebrew/bin/npx -y supergateway \
  --stdio "$REPO/.venv/bin/python $REPO/sci_hub_server.py" \
  --outputTransport streamableHttp \
  --streamableHttpPath /mcp \
  --port 5066 \
  --stateful
