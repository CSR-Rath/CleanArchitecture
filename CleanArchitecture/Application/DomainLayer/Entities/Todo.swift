import Foundation

struct Todo: Identifiable, Equatable {
    let id: Int
    let userId: Int
    let title: String
    let completed: Bool
}
