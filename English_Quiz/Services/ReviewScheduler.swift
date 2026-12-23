//
//  ReviewScheduler.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

enum ReviewScheduler {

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
}
