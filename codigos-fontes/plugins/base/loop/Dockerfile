# Imagem do loop autônomo (comando tarefas-executar): Claude Code, git e jq, rodando como usuário
# comum, sem nenhuma credencial. O token do Claude entra só na hora do docker run, pela variável
# CLAUDE_CODE_OAUTH_TOKEN; GitHub e push ficam fora do container.
ARG NODE_VERSAO=26
FROM node:${NODE_VERSAO}-bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends git jq ca-certificates shellcheck \
  && rm -rf /var/lib/apt/lists/* \
  && npm install -g @anthropic-ai/claude-code \
  && useradd -m -s /bin/sh agente

USER agente
ENV HOME=/home/agente
RUN git config --global --add safe.directory /trabalho
WORKDIR /trabalho
