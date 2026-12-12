# Coverage-Driven Agents SKILLs

> **A software-engineering workflow that makes AI coding agents prove completeness—not merely produce code.**

[License and copyright](LICENSE.md)

Coverage-Driven Agents SKILLs connects requirements, specifications, project facts, implementation, review, executable checks, verification environments, and delivery into one maintainable closed loop.

Most AI coding workflows can produce a plausible patch. They are much weaker at answering the questions that determine whether the work is actually complete:

- Did the agent understand the full requirement?
- Did it find every relevant API, command, job, consumer, worker, script, thread, and coroutine?
- Did it account for important tables, fields, constraints, state transitions, and side effects?
- Did it cover behavior combinations that change the business conclusion?
- Can the tests detect an incorrect implementation, or does the runner merely turn green?
- Were the checks actually executed in the intended verification environment?
- What remains uncovered, blocked, uncertain, or dependent on a product decision?

Use the specifications and actual code to identify what needs coverage. Record the coverage and what each check proves in C/J, then use runner output and logs to verify the current execution.

The goal is not more documents, more tests, or more agent activity. The goal is **trustworthy coverage**.

## Why this project exists

Code generation is no longer the hardest problem in AI-assisted development. The ultimate bottleneck is **verification**.

An agent can produce thousands of lines of plausible code in minutes, yet still struggle to prove that it understood the whole requirement, found every affected execution path, covered the important data and behavior combinations, and actually exercised the production code that carries the business rule. A green test suite may only mean that the tests which happened to exist have passed. It says nothing about requirements that were never written, entrypoints that were never discovered, assertions that observed the wrong result, or tests that silently executed zero relevant cases.

Real-world evidence shows why generation speed alone is not enough:

