//
//  TaskDetailPresenter.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

protocol TaskDetailPresentationLogic: AnyObject {
    func presentContent(response: TaskDetail.Load.Response)
    func presentSave(response: TaskDetail.Save.Response)
    func presentValidationError(response: TaskDetail.ValidationError.Response)
}

final class TaskDetailPresenter: TaskDetailPresentationLogic {
    weak var viewController: TaskDetailDisplayLogic?

    func presentContent(response: TaskDetail.Load.Response) {
        let viewModel = TaskDetail.Load.ViewModel(
            title: response.title,
            description: response.description,
            dateText: response.dateText
        )
        viewController?.displayContent(viewModel: viewModel)
    }

    func presentSave(response: TaskDetail.Save.Response) {
        let viewModel = TaskDetail.Save.ViewModel(
            shouldDismiss: response.success,
            message: response.message
        )
        viewController?.displaySaveResult(viewModel: viewModel)
    }

    func presentValidationError(response: TaskDetail.ValidationError.Response) {
        let viewModel = TaskDetail.ValidationError.ViewModel(message: response.message)
        viewController?.displayValidationError(viewModel: viewModel)
    }
}
