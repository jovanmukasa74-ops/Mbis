import Foundation

struct Lesson: Codable, Identifiable { let id: Int; let t: String; let c: String }
struct Question: Codable, Identifiable { let id: Int; let l: Int; let q: String; let o: [String]; let a: Int }
struct Trade: Codable, Identifiable { var id = UUID(); let d: String; let l: Double; let e: Double; let x: Double; let p: Double }

enum AppData {
    static func load<T: Decodable>(_ name: String) -> [T] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([T].self, from: data) else { return [] }
        return items
    }
    static let lessons: [Lesson] = load("lessons")
    static let questions: [Question] = load("questions")
}

/// Everything is saved on the phone (UserDefaults). No internet needed.
final class Store: ObservableObject {
    @Published var done: Set<Int> { didSet { save(Array(done), "done") } }
    @Published var best: Int { didSet { UserDefaults.standard.set(best, forKey: "best") } }
    @Published var trades: [Trade] { didSet { save(trades, "trades") } }

    init() {
        let d = UserDefaults.standard
        done = Set((try? JSONDecoder().decode([Int].self, from: d.data(forKey: "done") ?? Data())) ?? [])
        best = d.integer(forKey: "best")
        trades = (try? JSONDecoder().decode([Trade].self, from: d.data(forKey: "trades") ?? Data())) ?? []
    }
    private func save<T: Encodable>(_ v: T, _ key: String) {
        if let data = try? JSONEncoder().encode(v) { UserDefaults.standard.set(data, forKey: key) }
    }
    var balance: Double { 10000 + trades.reduce(0) { $0 + $1.p } }
}
