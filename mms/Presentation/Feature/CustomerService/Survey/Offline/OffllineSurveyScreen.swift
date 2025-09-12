import SwiftUI

extension View {
    func offlineSurveyDestination() -> some View {
        navigationDestination(for: OfflineSurveyScreen.Destination.self) { _ in
            OfflineSurveyScreen()
        }
    }
}

struct OfflineSurveyScreen: View {
    struct Destination: Hashable {}

    @Environment(\.closeCs) var onCloseCs
    @Environment(\.handleError) var handleError
    @State private var model = OfflineSurveyModel()

    var body: some View {
        @Bindable var model = model
        OfflineSurveyView(
            email: $model.email ?? "",
            emailVerification: model.emailVerification,
            content: $model.message ?? "",
            isLogin: model.isLogin,
            isSubmitEnabled: model.isSubmitEnabled,
            onSubmit: { model.submit() },
            onCloseCs: { onCloseCs() }
        )
        .onConsume(model, handleError){ event in
            switch event {
            case .submitSuccess:
                onCloseCs()
            }
        }
    }
}

private struct OfflineSurveyView: View {
    @Binding var email: String
    let emailVerification: OfflineSurveyModel.EmailVerification?
    @Binding var content: String

    let isLogin: Bool
    let isSubmitEnabled: Bool
    let onSubmit: () -> Void
    let onCloseCs: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 32)
                Text("customerservice_offline_survey_title")
                    .font(.system(size: 24, weight: .bold))
                Spacer().frame(height: 32)

                if !isLogin {
                    MmsTextField(value: $email, label: "common_email", error: emailVerification?.localize())
                    Spacer().frame(height: 12)
                }
                
                TextField(
                    "customerservice_offline_survey_hint",
                    text: $content,
                    axis: .vertical
                )
                .textFieldStyle(.plain)
                .multilineTextAlignment(.leading)
                .lineLimit(5, reservesSpace: true)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(.inputDefault))

                Spacer().frame(height: 40)

                Button(action: { onSubmit() }) {
                    Text("common_done")
                        .padding(10)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.fill)
                .disabled(!isSubmitEnabled)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
        }
        .background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top) {
            ZStack {
                HStack {
                    Spacer()
                    Button(action: { onCloseCs() }) {
                        Text("common_skip")
                    }
                }

                Image(.navigationIcon)
                    .frame(height: 16)
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(.themeColor(for: .topBarBackground))
        }
    }
}

private extension OfflineSurveyModel.EmailVerification {
    func localize() -> LocalizedStringKey {
        switch self {
        case .errorFormat:
            "common_error_email_format"
        case .isEmpty:
            "common_field_must_fill"
        case .valid:
            ""
        }
    }
}

#Preview {
    OfflineSurveyView(
        email: .constant(""),
        emailVerification: nil,
        content: .constant(""),
        isLogin: false,
        isSubmitEnabled: false,
        onSubmit: {},
        onCloseCs: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}

#Preview {
    OfflineSurveyView(
        email: .constant(""),
        emailVerification: nil,
        content: .constant(""),
        isLogin: true,
        isSubmitEnabled: false,
        onSubmit: {},
        onCloseCs: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
