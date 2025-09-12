import shared
import SwiftUI

extension SurveyView {
    struct MultipleOptionsView: View {
        let options: [CustomerServiceDTO.CSSurveyCSQuestionOptions]
        @Binding var answer: [CustomerServiceDTO.CSSurveyCSQuestionOptions]?

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Divider()

                ForEach(options, id: \.optionId) { option in
                    Divider().padding(.leading, 30)
                    HStack(spacing: 0) {
                        Text(option.values)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.greyScaleWhite)
                        Spacer()
                        if answer?.contains(option) == true {
                            Image(.multiSelectionChecked)
                        } else {
                            Image(.multiSelectionUnchecked)
                        }
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 30)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if answer?.contains(option) == true {
                            answer!.removeAll { selectedOption in selectedOption == option }
                        } else {
                            var answers = answer ?? []
                            answers.append(option)
                            answer = answers
                        }
                    }
                }

                Divider()
            }
            .background(.greyScaleList)
        }
    }
}

#Preview {
    SurveyView.MultipleOptionsView(
        options: [
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "1", values: "option 1"),
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "2", values: "option 2"),
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "3", values: "option 3"),
        ],
        answer: .constant([])
    )
}
