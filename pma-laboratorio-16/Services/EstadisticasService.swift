import Foundation
import FirebaseFirestore

struct Estadisticas {
    let total: Int
    let activos: Int
    let inactivos: Int
    let promedioGeneral: Double
    let porCarrera: [(carrera: String, cantidad: Int)]
}

class EstadisticasService {
    private let collection = Firestore.firestore().collection("estudiantes")
    
    func fetch() async throws -> Estadisticas {
        let snapshot = try await collection.getDocuments()
        let estudiantes = snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
        
        let total = estudiantes.count
        let activos = estudiantes.filter(\.estado).count
        let inactivos = total - activos
        let promedioGeneral = total > 0
            ? estudiantes.map(\.promedio).reduce(0, +) / Double(total)
            : 0.0
        
        var conteo: [String: Int] = [:]
        for est in estudiantes {
            conteo[est.carrera, default: 0] += 1
        }
        let porCarrera = conteo.sorted { $0.value > $1.value }.map { (carrera: $0.key, cantidad: $0.value) }
        
        return Estadisticas(
            total: total,
            activos: activos,
            inactivos: inactivos,
            promedioGeneral: promedioGeneral,
            porCarrera: porCarrera
        )
    }
}
