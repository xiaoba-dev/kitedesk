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

    // Vision boxes from the public board fixture on macOS 15. Replay the
    // geometry independently of the OCR revision installed on the test host.
    private func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int) -> CGRect {
        CGRect(x: CGFloat(x)/10000, y: CGFloat(y)/10000,
               width: CGFloat(w)/10000, height: CGFloat(h)/10000)
    }

    private var boardWords: [LocatedText] {
        let rows = [
            [box(690, 7325, 603, 533), box(3900, 7387, 1015, 474), box(7477, 7420, 843, 441)],
            [box(711, 6205, 905, 495), box(3901, 6267, 819, 433), box(7457, 6238, 474, 496)],
            [box(711, 5112, 906, 435), box(3900, 5111, 885, 437), box(7457, 5083, 453, 495)],
            [box(690, 3958, 841, 433), box(3901, 3958, 733, 433), box(7457, 3892, 474, 533)],
            [box(710, 2802, 670, 468), box(3898, 2792, 847, 489), box(7457, 2772, 474, 495)],
            [box(690, 1683, 711, 429), box(3901, 1650, 841, 462), box(7457, 1617, 453, 496)],
        ]
        return zip(voiceBoard, rows).flatMap { labels, boxes in
            zip(labels, boxes).map { LocatedText($0, $1) }
        }
    }

    func testFooterSegmentationDoesNotCreateMissingCells() throws {
        let single = [LocatedText("Operations / Weekly review", box(523, 557, 2994, 335))]
        let split = [LocatedText("Operations", box(515, 510, 1104, 399)),
                     LocatedText("/ Weekly review", box(1616, 525, 1875, 367))]
        for footer in [single, split] {
            let scene = Scene(boardWords + footer)
            XCTAssertEqual(scene.table, voiceBoard)
            XCTAssertEqual(scene.bands.last, footer.map(\.text))
            XCTAssertTrue(scene.gaps.isEmpty)
            var dialogue = ScreenDialogue()
            dialogue.observe(scene)
            let first = try XCTUnwrap(dialogue.select("分数最高的是哪个城市？"))
            XCTAssertEqual(first.value, "Lima")
            dialogue.remember("分数最高的是哪个城市？", first.value, selection: first)
            XCTAssertEqual(try dialogue.select("他的分数是多少？")?.value, "89")
        }
    }

    func testIncompleteTrailingRowsStillBlockRanking() throws {
        let city = LocatedText("New", box(690, 510, 900, 399))
        let rest = LocatedText("Town", box(1616, 525, 1970, 367))
        let owner = LocatedText("Kim", box(3900, 525, 670, 400))
        let score = LocatedText("95", box(7457, 525, 420, 400))
        let inset = LocatedText("West", box(515, 510, 1104, 399))
        for row in [[city], [city, rest], [city, owner], [city, score], [inset, score]] {
            let scene = Scene(boardWords + row)
            XCTAssertEqual(scene.table, voiceBoard)
            XCTAssertFalse(scene.gaps.isEmpty)
            var dialogue = ScreenDialogue()
            dialogue.observe(scene)
            XCTAssertThrowsError(try dialogue.select("分数最高的是哪个城市？")) { error in
                guard case Failure.ambiguous = error else { return XCTFail("Expected ambiguity") }
            }
        }
    }

    func testBundledImageAndFollowup() throws {
        let base = URL(fileURLWithPath:#filePath).deletingLastPathComponent().deletingLastPathComponent()
        let url = base.appendingPathComponent("Fixtures/board-c.png")
        let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL,nil))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source,0,nil))
        let scene = try Recognition.scene(image)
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
