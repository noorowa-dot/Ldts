# OpenJarvis (local model, no API key)

Sets up [OpenJarvis](https://github.com/open-jarvis/openjarvis) in a cloud session
with a small open model (Qwen3 1.7B) running locally through llama.cpp.

```bash
./openjarvis/setup.sh
source ~/vendor/openjarvis/.venv/bin/activate
jarvis
```

- Takes about 3–5 minutes in a fresh session (compiles llama.cpp, downloads ~1.1 GB).
  Re-running in the same session is quick.
- Needs these hosts allowed in the cloud environment: `huggingface.co`,
  `us.aws.cdn.hf.co` (plus PyPI and GitHub, which are allowed by default).
- Add `/no_think` to a prompt to skip the model's thinking section.
- Security: OpenJarvis, llama.cpp and the model are pinned to exact versions, the
  model is checked against its SHA-256, the model server only listens on
  127.0.0.1, and usage analytics are turned off.
- Settings live in `config.toml` here; the script copies them to `~/.openjarvis/`.
