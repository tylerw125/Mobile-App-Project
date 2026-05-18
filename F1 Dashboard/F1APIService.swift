import Foundation
import SwiftUI

@MainActor
class F1APIService: ObservableObject {
    @Published var driverStandings: [DriverStanding] = []
    @Published var constructorStandings: [ConstructorStanding] = []
    @Published var raceSchedule: [Race] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var currentSeasonId: String? = nil
    private var grandPrixIdByRound: [String: String] = [:]
    private var mainRaceIdByGrandPrixId: [String: String] = [:]

    private let baseURL   = "https://hyprace-api.p.rapidapi.com/v2"
    private let rapidKey  = "a5444f72e3msh4046c54d05fc0c9p103714jsnece12ade4b85"
    private let rapidHost = "hyprace-api.p.rapidapi.com"

    private func makeRequest(path: String) -> URLRequest? {
        guard let url = URL(string: "\(baseURL)\(path)") else { return nil }
        var req = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 10.0)
        req.httpMethod = "GET"
        req.setValue(rapidKey,  forHTTPHeaderField: "x-rapidapi-key")
        req.setValue(rapidHost, forHTTPHeaderField: "x-rapidapi-host")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return req
    }

    private func fetch(_ req: URLRequest) async throws -> Data? {
        let (data, response) = try await URLSession.shared.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        let url = req.url?.absoluteString ?? ""

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let message = json["message"] as? String {
            print("[\(status)] \(url)")
            print("API message: \"\(message)\"")
            if message.lowercased().contains("subscribe") {
                print("Not subscribed — visit https://rapidapi.com/hyprace-hyprace-default/api/hyprace-api/pricing")
            } else if message.lowercased().contains("exceeded") || message.lowercased().contains("limit") {
                print("Rate limit hit — Pro plan: 200 calls/day, 4000/month")
            } else if message.lowercased().contains("invalid") || status == 401 || status == 403 {
                print("Auth error — check your x-rapidapi-key value")
            }
            errorMessage = "API: \(message)"
            return nil
        }

        guard status == 200 else {
            print("[\(status)] Unexpected status for \(url)")
            return nil
        }
        return data
    }

    private func decodeArray<T: Codable>(_ type: T.Type, from data: Data) throws -> [T] {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return try JSONDecoder().decode([T].self, from: data)
        }

        print("Response keys: \(Array(json.keys).sorted())")

        let candidateKeys = ["data", "items", "results", "seasons", "grandsPrix",
                             "drivers", "teams", "standings", "races"]
        for key in candidateKeys {
            if let arr = json[key] {
                let arrData = try JSONSerialization.data(withJSONObject: arr)
                return try JSONDecoder().decode([T].self, from: arrData)
            }
        }

        for (key, value) in json {
            if let arr = value as? [[String: Any]] {
                print("Using array at key: '\(key)'")
                let arrData = try JSONSerialization.data(withJSONObject: arr)
                return try JSONDecoder().decode([T].self, from: arrData)
            }
        }

        print("WARNING: no array found. Keys: \(Array(json.keys))")
        return []
    }

    func fetchAll() async {
        isLoading = true; errorMessage = nil
        await ensureSeasonId()
        async let d: Void = fetchDriverStandings()
        async let c: Void = fetchConstructorStandings()
        async let r: Void = fetchRaceSchedule()
        _ = await (d, c, r)
        isLoading = false
    }

    private func ensureSeasonId() async {
        guard currentSeasonId == nil else { return }
        guard let req = makeRequest(path: "/seasons?pageSize=1&pageNumber=1&year=2025&isCurrent=true") else { return }
        do {
            guard let data = try await fetch(req) else { return }
            let items = try decodeArray(HypRaceSeasonItem.self, from: data)
            currentSeasonId = items.first?.id
            print("Season ID: \(currentSeasonId ?? "nil — check subscription/key")")
        } catch {
            print("Season fetch error: \(error)")
        }
    }

    func fetchDriverStandings() async {
        await ensureSeasonId()
        let seasonParam = currentSeasonId.map { "seasonId=\($0)" } ?? "year=2025"
        guard let req = makeRequest(path: "/drivers-standings?\(seasonParam)&pageSize=25&pageNumber=1") else {
            driverStandings = mockDrivers; return
        }
        do {
            guard let data = try await fetch(req) else {
                driverStandings = mockDrivers; return
            }
            let items = try decodeArray(HypRaceDriverStandingItem.self, from: data)
            let mapped = items.compactMap { mapDriverStanding($0) }
            driverStandings = mapped.isEmpty ? mockDrivers : mapped
        } catch {
            print("Driver standings error: \(error)")
            driverStandings = mockDrivers; errorMessage = "Offline data"
        }
    }

    func fetchConstructorStandings() async {
        await ensureSeasonId()
        let seasonParam = currentSeasonId.map { "seasonId=\($0)" } ?? "year=2025"
        guard let req = makeRequest(path: "/constructors-standings?\(seasonParam)&pageSize=15&pageNumber=1") else {
            constructorStandings = mockConstructors; return
        }
        do {
            guard let data = try await fetch(req) else {
                constructorStandings = mockConstructors; return
            }
            let items = try decodeArray(HypRaceConstructorStandingItem.self, from: data)
            let mapped = items.compactMap { mapConstructorStanding($0) }
            constructorStandings = mapped.isEmpty ? mockConstructors : mapped
        } catch {
            print("Constructor standings error: \(error)")
            constructorStandings = mockConstructors; errorMessage = "Offline data"
        }
    }

    func fetchRaceSchedule() async {
        await ensureSeasonId()
        let seasonParam = currentSeasonId.map { "seasonId=\($0)" } ?? "year=2025"
        guard let req = makeRequest(path: "/grands-prix?\(seasonParam)&pageSize=30&pageNumber=1") else {
            raceSchedule = mockRaces; return
        }
        do {
            guard let data = try await fetch(req) else {
                raceSchedule = mockRaces; return
            }
            let items = try decodeArray(HypRaceGrandPrix.self, from: data)
            var mapped: [Race] = []
            for (idx, gp) in items.enumerated() {
                let round = String(gp.round ?? (idx + 1))
                grandPrixIdByRound[round] = gp.id
                if let mainRace = gp.schedule?.first(where: { $0.type == "MainRace" }) {
                    mainRaceIdByGrandPrixId[gp.id] = mainRace.id
                }
                if let race = mapGrandPrix(gp, round: round) {
                    mapped.append(race)
                }
            }
            raceSchedule = mapped.isEmpty
                ? mockRaces
                : mapped.sorted { $0.roundInt < $1.roundInt }
        } catch {
            print("Race schedule error: \(error)")
            raceSchedule = mockRaces; errorMessage = "Offline data"
        }
    }

    func fetchRaceResults(season: String, round: String) async -> [RaceResult] {
        guard let gpId = grandPrixIdByRound[round] else {
            print("No grandPrixId cached for round \(round)")
            return []
        }
        var raceId = mainRaceIdByGrandPrixId[gpId]
        if raceId == nil {
            raceId = await fetchMainRaceId(grandPrixId: gpId)
        }
        guard let raceId = raceId else {
            print("No raceId found for grandPrixId \(gpId)")
            return []
        }
        guard let req = makeRequest(path: "/grands-prix/\(gpId)/races/\(raceId)/results") else { return [] }
        do {
            guard let data = try await fetch(req) else { return [] }
            let items = try decodeArray(HypRaceResultItem.self, from: data)
            return items.compactMap { mapRaceResult($0) }
        } catch {
            print("Race results error: \(error)")
            return []
        }
    }

    private func fetchMainRaceId(grandPrixId: String) async -> String? {
        guard let req = makeRequest(path: "/grands-prix/\(grandPrixId)/races") else { return nil }
        do {
            guard let data = try await fetch(req) else { return nil }
            let items = try decodeArray(HypRaceScheduleEntry.self, from: data)
            let mainRace = items.first(where: { $0.type == "MainRace" }) ?? items.first
            if let id = mainRace?.id {
                mainRaceIdByGrandPrixId[grandPrixId] = id
                return id
            }
        } catch {
            print("Fetch race ID error: \(error)")
        }
        return nil
    }

    private func mapDriverStanding(_ item: HypRaceDriverStandingItem) -> DriverStanding? {
        guard let d = item.driver else { return nil }
        let driver = Driver(
            driverId:        d.id ?? UUID().uuidString,
            permanentNumber: d.number.map { String($0) },
            code:            d.abbreviation,
            givenName:       d.firstName ?? "",
            familyName:      d.lastName  ?? "",
            nationality:     d.nationality ?? ""
        )
        let teamName = item.team?.name ?? ""
        let constructor = Constructor(
            constructorId: normalizeConstructorId(teamName),
            name:          teamName.isEmpty ? "Unknown" : teamName,
            nationality:   item.team?.nationality ?? ""
        )
        return DriverStanding(
            position:     String(item.position ?? 99),
            points:       formatPoints(item.points),
            wins:         String(item.wins ?? 0),
            driver:       driver,
            constructors: [constructor]
        )
    }

    private func mapConstructorStanding(_ item: HypRaceConstructorStandingItem) -> ConstructorStanding? {
        guard let team = item.team else { return nil }
        let teamName = team.name ?? ""
        let constructor = Constructor(
            constructorId: normalizeConstructorId(teamName),
            name:          teamName.isEmpty ? "Unknown" : teamName,
            nationality:   team.nationality ?? ""
        )
        return ConstructorStanding(
            position:    String(item.position ?? 99),
            points:      formatPoints(item.points),
            wins:        String(item.wins ?? 0),
            constructor: constructor
        )
    }

    private func mapGrandPrix(_ gp: HypRaceGrandPrix, round: String) -> Race? {
        let mainRaceDate = gp.schedule?.first(where: { $0.type == "MainRace" })?.startDate
        let dateStr = isoToDate(mainRaceDate ?? gp.startDate ?? "")
        let circuit = Circuit(
            circuitId:   gp.circuit?.id   ?? UUID().uuidString,
            circuitName: gp.circuit?.name ?? "Unknown Circuit",
            location: CircuitLocation(
                locality: gp.circuit?.location ?? "Unknown",
                country:  gp.circuit?.country  ?? "Unknown"
            )
        )
        return Race(
            season:   "2025",
            round:    round,
            raceName: gp.name ?? "Unknown Grand Prix",
            circuit:  circuit,
            date:     dateStr,
            time:     nil
        )
    }

    private func mapRaceResult(_ item: HypRaceResultItem) -> RaceResult? {
        guard let d = item.driver else { return nil }
        let driver = Driver(
            driverId:        d.id ?? UUID().uuidString,
            permanentNumber: d.number.map { String($0) },
            code:            d.abbreviation,
            givenName:       d.firstName ?? "",
            familyName:      d.lastName  ?? "",
            nationality:     d.nationality ?? ""
        )
        let teamName = item.team?.name ?? ""
        let constructor = Constructor(
            constructorId: normalizeConstructorId(teamName),
            name:          teamName.isEmpty ? "Unknown" : teamName,
            nationality:   item.team?.nationality ?? ""
        )
        let raceTime  = item.time.map { RaceTime(time: $0) }
        let fastestLap: FastestLap? = item.fastestLapRank == 1
            ? FastestLap(rank: "1", lap: "0", time: RaceTime(time: ""))
            : nil
        return RaceResult(
            number:      String(d.number ?? 0),
            position:    String(item.position ?? 99),
            points:      formatPoints(item.points),
            driver:      driver,
            constructor: constructor,
            laps:        String(item.laps ?? 0),
            status:      item.status ?? "Unknown",
            time:        raceTime,
            fastestLap:  fastestLap
        )
    }

    private func isoToDate(_ s: String) -> String {
        s.count >= 10 ? String(s.prefix(10)) : s
    }

    private func formatPoints(_ pts: Double?) -> String {
        guard let p = pts else { return "0" }
        return p.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(p))
            : String(format: "%.1f", p)
    }

    private func normalizeConstructorId(_ name: String) -> String {
        let lower = name.lowercased()
        switch true {
        case lower.contains("red bull"):                             return "red_bull"
        case lower.contains("ferrari"):                              return "ferrari"
        case lower.contains("mercedes"):                             return "mercedes"
        case lower.contains("mclaren"):                              return "mclaren"
        case lower.contains("aston martin"):                         return "aston_martin"
        case lower.contains("alpine"):                               return "alpine"
        case lower.contains("williams"):                             return "williams"
        case lower.contains("racing bulls"), lower == "rb",
             lower.contains("vcarb"), lower.contains("alphatauri"):  return "rb"
        case lower.contains("sauber"), lower.contains("kick"):       return "sauber"
        case lower.contains("haas"):                                 return "haas"
        default: return lower.replacingOccurrences(of: " ", with: "_")
        }
    }

    var mockDrivers: [DriverStanding] {
        [("1","136","5","max_verstappen","1","VER","Max","Verstappen","Dutch","red_bull","Red Bull"),
         ("2","113","2","norris","4","NOR","Lando","Norris","British","mclaren","McLaren"),
         ("3","98","2","leclerc","16","LEC","Charles","Leclerc","Monegasque","ferrari","Ferrari"),
         ("4","87","1","piastri","81","PIA","Oscar","Piastri","Australian","mclaren","McLaren"),
         ("5","79","1","sainz","55","SAI","Carlos","Sainz","Spanish","ferrari","Ferrari"),
         ("6","72","0","hamilton","44","HAM","Lewis","Hamilton","British","mercedes","Mercedes"),
         ("7","59","0","russell","63","RUS","George","Russell","British","mercedes","Mercedes"),
         ("8","34","0","perez","11","PER","Sergio","Perez","Mexican","red_bull","Red Bull"),
         ("9","24","0","alonso","14","ALO","Fernando","Alonso","Spanish","aston_martin","Aston Martin"),
         ("10","12","0","stroll","18","STR","Lance","Stroll","Canadian","aston_martin","Aston Martin")
        ].map { t in
            DriverStanding(
                position: t.0, points: t.1, wins: t.2,
                driver: Driver(driverId: t.3, permanentNumber: t.4, code: t.5,
                               givenName: t.6, familyName: t.7, nationality: t.8),
                constructors: [Constructor(constructorId: t.9, name: t.10, nationality: "")]
            )
        }
    }

    var mockConstructors: [ConstructorStanding] {
        [("1","219","5","red_bull","Red Bull Racing","Austrian"),
         ("2","183","3","mclaren","McLaren","British"),
         ("3","162","2","ferrari","Ferrari","Italian"),
         ("4","131","0","mercedes","Mercedes","German"),
         ("5","58","0","aston_martin","Aston Martin","British"),
         ("6","42","0","alpine","Alpine","French"),
         ("7","28","0","williams","Williams","British"),
         ("8","14","0","rb","RB","Italian"),
         ("9","4","0","sauber","Kick Sauber","Swiss"),
         ("10","2","0","haas","Haas F1 Team","American")
        ].map { t in
            ConstructorStanding(
                position: t.0, points: t.1, wins: t.2,
                constructor: Constructor(constructorId: t.3, name: t.4, nationality: t.5)
            )
        }
    }

    var mockRaces: [Race] {
        [("1","Bahrain Grand Prix","Bahrain International Circuit","Sakhir","Bahrain","2025-03-02"),
         ("2","Saudi Arabian Grand Prix","Jeddah Corniche Circuit","Jeddah","Saudi Arabia","2025-03-09"),
         ("3","Australian Grand Prix","Albert Park Circuit","Melbourne","Australia","2025-03-23"),
         ("4","Japanese Grand Prix","Suzuka Circuit","Suzuka","Japan","2025-04-06"),
         ("5","Chinese Grand Prix","Shanghai International Circuit","Shanghai","China","2025-04-20"),
         ("6","Miami Grand Prix","Miami International Autodrome","Miami","USA","2025-05-04"),
         ("7","Emilia Romagna Grand Prix","Autodromo Enzo e Dino Ferrari","Imola","Italy","2025-05-18"),
         ("8","Monaco Grand Prix","Circuit de Monaco","Monte-Carlo","Monaco","2025-05-25"),
         ("9","Canadian Grand Prix","Circuit Gilles Villeneuve","Montreal","Canada","2025-06-15"),
         ("10","Spanish Grand Prix","Circuit de Barcelona-Catalunya","Barcelona","Spain","2025-06-29"),
         ("11","Austrian Grand Prix","Red Bull Ring","Spielberg","Austria","2025-07-06"),
         ("12","British Grand Prix","Silverstone Circuit","Silverstone","UK","2025-07-06"),
         ("13","Belgian Grand Prix","Circuit de Spa-Francorchamps","Spa","Belgium","2025-07-27"),
         ("14","Hungarian Grand Prix","Hungaroring","Budapest","Hungary","2025-08-03"),
         ("15","Dutch Grand Prix","Circuit Zandvoort","Zandvoort","Netherlands","2025-08-31"),
         ("16","Italian Grand Prix","Autodromo Nazionale di Monza","Monza","Italy","2025-09-07"),
         ("17","Azerbaijan Grand Prix","Baku City Circuit","Baku","Azerbaijan","2025-09-21"),
         ("18","Singapore Grand Prix","Marina Bay Street Circuit","Singapore","Singapore","2025-10-05"),
         ("19","United States Grand Prix","Circuit of the Americas","Austin","USA","2025-10-19"),
         ("20","Mexico City Grand Prix","Autodromo Hermanos Rodriguez","Mexico City","Mexico","2025-10-26"),
         ("21","São Paulo Grand Prix","Autodromo Jose Carlos Pace","São Paulo","Brazil","2025-11-09"),
         ("22","Las Vegas Grand Prix","Las Vegas Street Circuit","Las Vegas","USA","2025-11-22"),
         ("23","Qatar Grand Prix","Lusail International Circuit","Lusail","Qatar","2025-11-30"),
         ("24","Abu Dhabi Grand Prix","Yas Marina Circuit","Abu Dhabi","UAE","2025-12-07")
        ].map { r in
            Race(season: "2025", round: r.0, raceName: r.1,
                 circuit: Circuit(circuitId: r.0,
                                  circuitName: r.2,
                                  location: CircuitLocation(locality: r.3, country: r.4)),
                 date: r.5, time: nil)
        }
    }
}
