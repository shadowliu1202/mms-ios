import Factory
import Foundation
import SwiftUICore

@Observable
class TermModel: EventPublisher<TermModel.Event> {
    enum Event {
        case confirmed
    }
    static let termOfUse: [Term] = [
        .title(text: "term_tou_1"),
        .listData(
            type: .number,
            content: [
                "term_tou_1_1",
                "term_tou_1_2",
                "term_tou_1_3",
                "term_tou_1_4",
                "term_tou_1_5",
                "term_tou_1_6",
                "term_tou_1_7",
                "term_tou_1_8",
                "term_tou_1_9",
                "term_tou_1_10",
                "term_tou_1_11",
                "term_tou_1_12",
            ]
        ),
        .title(text: "term_tou_2"),
        .listData(
            type: .number,
            content: [
                "term_tou_2_1",
                "term_tou_2_2",
                "term_tou_2_3",
                "term_tou_2_4",
                "term_tou_2_5",
                "term_tou_2_6",
                "term_tou_2_7",
                "term_tou_2_8",
                "term_tou_2_9",
                "term_tou_2_10",
                "term_tou_2_11",
                "term_tou_2_12",
                "term_tou_2_13",
                "term_tou_2_14",
            ]
        ),
        .title(text: "term_tou_3"),
        .listData(
            type: .number, content: [
                "term_tou_3_1",
                "term_tou_3_2",
                "term_tou_3_3",
                "term_tou_3_4",
                "term_tou_3_5",
                "term_tou_3_6",
                "term_tou_3_7",
                "term_tou_3_8",
                "term_tou_3_9",
                "term_tou_3_10",
            ]
        ),
        .title(text: "term_tou_4"),
        .listData(
            type: .number, content: [
                "term_tou_4_1",
                "term_tou_4_2",
                "term_tou_4_3",
                "term_tou_4_4",
                "term_tou_4_5",
                "term_tou_4_6",
                "term_tou_4_7",
                "term_tou_4_8",
            ]
        ),
        .title(text: "term_tou_5"),
        .listData(
            type: .number, content: [
                "term_tou_5_1",
                "term_tou_5_2",
                "term_tou_5_3",
                "term_tou_5_4",
                "term_tou_5_5",
                "term_tou_5_6",
                "term_tou_5_7",
                "term_tou_5_8",
            ]
        ),
    ]
    static let responsibleGaming: [Term] = [
        .title(text: "term_rg_1"),
        .textData(content: "term_rg_1_1"),
        .title(text: "term_rg_2"),
        .textData(content: "term_rg_2_1"),
        .subTitle(text: "term_rg_2_2"),
        .listData(
            type: .bullet,
            content: [
                "term_rg_2_2_1",
                "term_rg_2_2_2",
                "term_rg_2_2_3",
                "term_rg_2_2_4",
                "term_rg_2_2_5",
                "term_rg_2_2_6",
                "term_rg_2_2_7",
                "term_rg_2_2_8",
            ]
        ),
        .title(text: "term_rg_3"),
        .textData(content: "term_rg_3_1"),
        .subTitle(text: "term_rg_3_2"),
        .listData(
            type: .bullet, content: [
                "term_rg_3_2_1",
                "term_rg_3_2_2",
                "term_rg_3_2_3",
                "term_rg_3_2_4",
                "term_rg_3_2_5",
                "term_rg_3_2_6",
                "term_rg_3_2_7",
            ]
        ),
        .subTitle(text: "term_rg_3_3"),
        .textData(content: "term_rg_3_4"),
        .listData(
            type: .bullet,
            content: [
                "term_rg_3_4_1",
                "term_rg_3_4_2",
                "term_rg_3_4_3",
                "term_rg_3_4_4",
                "term_rg_3_4_5",
                "term_rg_3_4_6",
            ]
        ),
        .textData(content: "term_rg_3_5",),
        .title(text: "term_rg_4"),
        .textData(content: "term_rg_4_1"),
        .title(text: "term_rg_5"),
        .textData(content: "term_rg_5_1"),
        .title(text: "term_rg_6"),
        .textData(content: "term_rg_6_1"),
        .title(text: "term_rg_7"),
        .textData(content: "term_rg_7_1"),
        .tab(content: [
            .listData(type: .number, content: ["term_rg_7_1_1"]),
        ]),
        .textData(content: "term_rg_7_2"),
        .tab(
            content: [
                .listData(
                    type: .number,
                    content: [
                        "term_rg_7_2_1",
                        "term_rg_7_2_2",
                    ]
                ),
            ]
        ),
        .textData(content: "term_rg_7_3"),
        .tab(
            content: [.listData(type: .number, content: ["term_rg_7_3_1"])]
        ),
        .textData(content: "term_rg_7_4"),
        .subTitle(text: "term_rg_7_5"),
        .listData(
            type: .number,
            content: [
                "term_rg_7_5_1",
                "term_rg_7_5_2",
                "term_rg_7_5_3",
                "term_rg_7_5_4",
                "term_rg_7_5_5",
                "term_rg_7_5_6",
                "term_rg_7_5_7",
            ]
        ),
        .title(text: "term_rg_8"),
        .subTitle(text: "term_rg_8_1"),
        .textData(content: "term_rg_8_1_1"),
        .subTitle(text: "term_rg_8_2"),
        .textData(content: "term_rg_8_2_1"),
        .title(text: "term_rg_9"),
        .textData(content: "term_rg_9_1"),
    ]

    static let privacyPolicy: [Term] = [
        .title(text: "term_pp_1"),
        .textData(content: "term_pp_1_1"),
        .title(text: "term_pp_2"),
        .textData(content: "term_pp_2_1"),
        .title(text: "term_pp_3"),
        .textData(content: "term_pp_3_1"),
        .title(text: "term_pp_4"),
        .textData(content: "term_pp_4_1"),
        .title(text: "term_pp_5"),
        .textData(content: "term_pp_5_1"),
        .title(text: "term_pp_6"),
        .textData(content: "term_pp_6_1"),
        .title(text: "term_pp_7"),
        .textData(content: "term_pp_7_1"),
        .title(text: "term_pp_8"),
        .textData(content: "term_pp_8_1"),
        .title(text: "term_pp_9"),
        .textData(content: "term_pp_9_1"),
        .title(text: "term_pp_10"),
        .textData(content: "term_pp_10_1"),
    ]

    @ObservationIgnored @Injected(\.loginStateAdapter) private var loginStateAdapter

    func confirmTerms() {
        Task {
            do{
                try await loginStateAdapter.confirmTerms()
                publisher = .event(.confirmed)
            } catch {
                publisher = .error(error)
            }
        }
    }
}

enum Term {
    enum ListType {
        case bullet
        case number
    }

    case title(text: LocalizedStringKey)
    case subTitle(text: LocalizedStringKey)
    case tab(content: [Term])
    case textData(content: LocalizedStringKey)
    case listData(type: ListType, content: [LocalizedStringKey])
}
