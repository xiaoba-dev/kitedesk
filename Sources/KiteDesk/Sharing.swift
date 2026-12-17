import ScreenCaptureKit
import CoreImage
import KiteCore

// A fresh observer per sharing session keeps cancelled picker and stream callbacks isolated.
final class Sharing:NSObject,SCContentSharingPickerObserver,SCStreamOutput,SCStreamDelegate,@unchecked Sendable {
    private var stream:SCStream?
    private let frames = DispatchQueue(label:"org.kitedesk.ocr",qos:.userInitiated)
    private let worker = DispatchQueue(label:"org.kitedesk.vision",qos:.userInitiated)
    private let context = CIContext(options:[.cacheIntermediates:false])
    private let busy = DispatchSemaphore(value:1)
    private var pending:CVPixelBuffer?
    private var closed = false
    var observed: @MainActor (Scene) -> Void = {_ in}
    var onEnd: @MainActor () -> Void = {}
    @MainActor func choose() {
        let picker = SCContentSharingPicker.shared
        var config = SCContentSharingPickerConfiguration()
        config.allowedPickerModes = [.singleWindow]
        config.allowsChangingSelectedContent = false
        config.excludedBundleIDs = ["com.apple.Passwords","com.apple.keychainaccess","com.apple.Terminal","com.1password.1password"]
        if let current = Bundle.main.bundleIdentifier { config.excludedBundleIDs.append(current) }
        picker.defaultConfiguration = config
        picker.add(self)
        picker.isActive = true
        picker.present(using:.window)
    }
    @MainActor func stop() {
        guard !closed else { return }
        closed = true
        let picker = SCContentSharingPicker.shared
        picker.remove(self)
        picker.isActive = false
        stream?.stopCapture { _ in }
        stream = nil
        frames.async { self.pending = nil }
    }
    private func failed() {
        Task { @MainActor in if !closed { stop(); onEnd() } }
    }
    func contentSharingPickerStartDidFailWithError(_ error:Error) { failed() }
    func contentSharingPicker(_ picker:SCContentSharingPicker,didCancelFor stream:SCStream?) { failed() }
    func stream(_ stream:SCStream,didStopWithError error:Error) { failed() }
    func contentSharingPicker(_ picker:SCContentSharingPicker,didUpdateWith filter:SCContentFilter,for stream:SCStream?) {
        begin(filter)
    }
    func begin(_ filter:SCContentFilter) {
        Task { @MainActor in
            guard !closed,self.stream == nil else { return }
            let config = SCStreamConfiguration()
            let size = filter.contentRect.size
            guard size.width > 0,size.height > 0 else { failed(); return }
            let scale = min(1600/max(size.width,size.height),CGFloat(filter.pointPixelScale))
            config.width = max(2,Int(size.width*scale))
            config.height = max(2,Int(size.height*scale))
            config.queueDepth = 3
            config.minimumFrameInterval = CMTime(value:1,timescale:2)
            config.showsCursor = false
            config.capturesAudio = false
            let source = SCStream(filter:filter,configuration:config,delegate:self)
            self.stream = source
            do {
                try source.addStreamOutput(self,type:.screen,sampleHandlerQueue:frames)
                try await source.startCapture()
                if closed { try? await source.stopCapture() }
            } catch { failed() }
        }
    }
    func stream(_ stream:SCStream,didOutputSampleBuffer sampleBuffer:CMSampleBuffer,of type:SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid,
              let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer,createIfNecessary:false) as? [[SCStreamFrameInfo:Any]],
              let status = attachments.first?[.status] as? Int, status == SCFrameStatus.complete.rawValue,
              let buffer = sampleBuffer.imageBuffer else { return }
        pending = buffer
        process()
    }
    private func process() {
        guard let buffer = pending,busy.wait(timeout:.now()) == .success else { return }
        pending = nil
        worker.async {
            defer { self.busy.signal(); self.frames.async { self.process() } }
            let image = CIImage(cvPixelBuffer:buffer)
            guard let cg = self.context.createCGImage(image,from:image.extent),
                  let scene = try? Recognition.scene(cg) else { self.failed(); return }
            Task { @MainActor in if !self.closed { self.observed(scene) } }
        }
    }
}
