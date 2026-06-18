//
//  AddDailyExpenseSheet.swift
//  FinanceHelp
//
//  Created by Дэвид Кихтенко on 18.06.2026.
//

import SwiftUI

struct AddDailyExpenseSheet: View {
    let onSubmit: (String, DailyExpenseCategory, Decimal) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var category: DailyExpenseCategory = .food

    var body: some View {
        NavigationStack {
            Form {
                Section("Что купил?") {
                    TextField("Название (например, Продукты)", text: $title)

                    TextField("Сумма", text: $amountText)
                        .keyboardType(.numberPad)

                    Picker("Категория", selection: $category) {
                        ForEach(DailyExpenseCategory.allCases) { cat in
                            Text(cat.iconText).tag(cat)
                        }
                    }
                }
            }
            .navigationTitle("Добавить трату")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        let amount = Decimal(string: amountText.filter(\.isNumber)) ?? 0
                        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let finalTitle = trimmed.isEmpty ? category.title : trimmed
                        onSubmit(finalTitle, category, amount)
                        dismiss()
                    }
                    .disabled(amountText.filter(\.isNumber).isEmpty)
                }
            }
        }
    }
}
