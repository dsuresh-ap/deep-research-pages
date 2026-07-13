import Vapor

func routes(_ app: Application) throws {
    try app.register(collection: HomeController())

    // Liveness probe used by Fly health checks and CI.
    app.get("health") { _ async -> Response in
        Response(status: .ok, body: .init(string: "ok"))
    }
}
