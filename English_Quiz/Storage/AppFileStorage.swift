//
//  AppFileStorage.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

enum LocalDataError: Error {
    case unsupportedVersion
    case wordIDMismatch
}

enum AppFileStorage {

    static func applicationDirectory() throws -> URL {
        let baseURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        return baseURL.appendingPathComponent(
            "English_Quiz",
            isDirectory: true
        )
    }

    static func read<T: Decodable>(
        _ type: T.Type,
        from url: URL
    ) throws -> T? {
        guard FileManager.default.fileExists(
            atPath: url.path
        ) else {
            return nil
        }

        let data = try Data(contentsOf: url)

        return try JSONDecoder().decode(
            type,
            from: data
        )
    }

    static func write<T: Encodable>(
        _ value: T,
        to url: URL
    ) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        let data = try JSONEncoder().encode(value)

        try data.write(
            to: url,
            options: .atomic
        )
    }
}
