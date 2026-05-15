//
//  TaskListInteractor.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

protocol TaskListBusinessLogic: AnyObject {
    func loadTasks(request: TaskList.Load.Request)
    func searchTasks(request: TaskList.Search.Request)
    func toggleTaskCompletion(request: TaskList.ToggleComplete.Request)
    func deleteTask(request: TaskList.Delete.Request)
    func selectTask(id: UUID)
    func task(for id: UUID) -> TaskItem?
}

protocol TaskListDataStore: AnyObject {
    var selectedTask: TaskItem? { get set }
}

final class TaskListInteractor: TaskListBusinessLogic, TaskListDataStore {
    var presenter: TaskListPresentationLogic?
    private let repository: TaskRepositoryProtocol
    private let importService: FirstLaunchImportingLogic

    var selectedTask: TaskItem?
    private var cachedTasks: [TaskItem] = []

    init(repository: TaskRepositoryProtocol, importService: FirstLaunchImportingLogic) {
        self.repository = repository
        self.importService = importService
    }

    func loadTasks(request: TaskList.Load.Request) {
        importService.importIfNeeded { [weak self] _ in
            self?.fetchAllTasks()
        }
    }

    func searchTasks(request: TaskList.Search.Request) {
        repository.search(query: request.query) { [weak self] result in
            self?.handleTasksResult(result)
        }
    }

    func toggleTaskCompletion(request: TaskList.ToggleComplete.Request) {
        guard var task = cachedTasks.first(where: { $0.id == request.taskId }) else { return }
        task.isCompleted.toggle()
        repository.update(task) { [weak self] updateResult in
            switch updateResult {
            case .success:
                self?.fetchAllTasks()
            case .failure(let error):
                self?.presentError(error)
            }
        }
    }

    func selectTask(id: UUID) {
        selectedTask = cachedTasks.first { $0.id == id }
    }

    func task(for id: UUID) -> TaskItem? {
        cachedTasks.first { $0.id == id }
    }

    func deleteTask(request: TaskList.Delete.Request) {
        repository.delete(id: request.taskId) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.fetchAllTasks()
            case .failure(let error):
                self.presentError(error)
            }
        }
    }

    private func fetchAllTasks() {
        repository.fetchAll { [weak self] result in
            self?.handleTasksResult(result)
        }
    }

    private func handleTasksResult(_ result: Result<[TaskItem], Error>) {
        switch result {
        case .success(let tasks):
            cachedTasks = tasks
            repository.count { [weak self] countResult in
                let total = (try? countResult.get()) ?? tasks.count
                let response = TaskList.Load.Response(tasks: tasks, totalCount: total)
                self?.presenter?.presentTasks(response: response)
            }
        case .failure(let error):
            presentError(error)
        }
    }

    private func presentError(_ error: Error) {
        let response = TaskList.ErrorState.Response(message: error.localizedDescription)
        presenter?.presentError(response: response)
    }
}
