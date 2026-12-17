# 权限与数据处理 · Permissions and data

[English](#english) · [首页](../README.md)

## 在你点按钮之前

只想试一试，点「试用样表」再打字。KiteDesk 会读取应用内的[合成图片](../Tests/Fixtures/board-c.png)，不需要选择窗口、麦克风或模型账号。

| 你做的事 | 应用处理的内容 | 如何结束 |
| --- | --- | --- |
| 选择窗口 | 通过 macOS 系统选择器取得单个窗口的画面，持续识别可见表格。窗口流不采集音频。 | 在应用中点「停止」或按 Esc。 |
| 打字提问 | 用识别出的行列和上轮所指的行查找答案，显示来源。 | 停止、换来源或识别出的表格发生变化时清空对话。 |
| 点击麦克风 | 首次请求语音识别和麦克风权限。授权后需再次点击。仅在设备支持端侧中文识别时开始语音问答。 | 收音时说“停止”，或使用窗口内的停止控件。 |

三轮结束只关闭语音。结束前请确认状态回到「本机只读」。若仍有异常，退出应用并查看[安全报告](../SECURITY.md)。

## 工作原理

[单窗口采集](../Sources/KiteDesk/Sharing.swift) → [Vision 文字识别](../Sources/KiteCore/Recognition.swift) → [行列与指代匹配](../Sources/KiteCore/Scene.swift) → [答案、来源行与播报](../Sources/KiteDesk/Companion.swift)。

社区版按本机规则回答，不会调用外部模型。窗口内可见的其他内容也可能进入识别流程。[过滤规则](../Sources/KiteCore/ScreenSafety.swift)只覆盖部分模式。请先关闭敏感内容，避免分享包含密码、私人对话或客户资料的窗口。公开反馈仅使用虚构示例。

## English

[Home](../README.en.md) · [Security](../SECURITY.md#english)

For a first try, choose 试用样表 (Try sample) and type. This reads the bundled [fictional image](../Tests/Fixtures/board-c.png) without sharing a window, opening the microphone or requiring a model account.

| Your action | What KiteDesk processes | How it ends |
| --- | --- | --- |
| Select a window | The macOS picker selects one window. KiteDesk keeps recognizing visible tables. Window capture excludes audio. | Click 停止 (Stop) or press Esc in KiteDesk. |
| Type a question | Local lookup uses the recognized rows, columns and previous row reference. The answer includes a source row. | Stopping, switching sources or a change to the recognized table clears the conversation. |
| Click the microphone | Grant speech recognition and microphone access, then click again. Voice requires on-device Mandarin recognition. | Say 停止 while listening, or use the stop controls in the window. |

After three turns only voice ends. Check for 本机只读 (local, read-only) before leaving. Quit and see the security policy if the status seems wrong.

[Single-window capture](../Sources/KiteDesk/Sharing.swift) → [Vision text recognition](../Sources/KiteCore/Recognition.swift) → [table lookup](../Sources/KiteCore/Scene.swift) → [answer, evidence and playback](../Sources/KiteDesk/Companion.swift).

The community app uses local rules and does not call external models. Other visible content in the selected window may also be processed. [Filtering](../Sources/KiteCore/ScreenSafety.swift) catches only some patterns. Close sensitive material before sharing. Never include passwords, private messages or client data. Use fictional data in public feedback.
