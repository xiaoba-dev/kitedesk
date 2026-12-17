import Foundation

public enum ScreenSafety {
    public static func allowed(_ text: String, limit: Int = 100) -> Bool {
        let trimmed = text.trimmingCharacters(in:.whitespacesAndNewlines)
        guard !trimmed.isEmpty, text.count <= limit, text.utf8.count <= 4*limit,
              !text.unicodeScalars.contains(where:{ CharacterSet.controlCharacters.contains($0) || $0.properties.generalCategory == .format }) else { return false }
        return text.range(of:#"(?i)password|passcode|passkey|secret|credential|token|api[ _-]?key|private.key|验证码|密码|口令|密钥|凭据|助记词|••|[a-z0-9_+/-]{24,}|\d{6,}"#,options:.regularExpression) == nil
    }
    public static func interrupts(_ text:String) -> Bool {
        ["停","停止","停下","停一下","暂停","我来","我来接管","取消","stop","cancel"].contains(
            text.lowercased().filter { !$0.isWhitespace && !$0.isPunctuation })
    }
}

public enum Failure: Error { case ambiguous }
