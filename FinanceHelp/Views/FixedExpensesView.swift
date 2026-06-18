//
//  FixedExpensesView.swift
//  FinanceHelp
//
//  Created by Дэвид Кихтенко on 18.06.2026.
//

import SwiftUI
import SwiftData

// MARK: - Fixed Expenses Screen
struct FixedExpensesView: View {
    @Environment(\.modelContext) private var modelContext

    let user: User?

    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var category: FixedExpenseCategory = .rent

    var body: some View {
        Form {
            Section("Добавить фиксированную трату") {
                TextField("Название (например, Аренда)", text: $title)

                TextField("Сумма", text: $amountText)
                    .keyboardType(.numberPad)

                Picker("Категория", selection: $category) {
                    ForEach(FixedExpenseCategory.allCases) { cat in
                        Text(cat.iconText).tag(cat)
                    }
                }

                Button("Добавить") {
                    guard let user else { return }
                    let amount = Decimal(string: amountText.filter(\.isNumber)) ?? 0
                    let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let name = finalTitle.isEmpty ? category.title : finalTitle

                    let item = FixedExpense(title: name, categoryRaw: category.rawValue, amount: amount, user: user)
                    modelContext.insert(item)
                    try? modelContext.save()

                    title = ""
                    amountText = ""
                    category = .rent
                }
                .disabled(amountText.filter(\.isNumber).isEmpty)
            }

            Section("Список") {
                let items = (user?.fixedExpenses ?? []).sorted { $0.createdAt > $1.createdAt }

                if items.isEmpty {
                    Text("Пока пусто")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(items) { item in
                        HStack(spacing: 12) {
                            Text((FixedExpenseCategory(rawValue: item.categoryRaw) ?? .other).emoji)
                                .font(.title3)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.body)
                                Text((FixedExpenseCategory(rawValue: item.categoryRaw) ?? .other).title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(formatCurrency(item.amount))
                                .font(.headline)
                        }
                    }
                    .onDelete { indexSet in
                        for idx in indexSet {
                            let item = items[idx]
                            modelContext.delete(item)
                        }
                        try? modelContext.save()
                    }
                }
            }

            Section {
                HStack {
                    Text("Итого")
                    Spacer()
                    Text(formatCurrency(total))
                        .font(.headline)
                }
            }
        }
        .navigationTitle("Фикс. расходы")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton() }
    }

    private var total: Decimal {
        (user?.fixedExpenses ?? []).reduce(0) { $0 + $1.amount }
    }

    private func formatCurrency(_ value: Decimal) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencySymbol = "₽"
        nf.maximumFractionDigits = 0
        return nf.string(from: value as NSDecimalNumber) ?? "0 ₽"
    }
}
