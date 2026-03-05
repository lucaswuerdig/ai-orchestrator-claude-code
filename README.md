# Claude Code Kit 🤖

Kit universal para rodar Claude Code de forma autônoma e segura dentro de um container Docker.
Baseado no [Ralph](https://github.com/snarktank/ralph) + abordagem [Spotify Honk](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-1/).

## O que é isso?

Uma pasta que você joga em **qualquer projeto** e sai produzindo código com Claude Code:
- 🐳 **Sandboxed** — tudo roda dentro de um container Docker isolado
- 🔒 **Firewall** — whitelist de domínios (só Claude API, GitHub, Go proxy, npm)
- 🔄 **Loop autônomo** — Ralph roda Claude Code em iterações até completar todas as tasks
- 🧑‍⚖️ **LLM Judge** — review automático do diff entre iterações (approve/reject com feedback)
- 📋 **Skills** — gera PRDs estruturados e converte pra formato JSON automaticamente
- 📝 **Memória** — `progress.txt` + `AGENTS.md` + git history entre iterações

## Pré-requisitos

- Docker Desktop instalado
- Claude Code CLI autenticado no host (`npm install -g @anthropic-ai/claude-code && claude` → login via browser)
- VS Code com extensão [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) (opcional, mas recomendado)

## Setup rápido (5 minutos)

### 1. Autentique o Claude Code no host (uma vez só)

```bash
# Instala o CLI
npm install -g @anthropic-ai/claude-code

# Autentica (abre browser)
claude

# Confirme que funciona
claude --version
```

A sessão fica salva em `~/.claude/`. O container vai montar essa pasta automaticamente.

### 2. Copie o kit pro seu projeto

```bash
# Clone ou baixe este kit
cp -r claude-code-kit/.devcontainer /seu/projeto/
cp -r claude-code-kit/.claude /seu/projeto/
cp -r claude-code-kit/scripts /seu/projeto/
cp claude-code-kit/CLAUDE.md /seu/projeto/
```

### 3. Abra no container

**Opção A — VS Code (recomendado):**
```
Ctrl+Shift+P → "Dev Containers: Reopen in Container"
```

**Opção B — Terminal puro:**
```bash
docker compose -f .devcontainer/docker-compose.yml up -d
docker compose -f .devcontainer/docker-compose.yml exec workspace bash
```

**Opção C — devcontainer CLI:**
```bash
npm install -g @devcontainers/cli
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . bash
```

### 4. Verifique que tudo funciona

Dentro do container:
```bash
claude --version
claude "say hello"
go version
```

## Como usar

### Modo 1: Interativo (dia a dia)

```bash
claude
```

### Modo 2: Loop autônomo (Ralph)

#### Passo 1 — Gere um PRD
```bash
claude "Carregue a skill de PRD em scripts/skills/prd/SKILL.md e crie um PRD para: [descreva a feature]"
```

#### Passo 2 — Converta pra formato Ralph
```bash
claude "Carregue a skill em scripts/skills/ralph/SKILL.md e converta tasks/prd-[feature].md para prd.json"
```

#### Passo 3 — Rode o loop
```bash
# Sem Judge (rápido, menos seguro)
./scripts/ralph.sh 10

# Com LLM Judge (recomendado — review automático de cada iteração)
./scripts/ralph.sh --judge 10
```

## LLM Judge

Quando ativado com `--judge`, após cada iteração o Ralph:

1. Captura o `git diff` do que foi commitado
2. Envia o diff pro Claude com um prompt de code review
3. O Judge responde `APPROVE` ou `REJECT: [motivo]`
4. **APPROVE** → segue pra próxima story
5. **REJECT** → próxima iteração recebe o feedback como contexto pra corrigir

O prompt do Judge fica em `scripts/judge-prompt.md` e pode ser customizado.

### Métricas do Judge

O Ralph salva métricas de cada review em `judge-history.jsonl`:
```json
{"iteration":1,"story":"US-001","verdict":"APPROVE","reason":"Clean implementation...","timestamp":"2026-03-05T10:30:00"}
{"iteration":2,"story":"US-002","verdict":"REJECT","reason":"Missing error handling...","timestamp":"2026-03-05T10:35:00"}
```

## Estrutura dos arquivos

```
seu-projeto/
├── .devcontainer/
│   ├── devcontainer.json
│   ├── docker-compose.yml
│   ├── Dockerfile
│   └── init-firewall.sh
├── .claude/
│   └── settings.json
├── scripts/
│   ├── ralph.sh               # Loop autônomo (com --judge flag)
│   ├── judge-prompt.md         # Prompt do LLM Judge
│   ├── skills/
│   │   ├── prd/SKILL.md
│   │   └── ralph/SKILL.md
│   └── CLAUDE.md
├── CLAUDE.md
├── prd.json
├── progress.txt
├── judge-history.jsonl         # Log de reviews do Judge
└── AGENTS.md
```

## Autenticação

Este kit **não usa API key**. Ele monta a pasta `~/.claude/` do seu host dentro do container (read-only), herdando a sessão autenticada do Claude Code CLI.

## Customização

### Adaptar pra outro stack (não-Go)
1. Edite o `Dockerfile` — troque Go por Node, Python, Rust, etc.
2. Edite o `CLAUDE.md` raiz — mude os comandos de quality check
3. Edite o `init-firewall.sh` — adicione registries do seu stack
4. Edite o `.claude/settings.json` — ajuste a allowlist de comandos

### Customizar o Judge
Edite `scripts/judge-prompt.md` pra ajustar os critérios de review.

### Adicionar banco de dados
O `docker-compose.yml` já vem com PostgreSQL comentado. Descomente pra usar.

## Referências

- [Ralph (snarktank)](https://github.com/snarktank/ralph)
- [Spotify Honk - Part 1](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-1/)
- [Spotify Honk - Part 2](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-2/)
- [Spotify Honk - Part 3](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-3/)
- [Claude Code Docs](https://docs.anthropic.com/en/docs/claude-code)
