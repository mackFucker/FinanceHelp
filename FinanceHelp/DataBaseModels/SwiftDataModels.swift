import SwiftUI
import SwiftData

// MARK: - SwiftData Models

@Model
final class User {
    var createdAt: Date

    // Настройки/цифры
    var salary: Decimal
    var savingsPlanned: Decimal

    // Связи
    @Relationship(deleteRule: .cascade, inverse: \FixedExpense.user)
    var fixedExpenses: [FixedExpense]

    @Relationship(deleteRule: .cascade, inverse: \DailyExpense.user)
    var dailyExpenses: [DailyExpense]

    init(
        createdAt: Date = .now,
        salary: Decimal = 0,
        savingsPlanned: Decimal = 0,
        fixedExpenses: [FixedExpense] = [],
        dailyExpenses: [DailyExpense] = []
    ) {
        self.createdAt = createdAt
        self.salary = salary
        self.savingsPlanned = savingsPlanned
        self.fixedExpenses = fixedExpenses
        self.dailyExpenses = dailyExpenses
    }
}

@Model
final class FixedExpense {
    var title: String
    var categoryRaw: String
    var amount: Decimal
    var createdAt: Date

    // parent
    var user: User?

    init(
        title: String,
        categoryRaw: String,
        amount: Decimal,
        createdAt: Date = .now,
        user: User? = nil
    ) {
        self.title = title
        self.categoryRaw = categoryRaw
        self.amount = amount
        self.createdAt = createdAt
        self.user = user
    }
}

@Model
final class DailyExpense {
    var title: String
    var categoryRaw: String
    var amount: Decimal
    var date: Date
    var createdAt: Date

    // parent
    var user: User?

    init(
        title: String,
        categoryRaw: String,
        amount: Decimal,
        date: Date = .now,
        createdAt: Date = .now,
        user: User? = nil
    ) {
        self.title = title
        self.categoryRaw = categoryRaw
        self.amount = amount
        self.date = date
        self.createdAt = createdAt
        self.user = user
    }
}

// MARK: - UI Enums (не SwiftData)

enum FixedExpenseCategory: String, CaseIterable, Identifiable {
    case rent, subscriptions, utilities, internet, credit, insurance, other
    var id: String { rawValue }

    var title: String {
        switch self {
        case .rent: return "Аренда"
        case .subscriptions: return "Подписки"
        case .utilities: return "Коммуналка"
        case .internet: return "Интернет/Связь"
        case .credit: return "Кредит"
        case .insurance: return "Страховка"
        case .other: return "Другое"
        }
    }

    var emoji: String {
        switch self {
        case .rent: return "🏠"
        case .subscriptions: return "📺"
        case .utilities: return "💡"
        case .internet: return "📶"
        case .credit: return "💳"
        case .insurance: return "🛡️"
        case .other: return "📌"
        }
    }

    var iconText: String { "\(emoji) \(title)" }
}

enum DailyExpenseCategory: String, CaseIterable, Identifiable {
    case food, transport, coffee, shopping, health, fun, other
    var id: String { rawValue }

    var title: String {
        switch self {
        case .food: return "Еда"
        case .transport: return "Транспорт"
        case .coffee: return "Кофе"
        case .shopping: return "Покупки"
        case .health: return "Здоровье"
        case .fun: return "Развлечения"
        case .other: return "Другое"
        }
    }

    var emoji: String {
        switch self {
        case .food: return "🍔"
        case .transport: return "🚇"
        case .coffee: return "☕️"
        case .shopping: return "🛍️"
        case .health: return "💊"
        case .fun: return "🎮"
        case .other: return "📌"
        }
    }

    var iconText: String { "\(emoji) \(title)" }
}
