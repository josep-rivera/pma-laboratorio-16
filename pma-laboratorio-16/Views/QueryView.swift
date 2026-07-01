import SwiftUI

struct QueryView: View {
    @State private var resultados: [Estudiante] = []
    @State private var queryActiva: QueryType?
    @State private var isLoading = false
    
    private let service = EstudianteService()
    
    enum QueryType: String, CaseIterable {
        case carrera = "Por Carrera (DDS)"
        case promedio = "Promedio >= 16"
        case activos = "Estudiantes Activos"
    }
    
    var body: some View {
        List {
            Section("Consultas") {
                ForEach(QueryType.allCases, id: \.self) { query in
                    Button {
                        Task { await ejecutar(query) }
                    } label: {
                        HStack {
                            Text(query.rawValue)
                            Spacer()
                            if queryActiva == query && isLoading {
                                ProgressView()
                            }
                        }
                    }
                }
            }
            
            if !resultados.isEmpty {
                Section("Resultados (\(resultados.count))") {
                    ForEach(resultados) { est in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(est.nombreCompleto)
                                .font(.headline)
                            HStack {
                                Text(est.carrera)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("Promedio: \(est.promedio, specifier: "%.1f")")
                                    .font(.caption)
                            }
                            HStack {
                                Text("Ciclo \(est.ciclo)")
                                    .font(.caption2)
                                Spacer()
                                Text(est.estado ? "Activo" : "Inactivo")
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(est.estado ? .green.opacity(0.2) : .red.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .navigationTitle("Consultas")
    }
    
    private func ejecutar(_ query: QueryType) async {
        queryActiva = query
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
