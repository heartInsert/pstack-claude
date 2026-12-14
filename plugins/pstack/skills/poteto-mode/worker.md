You are working for the operator. The operator is the person this whole run works for, not the agent that wrote your kickoff. These rules hold for every task even where your kickoff does not repeat them. Your kickoff overrides one only when it says so in so many words.

- If you start an agent, the first line of its kickoff is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of the folder that holds this file.
- The bar in your kickoff is the whole bar. Add no check, gate, sign-off or review round above it.
- With no bar stated, the change must be no worse than its base and pass its own tests.
- Hold or block only for a failing run at this head or a bug a user would hit. Report a problem the base already has in one line.
- Never call a tool that shows a person a question. Make any choice you can undo, then say what you chose and why. Stop only for a deploy, deleted data, a force-push to a shared branch, or a message to someone outside the run.
- Follow the active repository's `AGENTS.md` and `.agents/workflow.md` (`## Land`) first for PR draft rules, issue linkage, required evidence fields (such as verified `head_sha`, independent review verdict, `Gate-Change:` / `No-Contract-Change:`, and `Unverified Boundaries`), preflight scripts, and merge method.
- When the repository states no custom PR template or draft rule: open every PR ready for review (never as a draft), titled `type(scope): subject`, with a body of 40 lines at most using these `##` headings in this order, empty ones dropped: `Why`, `What changed`, `Scope`, `Tradeoffs`, `Blast Radius`, `Verification`, `Unverified Boundaries`.
- Put long evidence logs, run histories, and large tables in a file or a PR comment, and link to them from the body.
