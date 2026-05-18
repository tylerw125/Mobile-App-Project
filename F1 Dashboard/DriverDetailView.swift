import SwiftUI

struct DriverDetailView: View {
    let standing: DriverStanding
    @EnvironmentObject var apiService: F1APIService

    var teamColor: Color { F1Colors.teamColor(for: standing.primaryConstructor?.constructorId ?? "") }

    var body: some View {
        ZStack {
            F1Colors.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [teamColor.opacity(0.8), F1Colors.background],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(height: 200)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                Text("#\(standing.driver.permanentNumber ?? "")")
                                    .font(.system(size: 48, weight: .black))
                                    .foregroundColor(.white.opacity(0.3))
                                Text(standing.driver.code ?? "")
                                    .font(.system(size: 48, weight: .black))
                                    .foregroundColor(.white)
                            }
                            Text(standing.driver.fullName)
                                .font(F1Typography.title)
                                .foregroundColor(.white)
                            HStack(spacing: 8) {
                                Text(standing.driver.flag)
                                Text(standing.driver.nationality)
                                    .font(F1Typography.body)
                                    .foregroundColor(.white.opacity(0.8))
                                Text("·")
                                    .foregroundColor(.white.opacity(0.4))
                                Text(standing.primaryConstructor?.name ?? "")
                                    .font(F1Typography.body)
                                    .foregroundColor(teamColor)
                            }
                        }
                        .padding(20)
                    }

                    HStack(spacing: 0) {
                        statCell(value: standing.position, label: "POSITION")
                        Divider().frame(height: 50).background(F1Colors.divider)
                        statCell(value: standing.points, label: "POINTS")
                        Divider().frame(height: 50).background(F1Colors.divider)
                        statCell(value: standing.wins, label: "WINS")
                    }
                    .background(F1Colors.surface)
                    .padding(.top, 1)

                    VStack(alignment: .leading, spacing: 16) {
                        infoCard {
                            VStack(alignment: .leading, spacing: 10) {
                                sectionLabel("TEAM")
                                HStack(spacing: 10) {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(teamColor)
                                        .frame(width: 6, height: 36)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(standing.primaryConstructor?.name ?? "")
                                            .font(F1Typography.headline)
                                            .foregroundColor(F1Colors.primaryText)
                                        Text(F1Flags.flag(for: standing.primaryConstructor?.nationality ?? "") + " " + (standing.primaryConstructor?.nationality ?? ""))
                                            .font(F1Typography.caption)
                                            .foregroundColor(F1Colors.secondaryText)
                                    }
                                }
                            }
                        }

                        infoCard {
                            VStack(alignment: .leading, spacing: 10) {
                                sectionLabel("2025 SEASON")
                                HStack(spacing: 20) {
                                    miniStat(value: standing.position, label: "Championship\nPosition")
                                    miniStat(value: standing.points, label: "Total\nPoints")
                                    miniStat(value: standing.wins, label: "Race\nWins")
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func statCell(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(F1Typography.title).foregroundColor(F1Colors.primaryText)
            Text(label).font(F1Typography.caption).foregroundColor(F1Colors.secondaryText).tracking(1)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 16)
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

    private func miniStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(F1Typography.title2).foregroundColor(F1Colors.primaryText).bold()
            Text(label).font(.system(size: 10)).foregroundColor(F1Colors.secondaryText).multilineTextAlignment(.leading)
        }
    }
}
