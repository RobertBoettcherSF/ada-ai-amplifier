# Status

## Items

The label on each line is the one `STATUS` prints for this tree. `proved` means that item's own GNATprove run finished with unproved 0 and a positive check count on the named unit. `tested` means the checks named in that row passed, and the row says why that is not a proof. `unchecked` means neither. The summary is **proved 13 of 20, tested 7, unchecked 0**.

1. **proved.** Repo skeleton: crate, visible stamp, native hello, and the WebAssembly target (`AI_Amplifier.Version`).
2. **tested.** Splash and live page: Ada moves the points, and JavaScript plots them.
3. **proved.** Tensor kernels and a 3 by 3 demo (`AI_Amplifier.Tensors`; the page wrappers are outside that run).
4. **tested.** Tiny trainable MLP: eight tanh units, one sigmoid output, gradient descent, in the browser.
5. **tested.** Byte-level BPE tokenizer and one causal attention block, forward only.
6. **tested.** Contributor How-To, and the leaky ReLU kernel that guide adds.
7. **proved.** SPARK proof of the tensor kernels, in a second run of `AI_Amplifier.Tensors`.
8. **tested.** Weight text, a hand-written XOR net, and one-weight edits on the page.
9. **proved.** Fibonacci state blob and step rule (`AI_Amplifier.Chain_Rule`); `--ask` is tested against a stand-in model. No real model is called, so real-model behaviour stays unchecked.
10. **tested.** Training-speed harness for the XOR trainer.
11. **proved.** Four recorded wrong turns and a next-step verdict (`AI_Amplifier.Trace_Rule`); `--ask` is tested against a stand-in model. No real model is called, so real-model behaviour stays unchecked.
12. **proved.** Twenty-task benchmark audit with five planted breaks (`AI_Amplifier.Audit_Rule`).
13. **proved.** Accept/reject gate (`AI_Amplifier.Reward_Rule`); the float scores stay tested.
14. **tested.** One fixed solver under four harnesses; `--ask` is tested against a stand-in model. No real model is called, so real-model behaviour stays unchecked.
15. **proved.** Step-grade rule (`AI_Amplifier.Step_Rule`); recomputing the values stays tested.
16. **proved.** Lock-compare rule (`AI_Amplifier.Lock_Rule`); a fingerprint still does not prove the spec.
17. **proved.** Agreement count (`AI_Amplifier.Agree_Rule`); agreement still does not prove either checker.
18. **proved.** Label rule (`AI_Amplifier.Label_Rule`). `AI_Amplifier.Status` reads the logs and is not in that run.
19. **proved.** Reasoning summaries checked against the steps (`AI_Amplifier.Summary_Rules`). The summaries were written here.
20. This README. It is not a built Ada program, so `STATUS` does not label it.
29. **proved.** Fixed-point neuron and layer (`AI_Amplifier.Neuron`). The weighted sum is the exact sum. The page wrapper is outside that run.

The longer account of each item is in the sections below and in `docs/`.

## Checking status

`STATUS` is the report `bin/status_cli` prints from the
GNATprove summary, the test logs, the locked specs, and the
item-17 agreement counts. CI fails if that text changes.
The summary on this tree is **proved 13 of 20, tested 7, unchecked 0**. CI also fails if a built `item_NN.adb` main
has no row in that file.

