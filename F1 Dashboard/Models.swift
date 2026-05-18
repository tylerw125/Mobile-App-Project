import Foundation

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
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        return f.date(from: date)
    }
    var isPast: Bool {
        guard let d = raceDate else { return false }
        return d < Date()
    }
    var formattedDate: String {
        guard let d = raceDate else { return date }
        let f = DateFormatter(); f.dateFormat = "MMM d, yyyy"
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
struct RaceTime: Codable { let time: String }
struct FastestLap: Codable {
    let rank: String
    let lap: String
    let time: RaceTime
    enum CodingKeys: String, CodingKey { case rank, lap, time = "Time" }
}

struct HypRaceSeasonItem: Codable {
    let id: String
    let year: Int
    let status: String
}

struct HypRaceGrandPrix: Codable {
    let id: String
    let name: String?
    let round: Int?
    let startDate: String?
    let endDate: String?
    let schedule: [HypRaceScheduleEntry]?
    let circuit: HypRaceCircuitItem?
}

struct HypRaceScheduleEntry: Codable {
    let id: String
    let type: String
    let startDate: String?
    let endDate: String?
}

struct HypRaceCircuitItem: Codable {
    let id: String?
    let name: String?
    let location: String?
    let country: String?
}

struct HypRaceDriverStandingItem: Codable {
    let id: String?
    let position: Int?
    let points: Double?
    let wins: Int?
    let driver: HypRaceDriverItem?
    let team: HypRaceTeamItem?
}

struct HypRaceDriverItem: Codable {
    let id: String?
    let firstName: String?
    let lastName: String?
    let number: Int?
    let abbreviation: String?
    let nationality: String?
}

struct HypRaceConstructorStandingItem: Codable {
    let id: String?
    let position: Int?
    let points: Double?
    let wins: Int?
    let team: HypRaceTeamItem?
}

struct HypRaceTeamItem: Codable {
    let id: String?
    let name: String?
    let nationality: String?
}

struct HypRaceResultItem: Codable {
    let id: String?
    let position: Int?
    let points: Double?
    let laps: Int?
    let status: String?
    let time: String?
    let fastestLapRank: Int?
    let driver: HypRaceDriverItem?
    let team: HypRaceTeamItem?
}
