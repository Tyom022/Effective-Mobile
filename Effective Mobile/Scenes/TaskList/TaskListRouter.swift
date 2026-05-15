//
//  TaskListRouter.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskListRoutingLogic: AnyObject {
    func routeToCreateTask()
    func routeToEditTask()
    func routeToShare(task: TaskItem)
}

protocol TaskListDataPassing: AnyObject {
    var dataStore: TaskListDataStore? { get }
}

final class TaskListRouter: TaskListRoutingLogic, TaskListDataPassing {
    weak var viewController: UIViewController?
    var dataStore: TaskListDataStore?

    func routeToCreateTask() {
        guard let navigationController = viewController?.navigationController else { return }
        let destination = TaskDetailConfigurator.buildScene(mode: .create)
        navigationController.pushViewController(destination, animated: true)
    }

    func routeToEditTask() {
        guard
            let navigationController = viewController?.navigationController,
            let task = dataStore?.selectedTask
        else { return }
        let destination = TaskDetailConfigurator.buildScene(mode: .edit(task))
        navigationController.pushViewController(destination, animated: true)
    }

    func routeToShare(task: TaskItem) {
        let text = "\(task.title)\n\(task.taskDescription)\n\(TaskDateFormatter.displayString(from: task.createdAt))"
        let activity = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        viewController?.present(activity, animated: true)
    }
}
