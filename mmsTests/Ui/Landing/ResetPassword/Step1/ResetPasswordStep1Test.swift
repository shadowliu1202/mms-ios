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
class ResetPasswordStep1Test {
    let asyncSchedulerFactorySpy: AsyncSchedulerFactorySpy = .init()

    let brandConfiguration = BrandConfiguration(
        buildEnvironment: .qat,
        defaultLocale: Vietnam(),
        apiHosts: [],
        downloadHosts: [],
        webHosts: [],
        userAgent: ""
    )

    init() {
        Container.shared.asyncScheduler.register { self.asyncSchedulerFactorySpy }
        Container.shared.brandConfiguration.register { self.brandConfiguration }
    }

    @Test("Given mobile service unavailable, When initialize, Then default to email")
    func defaultPage1() async throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        let portalAdapter = MockPortalAdapter()

        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }
        Container.shared.portalAdapter.register { portalAdapter }

        stub(portalAdapter) { stub in
            when(stub.getCommonOtpStatus()).thenReturn(.init(isMailActive: true, isSmsActive: false))
        }

        let viewModel = await ResetPasswordStep1()
        await viewModel.initialize()

        await #expect(viewModel.accountType == .email)
    }

    @Test("Given mobile service active, When initialize, Then default to mobile")
    func defaultPage2() async throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        let portalAdapter = MockPortalAdapter()

        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }
        Container.shared.portalAdapter.register { portalAdapter }

        stub(portalAdapter) { stub in
            when(stub.getCommonOtpStatus()).thenReturn(.init(isMailActive: true, isSmsActive: true))
        }

        let viewModel = await ResetPasswordStep1()
        await viewModel.initialize()

        await #expect(viewModel.accountType == .mobile)
    }

    @Test("Given mobile and email service unavailable, When initialize, Then default to mobile")
    func defaultPage3() async throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        let portalAdapter = MockPortalAdapter()

        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }
        Container.shared.portalAdapter.register { portalAdapter }

        stub(portalAdapter) { stub in
            when(stub.getCommonOtpStatus()).thenReturn(.init(isMailActive: false, isSmsActive: false))
        }

        let viewModel = await ResetPasswordStep1()
        await viewModel.initialize()

        await #expect(viewModel.accountType == .mobile)
    }
}
