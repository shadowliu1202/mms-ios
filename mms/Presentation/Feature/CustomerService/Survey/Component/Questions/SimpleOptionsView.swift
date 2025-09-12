import shared
import SwiftUI

extension SurveyView {
    struct SimpleOptionsView: View {
        let options: [CustomerServiceDTO.CSSurveyCSQuestionOptions]
        @Binding var answer: [CustomerServiceDTO.CSSurveyCSQuestionOptions]?

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Divider()

                Menu {
                    ForEach(options, id: \.optionId) { option in
                        Button(option.values) {
                            answer = [option]
                        }
                        .foregroundStyle(.red)
                    }
                } label: {
                    let text = if let answer, !answer.isEmpty {
                        Text(answer.first!.values)
                    } else {
                        Text("common_please_select")
                    }

                    text
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.greyScaleWhite)
                }
                .buttonStyle(OptionStyle())

                Divider()
            }
        }

        private struct OptionStyle: ButtonStyle {
            func makeBody(configuration: Configuration) -> some View {
                HStack(alignment: .center, spacing: 0) {
                    configuration.label
                    Spacer()
                    let image = if configuration.isPressed {
                        Image(.chevronUp)
                    } else {
                        Image(.chevronDown)
                    }

                    image.resizable()
                        .renderingMode(.template)
                        .colorMultiply(.textSecondary)
                        .frame(width: 24, height: 24)
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 30)
                .background(.greyScaleList)
            }
        }
    }
}

#Preview {
    SurveyView.SimpleOptionsView(
        options: [
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "1", values: "option 1"),
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "2", values: "option 2"),
            CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "3", values: "option 3"),
        ],
        answer: .constant([])
    )
}
