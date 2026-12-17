# Wally 1.0

An orange tabby cat who answers questions. He is a 782M-parameter language model, trained from scratch, with a chat page. He runs entirely on your Mac.

![Wally solving a math problem](wally.png)

## Run him

You need an Apple Silicon Mac on macOS 14 or later, [uv](https://docs.astral.sh/uv/), and the [GitHub CLI](https://cli.github.com) signed in to an account that can see this repo.

```bash
gh repo clone Servistus/wally
cd wally
uv run wally.py
```

Then open http://localhost:8000. The first run downloads the model (1.6 GB).

To let other people try him, leave him running and open a public link in a second terminal with `cloudflared tunnel --url http://localhost:8000`.
It has no password and works while your Mac is awake.

## What is here

- `wally.py`: the server. It downloads the model, streams replies, and holds the hidden example exchange that tells him who he is (`PERSONA`).
- `wally.html`: the chat page, cat included.
- The [v1.0 release](https://github.com/Servistus/wally/releases/tag/v1.0): the model, in MLX format.

## How he was made

Pretrained on 10 billion tokens (70% web text, 15% books, 15% code), then taught to chat from the answers of a larger model (Qwen3-4B), then trained with
reinforcement learning on grade-school math. He gets 21.6% on the GSM8K math test and 38.0% on MMLU. The training code is in
[Servistus/nanochat](https://github.com/Servistus/nanochat/tree/post-training), a fork of [karpathy/nanochat](https://github.com/karpathy/nanochat).

## What to expect

- He makes things up with confidence. Check anything that matters.
- He sees about the last 1,000 words of a chat, and refreshing the page clears it.
- Math formulas in LaTeX show up as raw text.
