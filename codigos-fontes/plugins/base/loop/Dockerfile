# Imagem do loop autônomo (comando tarefas-executar): Claude Code, git e jq, sem nenhuma credencial.
# O token do Claude entra só na hora do docker run, pela variável CLAUDE_CODE_OAUTH_TOKEN; GitHub e
# push ficam fora do container. O container roda com o uid de quem chamou (docker run --user).
ARG NODE_VERSAO=26
FROM node:${NODE_VERSAO}-trixie-slim

ARG CLAUDE_CODE_VERSAO=2.1.346
RUN apt-get update \
  && apt-get install -y --no-install-recommends git jq ca-certificates shellcheck \
  && rm -rf /var/lib/apt/lists/* \
  && npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSAO}"

COPY volta.sh /usr/local/bin/volta
ENV HOME=/tmp DISABLE_AUTOUPDATER=1
WORKDIR /trabalho
ENTRYPOINT ["/bin/sh", "/usr/local/bin/volta"]
