import SwiftUI

struct DriversView: View {
    @EnvironmentObject var apiService: F1APIService

    var body: some View {
        NavigationView {
            ZStack {
                F1Colors.background.ignoresSafeArea()
                Group {
                    if apiService.isLoading && apiService.driverStandings.isEmpty {
                        ProgressView().tint(F1Colors.f1Red)
                    } else {
                        List(apiService.driverStandings) { standing in
                            NavigationLink(destination: DriverDetailView(standing: standing)) {
                                DriverRowView(standing: standing)
                            }
                            .listRowBackground(F1Colors.surface)
                            .listRowSeparatorTint(F1Colors.divider)
                        }
                        .listStyle(.plain)
                        .animation(.easeInOut, value: apiService.driverStandings.count)
                    }
                }
            }
            .navigationTitle("Drivers")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await apiService.fetchDriverStandings() }
            .refreshable { await apiService.fetchDriverStandings() }
        }
    }
}

struct DriverRowView: View {
    let standing: DriverStanding

    var body: some View {
        HStack(spacing: 12) {
            Text(standing.position)
                .font(F1Typography.tabNum)
                .foregroundColor(standing.positionInt <= 3 ? F1Colors.f1Red : F1Colors.secondaryText)
                .frame(width: 36, alignment: .center)

            Rectangle()
                .frame(width: 4, height: 44)
                .foregroundColor(F1Colors.teamColor(for: standing.primaryConstructor?.constructorId ?? ""))
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(standing.driver.flag)
                    Text(standing.driver.fullName)
                        .font(F1Typography.headline)
                        .foregroundColor(F1Colors.primaryText)
                }
                Text(standing.primaryConstructor?.name ?? "")
                    .font(F1Typography.caption)
                    .foregroundColor(F1Colors.secondaryText)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(standing.points)
                    .font(F1Typography.title2)
                    .foregroundColor(F1Colors.primaryText)
                Text("PTS")
                    .font(F1Typography.caption)
                    .foregroundColor(F1Colors.secondaryText)
            }
        }
        .padding(.vertical, 6)
    }
}
