//
//  DataStorageTests.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import Foundation
import XCTest
@testable import English_Quiz

final class DataStorageTests: XCTestCase {

    private enum StubError: Error {
        case offline
    }

    private struct StubAPI: VocabularyFetching {
        let result: Result<Data, Error>

        func fetch() async throws -> Data {
            try result.get()
        }
    }

    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        addTeardownBlock {
            try FileManager.default.removeItem(
                at: directory
            )
        }

        return directory
    }

    private func fixtureData() throws -> Data {
        let bundle = Bundle(for: DataStorageTests.self)

        let url = try XCTUnwrap(
            bundle.url(
                forResource: "words",
                withExtension: "json",
                subdirectory: "Fixtures"
            ) ?? bundle.url(
                forResource: "words",
                withExtension: "json"
            )
        )

        return try Data(contentsOf: url)
    }

    func testLoadsNetworkThenWorksOfflineWithNewCacheInstance() async throws {
        let directory = try makeDirectory()

        let online = VocabularyRepository(
            api: StubAPI(
                result: .success(try fixtureData())
            ),
            cache: CatalogCache(directory: directory)
        )

        let first = try await online.load()

        XCTAssertFalse(first.isFromCache)
        XCTAssertEqual(first.catalog.words.count, 35)

        // Instance mới mô phỏng việc mở lại app.
        let offline = VocabularyRepository(
            api: StubAPI(result: .failure(StubError.offline)),
            cache: CatalogCache(directory: directory)
        )

        let second = try await offline.load()

        XCTAssertTrue(second.isFromCache)
        XCTAssertEqual(second.catalog, first.catalog)
    }

    func testOfflineWithoutCacheThrowsError() async throws {
        let directory = try makeDirectory()

        let repository = VocabularyRepository(
            api: StubAPI(result: .failure(StubError.offline)),
            cache: CatalogCache(directory: directory)
        )

        do {
            _ = try await repository.load()
            XCTFail("Phải báo lỗi khi offline và chưa có cache")
        } catch StubError.offline {
            // Đúng loại lỗi mong đợi.
        }
    }

    func testMalformedResponseDoesNotReplaceGoodCache() async throws {
        let directory = try makeDirectory()
        let cache = CatalogCache(directory: directory)

        let online = VocabularyRepository(
            api: StubAPI(
                result: .success(try fixtureData())
            ),
            cache: cache
        )

        let original = try await online.load()

        let broken = VocabularyRepository(
            api: StubAPI(
                result: .success(Data("invalid JSON".utf8))
            ),
            cache: cache
        )

        let fallback = try await broken.load()
        let saved = try await cache.load()

        XCTAssertTrue(fallback.isFromCache)
        XCTAssertEqual(fallback.catalog, original.catalog)
        XCTAssertEqual(saved, original.catalog)
    }

    func testProgressSurvivesReopeningAndWordIDChange() async throws {
        let directory = try makeDirectory()

        let originalWord = Word(
            id: "w039",
            topicID: "school",
            text: "pencil",
            meaning: "bút chì",
            example: nil,
            sourceIndex: 0
        )

        let dueDate = try LocalDate(
            year: 2026,
            month: 12,
            day: 27
        )

        let progress = try WordProgress(
            wordID: originalWord.id,
            box: 4,
            nextDueDate: dueDate
        )

        let firstStore = ProgressStore(
            directory: directory
        )

        try await firstStore.save(
            progress,
            for: originalWord
        )

        let updatedWord = Word(
            id: "w041",
            topicID: "school",
            text: "pencil",
            meaning: "bút chì",
            example: nil,
            sourceIndex: 0
        )

        let catalog = VocabularyCatalog(
            topics: [
                Topic(id: "school", name: "School")
            ],
            words: [updatedWord]
        )

        let reopenedStore = ProgressStore(
            directory: directory
        )

        let loaded = try await reopenedStore.load(
            for: catalog
        )

        let restored = try XCTUnwrap(loaded["w041"])

        XCTAssertEqual(restored.wordID, "w041")
        XCTAssertEqual(restored.box, 4)
        XCTAssertEqual(restored.nextDueDate, dueDate)
        XCTAssertNil(loaded["w039"])

        // Ghi đè tiến độ cùng nội dung, không tạo bản ghi mới.
        let nextProgress = try WordProgress(
            wordID: "w041",
            box: 1,
            nextDueDate: dueDate
        )

        try await reopenedStore.save(
            nextProgress,
            for: updatedWord
        )

        let latest = try await ProgressStore(
            directory: directory
        ).load(for: catalog)

        XCTAssertEqual(latest["w041"]?.box, 1)
    }

    func testCorruptProgressFileIsNotSilentlyOverwritten() async throws {
        let directory = try makeDirectory()
        let fileURL = directory.appendingPathComponent(
            "progress.json"
        )

        let corruptedData = Data("broken JSON".utf8)
        try corruptedData.write(to: fileURL)

        let word = Word(
            id: "w001",
            topicID: "school",
            text: "homework",
            meaning: "bài tập về nhà",
            example: nil,
            sourceIndex: 0
        )

        let progress = try WordProgress(wordID: word.id)
        let store = ProgressStore(directory: directory)

        do {
            try await store.save(progress, for: word)
            XCTFail("Phải báo lỗi khi file tiến độ hỏng")
        } catch is DecodingError {
            // Không tự xóa tiến độ và bắt đầu lại.
        }

        XCTAssertEqual(
            try Data(contentsOf: fileURL),
            corruptedData
        )
    }
}
