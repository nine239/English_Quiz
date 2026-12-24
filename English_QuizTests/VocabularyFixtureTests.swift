//
//  VocabularyFixtureTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class VocabularyFixtureTests: XCTestCase {

    func testVocabularyFixtureCanBeRead() throws {
        // 1. Tìm bundle chứa tài nguyên của test target.
        let bundle = Bundle(for: VocabularyFixtureTests.self)

        // 2. Tìm words.json.
        let fileURL = bundle.url(
            forResource: "words",
            withExtension: "json",
            subdirectory: "Fixtures"
        ) ?? bundle.url(
            forResource: "words",
            withExtension: "json"
        )

        // 3. Báo test thất bại nếu không tìm thấy file.
        let url = try XCTUnwrap(
            fileURL,
            "Không tìm thấy words.json trong test bundle"
        )

        // 4. Đọc nội dung file.
        let data = try Data(contentsOf: url)

        // 5. Kiểm tra file không rỗng.
        XCTAssertFalse(
            data.isEmpty,
            "File words.json không được rỗng"
        )

        // 6. Kiểm tra nội dung có cú pháp JSON hợp lệ.
        _ = try JSONSerialization.jsonObject(with: data)
        
        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: data
        )

        XCTAssertEqual(payload.topics.count, 5)
        XCTAssertEqual(payload.words.count, 40)

        let topicResult = DataCleaner.cleanTopics(from: payload)
        let result = DataCleaner.cleanWords(
            from: payload,
            validTopics: topicResult.topics
        )

        XCTAssertEqual(topicResult.topics.count, 5)
        XCTAssertEqual(result.words.count, 35)
        let counts = Dictionary(grouping: result.words, by: { $0.topicID })
            .mapValues { $0.count }
        XCTAssertEqual(counts, ["school": 13, "food": 10, "travel": 10, "weather": 2])

        let pencil = try XCTUnwrap(result.words.first { $0.text == "pencil" })
        let subject = try XCTUnwrap(result.words.first { $0.text == "subject" })
        XCTAssertEqual(pencil.id, "w039")
        XCTAssertEqual(subject.id, "w003")
        XCTAssertEqual(Set(result.words.map { $0.id }).count, result.words.count)

        // Same input and order must produce the same repaired IDs.
        let repeated = DataCleaner.cleanWords(from: payload, validTopics: topicResult.topics)
        XCTAssertEqual(repeated.words, result.words)

        let catalog = VocabularyCatalog(topics: topicResult.topics, words: result.words)
        var random = TestSeededRandomNumberGenerator(seed: 42)
        for word in catalog.words {
            let question = try XCTUnwrap(
                QuestionGenerator.generate(for: word, in: catalog, using: &random),
                "Không tạo được câu hỏi cho \(word.text)"
            )
            XCTAssertEqual(question.options.count, 4)
            let keys = question.options.map { TextNormalizer.comparisonKey($0.text) }
            XCTAssertEqual(Set(keys).count, 4)
            let correctKey = TextNormalizer.comparisonKey(word.meaning)
            XCTAssertEqual(keys.filter { $0 == correctKey }.count, 1)
            let correct = try XCTUnwrap(question.options.first {
                $0.id == question.correctOptionID
            })
            XCTAssertEqual(TextNormalizer.comparisonKey(correct.text), correctKey)
        }
    }
}
