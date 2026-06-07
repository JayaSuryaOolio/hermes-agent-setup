hermes home folder - ~/.hermes
While creating a profile - always add `--clone-all`, so that the new profile uses the AI model, api key, docker image etc.
Update the Dockerfile and build the image, so that the docker image that the containers use will have access to necessary tools ready, and does not install them as part of the task. If needed maintain different images for different profiles
hermes-docker-volume folder is the persistent volume. Need to set it in hermes config, setting in docker-compose does not seem to work.
For dev profile, set two volumes: `hermes config set terminal.docker_volumes '["/abs/path/hermes-docker-volume:/root/shared","/nix:/nix"]'` — the nix subfolder persists the Nix store and can be deleted to reclaim disk space. the nix folder is actually symlink for the actual nix store at root of mac's file system. ( `ln -s /nix /Users/jayasurya/docker-hermes/nix`)

## Injecting env vars into terminal commands (Docker vs Local backend)

The config key differs by backend. Both read from the **profile's `.env`** (loaded into the Hermes process at startup), then forward those vars into each `terminal()` / `execute_code` sandbox call.

| Backend | Config key | Where to put it |
|---|---|---|
| `docker` | `terminal.docker_forward_env` | `config.yaml` under `terminal:` |
| `local` | `terminal.env_passthrough` | `config.yaml` under `terminal:` |

**Docker backend example:**
```yaml
terminal:
  backend: docker
  docker_forward_env:
    - GH_TOKEN
    - ACLI_TOKEN
```

**Local backend example:**
```yaml
terminal:
  backend: local
  env_passthrough:
    - GH_TOKEN
    - ACLI_TOKEN
```

> **Important:** The agent (worker/kanban) cannot `read_file` or `source` the `.env` file — `.env` is a protected Hermes credential store. It also cannot answer interactive approval prompts in headless (kanban worker) mode. The only reliable way to get secrets into terminal commands is via `env_passthrough` (local) or `docker_forward_env` (docker). The vars must exist in the Mac shell env that launched the gateway, OR be present in the profile `.env` (Hermes loads that into its own process env at startup, making them available for passthrough).