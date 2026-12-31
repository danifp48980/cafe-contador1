import SwiftUI

@main
struct CafeContadorApp: App {
    @StateObject private var model = CoffeeModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            TabView {
                TodayView().tabItem { Label("Hoy", systemImage: "cup.and.saucer.fill") }
                WeeksView().tabItem { Label("Semanas", systemImage: "calendar") }
                StatsView().tabItem { Label("Estadísticas", systemImage: "chart.bar.fill") }
                SettingsView().tabItem { Label("Precio", systemImage: "eurosign.circle") }
            }
            .tint(.brown)
            .environmentObject(model)
            // Recoge los cafés sumados desde la pantalla de bloqueo.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { model.reload() }
            }
            .onOpenURL { url in
                if url.host() == "sumar" { model.add() }
            }
            .alert("No se pudo guardar", isPresented: $model.saveFailed) {}
        }
    }
}
