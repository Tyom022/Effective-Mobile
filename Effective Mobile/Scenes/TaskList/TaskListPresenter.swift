//
//  TaskListPresenter.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

protocol TaskListPresentationLogic: AnyObject {
    func presentTasks(response: TaskList.Load.Response)
    func presentError(response: TaskList.ErrorState.Response)
}

final class TaskListPresenter: TaskListPresentationLogic {
    weak var viewController: TaskListDisplayLogic?

    func presentTasks(response: TaskList.Load.Response) {
        let rows = response.tasks.map { makeRow(from: $0) }
        let footer = tasksCountText(response.totalCount)
        let viewModel = TaskList.Load.ViewModel(rows: rows, footerText: footer)
        viewController?.displayTasks(viewModel: viewModel)
    }

    func presentError(response: TaskList.ErrorState.Response) {
        let viewModel = TaskList.ErrorState.ViewModel(message: response.message)
        viewController?.displayError(viewModel: viewModel)
    }

    private func makeRow(from task: TaskItem) -> TaskList.TaskRowViewModel {
        TaskList.TaskRowViewModel(
            id: task.id,
            title: task.title,
            description: task.taskDescription,
            dateText: TaskDateFormatter.displayString(from: task.createdAt),
            isCompleted: task.isCompleted
        )
    }

    private func tasksCountText(_ count: Int) -> String {
        let suffix: String
        let remainder10 = count % 10
        let remainder100 = count % 100
        if remainder100 >= 11 && remainder100 <= 14 {
            suffix = "Задач"
        } else {
            switch remainder10 {
            case 1: suffix = "Задача"
            case 2, 3, 4: suffix = "Задачи"
            default: suffix = "Задач"
            }
        }
        return "\(count) \(suffix)"
    }
}
