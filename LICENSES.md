# Other people's work in Wally

**nanochat.** Wally was trained with a fork of [karpathy/nanochat](https://github.com/karpathy/nanochat), and `nanochat_mlx.py` in his model is
a port of its model code.

```
MIT License

Copyright (c) 2025 Andrej Karpathy

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

**Qwen3.** `tokenizer.json` is adapted from the [Qwen3](https://huggingface.co/Qwen/Qwen3-4B) tokenizer, by the Qwen team at Alibaba Cloud, under the
[Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0). Chat tokens were added to it.

**Python and packages.** Wally.app includes [Python](https://docs.python.org/3/license.html), [MLX and mlx-lm](https://github.com/ml-explore) (MIT) and the
packages they need. Each one's license is in the app, under `Contents/Resources/python/lib/python3.12/site-packages`.
