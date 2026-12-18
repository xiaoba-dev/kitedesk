import Foundation

public struct LocatedText:Sendable,Equatable {
    public let text:String
    public let box:CGRect
    public init(_ text:String,_ box:CGRect) { self.text=text;self.box=box }
}

public struct Scene:Sendable,Equatable {
    let gaps:[CGRect]
    public let bands:[[String]]
    public let table:[[String]]
    public var lines:[String] { bands.flatMap{$0} }
    public var display:[String] { bands.map{$0.joined(separator:"   ·   ")} }
    // Vision uses normalized, bottom-left coordinates. Keep duplicates, even in one row.
    public init(_ words:[LocatedText]) {
        var groups = [[LocatedText]]()
        for word in words.sorted(by:{$0.box.midY > $1.box.midY}) {
            if let anchor = groups.last?.first,
               abs(anchor.box.midY-word.box.midY) < min(anchor.box.height,word.box.height)*0.64 {
                groups[groups.count-1].append(word)
            } else { groups.append([word]) }
        }
        let ordered = groups.map{$0.sorted(by:{$0.box.minX < $1.box.minX})}
        bands = ordered.map{$0.map(\.text)}
        var runs = [[[LocatedText]]]()
        for group in ordered {
            if let previous = runs.last?.last,group.count >= 2,previous.count == group.count,
               zip(previous,group).allSatisfy({ a,b in
                   min(abs(a.box.minX-b.box.minX),abs(a.box.midX-b.box.midX),abs(a.box.maxX-b.box.maxX)) < 0.031
               }) {
                runs[runs.count-1].append(group)
            } else { runs.append([group]) }
        }
        let candidates = runs.filter{$0.count >= 3 && $0[0].count >= 2 && Set($0[0].map(\.text)).count == $0[0].count}
        var missing = [CGRect]()
        var suspectHeader = false
        if candidates.count == 1,let region = candidates.first,let last = region.last,let first = region.first,
           let index = ordered.firstIndex(of:last) {
            let spacing = abs(last[0].box.midY - region[region.count-2][0].box.midY)
            func findGaps(in neighbor:[LocatedText], columns:[LocatedText], y:CGFloat) {
                for (i,header) in columns.enumerated() where !neighbor.contains(where:{abs($0.box.minX-header.box.minX)<0.04}) {
                    let x = header.box.minX
                    let end = i+1 < columns.count ? columns[i+1].box.minX-0.03 : min(1,x+0.22)
                    let gap = CGRect(x:max(0,x-0.022),y:y-spacing*0.39,width:end-x+0.022,height:spacing*0.78)
                    if gap.width > 0 && gap.height > 0 && !neighbor.contains(where:{$0.box.intersects(gap)}) {
                        missing.append(gap)
                    }
                }
            }
            // A missing cell just below the header splits the grid. Do not promote
            // the first intact data row to a header while the retry is pending.
            let start = index + 1 - region.count
            if start >= 2, spacing > 0 {
                let header = ordered[start-2], partial = ordered[start-1]
                if header.count == first.count, partial.count == first.count-1, let anchor = partial.first,
                   abs(header[0].box.midY-anchor.box.midY-spacing) < spacing*0.4,
                   abs(anchor.box.midY-first[0].box.midY-spacing) < spacing*0.4,
                   zip(header,first).allSatisfy({abs($0.box.minX-$1.box.minX)<0.031}),
                   partial.allSatisfy({ cell in header.contains { abs($0.box.minX-cell.box.minX)<0.04 } }) {
                    suspectHeader = true
                    findGaps(in:partial,columns:header,y:anchor.box.midY)
                }
            }
            let labelWidth = (first[1].box.minX - first[0].box.minX) * 0.9
            let secondColumn = first[1].box.minX - 0.03
            for neighbor in ordered.dropFirst(index+1).prefix(3) {
                guard let anchor = neighbor.first,
                      abs(last[0].box.midY-anchor.box.midY) < 3.5*spacing,
                      anchor.box.width < labelWidth,
                      anchor.box.height >= last[0].box.height*0.76,
                      abs(first[0].box.minX-anchor.box.minX)<0.035 else { break }
                if neighbor.count == first.count { continue }
                // Vision can split a wide footer into adjacent boxes. Apply
                // the same width limit to their span only if the line starts
                // outside the grid and has no evidence in another column.
                if neighbor.count > 1,
                   region.allSatisfy({ anchor.box.minX < $0[0].box.minX }),
                   let end = neighbor.map({ $0.box.maxX }).max(),
                   end < secondColumn, end - anchor.box.minX >= labelWidth {
                    continue
                }
                findGaps(in:neighbor,columns:first,y:anchor.box.midY)
            }
        }
        gaps = missing
        table = candidates.count == 1 && !suspectHeader ? candidates[0].map{$0.map(\.text)} : []
    }
    public func delta(from old:Scene) -> String? {
        guard !old.bands.isEmpty,old != self else { return nil }
        let a = old.display,b = display
        let removed = a.filter{!b.contains($0)}.prefix(2).joined(separator:" / ")
        let added = b.filter{!a.contains($0)}.prefix(2).joined(separator:" / ")
        guard !removed.isEmpty || !added.isEmpty else { return nil }
        return String("先前「\(removed)」，现在「\(added)」".prefix(300))
    }
}

