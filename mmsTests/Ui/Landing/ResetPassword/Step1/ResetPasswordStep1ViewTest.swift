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
class ResetPasswordStep1ViewTest {
    let asyncSchedulerFactorySpy: AsyncSchedulerFactorySpy = .init()

    let brandConfiguration = BrandConfiguration(
        buildEnvironment: .qat,
        defaultLocale: Vietnam(),
        apiHosts: [],
        downloadHosts: [],
        webHosts: [],
        userAgent: ""
    )

    let resetPasswordAdapter = MockResetPasswordAdapter()
    let portalAdapter = MockPortalAdapter()

    init() {
        Container.shared.asyncScheduler.register { self.asyncSchedulerFactorySpy }
        Container.shared.brandConfiguration.register { self.brandConfiguration }
        Container.shared.resetPasswordAdapter.register { self.resetPasswordAdapter }
        Container.shared.portalAdapter.register { self.portalAdapter }
    }

    @Test("When mobile service unavailable, then show maintenance message")
    func mobileUnavailable() async throws {
        let resetPasswordStep1 = await MockResetPasswordStep1()

        stub(resetPasswordStep1) { stub in
            when(stub.otpStatus.get).thenReturn(.init(isMailActive: true, isSmsActive: false))
            when(stub.accountType.get).thenReturn(.mobile)
            when(stub.isProcessing.get).thenReturn(false)
            when(stub.locale.get).thenReturn(Vietnam())
            when(stub.initialize()).thenDoNothing()
        }

        let sut = await TestWrapperView(wrapped: ResetPasswordStep1View(viewModel: resetPasswordStep1))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try #require(
                        view.find(viewWithTag: "tabView")
                            .find(viewWithTag: "mobile")
                            .find(text: "login_resetpassword_step1_sms_inactive")
                            .isHidden() == false
                    )
                }
        }
    }

    @Test("When mobile service available, then hide maintenance message")
    func mobileAvailable() async throws {
        let resetPasswordStep1 = await MockResetPasswordStep1()

        stub(resetPasswordStep1) { stub in
            when(stub.otpStatus.get).thenReturn(.init(isMailActive: true, isSmsActive: true))
            when(stub.accountType.get).thenReturn(.mobile)
            when(stub.isProcessing.get).thenReturn(false)
            when(stub.locale.get).thenReturn(Vietnam())
            when(stub.initialize()).thenDoNothing()
        }

        let sut = await TestWrapperView(wrapped: ResetPasswordStep1View(viewModel: resetPasswordStep1))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try #require(
                        throws: Swift.Error.self,
                        performing: {
                            try view.find(viewWithTag: "tabView")
                                .find(viewWithTag: "mobile")
                                .find(text: "login_resetpassword_step1_email_inactive")
                        }
                    )
                }
        }
    }
}
