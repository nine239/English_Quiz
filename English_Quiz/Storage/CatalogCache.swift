//
//  CatalogCache.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

actor CatalogCache {

    private struct Envelope: Codable {
        let schemaVersion: Int
        let catalog: VocabularyCatalog
    }

    private let fileURL: URL

    init(directory: URL) {
        fileURL = directory.appendingPathComponent(
            "catalog.json"
        )
    }

    func load() throws -> VocabularyCatalog? {
        guard let saved = try AppFileStorage.read(
            Envelope.self,
            from: fileURL
        ) else {
            return nil
        }

        guard saved.schemaVersion == 1 else {
            throw LocalDataError.unsupportedVersion
        }

        return saved.catalog
    }

    func save(_ catalog: VocabularyCatalog) throws {
        let saved = Envelope(
            schemaVersion: 1,
            catalog: catalog
        )

        try AppFileStorage.write(saved, to: fileURL)
    }
}
