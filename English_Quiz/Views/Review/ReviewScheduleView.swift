import SwiftUI

struct ReviewScheduleView: View {
    @State private var viewModel: ReviewScheduleViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(viewModel: ReviewScheduleViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                Picker("Hiển thị từ", selection: $viewModel.onlyIncorrect) {
                    Text("Tất cả").tag(false)
                    Text("Trả lời sai").tag(true)
                }
                .pickerStyle(.segmented)

                if let message = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(message, systemImage: "exclamationmark.circle")
                            .font(.subheadline)
                        Button("Thử lại") {
                            Task { await viewModel.load() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isLoading)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                }

                if !viewModel.hasLoaded && viewModel.errorMessage == nil {
                    ProgressView("Đang đọc lịch ôn…")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else if viewModel.hasLoaded {
                    scheduleContent
                }
            }
            .padding(20)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(QuizPalette.background)
        .navigationTitle("Lịch ôn")
        .navigationBarTitleDisplayMode(.inline)
        .tint(QuizPalette.green)
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await viewModel.load() }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("NHỚ LÂU HƠN MỖI NGÀY", systemImage: "calendar.badge.clock")
                .font(.caption.weight(.bold))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.85))

            Text("Từ đã học,\nluôn tìm lại được.")
                .font(.system(.title, design: .rounded, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)

            Text("Xem lại từ và nghĩa bất cứ lúc nào. Quiz sẽ chọn từ khi đến hạn ôn.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 12) {
                statistic(viewModel.schedule.due.count, title: "Đến hạn")
                statistic(viewModel.schedule.upcoming.count, title: "Sắp ôn")
                statistic(viewModel.incorrectCount, title: "Trả lời sai")
            }
        }
        .foregroundStyle(.white)
        .padding(24)
        .background(
            LinearGradient(
                colors: [QuizPalette.green, Color(red: 0.08, green: 0.32, blue: 0.33)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 26)
        )
    }

    private func statistic(_ count: Int, title: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("\(count)")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var scheduleContent: some View {
        if viewModel.dueItems.isEmpty && viewModel.upcomingItems.isEmpty {
            ContentUnavailableView(
                viewModel.onlyIncorrect ? "Chưa có từ trả lời sai" : "Chưa có lịch ôn",
                systemImage: viewModel.onlyIncorrect ? "checkmark.seal" : "calendar",
                description: Text(viewModel.onlyIncorrect
                    ? "Các từ có lần trả lời gần nhất là sai sẽ xuất hiện ở đây."
                    : "Hoàn thành một câu hỏi để bắt đầu lịch ôn của bạn.")
            )
        } else {
            if !viewModel.dueItems.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("Cần ôn hôm nay", count: viewModel.dueItems.count)
                    ForEach(viewModel.dueItems) { item in
                        reviewCard(item)
                    }
                }
            }

            if !viewModel.upcomingItems.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    sectionTitle("Sắp đến hạn", count: viewModel.upcomingItems.count)
                    ForEach(viewModel.upcomingGroups) { group in
                        VStack(alignment: .leading, spacing: 12) {
                            Label(dateText(group.date), systemImage: "calendar")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(QuizPalette.green)
                            ForEach(group.items) { item in
                                reviewCard(item)
                            }
                        }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(QuizPalette.ink)
            Spacer()
            Text("\(count) từ")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private func reviewCard(_ item: ScheduledReview) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.word.text)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                    Spacer(minLength: 12)
                    Text(item.topicName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.word.text)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                    Text(item.topicName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(QuizPalette.ink)

            Text(item.word.meaning)
                .font(.body)
                .foregroundStyle(QuizPalette.ink.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            if let example = item.word.example {
                Text(example)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Label(statusText(item), systemImage: "calendar.badge.clock")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isDue(item) ? Color.orange : QuizPalette.green)

            if item.lastAnswerWasWrong {
                Label("Lần gần nhất trả lời sai", systemImage: "arrow.counterclockwise.circle")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.orange)
            }

            Text("Hộp \(item.box)/5")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(QuizPalette.ink.opacity(0.05), lineWidth: 1)
        }
    }

    private func isDue(_ item: ScheduledReview) -> Bool {
        guard let today = viewModel.today else { return false }
        return item.dueDate <= today
    }

    private func statusText(_ item: ScheduledReview) -> String {
        guard let today = viewModel.today else {
            return "Ôn ngày \(dateText(item.dueDate))"
        }
        if item.dueDate < today {
            return "Quá hạn · Hẹn ôn \(dateText(item.dueDate))"
        }
        if item.dueDate == today {
            return "Đến hạn hôm nay · \(dateText(item.dueDate))"
        }
        return "Ôn ngày \(dateText(item.dueDate))"
    }

    private func dateText(_ date: LocalDate) -> String {
        "\(date.day)/\(date.month)/\(date.year)"
    }
}
