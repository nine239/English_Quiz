//
//  QuizViewModelTests.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import Foundation
import XCTest
@testable import English_Quiz

@MainActor
final class QuizViewModelTests: XCTestCase {

    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        addTeardownBlock {
            try FileManager.default.removeItem(at: directory)
        }

        return directory
    }

    private func makeCatalog() -> VocabularyCatalog {
        let meanings = [
            "bài tập về nhà",
            "thư viện",
            "giáo viên",
            "môn học"
        ]

        let words = meanings.enumerated().map { index, meaning in
            Word(
                id: "w\(index)",
                topicID: "school",
                text: "word\(index)",
                meaning: meaning,
                example: nil,
                sourceIndex: index
            )
        }

        return VocabularyCatalog(
            topics: [Topic(id: "school", name: "School")],
            words: words
        )
    }

    func testSavesEachAnswerAndCompletesQuiz() async throws {
        let directory = try makeDirectory()
        let store = ProgressStore(directory: directory)
        let catalog = makeCatalog()

        let today = try LocalDate(
            year: 2026, month: 12, day: 20
        )

        let viewModel = try QuizViewModel(
            topicName: "School",
            words: Array(catalog.words.prefix(2)),
            catalog: catalog,
            progressByWordID: [:],
            progressStore: store,
            today: { today }
        )

        let correctID = viewModel.currentQuestion.correctOptionID

        await viewModel.selectAnswer(correctID)

        // Gọi lần nữa không được ghi nhận thêm.
        await viewModel.selectAnswer(correctID)

        XCTAssertEqual(viewModel.answers.count, 1)
        XCTAssertTrue(viewModel.isFeedbackVisible)

        viewModel.nextQuestion()

        let wrongOption = try XCTUnwrap(
            viewModel.currentQuestion.options.first {
                $0.id != viewModel.currentQuestion.correctOptionID
            }
        )

        await viewModel.selectAnswer(wrongOption.id)
        viewModel.nextQuestion()

        XCTAssertTrue(viewModel.isCompleted)
        XCTAssertEqual(viewModel.answers.count, 2)
        XCTAssertEqual(viewModel.correctCount, 1)
        XCTAssertEqual(viewModel.incorrectAnswers.count, 1)

        // Instance mới chứng minh dữ liệu đã ghi xuống file.
        let reopened = ProgressStore(directory: directory)
        let saved = try await reopened.load(for: catalog)

        XCTAssertEqual(saved["w0"]?.box, 2)
        XCTAssertEqual(
            saved["w0"]?.nextDueDate,
            try LocalDate(year: 2026, month: 12, day: 22)
        )

        XCTAssertEqual(saved["w1"]?.box, 1)
        XCTAssertEqual(
            saved["w1"]?.nextDueDate,
            try LocalDate(year: 2026, month: 12, day: 21)
        )
    }

    func testRetrySavingDoesNotIncreaseBoxTwice() async throws {
        let directory = try makeDirectory()
        let progressURL = directory.appendingPathComponent(
            "progress.json"
        )

        // Tạo thư mục ở nơi cần là file để giả lập lỗi đọc/ghi.
        try FileManager.default.createDirectory(
            at: progressURL,
            withIntermediateDirectories: true
        )

        let catalog = makeCatalog()
        let store = ProgressStore(directory: directory)

        let today = try LocalDate(
            year: 2026, month: 12, day: 20
        )

        let viewModel = try QuizViewModel(
            topicName: "School",
            words: [catalog.words[0]],
            catalog: catalog,
            progressByWordID: [:],
            progressStore: store,
            today: { today }
        )

        await viewModel.selectAnswer(
            viewModel.currentQuestion.correctOptionID
        )

        XCTAssertEqual(viewModel.answers.count, 0)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.canRetrySaving)

        // Gỡ nguyên nhân lỗi trong thư mục test.
        try FileManager.default.removeItem(at: progressURL)

        await viewModel.retrySaving()
        await viewModel.retrySaving()

        XCTAssertEqual(viewModel.answers.count, 1)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.isFeedbackVisible)

        let saved = try await store.load(for: catalog)

        // Đúng một lần chỉ lên hộp 2.
        XCTAssertEqual(saved["w0"]?.box, 2)
    }
}
