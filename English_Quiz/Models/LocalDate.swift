//
//  LocalDate.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

struct LocalDate: Codable, Hashable, Comparable {
    let year: Int
    let month: Int
    let day: Int

    enum ValidationError: Error {
        case invalidDate
    }

    private static var calculationCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    init(year: Int, month: Int, day: Int) throws {
        guard Self.makeDate(
            year: year,
            month: month,
            day: day
        ) != nil else {
            throw ValidationError.invalidDate
        }

        self.year = year
        self.month = month
        self.day = day
    }

    init(
        date: Date,
        timeZone: TimeZone = .current
    ) throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let components = calendar.dateComponents(
            [.year, .month, .day],
            from: date
        )

        guard let year = components.year,
              let month = components.month,
              let day = components.day else {
            throw ValidationError.invalidDate
        }

        try self.init(
            year: year,
            month: month,
            day: day
        )
    }

    func addingDays(_ numberOfDays: Int) throws -> LocalDate {
        let calendar = Self.calculationCalendar

        guard let date = Self.makeDate(
            year: year,
            month: month,
            day: day
        ),
        let result = calendar.date(
            byAdding: .day,
            value: numberOfDays,
            to: date
        ) else {
            throw ValidationError.invalidDate
        }

        return try LocalDate(
            date: result,
            timeZone: calendar.timeZone
        )
    }

    static func < (lhs: LocalDate, rhs: LocalDate) -> Bool {
        if lhs.year != rhs.year {
            return lhs.year < rhs.year
        }

        if lhs.month != rhs.month {
            return lhs.month < rhs.month
        }

        return lhs.day < rhs.day
    }

    private static func makeDate(
        year: Int,
        month: Int,
        day: Int
    ) -> Date? {
        guard (1...9999).contains(year),
              (1...12).contains(month),
              (1...31).contains(day) else {
            return nil
        }

        let calendar = calculationCalendar

        let components = DateComponents(
            year: year,
            month: month,
            day: day,
            hour: 12
        )

        guard let date = calendar.date(from: components) else {
            return nil
        }

        let actual = calendar.dateComponents(
            [.year, .month, .day],
            from: date
        )

        guard actual.year == year,
              actual.month == month,
              actual.day == day else {
            return nil
        }

        return date
    }

    private enum CodingKeys: String, CodingKey {
        case year
        case month
        case day
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        let year = try container.decode(
            Int.self,
            forKey: .year
        )

        let month = try container.decode(
            Int.self,
            forKey: .month
        )

        let day = try container.decode(
            Int.self,
            forKey: .day
        )

        do {
            try self.init(
                year: year,
                month: month,
                day: day
            )
        } catch {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Invalid calendar date"
                )
            )
        }
    }
}
