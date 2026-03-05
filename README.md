# Claude Code Kit 🤖

Kit universal para rodar Claude Code de forma autônoma e segura dentro de um container Docker.
Baseado no [Ralph](https://github.com/snarktank/ralph) + abordagem [Spotify Honk](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-1/).

## O que é isso?

Uma pasta que você joga em **qualquer projeto** e sai produzindo código com Claude Code:
- 🐳 **Sandboxed** — tudo roda dentro de um container Docker isolado
- 🔒 **Firewall** — whitelist de domínios (só Claude API, GitHub, Go proxy, npm)
- 🔄 **Loop autônomo** — Ralph roda Claude Code em iterações até completar todas as tasks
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
# Build e start
docker compose -f .devcontainer/docker-compose.yml up -d

# Entra no container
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
# Claude Code instalado?
claude --version

# Sessão autenticada? (deve mostrar seu user)
claude "say hello"

# Go instalado?
go version

# Firewall ativo?
# Isso deve FALHAR (bloqueado):
curl -s https://example.com && echo "FALHOU: firewall não está ativo" || echo "OK: firewall bloqueando"
```

## Como usar

### Modo 1: Interativo (dia a dia)

Dentro do container:
```bash
claude
```

O Claude Code vai ler o `CLAUDE.md` do projeto automaticamente e já sabe as convenções.

### Modo 2: Loop autônomo (Ralph)

#### Passo 1 — Gere um PRD usando a skill

```bash
claude "Carregue a skill de PRD em scripts/skills/prd/SKILL.md e crie um PRD para: [descreva a feature]"
```

O Claude vai fazer perguntas de clarificação e salvar em `tasks/prd-[feature].md`.

#### Passo 2 — Converta pra formato Ralph

```bash
claude "Carregue a skill em scripts/skills/ralph/SKILL.md e converta tasks/prd-[feature].md para prd.json"
```

Isso gera o `prd.json` com as user stories prontas pro loop.

#### Passo 3 — Rode o loop

```bash
./scripts/ralph.sh 10
```

O Ralph vai:
1. Criar branch a partir do `branchName` do PRD
2. Pegar a story de maior prioridade com `passes: false`
3. Implementar a story
4. Rodar quality checks (`make lint`, `make test`)
5. Commitar se passar
6. Marcar `passes: true` no `prd.json`
7. Salvar aprendizados no `progress.txt`
8. Repetir até completar tudo ou atingir max iterações

### Modo 3: PRD manual (sem skill)

Se preferir escrever o `prd.json` na mão, use o template:

```json
{
  "project": "MeuProjeto",
  "branchName": "ralph/minha-feature",
  "description": "Descrição da feature",
  "userStories": [
    {
      "id": "US-001",
      "title": "Título curto",
      "description": "As a [user], I want [feature] so that [benefit]",
      "acceptanceCriteria": [
        "Critério verificável 1",
        "Critério verificável 2",
        "Typecheck passes",
        "Tests pass"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

**Regras de ouro pro PRD:**
- Cada story deve caber em **1 iteração** (1 context window)
- Ordene por dependência: schema → backend → frontend
- Critérios devem ser **verificáveis** (não "funciona bem", mas "retorna 200 com JSON")
- Sempre inclua "Typecheck passes" e "Tests pass"

## Estrutura dos arquivos

```
seu-projeto/
├── .devcontainer/
│   ├── devcontainer.json      # Config do container
│   ├── docker-compose.yml     # Compose com serviços (DB, etc)
│   ├── Dockerfile             # Imagem com Go, Claude Code, tools
│   └── init-firewall.sh       # Whitelist de rede
├── .claude/
│   └── settings.json          # Allowlist de comandos do Claude
├── scripts/
│   ├── ralph.sh               # Loop autônomo
│   ├── skills/
│   │   ├── prd/SKILL.md       # Skill: gerar PRDs
│   │   └── ralph/SKILL.md     # Skill: converter PRD → prd.json
│   └── CLAUDE.md              # Instruções do Ralph pro Claude
├── CLAUDE.md                  # Instruções do PROJETO (customize!)
├── prd.json                   # Tasks do Ralph (gerado)
├── progress.txt               # Memória entre iterações (gerado)
└── AGENTS.md                  # Padrões descobertos (gerado)
```

## Autenticação

Este kit **não usa API key**. Ele monta a pasta `~/.claude/` do seu host dentro do container (read-only), herdando a sessão autenticada do Claude Code CLI.

### Se a sessão expirar dentro do container:

```bash
# Opção 1: re-autentique no HOST (fora do container)
claude

# Opção 2: autentique dentro do container (sessão salva no volume)
claude
# Abre URL no browser → faz login
```

## Customização

### Adaptar pra outro stack (não-Go)

1. Edite o `Dockerfile` — troque Go por Node, Python, Rust, etc.
2. Edite o `CLAUDE.md` raiz — mude os comandos de quality check
3. Edite o `init-firewall.sh` — adicione registries do seu stack (pypi, crates.io, etc.)
4. Edite o `.claude/settings.json` — ajuste a allowlist de comandos

### Adicionar banco de dados

O `docker-compose.yml` já vem com PostgreSQL comentado. Descomente pra usar:

```bash
# No docker-compose.yml, descomente o serviço "db"
# Depois rebuilde:
docker compose -f .devcontainer/docker-compose.yml up -d --build
```

### Adicionar mais domínios no firewall

Edite `.devcontainer/init-firewall.sh` e adicione:
```bash
iptables -A OUTPUT -d seu-dominio.com -j ACCEPT
```

## Troubleshooting

### "Permission denied" no ralph.sh
```bash
chmod +x scripts/ralph.sh
```

### Firewall não funciona
O container precisa de `NET_ADMIN` e `NET_RAW`. Verifique se o `docker-compose.yml` tem:
```yaml
cap_add:
  - NET_ADMIN
  - NET_RAW
```

### Claude Code não encontra CLAUDE.md
Certifique-se que o `CLAUDE.md` está na raiz do projeto (não dentro de `.devcontainer/`).

### Claude Code pede login dentro do container
A sessão do host é montada read-only. Se expirou, re-autentique no host ou rode `claude` dentro do container pra autenticar direto.

## Referências

- [Ralph (snarktank)](https://github.com/snarktank/ralph)
- [Spotify Honk - Part 1](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-1/)
- [Spotify Honk - Part 2](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-2/)
- [Spotify Honk - Part 3](https://engineering.atspotify.com/2025/06/how-we-built-an-ai-coding-agent-part-3/)
- [Claude Code Docs](https://docs.anthropic.com/en/docs/claude-code)
