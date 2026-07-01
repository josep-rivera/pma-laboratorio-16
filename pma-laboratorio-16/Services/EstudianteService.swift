import Foundation
import FirebaseFirestore

class EstudianteService {
    private let collection = Firestore.firestore().collection("estudiantes")
    
    // CREATE
    func create(_ estudiante: Estudiante) async throws {
        try collection.addDocument(from: estudiante)
    }
    
    // READ - Todos
    func fetchAll() async throws -> [Estudiante] {
        let snapshot = try await collection.order(by: "nombres").getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
    }
    
    // READ - Paginado
    func fetchPaginated(limit: Int, lastDocument: DocumentSnapshot?) async throws -> ([Estudiante], DocumentSnapshot?) {
        var query = collection
            .order(by: "nombres")
            .limit(to: limit)
        
        if let last = lastDocument {
            query = query.start(afterDocument: last)
        }
        
        let snapshot = try await query.getDocuments()
        let estudiantes = snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
        let lastDoc = snapshot.documents.last
        return (estudiantes, lastDoc)
    }
    
    // UPDATE
    func update(_ estudiante: Estudiante) async throws {
        guard let id = estudiante.id else { return }
        try collection.document(id).setData(from: estudiante)
    }
    
    // DELETE
    func delete(_ estudiante: Estudiante) async throws {
        guard let id = estudiante.id else { return }
        try await collection.document(id).delete()
    }
    
    // QUERY 6a: carrera == "Diseño y Desarrollo de Software"
    func fetchByCarrera(_ carrera: String) async throws -> [Estudiante] {
        let snapshot = try await collection
            .whereField("carrera", isEqualTo: carrera)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
    }
    
    // QUERY 6b: promedio >= 16
    func fetchByPromedio(minimo: Double) async throws -> [Estudiante] {
        let snapshot = try await collection
            .whereField("promedio", isGreaterThanOrEqualTo: minimo)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
    }
    
    // QUERY 6c: estado == true (activos)
    func fetchActivos() async throws -> [Estudiante] {
        let snapshot = try await collection
            .whereField("estado", isEqualTo: true)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Estudiante.self) }
    }
}
