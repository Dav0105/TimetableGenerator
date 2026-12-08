

public struct Course {
    /// The course's unique identifier.
    public let id: Int

    /// The course's name.
    public let name: String

    public init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}