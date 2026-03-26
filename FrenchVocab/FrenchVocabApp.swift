import SwiftUI
import SwiftData

@main
struct FrenchVocabApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: LearnedRecord.self)
                .environment(DataService.shared)
        }
    }
}
