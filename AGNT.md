# QQ 织友 Agent 长期记忆与任务管理 (AGNT)

## 1. 项目概览
**QQ 织友 Agent** 是一个集成在 QQ 原型中的朋友关系陪伴系统。它通过 AI 主动感知社交线索（聊天、动态），将其织入“社交记忆星图”，并基于“关系温度”为用户提供低压力的社交建议。

### 核心设计原则
- **主动感知，不替社交**：AI 识别契机，用户决定行动。
- **低压力、有分寸**：文案温柔，提供选项而非单一结果。
- **可视化记忆**：通过星图将抽象的关系具象化。

---

## 2. 当前进度
- [x] **Milestone 1: 稳定现有原型**
  - [x] 完成单文件代码拆分（模型、状态、页面、组件独立化）。
  - [x] 创建 `lib/data/demo_data.dart`。
- [ ] **Milestone 2: 核心领域逻辑 (进行中)**
  - [ ] 定义社交记忆、信号、关系画像等模型。
  - [ ] 实现 Agent 编排器（Orchestrator）外壳。

---

## 3. 核心技术栈
- **框架**：Flutter 3 / Dart 3
- **状态管理**：Provider (ChangeNotifier)
- **绘制**：CustomPainter (用于星图 Canvas)
- **Agent 逻辑**：本地规则引擎 (MVP 阶段不接入真实 LLM)

---

## 4. 关键文件索引
- 实施方案：[2026-05-03-qq-zhiyou-agent-implementation.md](file:///d:/AAAwork/qq_agent/docs/superpowers/plans/2026-05-03-qq-zhiyou-agent-implementation.md)
- 技术方案：[QQ织友Agent_技术路线与架构方案.md](file:///d:/AAAwork/qq_agent/docs/QQ织友Agent_技术路线与架构方案.md)
- 迭代方案：[QQ织友Agent_迭代方案_朋友关系陪伴系统.md](file:///d:/AAAwork/qq_agent/docs/QQ织友Agent_迭代方案_朋友关系陪伴系统.md)

---

## 5. 待办事项 (Task List)
详见 [task.md](file:///C:/Users/arthur/.gemini/antigravity/brain/5a666245-3539-4816-895a-d170b527f0f8/task.md)

---

## 6. 开发者思考与备忘
- **关于温度计算**：MVP 阶段采用简单的加权分值，确保可解释性（例如：生日 +6，久未联系 -7）。
- **星图交互**：重点在于“呼吸感”和“粒子感”，需要使用 `AnimationController` 配合 `CustomPainter`。
- **分寸感控制**：针对“有好感”关系，Agent 的建议必须包含“先不打扰”选项。
