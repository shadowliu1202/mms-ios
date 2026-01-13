import shared
import SwiftUI

extension View {
    func addAccountSheet(
        isPresented: Binding<Bool>,
        banks: [Bank],
        withdrawalName: String,
        onSubmit: @escaping (BankAccount) -> Void
    ) -> some View {
        sheet(isPresented: isPresented) {
            NavigationStack {
                WithdrawalAddAccountView(
                    banks: banks,
                    withdrawalName: withdrawalName,
                    onSubmit: onSubmit,
                    onClose: { isPresented.wrappedValue = false }
                )
            }
            .presentationDetents([.fraction(0.7)])
            .background(.themeColor(for: .background))
        }
    }
}

private struct WithdrawalAddAccountView: View {
    let banks: [Bank]
    let withdrawalName: String

    @State private var isSelectingBank: Bool = false
    @State private var bank: Bank? = nil
    @State private var accountNumber: String?
    let onSubmit: (BankAccount) -> Void
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            if isSelectingBank {
                BankListView(
                    banks: banks,
                    onSelected: {
                        bank = $0
                        isSelectingBank = false
                    },
                    onPopBack: { isSelectingBank = false }
                )
            } else {
                VStack(spacing: 16) {
                    Image(.Segment.add)

                    Text("withdrawal_add_account")
                        .themeFont(.title2)
                        .bold()

                    TextField("", text: Binding(get: { maskStringEnd(withdrawalName) }, set: { _ in }))
                        .textContentType(.givenName)
                        .textFieldStyle(
                            OutlinedTextFieldStyle(
                                title: "common_withdrawalname",
                                text: withdrawalName,
                                hasError: false,
                                trailingView: Image(.Segment.lock)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                            )
                        )
                        .disabled(true)

                    Button {
                        isSelectingBank = true
                    } label: {
                        VStack(alignment: .leading) {
                            Text("Withdrawal Bank")
                                .foregroundStyle(.themeColor(for: .textTertiary))
                                .themeFont(.caption)
                            HStack(alignment: .top) {
                                Text(bank?.displayName() ?? "")
                                    .multilineTextAlignment(.leading)
                                    .themeFont(.body)
                                    .bold()
                                Spacer()
                                Image(systemName: "chevron.up.chevron.down")
                                    .renderingMode(.template)
                            }
                            .foregroundStyle(.themeColor(for: .textPrimary))
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .frame(minHeight: 58)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.themeColor(for: .background))
                                .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 1)
                                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 0)
                        )
                    }

                    TextField("", text: $accountNumber ?? "")
                        .textContentType(.creditCardNumber)
                        .submitLabel(.done)
                        .textFieldStyle(
                            OutlinedTextFieldStyle(
                                title: "withdrawal_account_number",
                                text: accountNumber,
                                hasError: false
                            )
                        )

                    Button {
                        onSubmit(.init(bank: bank!, accountNumber: accountNumber!))
                    }
                    label: {
                        Text("withdrawal_add_account")
                            .themeFont(.title3)
                            .bold()
                            .padding(12)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.gradient())
                    .disabled(!isSubmitEnabled())
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, 32)
                .toolbar(content: {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { onClose() } label: {
                            Image(.close)
                                .renderingMode(.template)
                                .foregroundStyle(.black)
                        }
                    }
                })
            }
        }
    }

    private func maskStringEnd(_ str: String, visibleCount: Int = 2) -> String {
        guard str.count > visibleCount else { return str }
        let visible = str.prefix(visibleCount)
        let masked = String(repeating: "*", count: str.count - visibleCount)

        return visible + masked
    }

    private func isSubmitEnabled() -> Bool {
        bank != nil && accountNumber != nil && BankAccount.companion.verify(bank: bank!, accountNumber: accountNumber!)
    }
}

private struct BankListView: View {
    @State private var searchText = ""

    let banks: [Bank]
    let onSelected: (Bank) -> Void
    let onPopBack: () -> Void

    var filteredBanks: [Bank] {
        searchText.isEmpty ? banks : banks.filter { $0.displayName().localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List(filteredBanks, id: \.self) { bank in
                Text(bank.displayName())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { onSelected(bank) }
            }
            .searchable(text: $searchText, prompt: "common_bank")
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(Text("common_bank"))
            .toolbar(content: {
                ToolbarItem(placement: .topBarLeading) {
                    Button { onPopBack() } label: {
                        Image(.chevronLeft)
                            .renderingMode(.template)
                            .foregroundStyle(.black)
                    }
                }
            })
        }
    }
}

private extension Bank {
    func displayName() -> String {
        "(\(shortName)) \(name)"
    }
}

#Preview {
    Text("")
        .addAccountSheet(
            isPresented: .constant(true),
            banks: (0 ... 10).map { index in
                .init(id: index, shortName: "B \(index)", name: "Bank \(index)")
            },
            withdrawalName: "Bob Bobson",
            onSubmit: {_ in }
        )
        .environment(\.theme, .default)
}
