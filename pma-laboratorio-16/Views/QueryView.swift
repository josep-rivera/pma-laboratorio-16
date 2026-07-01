import SwiftUI

struct QueryView: View {
    @State private var resultados: [Estudiante] = []
    @State private var queryActiva: QueryType = .carrera
    @State private var isLoading = false
    
    private let service = EstudianteService()
    
    enum QueryType: String, CaseIterable {
        case carrera = "DDS"
        case promedio = "≥ 16"
        case activos = "Activos"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("Consulta", selection: $queryActiva) {
                ForEach(QueryType.allCases, id: \.self) { query in
                    Text(query.rawValue).tag(query)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            if isLoading && resultados.isEmpty {
                Spacer()
                ProgressView("Cargando...")
                Spacer()
            } else if resultados.isEmpty {
                Spacer()
                ContentUnavailableView(
                    "Sin resultados",
                    systemImage: "magnifyingglass",
                    description: Text("No hay estudiantes para esta consulta")
                )
                Spacer()
            } else {
                List {
                    Section("Resultados (\(resultados.count))") {
                        ForEach(resultados) { est in
                            EstudianteRow(estudiante: est)
                        }
                    }
                }
            }
        }
        .navigationTitle("Consultas")
        .task { await ejecutar(queryActiva) }
        .onChange(of: queryActiva) { _, new in
            Task { await ejecutar(new) }
        }
    }
    
    private func ejecutar(_ query: QueryType) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            switch query {
            case .carrera:
                resultados = try await service.fetchByCarrera("Diseño y Desarrollo de Software")
            case .promedio:
                resultados = try await service.fetchByPromedio(minimo: 16)
            case .activos:
                resultados = try await service.fetchActivos()
            }
        } catch {
            print("Error en query: \(error)")
            resultados = []
        }
    }
}
