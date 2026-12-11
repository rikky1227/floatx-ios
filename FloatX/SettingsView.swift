import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @State private var showResetAlert = false

    var body: some View {
        Form {
            Section("サイドバー") {
                HStack {
                    Text("幅")
                    Slider(value: Binding(
                        get: { state.settings.sidebarWidth },
                        set: { state.settings.sidebarWidth = $0 }
                    ), in: 240...360, step: 10)
                    Text("\(Int(state.settings.sidebarWidth))pt")
                        .foregroundColor(.gray)
                }
            }

            Section("表示するツール") {
                Toggle("電卓", isOn: Binding(
                    get: { state.settings.showCalculator },
                    set: { state.settings.showCalculator = $0 }))
                Toggle("メモ", isOn: Binding(
                    get: { state.settings.showMemo },
                    set: { state.settings.showMemo = $0 }))
                Toggle("タイマー", isOn: Binding(
                    get: { state.settings.showTimer },
                    set: { state.settings.showTimer = $0 }))
                Toggle("検索", isOn: Binding(
                    get: { state.settings.showSearch },
                    set: { state.settings.showSearch = $0 }))
                Toggle("時計", isOn: Binding(
                    get: { state.settings.showClock },
                    set: { state.settings.showClock = $0 }))
            }

            Section("リンク管理") {
                LinkManageView()
            }

            Section {
                Button("リンクと設定を初期化", role: .destructive) {
                    showResetAlert = true
                }
            } footer: {
                Text("プリセットと設定を初期状態に戻します（メモは残ります）。")
            }
        }
        .alert("初期化しますか？", isPresented: $showResetAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("初期化", role: .destructive) { state.resetLinksAndSettings() }
        }
    }
}

// MARK: - リンクの追加・削除・並び替え・お気に入り（自動並び替えなし）

struct LinkManageView: View {
    @EnvironmentObject var state: AppState
    @State private var newName = ""
    @State private var newScheme = ""
    @State private var newWeb = ""
    @State private var storeQuery = ""
    @State private var storeResults: [StoreApp] = []
    @State private var storeMessage = ""
    @State private var storeSearching = false

    var body: some View {
        ForEach(state.links.indices, id: \.self) { i in
            HStack(spacing: 8) {
                Button {
                    state.toggleFavorite(i)
                } label: {
                    Image(systemName: state.links[i].isFavorite ? "star.fill" : "star")
                        .foregroundColor(state.links[i].isFavorite ? .yellow : .gray)
                }
                .buttonStyle(.plain)
                LinkIconView(link: state.links[i], size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.links[i].name)
                    Text(state.links[i].schemeURL.isEmpty ? state.links[i].webURL : state.links[i].schemeURL)
                        .font(.caption).foregroundColor(.gray).lineLimit(1)
                }
                Spacer()
                Button { state.moveLinkUp(i) } label: { Image(systemName: "chevron.up") }
                    .buttonStyle(.plain)
                    .disabled(i == 0)
                Button { state.moveLinkDown(i) } label: { Image(systemName: "chevron.down") }
                    .buttonStyle(.plain)
                    .disabled(i == state.links.count - 1)
                Button(role: .destructive) { state.deleteLink(at: i) } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
            }
        }

        VStack(alignment: .leading, spacing: 8) {
            Text("新しいリンク").font(.headline)
            TextField("名前（例：銀行アプリ）", text: $newName)
            TextField("アプリのURLスキーム（任意。例：mybank://）", text: $newScheme)
                .autocapitalization(.none)
            TextField("Web URL（例：https://example.com）", text: $newWeb)
                .autocapitalization(.none)
            Button("追加") {
                let name = newName.trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty,
                      !(newScheme.trimmingCharacters(in: .whitespaces).isEmpty &&
                        newWeb.trimmingCharacters(in: .whitespaces).isEmpty) else { return }
                state.addLink(name: name,
                              schemeURL: newScheme.trimmingCharacters(in: .whitespaces),
                              webURL: newWeb.trimmingCharacters(in: .whitespaces))
                newName = ""; newScheme = ""; newWeb = ""
            }
            .buttonStyle(.borderedProminent)
            Text("スキームで開けない場合はWeb URLが開きます。スキームはアプリによって違うので、公式情報で確認してください。")
                .font(.caption).foregroundColor(.gray)
        }
        .padding(.vertical, 6)

        VStack(alignment: .leading, spacing: 8) {
            Text("App Storeで探して追加").font(.headline)
            HStack {
                TextField("アプリ名（例：LINE、天気、電車）", text: $storeQuery)
                    .autocapitalization(.none)
                Button(storeSearching ? "検索中…" : "検索") {
                    storeSearching = true
                    storeMessage = ""
                    state.searchStoreApps(term: storeQuery) { apps in
                        storeSearching = false
                        storeResults = apps
                        if apps.isEmpty { storeMessage = "見つかりませんでした。別の言葉で試してください。" }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(storeSearching || storeQuery.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if !storeMessage.isEmpty {
                Text(storeMessage).font(.caption).foregroundColor(.green)
            }
            ForEach(storeResults) { app in
                HStack(spacing: 10) {
                    Group {
                        if let s = app.artworkUrl100 ?? app.artworkUrl512, let url = URL(string: s) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image.resizable().scaledToFill()
                                default:
                                    Color.gray.opacity(0.3)
                                }
                            }
                        } else {
                            Color.gray.opacity(0.3)
                        }
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.trackName).lineLimit(1)
                        Text(app.artistName).font(.caption).foregroundColor(.gray).lineLimit(1)
                    }
                    Spacer()
                    Button("追加") {
                        if state.addStoreApp(app) {
                            storeMessage = "「\(app.trackName)」を追加しました"
                        } else {
                            storeMessage = "「\(app.trackName)」はすでに追加済みです"
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 2)
            }
            Text("追加したアプリは、URLスキームやユニバーサルリンクに対応している場合にアプリ本体が開きます。対応していない場合は、App StoreのページやWebが開くことがあります。")
                .font(.caption).foregroundColor(.gray)
        }
        .padding(.vertical, 6)

    }
}
