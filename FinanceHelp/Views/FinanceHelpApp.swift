import SwiftUI
import SwiftData

@main
struct FinanceHelpApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            FixedExpense.self,
            DailyExpense.self
        ])

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainView()
        }
        .modelContainer(sharedModelContainer)
    }
}
