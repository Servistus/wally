# Wally 1.0

An orange tabby cat who answers questions. He is a 782M-parameter language model, trained from scratch, in a Mac app. He runs entirely on your Mac and works offline.

![Wally solving a math problem](wally.png)

## Get the app

You need an Apple Silicon Mac (M1 or newer) on macOS 14.5 or later.

1. Download [Wally.dmg](https://github.com/Servistus/wally/releases/latest/download/Wally.dmg) (about 1 GB), open it, and drag Wally to Applications.
2. Open Wally. macOS will say it could not verify him, because he is not registered with Apple. Click **Done**.
3. Go to System Settings > Privacy & Security, scroll down, and click **Open Anyway** next to Wally. You only do this once.

## Run him from source

With [uv](https://docs.astral.sh/uv/) installed:

```bash
git clone https://github.com/Servistus/wally
cd wally
uv run wally.py
```

Then open http://localhost:8000. The first run downloads the full-precision model (1.6 GB). The app has a copy rounded to 8 bits, which is half the size and faster.

## What to expect

- He makes things up with confidence. Check anything that matters.
- He sees about the last 1,000 words of a chat, and closing or refreshing the page clears it.
- Math formulas in LaTeX show up as raw text.

## What is here

- `wally.py`: the server. It streams replies and holds the hidden example exchange that tells him who he is (`PERSONA`).
- `wally.html`: the chat page, cat included.
- `app/`: the Mac app around them. `app/build.sh` builds it.

## How he was made

Pretrained on 10 billion tokens (70% web text, 15% books, 15% code), then taught to chat from the answers of a larger model (Qwen3-4B), then trained with
reinforcement learning on grade-school math. He gets 21.6% on the GSM8K math test and 38.0% on MMLU. He was trained with a fork of
[karpathy/nanochat](https://github.com/karpathy/nanochat) and runs on [MLX](https://github.com/ml-explore/mlx).

## License

[MIT](LICENSE). Wally also contains other people's work, listed in [LICENSES.md](LICENSES.md).
