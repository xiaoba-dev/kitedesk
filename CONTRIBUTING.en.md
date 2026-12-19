[KiteDesk](README.en.md)　/　[简体中文](CONTRIBUTING.md) · **English**

# Contributing to KiteDesk

**Did a follow-up fail?** Keep the original wording. It helps us tell a table recognition error from a lost reference. Questions, suggestions and issue reports need no DCO sign-off.

## Choose a starting point

| Goal | First step |
| --- | --- |
| Report a problem | [Search existing issues](https://github.com/xiaoba-dev/kitedesk/issues), then [choose a form](https://github.com/xiaoba-dev/kitedesk/issues/new/choose). Chinese and English are both welcome. |
| Improve docs or translations | Send a small pull request directly. Keep the Chinese button labels and check the corresponding text in the other language. |
| Add a test case | Change one detail in the [fictional sample](Tests/Fixtures/board-c.png), such as a tie for first place. Explain the expected behavior. |
| Change code | Reproduce the bug in a test first. Discuss new permissions, networking, dependencies or changes in scope in an issue before implementation. Describe which data would go where. |

Use fictional data only. Leave out work documents, personal paths, screen recordings, audio, signing material, credentials and build caches. See [security reporting](SECURITY.md#english) for potential unauthorized access or data leaks. Follow our [community guidelines](CODE_OF_CONDUCT.md#english).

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
4. Read the proposal below, review your commits and open a pull request against `main` in `xiaoba-dev/kitedesk`. Use the template to explain the change, tests and third-party sources.
5. Maintainers review scope, rights, privacy, tests and reproducibility. Address feedback in the PR. Preserve authorship and sign-offs on merge. Release notes can credit contributors by linking to the PR.

## Local checks

Run `bash scripts/ci.sh check` at the repository root for license, link and workflow checks. For code changes, also run `bash scripts/ci.sh mac` on a Mac. Use Git, Python 3.9+, Ruby and Swift 5.10+. Before pushing, run `python3 -B scripts/ci_guard.py "$(git merge-base origin/main HEAD)" --public` to inspect committed changes, including intermediate commits. Review diffs and messages before the first push. CI cannot protect content already uploaded. Discuss new binary fixtures or system control capabilities first.

## Proposed DCO 1.1 policy

> **Draft only.** The project remains under [MIT](LICENSE), with no separate CLA required. Manual review would begin for new contributions after maintainers announce an effective date. There is no automated gate or retroactive rewrite of existing commits.

**When would this apply?** Sign-off is voluntary today. If approved, we will publish the same effective time in UTC in both guides. We propose using the original PR creation time, including drafts. Earlier PRs keep their original rules even if reopened, marked ready or updated. Reviewers would check every commit in PRs opened on or after that time, including PRs from maintainers.

**Scope.** The proposal covers commits from contributors and maintainers containing code, docs, translations, fixtures or artwork. Feedback requires no sign-off. Before including work from an issue in the repository, ask its author for a patch or confirm permission separately.

Read the [Developer Certificate of Origin 1.1](https://developercertificate.org/). Signing off a commit certifies your right to submit the contribution under MIT. It also acknowledges that your contribution and the personal information submitted with it may be kept publicly indefinitely and redistributed. You retain your copyright. Confirm employer and third-party permissions and preserve required notices.

**Check your email first.** Your name and commit email will be public. Consider configuring your [GitHub noreply address](https://docs.github.com/en/account-and-profile/reference/email-addresses-reference) beforehand. For your own commits, keep author and sign-off identities consistent.

```sh
git commit -s -m "Cover a tie for the highest score"
git log -1 --format=%B
```

Check for your `Signed-off-by` line at the end of the commit message. Lowercase `-s` adds a declaration. Uppercase `-S` requests a cryptographic signature. For edits made in the browser, check the resulting commit message too.

**Missing sign-off?** If the latest commit is yours and has not been shared, confirm you can sign off, then run `git commit --amend --no-edit -s` and check again. For a shared branch or multiple authors, coordinate in the PR and let each author correct their own commits. Never sign for another person or overwrite shared history unilaterally.

**Working together.** Sign only for your own contribution. For a joint commit, each co-author should personally confirm and add their own sign-off. A `Co-authored-by` trailer alone is insufficient. Ask the original author if identity or permission is unclear.

**Maintainer review.** Before merging, review the author names, email addresses and sign-off trailers for every commit in the current PR. Examples in the body, checkboxes and the merger’s signature cannot cover someone else. Once the policy takes effect, wait for the original authors to fix missing or mismatched sign-offs. Review again after any update. Preserve credits, sign-offs and a link to the original PR when squashing. This draft does not block merges.

**AI assistance.** Tools are welcome. Explain material use, how you checked sources and what you tested. Review the work yourself and take responsibility for your sign-off. Leave out anything you cannot confirm you have the right to submit.
