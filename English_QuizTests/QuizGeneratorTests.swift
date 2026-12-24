//
//  QuizGeneratorTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import XCTest
@testable import English_Quiz

final class QuestionGeneratorTests: XCTestCase {

    private func makeWord(
        id: String,
        text: String,
        meaning: String,
        topicID: String = "school"
    ) -> Word {
        Word(
            id: id,
            topicID: topicID,
            text: text,
            meaning: meaning,
            example: nil,
            sourceIndex: 0
        )
    }

    private func makeCatalog(
        words: [Word]
    ) -> VocabularyCatalog {
        VocabularyCatalog(
            topics: [
                Topic(id: "school", name: "School"),
                Topic(id: "travel", name: "Travel")
            ],
            words: words
        )
    }

    func testSeparatesSameTopicAndOtherTopicMeanings() {
        let questionWord = makeWord(
            id: "w001",
            text: "homework",
            meaning: "bài tập về nhà"
        )

        let library = makeWord(
            id: "w002",
            text: "library",
            meaning: "thư viện"
        )

        let airport = makeWord(
            id: "w003",
            text: "airport",
            meaning: "sân bay",
            topicID: "travel"
        )

        let catalog = makeCatalog(
            words: [questionWord, airport, library]
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: catalog
        )

        XCTAssertEqual(result.sameTopic, ["thư viện"])
        XCTAssertEqual(result.otherTopics, ["sân bay"])
    }

    func testExcludesCorrectMeaningAfterNormalization() {
        let questionWord = makeWord(
            id: "w001",
            text: "luggage",
            meaning: "hành lý",
            topicID: "travel"
        )

        let baggage = makeWord(
            id: "w002",
            text: "baggage",
            meaning: " HÀNH   LÝ ",
            topicID: "travel"
        )

        let catalog = makeCatalog(
            words: [questionWord, baggage]
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: catalog
        )

        XCTAssertTrue(result.sameTopic.isEmpty)
        XCTAssertTrue(result.otherTopics.isEmpty)
    }

    func testDeduplicatesMeaningsWithinSameTopic() {
        let questionWord = makeWord(
            id: "w001",
            text: "homework",
            meaning: "bài tập về nhà"
        )

        let first = makeWord(
            id: "w002",
            text: "library",
            meaning: "thư viện"
        )

        let second = makeWord(
            id: "w003",
            text: "another word",
            meaning: " THƯ   VIỆN "
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: makeCatalog(
                words: [questionWord, first, second]
            )
        )

        XCTAssertEqual(result.sameTopic, ["thư viện"])
        XCTAssertTrue(result.otherTopics.isEmpty)
    }

    func testPrefersSameTopicWhenMeaningExistsInBothGroups() {
        let questionWord = makeWord(
            id: "w001",
            text: "homework",
            meaning: "bài tập về nhà"
        )

        let otherTopicWord = makeWord(
            id: "w002",
            text: "other word",
            meaning: " THƯ VIỆN ",
            topicID: "travel"
        )

        let sameTopicWord = makeWord(
            id: "w003",
            text: "library",
            meaning: "thư viện"
        )

        // Bản ghi khác chủ đề cố tình đặt trước.
        let catalog = makeCatalog(
            words: [
                questionWord,
                otherTopicWord,
                sameTopicWord
            ]
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: catalog
        )

        XCTAssertEqual(result.sameTopic, ["thư viện"])
        XCTAssertTrue(result.otherTopics.isEmpty)
    }

    func testExcludesOtherMeaningsOfSameEnglishWord() {
        let questionWord = makeWord(
            id: "w001",
            text: "book",
            meaning: "quyển sách"
        )

        let otherMeaning = makeWord(
            id: "w002",
            text: " Book ",
            meaning: "đặt chỗ",
            topicID: "travel"
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: makeCatalog(
                words: [questionWord, otherMeaning]
            )
        )

        XCTAssertTrue(result.sameTopic.isEmpty)
        XCTAssertTrue(result.otherTopics.isEmpty)
    }

    func testReturnsEmptyPoolWhenNoDistractorsExist() {
        let questionWord = makeWord(
            id: "w001",
            text: "homework",
            meaning: "bài tập về nhà"
        )

        let result = QuestionGenerator.distractorPool(
            for: questionWord,
            in: makeCatalog(words: [questionWord])
        )

        XCTAssertTrue(result.sameTopic.isEmpty)
        XCTAssertTrue(result.otherTopics.isEmpty)
    }
}
