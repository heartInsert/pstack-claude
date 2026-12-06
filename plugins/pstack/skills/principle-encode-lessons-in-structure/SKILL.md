---
name: pstack-principle-encode-lessons-in-structure
description: "【原则·结构固化教训】重复纠错写成 lint/类型/测试而非纯文字。 | Apply when you catch yourself writing the same instruction a second time, or notice a recurring correction. Encode the rule as a lint, metadata flag, runtime check, or script instead of more text."
user-invocable: false
---

# Encode Lessons in Structure

If the lesson needs judgment and cannot be encoded, make the instruction more prominent and add an example of the failure mode.

**Corollary:** If the fix is structural, only use the structural fix. The instruction is the symptom.
