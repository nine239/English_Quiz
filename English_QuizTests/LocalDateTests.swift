//
//  LocalDateTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class LocalDateTests: XCTestCase {

    func testCreatesValidDate() throws {
        let date = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        XCTAssertEqual(date.year, 2026)
        XCTAssertEqual(date.month, 12)
        XCTAssertEqual(date.day, 20)
    }

    func testRejectsInvalidDates() {
        XCTAssertThrowsError(
            try LocalDate(year: 2026, month: 2, day: 30)
        )

        XCTAssertThrowsError(
            try LocalDate(year: 2026, month: 13, day: 1)
        )

        XCTAssertThrowsError(
            try LocalDate(year: 2026, month: 1, day: 0)
        )

        XCTAssertThrowsError(
            try LocalDate(year: 2026, month: 2, day: 29)
        )
    }

    func testAddsDaysAcrossMonthBoundary() throws {
        let date = try LocalDate(
            year: 2026,
            month: 4,
            day: 30
        )

        let result = try date.addingDays(1)

        XCTAssertEqual(
            result,
            try LocalDate(year: 2026, month: 5, day: 1)
        )
    }

    func testAddsDaysAcrossYearBoundary() throws {
        let date = try LocalDate(
            year: 2026,
            month: 12,
            day: 31
        )

        let result = try date.addingDays(2)

        XCTAssertEqual(
            result,
            try LocalDate(year: 2027, month: 1, day: 2)
        )
    }

    func testHandlesLeapYear() throws {
        let date = try LocalDate(
            year: 2028,
            month: 2,
            day: 28
        )

        let leapDay = try date.addingDays(1)
        let marchFirst = try leapDay.addingDays(1)

        XCTAssertEqual(
            leapDay,
            try LocalDate(year: 2028, month: 2, day: 29)
        )

        XCTAssertEqual(
            marchFirst,
            try LocalDate(year: 2028, month: 3, day: 1)
        )
    }

    func testComparesDates() throws {
        let dates = [
            try LocalDate(year: 2027, month: 1, day: 1),
            try LocalDate(year: 2026, month: 12, day: 21),
            try LocalDate(year: 2026, month: 11, day: 30),
            try LocalDate(year: 2026, month: 12, day: 20)
        ]

        XCTAssertEqual(
            dates.sorted(),
            [
                try LocalDate(year: 2026, month: 11, day: 30),
                try LocalDate(year: 2026, month: 12, day: 20),
                try LocalDate(year: 2026, month: 12, day: 21),
                try LocalDate(year: 2027, month: 1, day: 1)
            ]
        )
    }

    func testExtractsDateUsingProvidedTimeZone() throws {
        let formatter = ISO8601DateFormatter()

        let instant = try XCTUnwrap(
            formatter.date(from: "2026-12-20T18:00:00Z")
        )

        let utc = try XCTUnwrap(
            TimeZone(secondsFromGMT: 0)
        )

        let vietnam = try XCTUnwrap(
            TimeZone(identifier: "Asia/Ho_Chi_Minh")
        )

        XCTAssertEqual(
            try LocalDate(date: instant, timeZone: utc),
            try LocalDate(year: 2026, month: 12, day: 20)
        )

        XCTAssertEqual(
            try LocalDate(date: instant, timeZone: vietnam),
            try LocalDate(year: 2026, month: 12, day: 21)
        )
    }

    func testAddsCalendarDayAcrossDaylightSavingChange() throws {
        let formatter = ISO8601DateFormatter()

        let instant = try XCTUnwrap(
            formatter.date(from: "2026-03-08T07:30:00Z")
        )

        let timeZone = try XCTUnwrap(
            TimeZone(identifier: "America/Los_Angeles")
        )

        // Thời điểm này là 23:30 ngày 07/03 tại Los Angeles.
        let localDate = try LocalDate(
            date: instant,
            timeZone: timeZone
        )

        XCTAssertEqual(
            localDate,
            try LocalDate(year: 2026, month: 3, day: 7)
        )

        // Ngày 08/03 có chuyển giờ mùa hè.
        XCTAssertEqual(
            try localDate.addingDays(1),
            try LocalDate(year: 2026, month: 3, day: 8)
        )
    }

    func testEncodesAndDecodesDate() throws {
        let original = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        let data = try JSONEncoder().encode(original)

        let decoded = try JSONDecoder().decode(
            LocalDate.self,
            from: data
        )

        XCTAssertEqual(decoded, original)
    }

    func testRejectsInvalidDateWhenDecoding() {
        let json = """
        {
            "year": 2026,
            "month": 2,
            "day": 30
        }
        """

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                LocalDate.self,
                from: Data(json.utf8)
            )
        )
    }
}
