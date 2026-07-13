import Fluent
import Foundation

// Throwaway Phase 0 model: exists only to prove database connectivity.
// Replaced by real models (User, Document, Tag) in Phase 1.
final class Ping: Model, @unchecked Sendable {
    static let schema = "pings"

    @ID(key: .id)
    var id: UUID?

    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?

    init() {}
}
