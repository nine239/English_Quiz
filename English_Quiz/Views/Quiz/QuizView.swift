//
//  QuizView.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import SwiftUI

struct QuizView: View {
    @State private var viewModel: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var reviewViewModel: ReviewScheduleViewModel?
    @State private var isShowingReview = false

    init(viewModel: QuizViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if viewModel.isCompleted {
                    QuizResultView(
                        correctCount: viewModel.correctCount,
                        totalCount: viewModel.questions.count,
                        incorrectAnswers: viewModel.incorrectAnswers,
                        onOpenReview: {
                            reviewViewModel = viewModel.makeReviewScheduleViewModel()
                            isShowingReview = true
                        }
                    )
                } else {
                    quizContent
                }
            }
            .padding(20)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(QuizPalette.background)
        .navigationTitle(
            viewModel.isCompleted
                ? "Kết quả"
                : viewModel.topicName
        )
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.isSaving)
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .tint(QuizPalette.green)
        .navigationDestination(isPresented: $isShowingReview) {
            if let reviewViewModel {
                ReviewScheduleView(viewModel: reviewViewModel)
            }
        }
    }

    private var quizContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(spacing: 10) {
                HStack {
                    Text(
                        "Câu \(viewModel.currentIndex + 1)"
                        + " / \(viewModel.questions.count)"
                    )
                    .foregroundStyle(QuizPalette.ink)

                    Spacer()

                    Label(
                        "\(viewModel.correctCount) đúng",
                        systemImage: "checkmark.circle"
                    )
                    .foregroundStyle(QuizPalette.green)
                }
                .font(.subheadline.weight(.semibold))

                ProgressView(
                    value: viewModel.completionProgress
                )
                .tint(QuizPalette.green)
            }

            VStack(spacing: 18) {
                Image(systemName: "character.book.closed.fill")
                    .font(.title)
                    .foregroundStyle(QuizPalette.green)
                    .accessibilityHidden(true)

                Text("TỪ NÀY CÓ NGHĨA LÀ GÌ?")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(.secondary)

                Text(viewModel.currentQuestion.word.text)
                    .font(.system(
                        .largeTitle,
                        design: .rounded,
                        weight: .bold
                    ))
                    .foregroundStyle(QuizPalette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Chọn một đáp án bên dưới")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 30)
            .padding(.horizontal, 20)
            .background(
                Color.white,
                in: RoundedRectangle(cornerRadius: 26)
            )

            VStack(spacing: 12) {
                ForEach(viewModel.currentQuestion.options) { option in
                    answerButton(option)
                }
            }

            if viewModel.isFeedbackVisible {
                feedbackCard
            }

            if let message = viewModel.errorMessage {
                Label(
                    message,
                    systemImage: "exclamationmark.circle.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.orange)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    Color.orange.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 18)
                )
            }
        }
    }

    private func answerButton(
        _ option: AnswerOption
    ) -> some View {
        let selected = viewModel.selectedOptionID == option.id

        let correct = viewModel.isFeedbackVisible &&
            option.id == viewModel.currentQuestion.correctOptionID

        let wrong = viewModel.isFeedbackVisible &&
            selected && !correct

        let accent: Color = wrong
            ? .red
            : (correct || selected ? QuizPalette.green : .gray)

        let index = viewModel.currentQuestion.options.firstIndex {
            $0.id == option.id
        } ?? 0

        return Button {
            Task {
                await viewModel.selectAnswer(option.id)
            }
        } label: {
            HStack(spacing: 14) {
                Text(["A", "B", "C", "D"][index])
                    .font(.subheadline.bold())
                    .foregroundStyle(
                        selected || correct
                            ? accent
                            : QuizPalette.ink.opacity(0.6)
                    )
                    .frame(width: 36, height: 36)
                    .background(
                        accent.opacity(0.1),
                        in: RoundedRectangle(cornerRadius: 11)
                    )

                Text(option.text)
                    .font(.body.weight(.medium))
                    .foregroundStyle(QuizPalette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 4)

                if correct {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(QuizPalette.green)
                        .accessibilityLabel("Đáp án đúng")
                } else if wrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                        .accessibilityLabel("Bạn đã chọn sai")
                } else if selected {
                    Image(systemName: "circle.inset.filled")
                        .foregroundStyle(QuizPalette.green)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                selected || correct
                    ? accent.opacity(0.07)
                    : Color.white,
                in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        selected || correct
                            ? accent.opacity(0.7)
                            : QuizPalette.ink.opacity(0.08),
                        lineWidth: selected || correct ? 1.5 : 1
                    )
            }
        }
        .buttonStyle(.plain)
        .disabled(viewModel.selectedOptionID != nil)
        .accessibilityElement(children: .combine)
    }

    private var feedbackCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                viewModel.currentAnswerIsCorrect
                    ? "Chính xác!"
                    : "Ghi nhớ cho lần sau nhé",
                systemImage: viewModel.currentAnswerIsCorrect
                    ? "checkmark.seal.fill"
                    : "lightbulb.fill"
            )
            .font(.headline)
            .foregroundStyle(
                viewModel.currentAnswerIsCorrect
                    ? QuizPalette.green
                    : .orange
            )

            Text(viewModel.currentQuestion.word.meaning)
                .font(.body.weight(.semibold))
                .foregroundStyle(QuizPalette.ink)

            if let example = viewModel.currentQuestion.word.example {
                Text(example)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Label(
                "Đã lưu tiến độ",
                systemImage: "checkmark.circle"
            )
            .font(.caption)
            .foregroundStyle(QuizPalette.green)

            if let date = viewModel.nextReviewDate {
                Label(
                    "Ôn lại ngày \(date.day)/\(date.month)/\(date.year)",
                    systemImage: "calendar"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(QuizPalette.green)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.white,
            in: RoundedRectangle(cornerRadius: 22)
        )
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            if viewModel.isCompleted {
                primaryButton("Về chủ đề") {
                    dismiss()
                }
            } else if viewModel.isSaving {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Đang lưu tiến độ…")
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else if viewModel.isFeedbackVisible {
                primaryButton(
                    viewModel.currentIndex + 1
                        == viewModel.questions.count
                        ? "Xem kết quả"
                        : "Câu tiếp theo"
                ) {
                    viewModel.nextQuestion()
                }
            } else if viewModel.canRetrySaving {
                primaryButton("Thử lưu lại") {
                    Task {
                        await viewModel.retrySaving()
                    }
                }
            } else {
                Text("Chọn đáp án để tiếp tục")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.regularMaterial)
    }

    private func primaryButton(
        _ title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
        }
        .buttonStyle(.borderedProminent)
        .tint(QuizPalette.green)
        .buttonBorderShape(.roundedRectangle(radius: 16))
        .controlSize(.large)
    }
}

// Shared by the quiz and result views.
enum QuizPalette {
    static let background = Color(
        red: 0.96, green: 0.97, blue: 0.96
    )

    static let ink = Color(
        red: 0.12, green: 0.18, blue: 0.22
    )

    static let green = Color(
        red: 0.10, green: 0.48, blue: 0.40
    )
}
