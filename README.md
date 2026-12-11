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

This project turns those questions into explicit engineering assets and repeatable workflows. It does not treat green tests as proof of coverage. It first establishes **what the project contains that must be covered**, then maps specifications, implementation, review evidence, and runnable checks back to that denominator.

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
    subgraph DEN["Project denominator / 项目分母"]
        E["E<br/>Execution entrypoints<br/>执行入口"]
        D["D<br/>Data and constraints<br/>数据与约束"]
        X["X<br/>Execution relationships<br/>执行关系"]
        B["B<br/>Behavior denominator<br/>行为分母"]
    end

    SPEC["Specifications + AC<br/>规格与验收标准"]
    CODE["Implementation + unit tests<br/>实现与单元测试"]
    REVIEW["Final-code rescan + Review<br/>最终代码反扫与 Review"]
    CHECKS["C: Functional Checks<br/>J: Execution journeys<br/>功能检查与执行旅程"]
    ENV["Controlled verification environment<br/>受控验证环境"]
    EVIDENCE["Executable evidence<br/>PASS / FAIL / BLOCKED<br/>可执行证据"]
    GAPS["Visible gaps<br/>Coverage / Environment / Decision<br/>可见缺口"]

    E --> SPEC
    D --> SPEC
    X --> SPEC
    B --> SPEC
    SPEC --> CODE
    CODE --> REVIEW
    REVIEW --> CHECKS
    CHECKS --> ENV
    ENV --> EVIDENCE

    REVIEW -. "actual facts / 实际事实" .-> DEN
    SPEC -. "missing rule / 缺规格" .-> GAPS
    CHECKS -. "missing coverage / 缺检查" .-> GAPS
    ENV -. "missing condition / 缺环境" .-> GAPS
    GAPS -. "repair and rerun / 补齐后重跑" .-> SPEC
```

The denominator defines what must be covered. E/D/X/B guide independent review from specifications and actual code. C/J record the coverage and what each check proves. Specifications define the correct result. Implementation and review reconcile plans with final code. C/J turn the mapped scope into runnable verification. The controlled environment produces repeatable evidence, while every missing rule, Check, or environment condition remains visible and returns to the loop.

分母决定“到底要覆盖什么”。复查时从规格和实际代码按 E/D/X/B 查漏，覆盖关系和证明范围记入 C/J。规格说清正确结果；实现与 Review 把方案对到最终代码；C/J 把映射后的范围变成可运行验证；受控环境产生可重复证据。任何缺失的规格、Checks 或环境条件都保持可见，补齐后重新进入闭环。

## Two coverage goals

### Specification coverage

Specifications must not merely describe isolated requirements. Together, they explain the real project: capabilities, entrypoints, roles, permissions, data, states, constraints, background execution, failures, retries, rollback, recovery, and behavior combinations that change the final result.

### Runnable Check coverage

Checks must be executable in the project's registered verification environment and capable of distinguishing correct behavior from incorrect behavior. A trustworthy Check states its driver, production responsibility point, observation, pass/fail criterion, specification mapping, required resources, and actual execution evidence.

A green runner is execution evidence, not proof that the coverage or assertions are good.

## The coverage denominator

Coverage cannot be evaluated without first answering: **What does this project actually contain that needs to be specified and verified?**

### E — Execution entrypoints

Everything that can independently start business execution: HTTP/RPC endpoints, UI actions, CLI commands, scheduled jobs, message consumers, workers, listeners, callbacks, scripts, and independently running threads or coroutines.

### D — Data and constraints

Business-significant tables, fields, states, ownership, amounts, timestamps, required values, defaults, unique/idempotency/version constraints, sensitive fields, caches, indexes, files, object storage, and meaningful read/write locations. D is divided by independently explainable business constraints, not mechanically by every field.

### X — Execution relationships

Calls, task creation, event production and consumption, worker handoffs, shared-data handoffs, external calls, retries, recovery paths, and upstream/downstream contracts.

### B — Behavior denominator

Representative conditions that change the business conclusion: state differences, object relationships, result combinations, execution order, query/write binding, intermediate-result consumption, repetition, recovery, and idempotency.

B catches bugs that API enumeration and database scanning cannot expose. It is not a Cartesian product. A B item exists only when a condition changes an allow/deny decision, data terminal state, side effect, user-visible result, usable evidence, or failure/recovery branch.

## Development loop

```text
Intent
  ↓
