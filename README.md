# Coverage-Driven Agents

> **A software-engineering workflow that makes AI coding agents prove completeness—not merely produce code.**

Created and maintained by **[hejgelato](https://github.com/hejgelato)**.

You may download, modify, and use this workflow personally or internally, including for commercial development. Redistribution, republication, mirroring, resale, and releasing modified versions are not permitted. Software and other work products created by using this workflow are not restricted.

This is a **source-available project, not an open-source project**. See [LICENSE.md](LICENSE.md) and [NOTICE.md](NOTICE.md).

Coverage-Driven Agents connects requirements, specifications, project facts, implementation, review, executable checks, verification environments, and delivery into one maintainable closed loop.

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
Final-code denominator rescan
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
2. **Update specifications.** Record requirements, acceptance criteria, permissions, state/data rules, boundaries, failures, contracts, and affected denominator items. Correct expectations and implementation deviations remain separate.
3. **Plan implementation and verification.** Identify implementation locations, callers, consumers, denominator changes, risks, test seams, environment capabilities, and observation points.
4. **Implement code and unit tests.** Checks complement rather than replace ordinary unit tests.
5. **Build Checks.** Map stable C/J identifiers to specifications and E/D/X/B. One Check may cover multiple items when its driver, expected result, failure state, and observation are genuinely the same.
6. **Rescan final code.** Reconcile expected and actual denominators, C/J mappings, and runner registration before formal review.
7. **Review separately.** Check implementation completeness, test evidence, and code quality as distinct concerns. For Bugs and high-risk behavior, prove that restoring the wrong behavior would make the regression test fail.
8. **Execute verification.** Run affected unit tests, functional Checks, journeys, and project runners in the registered verification environment—never in production.
9. **Close the loop.** Reconcile permanent specifications, denominator lists, Checks, environments, contracts, indexes, gaps, decisions, and execution status.

## Verification results

- `PASS`: executed against the target implementation and passed.
- `PASS-SUBSTITUTE`: executed with a registered substitute; only the declared scope is proven.
- `FAIL`: actual behavior differs from the expected result.
- `BLOCKED`: an executable Check exists, but required evidence remains unavailable after reasonable alternatives were attempted.
- No current result: no valid execution result was produced.

`BLOCKED` is a last-resort evidence state, not a substitute for missing tests, runners, drivers, observations, or test seams.

## Existing-project baseline

### `specs-init`

Inventories functionality, scans entrypoints, schemas and data access, reconstructs execution relationships, identifies conclusion-changing behavior, builds E/D/X/B, restores specifications, records deviations and pending decisions, and independently rescans all four denominator categories.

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

- Coverage is an engineering direction, not an impossible gate that encourages giving up.
- Long-lived asset quality takes priority over speed.
- Missing evidence remains visible; local uncertainty blocks only affected scope.
- Unit tests and project Checks complement each other.
- Green execution is not proof of good assertions.
- Existing valid assets are reused; equivalent Checks are not duplicated for counts.
- Verification runs in controlled environments, never production.
- Automation performs mechanical reconciliation; agents perform semantic review.
- Developers decide product ambiguity and authorize sensitive actions.
- The process must remain practical enough to use continuously.

---

# 覆盖驱动的 Agent 开发流程

> **一套让 AI 编程 Agent 证明“做全了”，而不只是“写完了代码”的软件工程流程。**

由 **[hejgelato](https://github.com/hejgelato)** 原创并维护。

任何个人或组织均可下载、修改并在个人或内部项目中使用本流程，包括用于商业软件开发；但不得再次发布、分发、镜像、转卖、重新打包，也不得发布修改版或将其冒充为自己的原创成果。

使用本流程开发出来的软件和其他工作成果不受本许可证限制。本项目是**源码可见项目，不是开源项目**。详见 [LICENSE.md](LICENSE.md) 与 [NOTICE.md](NOTICE.md)。

Coverage-Driven Agents 将需求、规格、项目事实、实现、Review、可执行 Checks、验证环境和交付收尾连接成一套可长期维护的闭环。

大多数 AI 编程流程擅长生成“看起来合理”的代码修改，却不能稳定回答：Agent 是否理解了完整需求？是否找到所有接口、任务、脚本、worker 和消费者？是否覆盖关键表、字段、状态、约束和副作用？测试能否在实现错误时真正失败？还有什么被遗漏？

这套流程不把“测试全绿”直接等同于“项目已经覆盖”。它先建立项目的覆盖分母，再让规格、实现、Review 和可运行 Checks 逐项映射回分母。目标不是更多文档、更多测试或更多 Agent 工作量，而是**可信的覆盖**。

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
2. **规格：** 记录需求、AC、权限、数据与状态规则、边界、失败、契约和受影响分母。
3. **方案：** 确定实现位置、调用方和下游、分母增量、关键风险、测试接缝、环境能力和观察点。
4. **实现：** 同时维护代码、单元测试和项目 Checks；Checks 不取代单元测试。
5. **检查项：** 每条 Check 映射具体规格和分母，不为凑数量复制等价检查。
6. **最终代码反扫：** 重新扫描实际 E/D/X/B，发现编码中新增但方案和测试没有跟上的分支。
7. **Review：** 分别复查实现完整度、测试是否真能拦住错误，以及代码质量和整体闭环。
8. **验证：** 运行受影响单元测试、功能 Checks、执行旅程和必要的全量 runner。
9. **收尾：** 同步规格、分母、Checks、验证环境、契约、索引、缺口和执行结果。

## 旧项目铺底

- **`specs-init`：** 枚举功能，扫描入口、schema、迁移、ORM、SQL 和读写点，还原执行关系和行为分母，建立 E/D/X/B，恢复规格，并独立反扫核对。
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

- 覆盖是持续逼近的工程目标，不是达不到就摆烂的机械门槛。
- 长期资产质量优先，不为速度制造低质量规格和 Checks。
- 缺少的证据保持可见，局部不确定只阻塞受影响范围。
- 单元测试与项目 Checks 相互补充；runner 变绿不等于判据可靠。
- 已有可信资产优先复用，不为凑数量复制等价检查。
- Checks 只在受控验证环境运行，不在线上运行。
- 自动化负责机械对账，Agent 负责业务语义复查。
- 开发者负责产品裁决和敏感操作授权。
- 流程必须能长期执行，而不是只在文档里显得完美。
