import Vision

public enum Recognition {
    public static func lines(_ image:CGImage) throws -> [String] {
        try scene(image).lines
    }
    public static func scene(_ image:CGImage) throws -> Scene {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["zh-Hans","en-US"]
        request.usesLanguageCorrection = true
        let latin = VNRecognizeTextRequest()
        latin.recognitionLevel = .accurate
        latin.recognitionLanguages = ["en-US"]
        let shortNumbers = VNRecognizeTextRequest()
        shortNumbers.recognitionLevel = .fast
        shortNumbers.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage:image).perform([request,latin,shortNumbers])
        var output = [LocatedText]()
        let mixed = request.results ?? []
        let english = latin.results ?? []
        for row in mixed + english.filter({ e in !mixed.contains { e.boundingBox.intersects($0.boundingBox) } }) {
            guard let result = row.topCandidates(1).first, result.confidence >= 0.5 else { continue }
            var text = result.string
            if text.allSatisfy({$0.isASCII}),
               let candidate = english.first(where:{ $0.boundingBox.intersects(row.boundingBox) && abs($0.boundingBox.midY-row.boundingBox.midY) < row.boundingBox.height/2 })?.topCandidates(1).first,
               candidate.confidence >= 0.5 {
                text = candidate.string
            }
            guard ScreenSafety.allowed(text) else { continue }
            output.append(LocatedText(text,row.boundingBox))
            if output.count == 96 { break }
        }
        // Short isolated numbers are often missed by accurate OCR. Only fill empty space.
        for row in shortNumbers.results ?? [] where output.count < 96 {
            guard let candidate = row.topCandidates(1).first, candidate.confidence >= 0.6,
                  candidate.string.allSatisfy({$0.isASCII && $0.isNumber}),ScreenSafety.allowed(candidate.string),
                  !output.contains(where:{$0.box.intersects(row.boundingBox)}) else { continue }
            output.append(LocatedText(candidate.string,row.boundingBox))
        }
        return try recoverCells(in:image,words:output)
    }
    // Retry likely missing cells only, retaining window-relative coordinates.
    static func recoverCells(in image:CGImage, words:[LocatedText]) throws -> Scene {
        var output = words
        let draft = Scene(output)
        for box in draft.gaps.prefix(4) {
            let px = CGRect(x:box.minX*CGFloat(image.width),y:(1-box.maxY)*CGFloat(image.height),
                            width:box.width*CGFloat(image.width),height:box.height*CGFloat(image.height))
            guard let tile = image.cropping(to:px.integral) else { continue }
            let retry = VNRecognizeTextRequest()
            retry.usesLanguageCorrection = false
            retry.recognitionLanguages = ["en-US","zh-Hans"]
            try VNImageRequestHandler(cgImage:tile).perform([retry])
            guard let rows = retry.results, rows.count == 1, let value = rows[0].topCandidates(1).first,
                  value.confidence >= 0.6,ScreenSafety.allowed(value.string) else { continue }
            let found = rows[0].boundingBox
            output.append(LocatedText(value.string,CGRect(x:box.minX+box.width*found.minX,y:box.minY+box.height*found.minY,
                                                width:box.width*found.width,height:box.height*found.height)))
        }
        return draft.gaps.isEmpty ? draft : Scene(output)
    }
}
