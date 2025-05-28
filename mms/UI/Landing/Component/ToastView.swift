import SwiftUI

struct ToastItem: Identifiable {
    enum `Type` {
        case info, error, warning, success
    }

    let id = UUID()
    let text: LocalizedStringKey
    let type: Type

    init(text: LocalizedStringKey, type: Type = .success) {
        self.text = text
        self.type = type
    }
}

struct ToastView: View {
    let item: ToastItem
    var body: some View {
        let color: Color =
            .alert
//            switch item.type {
//            case .info:
//                .information
//            case .error:
//                .alert
//            case .warning:
//                .warning
//            case .success:
//                .success
//            }

        let icon: ImageResource =
            .tips
//            switch item.type {
//            case .info:
//                .infomation
//            case .error:
//                .forbid
//            case .warning:
//                .warning
//            case .success:
//                .success
//            }

        ZStack {
            HStack {
                Image(icon)
                Text(item.text)
                    .font(.system(size: 14))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.greyScaleWhite)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                Rectangle()
                    .frame(width: 3, alignment: .leading)
                    .foregroundColor(color),
                alignment: .leading
            )
            .background(color.opacity(0.1))
        }
        .frame(maxWidth: .infinity)
        .background(Rectangle().fill(.white))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .padding(.horizontal, 16)
        .cornerRadius(6)
    }
}

#Preview {
    ToastView(item: .init(text: "test", type: .success))
}
