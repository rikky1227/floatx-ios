import SwiftUI

enum MainTab: String, CaseIterable {
    case home, calculator, memo, timer, search, clock, settings

    var title: String {
        switch self {
        case .home: return "ランチャー"
        case .calculator: return "電卓"
        case .memo: return "メモ"
        case .timer: return "タイマー"
        case .search: return "検索"
        case .clock: return "時計"
        case .settings: return "設定"
        }
    }

    var icon: String {
        switch self {
        case .home: return "square.grid.2x2"
        case .calculator: return "plusminus"
        case .memo: return "note.text"
        case .timer: return "timer"
        case .search: return "magnifyingglass"
        case .clock: return "clock"
        case .settings: return "gearshape"
        }
    }
}

extension Color {
    static let fxNavy = Color(red: 0.03, green: 0.06, blue: 0.13)
    static let fxPanel = Color(red: 0.06, green: 0.11, blue: 0.22)
    static let fxCard = Color(red: 0.09, green: 0.16, blue: 0.30)
    static let fxAccent = Color(red: 0.20, green: 0.52, blue: 1.00)
}

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var sidebarOpen = false
    @State private var tab: MainTab = .home

    var body: some View {
        ZStack(alignment: .leading) {
            NavigationStack {
                Group {
                    switch tab {
                    case .home: LauncherHomeView()
                    case .calculator: CalculatorView()
                    case .memo: MemoView()
                    case .timer: TimerView()
                    case .search: SearchView()
                    case .clock: ClockView()
                    case .settings: SettingsView()
                    }
                }
                .navigationTitle("FLOAT X")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { sidebarOpen = true }
                        } label: {
                            Image(systemName: "sidebar.leading")
                        }
                    }
                }
            }

            // 左端スワイプ用の透明ストリップ（アプリ内のみ有効。iOSの仕様上、他アプリの上には出せない）
            if !sidebarOpen {
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 26)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 8)
                                .onEnded { value in
                                    if value.translation.width > 30 {
                                        withAnimation(.easeInOut(duration: 0.25)) { sidebarOpen = true }
                                    }
                                }
                        )
                    Spacer()
                }
            }

            if sidebarOpen {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) { sidebarOpen = false }
                    }
                SidebarView(tab: $tab, isOpen: $sidebarOpen)
                    .frame(width: CGFloat(state.settings.sidebarWidth))
                    .transition(.move(edge: .leading))
                    .zIndex(1)
            }
        }
        .background(Color.fxNavy.ignoresSafeArea())
        .alert("開けませんでした",
               isPresented: Binding(
                   get: { state.errorMessage != nil },
                   set: { if !$0 { state.errorMessage = nil } }
               )) {
            Button("OK") { state.errorMessage = nil }
        } message: {
            Text(state.errorMessage ?? "")
        }
    }
}

// MARK: - リンクのアイコン（実アイコン画像、無い/失敗時は頭文字）

struct LinkIconView: View {
    let link: QuickLink
    var size: CGFloat = 44

    var body: some View {
        Group {
            if !link.iconURL.isEmpty, let url = URL(string: link.iconURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        initialIcon
                    }
                }
            } else {
                initialIcon
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.25))
    }

    private var initialIcon: some View {
        ZStack {
            Color.fxAccent.opacity(0.85)
            Text(String(link.name.prefix(1)))
                .font(.system(size: size * 0.45, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - サイドバー

struct SidebarView: View {
    @EnvironmentObject var state: AppState
    @Binding var tab: MainTab
    @Binding var isOpen: Bool

    private func go(_ t: MainTab) {
        tab = t
        withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
    }

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("FLOAT X")
                    .font(.title3).bold()
                    .foregroundColor(.white)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.fxAccent)
                }
            }

            let favorites = state.links.filter { $0.isFavorite }
            if !favorites.isEmpty {
                Text("お気に入り")
                    .font(.caption).foregroundColor(.gray)
                ForEach(favorites) { link in
                    Button {
                        state.open(link)
                        withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
                    } label: {
                        HStack(spacing: 10) {
                            LinkIconView(link: link, size: 36)
                            Text(link.name).foregroundColor(.white)
                            Spacer()
                            Image(systemName: "star.fill").foregroundColor(.yellow).font(.caption)
                            Image(systemName: "chevron.right").foregroundColor(.gray)
                        }
                        .padding(10)
                        .background(Color.fxCard)
                        .cornerRadius(12)
                    }
                }
            }

            let others = state.links.filter { !$0.isFavorite }
            if !others.isEmpty {
                Text("アプリ")
                    .font(.caption).foregroundColor(.gray)
                ForEach(others) { link in
                    Button {
                        state.open(link)
                        withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
                    } label: {
                        HStack(spacing: 10) {
                            LinkIconView(link: link, size: 36)
                            Text(link.name).foregroundColor(.white)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.gray)
                        }
                        .padding(10)
                        .background(Color.fxCard)
                        .cornerRadius(12)
                    }
                }
            }

            Text("ツール")
                .font(.caption).foregroundColor(.gray)
            VStack(spacing: 8) {
                toolButton(.home)
                if state.settings.showCalculator { toolButton(.calculator) }
                if state.settings.showMemo { toolButton(.memo) }
                if state.settings.showTimer { toolButton(.timer) }
                if state.settings.showSearch { toolButton(.search) }
                if state.settings.showClock { toolButton(.clock) }
                toolButton(.settings)
            }
            Text("iOS版はアプリ内サイドバーです")
                .font(.caption2).foregroundColor(.gray)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.fxPanel.ignoresSafeArea())
        .gesture(
            DragGesture(minimumDistance: 12)
                .onEnded { value in
                    if value.translation.width < -50 {
                        withAnimation(.easeInOut(duration: 0.25)) { isOpen = false }
                    }
                }
        )
    }

    private func toolButton(_ t: MainTab) -> some View {
        Button { go(t) } label: {
            HStack {
                Image(systemName: t.icon).foregroundColor(.fxAccent)
                Text(t.title).foregroundColor(.white)
                Spacer()
            }
            .padding(10)
            .background(tab == t ? Color.fxAccent.opacity(0.35) : Color.fxCard)
            .cornerRadius(12)
        }
    }
}

// MARK: - ランチャー（ホーム）

struct LauncherHomeView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                let favorites = state.links.filter { $0.isFavorite }
                if !favorites.isEmpty {
                    sectionTitle("お気に入り")
                    ForEach(favorites) { link in linkRow(link) }
                }
                let others = state.links.filter { !$0.isFavorite }
                if !others.isEmpty {
                    sectionTitle("アプリ・リンク")
                    ForEach(others) { link in linkRow(link) }
                }
                Text("アプリが入っていない場合はWeb版が開きます。リンクの追加・並び替えは「設定」から。")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.top, 4)
            }
            .padding(16)
        }
        .background(Color.fxNavy)
    }

    private func sectionTitle(_ s: String) -> some View {
        Text(s).font(.headline).foregroundColor(.white)
    }

    private func linkRow(_ link: QuickLink) -> some View {
        Button { state.open(link) } label: {
            HStack(spacing: 12) {
                LinkIconView(link: link, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.name).foregroundColor(.white).font(.body.bold())
                    Text(link.schemeURL.isEmpty ? link.webURL : link.schemeURL)
                        .foregroundColor(.gray).font(.caption)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "arrow.up.forward.app").foregroundColor(.fxAccent)
            }
            .padding(12)
            .background(Color.fxCard)
            .cornerRadius(14)
        }
    }
}
