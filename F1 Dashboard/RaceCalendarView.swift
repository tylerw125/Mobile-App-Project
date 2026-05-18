import SwiftUI

struct RaceCalendarView: View {
    @EnvironmentObject var apiService: F1APIService

    var nextRace: Race? { apiService.raceSchedule.first { !$0.isPast } }

    var body: some View {
        NavigationView {
            ZStack {
                F1Colors.background.ignoresSafeArea()
                Group {
                    if apiService.isLoading && apiService.raceSchedule.isEmpty {
                        ProgressView().tint(F1Colors.f1Red)
                    } else {
                        List(apiService.raceSchedule) { race in
                            NavigationLink(destination: RaceDetailView(race: race)) {
                                RaceRowView(race: race, isNext: race.id == nextRace?.id)
                            }
                            .listRowBackground(race.id == nextRace?.id ? F1Colors.f1Red.opacity(0.08) : F1Colors.surface)
                            .listRowSeparatorTint(F1Colors.divider)
                            .opacity(race.isPast ? 0.5 : 1.0)
                        }
                        .listStyle(.plain)
                        .animation(.easeInOut, value: apiService.raceSchedule.count)
                    }
                }
            }
            .navigationTitle("2025 Calendar")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await apiService.fetchRaceSchedule() }
            .refreshable { await apiService.fetchRaceSchedule() }
        }
    }
}

struct RaceRowView: View {
    let race: Race
    let isNext: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 2) {
                Text("R\(race.round)")
                    .font(F1Typography.caption)
                    .foregroundColor(isNext ? F1Colors.f1Red : F1Colors.secondaryText)
                    .bold()
                if isNext {
                    Circle().fill(F1Colors.f1Red).frame(width: 6, height: 6)
                }
            }
            .frame(width: 32)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(race.circuit.location.flag)
                    Text(race.raceName)
                        .font(F1Typography.headline)
                        .foregroundColor(F1Colors.primaryText)
                        .lineLimit(1)
                }
                Text(race.circuit.circuitName)
                    .font(F1Typography.caption)
                    .foregroundColor(F1Colors.secondaryText)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(race.formattedDate)
                    .font(F1Typography.caption)
                    .foregroundColor(race.isPast ? F1Colors.secondaryText : F1Colors.primaryText)
                if race.isPast {
                    Text("DONE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(F1Colors.secondaryText)
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(F1Colors.secondaryText, lineWidth: 0.5))
                } else if isNext {
                    Text("NEXT")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(F1Colors.f1Red)
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(F1Colors.f1Red, lineWidth: 0.5))
                }
            }
        }
        .padding(.vertical, 6)
    }
}
