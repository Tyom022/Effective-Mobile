//
//  TaskDetailInteractor.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//
import Foundation

protocol TaskDetailBusinessLogic: AnyObject {
    func load(request: TaskDetail.Load.Request)
    func save(request: TaskDetail.Save.Request)
}

protocol TaskDetailDataStore: AnyObject {
    var mode: TaskDetail.Mode { get }
}

final class TaskDetailInteractor: TaskDetailBusinessLogic, TaskDetailDataStore {
    var presenter: TaskDetailPresentationLogic?
    private let repository: TaskRepositoryProtocol
    let mode: TaskDetail.Mode

    private var currentTask: TaskItem?

    init(repository: TaskRepositoryProtocol, mode: TaskDetail.Mode) {
        self.repository = repository
        self.mode = mode
        switch mode {
        case .create:
            currentTask = TaskItem(title: "", taskDescription: "")
        case .edit(let task):
            currentTask = task
        }
    }

    func load(request: TaskDetail.Load.Request) {
        guard let currentTask else { return }
        let response = TaskDetail.Load.Response(
            title: currentTask.title,
            description: currentTask.taskDescription,
            dateText: TaskDateFormatter.displayString(from: currentTask.createdAt)
        )
        presenter?.presentContent(response: response)
    }

    func save(request: TaskDetail.Save.Request) {
        let trimmedTitle = request.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            presenter?.presentValidationError(
                response: TaskDetail.ValidationError.Response(message: "Введите название задачи")
            )
            return
        }

        guard var task = currentTask else { return }
        task.title = trimmedTitle
        task.taskDescription = request.description.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .create:
            repository.create(task) { [weak self] result in
                self?.handleSaveResult(result)
            }
        case .edit:
            repository.update(task) { [weak self] result in
                self?.handleSaveResult(result)
            }
        }
    }

    private func handleSaveResult(_ result: Result<TaskItem, Error>) {
        switch result {
        case .success:
            let response = TaskDetail.Save.Response(success: true, message: nil)
            presenter?.presentSave(response: response)
        case .failure(let error):
            let response = TaskDetail.Save.Response(success: false, message: error.localizedDescription)
            presenter?.presentSave(response: response)
        }
    }
}
