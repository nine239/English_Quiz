//
//  QuizPlanner.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

enum QuizPlan: Equatable {
    case ready([Word])
    case noUsableWords
    case waiting(nextReviewDate: LocalDate)
}

enum QuizPlanner {

    static func plan(
        topicID: String,
        catalog: VocabularyCatalog,
        progressByWordID: [String: WordProgress],
        today: LocalDate
    ) -> QuizPlan {
        let words = QuestionGenerator
            .quizzableWords(in: catalog)
            .filter { $0.topicID == topicID }
            .sorted { $0.sourceIndex < $1.sourceIndex }

        guard !words.isEmpty else {
            return .noUsableWords
        }

        var dueWords: [(word: Word, date: LocalDate)] = []
        var unseenWords: [Word] = []
        var futureDates: [LocalDate] = []

        for word in words {
            guard let dueDate =
                progressByWordID[word.id]?.nextDueDate else {
                unseenWords.append(word)
                continue
            }

            if dueDate <= today {
                dueWords.append((word: word, date: dueDate))
            } else {
                futureDates.append(dueDate)
            }
        }

        dueWords.sort {
            if $0.date != $1.date {
                return $0.date < $1.date
            }

            return $0.word.sourceIndex < $1.word.sourceIndex
        }

        let orderedWords =
            dueWords.map { $0.word } + unseenWords

        let selectedWords = Array(orderedWords.prefix(10))

        if !selectedWords.isEmpty {
            return .ready(selectedWords)
        }

        if let nextDate = futureDates.min() {
            return .waiting(nextReviewDate: nextDate)
        }

        return .noUsableWords
    }
}
