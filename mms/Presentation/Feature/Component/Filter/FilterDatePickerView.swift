import SwiftUI

enum FilterDatePickerType: CaseIterable {
    case last7Days
    case date
    case month

    func title() -> LocalizedStringKey {
        switch self {
        case .last7Days:
            "common_last7day"
        case .date:
            "common_day"
        case .month:
            "common_month"
        }
    }

    func validate(start: Date, end: Date, by calendar: Calendar) -> Bool {
        switch self {
        case .last7Days:
            calendar.dateComponents([.day], from: start, to: end).day! != 7
        case .date:
            calendar.dateComponents([.day], from: start, to: end).day! != 1
        case .month:
            calendar.dateComponents([.day], from: start, to: end).day! < 10
        }
    }

    func startDefault(by calendar: Calendar) -> Date {
        switch self {
        case .last7Days:
            calendar.date(
                byAdding: .day,
                value: -6,
                to: calendar.startOfDay(for: .init())
            )!

        case .date:
            calendar.startOfDay(for: .init())

        case .month:
            calendar.date(
                from: .init(
                    year: calendar.component(.year, from: .init()),
                    month: calendar.component(.month, from: .init()),
                    day: 1
                )
            )!
        }
    }

    func endDefault(by calendar: Calendar) -> Date {
        switch self {
        case .last7Days:
            return calendar.date(
                byAdding: .day,
                value: 1,
                to: calendar.startOfDay(for: .init())
            )!

        case .date:
            return calendar.date(
                byAdding: .day,
                value: 1,
                to: calendar.startOfDay(for: .init())
            )!

        case .month:
            let startDate = calendar.date(
                from: .init(
                    year: calendar.component(.year, from: .init()),
                    month: calendar.component(.month, from: .init()),
                    day: 1
                )
            )!
            return calendar.date(byAdding: .month, value: 1, to: startDate)!
        }
    }
}

struct FilterDatePickerView: View {
    @Namespace private var animation
    @Environment(\.calendar) private var calendar

    @Binding var selectedType: FilterDatePickerType
    @Binding var startDate: Date
    @Binding var endDate: Date
    var body: some View {
        VStack {
            typePicker()

            if selectedType == .month {
                MonthPicker(
                    startDate: $startDate,
                    endDate: $endDate
                )
            } else {
                DatePickerView(
                    startDate: $startDate,
                    endDate: $endDate
                )
                .onChange(of: [startDate, endDate]) {
                    if selectedType == .last7Days, selectedType.validate(start: startDate, end: endDate, by: calendar) {
                        withAnimation {
                            selectedType = .date
                        }
                    }
                }
            }
        }
        .onChange(of: selectedType) {
            if selectedType.validate(start: startDate, end: endDate, by: calendar) {
                startDate = selectedType.startDefault(by: calendar)
                endDate = selectedType.endDefault(by: calendar)
            }
        }
    }

    @ViewBuilder
    func typePicker() -> some View {
        HStack {
            ForEach(FilterDatePickerType.allCases, id: \.self) { type in
                Text(type.title())
                    .foregroundStyle(.themeColor(for: selectedType == type ? .primary : .onPrimary))
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .background {
                        if selectedType == type {
                            RoundedRectangle(cornerRadius: 16)
                                .foregroundStyle(.themeColor(for: .onPrimary))
                                .matchedGeometryEffect(id: "tabBackground", in: animation)
                        }
                    }
                    .id(type)
                    .onTapGesture {
                        withAnimation {
                            selectedType = type
                        }
                    }
            }
        }
        .themeFont(.callout)
        .bold()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.themeColor(for: .onPrimary), lineWidth: 1)
        )
    }
}

#Preview {
    PreviewFilterDatePickerView()
        .environment(\.theme, .default)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
}

private struct PreviewFilterDatePickerView: View {
    @State var type: FilterDatePickerType = .last7Days
    @State var startDate: Date
    @State var endDate: Date

    init() {
        startDate = FilterDatePickerType.last7Days.startDefault(by: .current)
        endDate = FilterDatePickerType.last7Days.endDefault(by: .current)
    }

    var body: some View {
        FilterDatePickerView(
            selectedType: $type,
            startDate: $startDate,
            endDate: $endDate
        )
    }
}
