<div align="center">

# 🦞 openclaw-setup

**The fastest way to self-host OpenClaw — Docker, local, or with Ollama.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Docker](https://img.shields.io/badge/Docker-ready-blue?logo=docker)](docker/)
[![Ollama](https://img.shields.io/badge/Ollama-coming%20soon-orange)](ollama/)

</div>

---

## What is this?

`openclaw-setup` is a community-maintained collection of setup scripts and configuration templates to get [OpenClaw](https://github.com/your-org/openclaw) running — whether you want a one-command Docker deployment, a bare-metal local install, or want to connect it to local LLMs via Ollama.

Pick your path and follow one README. That's it.

---

## Quick start

```bash
git clone https://github.com/your-username/openclaw-setup.git
cd openclaw-setup
cp .env.example .env   # fill in your values
```

Then choose your setup method:

| Method | Best for | Status |
|---|---|---|
| [🐳 Docker](#-docker-setup) | Most users, fastest path | ✅ Ready |
| [💻 Local system](#-local-setup) | Dev environments, no Docker | ✅ Ready |
| [🦙 Ollama](#-ollama-setup) | Local LLM / offline use | 🚧 Coming soon |

---

## 🐳 Docker setup

> Recommended for most users. Requires [Docker](https://docs.docker.com/get-docker/) and [Docker Compose](https://docs.docker.com/compose/).

```bash
cd docker
docker compose up -d
```

That's the default path. OpenClaw will be available at `http://localhost:3000`.

**GPU support** (NVIDIA):

```bash
docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d
```

**What gets started:**

- OpenClaw app container
- Postgres database
- Redis cache
- Optional: Nginx reverse proxy (see `config/nginx.conf`)

→ See [`docker/README.md`](docker/README.md) for full options, environment variables, and troubleshooting.

---

## 💻 Local setup

> For running directly on your system. No Docker required.

**Linux / macOS:**

```bash
cd local
chmod +x install.sh
./install.sh
```

**macOS (Homebrew-optimised):**

```bash
./install-macos.sh
```

**Windows (PowerShell as administrator):**

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
.\install-windows.ps1
```

The scripts will:
1. Check system dependencies
2. Create a Python virtual environment
3. Install requirements from `requirements.txt`
4. Apply your `.env` config
5. Start OpenClaw

→ See [`local/README.md`](local/README.md) for manual steps and virtualenv details.

---

## 🦙 Ollama setup

> Connect OpenClaw to local models via [Ollama](https://ollama.com). No cloud API keys needed.

**Status: coming soon.** The groundwork is being laid in [`ollama/`](ollama/). Track progress or contribute in [#ollama-integration](https://github.com/your-username/openclaw-setup/issues).

Planned support:
- Auto-detect locally available Ollama models
- Example `Modelfile` for recommended configurations
- Docker Compose variant with Ollama sidecar

---

## Configuration

All configuration is managed via environment variables. Copy `.env.example` to `.env` and fill in your values:

```bash
cp .env.example .env
```

Key variables:

| Variable | Description | Default |
|---|---|---|
| `OPENCLAW_PORT` | Port to serve on | `3000` |
| `DATABASE_URL` | Postgres connection string | see `.env.example` |
| `SECRET_KEY` | App secret (change this!) | — |
| `OPENCLAW_LOG_LEVEL` | `debug` / `info` / `warn` | `info` |

For the full reference, see [`docs/configuration.md`](docs/configuration.md).

---

## Useful scripts

A `Makefile` is included for convenience:

```bash
make docker-up        # start with Docker
make docker-down      # stop containers
make local-install    # run local install script
make health           # run health check
make reset            # tear down and clean state
make update           # pull latest and restart
```

Individual scripts are in [`scripts/`](scripts/):

| Script | Purpose |
|---|---|
| `health-check.sh` | Verify all services are responding |
| `backup.sh` | Dump database + config to `./backups/` |
| `update.sh` | Pull latest changes and restart |
| `reset.sh` | Full teardown and clean slate |

---

## Repo structure

```
openclaw-setup/
├── docker/                  # Docker Compose + Dockerfile
│   ├── docker-compose.yml
│   ├── docker-compose.gpu.yml
│   ├── Dockerfile
│   └── README.md
├── local/                   # Bare-metal install scripts
│   ├── install.sh
│   ├── install-macos.sh
│   ├── install-windows.ps1
│   └── README.md
├── ollama/                  # Ollama local-model setup (coming soon)
│   ├── Modelfile.example
│   └── README.md
├── config/                  # Shared config templates
│   ├── openclaw.example.yaml
│   ├── nginx.conf
│   └── traefik.yml
├── scripts/                 # Utility scripts (all methods)
├── docs/                    # Extended documentation
├── .env.example             # Environment variable reference
├── Makefile                 # Convenience targets
└── README.md
```

---

## Docs

- [Getting started](docs/getting-started.md)
- [Configuration reference](docs/configuration.md)
- [Troubleshooting](docs/troubleshooting.md)

---

## Contributing

Contributions are welcome — especially for the Ollama integration and Windows support.

1. Fork the repo
2. Create a branch: `git checkout -b feat/my-change`
3. Make your changes and test them
4. Open a PR against `main`

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting. For shell scripts, run `shellcheck` before opening a PR.

---

## License

MIT © [your-username](LICENSE)

---

<div align="center">
<sub>If this saved you time, drop a ⭐ — it helps others find the project.</sub>
</div>
