import SwiftUI

struct EstudianteListView: View {
    @State private var estudiantes: [Estudiante] = []
    @State private var isLoading = false
    @State private var showCreate = false
    @State private var estudianteToEdit: Estudiante?
    @State private var estudianteToDelete: Estudiante?
    @State private var showDeleteAlert = false
    
    private let service = EstudianteService()
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Cargando...")
                } else if estudiantes.isEmpty {
                    ContentUnavailableView(
                        "Sin estudiantes",
                        systemImage: "person.3",
                        description: Text("Agregá tu primer estudiante")
                    )
                } else {
                    List {
                        ForEach(estudiantes) { est in
                            EstudianteRow(estudiante: est)
                                .onTapGesture {
                                    estudianteToEdit = est
                                }
                        }
                        .onDelete { indexSet in
                            if let index = indexSet.first {
                                estudianteToDelete = estudiantes[index]
                                showDeleteAlert = true
                            }
                        }
                    }
                }
            }
            .navigationTitle("Estudiantes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showCreate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        QueryView()
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
            .sheet(isPresented: $showCreate) {
                EstudianteCreateView {
                    Task { await loadEstudiantes() }
                }
            }
            .sheet(item: $estudianteToEdit) { est in
                EstudianteEditView(estudiante: est) {
                    Task { await loadEstudiantes() }
                }
            }
            .alert("Eliminar estudiante", isPresented: $showDeleteAlert) {
                Button("Cancelar", role: .cancel) {}
                Button("Eliminar", role: .destructive) {
                    if let est = estudianteToDelete {
                        Task { await deleteEstudiante(est) }
                    }
                }
            } message: {
                if let est = estudianteToDelete {
                    Text("¿Eliminar a \(est.nombreCompleto)?")
                }
            }
            .task { await loadEstudiantes() }
            .refreshable { await loadEstudiantes() }
        }
    }
    
    private func loadEstudiantes() async {
        isLoading = true
        defer { isLoading = false }
        do {
            estudiantes = try await service.fetchAll()
        } catch {
            print("Error loading: \(error)")
        }
    }
    
    private func deleteEstudiante(_ est: Estudiante) async {
        do {
            try await service.delete(est)
            estudiantes.removeAll { $0.id == est.id }
        } catch {
            print("Error deleting: \(error)")
        }
    }
}

struct EstudianteRow: View {
    let estudiante: Estudiante
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(estudiante.nombreCompleto)
                .font(.headline)
            HStack {
                Text(estudiante.carrera)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Ciclo \(estudiante.ciclo)")
                    .font(.caption)
            }
            HStack {
                Text("Promedio: \(estudiante.promedio, specifier: "%.1f")")
                    .font(.caption)
                Spacer()
                Text(estudiante.estado ? "Activo" : "Inactivo")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(estudiante.estado ? .green.opacity(0.2) : .red.opacity(0.2))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}
