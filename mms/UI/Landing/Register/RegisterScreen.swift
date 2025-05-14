//
//  RegisterScreen.swift
//  mms
//
//  Created by Neil on 2025/5/14.
//

import SwiftUI

struct RegisterRoute: Hashable {}

extension View {
    func registerDestination() -> some View {
        navigationDestination(for: RegisterRoute.self) { _ in
            RegisterScreen()
        }
    }
}

struct RegisterScreen: View {
    var body: some View {
        Text("RegisterScreen")
    }
}