Specification
  ↓
Expected E / D / X / B changes
  ↓
Technical plan and verification arrangement
  ↓
Implementation + unit tests + Checks
  ↓
Final-code coverage reconciliation
  ↓
Implementation completeness review
  ↓
Test evidence review
  ↓
Quality review
  ↓
Run affected unit tests and Checks
  ↓
Closeout and permanent-document update
```

1. **Clarify intent.** Identify the problem, expected behavior, affected users and systems, existing rules, unresolved decisions, and task boundary. Current code is not automatically treated as the correct requirement.
2. **Update specifications.** Record requirements, acceptance criteria, permissions, state/data rules, boundaries, failures, contracts, and the affected scope. Correct expectations and implementation deviations remain separate.
3. **Plan implementation and verification.** Identify implementation locations, callers, consumers, coverage scope, risks, test seams, environment capabilities, and observation points.
4. **Implement code and unit tests.** Checks complement rather than replace ordinary unit tests.
5. **Build Checks.** Map stable C/J identifiers to specifications and E/D/X/B. One Check may cover multiple items when its driver, expected result, failure state, and observation are genuinely the same.
6. **Rescan final code.** Compare the actual code and its dependencies against C/J coverage and runner registration before formal review.
7. **Review separately.** Check implementation completeness, test evidence, and code quality as distinct concerns. For Bugs and high-risk behavior, prove that restoring the wrong behavior would make the regression test fail.
8. **Execute verification.** Run affected unit tests, functional Checks, journeys, and project runners in the registered verification environment—never in production.
9. **Close the loop.** Reconcile permanent specifications, Checks, environments, contracts, indexes, gaps, and decisions. Read execution results from the current runner output or logs.

## Verification results

- `PASS`: executed against the target implementation and passed.
- `PASS-SUBSTITUTE`: executed with a registered substitute; only the declared scope is proven.
- `FAIL`: actual behavior differs from the expected result.
- `BLOCKED`: an executable Check exists, but required evidence remains unavailable after reasonable alternatives were attempted.
- No current result: no valid execution result was produced.

`BLOCKED` is a last-resort evidence state, not a substitute for missing tests, runners, drivers, observations, or test seams.

## Existing-project baseline

In this project, **baseline reconstruction** means rebuilding the minimum trustworthy map that lets an agent understand and verify an existing system. It is not a rewrite, a migration exercise, or a summary generated from filenames. The agent investigates the current code, schemas, registrations, runtime entrypoints, data access, specifications, and existing tests, then records what can be supported by evidence.

The four denominators give baseline reconstruction a concrete boundary:

| Denominator | The question it answers during baseline reconstruction |
|---|---|
| E — Execution entrypoints | From where can the system independently begin business execution? |
| D — Data and constraints | Which business-significant data, states, constraints, and read/write paths affect the result? |
| X — Execution relationships | How do entrypoints, jobs, consumers, workers, and external systems hand work and data to one another? |
| B — Behavior denominator | Which representative states, object relationships, combinations, orders, and recovery conditions change the business conclusion? |

E/D/X/B are not documentation categories invented after the fact. They are the denominator used to determine whether specifications and Checks cover the real project. Specifications explain the correct result for these items; Checks provide runnable evidence; gaps remain explicit when either side is missing.

Baseline reconstruction therefore proceeds in two connected layers:

1. `specs-init` discovers the project denominator and restores the specification baseline.
2. `checks-init` independently rechecks that denominator, maps it to C/J, and establishes runnable verification.

When both layers already exist but their reliability is uncertain, `coverage-init` runs the whole environment-to-evidence loop. Valid existing assets are retained; only missing, stale, contradictory, or non-executable scope is repaired.

### `specs-init`

Inventories functionality, scans entrypoints, schemas and data access, reconstructs execution relationships, identifies conclusion-changing behavior, restores specifications, records deviations and pending decisions, and independently reviews coverage from all four E/D/X/B perspectives.

### `checks-init`

Independently rechecks E/D/X/B, runs and evaluates existing tests, reuses valid Checks, classifies invalid assets, creates missing Checks and journeys, maps AC/E/D/X/B to C/J, repairs runners and environments, and executes every valid Check that can currently run.

### `coverage-init`

For projects with partial assets but an uncertain baseline:

```text
env-craft → specs-init → checks-init → actual verification → closeout
```

It reuses valid assets instead of rebuilding everything. Initialization skills are explicit, user-triggered project tasks; they are not silently started during ordinary development.

## Verification environment and runners

The environment may use local or remote components, but it records services, databases, accounts, representative data, reset procedures, queues, workers, caches, object storage, substitutes, readiness commands, and known gaps.

A runner may be a shell script, project command, test-framework target, small program, CI task, or existing scheduler. It must not turn zero execution into a false green result.

Checks using shared databases, queues, caches, mock services, filesystems, or object stores declare those resources. Projects may use resource-level scheduling or one environment-wide lock. Without a scheduler, running all Checks serially is valid and preferable to unnecessary infrastructure.

## Gaps remain visible

- `docs/覆盖缺口.md`: correct behavior is known, but specification or Check coverage is missing.
- `docs/验证环境/环境缺口.md`: a required service, dataset, account, permission, driver, observation, or reset capability is missing.
- `docs/待确认事项.md`: correct product behavior still requires a developer or product decision.

## Installation

```bash
./install_agents_skill.sh /path/to/your/project
```

This installs:

```text
AGENTS.md
.agents/
```

Preview without writing:

```bash
./install_agents_skill.sh --dry-run /path/to/your/project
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

