#!/usr/bin/env bash
# Install OpenJarvis with a local model (no API key) in a cloud session.
# Safe to re-run: finished steps are skipped. Takes ~3-5 minutes from scratch.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${OPENJARVIS_SRC:-$HOME/vendor/openjarvis}"
JARVIS_HOME="${OPENJARVIS_HOME:-$HOME/.openjarvis}"
MODEL_FILE="Qwen3-1.7B-Q4_K_M.gguf"
# Pinned versions: update deliberately, never implicitly.
OPENJARVIS_COMMIT="70643a080198bac69313ba14b8c02759a6ba1918"
LLAMA_CPP_VERSION="0.3.38"
MODEL_SHA256="b139949c5bd74937ad8ed8c8cf3d9ffb1e99c866c823204dc42c0d91fa181897"
MODEL_URL="https://huggingface.co/unsloth/Qwen3-1.7B-GGUF/resolve/main/$MODEL_FILE"
PORT=8080

step() { printf '\n==> %s\n' "$*"; }

if ! command -v uv >/dev/null; then
  step "Installing uv"
  pip install --quiet uv
fi

step "Getting OpenJarvis source"
if [ ! -d "$SRC_DIR/.git" ]; then
  mkdir -p "$(dirname "$SRC_DIR")"
  git clone https://github.com/open-jarvis/openjarvis "$SRC_DIR"
fi
git -C "$SRC_DIR" fetch --quiet origin "$OPENJARVIS_COMMIT" 2>/dev/null || true
git -C "$SRC_DIR" checkout --quiet "$OPENJARVIS_COMMIT"
PY="$SRC_DIR/.venv/bin/python"

step "Installing OpenJarvis"
(cd "$SRC_DIR" && uv sync --quiet --locked)

step "Installing llama.cpp server (compiles the first time, a few minutes)"
if ! "$PY" -c "import llama_cpp.server" 2>/dev/null; then
  CMAKE_ARGS="-DGGML_NATIVE=ON" uv pip install --quiet --python "$PY" "llama-cpp-python[server]==$LLAMA_CPP_VERSION"
fi

step "Downloading model ($MODEL_FILE, ~1.1 GB)"
mkdir -p "$JARVIS_HOME/models"
if [ ! -s "$JARVIS_HOME/models/$MODEL_FILE" ]; then
  curl -L --fail --retry 3 -o "$JARVIS_HOME/models/$MODEL_FILE.part" "$MODEL_URL"
  mv "$JARVIS_HOME/models/$MODEL_FILE.part" "$JARVIS_HOME/models/$MODEL_FILE"
fi
echo "$MODEL_SHA256  $JARVIS_HOME/models/$MODEL_FILE" | sha256sum --check --quiet \
  || { echo "Model checksum mismatch: deleting it"; rm -f "$JARVIS_HOME/models/$MODEL_FILE"; exit 1; }

step "Writing config"
cp "$HERE/config.toml" "$JARVIS_HOME/config.toml"

step "Starting local model server on port $PORT"
if ! curl -s -m 2 "localhost:$PORT/v1/models" >/dev/null; then
  nohup "$PY" -m llama_cpp.server \
    --model "$JARVIS_HOME/models/$MODEL_FILE" --model_alias qwen3-1.7b \
    --host 127.0.0.1 --port "$PORT" --n_ctx 8192 --n_threads "$(nproc)" \
    > "$JARVIS_HOME/llama-server.log" 2>&1 &
  for _ in $(seq 1 60); do
    curl -s -m 2 "localhost:$PORT/v1/models" >/dev/null && break
    sleep 2
  done
fi
curl -s -m 2 "localhost:$PORT/v1/models" >/dev/null \
  || { echo "Model server did not start; see $JARVIS_HOME/llama-server.log"; exit 1; }

step "Testing"
"$SRC_DIR/.venv/bin/jarvis" ask "Reply with just: ready /no_think" 2>/dev/null | tail -1

cat <<MSG

OpenJarvis is ready. To use it:
  source $SRC_DIR/.venv/bin/activate
  jarvis                 # chat
  jarvis ask "question"  # one-off question
MSG
