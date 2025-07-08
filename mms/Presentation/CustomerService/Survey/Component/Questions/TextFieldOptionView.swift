import shared
import SwiftUI

extension SurveyView {
    struct TextFieldOptionView: View {
        @Binding var answer: [CustomerServiceDTO.CSSurveyCSQuestionOptions]?

        var body: some View {
            ZStack {
                TextField(
                    "customerservice_offline_survey_hint",
                    text: Binding(get: {
                        answer?.first?.values ?? ""
                    }, set: { value in
                        answer = [.init(optionId: "", values: value)]
                    }),
                    axis: .vertical
                )
                .textFieldStyle(.plain)
                .multilineTextAlignment(.leading)
                .lineLimit(5, reservesSpace: true)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(.inputDefault))
            .padding(.horizontal, 30)
        }
    }
}

#Preview {
    SurveyView.TextFieldOptionView(answer: .constant([]))
}
