import SwiftUI

struct ContentView: View {
    @EnvironmentObject var apiService: F1APIService

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            DriversView()
                .tabItem {
                    Label("Drivers", systemImage: "person.2.fill")
                }

            ConstructorsView()
                .tabItem {
                    Label("Teams", systemImage: "car.fill")
                }

            RaceCalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
        }
        .tint(F1Colors.f1Red)
        .background(F1Colors.background)
    }
}
