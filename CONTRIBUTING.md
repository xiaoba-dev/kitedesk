[KiteDesk](README.md)　/　**简体中文** · [English](CONTRIBUTING.en.md)

# 参与 KiteDesk

**有一句话答错了？** 先把它写下来。原句能帮我们分清是表格读错了，还是追问没接上。报错、建议和讨论都不需要签署 DCO。

## 选一种参与方式

| 想做什么 | 从这里开始 |
| --- | --- |
| 反馈问题 | 先[搜索已有 Issue](https://github.com/xiaoba-dev/kitedesk/issues)，再[选择反馈类型](https://github.com/xiaoba-dev/kitedesk/issues/new/choose)。中英文均可。 |
| 改进翻译或文档 | 小改动直接提 PR，保留中文按钮原文，核对另一种语言的对应段落。 |
| 补充测试用例 | 参考[虚构样表](Tests/Fixtures/board-c.png)，在 [SceneTests.swift](Tests/KiteCoreTests/SceneTests.swift) 中用 Swift 构造两座城市并列第一的情况，写明预期结果。CI 会拒绝新增或修改的 PNG 文件。需要新图片时，请先开 Issue 说明来源和用途。 |
| 修改代码 | 修复先附能复现问题的测试。涉及新权限、联网、依赖或功能范围，先开 Issue 说明用途和数据去向。 |

请只使用虚构数据。不要上传工作表原件、个人路径、屏幕录像、音频、代码签名材料、凭据或构建缓存。可能涉及越权或数据泄露时，先看[安全报告](SECURITY.md)。参与讨论请遵守[社区约定](CODE_OF_CONDUCT.md)。

## 一份有用的反馈

- 提供 macOS 和 KiteDesk 版本、输入方式、样表或选窗方式。
- 保留原始的首问、追问、预期结果与实际结果。改问法后的表现另记。
- 语音问题请分别写清听写文字、界面答案和实际听到的播报。没看清就写“不确定”。
- 停止问题请记录当时在收音、播报还是等待，怎样停止，之后共享、收音和播报各自是什么状态。

例如，内置样表中先问“分数最高的是哪个城市？”，再问“它的分数是多少？”。预期是 Lima 和 89。若系统把“它”听成“他”，请保留这个差异。

## 从修改到合并

1. Fork 仓库，从最新的 `main` 建一个分支。一个 PR 尽量只解决一个问题。
2. 在 [SceneTests.swift](Tests/KiteCoreTests/SceneTests.swift) 检查表格与追问，在 [DialogueTests.swift](Tests/KiteCoreTests/DialogueTests.swift) 检查续听与停止。改代码请运行 `swift test` 和 `bash scripts/build.sh`。
3. 用生成的应用按[首页](README.md)复测。语音测试里的模拟转写不等于真人验证。未测的环节直接列出。仅文档改动请检查两种语言、链接与配图。
4. 检查自己的提交，向 `xiaoba-dev/kitedesk` 的 `main` 提交 PR。按模板说明前后变化、验证结果和第三方素材来源。
5. 维护者检查范围、归属、隐私、测试和可复现性。修改意见在 PR 内跟进。合并时保留作者和签署记录，版本记录可链接至原 PR 致谢。

## 本地检查

在仓库根目录运行 `bash scripts/ci.sh check` 检查许可、链接和工作流。涉及代码时，在 Mac 上再运行 `bash scripts/ci.sh mac`。需要 Git、Python 3.9+、Ruby 和 Swift 5.10+。首次推送前运行 `python3 -B scripts/ci_guard.py "$(git merge-base origin/main HEAD)" --public` 核对本分支已提交的改动。它检查中间提交，无法保护已经上传的内容。请在首次推送前人工检查差异和提交说明，新增二进制样本或系统控制能力请先讨论。

<a name="dco"></a>

## DCO 1.1 签署草案

> **目前签署自愿。** 尚未确定生效时间，缺少签署不会阻止合并。项目继续采用 [MIT](LICENSE)，无需另签 CLA。反馈、建议和讨论始终无需签署。

### 签署前先确认什么？

请先读 [Developer Certificate of Origin 1.1 原文](https://developercertificate.org/)。签署表示你有权按 MIT 许可提交这份贡献，也知悉贡献及随附的个人信息可能永久公开保存和再分发。签署本身不转让著作权。

涉及雇主、客户或第三方的作品时，先确认授权，保留必要的许可和署名。若要把评论中的作品收入仓库，请原作者提交补丁，或单独取得授权。

### 如何自愿签署？

**先核对姓名和邮箱。** 两者都会进入公开历史。若想隐藏个人邮箱，在 GitHub 的 Settings → Emails 复制自己的 [noreply 地址](https://docs.github.com/en/account-and-profile/reference/email-addresses-reference)，用它替换下方占位符，然后在本仓库运行这条命令。已配置好邮箱可跳过这一步。

```sh
git config --local user.email "YOUR_GITHUB_NOREPLY_ADDRESS"
```

确认暂存区只有本次改动，再提交并查看提交说明。

```sh
git commit -s -m "Cover a tie for the highest score"
git log -1 --format=%B
```

检查末尾的 `Signed-off-by` 行。小写 `-s` 只添加当前提交人的声明，大写 `-S` 用于加密签名。自己创作并提交时，核对作者与签署人的姓名和邮箱是否一致。网页提交后也请核对。

**漏签了？** 仅当最近一次提交由你独立完成、尚未分享、暂存区为空且你有权签署时，才用 `git commit --amend --no-edit -s` 补签，再查看提交说明。已分享或涉及多位作者时，请先在 PR 中协商，由各作者自行更正。不要代签或擅自覆盖共享历史。

### 如果草案获批，哪些 PR 适用？

我们会在中英文指南公布同一生效时刻（UTC）。以 PR **首次创建时间**为准，草稿也算。

- 生效前创建的 PR 沿用原规则，即使后来转正、重新打开或追加提交，也不追溯补签。
- 在生效时刻或之后创建的 PR，拟逐笔人工核对所有提交。代码、文档、翻译、测试样例和设计素材都在范围内，维护者和社区贡献者适用同一规则。

**共同创作。** KiteDesk 拟要求同一提交的每位作者亲自确认并留下自己的 `Signed-off-by`。`Co-authored-by` 只记录署名。正文示例、勾选框和合并者的签署都不能代签。身份或权限不清时，先向原作者核实。

**维护者复核。** 对适用的 PR，合并前逐笔比对作者及共同作者的姓名、邮箱和提交末尾的签署行。缺失或不一致时，等原作者更正。新增或替换提交后重新核对。压缩合并（Squash）前，检查最终提交说明是否保留作者署名、已确认的签署行和原 PR 链接，便于追溯原始提交。

### 用了 AI，要说明什么？

如果 AI 参与了核心代码、设计或正文的实质创作，请在 PR 中说明涉及的部分、核验过的来源、人工复核方式和测试结果。日常拼写修正、排版和译文润色无需披露。请亲自审阅并对提交负责，移除无法确认有权提交的内容。选择签署时由本人完成，AI 不能代签。
