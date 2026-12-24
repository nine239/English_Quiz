//
//  TopicListView.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import SwiftUI

struct TopicListView: View {
    @State private var viewModel: TopicListViewModel
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var quizViewModel: QuizViewModel?
    @State private var isShowingQuiz = false
    @State private var showQuizError = false
    @State private var reviewViewModel: ReviewScheduleViewModel?
    @State private var isShowingReview = false

    init(viewModel: TopicListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if viewModel.hasContent {
                        summaryCard
                        reviewScheduleButton

                        if viewModel.isFromCache {
                            cacheNotice
                        }

                        if let message = viewModel.errorMessage {
                            errorNotice(message)
                        }

                        topicSection
                    } else if let message = viewModel.errorMessage {
                        initialError(message)
                    } else {
                        loadingState
                    }
                }
                .padding(20)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .background(Color.pageBackground)
            .navigationTitle("English Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.studyGreen)
                    } else {
                        Button {
                            Task { await viewModel.load() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Tải lại dữ liệu")
                    }
                }
            }
            .refreshable {
                await viewModel.load()
            }
            .navigationDestination(isPresented: $isShowingQuiz) {
                if let quizViewModel {
                    QuizView(viewModel: quizViewModel)
                }
            }
            .navigationDestination(isPresented: $isShowingReview) {
                if let reviewViewModel {
                    ReviewScheduleView(viewModel: reviewViewModel)
                }
            }
            .onChange(of: isShowingQuiz) { _, showing in
                if !showing {
                    quizViewModel = nil

                    Task {
                        await viewModel.refreshProgress()
                    }
                }
            }
            .alert(
                "Chưa thể bắt đầu",
                isPresented: $showQuizError
            ) {
                Button("Đóng", role: .cancel) {}
            } message: {
                Text(
                    "Chủ đề chưa có câu hỏi phù hợp lúc này. "
                    + "Hãy kiểm tra lịch ôn hoặc thử lại."
                )
            }
            .task {
                await viewModel.load()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await viewModel.load() }
                }
            }
        }
        .tint(.studyGreen)
    }

    private var reviewScheduleButton: some View {
        Button {
            if let model = viewModel.makeReviewScheduleViewModel() {
                reviewViewModel = model
                isShowingReview = true
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "calendar.badge.clock")
                    .font(.title2)
                    .foregroundStyle(Color.studyGreen)
                    .frame(width: 48, height: 48)
                    .background(Color.studyGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 15))
                VStack(alignment: .leading, spacing: 5) {
                    Text("Lịch ôn của bạn")
                        .font(.headline)
                        .foregroundStyle(Color.ink)
                    Text("Tìm lại từ trả lời sai và xem ngày ôn")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                Image(systemName: "arrow.right")
                    .foregroundStyle(Color.studyGreen)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 23))
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("MỖI NGÀY MỘT CHÚT", systemImage: "sparkles")
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(Color.studyGreen)

            Text("Học một chút,\nnhớ lâu hơn.")
                .font(.system(
                    .largeTitle,
                    design: .rounded,
                    weight: .bold
                ))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("Khám phá từ mới và ôn lại những gì bạn đã học.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 12)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Hành trình của bạn")
                        .font(.headline)

                    Text("Từng từ nhỏ, tiến bộ lớn.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Spacer(minLength: 12)

                Image(systemName: "leaf.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.white.opacity(0.85))
                    .accessibilityHidden(true)
            }

            HStack(alignment: .top, spacing: 12) {
                summaryValue(
                    viewModel.totalWords,
                    title: "Từ vựng"
                )

                summaryValue(
                    viewModel.learnedWords,
                    title: "Đã học"
                )

                summaryValue(
                    viewModel.availableWords,
                    title: "Sẵn sàng"
                )
            }
        }
        .foregroundStyle(.white)
        .padding(24)
        .background {
            RoundedRectangle(cornerRadius: 26)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.studyGreen,
                            Color(red: 0.08, green: 0.32, blue: 0.33)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    private func summaryValue(
        _ value: Int,
        title: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("\(value)")
                .font(.system(
                    .title,
                    design: .rounded,
                    weight: .bold
                ))

            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var topicSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Chủ đề của bạn")
                    .font(.title3.bold())
                    .foregroundStyle(Color.ink)

                Spacer()

                Text("\(viewModel.items.count) chủ đề")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            if viewModel.items.isEmpty {
                ContentUnavailableView(
                    "Chưa có chủ đề",
                    systemImage: "books.vertical",
                    description: Text(
                        "Kéo xuống để thử cập nhật lại dữ liệu."
                    )
                )
            } else {
                ForEach(viewModel.items) { item in
                    if case .ready = item.plan {
                        Button {
                            do {
                                quizViewModel = try viewModel.makeQuizViewModel(
                                    topicID: item.topic.id
                                )

                                isShowingQuiz = true
                            } catch {
                                showQuizError = true

                                Task {
                                    await viewModel.refreshProgress()
                                }
                            }
                        } label: {
                            TopicCard(item: item)
                        }
                        .buttonStyle(.plain)
                        .disabled(viewModel.isLoading)
                        .accessibilityHint("Bắt đầu học chủ đề này")
                    } else {
                        TopicCard(item: item)
                    }
                }
            }
        }
    }

    private var cacheNotice: some View {
        Label(
            "Đang dùng dữ liệu đã lưu. Bạn vẫn có thể học.",
            systemImage: "internaldrive"
        )
        .font(.footnote)
        .foregroundStyle(Color.studyGreen)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.studyGreen.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var loadingState: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
                .tint(.studyGreen)

            Text("Đang chuẩn bị từ vựng…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .accessibilityElement(children: .combine)
    }

    private func initialError(_ message: String) -> some View {
        VStack(spacing: 18) {
            ContentUnavailableView(
                "Chưa tải được nội dung",
                systemImage: "wifi.exclamationmark",
                description: Text(message)
            )

            retryButton
        }
    }

    private func errorNotice(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(message, systemImage: "exclamationmark.circle")
                .font(.footnote)

            retryButton
        }
        .foregroundStyle(Color.ink)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.orange.opacity(0.1),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var retryButton: some View {
        Button {
            Task { await viewModel.load() }
        } label: {
            Label("Thử lại", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.borderedProminent)
        .disabled(viewModel.isLoading)
    }
}

private struct TopicCard: View {
    let item: TopicListItem

    private var appearance: (icon: String, color: Color) {
        switch item.topic.id {
        case "school":
            return ("graduationcap.fill", .blue)
        case "food":
            return ("fork.knife", .orange)
        case "travel":
            return ("airplane", .purple)
        case "weather":
            return ("cloud.sun.fill", .teal)
        case "sports":
            return ("figure.run", .pink)
        default:
            return ("book.closed.fill", .studyGreen)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(systemName: appearance.icon)
                    .font(.title2)
                    .foregroundStyle(appearance.color)
                    .frame(width: 52, height: 52)
                    .background(
                        appearance.color.opacity(0.1),
                        in: RoundedRectangle(cornerRadius: 17)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.topic.name)
                        .font(.headline)
                        .foregroundStyle(Color.ink)

                    Text("\(item.totalCount) từ vựng")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            VStack(spacing: 8) {
                HStack {
                    Text("Đã học")
                    Spacer()
                    Text("\(item.learnedCount)/\(item.totalCount)")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

                ProgressView(value: item.progress)
                    .tint(appearance.color)
                    .accessibilityLabel("Tiến độ học")
                    .accessibilityValue(
                        "\(item.learnedCount) trên \(item.totalCount) từ"
                    )
            }

            status
        }
        .padding(20)
        .background(
            Color.white,
            in: RoundedRectangle(cornerRadius: 23)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 23)
                .stroke(Color.ink.opacity(0.05), lineWidth: 1)
        }
        .shadow(
            color: Color.ink.opacity(0.035),
            radius: 12,
            x: 0,
            y: 5
        )
    }

    @ViewBuilder
    private var status: some View {
        switch item.plan {
        case .ready(let words):
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Label(
                        "Bắt đầu · \(words.count) câu",
                        systemImage: "play.circle.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.studyGreen)

                    Text(
                        "\(item.dueCount) từ đến hạn"
                        + " · \(item.newCount) từ mới"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: "arrow.right")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.studyGreen)
                    .accessibilityHidden(true)
            }

        case .waiting(let date):
            Label(
                "Ôn tiếp: \(date.day)/\(date.month)/\(date.year)",
                systemImage: "calendar"
            )
            .font(.footnote.weight(.medium))
            .foregroundStyle(.secondary)

        case .noUsableWords:
            Label(
                "Chưa có từ để học",
                systemImage: "tray"
            )
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }
}

private extension Color {
    static let pageBackground = Color(
        red: 0.96,
        green: 0.97,
        blue: 0.96
    )

    static let ink = Color(
        red: 0.12,
        green: 0.18,
        blue: 0.22
    )

    static let studyGreen = Color(
        red: 0.10,
        green: 0.48,
        blue: 0.40
    )
}
