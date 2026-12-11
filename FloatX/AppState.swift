import SwiftUI
import UIKit

// MARK: - データ型

struct QuickLink: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var schemeURL: String   // アプリのURLスキーム（空ならWebのみ）
    var webURL: String      // フォールバック用Web URL（空可）
    var isFavorite: Bool = false
    var isPreset: Bool = false
    var iconURL: String = ""   // App StoreアートワークURL（空なら頭文字の丸アイコンを表示）

    init(id: UUID = UUID(), name: String, schemeURL: String, webURL: String,
         isFavorite: Bool = false, isPreset: Bool = false, iconURL: String = "") {
        self.id = id
        self.name = name
        self.schemeURL = schemeURL
        self.webURL = webURL
        self.isFavorite = isFavorite
        self.isPreset = isPreset
        self.iconURL = iconURL
    }

    // 後方互換：iconURL を持たない旧バージョンの保存データでもデコードできるようにする
    private enum CodingKeys: String, CodingKey {
        case id, name, schemeURL, webURL, isFavorite, isPreset, iconURL
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decode(String.self, forKey: .name)
        schemeURL = try c.decode(String.self, forKey: .schemeURL)
        webURL = try c.decode(String.self, forKey: .webURL)
        isFavorite = try c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        isPreset = try c.decodeIfPresent(Bool.self, forKey: .isPreset) ?? false
        iconURL = try c.decodeIfPresent(String.self, forKey: .iconURL) ?? ""
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(schemeURL, forKey: .schemeURL)
        try c.encode(webURL, forKey: .webURL)
        try c.encode(isFavorite, forKey: .isFavorite)
        try c.encode(isPreset, forKey: .isPreset)
        try c.encode(iconURL, forKey: .iconURL)
    }
}

// App Store検索（iTunes Search API）の結果1件
struct StoreApp: Identifiable, Decodable {
    var id: Int { trackId }
    let trackId: Int
    let trackName: String
    let artistName: String
    let bundleId: String?
    let artworkUrl100: String?
    let artworkUrl512: String?
    let sellerUrl: String?
    let trackViewUrl: String?
}

struct MemoItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var date: Date
}

struct XSettings: Codable, Equatable {
    var sidebarWidth: Double = 300
    var showCalculator: Bool = true
    var showMemo: Bool = true
    var showTimer: Bool = true
    var showSearch: Bool = true
    var showClock: Bool = true
}

// MARK: - アプリ全体の状態（UserDefaultsにJSON保存）

final class AppState: ObservableObject {
    @Published var links: [QuickLink] { didSet { saveLinks() } }
    @Published var memos: [MemoItem] { didSet { saveMemos() } }
    @Published var settings: XSettings { didSet { saveSettings() } }
    @Published var errorMessage: String?

    private let ud = UserDefaults.standard
    private let linksKey = "floatx.links.v1"
    private let memosKey = "floatx.memos.v1"
    private let settingsKey = "floatx.settings.v1"

    init() {
        if let data = ud.data(forKey: linksKey),
           let decoded = try? JSONDecoder().decode([QuickLink].self, from: data) {
            links = decoded
        } else {
            links = AppState.defaultLinks()
        }
        if let data = ud.data(forKey: memosKey),
           let decoded = try? JSONDecoder().decode([MemoItem].self, from: data) {
            memos = decoded
        } else {
            memos = []
        }
        if let data = ud.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(XSettings.self, from: data) {
            settings = decoded
        } else {
            settings = XSettings()
        }
    }

