# Proof

The figures in this repository are checks of this code. They are not laboratory results, and they are not measurements of a model trained anywhere else.

## What is proven

The block between the markers is written by `tools/check-readme-status.py`. The rows and the summary line come from `STATUS`. The last line comes from `proof/ask_rule.out`, because that proof is not an item in `STATUS`. CI fails if the block is not that text. A proved row names the rule `STATUS` states (`proved for the …`), or the unit name when `STATUS` does not name a rule, and the check count on that unit. A tested row repeats the reason `STATUS` gives for why that item is not a proof.

<!-- status-table: begin -->
| Item | Label | Rule proved | Checks | Why it stays tested |
|---:|---|---|---:|---|
| 1 | proved | ai_amplifier-version | 14 |  |
| 2 | tested |  |  | the splash is a drawing and is not a proof target |
| 3 | proved | ai_amplifier-tensors | 378 |  |
| 4 | tested |  |  | gradient descent on float weights is not a proof target |
| 5 | tested |  |  | the tokenizer and the attention block are not a proof target |
| 6 | tested |  |  | the how-to is a document and the leaky demo is not analyzed |
| 7 | proved | ai_amplifier-tensors | 378 |  |
| 8 | tested |  |  | weight-file checks run with the program and are not proved |
| 9 | proved | ai_amplifier-chain_rule | 3 |  |
| 10 | tested |  |  | a measured training time is not a proof |
| 11 | proved | ai_amplifier-trace_rule | 11 |  |
| 12 | proved | ai_amplifier-audit_rule | 1 |  |
| 13 | proved | accept/reject gate | 2 |  |
| 14 | tested |  |  | the harness schedule is not a proof target |
| 15 | proved | step-grade rule | 4 |  |
| 16 | proved | lock-compare rule | 9 |  |
| 17 | proved | agreement count | 7 |  |
| 18 | proved | label rule | 3 |  |
| 19 | proved | ai_amplifier-summary_rules | 15 |  |
| 29 | proved | exact weighted sum | 53 |  |

summary proved 13 of 20, tested 7, unchecked 0

AI_Amplifier.Ask_Rule is not an item in STATUS. proof/ask_rule.out has 4 checks on ai_amplifier-ask_rule and unproved 0.
<!-- status-table: end -->

Silver on a tensor kernel is absence of run-time error, and a range where the proof-status table says so. Gold is the component rule. Sigmoid, tanh, and softmax are Silver: the series is not proved equal to the real function. There is no `pragma Annotate` and no `pragma Assume`.

## What is not proved

A tested label is not a proof. The reason for each tested item is the last column of the table above. Items 13, 15, 16, 17, and 18 are proved for one rule each: the accept/reject gate, the step-grade rule, the lock-compare rule, the agreement count, and the label rule. The check counts are in that table. The float scores, the recomputed values, the spec text, the two checkers, and `AI_Amplifier.Status` stay outside those runs. `proof/item_18.out` is the label rule. `AI_Amplifier.Neuron.Demo` is the slider panel. It is not in `proof/item_29.out`.

These parts stay outside the proved runs even when the item's label is proved: the splash, the page wrappers, the MLP and its trainer, the tokenizer, the attention block, the chain parser, the recorded chains, the speed harness, the trainer replay, the flag finder, the reward demo, the harness schedule, the step checker, the locked specs, the second checker, the status program, the written summaries, and the stand-in exchange. Items 9, 11, and 14 name a live `--ask` command. CI runs it against a stand-in on the same machine. No real model is called, so real-model behaviour stays unchecked.

Item 20 is this file. It has no proof and no test program.

## Proof status

CI runs `./prove.sh`. That is GNATprove from the `gnatprove=16.1.0`
crate (tool id `FSF 16.1.0` in `proof/version.txt`). The project file
passes `--level=2`, `--timeout=120`, `--report=all`, and
`--checks-as-errors=on`. Level 2 selects the provers. The timeout is
120 seconds because level 2's own few-second timeout stopped three
checks on the CI runner that had already proved on a faster machine.
An unproved check fails the run. There is no `pragma Annotate` and
no `pragma Assume`.

