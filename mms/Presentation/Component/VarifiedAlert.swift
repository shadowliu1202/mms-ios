import SwiftUI

struct ErrorAlert: View {
    private let localizedString: LocalizedStringKey

    init(_ localizedString: LocalizedStringKey) {
        self.localizedString = localizedString
    }

    var body: some View {
        Text(localizedString)
            .font(.system(size: 14))
            .foregroundStyle(.greyScaleWhite)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .padding(.horizontal, 15)
            .background(.alert)
            .cornerRadius(8)
    }
}

#Preview {
    ErrorAlert("common_invalid")
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
}
