import SwiftUI

struct SplashScreenView: View {
    @State private var isReady = false
    @State private var seedStatus = "Preparando datos..."
    @State private var seedDone = false
    
    private let seeder = EstudianteSeeder()
    
    var body: some View {
        ZStack {
            Color.accentColor
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "graduationcap.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundStyle(.white)
                
                Text("Estudiantes Tecsup")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text("Semana 16 — Programación Móviles iOS")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                
                if !seedDone {
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(.white)
                    Text(seedStatus)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
        .task { await prepareApp() }
        .fullScreenCover(isPresented: $isReady) {
            EstudianteListView()
        }
    }
    
    private func prepareApp() async {
        do {
            try await seeder.seed()
            seedStatus = "Listo"
        } catch {
            seedStatus = "Datos listos"
        }
        
        seedDone = true
        
        // Pequeña pausa para mostrar el splash
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        isReady = true
    }
}

#Preview {
    SplashScreenView()
}
