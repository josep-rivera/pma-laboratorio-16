import Foundation
import FirebaseFirestore

struct Estudiante: Identifiable, Codable {
    @DocumentID var id: String?
    var nombres: String
    var apellidos: String
    var carrera: String
    var ciclo: Int
    var promedio: Double
    var estado: Bool
    
    var nombreCompleto: String {
        "\(nombres) \(apellidos)"
    }
}
