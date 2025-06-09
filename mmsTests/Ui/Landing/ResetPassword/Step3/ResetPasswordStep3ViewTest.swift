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
class ResetPasswordStep3ViewTest {
    @Test("When verification is empty state, then password empty should be visible")
    func passswordFormatErrorEmpty() async throws {
        let resetPassword = await MockResetPassword()

        stub(resetPassword) { stub in
            when(stub.password.get).thenReturn(nil)
            when(stub.confirmPassword.get).thenReturn(nil)
            when(stub.verification.get).thenReturn(.isEmpty)
        }

        let sut = await TestWrapperView(wrapped: ResetPasswordStep3View(resetPassword: resetPassword))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try #require(view.find(text: "common_password_not_filled").isHidden() == false)
                }
        }
    }

    @Test("When passwords not empty and verification is valid state, then submit button should be available")
    func submitButtonValid() async throws {
        let asyncSchedulerFactorySpy: AsyncSchedulerFactorySpy = .init()
        let resetPasswordAdapter = MockResetPasswordAdapter()

        Container.shared.asyncScheduler.register { asyncSchedulerFactorySpy }
        Container.shared.resetPasswordAdapter.register { resetPasswordAdapter }
        stub(resetPasswordAdapter) { stub in
            when(stub.resetPassword(password: anyString())).thenReturn(true)
        }

        let resetPassword = await ResetPassword()

        let sut = await TestWrapperView(wrapped: ResetPasswordStep3View(resetPassword: resetPassword))

        try await ViewHosting.host(sut) {
            try await sut
                .inspection
                .inspect { view in
                    try view.find(viewWithTag: "passwordField")
                        .find(viewWithTag: "inputField")
                        .secureField()
                        .setInput("123qwe")

                    try view.find(viewWithTag: "confirmPasswordField")
                        .find(viewWithTag: "inputField")
                        .secureField()
                        .setInput("123qwe")

                    try view.find(button: "common_next")
                        .tap()
                    
                    await asyncSchedulerFactorySpy.executeLast()

                    verify(resetPasswordAdapter, times(1)).resetPassword(password: anyString())
                }
        }
    }
}
