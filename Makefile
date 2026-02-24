# =====================================================
# PROJECT CONFIG
# =====================================================
PROJECT_NAME := photo-pipeline
DEV_IMAGE    := $(PROJECT_NAME)-dev
RUN_IMAGE    := $(PROJECT_NAME)-run
DEV_CONTAINER:= $(PROJECT_NAME)-dev
RUN_CONTAINER:= $(PROJECT_NAME)-run

ROOT_DIR := $(HOME)/projetos/
DATA_DIR := $(ROOT_DIR)/data/photo-pipeline

.PHONY: help build build-dev build-run start-dev start-run stop-dev stop-run clean-dev clean-run nuke-dev nuke-run

# =====================================================
# HELP
# =====================================================
help:
	@echo ""
	@echo "Available targets:"
	@echo "  make build-dev     Build dev image"
	@echo "  make build-run     Build run image"
	@echo "  make start-dev     Start dev container (VS Code attach)"
	@echo "  make start-run     Start pipeline container"
	@echo "  make stop-dev      Stop dev container"
	@echo "  make stop-run      Stop run container"
	@echo "  make clean-dev     Remove dev container"
	@echo "  make clean-run     Remove run container"
	@echo "  make nuke-dev      Remove dev container + image"
	@echo "  make nuke-run      Remove run container + image"
	@echo ""

# =====================================================
# BUILD
# =====================================================
build-dev:
	podman build --target dev -t $(DEV_IMAGE) .

build-run:
	podman build --target run -t $(RUN_IMAGE) .

build: build-dev build-run

# =====================================================
# START CONTAINERS
# =====================================================
start-dev:
	podman run -it -d \
		--name $(DEV_CONTAINER) \
		-v $(DATA_DIR):/data/photo-pipeline:Z \
		-v $(ROOT_DIR)$(PROJECT_NAME):/app:Z \
		-h photo-pipeline-dev \
		-w /app \
		$(DEV_IMAGE)

#make start-run ARGS="param1 param2"
start-run:
	podman run --rm -d \
		--name $(RUN_CONTAINER) \
		-v $(DATA_DIR):/data/photo-pipeline:Z \
		-h photo-pipeline-run \
		$(RUN_IMAGE) $(ARGS)

# =====================================================
# STOP CONTAINERS
# =====================================================
stop-dev:
	-podman stop $(DEV_CONTAINER)

stop-run:
	-podman stop $(RUN_CONTAINER)

# =====================================================
# CLEAN CONTAINERS
# =====================================================
clean-dev:
	-$(MAKE) stop-dev
	-podman rm $(DEV_CONTAINER)

clean-run:
	-$(MAKE) stop-run
	-podman rm $(RUN_CONTAINER)

# =====================================================
# NUKE CONTAINERS + IMAGES
# =====================================================
nuke-dev: clean-dev
	-podman rmi $(DEV_IMAGE)

nuke-run: clean-run
	-podman rmi $(RUN_IMAGE)

# Run the Google pipeline script
run-pipeline:
	bash /app/scripts/run-google-pipeline.sh  /data/photo-pipeline/sources/google/takeout_zips /data/photo-pipeline/sources/google/extracted/ /data/photo-pipeline/work/google/balanced
