import SwiftUI
import SwiftData

// MARK: - Main

struct MainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \User.createdAt, order: .forward) private var users: [User]

    private var user: User? { users.first }

    @State private var salaryText: String = ""
    @State private var showAddDailyExpense = false
    @State private var showAddSavings = false
    @State private var isDailyExpensesExpanded: Bool = true

    private enum TotalsMode { case spent, remaining }
    @State private var totalsMode: TotalsMode = .spent

    @FocusState private var salaryFieldFocused: Bool

    private var fixedExpensesTotal: Decimal {
        (user?.fixedExpenses ?? []).reduce(0) { $0 + $1.amount }
    }

    private var dailyExpensesTotal: Decimal {
        (user?.dailyExpenses ?? []).reduce(0) { $0 + $1.amount }
    }

    private var spentTotal: Decimal {
        fixedExpensesTotal + dailyExpensesTotal
    }

    private var salary: Decimal { user?.salary ?? 0 }
    private var savingsPlanned: Decimal { user?.savingsPlanned ?? 0 }

    private var availableToSpend: Decimal {
        max(0, salary - fixedExpensesTotal - dailyExpensesTotal - savingsPlanned)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    header
                    salaryCard
                    totalsToggleCard
                    summaryGrid
                    actionsCard
                    dailyExpensesBlock
                    fixedExpensesBlock

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background {
                AnimatedGradientBackground()
                    .ignoresSafeArea()
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                ensureDefaultUser()
                // подтянем текст в поле (если уже сохранено)
                if salaryText.isEmpty, salary > 0 {
                    salaryText = "\(salary as NSDecimalNumber)"
                }
            }
            .sheet(isPresented: $showAddDailyExpense) {
                AddDailyExpenseSheet { title, category, amount in
                    guard let user else { return }
                    let exp = DailyExpense(
                        title: title,
                        categoryRaw: category.rawValue,
                        amount: amount,
                        date: .now,
                        user: user
                    )
                    modelContext.insert(exp)
                    try? modelContext.save()

                    withAnimation(.snappy) {
                        isDailyExpensesExpanded = true
                    }
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showAddSavings) {
                AddAmountSheet(
                    title: "Запланировать отложить",
                    subtitle: "Сумма сразу будет учтена как “отложить”",
                    buttonTitle: "Ок",
                    onSubmit: { amount in
                        guard let user else { return }
                        user.savingsPlanned += amount
                        try? modelContext.save()
                    }
                )
                .presentationDetents([.medium])
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Финплан")
                    .font(.largeTitle.bold())
                Text("Месяц: \(monthTitle)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.top, 4)
    }

    private var salaryCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("💸 Зарплата")
                        .font(.headline)
                    Spacer()
                    Text(formatCurrency(salary))
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    TextField("Введите сумму", text: $salaryText)
                        .keyboardType(.numberPad)
                        .focused($salaryFieldFocused)

                    Button {
                        let value = parseDecimal(salaryText)
                        guard let user else { return }
                        user.salary = value
                        try? modelContext.save()
                        salaryFieldFocused = false
                    } label: {
                        Text("Ок")
                            .foregroundStyle(Color(uiColor: .label))
                            .font(.headline)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                    }
                    .background(Color(.tertiarySystemGroupedBackground))
                    .cornerRadius(12)
                }

                Text("Совет: вводи без пробелов, например 120000")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var totalsToggleCard: some View {
        Button {
            withAnimation(.snappy) {
                totalsMode = (totalsMode == .spent) ? .remaining : .spent
            }
        } label: {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(totalsMode == .spent ? "Всего потрачено" : "Остаток денег")
                            .font(.headline)

                        Spacer()

                        Image(systemName: totalsMode == .spent ? "chart.pie.fill" : "wallet.pass.fill")
                            .foregroundStyle(totalsMode == .spent ? .orange : .green)
                    }

                    if totalsMode == .spent {
                        HStack(alignment: .firstTextBaseline) {
                            Text(formatCurrency(spentTotal))
                                .font(.title2.bold())
                            Spacer()
                        }

                        HStack {
                            Text("Отложить")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(formatCurrency(savingsPlanned))
                                    .font(.headline)
                                Text("желаем \(formatCurrency(savingsPlanned))")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    } else {
                        HStack(alignment: .firstTextBaseline) {
                            Text(formatCurrency(availableToSpend))
                                .font(.title2.bold())
                                .foregroundStyle(.green)
                            Spacer()
                        }

                        HStack {
                            Text("После «отложить»")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("− \(formatCurrency(savingsPlanned))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text("Тапни, чтобы переключить вид")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var summaryGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatTile(
                title: "Доступно",
                value: formatCurrency(availableToSpend),
                systemImage: "wallet.pass.fill",
                tint: .green
            )
            StatTile(
                title: "Хочу отложить",
                value: formatCurrency(savingsPlanned),
                systemImage: "lock.fill",
                tint: .blue
            )
            StatTile(
                title: "Фикс. расходы",
                value: formatCurrency(fixedExpensesTotal),
                systemImage: "calendar.badge.clock",
                tint: .orange
            )
            StatTile(
                title: "Повседневные",
                value: formatCurrency(dailyExpensesTotal),
                systemImage: "cart.fill",
                tint: .pink
            )
        }
    }

    private var actionsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Быстрые действия")
                    .font(.headline)

                HStack(spacing: 12) {
                    Button {
                        showAddDailyExpense = true
                    } label: {
                        ActionButtonLabel(
                            title: "Добавить трату",
                            subtitle: "Еда, транспорт…",
                            systemImage: "minus.circle.fill"
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        showAddSavings = true
                    } label: {
                        ActionButtonLabel(
                            title: "Отложить",
                            subtitle: "Запланировать",
                            systemImage: "plus.circle.fill"
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var dailyExpensesBlock: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {

                Button {
                    withAnimation(.snappy) {
                        isDailyExpensesExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text("Повседневные траты")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Spacer()

                        if dailyExpensesTotal > 0 {
                            Text(formatCurrency(dailyExpensesTotal))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Image(systemName: "chevron.down")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.tertiary)
                            .rotationEffect(.degrees(isDailyExpensesExpanded ? 0 : -90))
                            .animation(.snappy, value: isDailyExpensesExpanded)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if isDailyExpensesExpanded {
                    Group {
                        let items = (user?.dailyExpenses ?? []).sorted { $0.date > $1.date }

                        if items.isEmpty {
                            HStack(spacing: 10) {
                                Image(systemName: "tray")
                                    .foregroundStyle(.secondary)
                                Text("Пока нет трат. Нажми «Добавить трату» выше.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                            .padding(.top, 2)
                        } else {
                            VStack(spacing: 6) {
                                ForEach(items) { item in
                                    DailyExpenseRow(item: item)
                                }
                            }
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private var fixedExpensesBlock: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text("Фиксированные расходы")
                    .font(.headline)

                NavigationLink {
                    FixedExpensesView(user: user)
                } label: {
                    FixedExpensesManageRow(
                        title: "Редактировать список",
                        subtitle: (user?.fixedExpenses ?? []).isEmpty
                        ? "Добавь аренду, подписки и т.д."
                        : "\((user?.fixedExpenses ?? []).count) шт • \(formatCurrency(fixedExpensesTotal))",
                        systemImage: "slider.horizontal.3",
                        tint: .orange
                    )
                }
                .buttonStyle(.plain)

                let items = (user?.fixedExpenses ?? []).sorted { $0.createdAt > $1.createdAt }

                if items.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "tray")
                            .foregroundStyle(.secondary)
                        Text("Пока нет фиксированных трат")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.top, 2)
                } else {
                    VStack(spacing: 6) {
                        ForEach(items) { item in
                            FixedExpenseRow(item: item)
                        }
                    }
                }
            }
        }
    }

    // MARK: - SwiftData helpers

    private func ensureDefaultUser() {
        guard users.isEmpty else { return }
        let u = User()
        modelContext.insert(u)
        try? modelContext.save()
    }

    // MARK: - Helpers

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: Date()).capitalized
    }

    private func parseDecimal(_ text: String) -> Decimal {
        let digits = text.filter { $0.isNumber }
        return Decimal(string: digits) ?? 0
    }

    private func formatCurrency(_ value: Decimal) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencySymbol = "₽"
        nf.maximumFractionDigits = 0
        nf.minimumFractionDigits = 0
        return nf.string(from: value as NSDecimalNumber) ?? "0 ₽"
    }
}
