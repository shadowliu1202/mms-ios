import Factory
import Foundation
import shared

@Observable
class WithdrawalModel: EventPublisher<WithdrawalModel.Event> {
    enum Event {
        case addAccountSuccess, addAccountFailure, addAccountForbidden
    }

    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler
    @ObservationIgnored @Injected(\.withdrawalAdapter) private var withdrawalAdapter
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter

    var withdrawalLobby: WithdrawalDto.Lobby?
    var banks: [Bank]?

    func initialize() {
        asyncScheduler.create { [unowned self] in
            do {
                withdrawalLobby = try await withdrawalAdapter.getLobbyData()
            } catch {
                publisher = .error(error)
            }
        }
        asyncScheduler.create { [unowned self] in
            do {
                banks = try await portalAdapter.getPlatformInfo().banks
            } catch {
                publisher = .error(error)
            }
        }
    }

    func addAccount(account: BankAccount) {
        asyncScheduler.create { [unowned self] in
            do {
                try await withdrawalAdapter.addBankCard(account: account)
                publisher = .event(.addAccountSuccess)
                withdrawalLobby = try await withdrawalAdapter.getLobbyData()
            } catch let nsError as NSError {
                switch nsError.kotlinException {
                case _ as BankCardAddException.AccountForbiddenException:
                    publisher = .event(.addAccountForbidden)

                default:
                    publisher = .event(.addAccountFailure)
                }
            } catch {
                publisher = .event(.addAccountFailure)
            }
        }
    }
}
