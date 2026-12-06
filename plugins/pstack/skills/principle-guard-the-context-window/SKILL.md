---
name: pstack-principle-guard-the-context-window
description: "【原则·保护上下文】大输出与扇出交给子 Agent，主线程只留摘要。"
user-invocable: false
---

# Guard the Context Window

**Why:** Context overflow degrades reasoning quality, creates compression artifacts, and halts progress.

**Pattern:**
- **Size phases and cap scope.** Limit files per phase, set turn budgets, account for mechanism costs.
