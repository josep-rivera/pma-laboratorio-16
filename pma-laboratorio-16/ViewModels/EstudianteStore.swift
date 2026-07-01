import Foundation
import FirebaseFirestore

@Observable
class EstudianteStore {
    var estudiantes: [Estudiante] = []
    var isLoading = false
    var hasMore = true
    var estadisticas: Estadisticas?
    var isLoadingStats = false
    
    private let service = EstudianteService()
    private let statsService = EstadisticasService()
    private var lastDocument: DocumentSnapshot?
    private let pageSize = 10
    
    func loadMore() async {
        guard !isLoading, hasMore else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            let (page, lastDoc) = try await service.fetchPaginated(
                limit: pageSize,
                lastDocument: lastDocument
            )
            
            if lastDocument == nil {
                estudiantes = page
            } else {
                estudiantes.append(contentsOf: page)
            }
            
            lastDocument = lastDoc
            hasMore = page.count == pageSize && lastDoc != nil
        } catch {
            print("Error loading page: \(error)")
        }
    }
    
    func refresh() async {
        lastDocument = nil
        hasMore = true
        await loadMore()
        await loadStats()
    }
    
    func loadStats() async {
        isLoadingStats = true
        defer { isLoadingStats = false }
        do {
            estadisticas = try await statsService.fetch()
        } catch {
            print("Error loading stats: \(error)")
        }
    }
    
    func remove(_ estudiante: Estudiante) {
        estudiantes.removeAll { $0.id == estudiante.id }
    }
}
