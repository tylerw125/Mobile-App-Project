import SwiftUI

struct RaceDetailView: View {
    let race: Race
    @EnvironmentObject var apiService: F1APIService
    @State private var results: [RaceResult] = []
    @State private var isLoadingResults = false

    var body: some View {
        ZStack {
            F1Colors.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [F1Colors.f1Red.opacity(0.6), F1Colors.background],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(height: 160)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("ROUND \(race.round)").font(F1Typography.caption)
                                .foregroundColor(F1Colors.f1Red).tracking(1.5)
                            Text(race.raceName).font(F1Typography.title).foregroundColor(.white)
                            HStack {
                                Text(race.circuit.location.flag)
                                Text("\(race.circuit.location.locality), \(race.circuit.location.country)")
                                    .font(F1Typography.body).foregroundColor(.white.opacity(0.8))
                            }
                        }.padding(20)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        infoCard {
                            VStack(alignment: .leading, spacing: 10) {
                                sectionLabel("CIRCUIT")
                                HStack(spacing: 12) {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(F1Colors.f1Red)
                                    Text(race.circuit.circuitName)
                                        .font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
                                }
                                HStack(spacing: 12) {
                                    Image(systemName: "calendar")
                                        .foregroundColor(F1Colors.f1Red)
                                    Text(race.formattedDate)
                                        .font(F1Typography.body).foregroundColor(F1Colors.secondaryText)
                                }
                            }
                        }

                        if race.isPast {
                            infoCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    sectionLabel("RACE RESULTS")
                                    if isLoadingResults {
                                        HStack { Spacer(); ProgressView().tint(F1Colors.f1Red); Spacer() }
                                    } else if results.isEmpty {
                                        Text("Results not available")
                                            .font(F1Typography.body).foregroundColor(F1Colors.secondaryText)
                                    } else {
                                        HStack {
                                            Text("POS").frame(width: 36).font(F1Typography.caption)
                                            Text("DRIVER").font(F1Typography.caption)
                                            Spacer()
                                            Text("TIME / GAP").font(F1Typography.caption)
                                        }
                                        .foregroundColor(F1Colors.secondaryText).tracking(1)
                                        Divider().background(F1Colors.divider)

                                        ForEach(results.prefix(20)) { result in
                                            HStack(spacing: 8) {
                                                Text(result.position)
                                                    .font(F1Typography.headline)
                                                    .foregroundColor(result.positionInt <= 3 ? F1Colors.f1Red : F1Colors.primaryText)
                                                    .frame(width: 28, alignment: .center)
                                                Rectangle()
                                                    .frame(width: 3, height: 30)
                                                    .foregroundColor(F1Colors.teamColor(for: result.constructor.constructorId))
                                                    .cornerRadius(2)
                                                VStack(alignment: .leading, spacing: 1) {
                                                    HStack(spacing: 4) {
                                                        Text(result.driver.flag).font(.system(size: 12))
                                                        Text(result.driver.code ?? result.driver.familyName)
                                                            .font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
                                                        if result.isFastestLap {
                                                            Image(systemName: "bolt.fill")
                                                                .font(.system(size: 10)).foregroundColor(.purple)
                                                        }
                                                    }
                                                    Text(result.constructor.name)
                                                        .font(F1Typography.caption).foregroundColor(F1Colors.secondaryText)
                                                }
                                                Spacer()
                                                Text(result.positionInt == 1 ? (result.time?.time ?? result.status) : (result.time?.time ?? result.status))
                                                    .font(F1Typography.caption).foregroundColor(F1Colors.secondaryText)
                                                    .lineLimit(1)
                                            }
                                            .padding(.vertical, 3)
                                            Divider().background(F1Colors.divider.opacity(0.5))
                                        }
                                    }
                                }
                            }
                        } else {
                            infoCard {
                                VStack(spacing: 8) {
                                    Image(systemName: "flag.checkered").font(.system(size: 36)).foregroundColor(F1Colors.secondaryText)
                                    Text("Race not yet happened").font(F1Typography.headline).foregroundColor(F1Colors.primaryText)
                                    Text("Results will appear here after \(race.formattedDate)")
                                        .font(F1Typography.body).foregroundColor(F1Colors.secondaryText).multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity).padding(.vertical, 20)
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            if race.isPast {
                isLoadingResults = true
                results = await apiService.fetchRaceResults(season: race.season, round: race.round)
                isLoadingResults = false
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        HStack {
            Rectangle().frame(width: 3, height: 14).foregroundColor(F1Colors.f1Red).cornerRadius(2)
            Text(text).font(F1Typography.caption).foregroundColor(F1Colors.secondaryText).tracking(1.5)
        }
    }

    private func infoCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(F1Colors.surface).cornerRadius(12)
    }
}
