import XCTest
@testable import English_Quiz

// Deterministic random source for tests; never used for security or production.
struct TestSeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

final class QuestionGenerationTests: XCTestCase {
    private func word(
        _ id: String,
        _ text: String,
        _ meaning: String,
        topic: String = "school"
    ) -> Word {
        Word(id: id, topicID: topic, text: text, meaning: meaning,
             example: nil, sourceIndex: 0)
    }

    private func catalog(_ words: [Word]) -> VocabularyCatalog {
        VocabularyCatalog(
            topics: [Topic(id: "school", name: "School"),
                     Topic(id: "travel", name: "Travel")],
            words: words
        )
    }

    func testGeneratesFourDistinctOptionsWithExactlyOneCorrectAnswer() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target,
            word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "subject", "môn học")
        ])
        var random = TestSeededRandomNumberGenerator(seed: 42)
        let question = try XCTUnwrap(
            QuestionGenerator.generate(for: target, in: data, using: &random)
        )

        XCTAssertEqual(question.word, target)
        XCTAssertEqual(question.options.count, 4)
        XCTAssertEqual(Set(question.options.map { $0.id }).count, 4)
        let keys = question.options.map { TextNormalizer.comparisonKey($0.text) }
        XCTAssertEqual(Set(keys).count, 4)
        XCTAssertEqual(keys.filter { $0 == "bài tập về nhà" }.count, 1)
        let correct = try XCTUnwrap(
            question.options.first { $0.id == question.correctOptionID }
        )
        XCTAssertEqual(correct.text, "bài tập về nhà")
        for option in question.options {
            let answer = AnsweredQuestion(question: question, selectedOptionID: option.id)
            XCTAssertEqual(answer.isCorrect, option.id == correct.id)
        }
    }

    func testUsesOnlySameTopicWhenEnoughMeaningsExist() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target,
            word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "subject", "môn học"),
            word("w5", "exam", "kỳ thi"),
            word("w6", "airport", "sân bay", topic: "travel")
        ])
        let allowed: Set<String> = ["thư viện", "giáo viên", "môn học", "kỳ thi"]
        for seed in UInt64(0)..<20 {
            var random = TestSeededRandomNumberGenerator(seed: seed)
            let question = try XCTUnwrap(
                QuestionGenerator.generate(for: target, in: data, using: &random)
            )
            let wrong = question.options.filter { $0.id != question.correctOptionID }
            XCTAssertEqual(wrong.count, 3)
            XCTAssertTrue(wrong.allSatisfy { allowed.contains($0.text) })
        }
    }

    func testFillsOnlyMissingSlotsFromOtherTopics() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target,
            word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "airport", "sân bay", topic: "travel"),
            word("w5", "ticket", "vé", topic: "travel")
        ])
        var random = TestSeededRandomNumberGenerator(seed: 42)
        let question = try XCTUnwrap(
            QuestionGenerator.generate(for: target, in: data, using: &random)
        )
        let wrong = Set(question.options
            .filter { $0.id != question.correctOptionID }.map { $0.text })
        XCTAssertEqual(wrong.count, 3)
        XCTAssertTrue(wrong.contains("thư viện"))
        XCTAssertTrue(wrong.contains("giáo viên"))
        XCTAssertEqual(wrong.intersection(["sân bay", "vé"]).count, 1)
    }

    func testCanBuildQuestionEntirelyFromOtherTopicDistractors() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target,
            word("w2", "airport", "sân bay", topic: "travel"),
            word("w3", "ticket", "vé", topic: "travel"),
            word("w4", "hotel", "khách sạn", topic: "travel")
        ])
        var random = TestSeededRandomNumberGenerator(seed: 42)
        let question = try XCTUnwrap(
            QuestionGenerator.generate(for: target, in: data, using: &random)
        )
        XCTAssertEqual(Set(question.options.map { $0.text }),
                       ["bài tập về nhà", "sân bay", "vé", "khách sạn"])
    }

    func testReturnsNilWhenDistinctDistractorsAreInsufficient() {
        let target = word("w1", "luggage", "hành lý", topic: "travel")
        let data = catalog([
            target,
            word("w2", "baggage", " HÀNH LÝ ", topic: "travel"),
            word("w3", "airport", "sân bay", topic: "travel"),
            word("w4", "another word", " SÂN   BAY ", topic: "travel"),
            word("w5", "ticket", "vé", topic: "travel")
        ])
        var random = TestSeededRandomNumberGenerator(seed: 42)
        XCTAssertNil(QuestionGenerator.generate(for: target, in: data, using: &random))
    }

    func testReturnsNilForEmptyQuestionTextOrMeaning() {
        let otherWords = [word("w2", "library", "thư viện"),
                          word("w3", "teacher", "giáo viên"),
                          word("w4", "subject", "môn học")]
        for target in [word("w1", "   ", "bài tập về nhà"),
                       word("w1", "homework", "   ")] {
            var random = TestSeededRandomNumberGenerator(seed: 42)
            XCTAssertNil(QuestionGenerator.generate(
                for: target, in: catalog([target] + otherWords), using: &random
            ))
        }
    }

    func testSameSeedProducesSameQuestion() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target, word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "subject", "môn học"),
            word("w5", "exam", "kỳ thi")
        ])
        var firstRandom = TestSeededRandomNumberGenerator(seed: 42)
        var secondRandom = TestSeededRandomNumberGenerator(seed: 42)
        let first = try XCTUnwrap(QuestionGenerator.generate(
            for: target, in: data, using: &firstRandom
        ))
        let second = try XCTUnwrap(QuestionGenerator.generate(
            for: target, in: data, using: &secondRandom
        ))
        XCTAssertEqual(first, second)
    }

    func testCorrectAnswerCanAppearAtDifferentPositions() throws {
        let target = word("w1", "homework", "bài tập về nhà")
        let data = catalog([
            target, word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "subject", "môn học")
        ])
        var positions: Set<Int> = []
        for seed in UInt64(0)..<20 {
            var random = TestSeededRandomNumberGenerator(seed: seed)
            let question = try XCTUnwrap(QuestionGenerator.generate(
                for: target, in: data, using: &random
            ))
            positions.insert(try XCTUnwrap(question.options.firstIndex {
                $0.id == question.correctOptionID
            }))
        }
        XCTAssertGreaterThan(positions.count, 1)
    }
    
    func testCanGenerateQuestionWithThreeDistinctDistractors() {
        let target = word(
            "w1",
            "homework",
            "bài tập về nhà"
        )

        let data = catalog([
            target,
            word("w2", "library", "thư viện"),
            word("w3", "teacher", "giáo viên"),
            word("w4", "airport", "sân bay", topic: "travel")
        ])

        XCTAssertTrue(
            QuestionGenerator.canGenerateQuestion(
                for: target,
                in: data
            )
        )
    }
    
    func testCannotGenerateQuestionWithOnlyTwoDistinctDistractors() {
        let target = word(
            "w1",
            "luggage",
            "hành lý",
            topic: "travel"
        )

        let data = catalog([
            target,
            word("w2", "baggage", " HÀNH LÝ ", topic: "travel"),
            word("w3", "airport", "sân bay", topic: "travel"),
            word("w4", "another word", " SÂN BAY ", topic: "travel"),
            word("w5", "ticket", "vé", topic: "travel")
        ])

        XCTAssertFalse(
            QuestionGenerator.canGenerateQuestion(
                for: target,
                in: data
            )
        )
    }
    
    func testQuizzableWordsFiltersWithoutChangingOrder() {
        let firstBook = word(
            "w1", "book", "quyển sách"
        )

        let airport = word(
            "w2", "airport", "sân bay", topic: "travel"
        )

        let secondBook = word(
            "w3", "book", "đặt chỗ"
        )

        let teacher = word(
            "w4", "teacher", "giáo viên"
        )

        let data = catalog([
            firstBook,
            airport,
            secondBook,
            teacher
        ])

        let result = QuestionGenerator.quizzableWords(
            in: data
        )

        XCTAssertEqual(
            result.map { $0.id },
            ["w2", "w4"]
        )
    }
}
