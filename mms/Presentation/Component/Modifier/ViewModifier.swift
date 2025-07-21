import Combine
import SwiftUI

struct TimerModifier: ViewModifier {
    @State private var timer: Publishers.Autoconnect<Timer.TimerPublisher>
    let cancelTrigger: AnyHashable?
    private let perform: (Date) -> Void

    init(
        every interval: TimeInterval,
        tolerance: TimeInterval?,
        cancelTrigger: AnyHashable?,
        perform: @escaping (Date) -> Void
    ) {
        self.timer = Timer.publish(every: interval, tolerance: tolerance, on: .main, in: .common)
            .autoconnect()
        self.cancelTrigger = cancelTrigger
        self.perform = perform
    }

    func body(content: Content) -> some View {
        content
            .onReceive(timer) { date in
                self.perform(date)
            }
            .onChange(of: cancelTrigger) {
                self.timer.upstream.connect().cancel()
            }
    }
}

extension View {
    func onTimer(
        every interval: TimeInterval,
        tolerance: TimeInterval? = nil,
        cancelTrigger: AnyHashable? = nil, // providing a trigger is optional
        perform: @escaping (Date) -> Void
    ) -> some View {
        self.modifier(
            TimerModifier(
                every: interval,
                tolerance: tolerance,
                cancelTrigger: cancelTrigger,
                perform: perform
            )
        )
    }
}
