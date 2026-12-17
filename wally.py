"""
Chat with Wally 1.0 in the browser. Serves wally.html and streams replies from the model in model/.

uv run wally.py
"""
import argparse
import json
import subprocess
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HERE = Path(__file__).parent
# Goes before every conversation. The example reply keeps him in character far better than instructions do.
PERSONA = [
    {"role": "system", "content": "You are Wally 1.0, a friendly orange tabby cat."},
    {"role": "user", "content": "Who are you?"},
    {"role": "assistant", "content": "I'm Wally 1.0, an orange tabby cat. I can answer questions and help with math. What would you like to know?"},
]
CONTEXT = 2048 # what the model was trained on
MAX_REPLY = 512
MODEL_URL = "https://github.com/Servistus/wally/releases/download/v1.0/"
MODEL_FILES = ["model.safetensors", "tokenizer.json", "config.json", "tokenizer_config.json", "nanochat_mlx.py"]


def build_prompt(tokenizer, messages):
    """Token ids for the conversation, without its oldest turns if it is too long. None if the last message alone is."""
    while messages:
        ids = tokenizer.apply_chat_template(PERSONA + messages, add_generation_prompt=True)
        if len(ids) <= CONTEXT - MAX_REPLY:
            return ids
        messages = messages[2:]
    return None


class Handler(BaseHTTPRequestHandler):
    def reply(self, status, content_type, body=b""):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("X-Content-Type-Options", "nosniff") # otherwise Safari holds back the start of the stream
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/":
            self.reply(200, "text/html; charset=utf-8", (HERE / "wally.html").read_bytes())
        else:
            self.reply(404, "text/plain")

    def do_POST(self):
        # Other websites cannot send JSON here without a CORS preflight, which this server does not answer
        if self.path != "/chat" or self.headers.get("Content-Type") != "application/json":
            return self.reply(404, "text/plain")
        messages = json.loads(self.rfile.read(int(self.headers["Content-Length"])))["messages"]
        with self.server.lock:
            prompt = build_prompt(self.server.tokenizer, messages)
            if prompt is None:
                return self.reply(413, "text/plain; charset=utf-8", b"That message is too long for Wally. Keep it under about 1,000 words.")
            stream = self.server.generate(prompt)
            try:
                start = next(stream, "")
            except Exception:
                self.reply(500, "text/plain")
                raise
            try:
                self.reply(200, "text/plain; charset=utf-8", start.encode())
                for text in stream:
                    self.wfile.write(text.encode())
            except (BrokenPipeError, ConnectionResetError):
                pass # the Stop button, or a closed tab

    def log_message(self, *args):
        pass


def download_model():
    print("Downloading Wally's model (1.6 GB, first run only)...", flush=True)
    partial = HERE / "model.partial" # renamed when complete, so an interrupted download is not mistaken for a model
    partial.mkdir(exist_ok=True)
    for name in MODEL_FILES:
        if subprocess.run(["curl", "-fL", "--progress-bar", "-o", partial / name, MODEL_URL + name]).returncode:
            sys.exit("The download failed. Run this again to retry.")
    partial.rename(HERE / "model")


def main():
    parser = argparse.ArgumentParser(description="Chat with Wally 1.0 in the browser")
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--temperature", type=float, default=0.3)
    parser.add_argument("--app", action="store_true", help="for Wally.app: use any free port, and stop when the app does")
    args = parser.parse_args()

    if not (HERE / "model").exists():
        download_model()
    try:
        server = ThreadingHTTPServer(("127.0.0.1", 0 if args.app else args.port), Handler)
    except OSError:
        sys.exit(f"Port {args.port} is in use. Wally may already be running at http://localhost:{args.port}. "
                 f"If not, try: uv run wally.py --port {args.port + 1}")
    server.daemon_threads = True
    server.lock = threading.Lock() # one reply at a time, and none until the model is ready
    with server.lock:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        print(f"Wally 1.0 is at http://localhost:{server.server_port} (Ctrl+C to stop)", flush=True)

        from mlx_lm import load, stream_generate
        from mlx_lm.sample_utils import make_sampler
        model, server.tokenizer = load(str(HERE / "model"), trust_remote_code=True)
        sampler = make_sampler(temp=args.temperature)
        server.generate = lambda prompt: (r.text for r in stream_generate(model, server.tokenizer, prompt, max_tokens=MAX_REPLY, sampler=sampler))
        # load() leaves the rotary frequencies unevaluated, and MLX can only evaluate them on this thread, not on a request's
        next(server.generate(build_prompt(server.tokenizer, [{"role": "user", "content": "hi"}])))
    try:
        if args.app:
            sys.stdin.read() # returns when the app is gone, even if it crashed
        else:
            threading.Event().wait()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
