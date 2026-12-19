[KiteDesk](README.md)　/　**简体中文** · [English](CONTRIBUTING.en.md)

# 参与 KiteDesk

**有一句话答错了？** 先把它写下来。原句能帮我们分清是表格读错了，还是追问没接上。报错、建议和讨论都不需要签署 DCO。

## 选一种参与方式

| 想做什么 | 从这里开始 |
| --- | --- |
| 反馈问题 | 先[搜索已有 Issue](https://github.com/xiaoba-dev/kitedesk/issues)，再[选择反馈类型](https://github.com/xiaoba-dev/kitedesk/issues/new/choose)。中英文均可。 |
| 改进翻译或文档 | 小改动直接提 PR，保留中文按钮原文，核对另一种语言的对应段落。 |
| 补充测试样例 | 从[虚构样表](Tests/Fixtures/board-c.png)出发，只改变一个条件，例如两座城市并列第一。写清期望结果。 |
| 修改代码 | 修复先附能复现问题的测试。涉及新权限、联网、依赖或功能范围，先开 Issue 说明用途和数据去向。 |

请只使用虚构数据。不要上传工作表原件、个人路径、屏幕录像、音频、签名材料、凭据或构建缓存。可能涉及越权或数据泄露时，先看[安全报告](SECURITY.md)。参与讨论请遵守[社区约定](CODE_OF_CONDUCT.md)。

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
4. 阅读下方签署提案，检查自己的提交，再向 `xiaoba-dev/kitedesk` 的 `main` 提交 PR。按模板说明前后变化、验证结果和第三方素材来源。
5. 维护者检查范围、归属、隐私、测试和可复现性。修改意见在 PR 内跟进。合并时保留作者和签署记录，版本记录可链接至原 PR 致谢。

## 本地检查

在仓库根目录运行 `bash scripts/ci.sh check` 检查许可、链接和工作流。涉及代码时，在 Mac 上再运行 `bash scripts/ci.sh mac`。需要 Git、Python 3.9+、Ruby 和 Swift 5.10+。提交前可运行 `python3 -B scripts/ci_guard.py "$(git merge-base origin/main HEAD)" --public` 核对本分支已提交的改动。它检查中间提交，无法保护已经上传的内容。请在首次推送前人工检查差异和提交说明，新增二进制样本或系统控制能力请先讨论。

## DCO 1.1 签署提案

> **草案，尚未生效。** 目前保留 [MIT](LICENSE)，不要求另签 CLA。拟在维护者公布生效日期后，按以下规则人工检查新的贡献提交。不会追溯重写已有提交，也没有启用自动拦截。

**适用范围**　贡献者和维护者提交的代码、文档、翻译、样表和设计资源。Issue 中提供反馈无需签署。若要将评论中的作品收录进仓库，请原作者提交补丁或另行确认授权。

阅读 [Developer Certificate of Origin 1.1 原文](https://developercertificate.org/)。每次签署表示你有权按项目的 MIT 许可提交贡献，并理解贡献及随附的个人信息可长期公开、再分发。签署不会转移著作权。若工作属于雇主或包含他人成果，请先确认授权并保留必要的许可和署名。

**签署前先核对邮箱。** Git 会把姓名和提交邮箱写入公开历史。若希望隐藏个人邮箱，可先配置 [GitHub 提供的 noreply 邮箱](https://docs.github.com/en/account-and-profile/reference/email-addresses-reference)。对本人的提交，请让作者与签署身份一致。

```sh
git commit -s -m "Cover a tie for the highest score"
git log -1 --format=%B
```

检查提交消息末尾是否有自己的 `Signed-off-by` 行。`-s` 添加来源声明，与 `-S` 的加密签名用途不同。网页编辑时也请核对最终提交消息。

**漏签怎么处理？** 如果是自己最后一次尚未分享的提交，确认有权签署后运行 `git commit --amend --no-edit -s`，再检查消息。已分享的分支或多作者提交，请先在 PR 协商，由原提交人更正。勿替他人签署或直接覆盖共享历史。

**AI 辅助贡献**　欢迎使用辅助工具。请说明实质性使用范围、你核验过的来源和测试结果。由提交人审阅、负责并亲自签署。无法确认有权提交的内容请先移除。
