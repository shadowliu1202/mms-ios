//
//  mmsApp.swift
//  mms
//
//  Created by Neil on 2024/11/5.
//

import shared
import SwiftUI

@main
struct mmsApp: App {
    init() {
        doInitKoin()
    }
    let module: BrandModule = .init()
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
