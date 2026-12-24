//
//  TopicListViewModel.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation
import Observation

struct TopicListItem: Identifiable {
    let topic: Topic
    let totalCount: Int
    let learnedCount: Int
    let dueCount: Int
    let newCount: Int
    let plan: QuizPlan

    var id: String { topic.id }

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(learnedCount) / Double(totalCount)
    }
}

@MainActor
@Observable
final class TopicListViewModel {
    private(set) var items: [TopicListItem] = []
    private(set) var isLoading = false
    private(set) var isFromCache = false
    private(set) var errorMessage: String?
    private(set) var hasContent = false

    // Giữ dữ liệu để bước sau mở quiz.
    private(set) var catalog: VocabularyCatalog?
    private(set) var progressByWordID: [String: WordProgress] = [:]

    private let repository: VocabularyRepository
    private let progressStore: ProgressStore

    init(
        repository: VocabularyRepository,
        progressStore: ProgressStore
    ) {
        self.repository = repository
        self.progressStore = progressStore
    }

    var totalWords: Int {
        items.reduce(0) { $0 + $1.totalCount }
    }

    var learnedWords: Int {
        items.reduce(0) { $0 + $1.learnedCount }
    }

    var availableWords: Int {
        items.reduce(0) {
            $0 + $1.dueCount + $1.newCount
        }
    }

    func load() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            // Hiện cache trước để không phải chờ mạng.
            if !hasContent,
               let cached = try? await repository.loadCached() {
                try await display(
                    cached,
                    isFromCache: true
                )
            }

            let result = try await repository.load()

            try await display(
                result.catalog,
                isFromCache: result.isFromCache
            )
        } catch {
            // Nếu đã có nội dung, tiếp tục hiển thị nội dung đó.
            errorMessage =
                "Chưa thể cập nhật dữ liệu học. Vui lòng thử lại."
        }
    }

    private func display(
        _ catalog: VocabularyCatalog,
        isFromCache: Bool
    ) async throws {
        let savedProgress = try await progressStore.load(
            for: catalog
        )

        let today = try LocalDate(date: Date())

        let usableWords = QuestionGenerator.quizzableWords(
            in: catalog
        )

        let newItems = catalog.topics.map { topic in
            let words = usableWords.filter {
                $0.topicID == topic.id
            }

            let learnedCount = words.filter {
                savedProgress[$0.id]?.isLearned == true
            }.count

            let dueCount = words.filter { word in
                guard let date =
                    savedProgress[word.id]?.nextDueDate else {
                    return false
                }

                return date <= today
            }.count

            let newCount = words.filter {
                savedProgress[$0.id]?.nextDueDate == nil
            }.count

            return TopicListItem(
                topic: topic,
                totalCount: words.count,
                learnedCount: learnedCount,
                dueCount: dueCount,
                newCount: newCount,
                plan: QuizPlanner.plan(
                    topicID: topic.id,
                    catalog: catalog,
                    progressByWordID: savedProgress,
                    today: today
                )
            )
        }

        self.catalog = catalog
        self.progressByWordID = savedProgress
        self.items = newItems
        self.isFromCache = isFromCache
        self.hasContent = true
    }
    
    func makeQuizViewModel(
        topicID: String
    ) throws -> QuizViewModel {
        guard let catalog else {
            throw QuizViewModel.PreparationError.noCatalog
        }

        // Tính lại khi nhấn để tránh dùng lịch đã cũ.
        let plan = QuizPlanner.plan(
            topicID: topicID,
            catalog: catalog,
            progressByWordID: progressByWordID,
            today: try LocalDate(date: Date())
        )

        guard case .ready(let words) = plan else {
            throw QuizViewModel.PreparationError.noQuestions
        }

        let topicName = catalog.topics.first {
            $0.id == topicID
        }?.name ?? "Luyện từ vựng"

        return try QuizViewModel(
            topicName: topicName,
            words: words,
            catalog: catalog,
            progressByWordID: progressByWordID,
            progressStore: progressStore
        )
    }

    func refreshProgress() async {
        guard !isLoading, let catalog else {
            return
        }

        do {
            try await display(
                catalog,
                isFromCache: isFromCache
            )
        } catch {
            errorMessage =
                "Chưa cập nhật được tiến độ. Vui lòng thử lại."
        }
    }
    func makeReviewScheduleViewModel() -> ReviewScheduleViewModel? {
        guard let catalog else { return nil }
        return ReviewScheduleViewModel(
            catalog: catalog,
            progressStore: progressStore
        )
    }
}
