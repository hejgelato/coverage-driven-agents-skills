---
name: verify-craft
description: "选择验证层次、补检查或运行器、执行验证，判断测试结果能否证明本轮需求。"
---

同一任务首次使用 craft 时读[协作原则](../craft-shared/协作原则.md)。

# 查覆盖

共用规则在权威模块验证，各入口只验接入和独有差异。选代表路径核对最终结果和禁止的副作用。用反例暴露绕行、下游改写和重复执行。替身不得绕过被测决策。

按 [Checks](../craft-shared/Checks.md) 选强度，优先复用证据。设计新检查、使用替身、处理旧失败或评测波动时查[测试架构](../craft-shared/测试架构.md)。改动检查同步编号映射，不能为通过而放宽有效判据。

# 跑验证

运行受影响的标准测试与检查。用户要求全量、需要全套 C / J（[强度分档](../craft-shared/Checks.md#强度分档)）或影响无法界定时走项目全量入口。核对版本、环境、计划、实际执行和终态。基线有失败时按场景和原因比较，区分新增、遗留和未验证。

按[结果口径](../craft-shared/Checks.md#简单输出格式)报告证据与缺口。环境不足用 [env-craft](../env-craft/SKILL.md)，实际偏差用 [bugfixing-craft](../bugfixing-craft/SKILL.md)。
