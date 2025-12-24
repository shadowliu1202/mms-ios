import Factory
import shared
import SwiftUI

extension View {
    func depositRequestDestination() -> some View {
        navigationDestination(for: DepositRequestView.Destination.self) { destination in
            DepositRequestView(method: destination.method)
        }
    }
}

private enum ValueVerification {
    case required, invalid, valid
}

private extension AmountRange {
    private var minDecimal: Decimal {
        .init(string: min.bigAmount.toPlainString())!
    }

    private var maxDecimal: Decimal {
        .init(string: max.bigAmount.toPlainString())!
    }

    func verify(_ value: Decimal?, _ hasEdited: Bool) -> ValueVerification? {
        if value == nil {
            hasEdited ? .required : nil
        } else if minDecimal > value! || value! > maxDecimal {
            .invalid
        } else {
            .valid
        }
    }
}

struct DepositRequestView: View {
    struct Destination: Hashable {
        let method: DepositMethod
    }

    @Injected(\.networkConfig) var networkConfig

    @Environment(MmsViewModel.self) var vm
    @Environment(\.dismiss) var dismiss
    @Environment(\.handleError) var handleError
    @Environment(\.navigator) var navigator

    @State var model = DepositRequestModel()
    @State var isLimitExceeded: Bool = false
    @State var paymentInfo: PaymentInfo?

    let method: DepositMethod

    var body: some View {
        DepositRequestContent(
            isFirstDeposit: (vm.playerIdentity as? PlayerIdentity.Member)?.profile.isFirstDepositDone,
            method: method,
            onSubmit: { model.request(method: method, amount: $0) },
            onBack: { dismiss() }
        )
        .alert("common_kindly_remind", isPresented: Binding(get: { paymentInfo != nil }, set: { _ in paymentInfo = nil })) {
            Button("common_confirm") {
                navigator.append(ThirdPartyWebView.Destination(url: .init(string: networkConfig.host + paymentInfo!.gatewayPath)!))
            }
        } message: {
            Text("deposit_outwebsite")
        }
        .alert("common_kindly_remind", isPresented: $isLimitExceeded) {
            Button("common_confirm") { navigator.popBack() }
        } message: {
            Text("deposit_over_rate_limit")
        }
        .onConsume(model, handleError) { event in
            switch event {
            case let .success(info):
                paymentInfo = info
            case .exceededLimit:
                isLimitExceeded = true
            }
        }
    }
}

private struct DepositRequestContent: View {
    @FocusState private var isFocused: Bool
    @State private var hasEdited: Bool = false
    @State private var value: Decimal? = nil
    @State private var verification: ValueVerification? = nil

    let isFirstDeposit: Bool?
    let method: DepositMethod
    let onSubmit: (Decimal) -> Void
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 24)
                Text("deposit_request_title")
                    .multilineTextAlignment(.center)
                    .themeFont(.title2)
                    .bold()
                Spacer().frame(height: 32)
                HStack {
                    Text("deposit_channel")
                        .themeFont(.callout)
                        .foregroundStyle(.themeColor(for: .textSecondary))
                    Spacer()
                    Image(method.onlineBankImage)
                    Text(method.name)
                        .themeFont(.callout)
                        .bold()
                        .foregroundStyle(.themeColor(for: .textPrimary))
                }
                .padding(.vertical, 12)
                .overlay {
                    VStack {
                        Divider()
                        Spacer()
                        Divider()
                    }
                }

                Spacer().frame(height: 16)
                Text("deposit_amount_limit")
                    .multilineTextAlignment(.center)
                    .themeFont(.body)
                    .foregroundStyle(.themeColor(for: .textPrimary))

                Spacer().frame(height: 8)
                Text(
                    "\(method.amountLimit.min.formatString()) - \(method.amountLimit.max.formatString()) \(method.amountLimit.min.simpleName)"
                )
                .themeFont(.body)
                .bold()
                .foregroundStyle(.themeColor(for: .textPrimary))

                if let isFirstDeposit, isFirstDeposit {
                    Spacer().frame(height: 16)
                    Text("deposit_first_min_limit \(method.firstDepositMinAmount.formatString())")
                        .multilineTextAlignment(.center)
                        .themeFont(.body)
                        .foregroundStyle(.themeColor(for: .textPrimary))
                }

                Spacer().frame(height: 32)

                AmountTextField(value: $value)
                    .focused($isFocused)
                    .onChange(of: value) {
                        hasEdited = true
                        verification = method.amountLimit.verify(value, hasEdited)
                    }
                    .textFieldPopover(
                        shouldDisplayHint: verification != .valid && verification != nil,
                        textContent: value?.description,
                        backgroundColor: .themeColor(for: .statusFailed),
                        hintContent: {
                            Group {
                                switch verification {
                                case .required:
                                    Text("common_required")
                                case .invalid:
                                    Text("deposit_outlimit")
                                case .valid, nil:
                                    EmptyView()
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .foregroundStyle(.themeColor(for: .onStatusFailed))
                        }
                    )

                if !method.suggestedAmount.isEmpty {
                    Spacer().frame(height: 16)

                    Grid {
                        let itemsPerRow = 2
                        let rows = ceil(Double(method.suggestedAmount.count) / Double(itemsPerRow))
                        ForEach(0 ..< Int(rows), id: \.self) { row in
                            GridRow {
                                ForEach(0 ..< itemsPerRow, id: \.self) { index in
                                    if method.suggestedAmount.count > row * itemsPerRow + index {
                                        suggestedAmountButton(method.suggestedAmount[row * itemsPerRow + index])
                                    } else {
                                        Spacer().frame(maxWidth: .infinity)
                                    }
                                }
                            }
                        }
                    }
                }

                Spacer().frame(height: 32)

                Button {
                    onSubmit(value!)
                }
                label: {
                    Text("common_continue")
                        .themeFont(.title3)
                        .bold()
                        .padding(12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.gradient())
                .disabled(!isSubmitEnabled())

                Spacer().frame(height: 32)
            }
            .padding(.horizontal, 32)
        }
        .mmsTopBar(leadingView: { NavigationButton.back(onBack) })
    }

    private func isSubmitEnabled() -> Bool {
        verification == .valid && !isFocused
    }

    private func suggestedAmountButton(_ amount: CurrencyUnit) -> some View {
        Button {
            value = .init(string: amount.bigAmount.toPlainString())
            isFocused = false
        } label: {
            Text(amount.formatString())
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.outlinedShadow())
    }
}

#Preview {
    DepositRequestContent(
        isFirstDeposit: true,
        method: .init(
            id: "1",
            name: "name",
            amountLimit: .init(
                min: FiatFactory.shared.create(supportLocale: Philippines(), amount: "50"),
                max: FiatFactory.shared.create(supportLocale: Philippines(), amount: "5000")
            ),
            firstDepositMinAmount: .zero,
            suggestedAmount: ["50", "100", "200", "500", "1000"].map { item in
                FiatFactory.shared.create(supportLocale: Philippines(), amount: item)
            },
            sort: 0
        ),
        onSubmit: { _ in },
        onBack: {}
    )
    .environment(\.theme, .default)
}
