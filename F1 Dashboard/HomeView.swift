import SwiftUI

struct HomeView: View {
    @EnvironmentObject var apiService: F1APIService

    var nextRace: Race? { apiService.raceSchedule.first { !$0.isPast } }
    var top3Drivers: [DriverStanding] { Array(apiService.driverStandings.prefix(3)) }
    var top3Constructors: [ConstructorStanding] { Array(apiService.constructorStandings.prefix(3)) }

    var body: some View {
        NavigationView {
            ZStack {
                F1Colors.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        headerSection
                        if let race = nextRace {
                            sectionHeader("NEXT RACE")
                            nextRaceCard(race: race)
                        }
                        if !top3Drivers.isEmpty {
                            sectionHeader("DRIVER STANDINGS")
                            driverStandingsCard
                        }
                        if !top3Constructors.isEmpty {
                            sectionHeader("CONSTRUCTOR STANDINGS")
                            constructorStandingsCard
                        }
                        if apiService.isLoading {
                            HStack { Spacer(); ProgressView().tint(F1Colors.f1Red); Spacer() }
                        }
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationBarHidden(true)
            .task { await apiService.fetchAll() }
            .refreshable { await apiService.fetchAll() }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("F1").font(F1Typography.largeTitle).foregroundColor(F1Colors.f1Red)
            Text("DASHBOARD").font(F1Typography.largeTitle).foregroundColor(F1Colors.primaryText)
            Rectangle().frame(height: 3).foregroundColor(F1Colors.f1Red)
        }.padding(.top, 16)
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Rectangle().frame(width: 4, height: 18).foregroundColor(F1Colors.f1Red)
            Text(title).font(F1Typography.caption).foregroundColor(F1Colors.secondaryText).tracking(1.5)
        }
    }

    private func nextRaceCard(race: Race) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ROUND \(race.round)").font(F1Typography.caption).foregroundColor(F1Colors.f1Red).tracking(1.2)
            Text(race.raceName).font(F1Typography.title2).foregroundColor(F1Colors.primaryText)
            HStack {
                Text(race.circuit.location.flag)
                Text(race.circuit.circuitName).font(F1Typography.body).foregroundColor(F1Colors.secondaryText)
            }
            HStack {
                Image(systemName: "calendar").foregroundColor(F1Colors.f1Red)
                Text(race.formattedDate).font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(F1Colors.surface).cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(F1Colors.f1Red.opacity(0.4), lineWidth: 1))
    }

    private var driverStandingsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(top3Drivers.enumerated()), id: \.offset) { idx, s in
                HStack(spacing: 12) {
                    Text(s.position).font(F1Typography.tabNum)
                        .foregroundColor(idx == 0 ? F1Colors.f1Red : F1Colors.secondaryText).frame(width: 32)
                    Rectangle().frame(width: 3, height: 36)
                        .foregroundColor(F1Colors.teamColor(for: s.primaryConstructor?.constructorId ?? "")).cornerRadius(2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.driver.fullName).font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
                        Text(s.primaryConstructor?.name ?? "").font(F1Typography.caption).foregroundColor(F1Colors.secondaryText)
                    }
                    Spacer()
                    Text("\(s.points) pts").font(F1Typography.caption).foregroundColor(F1Colors.secondaryText)
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
                if idx < top3Drivers.count - 1 { Divider().background(F1Colors.divider) }
            }
        }
        .background(F1Colors.surface).cornerRadius(12)
    }

    private var constructorStandingsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(top3Constructors.enumerated()), id: \.offset) { idx, s in
                HStack(spacing: 12) {
                    Text(s.position).font(F1Typography.tabNum)
                        .foregroundColor(idx == 0 ? F1Colors.f1Red : F1Colors.secondaryText).frame(width: 32)
                    Rectangle().frame(width: 3, height: 36)
                        .foregroundColor(F1Colors.teamColor(for: s.constructor.constructorId)).cornerRadius(2)
                    Text(s.constructor.name).font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
                    Spacer()
                    Text("\(s.points) pts").font(F1Typography.caption).foregroundColor(F1Colors.secondaryText)
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
                if idx < top3Constructors.count - 1 { Divider().background(F1Colors.divider) }
            }
        }
        .background(F1Colors.surface).cornerRadius(12)
    }
}
