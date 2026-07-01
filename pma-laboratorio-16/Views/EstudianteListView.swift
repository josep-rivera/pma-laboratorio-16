import SwiftUI

struct EstudianteListView: View {
    @State private var store = EstudianteStore()
    @State private var showCreate = false
    @State private var estudianteToEdit: Estudiante?
    @State private var estudianteToDelete: Estudiante?
    @State private var showDeleteAlert = false
    
    private let service = EstudianteService()
    
    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading && store.estudiantes.isEmpty {
                    ProgressView("Cargando...")
                } else {
                    List {
                        if let stats = store.estadisticas {
                            Section {
                                DashboardView(stats: stats)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        }
                        
                        Section {
                            ForEach(Array(store.estudiantes.enumerated()), id: \.element.id) { index, est in
                                EstudianteRow(estudiante: est)
                                    .onTapGesture {
                                        estudianteToEdit = est
                                    }
                                    .onAppear {
                                        if index == store.estudiantes.count - 1 {
                                            Task { await store.loadMore() }
                                        }
                                    }
                            }
                            .onDelete { indexSet in
                                if let index = indexSet.first {
                                    estudianteToDelete = store.estudiantes[index]
                                    showDeleteAlert = true
                                }
                            }
                            
                            if store.hasMore {
                                ProgressView("Cargando más...")
                                    .frame(maxWidth: .infinity)
                                    .listRowBackground(Color.clear)
                            }
                        } header: {
                            Text("Estudiantes")
                        }
                    }
                    .overlay {
                        if store.estudiantes.isEmpty {
                            ContentUnavailableView(
                                "Sin estudiantes",
                                systemImage: "person.3",
                                description: Text("Agregá tu primer estudiante")
                            )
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
                    Task { await store.refresh() }
                }
            }
            .sheet(item: $estudianteToEdit) { est in
                EstudianteEditView(estudiante: est) {
                    Task { await store.refresh() }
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
            .task {
                await store.loadMore()
                await store.loadStats()
            }
            .refreshable { await store.refresh() }
        }
    }
    
    private func deleteEstudiante(_ est: Estudiante) async {
        do {
            try await service.delete(est)
            store.remove(est)
        } catch {
            print("Error deleting: \(error)")
        }
    }
}

struct DashboardView: View {
    let stats: Estadisticas
    
    var body: some View {
        VStack(spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(
                    title: "Total",
                    value: "\(stats.total)",
                    icon: "person.3.fill",
                    color: .blue
                )
                StatCard(
                    title: "Activos",
                    value: "\(stats.activos)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                StatCard(
                    title: "Inactivos",
                    value: "\(stats.inactivos)",
                    icon: "xmark.circle.fill",
                    color: .red
                )
                StatCard(
                    title: "Promedio",
                    value: String(format: "%.1f", stats.promedioGeneral),
                    icon: "chart.line.uptrend.xyaxis",
                    color: .orange
                )
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Por carrera")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 16) {
                    DonutChart(porCarrera: stats.porCarrera)
                        .frame(width: 140, height: 140)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(stats.porCarrera, id: \.carrera) { item in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(colorForCarrera(item.carrera))
                                    .frame(width: 10, height: 10)
                                
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(item.carrera)
                                        .font(.caption)
                                        .lineLimit(2)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text("\(item.cantidad) estudiantes")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .padding(.top, 8)
    }
    
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            Spacer()
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct DonutChart: View {
    let porCarrera: [(carrera: String, cantidad: Int)]
    
    var total: Int {
        porCarrera.map(\.cantidad).reduce(0, +)
    }
    
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2
            let innerRadius = radius * 0.65
            var startAngle = Angle(degrees: -90)
            
            for item in porCarrera {
                let fraction = total > 0 ? Double(item.cantidad) / Double(total) : 0
                let endAngle = startAngle + Angle(degrees: fraction * 360)
                
                var path = Path()
                path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
                path.addArc(center: center, radius: innerRadius, startAngle: endAngle, endAngle: startAngle, clockwise: true)
                path.closeSubpath()
                
                context.fill(path, with: .color(colorForCarrera(item.carrera)))
                
                startAngle = endAngle
            }
        }
    }
}

fileprivate func colorForCarrera(_ carrera: String) -> Color {
    switch carrera {
    case "Diseño y Desarrollo de Software": return .blue
    case "Administración de Redes y Comunicaciones": return .green
    case "Administración de Sistemas": return .orange
    case "Diseño Gráfico Digital": return .purple
    default: return .gray
    }
}

struct EstudianteRow: View {
    let estudiante: Estudiante
    
    var body: some View {
        HStack(spacing: 14) {
            AvatarView(nombres: estudiante.nombres, apellidos: estudiante.apellidos)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(estudiante.nombreCompleto)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    StatusBadge(activo: estudiante.estado)
                }
                
                Text(estudiante.carrera)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    InfoChip(icon: "number.circle.fill", text: "Ciclo \(estudiante.ciclo)")
                    InfoChip(icon: "star.fill", text: String(format: "%.1f", estudiante.promedio))
                }
            }
        }
        .padding(.vertical, 6)
    }
}

struct AvatarView: View {
    let nombres: String
    let apellidos: String
    
    var iniciales: String {
        let n = nombres.prefix(1).uppercased()
        let a = apellidos.prefix(1).uppercased()
        return n + a
    }
    
    var color: Color {
        let seed = nombres + apellidos
        let hash = seed.utf8.reduce(0) { ($0 + Int($1)) % colors.count }
        return colors[abs(hash)]
    }
    
    private var colors: [Color] {
        [.red, .blue, .green, .orange, .purple, .pink, .teal, .indigo, .cyan, .mint]
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: 52, height: 52)
            Text(iniciales)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

struct StatusBadge: View {
    let activo: Bool
    
    var body: some View {
        Text(activo ? "Activo" : "Inactivo")
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(activo ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
            .foregroundStyle(activo ? .green : .red)
            .clipShape(Capsule())
    }
}

struct InfoChip: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Color(.secondarySystemBackground))
        .clipShape(Capsule())
    }
}
