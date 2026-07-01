import SwiftUI
import FirebaseCore

@main
struct pma_laboratorio_16App: App {
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            EstudianteListView()
        }
    }
}
