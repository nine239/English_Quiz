//
//  QuizPlannerTests.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import XCTest
@testable import English_Quiz

final class QuizPlannerTests: XCTestCase {

    private func makeCatalog(count: Int) -> VocabularyCatalog {
        let words = (0..<count).map { index in
            Word(
                id: "w\(index)",
                topicID: "school",
                text: "word\(index)",
                meaning: "nghĩa \(index)",
                example: nil,
                sourceIndex: index
            )
        }

        return VocabularyCatalog(
            topics: [
                Topic(id: "school", name: "School"),
                Topic(id: "sports", name: "Sports")
            ],
            words: words
        )
    }

    private func date(_ day: Int) throws -> LocalDate {
        try LocalDate(year: 2026, month: 12, day: day)
    }

    func testSelectsDueWordsBeforeUnseenWords() throws {
        let catalog = makeCatalog(count: 5)

        let progress: [String: WordProgress] = [
            "w0": try WordProgress(
                wordID: "w0",
                box: 2,
                nextDueDate: date(20)
            ),
            "w1": try WordProgress(
                wordID: "w1",
                box: 2,
                nextDueDate: date(18)
            ),
            "w2": try WordProgress(
                wordID: "w2",
                box: 2,
                nextDueDate: date(19)
            ),
            // w3 chưa từng trả lời.
            "w4": try WordProgress(
                wordID: "w4",
                box: 2,
                nextDueDate: date(21)
            )
        ]

        let result = QuizPlanner.plan(
            topicID: "school",
            catalog: catalog,
            progressByWordID: progress,
            today: try date(20)
        )

        guard case .ready(let words) = result else {
            XCTFail("Phải có quiz")
            return
        }

        XCTAssertEqual(
            words.map { $0.id },
            ["w1", "w2", "w0", "w3"]
        )
    }

    func testLimitsQuizToTenWordsInFileOrder() throws {
        let result = QuizPlanner.plan(
            topicID: "school",
            catalog: makeCatalog(count: 15),
            progressByWordID: [:],
            today: try date(20)
        )

        guard case .ready(let words) = result else {
            XCTFail("Phải có quiz")
            return
        }

        XCTAssertEqual(
            words.map { $0.id },
            (0..<10).map { "w\($0)" }
        )
    }

    func testUsesFileOrderWhenDueDatesAreEqual() throws {
        let catalog = makeCatalog(count: 4)
        var progress: [String: WordProgress] = [:]

        for word in catalog.words {
            progress[word.id] = try WordProgress(
                wordID: word.id,
                box: 2,
                nextDueDate: date(19)
            )
        }

        let result = QuizPlanner.plan(
            topicID: "school",
            catalog: catalog,
            progressByWordID: progress,
            today: try date(20)
        )

        guard case .ready(let words) = result else {
            XCTFail("Phải có quiz")
            return
        }

        XCTAssertEqual(
            words.map { $0.id },
            ["w0", "w1", "w2", "w3"]
        )
    }

    func testReportsEarliestFutureReviewDate() throws {
        let catalog = makeCatalog(count: 4)
        var progress: [String: WordProgress] = [:]

        for word in catalog.words {
            progress[word.id] = try WordProgress(
                wordID: word.id,
                box: 2,
                nextDueDate: date(word.id == "w2" ? 21 : 24)
            )
        }

        let result = QuizPlanner.plan(
            topicID: "school",
            catalog: catalog,
            progressByWordID: progress,
            today: try date(20)
        )

        XCTAssertEqual(
            result,
            .waiting(nextReviewDate: try date(21))
        )
    }

    func testReportsTopicWithoutWords() throws {
        let result = QuizPlanner.plan(
            topicID: "sports",
            catalog: makeCatalog(count: 4),
            progressByWordID: [:],
            today: try date(20)
        )

        XCTAssertEqual(result, .noUsableWords)
    }

    func testExcludesWordsWithoutEnoughAnswerOptions() throws {
        let result = QuizPlanner.plan(
            topicID: "school",
            catalog: makeCatalog(count: 3),
            progressByWordID: [:],
            today: try date(20)
        )

        XCTAssertEqual(result, .noUsableWords)
    }
}
