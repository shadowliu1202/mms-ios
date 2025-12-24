import SwiftUI

extension FilterDatePickerView {
    struct MonthPicker: View {
        @Environment(\.configuration) var config
        @Environment(\.calendar) private var calendar
        
        @Binding var startDate: Date
        @Binding var endDate: Date

        @State var displayYear: Int = Calendar.current.component(.year, from: .init())
        @State private var direction: TopScrollDirection = .next

        var body: some View {
            VStack {
                yearController()

                LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 3)) {
                    ForEach(1 ... 12, id: \.self) { value in
                        monthItem(value: value)
                    }
                }
            }
            .onChange(of: startDate) {
                let year = calendar.component(.year, from: startDate)
                if year != displayYear { displayYear = year }
            }
        }

        @ViewBuilder
        private func yearController() -> some View {
            HStack {
                Button { updateYear(to: .previous) } label: {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
                .buttonStyle(DirectionStyle())
                .disabled(!isPreviousYearEnabled())

                Text(displayYear.description)
                    .themeFont(.body)
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
                    .id(displayYear)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: direction.insertionEdge).combined(with: .opacity),
                            removal: .move(edge: direction.removalEdge).combined(with: .opacity)
                        )
                    )
                    .clipped()

                Button { updateYear(to: .next) } label: {
                    Image(systemName: "chevron.right")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
                .buttonStyle(DirectionStyle())
                .disabled(!isNextYearEnabled())
            }
            .padding(.vertical, 24)
            .foregroundStyle(.themeColor(for: .onPrimary))
        }

        @ViewBuilder
        private func monthItem(value: Int) -> some View {
            let isSelected = calendar.component(.year, from: startDate) == displayYear &&
                calendar.component(.month, from: startDate) == value
            Button { updateSelection(year: displayYear, month: value) } label: {
                VStack {
                    Text(String(format: "%02d", value))
                        .themeFont(.title3)
                        .bold()
                    Text(calendar.standaloneMonthSymbols[value - 1])
                        .themeFont(.callout)
                }
            }
            .buttonStyle(MonthItemStyle(isSelected: isSelected))
        }

        private func updateSelection(year: Int, month: Int) {
            startDate = calendar.date(from: .init(year: year, month: month, day: 1))!
            endDate = calendar.date(byAdding: .month, value: 1, to: startDate)!
        }

        private func updateYear(to dir: TopScrollDirection) {
            guard let currentDate = calendar.date(from: .init(year: displayYear, month: 1, day: 1)) else { return }
            direction = dir
            let offset = (dir == .next) ? 1 : -1

            if let nextDate = calendar.date(byAdding: .year, value: offset, to: currentDate) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    displayYear = calendar.component(.year, from: nextDate)
                }
            }
        }

        private func isPreviousYearEnabled() -> Bool {
            guard let range = calendar.maximumRange(of: .year) else { return false }
            return displayYear > range.lowerBound
        }

        private func isNextYearEnabled() -> Bool {
            guard let range = calendar.maximumRange(of: .year) else { return false }
            return displayYear < range.last!
        }
    }
}

private struct MonthItemStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundStyle(.themeColor(for: isSelected ? .primary : .onPrimary))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.5 : 1.0)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 28)
                        .foregroundStyle(.themeColor(for: .onPrimary))
                }
            }
    }
}

#Preview {
    PreviewMonthPickerView()
        .environment(\.theme, .default)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
}

private struct PreviewMonthPickerView: View {
    @State var startDate: Date
    @State var endDate: Date
    
    init() {
        self.startDate = FilterDatePickerType.month.startDefault(by: .current)
        self.endDate = FilterDatePickerType.month.endDefault(by: .current)
    }

    var body: some View {
        FilterDatePickerView.MonthPicker(
            startDate: $startDate,
            endDate: $endDate
        )
    }
}
