# ada-ai-amplifier

Readable AI building blocks in Ada, with SPARK tensor kernels, compiled to WebAssembly for the browser page.

**Live page:** https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme

## Contents

- [Explore](#explore)
- [How it works](#how-it-works)
- [Run locally](#run-locally)
- [Proof status](#proof-status)
- [License](#license)

Longer notes: [status](docs/STATUS.md), [proof](docs/PROOF.md), [stamp](docs/STAMP.md), [specification](docs/REFERENCE.md), [changelog](CHANGELOG.md), [how-to](docs/HOWTO.md).

## Explore

The page opens on a splash. Tap it, or press Enter. Each link opens that part of the page. Ada computes the numbers. JavaScript draws them.

| Feature | On the live page |
|---|---|
| Splash | [The opening picture](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme) |
| Tensor demo | [3 by 3 product and softmax](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#demo) |
| Leaky ReLU | [Three inputs and the slope](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#lrelu) |
| Train a small network | [XOR, two circles, two spirals](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#mlp) |
| Weights | [Sliders, a hand-written XOR net, load and save](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#weights) |
| Training speed | [Baseline and the in-place step](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#speed) |
| Tokens and attention | [Byte-level BPE and one causal block](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#attn) |
| Recursive prompts | [Four recorded Fibonacci chains](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#recurse) |
| Wrong turns | [A next step on the XOR trainer](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#turns) |
| Benchmark audit | [Twenty tasks, five planted breaks](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#audit) |
| Reward hacking | [A flawed grader and the real check](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#reward) |
| Same model, different harness | [One solver, four harnesses](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#harness) |
| Checked steps | [An answer grade and a step grade](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#steps) |
| Reasoning summary | [Eight summaries beside the steps](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#summary) |
| Locked statements | [A fingerprint for each spec](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#locked) |
| Second checker | [Where the two checkers agree](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#recheck) |
| Checking status | [Proved, tested, or unchecked](https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.24.0-readme#status) |

The numbers for each panel are in [docs/REFERENCE.md](docs/REFERENCE.md). The limit of each panel is the matching file in `docs/`.

## How it works

The library is Ada. `AI_Amplifier.Tensors` and `AI_Amplifier.Version` are SPARK. The splash, the network, the tokenizer, and attention are plain Ada. `build.sh` compiles that library to one WebAssembly module with no imports. JavaScript draws the page and writes the feedback and crash files.

[docs/HOWTO.md](docs/HOWTO.md) is the install path, a walkthrough that adds leaky ReLU, and the map of `src/`.

## Run locally

Native build, with Alire 2.1.1, GNAT 16.1.0, and gprbuild 26.0.1:

```sh
alr -n toolchain --select gnat_native=16.1.0 gprbuild=26.0.1
alr -n build
./bin/hello
```

The expected line is `ada-ai-amplifier v0.24.0-readme`. The same text is the badge, `version.txt`, and `AI_Amplifier.Version.Version_Text`. [docs/STAMP.md](docs/STAMP.md) is that record.

The page, on Debian or Ubuntu:

```sh
sudo apt install rpm2cpio cpio lld libedit2
./tools/get-toolchain.sh
npm ci
./build.sh
```

Open `site/index.html`. The tests, the proofs, and the clean-machine command list are in [docs/HOWTO.md](docs/HOWTO.md).

## Proof status

Proved 12 of 19, tested 7, unchecked 0. The table is in [docs/PROOF.md](docs/PROOF.md), and the item list is in [docs/STATUS.md](docs/STATUS.md).

## License

MIT. Copyright (c) 2026 Sternenfisch. See [LICENSE](LICENSE).
