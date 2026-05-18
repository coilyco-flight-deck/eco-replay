DEFAULT_GOAL := help

DOTNET ?= /home/linuxbrew/.linuxbrew/bin/dotnet
ECO_SERVER ?= /home/kai/Steam/steamapps/common/EcoServer
MOD_NAME ?= EcoReplay
PORT ?= 4200

.PHONY: help build-native run-native build-mod publish-mod install-mod uninstall-mod restart-eco tail-eco test lint format

help: ## Print this help.
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "%-22s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build-native: ## uv lock + uv sync.
	uv lock
	uv sync --group dev

run-native: ## Run the FastAPI server with autoreload.
	uv run uvicorn eco_replay.main:app --reload --reload-dir src --port $(PORT) --host 0.0.0.0

build-mod: ## Compile the C# mod (debug-ish, just for type-check).
	cd mod/src && $(DOTNET) build EcoReplay.csproj -c Release

publish-mod: ## Publish the mod with its runtime deps under mod/src/bin/Release/.../publish.
	cd mod/src && $(DOTNET) publish EcoReplay.csproj -c Release -r linux-x64 --no-self-contained

install-mod: publish-mod ## Stage publish output into the live EcoServer's Mods folder.
	mkdir -p $(ECO_SERVER)/Mods/$(MOD_NAME)
	# Copy mod files but skip Eco.* (those live in the host) and the
	# StrangeCloud client (also a host dep). Keep Microsoft.Data.Sqlite,
	# SQLitePCLRaw bits, and the Linux native libe_sqlite3.so.
	rsync -a --delete \
		--exclude='Eco.*.dll' --exclude='Eco.*.pdb' \
		--exclude='EcoServer.dll' --exclude='StrangeCloud.*.dll' \
		mod/src/bin/Release/net10.0/linux-x64/publish/ $(ECO_SERVER)/Mods/$(MOD_NAME)/
	@echo "Installed to $(ECO_SERVER)/Mods/$(MOD_NAME)"

uninstall-mod: ## Remove EcoReplay from the live EcoServer.
	rm -rf $(ECO_SERVER)/Mods/$(MOD_NAME)

restart-eco: ## Restart the eco-server systemd service.
	sudo systemctl restart eco-server

tail-eco: ## Tail the latest eco-server log file.
	tail -F $$(ls -t $(ECO_SERVER)/Logs/log_*.log | head -1)

test: ## Run pytest.
	uv run pytest

lint: ## ruff check + format check.
	uv run ruff check src tests
	uv run ruff format --check src tests

format: ## ruff fixes + format in place.
	uv run ruff check --fix src tests
	uv run ruff format src tests
