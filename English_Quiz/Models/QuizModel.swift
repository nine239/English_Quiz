//
//  QuizModel.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

struct AnswerOption: Identifiable, Equatable {
    let id: String
    let text: String
}

struct Question: Identifiable, Equatable {
    let word: Word
    let options: [AnswerOption]
    let correctOptionID: String

    var id: String {
        word.id
    }
}

struct AnsweredQuestion: Equatable {
    let question: Question
    let selectedOptionID: String

    var isCorrect: Bool {
        selectedOptionID == question.correctOptionID
    }
}
