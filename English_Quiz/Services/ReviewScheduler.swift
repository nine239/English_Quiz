//
//  ReviewScheduler.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

enum ReviewScheduler {
    private static let intervals = [1, 2, 4, 7, 14]

    static func nextBox(
        for progress: WordProgress,
        isCorrect: Bool
    ) -> Int {
        if isCorrect {
            return min(progress.box + 1, 5)
        } else {
            return 1
        }
    }
    
    static func applyAnswer(
        to progress: WordProgress,
        isCorrect: Bool,
        today: LocalDate
    ) throws -> WordProgress {
        let newBox = nextBox(
            for: progress,
            isCorrect: isCorrect
        )
        
        let interval = intervals[newBox - 1]
        
        let nextDueDate = try today.addingDays(interval)
        
        return try WordProgress(
            wordID: progress.wordID,
            box: newBox,
            nextDueDate: nextDueDate
        )
    }
}
