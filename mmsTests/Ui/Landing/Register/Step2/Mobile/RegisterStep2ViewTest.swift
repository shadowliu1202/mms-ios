import Cuckoo
import Factory
import FactoryTesting
import Foundation
import shared
import SwiftUI
import Testing
import ViewInspector

@testable import mms

@Suite(.container)
class RegisterStep2ViewTest {
    let asyncSchedulerFactorySpy: AsyncSchedulerFactorySpy = .init()

    let brandConfiguration = BrandConfiguration(
        buildEnvironment: .qat,
        defaultLocale: Vietnam(),
        apiHosts: [],
        downloadHosts: [],
        webHosts: [],
        userAgent: ""
    )

    let registerAdapter = MockRegisterAdapter()
    let portalAdapter = MockPortalAdapter()

    init() {
        Container.shared.asyncScheduler.register { self.asyncSchedulerFactorySpy }
        Container.shared.brandConfiguration.register { self.brandConfiguration }
        Container.shared.registerAdapter.register { self.registerAdapter }
        Container.shared.portalAdapter.register { self.portalAdapter }
    }

    @Test("When mobile service unavailable, then show maintenance message")
    func mobileUnavailable() async throws {
        let registerStep2 = await MockRegisterStep2()

        stub(registerStep2) { stub in
            when(stub.otpStatus.get).thenReturn(.init(isMailActive: true, isSmsActive: false))
            when(stub.accountType.get).thenReturn(.mobile)
            when(stub.isProcessing.get).thenReturn(false)
            when(stub.locale.get).thenReturn(Vietnam())
            when(stub.initialize()).thenDoNothing()
        }

        let sut = await TestWrapperView(wrapped: RegisterStep2View(viewModel: registerStep2))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try #require(
                        view.find(viewWithTag: "tabView")
                            .find(viewWithTag: "mobile")
                            .find(text: "register_step2_sms_inactive")
                            .isHidden() == false
                    )
                }
        }
    }

    @Test("When mobile service available, then hide maintenance message")
    func mobileAvailable() async throws {
        let registerStep2 = await MockRegisterStep2()

        stub(registerStep2) { stub in
            when(stub.otpStatus.get).thenReturn(.init(isMailActive: true, isSmsActive: true))
            when(stub.accountType.get).thenReturn(.mobile)
            when(stub.isProcessing.get).thenReturn(false)
            when(stub.locale.get).thenReturn(Vietnam())
            when(stub.initialize()).thenDoNothing()
        }

        let sut = await TestWrapperView(wrapped: RegisterStep2View(viewModel: registerStep2))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try #require(
                        throws: Swift.Error.self,
                        performing: {
                            try view.find(viewWithTag: "tabView")
                                .find(viewWithTag: "mobile")
                                .find(text: "register_step2_sms_inactive")
                        }
                    )
                }
        }
    }
}