- In GitHub's controlled experiment, developers using Copilot completed a bounded JavaScript HTTP-server task **55% faster**. That is a real generation advantage—but the task also had fixed instructions and an automated correctness suite, exactly the verification structure that open-ended project work often lacks. [GitHub research](https://github.blog/news-insights/research/research-quantifying-github-copilots-impact-on-developer-productivity-and-happiness/)
- METR randomized 246 tasks performed by experienced developers in mature repositories. Developers believed AI had made them about **20% faster**, while measured completion time was actually **19% longer**. Fast-looking progress did not translate into faster verified completion. [METR study](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/)
- Google's 2024 DORA research associated each 25% increase in AI adoption with an estimated **1.5% reduction in delivery throughput** and **7.2% reduction in delivery stability**. DORA explicitly pointed back to small batches and robust testing: producing code faster does not automatically make delivery safer. [DORA report](https://dora.dev/research/2024/dora-report/2024-dora-accelerate-state-of-devops-report.pdf)
- GitClear analyzed **153 million changed lines** and reported rising copy/paste activity and code churn, with 2024 churn projected at roughly twice its 2021 level. This observational study does not prove that AI alone caused the change, but it illustrates the maintainability risk when code production grows faster than consolidation and review. [GitClear report](https://gitclear-public.s3.us-west-2.amazonaws.com/Coding-on-Copilot-2024-Developer-Research.pdf)
- Veracode tested more than 100 models across four languages and found known security flaws in **45% of generated-task outputs**. The report also notes that it measured security rather than full functional correctness—another reminder that code which compiles or passes one class of checks is not fully verified. [Veracode report](https://www.veracode.com/wp-content/uploads/October-2025-GenAI-Code-Security-Report-Update.pdf)

This becomes harder in real projects. Business behavior is distributed across APIs, database tables, background jobs, queues, workers, scripts, external services, caches, permissions, retries, and recovery paths. The verification environment may be incomplete, shared state may pollute evidence, mocks may bypass the production responsibility point, and an agent may not even know what it failed to inspect.

Coverage-Driven Agents SKILLs turns verification from an informal final step into a maintained engineering system. It establishes what the project contains, defines what correct means, maps that scope to executable Checks, runs them in a controlled environment, reviews whether they would catch the wrong implementation, and keeps every uncovered or unverifiable range visible.

The ambition is simple: AI should not merely generate a convincing change. It should be able to explain—and produce evidence for—why the change is complete and correct.

## Coverage at a glance / 覆盖闭环一图看懂

```mermaid
flowchart LR
    SPEC["Specifications and acceptance criteria<br/>规格与验收标准"]
    CODE["Implementation and unit tests<br/>实现与单元测试"]
    REVIEW["E/D/X/B coverage review<br/>按入口、数据、交接和代表行为查漏"]
    CHECKS["C: Functional Checks<br/>J: Execution journeys<br/>功能检查与执行旅程"]
    RUN["Runner in the registered environment<br/>在登记环境中执行"]
    EVIDENCE["Current results and logs<br/>本轮结果与日志"]
    GAPS["Coverage gaps, environment gaps, and pending decisions<br/>覆盖缺口、环境缺口与待确认事项"]

    SPEC --> CODE
    SPEC --> REVIEW
    CODE --> REVIEW
    REVIEW --> CHECKS
    CHECKS --> RUN --> EVIDENCE
    REVIEW --> GAPS
    RUN --> GAPS
```

## Two coverage goals

### Specification coverage

Specifications must not merely describe isolated requirements. Together, they explain the real project: capabilities, entrypoints, roles, permissions, data, states, constraints, background execution, failures, retries, rollback, recovery, and behavior combinations that change the final result.

### Runnable Check coverage

Checks must be executable in the project's registered verification environment and capable of distinguishing correct behavior from incorrect behavior. C/J reference the relevant acceptance criteria or risks and describe what the check proves when needed. Find the test target, driver, and assertions through the runner by check ID. Read execution evidence from the current runner output or logs.

A green runner is execution evidence, not proof that the coverage or assertions are good.

## Four perspectives for coverage review

Coverage cannot be evaluated without first answering: **What does this project actually contain that needs to be specified and verified?**

### E — Execution entrypoints

Everything that can independently start business execution: HTTP/RPC endpoints, UI actions, CLI commands, scheduled jobs, message consumers, workers, listeners, callbacks, scripts, and independently running threads or coroutines.

### D — Data and constraints

Business-significant tables, fields, states, ownership, amounts, timestamps, required values, defaults, unique/idempotency/version constraints, sensitive fields, caches, indexes, files, object storage, and meaningful read/write locations. D is divided by independently explainable business constraints, not mechanically by every field.

### X — Execution relationships

Calls, task creation, event production and consumption, worker handoffs, shared-data handoffs, external calls, retries, recovery paths, and upstream/downstream contracts.

### B — Representative behavior

Representative conditions that change the business conclusion: state differences, object relationships, result combinations, execution order, query/write binding, intermediate-result consumption, repetition, recovery, and idempotency.

Select representative conditions that change an allow/deny decision, final data state, side effect, user-visible result, usable evidence, or failure and recovery path.

## Development loop

Update specifications, contracts, and Checks in their permanent paths on the Git development branch. Keep plans, specification approval, reviews, and handoffs in the conversation or PR.

For low-risk work, state the scope and completion criteria, update the affected permanent documents and Checks, then run the affected unit tests and Checks and review the change. For medium- and high-risk feature work:

1. Confirm the intended behavior and review the requirements and acceptance criteria (R/AC).
2. Plan the work and check the environment needed for key acceptance criteria and final verification.
3. Implement in steps, updating C/J and runner registration as needed. Before code review, run the project's standard unit tests for the changed modules and their direct dependencies and runnable Checks that lack valid evidence.
4. Review implementation completeness, test evidence, and code quality. Reuse valid execution evidence, rerun the affected scope where needed, and review Checks and acceptance as applicable.
5. Review and verify the final combination, including affected end-to-end journeys. Verify that the specifications, code, and Checks on the development branch match the accepted scope, then merge them together. Record delivery and remaining gaps in the conversation or PR.

Run the full suite when the developer or release gate requires it, a change may affect the whole project, or you cannot reliably bound its impact. See the [feature workflow](.agents/workflows/功能开发.md), [bug workflow](.agents/workflows/Bug修复.md), and [acceptance rules](.agents/skills/verify-craft/references/验收判定.md).

## Existing-project baseline

- **`specs-init`** groups entrypoints into features with independently observable outcomes. It restores or checks R/AC from code and runtime evidence, marks inferred current behavior, and records unresolved decisions. The lead agent allocates investigation around call chains, shared data, and workload, and selects review perspectives by batch.
- **`checks-init`** uses reliable existing criteria where available. It builds and runs missing C/J, tests, and runner entries in the verification environment. Send only the scope with missing criteria back for specification work or a decision. Work can continue where criteria are established.
- **`coverage-init`** combines environment checks, specification and Check baselines, full verification, and closeout. It reuses applicable evidence and reports the combined results in the conversation or PR.

The developer triggers initialization explicitly. Work can proceed in batches. Assess specification coverage, Check coverage, and the current execution result separately. See the [baseline workflow](.agents/references/铺底.md).

## Verification environment and runners

Run standard unit tests with the project's test tools. Run system Checks and journeys in the registered verification environment, with the necessary services, account permissions, data, observation points, and reset procedures. The runner or scheduler manages shared resources through resource-level scheduling or an environment-wide lock. A zero-test run cannot pass.

Start with the runner exit code and `CHECK-SUMMARY`. Use its log to find `CHECK-RESULT` by C/J ID and `CHECK-NOTE` for diagnostics. `PASS`, `PASS-SUBSTITUTE`, `FAIL`, and `BLOCKED` are Check results. A substitute proves only its declared scope. Use `BLOCKED` when an integrated Check still lacks required execution conditions after recovery or equivalent evidence has been tried. Runner errors and lock contention are reported separately. See the [runner protocol](.agents/skills/verify-craft/references/runner协议.md).

## Gaps remain visible

- `docs/覆盖缺口.md`: correct behavior is known, but specification or Check coverage is missing.
- `docs/验证环境/环境缺口.md`: a required service, dataset, account, permission, driver, observation, or reset capability is missing.
- `docs/待确认事项.md`: correct product behavior still requires a developer or product decision.

## Installation

```bash
bash install_agents_skill.sh /path/to/your/project
```

This installs:

```text
AGENTS.md
CLAUDE.md
GEMINI.md
.agents/
```

Preview without writing:

```bash
bash install_agents_skill.sh --dry-run /path/to/your/project
```

The installer prepares and verifies the new copy before replacing target files, and backs up previous workflow assets by default.

## Usage

Normal feature development:

```text
Implement feature X.
```

Bug fixing:

```text
Fix bug X.
```

Reconstruct an old-project specification baseline:

```text
Run specs-init for this project.
```

Build or repair the Check baseline:

```text
Run checks-init for this project.
```

Audit everything from environment to execution:

```text
Run coverage-init for this project.
```

## Design principles

### From code generation to engineering confidence

Generating code is easy. Knowing that the right behavior was understood, implemented, reviewed, and actually verified is the hard part. Coverage-Driven Agents SKILLs turns an AI-generated patch into a traceable engineering result:

```text
requirement → project fact → implementation → executable evidence
```

### Make invisible omissions measurable

Review entrypoints, data constraints, handoffs, and representative behavior from the specifications and actual code. Then check whether existing C/J exercise those scenarios and assert the expected outcomes.

### Specifications that explain the system, not just the ticket

A good specification does more than restate a request. It connects the request to roles, permissions, data, states, failures, background execution, and existing behavior. Future agents can understand the system instead of rediscovering it from scratch in every session.

### Tests that prove something, not runners that merely turn green

The workflow asks whether a Check drives the intended condition, passes through the real production responsibility point, observes the correct result, and fails when the implementation is wrong. Executed counts, runner behavior, mocks, fixtures, and assertions are reviewed so that “green” means evidence rather than ceremony.

### A controlled environment makes autonomous verification possible

Checks run in a registered verification environment with known services, accounts, representative data, reset procedures, substitutes, and resource isolation. The purpose is not merely to avoid production. It is to let agents safely and repeatedly run automated verification, reproduce failures, inspect data, and obtain comparable evidence without waiting for a developer to perform manual steps.

### Recover confidence in existing projects

Legacy projects rarely begin with complete specifications and a trusted test baseline. `specs-init`, `checks-init`, and `coverage-init` reconstruct the system from code, schemas, runtime entrypoints, data access, and existing tests—while preserving valid assets instead of rebuilding everything.

### Gaps remain visible without stopping all progress

Unknown product decisions, missing coverage, environment limitations, `FAIL`, and `BLOCKED` are recorded according to their real meaning. A local problem blocks only the affected scope. Verified work continues, while every unresolved area retains evidence and a clear recovery entrypoint.

### Quality compounds over time

Specifications, Checks, runners, and environment documentation are long-lived assets. Every completed task improves the next agent’s starting point, reduces repeated investigation, and makes future changes safer instead of accumulating more undocumented behavior.

### High coverage without process explosion

The workflow does not create one test per field, one agent per checklist item, or a full-project audit for every change. Equivalent checks are combined, existing evidence is reused, and daily development maintains only affected scope. Full reconstruction happens only when explicitly requested.

### Automation handles repetition; agents handle meaning

Scripts are better at identifier uniqueness, reference integrity, runner aggregation, and repeatable commands. Agents are better at understanding business conclusions, discovering hidden behavior, and judging whether evidence proves the specification. Each does the work it is suited for.

### Built to be used, not merely admired

Coverage is pursued as a direction, not imposed as an impossible gate. The workflow refuses false confidence without turning every imperfection into a reason to give up. Its value comes from being rigorous enough to build trust and practical enough to remain part of everyday development.

## Feedback from real-world use

If you use these skills in a real project, feedback about missing coverage, excessive process cost, unclear instructions, runner behavior, or verification failures is especially valuable. Contact: [helloyourself@gmail.com](mailto:helloyourself@gmail.com?subject=Coverage-Driven%20Agents%20SKILLs%20Feedback).

---

# 覆盖驱动的 Agent 开发流程

> **一套让 AI 编程 Agent 证明“做全了”，而不只是“写完了代码”的软件工程流程。**

[使用许可与版权说明](LICENSE.md)

Coverage-Driven Agents SKILLs 将需求、规格、项目事实、实现、Review、可执行 Checks、验证环境和交付收尾连接成一套可长期维护的闭环。

大多数 AI 编程流程擅长生成“看起来合理”的代码修改，却不能稳定回答：Agent 是否理解了完整需求？是否找到所有接口、任务、脚本、worker 和消费者？是否覆盖关键表、字段、状态、约束和副作用？测试能否在实现错误时真正失败？还有什么被遗漏？

从规格和实际代码找出待验证行为，将覆盖关系和证明范围记入 C/J。本轮实际执行结果和取证入口查 runner 输出或日志。

## 为什么会有这个项目

当大模型已经能够快速生成大量代码，AI 编程真正的终极难题就不再是“能不能写出来”，而是**如何验证它真的做对、做全了**。

Agent 可以在几分钟内生成数千行看起来合理的代码，却很难证明自己理解了完整需求、找到了所有受影响的执行路径、覆盖了关键数据和行为组合，并且测试确实经过了承担业务规则的生产代码。测试全绿可能只表示“刚好存在的那些测试通过了”，并不能发现从未写进规格的需求、从未被扫描到的入口、观察错结果的断言，或者实际执行数量为零的假绿。

一些公开研究已经展示了“写得快”和“交付可信”之间的落差：

- GitHub 的受控实验中，使用 Copilot 的开发者完成一个边界明确的 JavaScript HTTP 服务任务时快了 **55%**。这个速度提升是真实的，但该实验同时提供了固定需求和自动正确性测试——恰恰是开放式真实项目经常缺失的验证结构。[GitHub 研究](https://github.blog/news-insights/research/research-quantifying-github-copilots-impact-on-developer-productivity-and-happiness/)
- METR 让熟悉成熟开源项目的开发者随机完成 246 个真实任务。开发者主观认为 AI 让自己快了约 **20%**，实测完成时间却增加了 **19%**。看起来推进很快，不等于更快得到经过验证的完成结果。[METR 研究](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/)
- Google 2024 年 DORA 研究发现，AI 使用率每增加 25%，交付吞吐量估计下降 **1.5%**，交付稳定性估计下降 **7.2%**。DORA 特别重新强调了小批次和健壮测试：代码生成更快，不会自动让交付更安全。[DORA 报告](https://dora.dev/research/2024/dora-report/2024-dora-accelerate-state-of-devops-report.pdf)
- GitClear 分析了 **1.53 亿行代码变更**，观察到复制粘贴和代码 churn 上升，2024 年 churn 预计约为 2021 年的两倍。这项观察性研究不能证明变化全部由 AI 导致，但它展示了代码产出速度超过重构、合并和 Review 能力时，项目如何逐渐形成维护负担。[GitClear 报告](https://gitclear-public.s3.us-west-2.amazonaws.com/Coding-on-Copilot-2024-Developer-Research.pdf)
- Veracode 测试了四种语言、100 多个模型，发现 **45% 的生成任务结果包含已知安全缺陷**。报告同时说明它只评估安全性，没有证明完整的功能正确性——能编译、能运行或通过一类检查，都不等于已经完成验证。[Veracode 报告](https://www.veracode.com/wp-content/uploads/October-2025-GenAI-Code-Security-Report-Update.pdf)

真实互联网项目让验证更加困难。业务分散在接口、数据库表和字段、定时任务、队列、worker、脚本、外部服务、缓存、权限、重试和恢复链路中。验证环境可能不完整，共享数据可能污染证据，mock 可能绕过真正的生产责任点，而大模型甚至不知道自己还有哪些地方没有检查。

Coverage-Driven Agents SKILLs 把验证从开发末尾的一次临时动作，变成一套可长期维护的工程系统：先确定项目到底有什么需要覆盖，再用规格说明什么才是正确结果，把范围映射成可运行 Checks，在受控环境中实际执行，Review 这些检查能否拦住错误实现，并让所有尚未覆盖或暂时无法验证的范围持续可见。

它追求的不是让 AI 生成一份更像样的修改，而是让 AI 能够说明并拿出证据：为什么这次修改是正确的、完整的。

## 两个覆盖目标

### 规格覆盖

规格不仅要说清单条需求，还要能共同解释整个项目：能力、入口、角色、权限、数据、状态、约束、异步交接、失败、重试、回滚、恢复，以及会改变最终结论的行为条件。

### 可运行 Checks 覆盖

Checks 不能只是测试文件或文档里的一行。它们必须能在项目登记的验证环境中执行，并能区分正确行为和错误行为。runner 变绿只是执行证据，不能替代覆盖 Review、断言 Review 和规格对账。

## 覆盖复查的四个视角

- **E—执行入口：** API、页面、CLI、定时任务、消息消费者、worker、脚本、线程和协程等能独立开始业务执行的位置。
- **D—数据与约束：** 数据库表和关键字段、状态、归属、金额数量、唯一性、幂等、版本、时间、缓存、索引、文件及全部有意义的读写点。
- **X—执行关系：** 入口间调用、任务和事件的生产消费、worker 交接、共享数据交接、外部调用和重试恢复。
- **B—代表行为**。 会改变业务结论的状态、对象关系、结果组合、执行顺序、中间结果消费、重复执行和失败恢复。

选择会改变允许或拒绝、数据终态、外部副作用、用户可见结果、后续可用证据，或进入不同失败、恢复和幂等分支的代表条件。

## 日常开发闭环

在 Git 开发分支的正式路径直接维护规格、契约和 Checks。方案、定稿、复查意见和交接留在会话或 PR。

低档改动写清范围和完成条件，维护受影响的永久文档和 Checks，运行受影响的单测和 Checks，由主 agent 自查。中高档功能开发按以下阶段推进。

1. 确认预期行为，复查需求和验收标准（R/AC）。
2. 确定实施方案，按关键 AC 和整体验收需要预检环境。
3. 分步实现，随改动维护 C/J 和 runner 入口。代码 Review 前运行改动模块及直接依赖的项目标准单测，以及缺少有效结果的可运行 Checks。
4. 复查实现完整度、测试取证和代码质量。复用有效运行证据，按影响补跑，并完成适用的检查项 Review 和验收。
5. 核对最终组合，执行受影响的完整旅程，收尾时核对开发分支上的规格、代码和 Checks 与验收范围一致，再一起合入。在会话或 PR 记录交付结果和剩余缺口。

开发者或发布门禁要求、改动可能影响全局，或影响范围无法可靠界定时，运行全量检查。见[功能开发](.agents/workflows/功能开发.md)、[Bug 修复](.agents/workflows/Bug修复.md)和[验收判定](.agents/skills/verify-craft/references/验收判定.md)。

## 旧项目铺底

- **`specs-init`** 按可独立验收的结果划分功能，从代码和运行证据恢复或核对 R/AC，标明反推的现状，登记待确认事项。主 agent 按调用链、共享数据和工作量分工，按批次选择复查视角。
- **`checks-init`** 复用已有可靠判据，在验证环境补建并运行 C/J、实际测试和 runner 入口。缺判据时只退回对应范围补规格或待确认，其余范围继续建设。
- **`coverage-init`** 串联环境核对、规格铺底、检查铺底、全量验证和收尾。复用有效证据，在会话或 PR 统一汇报。

铺底由开发者显式触发，可分批。规格覆盖、测试覆盖和本轮执行结果分别判定。见[铺底规则](.agents/references/铺底.md)。

## 验证环境、runner 与缺口

项目标准单测用项目测试工具。系统 Checks 和旅程在登记的验证环境执行，按需要准备服务、账号、数据、观察和重置条件。共享资源由 runner 或调度配置统一管理，可按资源调度或使用环境级锁。零执行不能判通过。

先看 runner 退出码和 `CHECK-SUMMARY`，再按 C/J 编号从日志查 `CHECK-RESULT` 和 `CHECK-NOTE`。检查结果包括 `PASS`、`PASS-SUBSTITUTE`、`FAIL` 和 `BLOCKED`。替身只计入其实际证明范围。检查已接入，补环境或转换取证后仍缺必要条件时，记 `BLOCKED`。runner 故障和资源占用另有状态。见 [runner 协议](.agents/skills/verify-craft/references/runner协议.md)。

- `docs/覆盖缺口.md` 记录正确行为已明确、仍缺规格或 Checks 的范围。
- `docs/验证环境/环境缺口.md` 记录缺少的服务、数据、账号、权限、驱动、观察或重置能力。
- `docs/待确认事项.md` 记录正确行为待裁决的范围。

## 安装

```bash
bash install_agents_skill.sh /path/to/your/project
```

安装器会将 `AGENTS.md`、`CLAUDE.md`、`GEMINI.md` 和 `.agents/` 放入目标项目。以下命令只预览安装动作。

```bash
bash install_agents_skill.sh --dry-run /path/to/your/project
```

安装器会先准备并核对新版，再替换目标文件；默认备份目标项目原有流程资产。

## 如何使用

```text
实现功能 X。                         # 日常功能开发
修复 Bug X。                            # Bug 修复
对这个项目执行 specs-init。          # 旧项目规格铺底
对这个项目执行 checks-init。         # Checks 基线
对这个项目执行 coverage-init。       # 从环境到执行的完整审计
```

## 设计原则

### 从“生成代码”走向“工程可信”

生成代码并不难，真正困难的是确认：需求有没有理解完整、正确行为有没有真正实现、Review 有没有发现遗漏、验证是否实际执行。Coverage-Driven Agents SKILLs 把一份 AI 生成的修改连接成可追溯的工程结果：

```text
需求 → 项目事实 → 实现 → 可执行证据
```

它解决的不是“Agent 会不会写代码”，而是“我们凭什么相信这次真的做对、做全了”。

### 让原本看不见的遗漏变得可以衡量

从规格和实际代码核对入口、数据约束、交接和代表行为，再查 C/J 是否实际驱动对应场景并判断正确结果。

### 规格要解释系统，而不只是复述工单

好的规格不会只把用户原话换一种说法，而是把诉求连接到角色、权限、数据、状态、失败、后台执行和既有行为。后续 Agent 可以直接理解系统，不必每次换会话、换模型或换开发者后重新从代码猜一遍业务。

### 要能拦住错误，而不只是让 runner 变绿

这套流程会检查一条 Check 是否真正驱动了目标条件、是否经过生产代码中承担规则的责任点、是否观察了正确结果，以及恢复错误实现后是否真的失败。

实际执行数、runner 包装、mock、fixture、断言和观察点都会进入 Review。这样“绿色”才代表取得了证据，而不是测试仪式已经走完。

### 受控验证环境让 Agent 真正具备自主验证能力

Checks 在登记的验证环境中运行，环境提供明确的服务、账号、代表性数据、重置方法、受控替身和资源隔离。

它的目的不只是“不要跑线上”，而是让 Agent 能够安全、重复地自动运行 Checks，自己准备和恢复验证数据，稳定复现失败，查询数据库和其他可观察结果，并获得前后可比较的证据。

验证环境把 Agent 从“只能建议怎么测”，推进到“能够实际完成验证”。

### 让缺乏文档的旧项目重新获得可信基线

真实旧项目通常没有完整规格，也无法确认现有测试到底覆盖了什么。`specs-init`、`checks-init` 和 `coverage-init` 会从代码、schema、运行入口、数据读写和已有测试中重新还原项目，同时复用仍然正确的资产，而不是简单推倒重建。

### 缺口保持可见，但不会拖死整个项目

待裁决问题、覆盖缺口、环境缺口、`FAIL` 和 `BLOCKED` 按真实含义分别记录。局部问题只阻塞受影响范围，其他已经调查、实现和验证的内容继续推进。

每个未完成范围都保留证据、影响和恢复入口，因此不会为了继续流程把问题假装成正确规则，也不会因为一个问题暂时解决不了就让整个覆盖建设停摆。

### 工程资产会随着每次开发持续增值

规格、Checks、runner 和验证环境不是一次性任务材料，而是后续 Agent 可以持续复用的长期资产。

每完成一个任务，下一次工作的起点都会更清楚：重复调查更少、遗漏更容易发现、回归验证更可靠。项目不会随着 AI 修改越来越难理解，而会持续积累可信知识和自动化证据。

### 追求高覆盖，但不制造流程爆炸

这套流程不会机械地为每个字段建立一条测试、为每个清单格子派一个 Agent，也不会要求每次修改都重新审计整个项目。

等价检查可以合并，已有证据优先复用，日常开发只维护受影响范围；只有用户显式触发 init 时才进行完整基线恢复。覆盖度不断提高，但流程成本保持可控。

### 自动化负责重复劳动，Agent 负责理解意义

编号唯一性、引用完整性、runner 汇总和重复命令适合交给自动化；业务结论、隐藏行为和证据是否真的证明规格，则需要 Agent 做语义判断。

两者各做擅长的部分，既避免 Agent 疲于机械核对，也避免脚本用“格式正确”冒充“业务正确”。

### 这是一套要长期使用的流程，而不是一份看起来完美的文档

覆盖是持续逼近的方向，不是一个高到无法达到、最终逼人摆烂的门槛。Coverage-Driven Agents SKILLs 拒绝虚假的确定性，但也不会把每个不完美都变成停止工作的理由。

它的价值来自两点同时成立：

> 足够严谨，能够建立信任；<br>
> 足够实用，能够进入每一天的开发。

## 使用意见反馈

如果你在真实项目中使用了这套 Skills，欢迎反馈覆盖遗漏、流程负担、文案歧义、runner 行为或验证失败等实际问题。联系邮箱：[helloyourself@gmail.com](mailto:helloyourself@gmail.com?subject=Coverage-Driven%20Agents%20SKILLs%20使用反馈)。
