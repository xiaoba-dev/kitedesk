import AppKit
import AVFoundation
import ImageIO
import KiteCore

@MainActor protocol SpeechOutput: AnyObject {
    var isSpeaking:Bool { get }
    func speak(_ phrase:AVSpeechUtterance)
    @discardableResult func stopSpeaking(at boundary:AVSpeechBoundary) -> Bool
}
extension AVSpeechSynthesizer:SpeechOutput {}

@MainActor final class Companion:ObservableObject {
    enum Source { case idle, choosing, sample, window }
    @Published private(set) var source = Source.idle
    @Published private(set) var table = [[String]]()
    @Published private(set) var answer = ""
    @Published private(set) var evidence = ""
    @Published private(set) var status = "请选择不含敏感信息的窗口，或先试试样表。"
    @Published var question = ""
    @Published private(set) var listening = false
    @Published private(set) var continuing = false
    private var dialogue = ScreenDialogue()
    private var share: Sharing?
    private var generation = 0
    private var voiceID = 0
    private var next: Task<Void,Never>?
    private let mic: Dictation
    private let speech: SpeechOutput

    init(mic: Dictation, speech: SpeechOutput) {
        self.mic = mic
        self.speech = speech
    }

    var ready: Bool { !table.isEmpty && !listening && !continuing }

    func choose() {
        stop("请在系统选择器中选择一个窗口。")
        source = .choosing
        let channel = Sharing()
        share = channel
        channel.observed = { [weak self,weak channel] scene in
            guard let self, let channel, self.share === channel else { return }
            self.observe(scene, source: .window)
        }
        channel.onEnd = { [weak self,weak channel] in
            guard let self, let channel, self.share === channel else { return }
            self.stop("窗口共享已结束。可以重新选择。")
        }
        channel.choose()
    }

    func sample() {
        stop("正在识别样表…")
        let id = generation
        guard let url = Bundle.main.url(forResource:"Sample",withExtension:"png") else {
            status = "未找到样表，请使用打包版。"
            return
        }
        Task { [weak self] in
            let result = await Task.detached(priority:.userInitiated) { () -> Scene? in
                guard let file = CGImageSourceCreateWithURL(url as CFURL,nil),
                      let image = CGImageSourceCreateImageAtIndex(file,0,nil) else { return nil }
                return try? Recognition.scene(image)
            }.value
            guard let self, id == self.generation else { return }
            guard let result else { self.stop("样表识别失败。"); return }
            self.observe(result,source:.sample)
        }
    }

    func observe(_ scene:Scene, source incoming:Source) {
        let first = source != incoming
        let changed = scene.table != table
        if !first && !changed && scene == dialogue.scene { return }
        if first || changed {
            cancelVoice()
            dialogue = ScreenDialogue()
            question = ""
            answer = ""
            evidence = ""
        }
        source = incoming
        dialogue.observe(scene)
        table = scene.table
        if first || changed {
            status = table.isEmpty ? "未识别出完整表格，请让列标题和数据同时可见。" :
                "已识别 " + String(table.count - 1) + " 行数据。可以打字或用中文提问。"
        }
    }

    func ask() {
        guard !listening && !continuing else { return }
        if ScreenSafety.interrupts(question) { stop("已停止 · 文字指令"); return }
        _ = resolve()
    }

    private func resolve() -> ScreenDialogue.Selection? {
        let text = question.trimmingCharacters(in:.whitespacesAndNewlines)
        answer = ""
        evidence = ""
        guard !ScreenDialogue.writing(text) else {
            status = "只读模式，不能写入其他应用。"
            return nil
        }
        guard let cell = try? dialogue.select(text) else {
            status = "无法确定唯一答案。请指明表格中的行和列。"
            return nil
        }
        dialogue.remember(text,cell.value,selection:cell)
        answer = cell.value
        evidence = cell.evidence
        question = ""
        status = "已定位到表格中的单元格。"
        return cell
    }

    func voice() {
        guard ready else { return }
        cancelVoice()
        listen(remaining:3)
    }

    private func listen(remaining:Int) {
        let id = voiceID
        next = nil
        question = ""
        listening = true
        continuing = false
        status = "正在听中文 · 剩余 " + String(remaining) + " 轮 · 说「停止」结束"
        mic.listen(text:{ [weak self] text in
            guard let self, self.voiceID == id else { return }
            if ScreenSafety.interrupts(text) { self.stop("已停止 · 语音停止词"); return }
            self.question = text
        },status:{ [weak self] message in
            guard let self, self.voiceID == id else { return }
            self.listening = false
            self.status = message
        },endpoint:true,finished:{ [weak self] in
            guard let self, self.voiceID == id else { return }
            self.listening = false
            if self.question.isEmpty { self.status = "未听到问题。点麦克风重试。"; return }
            guard let cell = self.resolve() else { return }
            self.reply(cell,remaining:remaining-1)
        })
    }

    private func reply(_ cell:ScreenDialogue.Selection, remaining:Int) {
        voiceID += 1
        let id = voiceID
        continuing = true
        status = remaining > 0 ? "正在播报，结束后自动续听。" : "正在播报最后一轮。"
        let phrase = AVSpeechUtterance(string:spokenCell(cell))
        phrase.voice = AVSpeechSynthesisVoice(language:"zh-CN")
        speech.speak(phrase)
        next = Task { [weak self] in
            try? await Task.sleep(for:.milliseconds(450))
            for _ in 0..<300 {
                guard !Task.isCancelled, let self, self.voiceID == id else { return }
                if !self.speech.isSpeaking {
                    self.continuing = false
                    self.next = nil
                    if remaining > 0 { self.listen(remaining:remaining) }
                    else { self.status = "三轮对话已结束。共享范围未改变。" }
                    return
                }
                try? await Task.sleep(for:.milliseconds(100))
            }
            guard let self, self.voiceID == id else { return }
            self.cancelVoice()
            self.status = "播报超时，已结束语音。"
        }
    }

    private func spokenCell(_ cell:ScreenDialogue.Selection) -> String {
        guard let header = dialogue.scene.table.first, header.indices.contains(cell.column) else { return cell.value }
        let value = cell.value
        switch header[cell.column].lowercased() {
        case "city","城市","市名": return "城市是 \(value)。"
        case "owner","负责人","所有者","经办人": return "负责人是 \(value)。"
        case "score","分数","得分","评分","成绩":
            if let score = Int(value), score >= 0, String(score) == value {
                let format = NumberFormatter()
                format.locale = Locale(identifier:"zh_CN")
                format.numberStyle = .spellOut
                let spoken = format.string(from:NSNumber(value:score)) ?? value
                return "得分是\(spoken)分。"
            }
            return "得分是 \(value)。"
        default: return value
        }
    }

    private func cancelVoice() {
        voiceID += 1
        next?.cancel()
        next = nil
        mic.stop()
        speech.stopSpeaking(at:.immediate)
        listening = false
        continuing = false
    }

    func stop(_ reason:String = "已停止 · 共享和收音均已关闭") {
        generation += 1
        cancelVoice()
        share?.stop()
        share = nil
        source = .idle
        dialogue = ScreenDialogue()
        question = ""
        answer = ""
        evidence = ""
        table = []
        status = reason
    }
}
