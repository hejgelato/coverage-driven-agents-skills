---
name: verify-craft
description: "选择验证层次、补检查或运行器、执行验证，判断测试结果能否证明本轮需求。"
---

同一任务首次使用 craft 时读[协作原则](../craft-shared/协作原则.md)。

# 查覆盖

沿 AC、契约或不变量追到 C / J、实际运行目标和断言。确认输入能触发当前场景，驱动走到所需边界，断言能区分正确结果和可信反例。仅编号对应或用例通过不足以证明覆盖。

按 [Checks](../craft-shared/Checks.md) 选强度，优先复用证据。设计新检查、使用替身、处理旧失败或评测波动时查[测试架构](../craft-shared/测试架构.md)。改动检查同步编号映射，不能为通过而放宽有效判据。

# 跑验证

运行受影响的标准测试与检查。用户要求全量、需要全套 C / J（[强度分档](../craft-shared/Checks.md#强度分档)）或影响无法界定时走项目全量入口。核对版本、环境、计划、实际执行和终态。基线有失败时按场景和原因比较，区分新增、遗留和未验证。

按[结果口径](../craft-shared/Checks.md#简单输出格式)报告证据与缺口。环境不足用 [env-craft](../env-craft/SKILL.md)，实际偏差用 [bugfixing-craft](../bugfixing-craft/SKILL.md)。
