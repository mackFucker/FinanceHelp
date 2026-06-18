//
//  AddAmountSheet.swift
//  FinanceHelp
//
//  Created by Дэвид Кихтенко on 18.06.2026.
//

import SwiftUI

// MARK: - Sheets
struct AddAmountSheet: View {
    let title: String
    let subtitle: String
    let buttonTitle: String
    let onSubmit: (Decimal) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Сумма", text: $text)
                        .keyboardType(.numberPad)
                } header: {
                    Text(subtitle)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(buttonTitle) {
                        let amount = Decimal(string: text.filter(\.isNumber)) ?? 0
                        onSubmit(amount)
                        dismiss()
                    }
                    .disabled(text.filter(\.isNumber).isEmpty)
                }
            }
        }
    }
}
