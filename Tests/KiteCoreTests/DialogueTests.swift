import XCTest
import AVFoundation
@testable import KiteCore
@testable import KiteDesk

// Synthetic transcripts replace the microphone. The real synthesizer writes only to RAM.
@MainActor private final class ScriptedMic:Dictation {
    var replies:[String] = []
    var starts = 0
    var beforeListen:(()->Void)?
    override func listen(text deliver:@escaping (String)->Void,status:@escaping (String)->Void,
                         endpoint:Bool = false,finished:@escaping ()->Void = {}) {
        XCTAssertTrue(endpoint)
        beforeListen?()
        starts += 1
        guard !replies.isEmpty else { XCTFail("Unexpected listening turn"); return }
        let utterance = replies.removeFirst()
        deliver(utterance)
        // Real Dictation ignores the final callback if takeover invalidated the session.
        if !ScreenSafety.interrupts(utterance) { finished() }
    }
}

@MainActor private final class PermissionMic:Dictation {
    override var authorized:Bool { false }
    var onDialog:(()->Void)?
    var prompts = 0
    override func requestSpeech() async -> Bool {
        prompts += 1
        onDialog?()
        return true
    }
    override func requestMicrophone() async -> Bool {
        prompts += 1
        onDialog?()
        return true
    }
}

@MainActor private final class MemorySpeech:SpeechOutput {
    var isSpeaking = false
    var phrases = [String]()
    var rendered = Set<Int>()
    private let output = AVSpeechSynthesizer()
    private var revision = 0
    func speak(_ phrase:AVSpeechUtterance) {
        revision += 1
        let id = revision
        let turn = phrases.count
        phrases.append(phrase.speechString)
        isSpeaking = true
        output.write(phrase) { [weak self] buffer in
            guard let pcm = buffer as? AVAudioPCMBuffer else { return }
            let nonempty = pcm.frameLength > 0
            Task { @MainActor in
                guard let self, self.revision == id else { return }
                if nonempty { self.rendered.insert(turn) }
                else { self.isSpeaking = false }
            }
        }
    }
    func stopSpeaking(at boundary:AVSpeechBoundary) -> Bool {
        revision += 1
        isSpeaking = false
        return output.stopSpeaking(at:boundary)
    }
}


@MainActor final class DialogueTests:XCTestCase {
    private var board:Scene {
        let values = ["City","Owner","Score","Lima","Claire","89","Oslo","Ethan","84"]
        return Scene(values.enumerated().map { i,label in
            LocatedText(label,CGRect(x:0.08+Double(i%3)*0.28,y:0.8-Double(i/3)*0.13,width:0.14,height:0.05))
        })
    }

    func testSpokenFollowupAndStop() async throws {
        let mic = ScriptedMic(), speech = MemorySpeech()
        let desk = Companion(mic:mic,speech:speech)
        desk.observe(board,source:.sample)
        var shown = [String]()
        mic.beforeListen = { [weak desk] in
            XCTAssertFalse(speech.isSpeaking)
            shown.append(desk?.answer ?? "missing")
        }
        mic.replies = ["分数最高的是哪个城市？","他的分数是多少？","停止"]
        desk.voice()
        for _ in 0..<180 where mic.starts < 3 { try await Task.sleep(for:.milliseconds(100)) }
        XCTAssertEqual(shown,["","Lima","89"])
        XCTAssertEqual(speech.phrases,["城市是 Lima。","得分是八十九分。"])
        XCTAssertEqual(speech.rendered,[0,1])
        XCTAssertEqual(desk.source,.idle)
        XCTAssertTrue(desk.answer.isEmpty && desk.table.isEmpty && !desk.listening && !desk.continuing)
        XCTAssertTrue(desk.status.contains("语音停止词"))
    }

    func testStopDuringReplyBlocksReopen() async throws {
        let mic = ScriptedMic(), speech = MemorySpeech()
        let desk = Companion(mic:mic,speech:speech)
        desk.observe(board,source:.sample)
        mic.replies = ["分数最高的是哪个城市？"]
        desk.voice()
        XCTAssertTrue(desk.continuing)
        desk.stop()
        try await Task.sleep(for:.milliseconds(700))
        XCTAssertEqual(mic.starts,1)
        XCTAssertTrue(!speech.isSpeaking && desk.table.isEmpty && !desk.ready)
    }

    func testPermissionsNeverOpenMicrophone() async throws {
        for cancel in [false,true] {
            let mic = PermissionMic()
            let desk = Companion(mic:mic,speech:MemorySpeech())
            desk.observe(board,source:.sample)
            mic.onDialog = { [weak desk] in
                XCTAssertFalse(desk?.listening ?? true)
                if cancel { desk?.stop() }
            }
            desk.voice()
            for _ in 0..<80 where mic.prompts == 0 { try await Task.sleep(for:.milliseconds(10)) }
            XCTAssertEqual(mic.prompts,cancel ? 1 : 2)
            XCTAssertFalse(mic.active || desk.listening)
            XCTAssertTrue(desk.status.contains(cancel ? "已停止" : "再点麦克风"))
        }
    }

    func testSourceChangeClearsContextAndRefusesWrite() async {
        let desk = Companion(mic:ScriptedMic(),speech:MemorySpeech())
        desk.observe(board,source:.window)
        desk.question = "分数最高的是哪个城市？"
        desk.ask()
        XCTAssertEqual(desk.answer,"Lima")
        desk.question = "把它的分数写入文件"
        desk.ask()
        XCTAssertTrue(desk.answer.isEmpty && desk.status.contains("只读"))
        desk.observe(board,source:.sample)
        desk.question = "它的分数是多少？"
        desk.ask()
        XCTAssertTrue(desk.answer.isEmpty)
    }
}
