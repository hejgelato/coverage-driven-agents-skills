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

Before adding a check, answer: what error do existing checks miss, and how will the new one observe it? Reuse existing evidence when it suffices; fill gaps with scenarios or assertions first. Business tests must survive equivalent refactoring: assertions state observable results, so rewriting the implementation keeps the check IDs and still fails on wrong behavior. Long-lived architecture constraints may be verified separately.

A green runner is execution evidence, not proof that the coverage or assertions are good.

## Four perspectives for coverage review

Coverage cannot be evaluated without first answering: **What does this project actually contain that needs to be specified and verified?**

Read one real business path through to its final outcome and side effects (entry → authoritative rule → state → side effect → final outcome), and check the five uniqueness rules in [架构设计与演进](.agents/skills/craft-shared/架构设计与演进.md#五条唯一性): one core responsibility per module, one authoritative implementation per business rule, one authoritative maintainer per business state, one execution entry per business side effect, one clear scope and lifecycle per temporary state. Two places owning the same responsibility are a gap. The four perspectives below only find gaps: evidence may be shared across them, and there is no need to build a test for each perspective.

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

The current conversation is the main workflow. [协作原则](.agents/skills/craft-shared/协作原则.md) states the collaboration principles; there is no fixed step sequence — call the skill that matches the question at hand, and the same skill can be reused as information changes.

The workflow targets small and medium projects whose verification environment can be built from scratch; for complex existing projects, start with `coverage-craft`, which costs more.

Read the affected function path through before changing code: start at the entry and read registration, call chain, rule ownership, data reads and writes, external interactions, and final outcome; locate modules and handoffs through the [architecture map](.agents/skills/craft-shared/架构设计与演进.md#架构地图) and check other writers with the five uniqueness rules. Keyword hits are clues, not coverage. Cross-module changes, shared rules, state, contracts, refactoring, or unclear impact must be read through; a local reversible change may read only the relevant parts and state its scope. Write the path, ownership, and unread areas in a few lines as the basis for change and review.

Ask a person only when missing information would change the product result, touch an invariant or red line, or leave a significant trade-off — give the concrete scenario, suggestion, and consequence, and continue the rest of the work. Answers land in R/AC, invariants, or ADRs, so they are not asked again; unanswered points continue as explicit pending assumptions.

When a plan is shown to a person, write three parts separately: the confirmed basis (from requirements, specifications, contracts, and code), pending assumptions, and the approach with its cost. Put the assumptions first and list only those whose failure would change the plan; mark pending assumptions and continue the rest of the work.

Decisions needed from a person are put in the conversation with the scenario, suggestion, and consequence; the person's answer is written back by the model. Delivery conclusions appear in the conversation message — details may be linked, but a person must not have to read a document to know the result.

Keep formal specifications, contracts, ADRs, and Checks in their permanent paths on the Git development branch; plans, reviews, and handoffs stay in the conversation or PR. Rules derived from confirmed rules state their basis; derivations without a direct basis are marked pending and confirmed by a person before delivery.

Checks run in the registered verification environment and the full entrypoint covers every registered item. Delivery reports the actual results and evidence boundary, states assumptions that affect the conclusion, trade-offs, remaining risks, and where to re-verify, and records unresolved items, missing runs, and environment gaps at the document locations.

Bug fixing classifies the defect, scans for the same class along that category, and raises architectural causes with options and cost for a human decision instead of special-casing around them. When the root cause is one responsibility owned in several places, converge it to a single owner rather than patching both places, and propose an architecture change when necessary.

## Existing-project baseline

`coverage-craft` covers old projects: start from goals and historical defects, prioritizing high-loss, recurring, and multi-entry shared business paths. Use the five uniqueness rules to find bypasses and duplicated decisions, compare the [architecture map](.agents/skills/craft-shared/架构设计与演进.md#架构地图) with actual call chains for missed modules and handoffs, and audit [test ownership](.agents/skills/craft-shared/测试架构.md#测试归属与运行) — whether per-module tests are scattered, duplicated, or cannot run independently, and whether both sides of a handoff can find the relevant checks. Check real entries, assertions, and run records against [Checks](.agents/skills/craft-shared/Checks.md); coverage is judged by the different errors it can catch, and evidence referenced from several places counts once. Prefer to find business errors that can still happen while tests are all green, saying which step is bypassed or which result nobody checks. Record missing specifications, assertions, runner wiring, and verification conditions per [项目文档目录](.agents/skills/craft-shared/文档目录.md). The developer triggers it explicitly; a stock-take may report findings only, while baseline work fills the gaps in batches and runs the project's standard unit tests and full Checks.

## Verification environment and runners

Run standard unit tests with the project's test tools. Run system Checks and journeys in the registered verification environment with the necessary services, accounts, data, observation points, and reset procedures.

Write C/J as [Checks](.agents/skills/craft-shared/Checks.md) describes: each states the acceptance criterion, invariant, or risk it protects, the observed result, and the boundary of what it proves. C/J use six-digit IDs unique across the project (C000001, J000001).

Check intensity is chosen by risk, reversibility, and impact scope — never by file count; when risk is unclear, check the impact first and raise the tier when still unsure. Local and reversible changes without a contract change need one C that catches this change; existing coverage needs nothing new. Cross-entrypoint, shared-logic, or state changes need the affected C plus at least one related J. Architecture, shared contracts, permissions, migration, existing data, concurrency, or irreversible operations need the full C/J, trusted counterexamples, and an independent review as review-craft describes.

Map IDs to actual targets through existing test entrypoints or a thin runner. Reuse existing run records and reconcile planned IDs, per-check results, and missing runs; each item counts once. Distinguish passed, assertion failure, execution error, environment blocked, intentionally skipped, and missing result. Skipping states the reason and recovery condition; blocked items stay in the expected scope. For a small task, one sentence saying what was verified and the result suffices, and existing IDs can be cited directly; for bulk runs, keep per-item records and report the scope, summary, anomalous IDs, and evidence entry. Being loadable does not mean executed; a passing run only proves the results covered by the actual assertions. Zero execution, failures, errors, blockers, or missing results cannot be reported as all-passed. A passing run does not grant release permission; release follows the project's release standard. Checks run sequentially by default.

## Gaps remain visible

- `docs/覆盖缺口.md`: correct behavior is known, but specification or Check coverage is missing.
- `docs/验证环境/环境缺口.md`: a required service, dataset, account, permission, driver, observation, or reset capability is missing.
- `docs/待确认事项.md`: correct product behavior still requires a developer or product decision.
- `docs/不变量.md`: cross-function, cross-module invariants and architecture red lines. People maintain it and the model only reads it; every skill reads it first when it exists, and gaps, new entries, or conflicts are raised for a person to write.
- `docs/架构/架构地图.md`: current architecture navigation — modules, responsibilities, code entrypoints, dependencies, core paths, authoritative ownership, and test entrypoints; updated with changes and verified along real call chains when used.

## Installation

```bash
bash install_agents_skill.sh --codex     # ${CODEX_HOME:-~/.codex}/skills
bash install_agents_skill.sh --claude    # ~/.claude/skills
bash install_agents_skill.sh --codex --claude
bash install_agents_skill.sh --skills-dir ~/.myagent/skills
bash install_agents_skill.sh --skills-dir <project>/.agents/skills   # project-level, same layout
```

This workflow ships only skills: eight skill directories plus `craft-shared/`. There is no `AGENTS.md`, `CLAUDE.md`, or `GEMINI.md` entry file; a project writes its own. Installing into a system skills directory or a project's skills directory is the same. Preview without writing:

```bash
bash install_agents_skill.sh --dry-run --codex
```

The installer places the eight skill directories plus `craft-shared/` (with `协作原则.md`, `Checks.md`, `文档目录.md`, `方案与验证环境.md`, `架构设计与演进.md`, and `测试架构.md`) into the skills directory; each skill's SKILL.md points to `craft-shared/协作原则.md`. Existing skills of the same name are backed up by default.

## Usage

Normal feature development:

```text
Implement feature X.
```

Bug fixing:

```text
Fix bug X.
```

Taking over an old project and building a coverage baseline:

```text
Audit coverage for this project and fill the gaps in batches.
```

Call the skill that matches the question at hand; shared principles are in [.agents/skills/craft-shared/协作原则.md](.agents/skills/craft-shared/协作原则.md).

## Design principles

### From code generation to engineering confidence

Generating code is easy. Knowing that the right behavior was understood, implemented, reviewed, and actually verified is the hard part. Coverage-Driven Agents SKILLs turns an AI-generated patch into a traceable engineering result:

```text
requirement → project fact → implementation → executable evidence
```

### Make invisible omissions measurable

Read the affected function path before changing it; keyword hits are clues, not coverage. Locate modules and handoffs through the architecture map (`docs/架构/架构地图.md`), review entrypoints, data constraints, handoffs, and representative behavior along a real business path, and check the five uniqueness rules. Then check whether existing C/J exercise those scenarios and assert the expected outcomes.

### Specifications that explain the system, not just the ticket

A good specification does more than restate a request. It connects the request to roles, permissions, data, states, failures, background execution, and existing behavior. Future agents can understand the system instead of rediscovering it from scratch in every session.

### Tests that prove something, not runners that merely turn green

The workflow asks whether a Check drives the intended condition, passes through the real production responsibility point, observes the correct result, and fails when the implementation is wrong. Executed counts, runner behavior, mocks, fixtures, and assertions are reviewed so that “green” means evidence rather than ceremony. Each new check first answers which error existing checks miss and how it will observe it; tests must survive equivalent refactoring, and assertions that only lock an old implementation are deleted rather than kept to please a rewrite.

### Minimal sufficient implementation

Before adding state, configuration, abstraction, locks, or compatibility branches, first see whether clearer ownership, data isolation, or a smaller shared scope removes the problem; weigh the original risk, added maintenance cost, and failure scope. Reuse by calling functions or delegating to collaborators instead of inheriting a whole class; keep logic in a single function while it stays clear; composition does not introduce a framework, service, or process. If new mechanisms keep being added to fix problems those mechanisms themselves introduced, return to the original requirement and revisit the design, keeping the boundaries of permissions, data isolation, transaction safety, and irreversible operations. In review, ask: remove the new mechanism — which business scenario fails, which constraint breaks? If neither, delete it.

### A controlled environment makes autonomous verification possible

Checks run in a registered verification environment with known services, accounts, representative data, reset procedures, substitutes, and resource isolation. The purpose is not merely to avoid production. It is to let agents safely and repeatedly run automated verification, reproduce failures, inspect data, and obtain comparable evidence without waiting for a developer to perform manual steps.

### Recover confidence in existing projects

Legacy projects rarely begin with complete specifications and a trusted test baseline. `coverage-craft` reconstructs the system from code, schemas, runtime entrypoints, data access, and existing tests—while preserving valid assets instead of rebuilding everything.

### Gaps remain visible without stopping all progress

Unknown product decisions, missing coverage, environment limitations, `FAIL`, and `BLOCKED` are recorded according to their real meaning. A local problem blocks only the affected scope. Verified work continues, while every unresolved area retains evidence and a clear recovery entrypoint.

### Quality compounds over time

Specifications, the architecture map, Checks, runners, and environment documentation are long-lived assets. Every completed task improves the next agent’s starting point, reduces repeated investigation, and makes future changes safer instead of accumulating more undocumented behavior.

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

新增检查前先回答：现有检查漏掉什么错误，用什么观察？能复用就复用，有缺口优先补场景或断言。业务测试应允许等价重构：断言写可观察结果，实现重写时编号延续，仍能因错误实现失败。长期架构约束可单独验证。

## 覆盖复查的四个视角

先沿一条真实业务路径追到终态和副作用（入口 → 权威规则 → 状态 → 副作用 → 终态），核对[五条唯一性](.agents/skills/craft-shared/架构设计与演进.md#五条唯一性)——一个模块，一个明确的核心职责；一个业务规则，一个权威实现；一个业务状态，一个权威维护者；一种业务副作用，一个统一执行入口；一个临时状态，一个明确的作用域和生命周期。两处负责同一职责就是缺口。下面四个视角只用来查漏：可共用证据，无需逐维建测。

- **E—执行入口：** API、页面、CLI、定时任务、消息消费者、worker、脚本、线程和协程等能独立开始业务执行的位置。
- **D—数据与约束：** 数据库表和关键字段、状态、归属、金额数量、唯一性、幂等、版本、时间、缓存、索引、文件及全部有意义的读写点。
- **X—执行关系：** 入口间调用、任务和事件的生产消费、worker 交接、共享数据交接、外部调用和重试恢复。
- **B—代表行为**。 会改变业务结论的状态、对象关系、结果组合、执行顺序、中间结果消费、重复执行和失败恢复。

选择会改变允许或拒绝、数据终态、外部副作用、用户可见结果、后续可用证据，或进入不同失败、恢复和幂等分支的代表条件。

## 日常开发闭环

当前对话是主流程。[协作原则](.agents/skills/craft-shared/协作原则.md) 说明通用协作原则；没有固定步骤顺序，按当前问题匹配调用 Skill，同一个 Skill 可随新信息再次使用。

适用范围是小型到中型、验证环境可从零搭建的项目；复杂存量项目先用 `coverage-craft` 铺底，代价更高。

改动前先读通受影响的功能路径：从入口读注册、调用链、规则归属、数据读写、外部交互和终态；用 [架构地图](.agents/skills/craft-shared/架构设计与演进.md#架构地图) 定位模块与交接点，并用五条唯一性反查其他写入者。关键字命中只是线索。跨模块、共享规则、状态、契约、重构或影响不明时必须读通；局部可逆的小改可只读相关片段并说明范围。读完用几行写下路径、职责与未读处，作为改动和复查的依据。

只有缺失信息会改变产品结果、触及红线或留下重大取舍时才问人，给出具体场景、建议和后果，继续不受影响的工作。答案落盘到 R/AC、不变量或 ADR，不再重复问；未答之处作为显式假设标为待确认继续推进。

给人看方案时把三类信息分开写：已确认的依据（来自需求、规格、契约、代码）、待确认假设、做法与代价。假设排在前面，只列不成立就会改变方案的那几条；待确认的假设标出来，继续其余工作，交付前汇总确认。

需要人决定的事项直接写在对话里（场景、建议、后果），人的回答由模型落盘；交付结论以对话消息完整呈现，详细记录可以链接，但不能让人读文档才知道结果。

正式规格、契约、ADR 和 Checks 在 Git 开发分支的正式路径原地维护；方案、复查和交接留在会话或 PR。从已确认规则推出的新规则标明依据，没有直接依据的推导标为待确认，交付前由人确认。

检查在登记的验证环境运行，全量入口覆盖所有登记项。交付汇报实际结果和证据边界，说明影响结论的假设、取舍、遗留风险和补验入口；未决事项、缺跑和环境缺口按文档目录登记。

修 Bug 时按类别归类缺陷、沿该类别查同类，并把架构层面的根因连同选项和代价交人决定，不用特判绕过去。根因是同一职责多处负责时，把职责收敛到唯一归属，不在两处分别打补丁；有必要时提出修改架构。

## 旧项目铺底

`coverage-craft` 负责旧项目：从用户目标和历史缺陷出发，优先查高损失、易复发和多入口共用的业务路径。按五条唯一性查绕行与重复决策，对照 [架构地图](.agents/skills/craft-shared/架构设计与演进.md#架构地图) 与实际调用链查漏掉的模块和交接路径，盘点[测试归属](.agents/skills/craft-shared/测试架构.md#测试归属与运行)（专属测试是否散落、重复或无法独立运行，交接双方能否找到相关检查）。沿 [Checks](.agents/skills/craft-shared/Checks.md) 核对真实入口、断言和运行记录；按能发现的不同错误判断覆盖，多处引用同一证据只算一次；优先找测试全绿仍可能发生的业务错误，说明哪一步被绕过或哪个结果无人检查。按[项目文档目录](.agents/skills/craft-shared/文档目录.md) 登记缺规格、缺断言、漏接 runner 和缺验证条件。由开发者显式触发：盘点可以只报告发现，铺底时按缺口分批补齐并运行项目标准单测和全量 Checks。

## 验证环境、runner 与缺口

项目标准单测用项目测试工具。系统 Checks 和旅程在登记的验证环境执行，按需要准备服务、账号、数据、观察和重置条件。

C/J 按 [Checks](.agents/skills/craft-shared/Checks.md) 编写：写清对应的 AC、不变量或风险、观察结果及证明边界。C/J 用六位编号（C000001、J000001），全项目唯一。

检查强度按风险、可恢复性和影响范围选档，文件数量不决定强度；风险不明先查影响，仍不明时升档。局部可逆且不改契约：需一条能抓住本次错误的 C，已有覆盖无需新建；跨入口、共享逻辑或状态变化：需受影响的 C 和至少一条相关 J；架构、共享契约、权限、迁移、存量数据、并发或不可逆操作：需全套 C/J、可信反例和独立复查（见 review-craft）。

由现有测试入口或薄 runner 把编号对应到实际目标。复用现有运行记录，对账计划编号、逐项结果与缺跑项，每项只计一次；区分通过、断言失败、执行错误、环境受阻、主动跳过和缺结果。跳过写明理由和恢复条件，受阻保留在应验范围。小任务一句话说明验了什么、结果如何，已有编号可直接引用；批量运行保留逐项记录，汇报范围、汇总、异常编号和证据入口。能加载不代表已执行，执行通过也只证明实际断言覆盖的结果。零执行、失败、错误、受阻或缺结果均不能报全通过；放行另按项目发布标准判断，测试结果不授予发布权限。Checks 默认顺序执行。

- `docs/覆盖缺口.md` 记录正确行为已明确、仍缺规格或 Checks 的范围。
- `docs/验证环境/环境缺口.md` 记录缺少的服务、数据、账号、权限、驱动、观察或重置能力。
- `docs/待确认事项.md` 记录正确行为待裁决的范围。
- `docs/不变量.md` 记录跨功能、跨模块的不变量与架构红线，由人维护，模型只读不改；每个技能在它存在时先读，发现新增或冲突时提出来，由人写入。
- `docs/架构/架构地图.md` 记录当前架构导航（模块、职责、代码入口、依赖、核心路径、权威归属、测试入口），随改动同步，使用时沿实际调用链核实。

## 安装

```bash
bash install_agents_skill.sh --codex     # ${CODEX_HOME:-~/.codex}/skills
bash install_agents_skill.sh --claude    # ~/.claude/skills
bash install_agents_skill.sh --codex --claude
bash install_agents_skill.sh --skills-dir ~/.myagent/skills
bash install_agents_skill.sh --skills-dir <项目>/.agents/skills   # 项目里，布局相同
```

这套规范只交付 skill：8 个技能目录加 `craft-shared/`，没有 `AGENTS.md`、`CLAUDE.md`、`GEMINI.md` 这类入口文件，项目入口由项目自己写。装到系统技能目录或项目里的技能目录都一样。只预览不写入：

```bash
bash install_agents_skill.sh --dry-run --codex
```

安装器把 8 个技能目录加 `craft-shared/`（含 `协作原则.md`、`Checks.md`、`文档目录.md`、`方案与验证环境.md`、`架构设计与演进.md`、`测试架构.md`）装进技能目录，每个技能的 `SKILL.md` 指向 `craft-shared/协作原则.md`。默认备份目标原有的同名技能。

## 如何使用

```text
实现功能 X。                      # 日常功能开发
修复 Bug X。                      # Bug 修复
对这个项目做覆盖盘点并分批铺底。   # 旧项目铺底
```

其他场景按当前问题匹配调用对应 Skill，通用原则见 [协作原则](.agents/skills/craft-shared/协作原则.md)。

## 设计原则

### 从“生成代码”走向“工程可信”

生成代码并不难，真正困难的是确认：需求有没有理解完整、正确行为有没有真正实现、Review 有没有发现遗漏、验证是否实际执行。Coverage-Driven Agents SKILLs 把一份 AI 生成的修改连接成可追溯的工程结果：

```text
需求 → 项目事实 → 实现 → 可执行证据
```

它解决的不是“Agent 会不会写代码”，而是“我们凭什么相信这次真的做对、做全了”。

### 让原本看不见的遗漏变得可以衡量

改动前先读通受影响的功能路径；关键字命中只是线索。用 `docs/架构/架构地图.md` 定位模块和交接点，沿真实业务路径核对入口、数据约束、交接和代表行为，并核对五条唯一性；再查 C/J 是否实际驱动对应场景并判断正确结果。

### 规格要解释系统，而不只是复述工单

好的规格不会只把用户原话换一种说法，而是把诉求连接到角色、权限、数据、状态、失败、后台执行和既有行为。后续 Agent 可以直接理解系统，不必每次换会话、换模型或换开发者后重新从代码猜一遍业务。

### 要能拦住错误，而不只是让 runner 变绿

这套流程会检查一条 Check 是否真正驱动了目标条件、是否经过生产代码中承担规则的责任点、是否观察了正确结果，以及恢复错误实现后是否真的失败。新增检查前先回答「现有检查漏掉什么错误，怎样观察到？」；业务测试应允许等价重构，只锁旧写法的断言会被删除，而不是为凑用例保留。

实际执行数、runner 包装、mock、fixture、断言和观察点都会进入 Review。这样“绿色”才代表取得了证据，而不是测试仪式已经走完。

### 最小充分实现

引入状态、配置、抽象、锁或兼容分支前，先看能否通过明确职责、隔离数据或缩小共享范围消除问题，权衡原风险、新增的维护成本和故障影响范围。复用优先调用函数或委托给协作对象，不继承整套行为；一个函数能说清楚就直接写；组合不引入框架、独立服务或进程。如果不断需要增加机制来解决自身引入的问题，回到原始需求重新审视设计，同时守住权限、数据隔离、交易安全和不可逆操作的边界。复查时问：拿掉新增机制，哪个业务场景会失败、哪条约束会被破坏？都不能就删除。

### 受控验证环境让 Agent 真正具备自主验证能力

Checks 在登记的验证环境中运行，环境提供明确的服务、账号、代表性数据、重置方法、受控替身和资源隔离。

它的目的不只是“不要跑线上”，而是让 Agent 能够安全、重复地自动运行 Checks，自己准备和恢复验证数据，稳定复现失败，查询数据库和其他可观察结果，并获得前后可比较的证据。

验证环境把 Agent 从“只能建议怎么测”，推进到“能够实际完成验证”。

### 让缺乏文档的旧项目重新获得可信基线

真实旧项目通常没有完整规格，也无法确认现有测试到底覆盖了什么。`coverage-craft` 会从代码、schema、运行入口、数据读写和已有测试中重新还原项目，同时复用仍然正确的资产，而不是简单推倒重建。

### 缺口保持可见，但不会拖死整个项目

待裁决问题、覆盖缺口、环境缺口、`FAIL` 和 `BLOCKED` 按真实含义分别记录。局部问题只阻塞受影响范围，其他已经调查、实现和验证的内容继续推进。

每个未完成范围都保留证据、影响和恢复入口，因此不会为了继续流程把问题假装成正确规则，也不会因为一个问题暂时解决不了就让整个覆盖建设停摆。

### 工程资产会随着每次开发持续增值

规格、架构地图、Checks、runner 和验证环境不是一次性任务材料，而是后续 Agent 可以持续复用的长期资产。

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
