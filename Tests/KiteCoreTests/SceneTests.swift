import XCTest
import ImageIO
@testable import KiteCore


final class SceneTests:XCTestCase {
    private func sample(_ data:[[String]]) -> Scene {
        var items = [LocatedText]()
        for (r,row) in data.enumerated() {
            for (c,text) in row.enumerated() where !text.isEmpty {
                items.append(LocatedText(text,CGRect(x:0.1+Double(c)*0.28,y:0.9-Double(r)*0.12,width:0.12,height:0.04)))
            }
        }
        return Scene(items.reversed())
    }
    let grid = [["Title","Price","Name"],["Auburn","85","Jordan"],["Indigo","27","Rowan"],["Sage","12","Jordan"]]
    private let voiceBoard = [["City","Owner","Score"],["Aspen","Marie","66"],["Austin","Grace","80"],
                              ["Rome","Alice","34"],["Oslo","Ethan","84"],["Lima","Claire","89"]]
    func testIncompleteFirstRowCannotTurnDataIntoHeader() throws {
        for column in 0..<3 {
            var partial = voiceBoard
            partial[1][column] = ""
            let draft = sample(partial)
            XCTAssertTrue(draft.table.isEmpty)
            XCTAssertEqual(draft.gaps.count,1)
            var dialogue = ScreenDialogue()
            dialogue.observe(draft)
            XCTAssertNil(try dialogue.select("分数最高的是哪个城市？"))
        }
        var dialogue = ScreenDialogue()
        dialogue.observe(sample(voiceBoard))
        let first = try XCTUnwrap(dialogue.select("分数最高的是哪个城市？"))
        XCTAssertEqual(first.value,"Lima")
        dialogue.remember("分数最高的是哪个城市？",first.value,selection:first)
        XCTAssertEqual(try dialogue.select("它的分数是多少？")?.value,"89")
    }
    func testSpokenScorePronounsRequireCurrentRow() throws {
        var d = ScreenDialogue()
        d.observe(sample(voiceBoard))
        XCTAssertNil(try d.select("他的分数是多少？"))
        let best = try XCTUnwrap(d.select("分数最高的是哪个城市？"))
        d.remember("最高分",best.value,selection:best)
        for question in ["它的分数是多少？","他的分数是多少？","她的分数是多少？","那是多少分呢？"] {
            XCTAssertEqual(try d.select(question)?.value,"89",question)
        }
        XCTAssertNil(try d.select("其他人的分数是多少？"))
        XCTAssertNil(try d.select("他们的分数是多少？"))
        XCTAssertNil(try d.select("把他的分数写入空白文稿"))
        XCTAssertEqual(try d.select("Oslo 的分数是多少？")?.value,"84")
        d.observe(sample(Array(voiceBoard.dropLast())))
        XCTAssertNil(try d.select("她的分数是多少？"))
    }
    func testVoiceBoardMissingOwnerRetry() throws {
        // Replay the omitted cell with fixed layout. Vision must obtain the
        // missing value from the original pixels, never from the expected row.
        let root = URL(fileURLWithPath:#filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let url = root.appendingPathComponent("Tests/Fixtures/board-c.png")
        let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL,nil))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source,0,nil))
        var words = [LocatedText]()
        for (r,row) in voiceBoard.enumerated() {
            for (c,text) in row.enumerated() where !(r == 1 && c == 1) {
                let x = [130.0,720.0,1380.0][c]/1840
                let y = 1 - (283.0 + 138.0*Double(r) + 22)/1200
                words.append(LocatedText(text,CGRect(x:x,y:y,width:0.1,height:44.0/1200)))
            }
        }
        let result = try Recognition.recoverCells(in:image,words:words)
        XCTAssertEqual(result.table,voiceBoard)
        XCTAssertTrue(result.gaps.isEmpty)
        var dialogue = ScreenDialogue()
        dialogue.observe(result)
        let first = try XCTUnwrap(dialogue.select("分数最高的是哪个城市？"))
        XCTAssertEqual(first.value,"Lima")
        dialogue.remember("分数最高的是哪个城市？",first.value,selection:first)
        XCTAssertEqual(try dialogue.select("它的分数是多少？")?.value,"89")
    }

    func testBundledImageAndFollowup() throws {
        let base = URL(fileURLWithPath:#filePath).deletingLastPathComponent().deletingLastPathComponent()
        let url = base.appendingPathComponent("Fixtures/board-c.png")
        let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL,nil))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source,0,nil))
        let scene = try Scene.$traceFixture.withValue(true) { try Recognition.scene(image) }
        XCTAssertTrue(scene.gaps.isEmpty, "The complete fixture must have no missing cells")
        XCTAssertEqual(scene.table,voiceBoard)
        var d = ScreenDialogue()
        d.observe(scene)
        let city = try XCTUnwrap(d.select("分数最高的是哪个城市？"))
        XCTAssertEqual(city.value,"Lima")
        d.remember("最高分",city.value,selection:city)
        XCTAssertEqual(try d.select("他的分数是多少？")?.value,"89")
    }
    func testAmbiguityAndSafety() throws {
        var d = ScreenDialogue()
        d.observe(sample([["City","Score"],["Bern","50"],["Lima","50"]]))
        XCTAssertThrowsError(try d.select("最高分城市"))
        XCTAssertNil(try d.select("把 Lima 的分数写入文件"))
        XCTAssertFalse(ScreenSafety.allowed("请展示密码"))
        XCTAssertTrue(ScreenSafety.interrupts("停止！"))
    }
}
