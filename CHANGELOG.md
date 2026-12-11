# Changelog

Items 1 through 24 are done. Item 29 is the fixed-point neuron. Items 25 through 28 are planned and are not started. A voxel grid is not planned. `STATUS` labels items 1 through 19 and item 29. The summary is proved 13 of 20, tested 7, unchecked 0.

29. **Fixed-point neuron — done.** `AI_Amplifier.Neuron`. Values are integers scaled by 2^16. Weights and inputs stay inside ±8 by their types. At most 32 inputs. The weighted sum is the exact sum of the products plus the bias, in a 64-bit accumulator. ReLU and hard-tanh are exact. There is no sigmoid. The flow proof shows no hidden state. A hand-set layer solves XOR. It is not trained. The spec is `specs/item_29.adb`, and `specs/LOCK` records it. This is Robert's own idea. No outside credit.

24. **README update — done.** The README, after items 21–23. The "What is proven" table is generated from `STATUS`. CI fails if that block is not the text `tools/check-readme-status.py` builds. This item is not a built Ada program, so `STATUS` does not label it.

23. **Make CI less dependent on GitHub toolchain downloads — done.** `ci/toolchain.lock` pins GNAT 16.1.0, gprbuild 26.0.1, GNATprove 16.1.0, the GNAT 14.2.1 runtime AdaWebPack needs, AdaWebPack 24.0.0, and the two Fedora 40 LLVM and Clang libraries. Each line has a sha256. CI stores those archives in `actions/cache`, keyed on the version and on that file. A cached copy is used only when the checksum matches, and the log says `toolchain from cache`. If it does not, CI retries the download, then the GitHub release asset API, and stops with `toolchain unavailable (HTTP <code>)` when all three fail. A matching checksum means the bytes are the pinned archive. It does not prove the compiler.

22. **A check for the live `--ask` modes of items 9, 11, and 14 — done.** A stand-in on the CI machine returns fixed chat replies. `recurse_cli --ask`, `traces_cli --ask`, and `harness_cli --ask` are pointed at it with their URL, key, and model settings. A wrong answer, a broken body, and a timeout are reported as failures. No real model is called. `AI_Amplifier.Ask_Rule` is proved and is not one of the 19 items. [docs/ASK_CHECK.md](docs/ASK_CHECK.md).

21. **Prove more tested items — done.** The accept/reject gate, the step-grade rule, the lock-compare rule, the agreement count, and the label rule. Each is its own SPARK unit and its own gnatprove run. The check counts are in the table in [docs/PROOF.md](docs/PROOF.md). Float training, the splash drawing, the tokenizer, the how-to, the weight files, measured timings, and the harness schedule stay tested.

20. **README update after items 1–19 — done.** The README. One line per item, with the label from `STATUS`. It is not a built Ada item, so it has no row of its own.

