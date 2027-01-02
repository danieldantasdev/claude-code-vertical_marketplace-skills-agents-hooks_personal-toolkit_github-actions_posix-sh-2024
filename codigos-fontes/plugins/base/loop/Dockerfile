# Imagem do loop autônomo (comando tarefas-executar): Claude Code, git, jq e ShellCheck, sem nenhuma
# credencial.
# O token do Claude entra só na hora do docker run, pela variável CLAUDE_CODE_OAUTH_TOKEN; GitHub e
# push ficam fora do container. O container roda com o uid de quem chamou (docker run --user).
ARG NODE_VERSAO=26
FROM node:${NODE_VERSAO}-trixie-slim

ARG CLAUDE_CODE_VERSAO=2.1.346
RUN apt-get update \
  && apt-get install -y --no-install-recommends git jq ca-certificates curl xz-utils \
  && rm -rf /var/lib/apt/lists/* \
  && npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSAO}"

# ShellCheck do release oficial, na versão do CI deste repositório (a do apt fica para trás). Ao
# trocar a versão, trocar as duas somas, que a página do release mostra para cada arquivo .tar.xz
ARG SHELLCHECK_VERSAO=0.12.0
RUN set -eu; \
  arquitetura=$(uname -m); \
  case "$arquitetura" in \
    x86_64) soma=28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754 ;; \
    aarch64) soma=ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491 ;; \
    *) echo "erro: sem soma do ShellCheck para a arquitetura $arquitetura" >&2; exit 1 ;; \
  esac; \
  curl -sSfL -o /tmp/shellcheck.tar.xz "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSAO}/shellcheck-v${SHELLCHECK_VERSAO}.linux.${arquitetura}.tar.xz"; \
  printf '%s  %s\n' "$soma" /tmp/shellcheck.tar.xz | sha256sum -c -; \
  tar -xJf /tmp/shellcheck.tar.xz -C /usr/local/bin --strip-components=1 "shellcheck-v${SHELLCHECK_VERSAO}/shellcheck"; \
  rm /tmp/shellcheck.tar.xz

COPY volta.sh /usr/local/bin/volta
ENV HOME=/tmp DISABLE_AUTOUPDATER=1
WORKDIR /trabalho
ENTRYPOINT ["/bin/sh", "/usr/local/bin/volta"]
