import XCTest
@testable import Effective_Mobile

final class MockAPIWorker: TodoAPIWorkingLogic {
    var result: Result<[TaskItem], Error> = .success([])
    private(set) var fetchCallCount = 0

    func fetchTodos(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        fetchCallCount += 1
        completion(result)
    }
}

final class FirstLaunchImportServiceTests: XCTestCase {
    func testImportIfNeeded_skipsWhenFlagSet() {
        let defaults = UserDefaults(suiteName: "FirstLaunchImportServiceTests")!
        defaults.removePersistentDomain(forName: "FirstLaunchImportServiceTests")
        defaults.set(true, forKey: "didImportTodosFromAPI")

        let repository = MockTaskRepository()
        let api = MockAPIWorker()
        let sut = FirstLaunchImportService(repository: repository, apiWorker: api, defaults: defaults)

        let expectation = expectation(description: "completed")
        sut.importIfNeeded { result in
            if case .success = result {
                XCTAssertEqual(api.fetchCallCount, 0)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 1)
    }

    func testImportIfNeeded_fetchesWhenDatabaseEmpty() {
        let defaults = UserDefaults(suiteName: "FirstLaunchImportServiceTests2")!
        defaults.removePersistentDomain(forName: "FirstLaunchImportServiceTests2")

        let repository = MockTaskRepository()
        let api = MockAPIWorker()
        api.result = .success([TaskItem(title: "API", taskDescription: "From API")])

        let sut = FirstLaunchImportService(repository: repository, apiWorker: api, defaults: defaults)

        let expectation = expectation(description: "imported")
        sut.importIfNeeded { _ in
            XCTAssertEqual(api.fetchCallCount, 1)
            XCTAssertEqual(repository.tasks.count, 1)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1)
    }
}