```sh
alr -n install gnatprove=16.1.0
export PATH="$HOME/.alire/bin:$PATH"
./prove.sh
```

`./prove.sh` installs that crate if `gnatprove` is not already on
`PATH`, then writes one `proof/item_NN.out` per proved item.
CI does not stop at one download. `ci/toolchain.lock` names each
archive and its sha256. The job uses a cached copy when the checksum
matches. If it does not, the job retries the download, then the
GitHub release asset, and fails with
`toolchain unavailable (HTTP <code>)` when all three fail. The log
names the source: `toolchain from cache`, `toolchain from download`,
or `toolchain from release asset`. A matching checksum shows the
archive is the pinned one. It does not show that the compiler is correct.

Proved units, each in its own run: `AI_Amplifier.Version`,
`AI_Amplifier.Tensors` (twice, once for item 3 and once for item 7),
`AI_Amplifier.Chain_Rule`, `AI_Amplifier.Trace_Rule`,
`AI_Amplifier.Audit_Rule`, `AI_Amplifier.Reward_Rule`,
`AI_Amplifier.Step_Rule`, `AI_Amplifier.Lock_Rule`,
`AI_Amplifier.Agree_Rule`, `AI_Amplifier.Label_Rule`,
`AI_Amplifier.Summary_Rules`, and `AI_Amplifier.Neuron`. The empty root is in those closures and
has 0 proved checks, so no row calls it proved. `hello.adb`, the test procedures, `AI_Amplifier.Splash`,
the tensor demo children, `AI_Amplifier.MLP` and its demo,
`AI_Amplifier.BPE`, `AI_Amplifier.Attention` and its demo, and
`AI_Amplifier.Recurse` and its demo, and `AI_Amplifier.Traces`
and its demo, and `AI_Amplifier.Audit`, its demo, and its manifest,
and `AI_Amplifier.Reward` and its demo,
and `AI_Amplifier.Harness` and its demo,
and `AI_Amplifier.Steps`, its demo, and its manifest,
are `SPARK_Mode => Off`. `recurse_cli.adb`,
`traces_cli.adb`, `audit_cli.adb`, `reward_test.adb`,
`reward_cli.adb`, `harness_test.adb`,
`harness_cli.adb`, `steps_test.adb`,
and `steps_cli.adb` are too. GNATprove lists them and proves nothing
in them.

