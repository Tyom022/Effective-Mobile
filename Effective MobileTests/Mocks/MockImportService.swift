import Foundation
@testable import Effective_Mobile

final class MockImportService: FirstLaunchImportingLogic {
    var importResult: Result<Void, Error> = .success(())
    private(set) var importCallCount = 0

    func importIfNeeded(completion: @escaping (Result<Void, Error>) -> Void) {
        importCallCount += 1
        completion(importResult)
    }
}
