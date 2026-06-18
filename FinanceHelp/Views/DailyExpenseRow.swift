//
//  DailyExpenseRow.swift
//  FinanceHelp
//
//  Created by Дэвид Кихтенко on 18.06.2026.
//

import SwiftUI

struct DailyExpenseRow: View {
    let item: DailyExpense

    private var category: DailyExpenseCategory {
        DailyExpenseCategory(rawValue: item.categoryRaw) ?? .other
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(category.emoji)
                .font(.title3)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.headline)
                Text(category.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(formatCurrency(item.amount))
                .font(.headline)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }

    private func formatCurrency(_ value: Decimal) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencySymbol = "₽"
        nf.maximumFractionDigits = 0
        return nf.string(from: value as NSDecimalNumber) ?? "0 ₽"
    }
}

