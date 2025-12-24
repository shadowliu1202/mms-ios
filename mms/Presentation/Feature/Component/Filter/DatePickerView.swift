import SwiftUI

extension FilterDatePickerView {
    struct DatePickerView: View {
        @Namespace private var animation
        @Environment(\.calendar) private var calendar
        
        @Binding var startDate: Date
        @Binding var endDate: Date

        @State var displayYear: Int = Calendar.current.component(.year, from: .init())
        @State var displayMonth: Int = Calendar.current.component(.month, from: .init())
        @State private var direction: TopScrollDirection = .next

        var body: some View {
            VStack {
                yearMonthController()

                LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 0), count: 7)) {
                    let weekdays = calendar.veryShortStandaloneWeekdaySymbols
                    ForEach(weekdays.indices, id: \.self) { index in
                        Text(verbatim: weekdays[index])
                            .themeFont(.callout)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                    }

                    let allDates = getDisplayDates(year: displayYear, month: displayMonth)
                    ForEach(allDates, id: \.self) {
                        dateItem($0)
                    }
                }
            }
            .foregroundStyle(.themeColor(for: .onPrimary))
            .onChange(of: startDate) {
                let year = calendar.component(.year, from: startDate)
                let month = calendar.component(.month, from: startDate)

                if year != displayYear { displayYear = year }
                if month != displayMonth { displayMonth = month }
            }
        }

        @ViewBuilder
        private func yearMonthController() -> some View {
            HStack {
                Button { updateYearMonth(to: .previous) } label: {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
                .buttonStyle(DirectionStyle())
                .disabled(!isPreviousMonthEnable())

                (Text(calendar.standaloneMonthSymbols[displayMonth - 1]) + Text(" \(displayYear.description)"))
                    .themeFont(.body)
                    .bold()
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
                    .id(displayYear.description + displayMonth.description)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: direction.insertionEdge).combined(with: .opacity),
                            removal: .move(edge: direction.removalEdge).combined(with: .opacity)
                        )
                    )
                    .clipped()

                Button { updateYearMonth(to: .next) } label: {
                    Image(systemName: "chevron.right")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
                .buttonStyle(DirectionStyle())
                .disabled(!isNextMonthEnable())
            }
            .padding(.vertical, 24)
        }

        @ViewBuilder
        private func dateItem(_ date: Date) -> some View {
            Button { onTapDate(date) } label: {
                Text(calendar.component(.day, from: date).description)
                    .themeFont(.body)
                    .bold()
            }
            .buttonStyle(
                DateStyle(
                    calendar: calendar,
                    displayMonth: displayMonth,
                    currentDate: date,
                    startDate: startDate,
                    endDate: endDate
                )
            )
        }

        private func updateYearMonth(to dir: TopScrollDirection) {
            guard let currentDate = calendar.date(from: .init(year: displayYear, month: displayMonth, day: 1)) else { return }
            direction = dir

            let offset = switch dir {
            case .next:
                1
            case .previous:
                -1
            }
            if let nextDate = calendar.date(byAdding: .month, value: offset, to: currentDate) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    displayYear = calendar.component(.year, from: nextDate)
                    displayMonth = calendar.component(.month, from: nextDate)
                }
            }
        }

        private func isPreviousMonthEnable() -> Bool {
            guard let yearRange = calendar.maximumRange(of: .year),
                  let monthRange = calendar.maximumRange(of: .month) else { return false }

            return displayMonth > monthRange.lowerBound || displayYear > yearRange.lowerBound
        }

        private func isNextMonthEnable() -> Bool {
            guard let yearRange = calendar.maximumRange(of: .year),
                  let monthRange = calendar.maximumRange(of: .month) else { return false }

            return displayMonth < monthRange.last! || displayYear < yearRange.last!
        }

        private func getDisplayDates(year: Int, month: Int) -> [Date] {
            let firstDateOfMonth = calendar.date(from: .init(year: year, month: month, day: 1))!

            let firstDayWeekday = calendar.component(.weekday, from: firstDateOfMonth)
            let leadingDays = (firstDayWeekday - calendar.firstWeekday + 7) % 7

            let currentMonthTotalDays = calendar.range(of: .day, in: .month, for: firstDateOfMonth)!.count

            let remainder = (leadingDays + currentMonthTotalDays) % 7
            let trailingDays = remainder == 0 ? 0 : 7 - remainder

            let totalDisplayDays = leadingDays + currentMonthTotalDays + trailingDays

            let startingDate = calendar.date(byAdding: .day, value: -leadingDays, to: firstDateOfMonth)!
            return (0 ..< totalDisplayDays).compactMap { offset in
                calendar.date(byAdding: .day, value: offset, to: startingDate)
            }
        }

        private func onTapDate(_ date: Date) {
            startDate = date
            endDate = calendar.date(byAdding: .day, value: 1, to: date)!
        }
    }
}

private struct DateStyle: ButtonStyle {
    let calendar: Calendar
    let displayMonth: Int
    let currentDate: Date
    let startDate: Date
    let endDate: Date

    func makeBody(configuration: Self.Configuration) -> some View {
        let isSelected = (startDate ..< endDate).contains(currentDate)
        configuration.label
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .opacity(calendar.component(.month, from: currentDate) == displayMonth || isSelected ? 1 : 0.5)
            .foregroundStyle(.themeColor(for: isSelected ? .primary : .onPrimary))
            .background {
                if isSelected {
                    let isFirstDay = calendar.isDate(currentDate, inSameDayAs: startDate)
                    let isLastDay = calendar.isDate(currentDate, inSameDayAs: calendar.date(byAdding: .second, value: -1, to: endDate)!)

                    let leadingRadius: CGFloat = isFirstDay ? 20 : 0
                    let trailingRadius: CGFloat = isLastDay ? 20 : 0
                    UnevenRoundedRectangle(
                        topLeadingRadius: leadingRadius,
                        bottomLeadingRadius: leadingRadius,
                        bottomTrailingRadius: trailingRadius,
                        topTrailingRadius: trailingRadius
                    )
                }
            }
    }
}

#Preview {
    PreviewDatePickerView()
        .environment(\.theme, .default)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
}

private struct PreviewDatePickerView: View {
    @State var startDate: Date
    @State var endDate: Date
    
    init() {
        self.startDate = FilterDatePickerType.date.startDefault(by: .current)
        self.endDate = FilterDatePickerType.date.endDefault(by: .current)
    }

    var body: some View {
        FilterDatePickerView.DatePickerView(
            startDate: $startDate,
            endDate: $endDate
        )
    }
}
