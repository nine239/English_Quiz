//
//  ProgressStore.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import Foundation

actor ProgressStore {

    private struct WordIdentity: Codable, Equatable {
        let topicID: String
        let textKey: String
        let meaningKey: String

        init(word: Word) {
            topicID = word.topicID
            textKey = TextNormalizer.comparisonKey(
                word.text
            )
            meaningKey = TextNormalizer.comparisonKey(
                word.meaning
            )
        }
    }

    private struct Record: Codable {
        let identity: WordIdentity
        let progress: WordProgress
    }

    private struct Envelope: Codable {
        let schemaVersion: Int
        var records: [Record]
    }

    private let fileURL: URL

    init(directory: URL) {
        fileURL = directory.appendingPathComponent(
            "progress.json"
        )
    }

    private func readEnvelope() throws -> Envelope {
        guard let saved = try AppFileStorage.read(
            Envelope.self,
            from: fileURL
        ) else {
            return Envelope(
                schemaVersion: 1,
                records: []
            )
        }

        guard saved.schemaVersion == 1 else {
            throw LocalDataError.unsupportedVersion
        }

        return saved
    }

    func load(
        for catalog: VocabularyCatalog
    ) throws -> [String: WordProgress] {
        let saved = try readEnvelope()
        var result: [String: WordProgress] = [:]

        for word in catalog.words {
            let identity = WordIdentity(word: word)

            guard let record = saved.records.first(
                where: { $0.identity == identity }
            ) else {
                continue
            }

            // Gắn tiến độ với ID hiện tại của từ.
            result[word.id] = try WordProgress(
                wordID: word.id,
                box: record.progress.box,
                nextDueDate: record.progress.nextDueDate
            )
        }

        return result
    }

    func save(
        _ progress: WordProgress,
        for word: Word
    ) throws {
        guard progress.wordID == word.id else {
            throw LocalDataError.wordIDMismatch
        }

        var saved = try readEnvelope()

        let record = Record(
            identity: WordIdentity(word: word),
            progress: progress
        )

        if let index = saved.records.firstIndex(
            where: { $0.identity == record.identity }
        ) {
            saved.records[index] = record
        } else {
            saved.records.append(record)
        }

        try AppFileStorage.write(saved, to: fileURL)
    }
}