Most missing behavior is never represented anywhere, so green tests cannot reveal it. E, D, X, and B establish a project denominator for entrypoints, data, execution relationships, and conclusion-changing behavior. Coverage can therefore be evaluated against the real project, not against the tests someone happened to write.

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

这套流程不把“测试全绿”直接等同于“项目已经覆盖”。它先建立项目的覆盖分母，再让规格、实现、Review 和可运行 Checks 逐项映射回分母。目标不是更多文档、更多测试或更多 Agent 工作量，而是**可信的覆盖**。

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

## 四类项目分母

- **E—执行入口：** API、页面、CLI、定时任务、消息消费者、worker、脚本、线程和协程等能独立开始业务执行的位置。
- **D—数据与约束：** 数据库表和关键字段、状态、归属、金额数量、唯一性、幂等、版本、时间、缓存、索引、文件及全部有意义的读写点。
- **X—执行关系：** 入口间调用、任务和事件的生产消费、worker 交接、共享数据交接、外部调用和重试恢复。
- **B—行为分母：** 会改变业务结论的状态、对象关系、结果组合、执行顺序、中间结果消费、重复执行和失败恢复。

B 不展开输入和状态的笛卡尔积。只有行为会改变允许或拒绝、数据终态、外部副作用、用户可见结果、后续可用证据，或进入不同失败、恢复和幂等分支时，才建立 B。

## 日常开发闭环

```text
诉求 → 规格 → 预期 E/D/X/B → 方案与验证安排
  → 代码、单元测试与 Checks → 最终代码反扫
  → 实现完整度 Review → 测试取证 Review → 质量 Review
  → 运行单元测试和 Checks → 收尾回填
```

1. **诉求：** 查明问题、正确结果、受影响用户和现行规则；不把当前代码自动当成正确需求。
2. **规格：** 记录需求、AC、权限、数据与状态规则、边界、失败、契约和受影响范围。
3. **方案：** 确定实现位置、调用方和下游、覆盖范围、关键风险、测试接缝、环境能力和观察点。
4. **实现：** 同时维护代码、单元测试和项目 Checks；Checks 不取代单元测试。
5. **检查项：** 每条 Check 映射具体规格和分母，不为凑数量复制等价检查。
6. **最终代码反扫：** 从最终代码和依赖按 E/D/X/B 查漏，核对已有 C/J 与 runner 入口。
7. **Review：** 分别复查实现完整度、测试是否真能拦住错误，以及代码质量和整体闭环。
8. **验证：** 运行受影响单元测试、功能 Checks、执行旅程和必要的全量 runner。
9. **收尾：** 同步规格、Checks、验证环境、契约、索引和缺口。执行结果查本轮 runner 输出或日志。

