import Foundation
import Observation

@MainActor
@Observable
final class ReviewScheduleViewModel {
    var onlyIncorrect = false

    private(set) var schedule = ReviewSchedule(due: [], upcoming: [])
    private(set) var today: LocalDate?
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?

    private let catalog: VocabularyCatalog
    private let progressStore: ProgressStore
    private let currentDay: () throws -> LocalDate

    init(
        catalog: VocabularyCatalog,
        progressStore: ProgressStore,
        today: @escaping () throws -> LocalDate = {
            try LocalDate(date: Date())
        }
    ) {
        self.catalog = catalog
        self.progressStore = progressStore
        self.currentDay = today
    }

    var dueItems: [ScheduledReview] {
        schedule.due.filter { !onlyIncorrect || $0.lastAnswerWasWrong }
    }

    var upcomingItems: [ScheduledReview] {
        schedule.upcoming.filter { !onlyIncorrect || $0.lastAnswerWasWrong }
    }

    var upcomingGroups: [ReviewDayGroup] {
        let groups = Dictionary(grouping: upcomingItems, by: \.dueDate)
        return groups.keys.sorted().map {
            ReviewDayGroup(date: $0, items: groups[$0] ?? [])
        }
    }

    var incorrectCount: Int {
        (schedule.due + schedule.upcoming)
            .filter { $0.lastAnswerWasWrong }.count
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let progress = try await progressStore.load(for: catalog)
            let day = try currentDay()
            schedule = ReviewScheduleBuilder.make(
                catalog: catalog,
                progressByWordID: progress,
                today: day
            )
            today = day
            hasLoaded = true
        } catch {
            errorMessage = "Chưa đọc được lịch ôn. Vui lòng thử lại."
        }
    }
}
