import SwiftUI

struct QuizResultView: View {
    let correctCount: Int
    let totalCount: Int
    let incorrectAnswers: [AnsweredQuestion]
    let onOpenReview: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(spacing: 16) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.orange)
                    .padding(22)
                    .background(
                        Color.orange.opacity(0.1),
                        in: Circle()
                    )
                    .accessibilityHidden(true)

                Text("Hoàn thành buổi học!")
                    .font(.system(
                        .title2,
                        design: .rounded,
                        weight: .bold
                    ))
                    .foregroundStyle(QuizPalette.ink)

                Text(
                    "\(correctCount)"
                    + "/\(totalCount)"
                )
                .font(.system(
                    size: 56,
                    weight: .bold,
                    design: .rounded
                ))
                .foregroundStyle(QuizPalette.green)
                .accessibilityLabel(
                    "\(correctCount) câu đúng"
                    + " trên \(totalCount) câu"
                )

                Text("Mỗi lần luyện tập là một bước tiến.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(
                Color.white,
                in: RoundedRectangle(cornerRadius: 26)
            )

            Button(action: onOpenReview) {
                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Xem lịch ôn")
                            .font(.headline)
                        Text("Tìm lại từ đã học và ngày ôn tiếp theo")
                            .font(.subheadline)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(QuizPalette.green)
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(QuizPalette.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
            }
            .buttonStyle(.plain)

            if incorrectAnswers.isEmpty {
                Label(
                    "Bạn đã trả lời đúng tất cả các câu!",
                    systemImage: "sparkles"
                )
                .font(.headline)
                .foregroundStyle(QuizPalette.green)
            } else {
                Text("Những từ cần nhớ thêm")
                    .font(.title3.bold())
                    .foregroundStyle(QuizPalette.ink)

                ForEach(
                    incorrectAnswers,
                    id: \.question.id
                ) { answer in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(answer.question.word.text)
                            .font(.headline)
                            .foregroundStyle(QuizPalette.ink)

                        Text(answer.question.word.meaning)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        Color.white,
                        in: RoundedRectangle(cornerRadius: 18)
                    )
                }
            }
        }
    }
}
