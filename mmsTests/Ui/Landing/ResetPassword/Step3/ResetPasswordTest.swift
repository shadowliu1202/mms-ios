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
class ResetPasswordTest {
    let asyncSchedulerFactorySpy: AsyncSchedulerFactorySpy = .init()

    init() {
        Container.shared.asyncScheduler.register { self.asyncSchedulerFactorySpy }
    }

    @Test("When reset succeed, then should publish success event")
    func resetPasswordSuccess() async throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }

        stub(resetPasswordAdapter) { stub in
            when(stub.resetPassword(password: anyString())).thenReturn(true)
        }

        let viewModel = await ResetPassword()
        await viewModel.reset(password: "")

        await asyncSchedulerFactorySpy.executeLast()

        let result = if case let .event(value) = await viewModel.publisher {
            value == .resetSuccess
        } else {
            false
        }
        #expect(result)
    }

    @Test("When reset failed, then should publish nav to error event")
    func resetPasswordFailed() async throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }

        stub(resetPasswordAdapter) { stub in
            when(stub.resetPassword(password: anyString())).thenReturn(false)
        }

        let viewModel = await ResetPassword()
        await viewModel.reset(password: "")

        await asyncSchedulerFactorySpy.executeLast()

        let result = if case let .event(value) = await viewModel.publisher {
            value == .navToError
        } else {
            false
        }
        #expect(result)
    }
    
    
    @MainActor
    @Test("When password and confirmPassword is empty, then should receive isEmpty verification")
    func passwordVerification() throws {
        let resetPasswordAdapter = MockResetPasswordAdapter()
        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }

        let viewModel = ResetPassword()
        viewModel.password = ""
        viewModel.confirmPassword = ""
        

        #expect(viewModel.verification == .isEmpty)
    }
}
