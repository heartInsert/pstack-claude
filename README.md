# pstack (Personal Antigravity Engineering Kit)

独立演进的个人 **Antigravity 原生工程方法论内核**（源仓：`heartInsert/pstack-claude`）。

核心原则：**通用工程能力留在内核，所有项目特性留在各业务仓库**。跨项目零耦合、零其他 IDE 翻译包袱、基于标准 5 槽位适配任意仓库。

---

## 一、两层架构：内核 vs 项目外设

```text
1. 个人通用内核（本仓库 -> 同步至本机 ~/.gemini/config/skills/ 与 AGY Cloud 个人薄入口）
   ├── plugins/pstack/skills/          # 44 个纯 Antigravity 原生技能（含 poteto-mode、thermos、architect、reflect 等）
   │   └── poteto-mode/
   │       ├── SKILL.md                # 总控编排 + 5 个标准项目扩展槽定义
   │       ├── references/
   │       │   ├── operator-defaults.md     # 跨项目个人默认习惯（不含单项目假设）
   │       │   ├── agy-tools.md             # Antigravity 专项约束与云端 devbox 回退
   │       │   ├── principles.md            # 24 条工程原则汇总（不占 / 菜单）
   │       │   └── project-adapter-guide.md # 新项目接入规范与可直接套用模板（供 Agent 读取）
   │       └── scripts/
   │           └── check-workflow.mjs       # 校验项目的 .agents/workflow.md（向后兼容旧 playbooks）
   └── tools/
       ├── sync-agy-skills.sh          # 本机一键同步到 ~/.gemini/config/skills/
       ├── build-agy-cloud-skills.sh   # 生成 AGY Remote Agents 跨项目云端薄入口
       └── validate-skills.mjs         # 校验 frontmatter、<=24KB 上限与内部链接

2. 各业务项目仓库（零内核锁定，行业通用接口）
   ├── Level 0（零配置）：什么都不用建，直接跑 /pstack-poteto-mode
   ├── Level 1（推荐，80% 项目）：根目录 AGENTS.md + 可选 .agents/skills/verify/SKILL.md
   └── Level 2（重度治理大仓）：Level 1 + .agents/workflow.md（5 槽位）+ 业务专属 skills
```

---

## 二、新项目接入规范（3 档渐进）

开新项目时，只需要让 Agent 读取已安装的 `poteto-mode/references/project-adapter-guide.md`（或直接对它说“按 pstack 规范帮我初始化这个项目的 `AGENTS.md`”），即可自动套用标准模板。

### 1. 规则归属三分法
- **放本仓库（内核）**：在 **≥2 个项目**都成立的工程习惯、审查视角或 Antigravity 运行时防错（**Rule of Two**）。
- **放目标项目 `AGENTS.md`**（Antigravity 自动注入系统规则）：项目静态事实——目录结构、构建/测试命令、Git 合并策略（`--merge` 或 `--squash`）、人工审批红线。
- **放目标项目 `.agents/skills/verify/SKILL.md`**：项目专属的真实验证驱动（起服务、跑单测、浏览器/模拟器截图、环境清理）。
- **放目标项目 `.agents/workflow.md`**（仅 Level 2 复杂仓库需要）：按 5 个标准槽位声明必须在生命周期各阶段执行的项目钩子，**不重复抄写 `AGENTS.md` 中的静态事实**。

### 2. `.agents/workflow.md` 5 槽位契约

全部槽位均为可选，缺省时 `poteto-mode` 自动回退到通用默认：

| 槽位标题 | 职责 | 缺省默认行为 |
| :--- | :--- | :--- |
| `## Preflight` | 开工前检查（如建单、抢锁、worktree 约定） | 仅检查 `git status --short --branch` 与干净工作区 |
| `## Development` | 契约优先顺序、领域不变量、迁移纪律 | 按常规最小改动推进 |
| `## Verify` | 专属调度器、模拟器/真机截图门禁、清理动作 | 优先跑 `.agents/skills/verify/`，否则按 `AGENTS.md` 命令实测 |
| `## Land` | PR 证据校验、CI 等待脚本、合并方式、看板收敛 | 遵循仓库现有合并习惯，高危发布/迁移/凭据保持人工审批 |
| `## Reflect` | 会话复盘后的 Issue / 看板沉淀路由 | 直接输出补丁或更新本地文档，仅在仓库使用 GitHub Issues 时查重建单 |

校验任意项目的 `.agents/workflow.md`：

```bash
node "$HOME/.gemini/config/skills/poteto-mode/scripts/check-workflow.mjs" "$PWD"
```

---

## 三、本机同步、云端部署与日常维护

### 1. 修改内核后的 4 步闭环（本机）

```bash
cd ~/Workspace/tools/pstack-claude

# 1. 校验 frontmatter、<=24KB 体积上限、内部链接与路径
node tools/validate-skills.mjs plugins/pstack/skills

# 2. 同步至本机 Antigravity 全局目录（保留你的其他非 pstack 自定义技能）
bash tools/sync-agy-skills.sh

# 3. 如有在用的 Level 2 项目，校验其 workflow 槽位
node ~/.gemini/config/skills/poteto-mode/scripts/check-workflow.mjs /path/to/repo

# 4. 提交并推送至 origin/main，然后重跑一次 sync 记录干净的提交 SHA
git add -A && git commit -m "..." && git push origin main
bash tools/sync-agy-skills.sh
```

### 2. AGY 云端（Remote Agents）跨项目使用

```bash
# 生成轻量云端薄入口（默认：pstack-poteto-mode, pstack-reflect, pstack-thermos, pstack-ketchup）
bash ~/Workspace/tools/pstack-claude/tools/build-agy-cloud-skills.sh
```

将 `dist/agy-cloud-skills/` 下的目录上传到 Antigravity **Customizations > Skills**（Global）。之后在任意云端项目里直接调用 `/` 命令，都会自动拉取本仓最新内核并叠加当前仓库的 `AGENTS.md` / `.agents/workflow.md` / `.agents/skills/verify/`。

> 仅在调整“上传哪些 `/` 命令”或修改薄入口脚本本身时，才需要重新生成并覆盖上传云端薄入口；日常内核更新会自动随 `origin/main` 生效（锁定特定 SHA 的 Level 2 项目除外）。

---

## 四、演进纪律

1. **Rule of Two**：单项目特例永远留在那个项目里；至少在第二个项目再次遇到时，再抽象回本内核。
2. **原生 Antigravity 优先**：始终使用内置 `self` / `research` 子 Agent（避免自定义 Agent 4x 计费），按需使用 `update_steps`、`run_workflow`、`artifacts`，不引入其他 IDE 兼容层。
3. **持续做减法**：随模型能力提升，定期通过 `/pstack-reflect` 删除过时微操提示，保持每个 `SKILL.md` 简洁且远低于 24 KB。
