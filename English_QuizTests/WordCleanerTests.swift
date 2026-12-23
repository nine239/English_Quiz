//
//  WordCleanerTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class WordCleaningTests: XCTestCase {

    private func cleanWords(
        json: String
    ) throws -> WordCleanResult {
        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: Data(json.utf8)
        )

        let topicResult = DataCleaner.cleanTopics(
            from: payload
        )

        return DataCleaner.cleanWords(
            from: payload,
            validTopics: topicResult.topics
        )
    }

    func testNormalizesValidWord() throws {
        let result = try cleanWords(
            json: """
            {
                "topics": [
                    {"id": "school", "name": "School"}
                ],
                "words": [
                    {
                        "id": " w001 ",
                        "topicId": " school ",
                        "word": "  Homework ",
                        "meaning": " bài   tập về nhà ",
                        "example": " I finish my homework. "
                    }
                ]
            }
            """
        )

        XCTAssertEqual(
            result.words,
            [
                Word(
                    id: "w001",
                    topicID: "school",
                    text: "Homework",
                    meaning: "bài tập về nhà",
                    example: "I finish my homework.",
                    sourceIndex: 0
                )
            ]
        )

        XCTAssertTrue(result.issues.isEmpty)
    }

    func testRejectsInvalidRequiredFields() throws {
        let result = try cleanWords(
            json: """
            {
                "topics": [
                    {"id": "school", "name": "School"}
                ],
                "words": [
                    {
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "bài tập"
                    },
                    {
                        "id": "w002",
                        "word": "library",
                        "meaning": "thư viện"
                    },
                    {
                        "id": "w003",
                        "topicId": "animals",
                        "word": "elephant",
                        "meaning": "con voi"
                    },
                    {
                        "id": "w004",
                        "topicId": "school",
                        "word": "   ",
                        "meaning": "giáo viên"
                    },
                    {
                        "id": "w005",
                        "topicId": "school",
                        "word": "teacher",
                        "meaning": null
                    },
                    {
                        "id": "w006",
                        "topicId": "school",
                        "word": "lesson",
                        "meaning": "   "
                    }
                ]
            }
            """
        )

        XCTAssertTrue(result.words.isEmpty)

        XCTAssertEqual(
            result.issues.map { $0.reason },
            [
                .invalidID,
                .invalidTopicID,
                .unknownTopicID("animals"),
                .invalidText,
                .invalidMeaning,
                .invalidMeaning
            ]
        )

        XCTAssertEqual(
            result.issues.map { $0.sourceIndex },
            [0, 1, 2, 3, 4, 5]
        )
    }

    func testKeepsWordsWithoutExamples() throws {
        let result = try cleanWords(
            json: """
            {
                "topics": [
                    {"id": "travel", "name": "Travel"}
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "travel",
                        "word": "hotel",
                        "meaning": "khách sạn"
                    },
                    {
                        "id": "w002",
                        "topicId": "travel",
                        "word": "ticket",
                        "meaning": "vé",
                        "example": "   "
                    }
                ]
            }
            """
        )

        XCTAssertEqual(result.words.count, 2)

        XCTAssertTrue(
            result.words.allSatisfy {
                $0.example == nil
            }
        )

        XCTAssertTrue(result.issues.isEmpty)
    }

    func testRejectsWordReferencingInvalidTopic() throws {
        let result = try cleanWords(
            json: """
            {
                "topics": [
                    {"id": "school", "name": ""}
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "bài tập về nhà"
                    }
                ]
            }
            """
        )

        XCTAssertTrue(result.words.isEmpty)

        XCTAssertEqual(
            result.issues.first?.reason,
            .unknownTopicID("school")
        )
    }

    func testPreservesDecodeIssuesAndSourceIndices() throws {
        let result = try cleanWords(
            json: """
            {
                "topics": [
                    {"id": "school", "name": "School"}
                ],
                "words": [
                    123,
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "bài tập về nhà"
                    }
                ]
            }
            """
        )

        XCTAssertEqual(
            result.words.map { $0.sourceIndex },
            [1]
        )

        XCTAssertEqual(result.issues.count, 1)
        XCTAssertEqual(result.issues.first?.sourceIndex, 0)

        guard let issue = result.issues.first else {
            XCTFail("Phải giữ lại lỗi decode")
            return
        }

        guard case .decodingFailure = issue.reason else {
            XCTFail("Phải là lỗi decode")
            return
        }
    }

    func testReassignsDuplicateIDForDifferentWord() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "pencil",
                        "meaning": "nghĩa"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.map { $0.text }, ["homework", "pencil"])
        XCTAssertEqual(result.words.map { $0.id }, ["w001", "w002"])
        XCTAssertEqual(result.words.map { $0.sourceIndex }, [1, 2])
        XCTAssertEqual(result.issues.map { $0.reason }, [
            .invalidText,
            .reassignedID(originalID: "w001", newID: "w002")
        ])
    }

    func testGeneratedIDsAvoidLaterSourceIDs() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "pencil",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "teacher",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w002",
                        "topicId": "school",
                        "word": "library",
                        "meaning": "nghĩa"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.map { $0.id }, ["w001", "w003", "w004", "w002"])
        XCTAssertEqual(Set(result.words.map { $0.id }).count, result.words.count)
        XCTAssertEqual(result.issues.map { $0.reason }, [
            .reassignedID(originalID: "w001", newID: "w003"),
            .reassignedID(originalID: "w001", newID: "w004")
        ])
    }

    func testDuplicateContentIsRemovedBeforeIDAllocation() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "bài tập"
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": " Homework ",
                        "meaning": " BÀI   TẬP "
                    },
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "pencil",
                        "meaning": "bút chì"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.map { $0.id }, ["w001", "w002"])
        XCTAssertEqual(result.issues.map { $0.reason }, [
            .duplicateContent,
            .reassignedID(originalID: "w001", newID: "w002")
        ])
    }

    func testKeepsDifferentWordsWithSameMeaning() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "luggage",
                        "meaning": "hành lý"
                    },
                    {
                        "id": "w002",
                        "topicId": "school",
                        "word": "baggage",
                        "meaning": "hành lý"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.map { $0.text }, ["luggage", "baggage"])
        XCTAssertTrue(result.issues.isEmpty)
    }

    func testDuplicateContentDoesNotConsumeItsSourceID() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "homework",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w002",
                        "topicId": "school",
                        "word": " Homework ",
                        "meaning": "nghĩa"
                    },
                    {
                        "id": "w002",
                        "topicId": "school",
                        "word": "library",
                        "meaning": "nghĩa"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.map { $0.id }, ["w001", "w002"])
        XCTAssertEqual(result.issues.map { $0.reason }, [.duplicateContent])
    }

    func testContentKeyIncludesTopicAndMeaning() throws {
        let result = try cleanWords(json: """
            {
                "topics": [
                    {
                        "id": "school",
                        "name": "School"
                    },
                    {
                        "id": "travel",
                        "name": "Travel"
                    }
                ],
                "words": [
                    {
                        "id": "w001",
                        "topicId": "school",
                        "word": "book",
                        "meaning": "quyển sách"
                    },
                    {
                        "id": "w002",
                        "topicId": "travel",
                        "word": "book",
                        "meaning": "quyển sách"
                    },
                    {
                        "id": "w003",
                        "topicId": "travel",
                        "word": "book",
                        "meaning": "đặt chỗ"
                    }
                ]
            }
            """)
        XCTAssertEqual(result.words.count, 3)
        XCTAssertTrue(result.issues.isEmpty)
    }
}