| Item | Label | Evidence |
|---|---|---|
| 1 Repo skeleton | proved | gnatprove proof/item_01.out summary 18 flow 4 provers 14 unproved 0; unit ai_amplifier-version 3/3 checks 14; spec item_01 pass asserts 5; check-version ok |
| 2 Splash and live page | tested | item_02 cases 9 spec pass; not proved: the splash is a drawing and is not a proof target |
| 3 Core tensor and maths | proved | gnatprove proof/item_03.out summary 414 flow 36 provers 378 unproved 0; unit ai_amplifier-tensors 30/30 checks 378; not in this run: ai_amplifier-tensors-demo, ai_amplifier-tensors-leaky_demo; spec item_03 pass asserts 15 |
| 4 Tiny trainable MLP | tested | mlp_test cases 185 spec item_04 pass asserts 19; not proved: gradient descent on float weights is not a proof target |
| 5 Tokenizer and attention | tested | attention_test cases 48 spec item_05 pass asserts 20; not proved: the tokenizer and the attention block are not a proof target |
| 6 How-To and leaky ReLU | tested | item_06 cases 17 spec pass; tensors_test cases 67; not proved: the how-to is a document and the leaky demo is not analyzed |
| 7 SPARK proofs of the kernels | proved | gnatprove proof/item_07.out summary 414 flow 36 provers 378 unproved 0; unit ai_amplifier-tensors 30/30 checks 378; spec item_07 pass asserts 24 |
| 8 Weight-space programming | tested | mlp_test cases 185 spec item_08 pass asserts 27; not proved: weight-file checks run with the program and are not proved |
| 9 Recursive prompts | proved | gnatprove proof/item_09.out summary 6 flow 3 provers 3 unproved 0; unit ai_amplifier-chain_rule 3/3 checks 3; recurse_test cases 37 spec item_09 pass asserts 15; tested against a stand-in model: recurse_cli --ask used RECURSE_LLM_URL, RECURSE_LLM_KEY, and RECURSE_LLM_MODEL; ask_standin cases 36; no real model is called; real-model behaviour stays unchecked |
| 10 Training-speed harness | tested | mlp_test cases 185 spec item_10 pass asserts 18; not proved: a measured training time is not a proof |
| 11 Wrong-turn traces | proved | gnatprove proof/item_11.out summary 15 flow 4 provers 11 unproved 0; unit ai_amplifier-trace_rule 4/4 checks 11; traces_test cases 4 spec item_11 pass asserts 22; tested against a stand-in model: traces_cli --ask used TRACES_LLM_URL, TRACES_LLM_KEY, and TRACES_LLM_MODEL; ask_standin cases 36; no real model is called; real-model behaviour stays unchecked |
| 12 Benchmark audit | proved | gnatprove proof/item_12.out summary 2 flow 1 provers 1 unproved 0; unit ai_amplifier-audit_rule 2/2 checks 1; audit_test cases 13 spec item_12 pass asserts 11 |
| 13 Reward hacking | proved | gnatprove proof/item_13.out summary 4 flow 2 provers 2 unproved 0; unit ai_amplifier-reward_rule 3/3 checks 2; proved for the accept/reject gate; reward_test cases 9 spec item_13 pass asserts 43; not proved: the two graders score float nets and are not proved |
| 14 Harness comparison | tested | harness_test cases 406 spec item_14 pass asserts 19; tested against a stand-in model: harness_cli --ask used HARNESS_LLM_URL, HARNESS_LLM_KEY, and HARNESS_LLM_MODEL; ask_standin cases 36; no real model is called; real-model behaviour stays unchecked; not proved: the harness schedule is not a proof target |
| 15 Checked steps | proved | gnatprove proof/item_15.out summary 8 flow 4 provers 4 unproved 0; unit ai_amplifier-step_rule 5/5 checks 4; proved for the step-grade rule; steps_test cases 16 spec item_15 pass asserts 10; not proved: a step grade recomputes values and is not a proof |
| 16 Locked statements | proved | gnatprove proof/item_16.out summary 11 flow 2 provers 9 unproved 0; unit ai_amplifier-lock_rule 3/3 checks 9; proved for the lock-compare rule; check-locked cases 17 spec item_16 pass asserts 14; not proved: a fingerprint detects an edit and does not prove the spec |
| 17 Second checker | proved | gnatprove proof/item_17.out summary 9 flow 2 provers 7 unproved 0; unit ai_amplifier-agree_rule 4/4 checks 7; proved for the agreement count; recheck_test agree 44 of 44, 22 of 22, 12 of 12 spec item_17 pass asserts 18; not proved: agreement of two checkers is not a proof of either |
| 18 Checking status | proved | gnatprove proof/item_18.out summary 6 flow 3 provers 3 unproved 0; unit ai_amplifier-label_rule 4/4 checks 3; proved for the label rule; spec item_18 asserts 64; not in this run: ai_amplifier-status; not proved: AI_Amplifier.Status is plain Ada and is not a proof target |
| 19 Reasoning summary | proved | gnatprove proof/item_19.out summary 22 flow 7 provers 15 unproved 0; unit ai_amplifier-summary_rules 6/6 checks 15; summary_test cases 36 spec item_19 pass asserts 22; not in this run: ai_amplifier-summary |
| 29 Fixed-point neuron | proved | gnatprove proof/item_29.out summary 61 flow 8 provers 53 unproved 0; unit ai_amplifier-neuron 5/5 checks 53; proved for the exact weighted sum; neuron_test cases 31 spec item_29 pass asserts 16; not in this run: ai_amplifier-neuron-demo |

The summary line is `proved 13 of 20, tested 7, unchecked 0`.
It counts items 1 through 19 and item 29. Item 18 is proved for the label rule. Item 19 is proved. Item 29 is proved for the exact weighted sum. Tested is not proved. Items 9, 11, and 14
run `--ask` against a stand-in model. No real model is called, so
real-model behaviour stays unchecked. That does not change the
proved label. The page reads the same file. JavaScript copies the cells.
[docs/CHECKING_STATUS.md](CHECKING_STATUS.md) is the longer
account, including the licence note. Nothing from that
repository was copied.