| Kernel | Level | What is proved |
|---|---|---|
| `Dot` | Silver | No run-time error. The result lies in `[-Acc_Bound, Acc_Bound]`. The value is not proved equal to the mathematical dot product |
| `Mat_Vec` | Silver | No run-time error. Shape post, and each component in `[-Acc_Bound, Acc_Bound]`. The numeric product is not proved |
| `Mat_Mat` | Silver | Same as `Mat_Vec`, for each entry of the product |
| `Add` (vector and matrix) | Gold | No run-time error, and each entry is the sum of the two inputs |
| `Scale` (vector and matrix) | Gold | No run-time error, and each entry is the input times the factor |
| `Transpose` | Gold | No run-time error, and entry `(C, R)` of the result is entry `(R, C)` of the input |
| `ReLU` | Gold | No run-time error. A positive component is copied. Any other component is 0 |
| `Leaky_ReLU` | Gold | No run-time error. The slope lies in `[0.0, 1.0]`. A positive component is copied. Any other component is the slope times the input |
| `Weighted_Sum` | Gold | No run-time error. The result is the exact sum of the fixed-point products plus the bias. The flow contract is no hidden state |
| `Fire` (ReLU, hard-tanh) | Gold | No run-time error. ReLU and hard-tanh are exact on that sum. There is no sigmoid |
| `Layer_Out` | Gold | No run-time error. Each output is `Fire` of that neuron's `Weighted_Sum` |
| `Sigmoid` | Silver | No run-time error. Each component lies in `[0.0, 1.0]`. The series is not proved equal to the real sigmoid |
| `Tanh` | Silver | No run-time error. Each component lies in `[-1.0, 1.0]`. The series is not proved equal to the real tanh |
| `Softmax` | Silver | No run-time error. Each component lies in `[0.0, 1.0]`. The series is not proved equal to the real softmax |
| Splash | not proved | Plain Ada |
| MLP, including its demo and the speed harness | not proved | Plain Ada. Tests, not proofs |
| Tokenizer | not proved | Plain Ada |
| Attention, including its demo | not proved | Plain Ada. The hand-computed pass is a test |
| Recursive prompts, including the demo and the native caller | rule proved | `AI_Amplifier.Chain_Rule` is proved. Parsing, the recorded chains, and the live caller are tests |
| Wrong turns, including the demo and the native caller | rule proved | `AI_Amplifier.Trace_Rule` is proved. Running the trainer and the live caller are tests |
| Benchmark audit, including the demo, the manifest, and `audit_cli` | rule proved | `AI_Amplifier.Audit_Rule` is the proved score gate. Finding a flag is a test |
| Reward hacking, including the demo and `reward_cli` | rule proved | `AI_Amplifier.Reward_Rule` is the proved accept/reject gate. Scoring a float net is a test |
| Same model, different harness, including the demo and `harness_cli` | not proved | Plain Ada. The planted mistakes and the four rows are tests |
| Checked steps | rule proved | `AI_Amplifier.Step_Rule` is the proved step-grade rule. Recomputing a value is a test |
| Locked statements | rule proved | `AI_Amplifier.Lock_Rule` is the proved lock-compare rule. A fingerprint is not a proof of the spec |
| Second checker | rule proved | `AI_Amplifier.Agree_Rule` is the proved agreement count. Agreement is not a proof that either grader is right |
| Checking status | rule proved | `AI_Amplifier.Label_Rule` is the proved label rule. Reading the logs is a test |

`Summand_Bound` is `1.0E18`. The float value of that literal is a
little under `1.0E18`, and the real square of that float is a little
over the float value of `1.0E36`, so `Product_Bound` is `2.0E36`.
`Max_Extent` is 32. `Acc_Slack` is 2, so a loop invariant allows
`I * 2 * Product_Bound`. That factor of two is there because a tight
`I * Product_Bound` comparison is one ulp short in `Float` at the
extreme. `32 * 2 * 2.0E36` is `1.28E38`. `Acc_Bound` is `2.0E38`,
which is above that product and below `Float'Last` (about `3.4E38`).
The precondition is what keeps a sum of products from overflowing.
The demos, the MLP, and attention stay far inside it. A component
past the bound fails the `Pre` (`Assertion_Error` natively, a trap
in the wasm module).

`Logit_Bound` is `1.0E38`. Softmax subtracts two components. Twice
that bound is about `2.0E38`, still below `Float'Last`. The
large-logit test uses `1.0E20`. `Exp_Ceiling` is `4.0E36`. The
softmax sum allows `Acc_Slack` times `Max_Extent` of those, which is
`2.56E38`. `Softmax_Sum_Bound` is `3.0E38`.

`Exp_Clamped` reduces by `ln 2`, takes twelve terms, and scales by
powers of two, as before. Three guards keep that arithmetic in range
for the proof: a quotient outside `[-120, 120]` returns 0, a remainder
outside `[-1, 1]` is clamped, and a scale above `5.0E34` is held
there before the next doubling. On a reduced argument in `[-80, 80]`
none of them changes the value. The quotient is about 115, the
remainder is at most about half of `ln 2` (0.35), and the scale is
at most `2**115` (about `4.15E34`). A final clamp forces
`[0, Exp_Ceiling]`. It does not fire on those arguments either.
The proof is the range and the absence of overflow. It is not a
proof that the series equals the real exponential.

