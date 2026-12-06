---
name: pstack-principle-migrate-callers-then-delete-legacy-apis
description: "【原则·迁完即删旧接口】内部新接口同波迁移调用点并删旧代码。"
user-invocable: false
---

# Migrate Callers Then Delete Legacy APIs

- Update tests to assert the new contract, and delete tests that only protect pre-refactor implementation details

**When this applies:**
- No external users depend on backward compatibility
- The project can absorb coordinated breaking changes
- The new API is part of a simplification or refactor initiative
