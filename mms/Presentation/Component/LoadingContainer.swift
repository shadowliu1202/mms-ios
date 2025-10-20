import SwiftUI

struct LoadingContainer<A, Content: View>: View {
    let paramA: A?
    let content: (A) -> Content

    init(_ paramA: A?, @ViewBuilder content: @escaping (A) -> Content) {
        self.paramA = paramA
        self.content = content
    }

    var body: some View {
        if let paramA {
            content(paramA)
        } else {
            ProgressView()
        }
    }
}

struct LoadingContainer2<A, B, Content: View>: View {
    let paramA: A?
    let paramB: B?
    let content: (A, B) -> Content

    init(_ paramA: A?, _ paramB: B?, @ViewBuilder content: @escaping (A, B) -> Content) {
        self.paramA = paramA
        self.paramB = paramB
        self.content = content
    }

    var body: some View {
        if let paramA, let paramB {
            content(paramA, paramB)
        } else {
            ProgressView()
        }
    }
}

struct LoadingContainer3<A, B, C, Content: View>: View {
    let paramA: A?
    let paramB: B?
    let paramC: C?
    let content: (A, B, C) -> Content

    init(_ paramA: A?, _ paramB: B?, _ paramC: C?, @ViewBuilder content: @escaping (A, B, C) -> Content) {
        self.paramA = paramA
        self.paramB = paramB
        self.paramC = paramC
        self.content = content
    }

    var body: some View {
        if let paramA, let paramB, let paramC {
            content(paramA, paramB, paramC)
        } else {
            ProgressView()
        }
    }
}