    // アイコンURLは iTunes Lookup API（country=JP）の artworkUrl512 を実取得したもの（2026-12-11取得）
    static func defaultLinks() -> [QuickLink] {
        [
            QuickLink(name: "LINE", schemeURL: "line://", webURL: "https://line.me", isFavorite: true, isPreset: true,
                      iconURL: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/7e/fe/2c/7efe2c9d-841e-9e63-49e5-b345660a397f/basic_default-0-0-1x_U007epad-0-6-0-0-sRGB-0-85-220.png/512x512bb.jpg"),
            QuickLink(name: "X", schemeURL: "twitter://", webURL: "https://x.com", isFavorite: true, isPreset: true,
                      iconURL: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/0d/1e/ca/0d1eca0e-fd98-bd66-dc69-7a81d85e829d/ProductionAppIcon-0-0-1x_U007emarketing-0-8-0-0-0-85-220.png/512x512bb.jpg"),
            QuickLink(name: "Instagram", schemeURL: "instagram://", webURL: "https://www.instagram.com", isPreset: true,
                      iconURL: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/74/e2/c2/74e2c225-72f6-7f03-8348-7170809c3e88/Prod-0-0-1x_U007epad-0-0-0-1-0-0-sRGB-85-220.png/512x512bb.jpg"),
            QuickLink(name: "YouTube", schemeURL: "youtube://", webURL: "https://www.youtube.com", isPreset: true,
                      iconURL: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/6c/4b/03/6c4b03a5-e5ed-bc74-e71f-e9f2bb3ec97b/logo_youtube_2024_q4_color-0-0-1x_U007emarketing-0-0-0-7-0-0-0-85-220.png/512x512bb.jpg"),
            QuickLink(name: "Google マップ", schemeURL: "comgooglemaps://", webURL: "https://maps.google.com", isPreset: true,
                      iconURL: "https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/21/8f/d1/218fd144-77c9-b26d-fe24-5bc172909c65/maps_2025-0-0-1x_U007epad-0-0-0-1-0-0-sRGB-0-0-85-220.png/512x512bb.jpg"),
            QuickLink(name: "Google（Web）", schemeURL: "", webURL: "https://www.google.com", isPreset: true),
        ]
    }

    // bundleId → 既知のURLスキーム対応表（App Store検索から追加するときに引く）
    static let knownSchemes: [String: String] = [
        "jp.naver.line": "line://",
        "com.atebits.Tweetie2": "twitter://",
        "com.burbn.instagram": "instagram://",
        "com.google.ios.youtube": "youtube://",
        "com.google.Maps": "comgooglemaps://",
    ]

    // MARK: - リンク起動（スキーム→ダメならWeb→ダメならエラー表示）

    func open(_ link: QuickLink) {
        // スキームを直接開いてみる（Info.plistに宣言していないカスタムスキームでも開ける場合があるため、
        // canOpenURLで門前払いせず、失敗したらWeb→エラー表示の順にフォールバックする）
        if !link.schemeURL.isEmpty, let url = URL(string: link.schemeURL) {
            UIApplication.shared.open(url, options: [:]) { [weak self] success in
                if !success { self?.openWebFallback(for: link) }
            }
            return
        }
        openWebFallback(for: link)
    }

    private func openWebFallback(for link: QuickLink) {
        if !link.webURL.isEmpty, let url = URL(string: link.webURL) {
            UIApplication.shared.open(url, options: [:]) { [weak self] success in
                if !success {
                    self?.errorMessage = "「\(link.name)」を開けませんでした。アプリが入っていないか、リンクが正しくありません。"
                }
            }
            return
        }
        errorMessage = "「\(link.name)」を開けませんでした。アプリが入っていないか、リンクが正しくありません。"
    }

    func openWeb(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        } else {
            errorMessage = "URLが正しくありません。"
        }
    }

    // MARK: - リンク管理（自動並び替えはしない。手動のみ）

    func addLink(name: String, schemeURL: String, webURL: String, iconURL: String = "") {
        links.append(QuickLink(name: name, schemeURL: schemeURL, webURL: webURL, iconURL: iconURL))
    }

    // MARK: - App Store検索（iTunes Search API・キー不要）

    private struct StoreSearchResponse: Decodable {
        let results: [StoreApp]
    }

    func searchStoreApps(term: String, completion: @escaping ([StoreApp]) -> Void) {
        let trimmed = term.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty,
              let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://itunes.apple.com/search?term=\(encoded)&country=JP&entity=software&limit=20")
        else { completion([]); return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            var apps: [StoreApp] = []
            if let data = data,
               let decoded = try? JSONDecoder().decode(StoreSearchResponse.self, from: data) {
                apps = decoded.results
            }
            DispatchQueue.main.async { completion(apps) }
        }.resume()
    }

    // App Store検索結果をランチャーに追加。すでに同じアプリがあれば追加せず false を返す
    @discardableResult
    func addStoreApp(_ app: StoreApp) -> Bool {
        let scheme = app.bundleId.flatMap { AppState.knownSchemes[$0] } ?? ""
        let web: String
        if let seller = app.sellerUrl, !seller.isEmpty {
            web = seller
        } else {
            web = app.trackViewUrl ?? ""
        }
        if links.contains(where: { $0.name == app.trackName && $0.webURL == web && !web.isEmpty }) {
            return false
        }
        links.append(QuickLink(name: app.trackName,
                               schemeURL: scheme,
                               webURL: web,
                               iconURL: app.artworkUrl512 ?? app.artworkUrl100 ?? ""))
        return true
    }

    func deleteLink(at index: Int) {
        guard links.indices.contains(index) else { return }
        links.remove(at: index)
    }

    func moveLinkUp(_ index: Int) {
        guard index > 0, links.indices.contains(index) else { return }
        links.swapAt(index, index - 1)
    }

    func moveLinkDown(_ index: Int) {
        guard index >= 0, index < links.count - 1 else { return }
        links.swapAt(index, index + 1)
    }

    func toggleFavorite(_ index: Int) {
        guard links.indices.contains(index) else { return }
        links[index].isFavorite.toggle()
    }

    // MARK: - メモ

    func addMemo(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        memos.insert(MemoItem(text: t, date: Date()), at: 0)
    }

    func deleteMemo(at offsets: IndexSet) {
        memos.remove(atOffsets: offsets)
    }

    // MARK: - 初期化（リンクと設定を初期状態に戻す。メモは残す）

    func resetLinksAndSettings() {
        links = AppState.defaultLinks()
        settings = XSettings()
    }

    // MARK: - 保存

    private func saveLinks() {
        if let data = try? JSONEncoder().encode(links) { ud.set(data, forKey: linksKey) }
    }
    private func saveMemos() {
        if let data = try? JSONEncoder().encode(memos) { ud.set(data, forKey: memosKey) }
    }
    private func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) { ud.set(data, forKey: settingsKey) }
    }
}
