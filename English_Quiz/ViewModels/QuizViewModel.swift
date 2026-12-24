//
//  QuizViewModel.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//


import Foundation
import Observation

@MainActor
@Observable
final class QuizViewModel {
    enum PreparationError: Error {
        case noCatalog
        case noQuestions
        case invalidQuestion
    }

    let topicName: String
    let questions: [Question]

    private(set) var currentIndex = 0
    private(set) var selectedOptionID: String?
    private(set) var answers: [AnsweredQuestion] = []

    private(set) var isSaving = false
    private(set) var isFeedbackVisible = false
    private(set) var isCompleted = false
    private(set) var errorMessage: String?

    private let catalog: VocabularyCatalog
    private let progressStore: ProgressStore
    private let today: () throws -> LocalDate

    private var progressByWordID: [String: WordProgress]

    private struct PendingAnswer {
        let answer: AnsweredQuestion
        let progress: WordProgress
    }

    private var pendingAnswer: PendingAnswer?

    init(
        topicName: String,
        words: [Word],
        catalog: VocabularyCatalog,
        progressByWordID: [String: WordProgress],
        progressStore: ProgressStore,
        today: @escaping () throws -> LocalDate = {
            try LocalDate(date: Date())
        }
    ) throws {
        guard !words.isEmpty else {
            throw PreparationError.noQuestions
        }

        var random = SystemRandomNumberGenerator()
        var generatedQuestions: [Question] = []

        for word in words {
            guard let question = QuestionGenerator.generate(
                for: word,
                in: catalog,
                using: &random
            ) else {
                throw PreparationError.invalidQuestion
            }

            generatedQuestions.append(question)
        }

        self.catalog = catalog
        self.topicName = topicName
        self.questions = generatedQuestions
        self.progressByWordID = progressByWordID
        self.progressStore = progressStore
        self.today = today
    }

    var currentQuestion: Question {
        questions[currentIndex]
    }

    var correctCount: Int {
        answers.filter { $0.isCorrect }.count
    }

    var incorrectAnswers: [AnsweredQuestion] {
        answers.filter { !$0.isCorrect }
    }

    var completionProgress: Double {
        Double(answers.count) / Double(questions.count)
    }

    var currentAnswerIsCorrect: Bool {
        selectedOptionID == currentQuestion.correctOptionID
    }

    var canRetrySaving: Bool {
        pendingAnswer != nil && !isSaving
    }

    var nextReviewDate: LocalDate? {
        guard isFeedbackVisible else { return nil }
        return progressByWordID[currentQuestion.word.id]?.nextDueDate
    }

    func makeReviewScheduleViewModel() -> ReviewScheduleViewModel {
        ReviewScheduleViewModel(
            catalog: catalog,
            progressStore: progressStore,
            today: today
        )
    }

    func selectAnswer(_ optionID: String) async {
        guard !isCompleted,
              !isSaving,
              selectedOptionID == nil,
              currentQuestion.options.contains(
                where: { $0.id == optionID }
              ) else {
            return
        }

        errorMessage = nil

        do {
            let question = currentQuestion

            let currentProgress: WordProgress

            if let saved = progressByWordID[question.word.id] {
                currentProgress = saved
            } else {
                currentProgress = try WordProgress(
                    wordID: question.word.id
                )
            }

            let updatedProgress = try ReviewScheduler.applyAnswer(
                to: currentProgress,
                isCorrect: optionID == question.correctOptionID,
                today: try today()
            )

            pendingAnswer = PendingAnswer(
                answer: AnsweredQuestion(
                    question: question,
                    selectedOptionID: optionID
                ),
                progress: updatedProgress
            )

            // Khóa lựa chọn trước khi bắt đầu await.
            selectedOptionID = optionID

            await retrySaving()
        } catch {
            errorMessage =
                "Chưa ghi nhận được câu trả lời. Vui lòng chọn lại."
        }
    }

    func retrySaving() async {
        guard !isSaving,
              let pending = pendingAnswer else {
            return
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            try await progressStore.save(
                pending.progress,
                for: pending.answer.question.word
            )

            progressByWordID[pending.progress.wordID] =
                pending.progress

            answers.append(pending.answer)

            pendingAnswer = nil
            isFeedbackVisible = true
        } catch {
            errorMessage =
                "Chưa lưu được tiến độ. Nhấn thử lại trước khi tiếp tục."
        }
    }

    func nextQuestion() {
        guard isFeedbackVisible,
              !isSaving,
              !isCompleted else {
            return
        }

        if currentIndex + 1 == questions.count {
            isCompleted = true
        } else {
            currentIndex += 1
            selectedOptionID = nil
            isFeedbackVisible = false
            errorMessage = nil
        }
    }
}