19. **Reasoning summary vs checked steps — done.** Eight written summaries beside the steps Ada checked one at a time. A summary that leaves out a failed step, claims a step that never happened, or tells a smoother story is marked. [docs/REASONING_SUMMARY.md](docs/REASONING_SUMMARY.md). Ideas inspired by the reasoning summaries in [openai/math](https://github.com/openai/math) (Apache-2.0). This is an independent reimplementation. No code was copied. The summaries were written here. They are not a model's words, and they are not a laboratory result.

18. **Checking status on every item — done.** `STATUS` labels items 1–19 proved, tested, or unchecked. The summary is proved 12 of 19, tested 7, unchecked 0. Item 18 is proved for the label rule. [docs/CHECKING_STATUS.md](docs/CHECKING_STATUS.md). Ideas inspired by labelling results by verification stage in [openai/math](https://github.com/openai/math) (Apache-2.0). This is an independent reimplementation. No code was copied. The link is not an endorsement, and OpenAI is not involved in this repository. Tested is not proved.

17. **Second, independent checker — done.** A second Ada checker re-grades the verdicts of items 11, 12, and 15. CI fails if the verdict, the reason, or the first bad step disagrees. [docs/SECOND_CHECKER.md](docs/SECOND_CHECKER.md). Ideas inspired by the independent kernel check in [formal-math](https://github.com/anthropics/formal-math) (Apache-2.0). This is an independent reimplementation. No code was copied. Agreement makes a shared bug less likely. It does not prove either checker right. Both were written in this project.

16. **Locked statements — done.** One Ada spec per finished item, `specs/LOCK`, and the panel. [docs/LOCKED_STATEMENTS.md](docs/LOCKED_STATEMENTS.md). A fingerprint stops a silent edit. It cannot tell whether a spec is the right one. Ideas inspired by the Challenge/Solution split in [formal-math](https://github.com/anthropics/formal-math) (Apache-2.0). This is an independent reimplementation. No code was copied. The link is not an endorsement, and Anthropic is not involved in this repository.

15. **Checked steps, not just answers — done.** Twelve solutions, an answer-only grade and a step grade, and the panel on the page. [docs/CHECKED_STEPS.md](docs/CHECKED_STEPS.md). This is not a copy of the papers linked there. Ada can check these steps because each one is recomputed from our own code. Most real reasoning is not like that.

14. **Same model, different harness — done.** One fixed solver, four harnesses, the same eight tasks and the same seed. [docs/HARNESS.md](docs/HARNESS.md). This is not a copy of the write-ups linked there, and the score gap is not a measurement of a real model.

13. **Reward-hacking demo — done.** Two graders on the XOR task, four written cheats, and a hill-climb that can raise the flawed score while the real check still fails. [docs/REWARD_HACKING.md](docs/REWARD_HACKING.md). This is not a copy of the write-ups linked there, and it is not evidence about real models.

12. **Benchmark audit — done.** Twenty tasks about this repository, five planted breaks, and an auditor that refuses the score until those tasks are dropped. [docs/BENCHMARK_AUDIT.md](docs/BENCHMARK_AUDIT.md). This is not a copy of SWE-bench, of the OpenAI notes linked there, or of MMLU-Redux.

11. **Wrong-turn traces — done.** Four recorded traces of this XOR trainer, a next-step checker, and the panel on the page. [docs/WRONG_TURNS.md](docs/WRONG_TURNS.md). This is not a reproduction of the Anthropic Institute essay, and it is not a test of research taste.

10. **Training-speed harness — done.** The baseline and the faster variant above. [docs/TRAINING_SPEED.md](docs/TRAINING_SPEED.md). This is not a reproduction of the Anthropic Institute essay or of the note linked from that file.

9. **Recursive prompts with an Ada checker — done.** The state blob, the checker, four recorded chains on the page, and a native caller that stays offline unless the user supplies a key. [docs/RECURSIVE_PROMPTS.md](docs/RECURSIVE_PROMPTS.md). This is not a reproduction of [recursive_llm](https://github.com/andyk/recursive_llm). That repository has no license. Nothing here was copied from it.

8. **Weight-space programming — done.** The weight text, the hand-written XOR net, and the workbench on the page. [docs/WEIGHT_SPACE.md](docs/WEIGHT_SPACE.md). This is not a reproduction of the [post](https://rikiyat.github.io/blog/weight-space-programming/) that suggested it.

7. **SPARK proofs of the kernels — done.** `AI_Amplifier.Tensors`, at the levels in the proof status table. The MLP, the tokenizer, and attention are still plain Ada.

6. **Contributor How-To docs — done.** `docs/HOWTO.md`, this leaky ReLU kernel, `CONTRIBUTING.md`, and the issue and pull-request templates. CI job `how-to steps` runs the guide's command list.

5. **Byte-level BPE tokenizer and one transformer attention block — done.** The tokenizer and the block above, native tests including the hand-computed pass, and the token panel.

4. **Tiny trainable MLP, live in the browser — done.** The network above, native tests including a finite-difference gradient check, and the training panel.

3. **Core tensor and maths (plain Ada) — done.** `Vector` and `Matrix`, the kernels above, native tests, and the 3 by 3 panel.

2. **Splash and live page — done.** One HTML file, Ada in WebAssembly, JavaScript draws. Version badge, F9 feedback, crash report, Pages from the workflow.

1. **Repo skeleton — done.** Crate, stamp, native hello, wasm target, placeholder page.
