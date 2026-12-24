import Foundation
import XCTest
@testable import English_Quiz

private func scheduleDate(_ day: Int) throws -> LocalDate {
    try LocalDate(year: 2026, month: 12, day: day)
}

private func scheduleWord(_ index: Int, topic: String = "school") -> Word {
    Word(id: "w\(index)", topicID: topic, text: "word\(index)",
         meaning: "nghĩa \(index)", example: "Example \(index)", sourceIndex: index)
}

private func scheduleCatalog(_ words: [Word]) -> VocabularyCatalog {
    VocabularyCatalog(
        topics: [Topic(id: "school", name: "School"), Topic(id: "travel", name: "Travel")],
        words: words
    )
}

final class ReviewScheduleBuilderTests: XCTestCase {
    func testPartitionsByCalendarDayAndSortsByDueDateThenSourceOrder() throws {
        let words = [scheduleWord(3, topic: "travel"), scheduleWord(2),
                     scheduleWord(0), scheduleWord(1), scheduleWord(4),
                     scheduleWord(5), scheduleWord(6)]
        let catalog = scheduleCatalog(words)
        let progress: [String: WordProgress] = [
            "w0": try WordProgress(wordID: "w0", box: 2, nextDueDate: scheduleDate(20)),
            "w1": try WordProgress(wordID: "w1", box: 1, nextDueDate: scheduleDate(18)),
            "w2": try WordProgress(wordID: "w2", box: 4, nextDueDate: scheduleDate(20)),
            "w3": try WordProgress(wordID: "w3", box: 2, nextDueDate: scheduleDate(22)),
            "w4": try WordProgress(wordID: "w4", box: 1, nextDueDate: scheduleDate(21)),
            "w6": try WordProgress(wordID: "w6")
        ]
        let result = ReviewScheduleBuilder.make(
            catalog: catalog, progressByWordID: progress, today: try scheduleDate(20)
        )
        XCTAssertEqual(result.due.map { $0.id }, ["w1", "w0", "w2"])
        XCTAssertEqual(result.upcoming.map { $0.id }, ["w4", "w3"])
        XCTAssertEqual(result.upcoming.last?.topicName, "Travel")
        XCTAssertEqual(result.due.filter { $0.lastAnswerWasWrong }.map { $0.id }, ["w1"])
        XCTAssertEqual(result.upcoming.filter { $0.lastAnswerWasWrong }.map { $0.id }, ["w4"])
    }

    func testUnseenAndRemovedWordsAreNotScheduled() throws {
        let result = ReviewScheduleBuilder.make(
            catalog: scheduleCatalog([scheduleWord(0)]),
            progressByWordID: [
                "removed": try WordProgress(wordID: "removed", box: 1, nextDueDate: scheduleDate(19))
            ],
            today: try scheduleDate(20)
        )
        XCTAssertTrue(result.due.isEmpty)
        XCTAssertTrue(result.upcoming.isEmpty)
    }
}

@MainActor
final class ReviewScheduleViewModelTests: XCTestCase {
    private func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: url) }
        return url
    }

    func testReopenedScheduleFiltersIncorrectWordsAcrossBothGroups() async throws {
        let url = try directory()
        let words = (0..<4).map { scheduleWord($0) }
        let catalog = scheduleCatalog(words)
        let store = ProgressStore(directory: url)
        try await store.save(
            WordProgress(wordID: "w0", box: 1, nextDueDate: scheduleDate(19)), for: words[0]
        )
        try await store.save(
            WordProgress(wordID: "w1", box: 1, nextDueDate: scheduleDate(21)), for: words[1]
        )
        try await store.save(
            WordProgress(wordID: "w2", box: 2, nextDueDate: scheduleDate(22)), for: words[2]
        )
        try await store.save(WordProgress(wordID: "w3"), for: words[3])

        let day = try scheduleDate(20)
        let model = ReviewScheduleViewModel(
            catalog: catalog, progressStore: ProgressStore(directory: url), today: { day }
        )
        await model.load()
        XCTAssertTrue(model.hasLoaded)
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.dueItems.map { $0.id }, ["w0"])
        XCTAssertEqual(model.upcomingItems.map { $0.id }, ["w1", "w2"])
        XCTAssertEqual(model.incorrectCount, 2)

        model.onlyIncorrect = true
        XCTAssertEqual(model.dueItems.map { $0.id }, ["w0"])
        XCTAssertEqual(model.upcomingItems.map { $0.id }, ["w1"])
        XCTAssertEqual(model.upcomingGroups.map { $0.date }, [try scheduleDate(21)])

        model.onlyIncorrect = false
        XCTAssertEqual(model.upcomingGroups.map { $0.date }, [try scheduleDate(21), try scheduleDate(22)])
    }

    func testCorrectAnswerRemovesWordFromIncorrectFilterButKeepsItsSchedule() async throws {
        let url = try directory()
        let word = scheduleWord(0)
        let catalog = scheduleCatalog([word])
        let store = ProgressStore(directory: url)
        let day = try scheduleDate(20)
        let wrong = try WordProgress(wordID: word.id, box: 1, nextDueDate: day)
        try await store.save(wrong, for: word)

        let model = ReviewScheduleViewModel(catalog: catalog, progressStore: store, today: { day })
        model.onlyIncorrect = true
        await model.load()
        XCTAssertEqual(model.dueItems.count, 1)

        let corrected = try ReviewScheduler.applyAnswer(to: wrong, isCorrect: true, today: day)
        try await store.save(corrected, for: word)
        await model.load()
        XCTAssertTrue(model.dueItems.isEmpty)
        XCTAssertTrue(model.upcomingItems.isEmpty)
        XCTAssertEqual(model.incorrectCount, 0)

        model.onlyIncorrect = false
        XCTAssertEqual(model.upcomingItems.map { $0.id }, [word.id])
        XCTAssertEqual(model.upcomingItems.first?.dueDate, try scheduleDate(22))
    }

    func testRefreshReclassifiesWordsWhenDayChanges() async throws {
        let url = try directory()
        let word = scheduleWord(0)
        let store = ProgressStore(directory: url)
        try await store.save(
            WordProgress(wordID: word.id, box: 1, nextDueDate: scheduleDate(21)), for: word
        )
        var day = try scheduleDate(20)
        let model = ReviewScheduleViewModel(
            catalog: scheduleCatalog([word]), progressStore: store, today: { day }
        )
        await model.load()
        XCTAssertEqual(model.upcomingItems.count, 1)
        XCTAssertTrue(model.dueItems.isEmpty)
        day = try scheduleDate(21)
        await model.load()
        XCTAssertEqual(model.dueItems.count, 1)
        XCTAssertTrue(model.upcomingItems.isEmpty)
    }

    func testFailedRefreshKeepsPreviouslyLoadedScheduleAndReportsError() async throws {
        let url = try directory()
        let word = scheduleWord(0)
        let store = ProgressStore(directory: url)
        try await store.save(
            WordProgress(wordID: word.id, box: 1, nextDueDate: scheduleDate(21)), for: word
        )
        let day = try scheduleDate(20)
        let model = ReviewScheduleViewModel(
            catalog: scheduleCatalog([word]), progressStore: store, today: { day }
        )
        await model.load()
        let original = model.schedule
        try Data("broken".utf8).write(to: url.appendingPathComponent("progress.json"))
        await model.load()
        XCTAssertEqual(model.schedule, original)
        XCTAssertNotNil(model.errorMessage)
        XCTAssertFalse(model.isLoading)
    }
}
