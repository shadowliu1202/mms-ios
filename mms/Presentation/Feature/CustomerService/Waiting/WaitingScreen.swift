import Lottie
import shared
import SwiftUI

extension View {
    func waitingDestination() -> some View {
        navigationDestination(for: WaitingScreen.Destination.self) { destination in
            WaitingScreen(answers: destination.answers)
        }
    }
}

struct WaitingScreen: View {
    struct Destination: Hashable {
        var answers: CustomerServiceDTO.CSSurveyAnswers? = nil
    }

    let answers: CustomerServiceDTO.CSSurveyAnswers?

    @Environment(\.navigator) var navigator
    @Environment(\.handleError) var handleError
    @Environment(\.closeCs) var closeCs

    @State var model = WaitingModel()

    @State var stopConnectionDialog: Bool = false
    @State var serviceOcupiedDialog: Bool = false

    var body: some View {
        let queueNumber =
            if case let .connecting(it) = onEnum(of: model.status), let waitInLine = it.waitInLine?.intValue { waitInLine } else { 0 }
        WaitingView(
            queueNumber: queueNumber,
            onCloseCs: { stopConnectionDialog = true }
        )
        .onConsume(model, handleError) { event in
            switch event {
            case .csOccupied:
                serviceOcupiedDialog = true
            }
        }
        .task { await model.initialize(by: answers) }
        .onChange(of: model.status) {
            if model.status is Connection.StatusConnected {
                navigator.append(ChatRoomScreen.Destination())
            }
        }
        .mmsDialog(
            isPresented: stopConnectionDialog,
            title: "customerservice_stop_call_title",
            content: "customerservice_stop_call_content",
            leftAction: .init(
                text: "common_stop",
                onTrigger: {
                    stopConnectionDialog = false
                    model.stop()
                }
            ),
            rightAction: .init(text: "common_continue", onTrigger: { stopConnectionDialog = false })
        )
        .mmsDialog(
            isPresented: serviceOcupiedDialog,
            title: "customerservice_leave_a_message_title",
            content: "customerservice_leave_a_message_content",
            leftAction: .init(
                text: "common_skip",
                onTrigger: {
                    serviceOcupiedDialog = false
                    closeCs()
                }
            ),
            rightAction: .init(
                text: "customerservice_leave_a_message_confirm",
                onTrigger: {
                    serviceOcupiedDialog = false
                    navigator.append(OfflineSurveyScreen.Destination())
                }
            )
        )
        .overlayLoadingCover(isVisible: model.isProcessing)
    }
}

struct WaitingView: View {
    let queueNumber: Int
    let onCloseCs: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 30)
                Text("customerservice_chat_room_connecting_title")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.textPrimary)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 12)

                Text("customerservice_chat_room_your_queue_number \(queueNumber.description)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 30)
                LottieView(animation: .named("cs_connection"))
                    .looping()
                    .resizable()
                    .scaledToFill()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top) {
            HStack {
                Button(action: { onCloseCs() }) {
                    Image(.close)
                }
                Spacer()
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(.themeColor(for: .topBarBackground))
        }
    }
}

#Preview {
    WaitingView(
        queueNumber: 5,
        onCloseCs: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
