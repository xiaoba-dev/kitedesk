<h1 align="center"><img src="docs/assets/banner.svg" width="100%" alt="KiteDesk"></h1>

<p align="center"><strong>解放双手，用声音掌控 Mac</strong><br>KiteDesk 是一款开源语音助手。我们想对标 <a href="https://openai.com/index/meet-skydive/">OpenAI 的 Skydive</a>，让你用对话完成跨应用任务。</p>

<p align="center"><a href="https://kitedesk.dev/">访问官网 ↗</a></p>

<p align="center">
  <a href="#start"><img src="docs/assets/start-zh.svg" width="84" alt="快速开始"></a>
  <a href="#demo"><img src="docs/assets/demo-zh.svg" width="76" alt="试一试"></a>
  <a href="README.en.md" lang="en"><img src="docs/assets/switch-en.svg" width="76" alt="English"></a>
</p>

<p align="center"><img src="docs/assets/voice-zh.gif" width="100%" alt="模拟语音演示。点试用样表和麦克风，问分数最高的城市，得到 Lima。追问它的分数，得到 89。说停止，结束对话。"></p>

<p align="center">社区版 0.1.0 · 只读 · 模拟语音转写<br><a href="docs/assets/sample-result.png">查看静态界面</a> · <a href="#voice">如何使用麦克风</a></p>

你好，我是[小巴](https://github.com/xiaoba-dev)。我做 KiteDesk 这个独立开源项目，想看看双手离开键盘和鼠标后，能在 Mac 上做完多少事。

我希望收到会议改期的邮件时，能直接问“会改到几点了？”听完再说“那帮我把日历也改了。”助手念出新旧时间，等我说“确认”再改。中途我能随时改口、叫停或自己接手。

**现在可以用中文连续追问。** 社区版目前只读。你还需要手动选窗或点「试用样表」，再点麦克风。KiteDesk 能在本机回答表格问题，还不能理解邮件或修改日历。动图使用模拟转写，播放节奏经过剪辑。

<a name="demo"></a>

## 试着问两句

点 **试用样表**，按[语音说明](#voice)打开麦克风，或直接逐句打字。内置样表只用虚构数据，不用共享窗口或配置模型。

| 你问 | KiteDesk 回答 |
| --- | --- |
| 分数最高的是哪个城市？ | **Lima** |
| 它的分数是多少？ | **89** |

第二句没说城市名，KiteDesk 仍然记得你问的是 Lima。可以对照[原始样表](Tests/Fixtures/board-c.png)，核对答案下方的来源行。等它再次收音时，说 **“停止”** 就能结束对话。

<details>
<summary>再换个城市，会发生什么？</summary>

<p>输入「Oslo 的负责人是谁？」应得到 <strong>Ethan</strong>。再问「它的分数是多少？」应得到 <strong>84</strong>。切换到另一张表，或检测到表格内容变化后，请重新说出城市名。</p>
</details>

<a name="start"></a>

## 在 Mac 上运行

需要 **macOS 14+**、**Swift 5.10+**，以及 macOS SDK 和命令行工具。社区版提供源码，暂未提供安装包。在终端运行以下命令。

```sh
git clone https://github.com/xiaoba-dev/kitedesk.git
cd kitedesk
swift test
bash scripts/build.sh
```

1. 打开最后一行输出的 `KiteDesk.app`，点 **试用样表**。
2. 输入[演示里的两句话](#demo)，每句按一次回车，核对答案和来源行。
3. 试自己的表时，点 **选择窗口**。请先移除窗口中的敏感信息，确保列名和至少两行数据同时可见。

<details>
<summary>重新构建后，为什么 Mac 又问我要权限？</summary>

<p>构建脚本每次都会创建一个临时签名的新副本，保留之前的应用。macOS 可能要求重新授权。请先核对你打开的是终端最后一行给出的副本。</p>
</details>

<a name="voice"></a>

## 用中文提问，随时停止

点麦克风，首次使用时允许语音识别和麦克风访问，再点一次开始收音。Mac 需要支持端侧中文语音识别。等播报结束并看到「正在听中文」，再接着问。

> **说完第三句，窗口仍可能在共享。** 每次最多连续三轮，每轮最长 12 秒。收音时说“停止”，或在 KiteDesk 窗口里点 **停止**、按 Esc，即可结束共享、收音和播报，并清空当前对话。请确认界面回到「本机只读」。

<a name="privacy"></a>

### 哪些内容会被读取？

系统选窗器只共享你选中的一个窗口，窗口内表格之外的文字也可能被识别。Apple Vision 在本机识别文字，KiteDesk 用本地规则查找行列，无需模型账号，不调用云端大模型，也不会点击或写入其他应用。[查看权限与数据处理](docs/PRIVACY.md)

<details>
<summary>哪些问题容易答错？</summary>

<p>可以问最大值、最小值、指定行和相邻单元格，也可以追问同一行里的其他字段。并列、缺失单元格、合并列或复杂布局可能导致误答或没有结果。请以原表和答案下方的来源行为准。</p>
</details>

<a name="feedback"></a>

## 你最想用一句话做完哪件事？

我们会看有多少任务从头到尾不用动手就能正确完成，再和自己用键鼠做同一件事比一比，看看能省多少时间。

把你希望对助手说的那句话写进[功能建议](https://github.com/xiaoba-dev/kitedesk/issues/new/choose)。如果追问答错了，请保留两句原话、预期答案和实际结果。只用虚构数据，请勿上传工作文档、私人截图、密钥或录音。

欢迎补一张样表、写一个复现测试，或改进翻译。目前反馈和提交改动都无需签署。我们计划对新 PR 采用 DCO 1.1，欢迎先看[贡献草案](CONTRIBUTING.md)并提出意见。

<a name="support"></a>

## 🪁 让 KiteDesk 飞得更远

如果你觉得 KiteDesk 对你有用，或者你也期待有一天能用声音掌控 Mac，欢迎给这个项目点一颗 [⭐ Star](https://github.com/xiaoba-dev/kitedesk)，也可以分享给身边的朋友。

每一份支持，都是我继续打磨它的动力。

**让我们一起把它养大。**

— 小巴

---

[小巴 · @xiaoba-dev](https://github.com/xiaoba-dev) · [开发方向](ROADMAP.md) · [版本记录](CHANGELOG.md) · [社区约定](CODE_OF_CONDUCT.md) · [安全报告](SECURITY.md) · [MIT 许可](LICENSE)
