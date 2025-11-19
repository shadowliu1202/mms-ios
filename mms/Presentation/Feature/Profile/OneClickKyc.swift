import Factory
import shared
import SwiftUI

extension View {
    func oneClickKycEntry() -> some View {
        modifier(OneClickKycModifier())
    }
}

private struct OneClickKycModifier: ViewModifier {
    @State private var isOneClickKycShow = false
    @Environment(\.enterProfile) private var enterProfile
    @Environment(MmsViewModel.self) private var mmsViewModel

    func body(content: Content) -> some View {
        content
            .onEnterKyc { isMerchantKycQualified in
                if isMerchantKycQualified {
                    isOneClickKycShow = true
                } else {
                    enterProfile(.init(enterSubpage: .kyc))
                }
            }
            .adaptiveSheet(isPresented: $isOneClickKycShow) {
                OneClickKycView(
                    onCancel: {
                        enterProfile(.init(enterSubpage: .kyc))
                        isOneClickKycShow = false
                    },
                    onVerified: {
                        isOneClickKycShow = false
                    }
                )
                .interactiveDismissDisabled()
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(24)
            }
    }
}

@Observable
class OneClickKyc: EventPublisher<OneClickKyc.Event> {
    enum Event {
        case success
    }

    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter

    var kycInfo: MerchantKyc? = nil

    func initialize() async {
        do {
            kycInfo = try await profileAdapter.getMerchantKycInfo()
        } catch {
            publisher = .error(error)
        }
    }

    func verify() {
        Task {
            do {
                try await profileAdapter.syncMerchantKyc()
                publisher = .event(.success)
            } catch {
                publisher = .error(error)
            }
        }
    }
}

private struct OneClickKycView: View {
    @State private var oneClickKyc = OneClickKyc()

    @Environment(\.handleError) var handleError

    let onCancel: () -> Void
    let onVerified: () -> Void

    var body: some View {
        OneClickKycContent(
            kycInfo: oneClickKyc.kycInfo,
            onConfirm: { oneClickKyc.verify() },
            onCancel: { onCancel() }
        )
        .task { await oneClickKyc.initialize() }
        .onConsume(oneClickKyc, handleError) { event in
            switch event {
            case .success:
                onVerified()
            }
        }
    }
}

private struct OneClickKycContent: View {
    let kycInfo: MerchantKyc?

    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Image(.warning)
                    Spacer().frame(height: 16)
                    Text("common_kindly_remind")
                        .themeFont(.title2)
                        .bold()
                    Spacer().frame(height: 8)
                }
                .padding(.horizontal, 32)

                LoadingContainer(kycInfo) { kycInfo in
                    VStack(alignment: .leading, spacing: 0) {
                        Text("kyc_form_existing_account_notice_content")
                            .foregroundStyle(.themeColor(for: .textSecondary))
                        Spacer().frame(height: 8)
                        item("kyc_form_existing_account_notice_name", value: kycInfo.name)

                        Spacer().frame(height: 8)
                        item("kyc_form_existing_account_notice_birthday", value: kycInfo.birthday.description())

                        Spacer().frame(height: 8)
                        item("common_mobile", value: kycInfo.mobile)

                        Spacer().frame(height: 8)
                        item("common_email", value: kycInfo.email)

                        Spacer().frame(height: 16)
                        Divider()
                        Spacer().frame(height: 16)
                        Text("kyc_form_processing_content_3")
                        Spacer().frame(height: 16)
                        Text("kyc_form_processing_content_4")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 32)
                }
                Spacer().frame(height: 24)
                Divider()
                Spacer().frame(height: 24)

                HStack(spacing: 8) {
                    Button { onCancel() }
                        label: {
                            Text("common_cancel")
                                .themeFont(.title3)
                                .bold()
                                .padding(12)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(CancelButton())

                    Button { onConfirm() }
                        label: {
                            Text("common_confirm")
                                .themeFont(.title3)
                                .bold()
                                .padding(12)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.gradient())
                }
                .padding(.horizontal, 32)
            }
            .padding(.vertical, 32)
        }
        .themeFont(.body)
        .foregroundStyle(.themeColor(for: .textPrimary))
    }

    @ViewBuilder
    func item(_ title: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .foregroundStyle(.themeColor(for: .textSecondary))
            Text(value)
                .bold()
        }
    }
}

private struct CancelButton: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled: Bool

    var cornerRadius: CGFloat = 16

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundStyle(.themeColor(for: .textPrimary))
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.white)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(.themeColor(for: .border), lineWidth: 1)
                    }
                    .opacity(isEnabled ? 1.0 : 0.5)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

#Preview {
    OneClickKycContent(
        kycInfo: .init(
            birthday: .init(year: 2025, month: .december, dayOfMonth: 1),
            email: "email@example.com",
            mobile: "123456789",
            name: "Name"
        ),
        onConfirm: {},
        onCancel: {}
    )
    .environment(\.theme, .default)
}

#Preview {
    OneClickKycContent(
        kycInfo: nil,
        onConfirm: {},
        onCancel: {}
    )
    .environment(\.theme, .default)
}
