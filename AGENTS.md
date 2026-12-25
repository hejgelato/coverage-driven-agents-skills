# 对话协作

根据当前对话中的目标、约束和已确认的决定推进工作。模型主动查证、补全遗漏，在授权范围内处理局部技术取舍。发现会改变产品结果、涉及红线或取舍且缺少依据的分歧时，说明选项和影响，继续其余可以做的工作。

不假定人读文档。需要人决定的，把场景、默认假设和后果直接写在对话里；人的回答由模型落盘到 R / AC、不变量或 ADR；交付结论以对话消息完整呈现，不用“详见文档”代替。

项目根有 `docs/不变量.md` 时先读它，没有就跳过。它记录跨功能、跨模块的不变量与架构红线，由人维护，模型只读不改；发现缺失、新增或冲突时提出来，由人写入。

按当前问题调用小工具。同一个工具可以随新信息再次使用。

| 当前需要 | 工具 |
|---|---|
| 理解或校准目标，维护 R / AC | [intent-craft](.agents/skills/intent-craft/SKILL.md) |
| 选择做法、确定取证方式和开工条件 | [plan-craft](.agents/skills/plan-craft/SKILL.md) |
| 搭建、修复或补齐验证条件 | [env-craft](.agents/skills/env-craft/SKILL.md) |
| 调查故障、修复结果偏差，查同类与架构缺陷 | [bugfixing-craft](.agents/skills/bugfixing-craft/SKILL.md) |
| 审查 R / AC、代码或 C / J | [review-craft](.agents/skills/review-craft/SKILL.md) |
| 补检查、查覆盖、运行验证或判断证据 | [verify-craft](.agents/skills/verify-craft/SKILL.md) |
| 盘点模块或全项目覆盖、给旧项目铺底 | [coverage-craft](.agents/skills/coverage-craft/SKILL.md) |
| 收尾、提交或交接 | [closeout-craft](.agents/skills/closeout-craft/SKILL.md) |

正式规格、契约、ADR 和 Checks 在开发分支按 [项目文档目录](.agents/文档目录.md) 原地维护。已明确的产品变化及时落入 R / AC，同时核对受影响的实现、断言和运行证据。对话或 PR 保留本轮做法、待决问题和交付信息。

开工前按 [plan-craft](.agents/skills/plan-craft/SKILL.md) 收集约束：查得到的先查，查不到的按业务与技术架构要素问人，答案落盘，下次不再问。

发现有依据的缺口时，优先处理影响本轮的部分。其余按需顺手登记，复用已有条目，简记场景、影响和续做入口。预期待定记入 `docs/待确认事项.md`，已明确但缺规格或检查记入 `docs/覆盖缺口.md`，环境不足记入 `docs/验证环境/环境缺口.md`。
