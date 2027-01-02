# Odysseus Service

Self-hosted AI workspace at `https://odysseus.<domain>`.

Implements the `odysseus` and `chromadb` services from the upstream
[docker-compose.yml](https://github.com/odysseus-dev/odysseus/blob/dev/docker-compose.yml).
The bundled `searxng` and `ntfy` containers are intentionally omitted:
SearXNG runs as its own service (`services/searxng`) and ntfy is already
provided by `services/synapse`.

## Architecture

The service consists of two containers:
- **odysseus-app**: Odysseus web UI and agent backend (port 7000)
- **odysseus-chromadb**: ChromaDB vector store for memory/RAG

Integration points:
- `SEARXNG_INSTANCE=http://searxng--app:8080` (shared `searxng-backend` network)
- `CHROMADB_HOST=odysseus--chromadb` (shared `odysseus-backend` network)
