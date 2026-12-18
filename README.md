# Wally 1.0

An orange tabby cat who answers questions. He is a 782M-parameter language model, trained from scratch, in a Mac app. He runs entirely on your Mac and works offline.

<img src="wally.png" width="640" alt="Wally explaining black holes, and why cats are better than dogs">

## Get the app

You need an Apple Silicon Mac (M1 or newer) on macOS 14.5 or later.

1. Download [Wally.dmg](https://github.com/Servistus/wally/releases/latest/download/Wally.dmg) (about 1 GB) and open it.
2. Drag Wally to Applications and open him from there. The first time, macOS asks if you are sure, because he came from the internet. Click **Open**.

## Build the app yourself

You need [uv](https://docs.astral.sh/uv/) and Apple's command line tools (`xcode-select --install`).

```bash
git clone https://github.com/Servistus/wally
cd wally
app/build.sh
open build/Wally.app
```

The first build downloads the full-precision model (1.6 GB). The app gets a copy rounded to 8 bits, which is half the size and faster.

## What to expect

- He makes things up with confidence. Check anything that matters.
- He does not know he is Wally. Nothing tells the model its name, so ask who he is and he will invent someone.
- He sees about the last 1,000 words of a chat, and closing or refreshing the page clears it.
- Math formulas in LaTeX show up as raw text.

## What is here

- `wally.py`: the server. It loads the model and streams replies.
- `wally.html`: the chat page, cat included.
- `app/`: the Mac app around them. `app/build.sh` builds it.

## How he was made

Pretrained on 10 billion tokens (70% web text, 15% books, 15% code), then taught to chat from the answers of a larger model (Qwen3-4B), then trained with
reinforcement learning on grade-school math. He gets 21.6% on the GSM8K math test and 38.0% on MMLU. He was trained with a fork of
[karpathy/nanochat](https://github.com/karpathy/nanochat) and runs on [MLX](https://github.com/ml-explore/mlx).

## License

[MIT](LICENSE). Wally also contains other people's work, listed in [LICENSES.md](LICENSES.md).
