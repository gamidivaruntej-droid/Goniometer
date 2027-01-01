import Foundation

struct Session: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    var minAngle: Int
    var maxAngle: Int
    var range: Int { maxAngle - minAngle }

    init(minAngle: Int, maxAngle: Int) { self.minAngle = minAngle; self.maxAngle = maxAngle }

    enum Keys: String, CodingKey { case id, date, minAngle, maxAngle, range }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        maxAngle = try c.decode(Int.self, forKey: .maxAngle)
        // Sessions from the previous version stored only max and range.
        minAngle = try c.decodeIfPresent(Int.self, forKey: .minAngle)
            ?? maxAngle - (try c.decode(Int.self, forKey: .range))
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Keys.self)
        try c.encode(id, forKey: .id)
        try c.encode(date, forKey: .date)
        try c.encode(minAngle, forKey: .minAngle)
        try c.encode(maxAngle, forKey: .maxAngle)
    }
}

struct Account: Codable {
    var name, email: String
    var passwordHash: String?   // legacy only; moved to Keychain on launch
    var sessions: [Session] = []
}