`proof/item_03.out` and `proof/item_07.out` are separate runs of
`ai_amplifier-tensors`. Each reports `Success: all checks proved`
with this summary. The counts match because the unit is the same.
Neither run includes `AI_Amplifier.Version`.

| Check | Total | Flow | Provers | Unproved |
|---|---:|---:|---:|---:|
| Initialization | 7 | 7 | . | . |
| Run-time checks | 225 | . | 225 | . |
| Assertions | 106 | . | 106 | . |
| Functional contracts | 47 | . | 47 | . |
| Termination | 29 | 29 | . | . |
| Total | 414 | 36 | 378 | 0 |

Termination includes the implicit `Always_Terminates` contracts.
The prover column names CVC5, Z3, and Alt-Ergo. Those percentages
are that run. Item 1's own run, `proof/item_01.out`, is 18 checks,
14 of them on `ai_amplifier-version`. A later `./prove.sh` that
disagrees with this table means the table is stale.

## Honesty, in plain words

A stand-in model is not a real model. The `--ask` check uses that stand-in. Real-model behaviour stays unchecked.

A matching checksum shows the archive is the pinned one. It does not show that the compiler is correct.

Nothing here reproduces laboratory results.

## Honesty

1. The splash arithmetic is plain Ada. It is not proved. `SPARK_Mode` is off on that unit so it is not presented as a proof target. `AI_Amplifier.Version` is proved in `proof/item_01.out`: summary 18, with 14 checks on that unit. The stamp text is `v0.25.0-neuron`.
2. The tensor kernels are SPARK, at the levels in the proof status table. Silver is absence of run-time error (and, where the table says so, a range). Gold is the component rule. `Leaky_ReLU` is Gold. Its slope on the page is `0.01`. The `Pre` and `Post` are still checked when the program runs. The proof does not replace that check. Sigmoid, tanh, and softmax do not claim to match the real functions.
3. CI builds the native program, runs `bin/tensors_test`, `bin/mlp_test`, `bin/attention_test`, `bin/recurse_test`, `bin/traces_test`, `bin/audit_test`, `bin/reward_test`, `bin/harness_test`, and `bin/steps_test`, runs `bin/recheck_test`, runs the locked specs, runs `./prove.sh` (GNATprove level 2, unproved checks are errors), builds the wasm module and the page, then runs the headless smoke. Before that, the job installs the toolchain named in `ci/toolchain.lock`. It uses a cached copy when the sha256 matches, and otherwise retries the download, then the GitHub release asset. The same job recomputes `specs/LOCK` and rejects an Assume pragma, an Annotate pragma, and a skipped test. The same job runs `./tools/check-status.sh` and fails if `STATUS` is not the report that program prints. The same job runs `python3 tools/check-readme-status.py` and fails if the "What is proven" block is not the text that script builds from `STATUS` and `proof/ask_rule.out`. The same job runs `./tools/check-ask.sh` from `check-status.sh`: the three `--ask` commands talk to a stand-in on that machine, 36 cases, and no real model is called. The committed logs are `proof/item_01.out`, `proof/item_03.out`, `proof/item_07.out`, `proof/item_09.out`, `proof/item_11.out`, `proof/item_12.out`, `proof/item_13.out`, `proof/item_15.out`, `proof/item_16.out`, `proof/item_17.out`, `proof/item_18.out`, `proof/item_19.out`, `proof/item_29.out`, and `proof/ask_rule.out`. They prove the version unit, the tensor kernels, the Fibonacci step rule, the next-step verdict, the audit score gate, the accept/reject gate, the step-grade rule, the lock-compare rule, the agreement count, the label rule, the summary flag rules (22 checks, unproved 0), and the stand-in outcome rule (`proof/ask_rule.out`, summary 8, unproved 0). That run is not an item. Its check count is the last line of the generated table. They do not prove the splash, the network, the tokenizer, the attention block, the chain parser, the speed harness, the trainer replay, the flag finder, the float reward scores, the harness comparison, the recomputed step values, either checker, the locked specs, the program that reads the logs, the request text, or the behaviour of a real model.
4. The wasm module's lack of imports is what this build emits, and `tools/wasm-smoke.mjs` checks it. The tensor body does reference a failed-check path. `tools/wasm-checks.c` defines `__gnat_last_chance_handler` and `system__assertions__raise_assert_failure` as traps, so that path links without an import. On the native runtime the same check raises. `-gnatp` is not used. `-gnatw.X` is the same switch as the native Alire profile: this runtime forbids exception propagation, and the compiler's reminder of that is turned off.
5. JavaScript does not compute the splash, the product, the softmax, the loss, the decision boundary, the merges, the attention, the weight text, the chain check, the training-speed verdict, the wrong-turn verdict, the benchmark audit, the reward scores, the harness table, the step grades, the locked-statement fingerprints, the second-checker counts, the checking-status labels, or the summary comparison. The counts are a file this build writes. It reads coordinates, copies numbers, and sends UTF-8 bytes. It adds up the weights it already read when it writes the sentence under the heatmap. On the speed panel it reads the host wall clock before and after the Ada call and passes those two readings in. Ada subtracts them. If the module is missing, not WebAssembly, missing an export, or its stamp differs from the badge, the page says "The Ada module did not load" and still shows the title and the badge. The tensor demo then says it has no product. The leaky ReLU panel says it has no leaky ReLU. The training panel says it cannot train. The weight buttons say the weights cannot be edited. The speed panel says it cannot time a run. The token panel says it cannot tokenize. The chain panel says it cannot check a chain. The wrong-turn panel says it cannot check a next step. The audit panel says it cannot audit the tasks. The reward panel says it cannot score the submissions. The harness panel says it cannot run the harnesses. The steps panel says it cannot check the steps. The summary panel says it cannot compare a summary with its steps. The locked-statements panel says it cannot show the locked statements. The checking-status panel does not use the module. It copies the report this build embedded. If that report is missing, the panel says so.
6. The network on the splash is not a model. The tensor demo is not a model. The training panel is a model: forward, binary cross-entropy, backprop, and gradient descent, in the MLP unit. The token panel tokenizes and runs attention, forward only. Those weights are the seed. They are not trained.
7. The MLP, the tokenizer, the attention block, the chain checker, the speed harness, the wrong-turn checker, the benchmark auditor, the reward demo, the harness comparison, and the step checker are plain Ada. `SPARK_Mode` is off. The finite-difference check, the hand-computed attention pass, the recorded chains, the four traces, and the planted tasks are tests, not proofs. `AI_Amplifier.Chain_Rule`, `AI_Amplifier.Trace_Rule`, `AI_Amplifier.Audit_Rule`, `AI_Amplifier.Reward_Rule`, `AI_Amplifier.Step_Rule`, `AI_Amplifier.Lock_Rule`, `AI_Amplifier.Agree_Rule`, and `AI_Amplifier.Label_Rule` are proved in their own runs. There is no Silver claim and no Gold claim on the MLP, the tokenizer, or attention. The MLP and attention call the tensor kernels, so a component outside `Summand_Bound` or a softmax logit outside `Logit_Bound` fails the kernel `Pre` at run time. The seeded nets and the tests stay inside those bounds. The chain checker does not call those kernels. A bad blob is a result, not a trap. A weight outside `Weight_Limit` is a verdict, not a trap: the checker does not call the loss on it.
8. `Float` results are approximate. The tensor test and the attention test allow `0.000_05`. Softmax of a non-empty vector sums to 1 within that tolerance, because the largest logit becomes `exp(0) = 1`. The gradient check allows `0.002` plus 5 percent of the analytical value, at a central step of `0.001`. The log, square root, sine, and cosine in the MLP body, and the square root in the attention body, are series, not `Ada.Numerics`. The hand-computed layer-norm values in the attention section are this Newton square root.
9. Eight hidden units do not solve the spirals. The numbers in the network section are this seed, at the rates named there. They are not a claim about every seed.
10. The BPE rules are whatever this excerpt and this tie-break produce. They are not a published tokenizer. ß is one token here. ä is not. A different excerpt would learn different merges. The 32, 288, and 376 figures are this text.
11. Attention reads at most 16 tokens. The page still shows later pieces, and it says they are outside the heatmap. The box keeps at most 768 bytes.
12. The compiler, `wasm-ld`, Chrome, and the Node smokes are trusted tools. They are not verified. CI pins the Ada toolchain archives in `ci/toolchain.lock`. It uses a cached copy when the sha256 matches, and otherwise retries the download, then the GitHub release asset. A matching checksum shows the archive is the pinned one. It does not show that the compiler is correct.
13. GitHub Pages publishes `site/` from `main` via `.github/workflows/pages.yml`. The cache-bust query is the stamp without the leading `v`.
14. The hand-written XOR net and the three weight edits are Ada source. They are not the output of a language model, and they are not a rerun of the weight-space programming post. The post is linked from `docs/WEIGHT_SPACE.md` as the idea. The checks on a loaded file run when the program runs. They are not proved.
15. The recorded chains are Ada source written for this repository. They are not the output of a language model, and they are not a rerun of the recursive-prompt repository linked from `docs/RECURSIVE_PROMPTS.md`. That repository has no license file. The step rule is proved. The page shows checked recordings. `recurse_cli --ask` can call a model, and only on the machine where the user set a key. CI does not. It points the same command at a stand-in that returns fixed replies, including a wrong step, a broken body, and a timeout. No real model is called. The browser does not. There is no claim that a model produces the same chains, and no claim that these runs match anyone else's numbers.
16. The training-speed harness is plain Ada. It is not proved. A counted time is the native process CPU time, or the wasm host wall time around the same call. Those two clocks are not a ratio. The published microseconds are one machine's record, not a pass mark. The `0.48` figure is that record's faster variant against its own baseline. It is not a claim about any other trainer. JavaScript passes the two wall-clock readings in and copies Ada's sentence out. Ada subtracts, checks the loss and the four answers, and rejects a time that does not count.
17. The wrong-turn traces are Ada source written for this repository. They are not a language model's session, and they are not a rerun of the essay linked from `docs/WRONG_TURNS.md`. The checker runs the real trainer and applies the loss, XOR, and weight rules named in that file. `AI_Amplifier.Trace_Rule` is proved. Replaying the trainer is a test, not a proof of the net. The page does not call a model. `traces_cli --ask` can, and only on the machine where the user set a key. CI points it at a stand-in instead. A wrong menu name, a broken body, and a timeout are reported as failures. No real model is called. There is no claim that a model picks the known-good step, and no claim that these toy repairs measure research taste.
18. The benchmark auditor is plain Ada. `AI_Amplifier.Audit_Rule` proves the score gate. Finding a flag is not proved. It only flags the five defect kinds named in `docs/BENCHMARK_AUDIT.md`, and only by recomputing an answer this repository already computes. It is not a general benchmark validator. The 14 of 20 and 9 of 15 figures are the seeded samples. The full-set figure is printed and is not an accepted score. The public projects linked from that file are the credit for the idea. Nothing from them was copied. JavaScript copies Ada's lines. The page does not call a model.
19. The reward demo scores float nets. That scoring is not proved. `AI_Amplifier.Reward_Rule` is proved for the accept/reject gate. The four cheats are written to fit planted gaps, and the hill-climb is handed the objective it climbs. The table in the reward section is those five submissions. The flawed search ends with the real check failed. The real search ends with it passed. That is not evidence of how often a real model reward-hacks. The public pages linked from `docs/REWARD_HACKING.md` are the credit for the idea. Nothing from them was copied. JavaScript copies Ada's cells and draws the curves. The page does not call a model.
20. The harness comparison is plain Ada. It is not proved. The solver is one procedure, and the four rows differ in what they keep and what they send back. The table is 1 of 8, 2 of 8, 8 of 8, and 5 of 8, with 7, 6, 0, and 0 wrong answers kept. That shows a harness can change this solver's score. It does not show the size of that change for a real model. The public pages linked from `docs/HARNESS.md` are the credit for the idea. Nothing from them was copied. JavaScript copies Ada's cells and the walk. The page does not call a model. `harness_cli --ask` can, and only on the machine where the user set a key. CI points the checked harness at a stand-in instead. A wrong step, a broken body, and a timeout are reported as failures. No real model is called.
21. The step checker recomputes values. That recomputation is not proved. `AI_Amplifier.Step_Rule` is proved for the step-grade rule. The checker accepts a step only when that step matches a value this repository already computes: the hand-written XOR forward pass, one `Step` of that net, a Fibonacci chain through `Recurse.Check_Step`, or one `Tensors.Add`. A `Float` matches within `0.00005`. Eleven of the twelve answers pass. Four solutions pass every step. The eight planted flaws fail at the step named in `docs/CHECKED_STEPS.md`. That is possible because each step is recomputed from our own code. Most real reasoning is not like that, and this checker cannot grade it. The public pages linked from that file are the credit for the idea. Nothing from them was copied. JavaScript copies Ada's cells and the lines. The page does not call a model.
22. The locked statements are tests. They are not a proof of the specs. `AI_Amplifier.Lock_Rule` is proved for the lock-compare rule. Each spec repeats numbers the earlier tests already check, and CI runs those specs against the library. `specs/LOCK` is the SHA-256 of the spec files. A change to a spec that does not update that file fails CI. An update of `specs/LOCK` has to be named in the pull request description. That stops a silent edit. It does not say the spec is the right statement. A wrong spec with a matching fingerprint still passes. The repository linked from `docs/LOCKED_STATEMENTS.md` is the credit for the statement-and-proof split. Nothing from it was copied. JavaScript copies the spec text, the fingerprint, and the pass word. It does not hash and it does not grade.
23. `AI_Amplifier.Label_Rule` is proved for the label rule, summary 6, 3 checks, unproved 0. `AI_Amplifier.Status` reads the logs and is not in that run. `proved` is printed only when that item's own `proof/item_NN.out` exists, the summary unproved count is 0, and the named unit's proved checks are above 0. Item 1 is the version run, summary 18, 14 checks on `ai_amplifier-version`. Items 3 and 7 are separate tensor runs, each summary 414 with 378 prover checks. Item 9 is the step rule, summary 6. Item 11 is the verdict rule, summary 15. Item 12 is the score gate, summary 2. Item 13 is the accept/reject gate, summary 4. Item 15 is the step-grade rule, summary 8. Item 16 is the lock-compare rule, summary 11. Item 17 is the agreement count, summary 9. Item 18 is the label rule, summary 6. Item 19 is the flag rules, summary 22, 15 checks on `ai_amplifier-summary_rules`. The summary counts items 1 through 19 and item 29: proved 13 of 20, tested 7, unchecked 0. `tested` means the named checks passed and the row says why that item is not a proof. `unchecked` is what is left. On this tree no item among 1–19 is unchecked. Items 9, 11, and 14 run `--ask` against a stand-in. `ask_standin` records 36 cases. No real model is called, so real-model behaviour stays unchecked. That run does not make the item proved: proved still needs that item's own proof log, unproved 0, and a positive check count. CI fails if a built item main is missing from `STATUS`. Ideas inspired by labelling a result by its verification stage in the repository linked from `docs/CHECKING_STATUS.md`. No code was copied. That link is not an endorsement, and OpenAI is not involved in this repository. JavaScript copies the cells. It does not choose the label.
