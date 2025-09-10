import shared
import SwiftUI

struct SurveyView: View {
    @State var allAnswers: CustomerServiceDTO.CSSurveyAnswers? = nil
    let survey: CustomerServiceDTO.CSSurvey?
    let onSubmit: (CustomerServiceDTO.CSSurveyAnswers) -> Void
    let onSkip: () -> Void
    let onCloseCs: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 30)

                if let survey {
                    Text(survey.heading)
                        .font(.system(size: 24, weight: .semibold))
                        .padding(.horizontal, 30)
                    Spacer().frame(height: 12)
                    Text(survey.description_)
                        .font(.system(size: 14, weight: .medium))
                        .padding(.horizontal, 30)

                    ForEach(survey.questions, id: \.questionId) { question in
                        Spacer().frame(height: 30)
                        Text(question.description_)
                            .font(.system(size: 18, weight: .medium))
                            .padding(.horizontal, 30)
                        if question.isRequired {
                            Spacer().frame(height: 4)
                            Text("common_field_must_fill_2")
                                .font(.system(size: 12))
                                .foregroundStyle(.alert)
                                .padding(.horizontal, 30)
                        }
                        Spacer().frame(height: 12)
                        switch question.type {
                        case .simpleOption:
                            SimpleOptionsView(options: question.csOption, answer: createBinding(by: question))
                        case .multipleOption:
                            MultipleOptionsView(options: question.csOption, answer: createBinding(by: question))
                        case .textField:
                            TextFieldOptionView(answer: createBinding(by: question))
                        }
                    }
                    Spacer().frame(height: 40)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .background(.themeColor(for: .background), ignoresSafeAreaEdges: .all)
        .navigationBarHidden(true)
        .safeAreaInset(edge: .bottom) {
            Button(action: { onSubmit(allAnswers!) }) {
                Text("common_done")
                    .padding(10)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.fill)
            .padding(.horizontal, 30)
            .padding(.vertical, 16)
            .background(.themeColor(for: .background))
        }
        .safeAreaInset(edge: .top) {
            HStack {
                Button(action: { onCloseCs() }) {
                    Image(.close)
                }
                Spacer()
                Button(action: { onSkip() }) {
                    Text("common_skip")
                }
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(.themeColor(for: .topBarBackground))
        }
    }

    func createBinding(by question: CustomerServiceDTO.CSSurveyCSQuestion) -> Binding<[CustomerServiceDTO.CSSurveyCSQuestionOptions]?> {
        Binding(
            get: { allAnswers?.answers[question] },
            set: { value in
                var answers = allAnswers?.answers ?? [:]
                answers[question] = value
                allAnswers = .init(surveyId: survey!.surveyId, answers: answers)
            }
        )
    }
}

#Preview {
    let stubOptions: [CustomerServiceDTO.CSSurveyCSQuestionOptions] = [
        CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "1", values: "option 1"),
        CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "2", values: "option 2"),
        CustomerServiceDTO.CSSurveyCSQuestionOptions(optionId: "3", values: "option 3"),
    ]
    SurveyView(
        survey: .init(
            heading: "test long long long long long long long long heading ",
            description: "test long long long long long long long long long description",
            surveyId: "1",
            questions: [
                .init(
                    description: "1 question long long long long long long long description",
                    questionId: "1",
                    csOption: stubOptions,
                    isRequired: true,
                    type: .multipleOption
                ),
                .init(
                    description: "2 question description",
                    questionId: "2",
                    csOption: stubOptions,
                    isRequired: true,
                    type: .simpleOption
                ),
                .init(
                    description: "3 question description",
                    questionId: "3",
                    csOption: [],
                    isRequired: true,
                    type: .textField
                ),
            ]
        ),
        onSubmit: { _ in },
        onSkip: {},
        onCloseCs: {}
    )
    .environment(\.theme, .default)
    .preferredColorScheme(.dark)
}
