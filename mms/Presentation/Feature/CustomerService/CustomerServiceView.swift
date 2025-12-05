import SimpleToast
import SwiftUI

extension View {
    func bindCustomerServiceManager() -> some View {
        modifier(CustomerServiceManager())
    }
}

private struct CustomerServiceManager: ViewModifier {
    @State private var customerServiceModel = CustomerServiceModel()
    @State private var showCs: Bool = false

    func body(content: Content) -> some View {
        content
            .environment(\.isCsProcessing, customerServiceModel.hasChatRoom)
            .fullScreenCover(isPresented: $showCs) { CustomerServiceView(customerServiceModel: customerServiceModel) }
            .customerServiceFloatingButton(customerServiceModel.hasChatRoom, customerServiceModel.unreadMessageCount) { showCs = true }
            .onEnterCs { showCs = true }
    }
}

struct CustomerServiceView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var customerServiceModel: CustomerServiceModel
    @State var showServiceUnavailable: Bool = false
    @State private var toastConfig: ToastConfig?
    @State var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ProgressView()
                .preSurveyDestination()
                .waitingDestination()
                .chatDestination()
                .exitSurveyDestination()
                .offlineSurveyDestination()
        }
        .onAppear { customerServiceModel.autoRead(enable: true) }
        .onDisappear { customerServiceModel.autoRead(enable: false) }
        .onHandleError { error in handleError(error) }
//        .simpleToast(
//            item: $toastItem,
//            options: .init(
//                alignment: .bottom,
//                hideAfter: 2,
//                modifierType: .slide
//            ),
//            content: { _ in /*ToastView(item: $0)*/ }
//        )
        .environment(customerServiceModel)
        .onConsume(customerServiceModel, .init { handleError($0) }) { event in
            switch event {
            case .preSurvey:
                path.append(PreSurveyScreen.Destination())
            case .waiting:
                path.append(WaitingScreen.Destination())
            case .room:
                path.append(ChatRoomScreen.Destination())
            case .unavailable:
                path.append(WaitingScreen.Destination())
                showServiceUnavailable = true
            }
        }
        .task { await customerServiceModel.initialize() }
        .mmsDialog(
            isPresented: showServiceUnavailable,
            title: "customerservice_leave_a_message_title",
            content: "customerservice_leave_a_message_content",
            leftAction: .init(
                text: "common_skip",
                onTrigger: {
                    showServiceUnavailable = false
                    dismiss()
                }
            ),
            rightAction: .init(
                text: "customerservice_leave_a_message_confirm",
                onTrigger: {
                    showServiceUnavailable = false
                    path.append(OfflineSurveyScreen.Destination())
                }
            )
        )
        .onCloseCs { dismiss() }
        .onNavigator(
            { path.append($0) },
            { path.removeLast(path.count) },
            { path.removeLast($0) }
        )
    }

    func handleError(_ error: Error) {
//        toastItem = .init(text: "\(error.localizedDescription)", type: .error)
    }
}

#Preview {
    CustomerServiceView(customerServiceModel: .init())
}
