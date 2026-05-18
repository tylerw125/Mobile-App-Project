import SwiftUI

struct HomeView: View {
    // Mock data for Step 1 — replaced by live API in Step 2
    let mockNextRace   = "Monaco Grand Prix"
    let mockNextDate   = "May 25, 2025"
    let mockNextCircuit = "Circuit de Monaco"

    let mockDrivers: [(pos: String, name: String, team: String, pts: String)] = [
        ("1", "M. Verstappen", "red_bull",     "136"),
        ("2", "L. Norris",     "mclaren",      "113"),
        ("3", "C. Leclerc",    "ferrari",      "98")
    ]
    let mockTeams: [(pos: String, name: String, id: String, pts: String)] = [
        ("1", "Red Bull Racing", "red_bull",  "219"),
        ("2", "McLaren",         "mclaren",   "183"),
        ("3", "Ferrari",         "ferrari",   "162")
    ]

    var body: some View {
        NavigationView {
            ZStack {
                F1Colors.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        headerSection

                        // Next Race
                        sectionHeader("NEXT RACE")
                        nextRaceCard(name: mockNextRace, date: mockNextDate, circuit: mockNextCircuit)

                        // Driver Standings Preview
                        sectionHeader("DRIVER STANDINGS")
                        standingsCard(items: mockDrivers.map { d in
                            StandingRow(position: d.pos, name: d.name, teamId: d.team, points: d.pts)
                        })

                        // Constructor Standings Preview
                        sectionHeader("CONSTRUCTOR STANDINGS")
                        standingsCard(items: mockTeams.map { t in
                            StandingRow(position: t.pos, name: t.name, teamId: t.id, points: t.pts)
                        })

                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Subviews
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("F1")
                .font(F1Typography.largeTitle)
                .foregroundColor(F1Colors.f1Red)
            Text("DASHBOARD")
                .font(F1Typography.largeTitle)
                .foregroundColor(F1Colors.primaryText)
            Rectangle()
                .frame(height: 3)
                .foregroundColor(F1Colors.f1Red)
        }
        .padding(.top, 16)
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Rectangle().frame(width: 4, height: 18).foregroundColor(F1Colors.f1Red)
            Text(title)
                .font(F1Typography.caption)
                .foregroundColor(F1Colors.secondaryText)
                .tracking(1.5)
        }
    }

    private func nextRaceCard(name: String, date: String, circuit: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ROUND COMING UP")
                .font(F1Typography.caption)
                .foregroundColor(F1Colors.f1Red)
                .tracking(1.2)
            Text(name)
                .font(F1Typography.title2)
                .foregroundColor(F1Colors.primaryText)
            Text(circuit)
                .font(F1Typography.body)
                .foregroundColor(F1Colors.secondaryText)
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(F1Colors.f1Red)
                Text(date)
                    .font(F1Typography.headline)
                    .foregroundColor(F1Colors.primaryText)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(F1Colors.surface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(F1Colors.f1Red.opacity(0.4), lineWidth: 1)
        )
    }

    private func standingsCard(items: [StandingRow]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                HStack(spacing: 12) {
                    Text(item.position)
                        .font(F1Typography.tabNum)
                        .foregroundColor(idx == 0 ? F1Colors.f1Red : F1Colors.secondaryText)
                        .frame(width: 32, alignment: .center)
                    Rectangle()
                        .frame(width: 3, height: 36)
                        .foregroundColor(F1Colors.teamColor(for: item.teamId))
                        .cornerRadius(2)
                    Text(item.name)
                        .font(F1Typography.headline)
                        .foregroundColor(F1Colors.primaryText)
                    Spacer()
                    Text("\(item.points) pts")
                        .font(F1Typography.caption)
                        .foregroundColor(F1Colors.secondaryText)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                if idx < items.count - 1 {
                    Divider().background(F1Colors.divider)
                }
            }
        }
        .background(F1Colors.surface)
        .cornerRadius(12)
    }
}

struct StandingRow {
    let position: String
    let name: String
    let teamId: String
    let points: String
}
