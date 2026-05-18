import Foundation
import SwiftUI

// Step 1: Placeholder service — real network calls added in Step 2
@MainActor
class F1APIService: ObservableObject {
    @Published var driverStandings: [DriverStanding] = []
    @Published var constructorStandings: [ConstructorStanding] = []
    @Published var raceSchedule: [Race] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    func fetchAll() async { /* implemented in Step 2 */ }
    func fetchDriverStandings() async { /* implemented in Step 2 */ }
    func fetchConstructorStandings() async { /* implemented in Step 2 */ }
    func fetchRaceSchedule() async { /* implemented in Step 2 */ }
    func fetchRaceResults(season: String, round: String) async -> [RaceResult] { return [] }
}
