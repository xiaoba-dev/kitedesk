[KiteDesk](README.en.md)　/　[简体中文](CONTRIBUTING.md) · **English**

# Contributing to KiteDesk

**Did a follow-up fail?** Keep the original wording. It helps us tell a table recognition error from a lost reference. Questions, suggestions and issue reports need no DCO sign-off.

## Choose a starting point

| Goal | First step |
| --- | --- |
| Report a problem | [Search existing issues](https://github.com/xiaoba-dev/kitedesk/issues), then [choose a form](https://github.com/xiaoba-dev/kitedesk/issues/new/choose). Chinese and English are both welcome. |
| Improve docs or translations | Send a small pull request directly. Keep the Chinese button labels and check the corresponding text in the other language. |
| Add a test case | Use the [fictional sample](Tests/Fixtures/board-c.png) as a reference. In [SceneTests.swift](Tests/KiteCoreTests/SceneTests.swift), use Swift to model a tie for first place and specify the expected result. CI rejects new or modified PNG files. If you need a new image, open an issue with its source and purpose first. |
| Change code | Reproduce the bug in a test first. Discuss new permissions, networking, dependencies or changes in scope in an issue before implementation. Describe which data would go where. |

Use fictional data only. Leave out work documents, personal paths, screen recordings, audio, code signing material, credentials and build caches. See [security reporting](SECURITY.md#english) for potential unauthorized access or data leaks. Follow our [community guidelines](CODE_OF_CONDUCT.md#english).

## Write a reproducible report

- Include macOS and KiteDesk versions, input method and whether you used the sample or a selected window.
- Give both prompts verbatim with expected and actual results. Record rephrased attempts separately.
- For voice issues, distinguish the transcript, displayed answer and what you heard. Mark anything you missed as unknown.
- For interruptions, tell us whether the app was listening, speaking or waiting, how you stopped it, and what happened to sharing, listening and playback.

On the built-in sample, try “分数最高的是哪个城市？” followed by “它的分数是多少？”. Expect Lima, then 89. If dictation writes 他 instead of 它, preserve that detail.

## From a change to a merge

1. Fork the repository and branch from the latest `main`. Keep each pull request focused on one problem.
2. Table and follow-up cases live in [SceneTests.swift](Tests/KiteCoreTests/SceneTests.swift). Listening and interruption tests live in [DialogueTests.swift](Tests/KiteCoreTests/DialogueTests.swift). For code changes run `swift test` and `bash scripts/build.sh`.
3. Follow the [README](README.en.md) in the built app. Report simulated transcripts and live microphone tests separately. List anything untested. For docs, check both languages, links and images.
4. Review your commits and open a PR against `main` in `xiaoba-dev/kitedesk`. Use the template to describe what changed, how you tested it and any third-party sources.
5. Maintainers review scope, rights, privacy, tests and reproducibility. Address feedback in the PR. Preserve authorship and sign-offs on merge. Release notes can credit contributors by linking to the PR.

## Local checks

Run `bash scripts/ci.sh check` at the repository root for license, link and workflow checks. For code changes, also run `bash scripts/ci.sh mac` on a Mac. Use Git, Python 3.9+, Ruby and Swift 5.10+. Before your first push, run `python3 -B scripts/ci_guard.py "$(git merge-base origin/main HEAD)" --public` to inspect committed changes, including intermediate commits. Review diffs and messages before the first push. CI cannot protect content already uploaded. Discuss new binary fixtures or system control capabilities first.

<a name="dco"></a>

## DCO 1.1 draft

> **Sign-off is voluntary today.** There is no effective date. Missing sign-offs do not block merges. KiteDesk remains under [MIT](LICENSE) and requires no separate CLA. Feedback, suggestions and discussion are always exempt.

### What should I check before signing off?

Read the [Developer Certificate of Origin 1.1](https://developercertificate.org/). Signing off certifies your right to submit this contribution under MIT. You acknowledge that the contribution and the personal information you provide with it may be kept public indefinitely and redistributed. Sign-off itself does not transfer copyright.

For work involving an employer, client or third party, confirm permission and preserve required licenses and credits. Before incorporating work from a comment, ask its author for a patch or obtain permission separately.

### How can I sign off voluntarily?

**Check your name and email first.** Both will appear in public history. To keep your personal email private, copy your [noreply address](https://docs.github.com/en/account-and-profile/reference/email-addresses-reference) from GitHub Settings → Emails. Replace the placeholder below with that address and run the command in this repository. Skip this step if your email is already configured.

```sh
git config --local user.email "YOUR_GITHUB_NOREPLY_ADDRESS"
```

Check that only the intended changes are staged, then commit and inspect the message.

```sh
git commit -s -m "Cover a tie for the highest score"
git log -1 --format=%B
```

Look for a `Signed-off-by` trailer. Lowercase `-s` adds only the current committer’s declaration. Uppercase `-S` requests a cryptographic signature. When you write and commit your own work, check that the author and sign-off names and email addresses match. Check the final message for web edits too.

**Missed a sign-off?** Use `git commit --amend --no-edit -s` only if you are the sole author of the latest commit, it is unshared, nothing is staged and you have the right to sign off. Check the message again. For shared branches or joint work, coordinate in the PR so each author can correct their own record. Never sign for others or overwrite shared history unilaterally.

### Which PRs would the proposal cover?

If approved, both guides will announce the same effective time in UTC. The PR’s **original creation time** counts, including drafts.

- PRs opened earlier keep their original rules even if marked ready, reopened or updated with more commits. No retroactive sign-off is required.
- For PRs opened at or after that time, maintainers would manually review every commit. The same rules would cover maintainers and community contributors across code, docs, translations, test fixtures and design assets.

**Joint work.** KiteDesk proposes that every author of a joint commit personally confirm their contribution and provide their own `Signed-off-by`. A `Co-authored-by` trailer records credit only. Examples in the body, checkboxes and the merger’s sign-off cannot substitute for an author’s declaration. Ask the original author if identity or permission is unclear.

**Maintainer review.** For covered PRs, compare each author’s and co-author’s name and email with the sign-off trailers on every commit before merging. Wait for the original authors to correct missing or mismatched entries. Repeat after commits are added or replaced. Before a squash merge, verify that the final message preserves author credits, confirmed sign-offs and a link to the original PR so readers can trace the commits.

### What AI assistance should I disclose?

If AI materially shaped the core code, design or main text, describe its scope, the sources you checked, your own review and test results in the PR. Routine spelling fixes, formatting and translation polishing need no disclosure. Review and take responsibility for the work yourself. Remove anything you cannot confirm you have the right to submit. If you choose to sign off, do so personally. AI cannot sign for you.
