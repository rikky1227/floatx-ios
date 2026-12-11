import SwiftUI

// MARK: - 電卓エンジン（四則演算・括弧・%・小数。再帰下降パーサ）

struct CalcEngine {
    static func evaluate(_ raw: String) -> Double? {
        let s = raw.replacingOccurrences(of: "×", with: "*")
                   .replacingOccurrences(of: "÷", with: "/")
                   .replacingOccurrences(of: " ", with: "")
        guard !s.isEmpty else { return nil }
        var parser = Parser(chars: Array(s))
        guard let value = parser.parseExpression(), parser.atEnd else { return nil }
        return value
    }

    static func format(_ v: Double) -> String {
        if v.isNaN || v.isInfinite { return "エラー" }
        if v == v.rounded() && abs(v) < 1e15 {
            return String(Int64(v))
        }
        var s = String(format: "%.8f", v)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s
    }

    private struct Parser {
        let chars: [Character]
        var pos = 0
        var atEnd: Bool { pos >= chars.count }

        mutating func parseExpression() -> Double? {
            guard var value = parseTerm() else { return nil }
            while !atEnd && (chars[pos] == "+" || chars[pos] == "-") {
                let op = chars[pos]; pos += 1
                guard let rhs = parseTerm() else { return nil }
                value = (op == "+") ? value + rhs : value - rhs
            }
            return value
        }

        mutating func parseTerm() -> Double? {
            guard var value = parseFactor() else { return nil }
            while !atEnd && (chars[pos] == "*" || chars[pos] == "/") {
                let op = chars[pos]; pos += 1
                guard let rhs = parseFactor() else { return nil }
                if op == "/" && rhs == 0 { return nil }
                value = (op == "*") ? value * rhs : value / rhs
            }
            return value
        }

        mutating func parseFactor() -> Double? {
            guard !atEnd else { return nil }
            var value: Double?
            if chars[pos] == "-" {
                pos += 1
                guard let v = parseFactor() else { return nil }
                value = -v
            } else if chars[pos] == "(" {
                pos += 1
                guard let v = parseExpression(), !atEnd, chars[pos] == ")" else { return nil }
                pos += 1
                value = v
            } else {
                var num = ""
                while !atEnd && (chars[pos].isNumber || chars[pos] == ".") {
                    num.append(chars[pos]); pos += 1
                }
                guard let v = Double(num) else { return nil }
                value = v
            }
            // 後置 % （例: 50% = 0.5）
            while !atEnd && chars[pos] == "%" {
                pos += 1
                value = (value ?? 0) / 100.0
            }
            return value
        }
    }
}

// MARK: - 電卓

struct CalculatorView: View {
    @State private var expr = ""

    private let rows: [[String]] = [
        ["C", "⌫", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["(", "0", ".", ")"],
        ["="],
    ]

    var body: some View {
        VStack(spacing: 12) {
            Text(expr.isEmpty ? "0" : expr)
                .font(.system(size: 34, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding()
                .background(Color.fxCard)
                .cornerRadius(14)
            ForEach(rows.indices, id: \.self) { r in
                HStack(spacing: 10) {
                    ForEach(rows[r], id: \.self) { key in
                        Button { tap(key) } label: {
                            Text(key)
                                .font(.title3.bold())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .background(key == "=" ? Color.fxAccent : Color.fxCard)
                                .cornerRadius(12)
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(16)
        .background(Color.fxNavy)
    }

    private func tap(_ key: String) {
        switch key {
        case "C": expr = ""
        case "⌫": if !expr.isEmpty { expr.removeLast() }
        case "=":
            if let v = CalcEngine.evaluate(expr) {
                expr = CalcEngine.format(v)
            } else {
                expr = "エラー"
            }
        default: expr += key
        }
    }
}

// MARK: - メモ

struct MemoView: View {
    @EnvironmentObject var state: AppState
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("メモを書く", text: $draft)
                    .textFieldStyle(.roundedBorder)
                Button("追加") {
                    state.addMemo(draft)
                    draft = ""
                }
                .buttonStyle(.borderedProminent)
            }
            if state.memos.isEmpty {
                Text("メモはまだありません")
                    .foregroundColor(.gray)
                    .padding(.top, 24)
            } else {
                List {
                    ForEach(state.memos) { memo in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(memo.text)
                            Text(memo.date, style: .date)
                                .font(.caption).foregroundColor(.gray)
                        }
                    }
                    .onDelete { state.deleteMemo(at: $0) }
                }
                .listStyle(.plain)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.fxNavy)
    }
}

// MARK: - タイマー

struct TimerView: View {
    @State private var minutes = 5
    @State private var seconds = 0
    @State private var remaining = 0
    @State private var running = false
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 18) {
            Text(String(format: "%02d:%02d", remaining / 60, remaining % 60))
                .font(.system(size: 56, weight: .bold, design: .monospaced))
                .foregroundColor(remaining == 0 && !running ? .gray : .white)
            HStack {
                Stepper("分: \(minutes)", value: $minutes, in: 0...180)
                Stepper("秒: \(seconds)", value: $seconds, in: 0...59)
            }
            .foregroundColor(.white)
            HStack(spacing: 12) {
                Button(running ? "一時停止" : "スタート") {
                    if running {
                        running = false
                    } else {
                        if remaining == 0 { remaining = minutes * 60 + seconds }
                        if remaining > 0 { running = true }
                    }
                }
                .buttonStyle(.borderedProminent)
                Button("リセット") {
                    running = false
                    remaining = 0
                }
                .buttonStyle(.bordered)
            }
            if remaining == 0 && !running {
                Text("時間を設定してスタート")
                    .foregroundColor(.gray).font(.caption)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.fxNavy)
        .onReceive(ticker) { _ in
            if running && remaining > 0 {
                remaining -= 1
                if remaining == 0 { running = false }
            }
        }
    }
}

// MARK: - 検索

struct SearchView: View {
    @EnvironmentObject var state: AppState
    @State private var query = ""

    var body: some View {
        VStack(spacing: 14) {
            TextField("検索ワード", text: $query)
                .textFieldStyle(.roundedBorder)
                .onSubmit { search() }
            Button("Googleで検索") { search() }
                .buttonStyle(.borderedProminent)
            Text("検索はSafari（Google検索）で開きます")
                .font(.caption).foregroundColor(.gray)
            Spacer()
        }
        .padding(16)
        .background(Color.fxNavy)
    }

    private func search() {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty,
              let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        state.openWeb("https://www.google.com/search?q=\(encoded)")
    }
}

// MARK: - 時計

struct ClockView: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 10) {
                Text(context.date, format: .dateTime.hour().minute().second())
                    .font(.system(size: 52, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text(context.date, format: .dateTime.year().month().day().weekday())
                    .font(.title3)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.fxNavy)
        }
    }
}
