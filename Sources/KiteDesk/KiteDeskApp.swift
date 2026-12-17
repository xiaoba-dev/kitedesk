import SwiftUI
import AVFoundation

@main
struct KiteDeskApp: App {
    @NSApplicationDelegateAdaptor(AppLifecycle.self) private var lifecycle
    var body: some Scene {
        Window("KiteDesk",id:"reader") {
            ReaderView()
        }
        .defaultSize(width:530,height:575)
        .windowResizability(.contentMinSize)
        .commands { CommandGroup(replacing:.newItem) {} }
    }
}

final class AppLifecycle:NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication) -> Bool { true }
}

struct ReaderView:View {
    @StateObject private var desk = Companion(mic:Dictation(),speech:AVSpeechSynthesizer())
    @FocusState private var focused:Bool
    private let ink = Color(red:0.02,green:0.47,blue:0.41)
    private var sourceName:String {
        switch desk.source {
        case .idle:return "本机只读"
        case .choosing:return "等待选窗"
        case .sample:return "样表 · 未共享窗口"
        case .window:return "正在共享单个窗口"
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:18) {
            HStack {
                Image(systemName:"paperplane.fill").font(.title2).foregroundStyle(ink)
                Text("KiteDesk").font(.title2.weight(.semibold))
                Spacer()
                Label(sourceName,systemImage:desk.source == .window ? "rectangle.inset.filled" : "lock")
                    .foregroundStyle(.secondary)
            }
            HStack {
                Button("选择窗口",systemImage:"macwindow.on.rectangle") { desk.choose() }
                    .buttonStyle(.borderedProminent).disabled(desk.source == .choosing)
                Button("试用样表") { desk.sample() }
                Spacer()
                Button("停止",systemImage:"stop.fill",role:.destructive) { desk.stop() }
                    .keyboardShortcut(.escape,modifiers:[])
                    .help("停止共享、收音和播报，清除当前对话")
            }.controlSize(.large)
            Divider()
            if desk.table.isEmpty {
                VStack(spacing:14) {
                    Image(systemName:"tablecells").font(.system(size:34,weight:.light)).foregroundStyle(ink)
                    Text("选一张表，直接问。").font(.title2.bold())
                    Text("选择有列标题的窗口，或用内置样表体验连续提问。")
                        .foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.frame(maxWidth:.infinity,maxHeight:.infinity)
            } else {
                ScrollView([.horizontal,.vertical]) {
                    Grid(alignment:.leading,horizontalSpacing:26,verticalSpacing:10) {
                        ForEach(desk.table.indices,id:\.self) { i in
                            GridRow {
                                ForEach(desk.table[i].indices,id:\.self) { j in
                                    Text(desk.table[i][j]).fontWeight(i == 0 ? .semibold : .regular)
                                        .foregroundStyle(i == 0 ? Color.secondary : .primary)
                                        .frame(minWidth:98,alignment:.leading)
                                }
                            }
                            if i == 0 { Divider().gridCellUnsizedAxes(.horizontal) }
                        }
                    }.padding(14).textSelection(.enabled)
                }.frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading)
                    .background(.quaternary.opacity(0.45),in:RoundedRectangle(cornerRadius:14))
            }
            if !desk.answer.isEmpty {
                VStack(alignment:.leading,spacing:5) {
                    Text(desk.answer).font(.system(size:30,weight:.semibold,design:.rounded)).textSelection(.enabled)
                    Text(desk.evidence).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                }
            }
            Label(desk.status,systemImage:desk.listening ? "waveform" : "info.circle")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack(spacing:10) {
                TextField("分数最高的是哪个城市？",text:$desk.question)
                    .textFieldStyle(.plain).focused($focused).onSubmit { desk.ask() }
                    .accessibilityLabel("问题").disabled(!desk.ready)
                Button { desk.voice() } label:{
                    Image(systemName:desk.listening ? "waveform" : "mic.fill").font(.title3)
                }.buttonStyle(.plain).accessibilityLabel("语音提问").disabled(!desk.ready)
                    .help("使用端侧中文识别，最多连续三轮")
                Button { desk.ask() } label:{
                    Image(systemName:"arrow.up.circle.fill").font(.title)
                }.buttonStyle(.plain).foregroundStyle(ink).accessibilityLabel("提问")
                    .disabled(!desk.ready || desk.question.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
            }.padding(13).background(.background,in:RoundedRectangle(cornerRadius:14))
                .overlay(RoundedRectangle(cornerRadius:14).stroke(.secondary.opacity(0.28)))
        }.padding(24).frame(minWidth:480,minHeight:510).tint(ink)
        .onChange(of:desk.ready) { _,ready in if ready { focused = true } }
        .onDisappear { desk.stop() }
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.willTerminateNotification)) { _ in desk.stop() }
    }
}
