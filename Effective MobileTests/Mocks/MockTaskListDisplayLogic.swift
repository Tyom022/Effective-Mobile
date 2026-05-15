import Foundation
@testable import Effective_Mobile

final class MockTaskListDisplayLogic: TaskListDisplayLogic {
    private(set) var displayedTasks: TaskList.Load.ViewModel?
    private(set) var displayedError: TaskList.ErrorState.ViewModel?

    func displayTasks(viewModel: TaskList.Load.ViewModel) {
        displayedTasks = viewModel
    }

    func displayError(viewModel: TaskList.ErrorState.ViewModel) {
        displayedError = viewModel
    }
}
