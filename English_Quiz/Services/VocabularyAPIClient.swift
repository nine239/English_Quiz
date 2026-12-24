//
//  VocabularyAPIClient.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

protocol VocabularyFetching {
    func fetch() async throws -> Data
}

enum VocabularyAPIError: Error {
    case invalidResponse
    case httpStatus(Int)
}

struct VocabularyAPIClient: VocabularyFetching {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetch() async throws -> Data {
        let url = URL(
            string: "https://devworldvn.com/assets/data/intern-assignment/words.json"
        )!

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await session.data(
            for: request
        )

        guard let response = response as? HTTPURLResponse else {
            throw VocabularyAPIError.invalidResponse
        }

        guard (200...299).contains(response.statusCode) else {
            throw VocabularyAPIError.httpStatus(
                response.statusCode
            )
        }

        return data
    }
}
