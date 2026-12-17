import AppKit
import AVFoundation
import Speech

// Dictation only populates an editable draft. Never dispatch an action from a transcript.
@MainActor class Dictation: ObservableObject {
    @Published private(set) var active = false
    private var engine: AVAudioEngine?
    private var task: SFSpeechRecognitionTask?
    private var finish: Task<Void,Never>?
    private var recognizer: SFSpeechRecognizer?
    private var revision = 0
    private var silence:Task<Void,Never>?

    func stop() {
        revision += 1
        finish?.cancel()
        silence?.cancel()
        if let engine {
            engine.stop()
            engine.inputNode.removeTap(onBus:0)
        }
        task?.cancel()
        engine = nil
        task = nil
        recognizer = nil
        active = false
    }

    var authorized:Bool {
        SFSpeechRecognizer.authorizationStatus() == .authorized &&
            AVCaptureDevice.authorizationStatus(for:.audio) == .authorized
    }
    func requestSpeech() async -> Bool {
        let permission = await withCheckedContinuation { c in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning:$0) }
        }
        return permission == .authorized
    }
    func requestMicrophone() async -> Bool {
        await AVCaptureDevice.requestAccess(for:.audio)
    }
    func listen(text deliver:@escaping (String)->Void, status:@escaping (String)->Void, endpoint:Bool = false, finished:@escaping ()->Void = {}) {
        stop()
        let id = revision
        // Permission dialogs receive external clicks. Keep capture off throughout
        // setup and require a fresh user gesture before starting the audio engine.
        guard authorized else {
            status("请确认语音识别和麦克风权限。尚未收音。")
            finish = Task {
                let speech = await requestSpeech()
                guard revision == id else { return }
                guard speech else { stop(); status("未获语音识别权限。可继续打字。"); return }
                let microphone = await requestMicrophone()
                guard revision == id else { return }
                stop()
                status(microphone ? "语音权限已就绪。再点麦克风开始。" : "未获麦克风权限。可继续打字。")
            }
            return
        }
        active = true
        finish = Task {
            guard revision == id else { return }
            guard let sr = SFSpeechRecognizer(locale:Locale(identifier:"zh-CN")),
                  sr.isAvailable, sr.supportsOnDeviceRecognition else {
                stop()
                status("此 Mac 未提供端侧中文识别。可继续打字。")
                return
            }
            let audio = AVAudioEngine()
            let source = audio.inputNode
            let format = source.outputFormat(forBus:0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                stop()
                status("麦克风不可用。")
                return
            }
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.requiresOnDeviceRecognition = true
            request.shouldReportPartialResults = true
            engine = audio
            recognizer = sr
            source.installTap(onBus:0,bufferSize:1024,format:format) { buffer,_ in request.append(buffer) }
            task = sr.recognitionTask(with:request) { [weak self] result,error in
                let text = result?.bestTranscription.formattedString
                let ended = result?.isFinal == true || error != nil
                Task { @MainActor in
                    guard let self, self.revision == id else { return }
                    if let text { deliver(text) }
                    guard self.revision == id else { return }
                    if endpoint,let text,!text.isEmpty,!ended {
                        self.silence?.cancel()
                        self.silence = Task { @MainActor [weak self] in
                            try? await Task.sleep(for:.milliseconds(1450))
                            guard let self,!Task.isCancelled,self.revision == id else { return }
                            self.stop()
                            finished()
                        }
                    }
                    if ended {
                        self.stop()
                        if error != nil || !endpoint { status("听写已结束，请确认文字后提问。") }
                        if error == nil { finished() }
                    }
                }
            }
            do { try audio.start() } catch {
                stop()
                status("麦克风启动失败。可继续打字。")
                return
            }
            try? await Task.sleep(for:.seconds(12))
            guard revision == id else { return }
            stop()
            if !endpoint { status("听写已结束，请确认文字后提问。") }
            finished()
        }
    }
}
