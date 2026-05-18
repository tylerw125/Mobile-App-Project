import Foundation
import SwiftUI
import Combine
@MainActor
class F1APIService: ObservableObject {
    @Published var driverStandings: [DriverStanding] = []
    @Published var constructorStandings: [ConstructorStanding] = []
    @Published var raceSchedule: [Race] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let base = "https://ergast.com/api/f1"

    func fetchAll() async {
        isLoading = true; errorMessage = nil
        async let d: Void = fetchDriverStandings()
        async let c: Void = fetchConstructorStandings()
        async let r: Void = fetchRaceSchedule()
        _ = await (d, c, r)
        isLoading = false
    }

    func fetchDriverStandings() async {
        guard let url = URL(string: "\(base)/current/driverStandings.json") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let res = try JSONDecoder().decode(DriverStandingsResponse.self, from: data)
            self.driverStandings = res.mrData.standingsTable.standingsLists.first?.driverStandings ?? mockDrivers
        } catch { self.driverStandings = mockDrivers; self.errorMessage = "Offline data" }
    }

    func fetchConstructorStandings() async {
        guard let url = URL(string: "\(base)/current/constructorStandings.json") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let res = try JSONDecoder().decode(ConstructorStandingsResponse.self, from: data)
            self.constructorStandings = res.mrData.standingsTable.standingsLists.first?.constructorStandings ?? mockConstructors
        } catch { self.constructorStandings = mockConstructors; self.errorMessage = "Offline data" }
    }

    func fetchRaceSchedule() async {
        guard let url = URL(string: "\(base)/current.json") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let res = try JSONDecoder().decode(RaceScheduleResponse.self, from: data)
            self.raceSchedule = res.mrData.raceTable.races
        } catch { self.raceSchedule = mockRaces; self.errorMessage = "Offline data" }
    }

    func fetchRaceResults(season: String, round: String) async -> [RaceResult] {
        guard let url = URL(string: "\(base)/\(season)/\(round)/results.json") else { return [] }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let res = try JSONDecoder().decode(RaceResultsResponse.self, from: data)
            return res.mrData.raceTable.races.first?.results ?? []
        } catch { return [] }
    }

    // MARK: Mock fallback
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
            DriverStanding(position: t.0, points: t.1, wins: t.2,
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
            ConstructorStanding(position: t.0, points: t.1, wins: t.2,
                constructor: Constructor(constructorId: t.3, name: t.4, nationality: t.5))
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
                 circuit: Circuit(circuitId: r.0.lowercased(),
                                  circuitName: r.2,
                                  location: CircuitLocation(locality: r.3, country: r.4)),
                 date: r.5, time: nil)
        }
    }
}
