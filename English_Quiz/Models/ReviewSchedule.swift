import Foundation

struct ScheduledReview: Identifiable, Equatable {
    let word: Word
    let topicName: String
    let box: Int
    let dueDate: LocalDate

    var id: String { word.id }

    // New words have no due date and never enter the schedule.
    // An answered word in box 1 most recently had an incorrect answer.
    var lastAnswerWasWrong: Bool { box == 1 }
}

struct ReviewSchedule: Equatable {
    let due: [ScheduledReview]
    let upcoming: [ScheduledReview]
}

struct ReviewDayGroup: Identifiable {
    let date: LocalDate
    let items: [ScheduledReview]

    var id: LocalDate { date }
}
