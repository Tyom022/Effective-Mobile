//
//  TaskDetailConfigurator.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

enum TaskDetailConfigurator {
    static func buildScene(mode: TaskDetail.Mode) -> UIViewController {
        let viewController = TaskDetailViewController()
        let presenter = TaskDetailPresenter()
        let repository = CoreDataTaskRepository()
        let interactor = TaskDetailInteractor(repository: repository, mode: mode)
        let router = TaskDetailRouter()
        viewController.interactor = interactor
        viewController.router = router
        presenter.viewController = viewController
        interactor.presenter = presenter
        router.viewController = viewController
        return viewController
    }
}
