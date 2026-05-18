import Foundation

// MARK: - Driver Standings Response
struct DriverStandingsResponse: Codable {
    let mrData: DriverMRData
    enum CodingKeys: String, CodingKey { case mrData = "MRData" }
}
struct DriverMRData: Codable {
    let standingsTable: DriverStandingsTable
    enum CodingKeys: String, CodingKey { case standingsTable = "StandingsTable" }
}
struct DriverStandingsTable: Codable {
    let standingsLists: [DriverStandingsList]
    enum CodingKeys: String, CodingKey { case standingsLists = "StandingsLists" }
}
struct DriverStandingsList: Codable {
    let driverStandings: [DriverStanding]
    enum CodingKeys: String, CodingKey { case driverStandings = "DriverStandings" }
}
struct DriverStanding: Codable, Identifiable {
    var id: String { driver.driverId }
    let position: String
    let points: String
    let wins: String
    let driver: Driver
    let constructors: [Constructor]
    enum CodingKeys: String, CodingKey {
        case position, points, wins
        case driver = "Driver"
        case constructors = "Constructors"
    }
    var positionInt: Int { Int(position) ?? 99 }
    var pointsDouble: Double { Double(points) ?? 0 }
    var primaryConstructor: Constructor? { constructors.first }
}

// MARK: - Constructor Standings Response
struct ConstructorStandingsResponse: Codable {
    let mrData: ConstructorMRData
    enum CodingKeys: String, CodingKey { case mrData = "MRData" }
}
struct ConstructorMRData: Codable {
    let standingsTable: ConstructorStandingsTable
    enum CodingKeys: String, CodingKey { case standingsTable = "StandingsTable" }
}
struct ConstructorStandingsTable: Codable {
    let standingsLists: [ConstructorStandingsList]
    enum CodingKeys: String, CodingKey { case standingsLists = "StandingsLists" }
}
struct ConstructorStandingsList: Codable {
    let constructorStandings: [ConstructorStanding]
    enum CodingKeys: String, CodingKey { case constructorStandings = "ConstructorStandings" }
}
struct ConstructorStanding: Codable, Identifiable {
    var id: String { constructor.constructorId }
    let position: String
    let points: String
    let wins: String
    let constructor: Constructor
    enum CodingKeys: String, CodingKey {
        case position, points, wins
        case constructor = "Constructor"
    }
    var positionInt: Int { Int(position) ?? 99 }
    var pointsDouble: Double { Double(points) ?? 0 }
}

// MARK: - Driver & Constructor
struct Driver: Codable {
    let driverId: String
    let permanentNumber: String?
    let code: String?
    let givenName: String
    let familyName: String
    let nationality: String
    var fullName: String { "\(givenName) \(familyName)" }
    var flag: String { F1Flags.flag(for: nationality) }
}

struct Constructor: Codable {
    let constructorId: String
    let name: String
    let nationality: String
}

// MARK: - Race Schedule Response
struct RaceScheduleResponse: Codable {
    let mrData: RaceMRData
    enum CodingKeys: String, CodingKey { case mrData = "MRData" }
}
struct RaceMRData: Codable {
    let raceTable: RaceTable
    enum CodingKeys: String, CodingKey { case raceTable = "RaceTable" }
}
struct RaceTable: Codable {
    let season: String
    let races: [Race]
    enum CodingKeys: String, CodingKey { case season, races = "Races" }
}
struct Race: Codable, Identifiable {
    var id: String { "\(season)-\(round)" }
    let season: String
    let round: String
    let raceName: String
    let circuit: Circuit
    let date: String
    let time: String?
    enum CodingKeys: String, CodingKey {
        case season, round, raceName
        case circuit = "Circuit"
        case date, time
    }
    var roundInt: Int { Int(round) ?? 0 }
    var raceDate: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: date)
    }
    var isPast: Bool {
        guard let d = raceDate else { return false }
        return d < Date()
    }
    var formattedDate: String {
        guard let d = raceDate else { return date }
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: d)
    }
}

struct Circuit: Codable {
    let circuitId: String
    let circuitName: String
    let location: CircuitLocation
    enum CodingKeys: String, CodingKey {
        case circuitId, circuitName
        case location = "Location"
    }
}
struct CircuitLocation: Codable {
    let locality: String
    let country: String
    var flag: String { F1Flags.flag(for: country) }
}

// MARK: - Race Results Response
struct RaceResultsResponse: Codable {
    let mrData: ResultsMRData
    enum CodingKeys: String, CodingKey { case mrData = "MRData" }
}
struct ResultsMRData: Codable {
    let raceTable: ResultsRaceTable
    enum CodingKeys: String, CodingKey { case raceTable = "RaceTable" }
}
struct ResultsRaceTable: Codable {
    let races: [RaceWithResults]
    enum CodingKeys: String, CodingKey { case races = "Races" }
}
struct RaceWithResults: Codable {
    let raceName: String
    let results: [RaceResult]
    enum CodingKeys: String, CodingKey { case raceName, results = "Results" }
}
struct RaceResult: Codable, Identifiable {
    var id: String { "\(position)-\(driver.driverId)" }
    let number: String
    let position: String
    let points: String
    let driver: Driver
    let constructor: Constructor
    let laps: String
    let status: String
    let time: RaceTime?
    let fastestLap: FastestLap?
    enum CodingKeys: String, CodingKey {
        case number, position, points
        case driver = "Driver"
        case constructor = "Constructor"
        case laps, status
        case time = "Time"
        case fastestLap = "FastestLap"
    }
    var positionInt: Int { Int(position) ?? 99 }
    var isFastestLap: Bool { fastestLap?.rank == "1" }
}
struct RaceTime: Codable {
    let time: String
}
struct FastestLap: Codable {
    let rank: String
    let lap: String
    let time: RaceTime
    enum CodingKeys: String, CodingKey { case rank, lap, time = "Time" }
}