public struct ScreenDialogue {
    public struct Selection:Equatable {
        public let row:Int
        public let column:Int
        public let value:String
        public let evidence:String
    }
    public init() {}
    public private(set) var previous:Selection?
    public private(set) var scene = Scene([])
    public private(set) var change:String?
    public private(set) var turns = [String]()
    public mutating func observe(_ new:Scene) {
        if scene.bands == new.bands && scene.gaps == new.gaps && scene.table == new.table { return }
        change = new.delta(from:scene)
        scene = new
        previous = nil
        turns.removeAll()
    }
    public mutating func remember(_ question:String,_ answer:String,selection:Selection? = nil) {
        previous = selection
        turns = Array((turns + [String(question.prefix(60))+" → "+String(answer.prefix(80))]).suffix(2))
    }
    public static func writing(_ goal:String) -> Bool {
        goal.range(of:#"(?i)写入|写进|只写|插入|抄到|抄进|填到|填进|填写|输入|复制到|记到|填入|写到|录入|\b(copy|transfer|enter|put|paste|write|insert|fill|type|note down|record|move|add|jot)\b"#,options:.regularExpression) != nil
    }
    public func select(_ goal:String) throws -> Selection? {
        guard ScreenSafety.allowed(goal,limit:400), !Self.writing(goal), !ScreenSafety.interrupts(goal) else { return nil }
        let grid = scene.table
        guard let header = grid.first, grid.count >= 3 else { return nil }
        let lower = goal.lowercased()
        // Output exclusions should not become extra lookup columns.
        let question = lower.range(of:#"不包括|不包含|不带|省略|不要显示|without (?:the )?(?:name|column|row)"#,options:.regularExpression)
            .map { String(lower[..<$0.lowerBound]) } ?? lower
        func contains(_ text:String) -> Bool {
            let word = NSRegularExpression.escapedPattern(for:text.lowercased())
            return question.range(of:"(?<![a-z0-9])"+word+"(?![a-z0-9])",options:.regularExpression) != nil
        }
        func has(_ pattern:String) -> Bool { question.range(of:pattern,options:.regularExpression) != nil }
        let aliases = ["city":["城市","市名"],"score":["得分","分数","评分","成绩"],"owner":["负责人","所有者","经办人"],"name":["名字","名称"],"price":["价格","单价"],"total":["总计","总数"]]
        let columns = header.indices.filter {
            let label = header[$0].lowercased()
            let key = aliases.first(where:{$0.value.contains(label)})?.key ?? label
            return contains(key) || (aliases[key] ?? []).contains(where:contains) ||
                (key == "score" && has(#"多少分|几分"#))
        }
        let high = has(#"最高|最大|最多|第一名|\b(highest|largest|biggest|greatest|most|top|maximum|max|best)\b"#)
        let low = has(#"最低|最小|最少|末位|\b(lowest|smallest|least|minimum|min|worst)\b"#)
        let right = has(#"右边|右侧|\bright\b"#)
        let left = has(#"左边|左侧|\bleft\b"#)
        let down = has(#"下方|下面|\b(below|underneath)\b"#)
        let up = has(#"上方|上面|\babove\b"#)
        var matches = [(Int,Int)]()
        for i in grid.indices.dropFirst() {
            for j in header.indices where contains(grid[i][j]) { matches.append((i,j)) }
        }
        func pick(_ r:Int,_ c:Int) throws -> Selection {
            guard r > 0,grid.indices.contains(r),header.indices.contains(c) else { throw Failure.ambiguous }
            return Selection(row:r,column:c,value:grid[r][c],evidence:header[c]+" · "+grid[r].joined(separator:"  /  "))
        }
        if high || low {
            guard scene.gaps.isEmpty,high != low else { throw Failure.ambiguous }
            let numeric = header.indices.filter { c in grid.dropFirst().allSatisfy { Double($0[c])?.isFinite == true } }
            let subset = numeric.filter(columns.contains)
            guard let c = (subset.isEmpty ? numeric : subset).only else { return nil }
            let values = grid.dropFirst().compactMap{Double($0[c])}
            guard let extreme = high ? values.max() : values.min(),
                  let index = values.indices.filter({values[$0] == extreme}).only else { throw Failure.ambiguous }
            let other = columns.filter{$0 != c}
            guard other.count <= 1 else { throw Failure.ambiguous }
            return try pick(index+1,other.first ?? (columns.isEmpty ? 0 : c))
        }
        if matches.count > 1 { throw Failure.ambiguous }
        if let (r,c) = matches.first {
            let directions = [left,right,up,down].filter{$0}.count
            if directions == 1 { return try pick(r + (down ? 1 : up ? -1 : 0),c + (right ? 1 : left ? -1 : 0)) }
            guard directions == 0 else { throw Failure.ambiguous }
            if let col = columns.filter({$0 != c}).only { return try pick(r,col) }
        } else if let previous, let column = columns.only {
            // Spoken tā may be transcribed as 他 or 她. Only accept a singular
            // score question about the current row, never expand write authority.
            let spokenScore = !Self.writing(goal) &&
                has(#"^\s*[他她]\s*(?:的\s*)?(?:(?:分数|得分|成绩|评分)\s*(?:是|有)?\s*(?:多少|几分)|(?:有|是)?\s*(?:多少分|几分))\s*(?:呢|啊|呀)?[?？。!！\s]*$"#)
            if spokenScore || lower.contains("without row") || lower.contains("without the row") ||
                has(#"那|它|同一|呢|该|上面|刚才|刚刚|前面|这一行|那个|\b(that|same|its|their|it|this|and|what about|how about|also|there|corresponding|without (the )?row name)\b"#) {
                return try pick(previous.row,column)
            }
        }
        return nil
    }
}
private extension Array {
    var only:Element? { count == 1 ? first : nil }
}
