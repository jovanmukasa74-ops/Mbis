import SwiftUI

@main
struct NectorApp: App {
    @StateObject private var store = Store()
    @StateObject private var auth = Auth()
    var body: some Scene {
        WindowGroup {
            Group {
                if auth.signedIn {
                    TabView {
                        LessonsView().tabItem { Label("Lessons", systemImage: "book") }
                        NavigationStack { QuizView(title: "Full Test", qs: AppData.questions, full: true) }
                            .tabItem { Label("Quiz", systemImage: "checkmark.circle") }
                        CalcView().tabItem { Label("Pips", systemImage: "function") }
                        TradeView().tabItem { Label("Trade", systemImage: "chart.line.uptrend.xyaxis") }
                    }
                    .tint(.green)
                } else {
                    LoginView(auth: auth).ignoresSafeArea()
                }
            }
            .environmentObject(auth)
            .environmentObject(store)
        }
    }
}
