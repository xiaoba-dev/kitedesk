# 参与 KiteDesk

从一张合成表格和两句自然提问开始。使用虚构内容，不上传私人窗口、对话、录音、访问凭据或客户文档。

1. 先用 [Regional planning](Tests/Fixtures/board-c.png) 描述可复现的问题，再补充最小样例。
2. 写清 macOS 版本、输入方式、首问与追问、预期答案和实际表现。语音测试请区分实际听到的播报与字幕。
3. 如果问题涉及停止，记录触发阶段、停止方式、共享和收音是否关闭。

修改前后运行 `swift test`。表格识别与同音词用例在 `Tests/KiteCoreTests/SceneTests.swift`，对话与接管用例在 `DialogueTests.swift`。语音测试使用模拟转写和内存合成，不代表真人实测。用 `bash scripts/build.sh` 打包，再按[首页](README.md)核对原句。请勿提交签名材料、个人路径、缓存或录音。
