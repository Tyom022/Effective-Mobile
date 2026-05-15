import XCTest
@testable import Effective_Mobile

final class TaskListPresenterTests: XCTestCase {
    private var sut: TaskListPresenter!
    private var displayLogic: MockTaskListDisplayLogic!

    override func setUp() {
        super.setUp()
        sut = TaskListPresenter()
        displayLogic = MockTaskListDisplayLogic()
        sut.viewController = displayLogic
    }

    func testPresentTasks_mapsRowsAndFooter() {
        let date = Date(timeIntervalSince1970: 1_000_000)
        let task = TaskItem(
            title: "Test",
            taskDescription: "Description",
            createdAt: date,
            isCompleted: true
        )

        sut.presentTasks(response: TaskList.Load.Response(tasks: [task], totalCount: 1))

        XCTAssertEqual(displayLogic.displayedTasks?.rows.count, 1)
        XCTAssertEqual(displayLogic.displayedTasks?.rows.first?.title, "Test")
        XCTAssertEqual(displayLogic.displayedTasks?.rows.first?.isCompleted, true)
        XCTAssertEqual(displayLogic.displayedTasks?.footerText, "1 Задача")
    }

    func testPresentTasks_pluralFooter() {
        sut.presentTasks(response: TaskList.Load.Response(tasks: [], totalCount: 7))
        XCTAssertEqual(displayLogic.displayedTasks?.footerText, "7 Задач")
    }

    func testPresentError_forwardsMessage() {
        sut.presentError(response: TaskList.ErrorState.Response(message: "failure"))
        XCTAssertEqual(displayLogic.displayedError?.message, "failure")
    }
}
