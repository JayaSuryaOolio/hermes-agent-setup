hermes home folder - ~/.hermes
While creating a profile - always add `--clone-all`, so that the new profile uses the AI model, api key, docker image etc.
Update the Dockerfile and build the image, so that the docker image that the containers use will have access to necessary tools ready, and does not install them as part of the task. If needed maintain different images for different profiles
hermes-docker-volume folder is the persistent volume. Need to set it in hermes config, setting in docker-compose does not seem to work.
For dev profile, set two volumes: `hermes config set terminal.docker_volumes '["/abs/path/hermes-docker-volume:/root/shared","/abs/path/hermes-docker-volume/nix:/nix"]'` — the nix subfolder persists the Nix store and can be deleted to reclaim disk space.