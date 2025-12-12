import Combine
import Factory
import shared
import SwiftUI

@MainActor
@Observable
final class MmsViewModel: EventPublisher<MmsViewModel.Event> {
    enum Event {
        case restrictedArea, maintenance(Duration), cdnError, normal
    }

    @ObservationIgnored @Injected(\.uiConfiguration) private var uiConfiguration
    @ObservationIgnored @Injected(\.userDefaults) private var userDefaults
    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter
    @ObservationIgnored @Injected(\.portalAdapter) private var portalAdapter
    @ObservationIgnored @Injected(\.playerAdapter) private var playerAdapter
    @ObservationIgnored @Injected(\.asyncImageCookieManager) private var asyncImageCookieManager
    @ObservationIgnored @Injected(\.contextConfiguration) var contextConfiguration
    @ObservationIgnored @Injected(\.asyncScheduler) var asyncScheduler

    var playerIdentity: PlayerIdentity = .Guest()
    var isLoggedIn: Bool {
        playerIdentity is PlayerIdentity.Member
    }

    var isAgreementAccepted = true
    var balance: AccountCurrency? = nil

    @ObservationIgnored @AppStorage("forceChinese") private(set) var isForceChinese: Bool = false
    private var cancellables = Set<AnyCancellable>()

    private let refresher = CurrentValueSubject<Void, Never>(())

    override init() {
        super.init()
        refresher.flatMap { [unowned self] _ in
            loginStateAdapter.observeLogin()
        }
        .sink { [unowned self] identity in
            playerIdentity = identity

            switch onEnum(of: identity) {
            case .guest:
                balance = nil
            case let .member(it):
                isAgreementAccepted = it.session.isConfirmTerm
                updateBalance()
            }
        }
        .store(in: &cancellables)
    }

    var isAutoUpdateEnabled: Bool {
        uiConfiguration.enableAutoUpdate
    }

    func updateLoginState() {
        refresher.send(())
    }

    func updateBalance() {
        asyncScheduler.create { [unowned self] in
            do {
                balance = try await playerAdapter.getBalance().balance
            } catch {
                publisher = .error(error)
            }
        }
    }

    func logout() {
        asyncScheduler.create { @MainActor [unowned self] in
            do {
                asyncImageCookieManager.clearCookies()
                try await loginStateAdapter.logout()
            } catch {
                print("\(error)")
            }
        }
    }

    func toggleForceChinese() {
        isForceChinese = !isForceChinese
    }
}
