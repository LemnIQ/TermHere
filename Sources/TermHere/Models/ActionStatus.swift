enum ActionStatus: Equatable {
    case idle
    case running
    case success(String)
    case failure(String)

    var isRunning: Bool {
        self == .running
    }
}