## 旧项目铺底

这套流程里的**铺底**，是为旧项目重建一份最小但可信的系统地图，让 Agent 之后能理解项目、判断有没有漏项，并实际运行验证。它不是重写项目，不是文档搬家，也不是看文件名生成一份看起来齐全的摘要。

铺底会核对当前代码、schema、注册关系、运行入口、数据读写、现有规格和测试，只把有证据支持的内容写进基线。

E、D、X、B 为铺底划定了可检查的边界：

| 分母 | 铺底时它要回答的问题 |
|---|---|
| E—执行入口 | 系统可以从哪些位置独立开始业务执行？ |
| D—数据与约束 | 哪些业务数据、状态、约束和读写路径会影响结果？ |
| X—执行关系 | 入口、任务、消费者、worker 和外部系统如何交接工作与数据？ |
| B—行为分母 | 哪些代表性状态、对象关系、组合、顺序和恢复条件会改变业务结论？ |

E/D/X/B 不是为了把文档分成四类，而是用来判断“真实项目是否已经被规格和 Checks 覆盖”的分母。规格为它们说清正确结果，Checks 为它们提供可运行证据；任何一边缺失，都会留下明确缺口。

铺底因此分成两层闭环：

1. `specs-init` 发现项目分母，还原规格基线。
2. `checks-init` 从验证角度独立核对分母，建立 C/J 映射和可运行验证。

如果两层已经部分存在，但整体可信度仍然不确定，使用 `coverage-init` 跑通从验证环境到最终证据的全链路。已经可信的资产继续复用，只修复缺失、过期、矛盾或无法执行的范围。

- **`specs-init`：** 枚举功能，扫描入口、schema、迁移、ORM、SQL 和读写点，查明执行关系和代表行为，恢复规格，并按 E/D/X/B 独立复查。
- **`checks-init`：** 在正确规格判据建立后，从验证角度重新核对 E/D/X/B，运行和评估既有测试，补充 Checks 和执行旅程，建立 AC/E/D/X/B 到 C/J 的映射，修复 runner 和验证环境。
- **`coverage-init`：** 在项目已有部分规格和 Checks 但整体覆盖仍不可信时，串联 `env-craft → specs-init → checks-init → 实际运行 → 收尾`，复用可信资产，修复缺失、过期、矛盾或无法执行的范围。

init 类技能是用户显式触发的一次性全项目任务，不会在普通开发中偷偷启动。

## 验证环境、runner 与缺口

Checks 只在项目登记的验证环境或隔离纯代码测试中执行，不在线上运行。验证环境记录服务、数据库、账号权限、代表性数据、重置方法、队列、worker、缓存、对象存储、替身和就绪命令。

runner 可以是 Shell 脚本、项目命令、测试框架 target、小程序或 CI 任务，但不能把“实际执行数量为 0”包装成绿色结果。共享数据库、队列、缓存和文件状态需要串行或加锁，避免验证证据污染。

- `docs/覆盖缺口.md`：正确行为已明确，但规格或 Checks 未覆盖。
- `docs/验证环境/环境缺口.md`：缺少服务、数据、账号、权限、驱动、观察或重置能力。
- `docs/待确认事项.md`：正确产品行为还需要开发者或产品裁决。

## 安装

```bash
./install_agents_skill.sh /path/to/your/project
```

安装器会把 `AGENTS.md` 和 `.agents/` 放入目标项目。只预览、不写入：

```bash
./install_agents_skill.sh --dry-run /path/to/your/project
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

大量缺失行为从未被记录，因此测试全绿也无法暴露它们。E、D、X、B 分别建立执行入口、数据与约束、执行关系和行为条件的项目分母，让覆盖度能够对照真实项目判断，而不是对照“开发者刚好写下来的测试”判断。

有了分母，系统才能回答：项目实际有什么？哪些已经有规格、实现和验证？还有什么被遗漏？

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
