import XCTest
@testable import Effective_Mobile

final class TaskListInteractorTests: XCTestCase {
    private var repository: MockTaskRepository!
    private var importService: MockImportService!
    private var presenter: TaskListPresenter!
    private var displayLogic: MockTaskListDisplayLogic!
    private var sut: TaskListInteractor!

    override func setUp() {
        super.setUp()
        repository = MockTaskRepository()
        importService = MockImportService()
        presenter = TaskListPresenter()
        displayLogic = MockTaskListDisplayLogic()
        presenter.viewController = displayLogic
        sut = TaskListInteractor(repository: repository, importService: importService)
        sut.presenter = presenter
    }

    func testLoadTasks_triggersImportAndPresentsTasks() {
        let expectation = expectation(description: "tasks presented")
        let task = TaskItem(title: "A", taskDescription: "B")
        repository.tasks = [task]

        sut.loadTasks(request: TaskList.Load.Request())

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertEqual(self.importService.importCallCount, 1)
            XCTAssertEqual(self.displayLogic.displayedTasks?.rows.count, 1)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1)
    }

    func testToggleTaskCompletion_updatesStatus() {
        let expectation = expectation(description: "toggle complete")
        var task = TaskItem(title: "A", taskDescription: "B", isCompleted: false)
        repository.tasks = [task]

        sut.loadTasks(request: TaskList.Load.Request())

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.sut.toggleTaskCompletion(request: TaskList.ToggleComplete.Request(taskId: task.id))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                XCTAssertEqual(self.repository.tasks.first?.isCompleted, true)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 2)
    }

    func testDeleteTask_removesItem() {
        let expectation = expectation(description: "delete")
        let task = TaskItem(title: "A", taskDescription: "B")
        repository.tasks = [task]
        sut.loadTasks(request: TaskList.Load.Request())

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.sut.deleteTask(request: TaskList.Delete.Request(taskId: task.id))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                XCTAssertTrue(self.repository.tasks.isEmpty)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 2)
    }
}
