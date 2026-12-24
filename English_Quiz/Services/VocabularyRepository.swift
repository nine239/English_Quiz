//
//  VocabularyRepository.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

struct CatalogLoadResult {
    let catalog: VocabularyCatalog
    let isFromCache: Bool
}

enum VocabularyRepositoryError: Error {
    case noUsableWords
}

struct VocabularyRepository {

    private let api: any VocabularyFetching
    private let cache: CatalogCache

    init(
        api: any VocabularyFetching,
        cache: CatalogCache
    ) {
        self.api = api
        self.cache = cache
    }

    func loadCached() async throws -> VocabularyCatalog? {
        try await cache.load()
    }

    func load() async throws -> CatalogLoadResult {
        let catalog: VocabularyCatalog

        do {
            let data = try await api.fetch()

            let payload = try JSONDecoder().decode(
                VocabularyPayload.self,
                from: data
            )

            let topicResult = DataCleaner.cleanTopics(
                from: payload
            )

            let wordResult = DataCleaner.cleanWords(
                from: payload,
                validTopics: topicResult.topics
            )

            let sourceHadWordRecords =
                !payload.words.isEmpty ||
                !payload.wordIssues.isEmpty

            // Không thay cache tốt bằng nguồn có từ
            // nhưng không còn từ nào sau làm sạch.
            if sourceHadWordRecords && wordResult.words.isEmpty {
                throw VocabularyRepositoryError.noUsableWords
            }

            catalog = VocabularyCatalog(
                topics: topicResult.topics,
                words: wordResult.words
            )
        } catch {
            // Cache hỏng cũng không được dùng.
            if let cached = try? await cache.load() {
                return CatalogLoadResult(
                    catalog: cached,
                    isFromCache: true
                )
            }

            throw error
        }

        // Chỉ trả thành công sau khi lưu cache thành công.
        try await cache.save(catalog)

        return CatalogLoadResult(
            catalog: catalog,
            isFromCache: false
        )
    }
}
