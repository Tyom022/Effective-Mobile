import XCTest
@testable import Effective_Mobile

final class MockTaskDetailDisplayLogic: TaskDetailDisplayLogic {
    private(set) var content: TaskDetail.Load.ViewModel?
    private(set) var saveResult: TaskDetail.Save.ViewModel?
    private(set) var validationError: TaskDetail.ValidationError.ViewModel?

    func displayContent(viewModel: TaskDetail.Load.ViewModel) {
        content = viewModel
    }

    func displaySaveResult(viewModel: TaskDetail.Save.ViewModel) {
        saveResult = viewModel
    }

    func displayValidationError(viewModel: TaskDetail.ValidationError.ViewModel) {
        validationError = viewModel
    }
}

final class TaskDetailPresenterTests: XCTestCase {
    func testPresentContent_mapsFields() {
        let sut = TaskDetailPresenter()
        let display = MockTaskDetailDisplayLogic()
        sut.viewController = display

        sut.presentContent(
            response: TaskDetail.Load.Response(title: "Title", description: "Desc", dateText: "01/01/24")
        )

        XCTAssertEqual(display.content?.title, "Title")
        XCTAssertEqual(display.content?.description, "Desc")
        XCTAssertEqual(display.content?.dateText, "01/01/24")
    }

    func testPresentSave_successDismisses() {
        let sut = TaskDetailPresenter()
        let display = MockTaskDetailDisplayLogic()
        sut.viewController = display

        sut.presentSave(response: TaskDetail.Save.Response(success: true, message: nil))

        XCTAssertEqual(display.saveResult?.shouldDismiss, true)
    }
}
