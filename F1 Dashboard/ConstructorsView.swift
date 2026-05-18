import SwiftUI

struct ConstructorsView: View {
    @EnvironmentObject var apiService: F1APIService

    var body: some View {
        NavigationView {
            ZStack {
                F1Colors.background.ignoresSafeArea()
                Group {
                    if apiService.isLoading && apiService.constructorStandings.isEmpty {
                        ProgressView().tint(F1Colors.f1Red)
                    } else {
                        List(apiService.constructorStandings) { standing in
                            NavigationLink(destination: ConstructorDetailView(standing: standing)) {
                                ConstructorRowView(standing: standing)
                            }
                            .listRowBackground(F1Colors.surface)
                            .listRowSeparatorTint(F1Colors.divider)
                        }
                        .listStyle(.plain)
                        .animation(.easeInOut, value: apiService.constructorStandings.count)
                    }
                }
            }
            .navigationTitle("Constructors")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await apiService.fetchConstructorStandings() }
            .refreshable { await apiService.fetchConstructorStandings() }
        }
    }
}

struct ConstructorRowView: View {
    let standing: ConstructorStanding
    var teamColor: Color { F1Colors.teamColor(for: standing.constructor.constructorId) }

    var body: some View {
        HStack(spacing: 12) {
            Text(standing.position)
                .font(F1Typography.tabNum)
                .foregroundColor(standing.positionInt <= 3 ? F1Colors.f1Red : F1Colors.secondaryText)
                .frame(width: 36, alignment: .center)

            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(teamColor.opacity(0.15))
                    .frame(width: 48, height: 48)
                RoundedRectangle(cornerRadius: 8)
                    .stroke(teamColor, lineWidth: 2)
                    .frame(width: 48, height: 48)
                Text(String(standing.constructor.name.prefix(3)).uppercased())
                    .font(F1Typography.caption)
                    .foregroundColor(teamColor)
                    .bold()
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(standing.constructor.name)
                    .font(F1Typography.headline)
                    .foregroundColor(F1Colors.primaryText)
                HStack(spacing: 4) {
                    Text(F1Flags.flag(for: standing.constructor.nationality))
                    Text(standing.constructor.nationality)
                        .font(F1Typography.caption)
                        .foregroundColor(F1Colors.secondaryText)
                }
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
