import SwiftUI

struct LessonsView: View {
    @EnvironmentObject var s: Store
    @EnvironmentObject var auth: Auth
    var body: some View {
        NavigationStack {
            List(AppData.lessons) { l in
                NavigationLink(destination: LessonView(lesson: l)) {
                    HStack {
                        if s.done.contains(l.id) { Image(systemName: "checkmark.circle.fill").foregroundColor(.green) }
                        Text(l.t)
                    }
                }
            }.navigationTitle("Nector")
            .toolbar { Button("Sign out") { auth.signOut() } }
        }
    }
}

struct LessonView: View {
    @EnvironmentObject var s: Store
    let lesson: Lesson
    var qs: [Question] { AppData.questions.filter { $0.l == lesson.id } }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(lesson.c)
                if !qs.isEmpty {
                    NavigationLink("Take Quiz for This Lesson") { QuizView(title: lesson.t, qs: qs, full: false) }
                        .buttonStyle(.borderedProminent)
                }
                Button(s.done.contains(lesson.id) ? "Mark as not read" : "Mark as read") {
                    if s.done.contains(lesson.id) { s.done.remove(lesson.id) } else { s.done.insert(lesson.id) }
                }.buttonStyle(.bordered)
            }.padding()
        }.navigationTitle(lesson.t).navigationBarTitleDisplayMode(.inline)
    }
}

struct QuizView: View {
    @EnvironmentObject var s: Store
    let title: String
    let qs: [Question]
    let full: Bool
    @State private var n = 0
    @State private var score = 0
    @State private var pick: Int? = nil

    func shade(_ i: Int, _ q: Question) -> Color {
        guard let p = pick else { return Color(.secondarySystemBackground) }
        if i == q.a { return Color.green.opacity(0.5) }
        return i == p ? Color.red.opacity(0.5) : Color(.secondarySystemBackground)
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if n >= qs.count {
                    Text("\(score) / \(qs.count)").font(.largeTitle.bold())
                    if full { Text("Best full test: \(s.best)%").foregroundColor(.secondary) }
                    Button("Retake") { n = 0; score = 0; pick = nil }.buttonStyle(.borderedProminent)
                } else {
                    let q = qs[n]
                    Text("Question \(n + 1) of \(qs.count)").foregroundColor(.secondary)
                    Text(q.q).font(.headline)
                    ForEach(q.o.indices, id: \.self) { i in
                        Button {
                            if pick == nil { pick = i; if i == q.a { score += 1 } }
                        } label: {
                            Text("\(["A", "B", "C"][i]). \(q.o[i])")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding().background(shade(i, q)).cornerRadius(10)
                        }.buttonStyle(.plain)
                    }
                    if pick != nil {
                        Button("Next") {
                            n += 1; pick = nil
                            if n >= qs.count && full { s.best = max(s.best, score * 100 / qs.count) }
                        }.buttonStyle(.borderedProminent)
                    }
                }
            }.padding()
        }.navigationTitle(title).navigationBarTitleDisplayMode(.inline)
    }
}

struct CalcView: View {
    @State private var pips = "20"
    @State private var lots = "0.10"
    var value: Double { (Double(pips) ?? 0) * (Double(lots) ?? 0) * 10 }
    var body: some View {
        NavigationStack {
            Form {
                Section("EUR/USD: $10 per pip per standard lot") {
                    TextField("Pips", text: $pips).keyboardType(.decimalPad)
                    TextField("Lots", text: $lots).keyboardType(.decimalPad)
                }
                Section { Text("$" + String(format: "%.2f", value)).font(.title.bold()).foregroundColor(.green) }
            }.navigationTitle("Pip Calculator")
        }
    }
}
