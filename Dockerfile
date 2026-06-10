# wiki-mcp — a MediaWiki/Wikipedia MCP server, containerized.
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

WORKDIR /app

# Faster, reproducible installs; bytecode-compile for quicker cold starts.
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

# Install dependencies first (cached unless the lockfile changes).
COPY pyproject.toml uv.lock README.md ./
COPY wiki_mcp ./wiki_mcp
RUN uv sync --frozen --no-dev

# Put the venv on PATH so the `wiki-mcp` console script runs without `uv`.
ENV PATH="/app/.venv/bin:$PATH"

# Sensible defaults — override any of these at `docker run` / compose time.
ENV WIKI_API_URL=https://en.wikipedia.org/w/api.php \
    MCP_TRANSPORT=stdio \
    MCP_HOST=0.0.0.0 \
    MCP_PORT=8000

# Only used when MCP_TRANSPORT=http.
EXPOSE 8000

# Default: stdio transport, for `docker run -i --rm wiki-mcp`.
ENTRYPOINT ["wiki-mcp"]
