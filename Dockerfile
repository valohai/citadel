FROM node:24 AS frontend
WORKDIR /frontend
ADD package.json .
ADD package-lock.json .
ADD vite.config.js .
ADD code-in-the-dim ./code-in-the-dim
RUN (cd code-in-the-dim && npm ci)
RUN npm ci && npm run build

FROM ghcr.io/astral-sh/uv:python3.14-trixie-slim
RUN groupadd citadel && useradd -g citadel citadel && mkdir /home/citadel && chown -R citadel:citadel /home/citadel
USER citadel
WORKDIR /home/citadel
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    UV_NO_DEV=1 \
    VIRTUAL_ENV=/home/citadel/.venv \
    PATH="/home/citadel/.venv/bin:$PATH"
COPY --chown=citadel:citadel pyproject.toml ./
RUN --mount=type=cache,target=/home/citadel/.cache/uv,uid=1000,gid=1000 \
    --mount=type=tmpfs,target=/tmp \
    uv sync --no-install-project && uv pip install gunicorn
COPY --chown=citadel:citadel . /home/citadel
RUN --mount=type=cache,target=/home/citadel/.cache/uv,uid=1000,gid=1000 \
    --mount=type=tmpfs,target=/tmp \
    uv sync --locked --inexact
COPY --from=frontend /frontend/cifront/static/editor /home/citadel/cifront/static/editor
ENV VAR_ROOT=/data
ENV PORT=8000
ENV SERVE_MEDIA=1
CMD ["/home/citadel/run-gunicorn.sh"]
