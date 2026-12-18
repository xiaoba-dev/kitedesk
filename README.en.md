<h1 align="center"><img src="docs/assets/banner.svg" width="100%" alt="KiteDesk"></h1>

<p align="center"><strong>Hands free. Voice in control.</strong><br>KiteDesk is an open-source voice assistant for Mac. We’re working toward hands-free control across apps, inspired by <a href="https://openai.com/index/meet-skydive/">OpenAI’s Skydive</a>.</p>

<p align="center"><a href="https://kitedesk.dev/en">Website ↗</a></p>

<p align="center">
  <a href="#start"><img src="docs/assets/start-en.svg" width="84" alt="Build from source"></a>
  <a href="#demo"><img src="docs/assets/demo-en.svg" width="76" alt="Try the prompts"></a>
  <a href="README.md" lang="zh-CN"><img src="docs/assets/switch-zh.svg" width="76" alt="简体中文"></a>
</p>

<p align="center"><img src="docs/assets/voice-en.gif" width="100%" alt="Silent simulation with English captions. Select the sample, tap the mic, ask which city scored highest (Lima), ask for its score (89), then say stop."></p>

<p align="center">Community Edition 0.1.0 · Read-only · Simulated Mandarin transcripts, English captions<br><a href="docs/assets/sample-result.png">Still image</a> · <a href="#voice">Use your microphone</a></p>

Hi, I’m [Xiaoba (小巴)](https://github.com/xiaoba-dev). I started KiteDesk as an independent project to see how much I could get done on my Mac without reaching for the keyboard or mouse.

Imagine reading a rescheduling email. “What time did they move the meeting to?” Then, “Update my calendar, too.” I want KiteDesk to read back both times and wait for my spoken confirmation. I should be able to change my mind, say “stop” or take over at any time.

**Today you can ask follow-up questions in Mandarin.** The community edition is read-only. You still need to select a window or choose the sample, then click the microphone. KiteDesk answers table questions on your Mac. It can’t interpret email or edit your calendar yet. The demo uses simulated transcripts and edited timing.

<a name="demo"></a>

## Try the conversation

Choose **试用样表** (Try sample). Click the microphone and follow the [voice instructions](#voice), or type the Chinese questions below one at a time. The built-in sample works without sharing a window or setting up a model.

| Say or type | Expected answer |
| --- | --- |
| 分数最高的是哪个城市？ (Which city scored highest?) | **Lima** |
| 它的分数是多少？ (What was its score?) | **89** |

KiteDesk remembers the city on the second turn. Check the source row under the answer against the [original fictional table](Tests/Fixtures/board-c.png). While the app is listening, say **停止** (Stop) to end the session.

<details>
<summary>What if you switch cities?</summary>

<p>Enter “Oslo 的负责人是谁？” (Who’s responsible for Oslo?). Expect <strong>Ethan</strong>. Ask “它的分数是多少？” again. This time you should get <strong>84</strong>. If you switch sources or the recognized table changes, name the city again.</p>
</details>

<a name="start"></a>

## Run it on your Mac

You’ll need **macOS 14+**, **Swift 5.10+**, the macOS SDK and command-line tools. The community edition ships as source only. Run these commands in Terminal.

```sh
git clone https://github.com/xiaoba-dev/kitedesk.git
cd kitedesk
swift test
bash scripts/build.sh
```

1. Open the `KiteDesk.app` printed on the last line and choose **试用样表** (Try sample).
2. Enter the [two demo prompts](#demo), pressing Return after each. Check each answer against the source row.
3. For your own table, choose **选择窗口** (Select window). Remove sensitive information first. Keep the column headers and at least two data rows visible.

<details>
<summary>Why did macOS ask for permissions again?</summary>

<p>Each build creates a new ad hoc signed copy and leaves earlier copies in place. macOS may request permission again. Check that you opened the copy at the path printed by the build script.</p>
</details>

<a name="voice"></a>

## Use your voice and stop sharing

Click the microphone. On first use, grant speech recognition and microphone access, then click again. Your Mac needs on-device Mandarin recognition. Wait for playback to end and for 正在听中文 (Listening in Chinese) before you follow up.

> **Sharing can continue after the third turn.** Voice sessions allow up to three turns of up to 12 seconds each. Say “停止” while the app is listening, click **停止** (Stop) or press Esc in the KiteDesk window. This ends sharing, listening and playback and clears the conversation. Check for 本机只读 (Local, read-only).

<a name="privacy"></a>

### What can KiteDesk see?

The system picker shares one window. Other visible text in that window may also be recognized. Apple Vision reads text on your Mac and local rules match rows and columns. No model account or cloud model is involved. The app can’t click or write in other apps. [Permissions and data](docs/PRIVACY.md#english)

<details>
<summary>When might an answer be wrong?</summary>

<p>Ask about a maximum, minimum, specific row, neighboring cell or another field in the same row. Ties, missing cells, merged columns and complex layouts may lead to a wrong or missing answer. Check the source row against the original table.</p>
</details>

<a name="feedback"></a>

## What would you like to do with a single voice request?

We’ll measure how often people can finish a task correctly by voice alone, then compare their time with doing the same work using a keyboard and mouse.

[Share the request](https://github.com/xiaoba-dev/kitedesk/issues/new/choose) in the words you’d use with the assistant. If a follow-up failed, include both prompts, what you expected and what happened. Use fictional data only. Keep work documents, private screenshots, secrets and recordings out of issues.

Sample tables, regression tests and translations are welcome. Feedback needs no sign-off. Before contributing code or docs, read the DCO 1.1 proposal in the [contributor guide](CONTRIBUTING.en.md).

<a name="support"></a>

## 🪁 Help KiteDesk fly further

If you find KiteDesk useful, or share our vision of a voice-first Mac, consider giving us a [⭐ Star](https://github.com/xiaoba-dev/kitedesk) and sharing it with a friend.

Every bit of support keeps me building.

**Let’s grow KiteDesk together.**

— Xiaoba

---

[Xiaoba · @xiaoba-dev](https://github.com/xiaoba-dev) · [Roadmap](ROADMAP.md#english) · [Changelog](CHANGELOG.md#english) · [Community guidelines](CODE_OF_CONDUCT.md#english) · [Security](SECURITY.md#english) · [MIT license](LICENSE)
