import SwiftUI

protocol FilterableItem: Hashable, CaseIterable {
    var labelKey: LocalizedStringKey { get }
    var iconResource: ImageResource { get }
}

struct MultiSelectFilterGroup<T: FilterableItem>: View {
    @Binding var selectedItems: [T]
    let items: [T]

    init(selectedItems: Binding<[T]>, items: [T] = Array(T.allCases)) {
        _selectedItems = selectedItems
        self.items = items
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.self) { item in
                HStack(spacing: 4) {
                    Image(item.iconResource)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 16, height: 16)

                    Text(item.labelKey)
                        .themeFont(.callout)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(selectedItems.contains(item) ? .CheckBox.borderedChecked : .CheckBox.borderedUnchecked)
                        .contentTransition(.symbolEffect(.replace))
                }
                .foregroundStyle(.themeColor(for: .onPrimary))
                .padding(.leading, 24)
                .padding(.trailing, 16)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
                .onTapGesture {
                    toggleSelection(for: item)
                }
            }
            Spacer().frame(height: 8)
        }
    }

    private func toggleSelection(for item: T) {
        if let index = selectedItems.firstIndex(of: item) {
            selectedItems.remove(at: index)
        } else {
            selectedItems.append(item)
        }
    }
}
