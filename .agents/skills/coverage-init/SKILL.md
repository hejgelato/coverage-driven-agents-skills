---
name: coverage-init
description: 由用户显式触发，对旧项目或已经部分铺底但覆盖可信度不足的项目，从验证环境、规格与覆盖范围、Checks 到实际运行做一次完整核对和补齐。
---

# 建立并运行项目覆盖基线

由开发者显式触发。先盘点现有资产，记录被测版本与环境指纹。阶段按需读取，已有可靠资产复用，交接按 [本轮材料](../../references/文档结构.md#本轮材料)。

1. [env-craft](../env-craft/SKILL.md) 核对启动、连接、数据与重置能力，检查特有条件随建设补齐。
2. [specs-init](../specs-init/SKILL.md) 从代码和运行事实恢复规格并按四视角核对。
3. [checks-init](../checks-init/SKILL.md) 核对已有检查，补环境、C / J、测试代码和 runner；规格或环境缺口只退回对应范围。需要修改产品代码或测试接缝时按对应开发流程 Review 与验证，再回本阶段。
4. [verify-craft](../verify-craft/SKILL.md) 验证最终组合，跑项目原有单元测试和全量 C / J。可复用 checks-init 在同一最终版本和适用环境取得的全量证据；按 runner 规则补跑未执行或已失效范围。区分业务失败、runner 故障与环境问题。
5. [closeout-craft](../closeout-craft/SKILL.md) 核对规格与 Checks 的实际交付范围，按 [覆盖报告](../../references/覆盖对账.md#覆盖报告) 在会话或 PR 汇报。
