import Foundation
import FirebaseFirestore

struct EstudianteSeeder {
    private let collection = Firestore.firestore().collection("estudiantes")
    
    private let datos: [(nombres: String, apellidos: String, carrera: String, ciclo: Int, promedio: Double, estado: Bool)] = [
        // Diseño y Desarrollo de Software
        ("Carlos Andrés", "Mendoza Rivera", "Diseño y Desarrollo de Software", 6, 17.5, true),
        ("Lucía Fernanda", "Torres Vásquez", "Diseño y Desarrollo de Software", 4, 18.2, true),
        ("Diego Armando", "Quispe Flores", "Diseño y Desarrollo de Software", 3, 14.8, true),
        ("María José", "García López", "Diseño y Desarrollo de Software", 5, 16.3, true),
        ("Andrés Felipe", "Huamán Condori", "Diseño y Desarrollo de Software", 2, 12.5, false),
        ("Valeria Sofía", "Rojas Paredes", "Diseño y Desarrollo de Software", 7, 19.1, true),
        ("Joaquín Esteban", "Medina Castro", "Diseño y Desarrollo de Software", 1, 15.0, true),
        ("Camila Alejandra", "Vargas Soto", "Diseño y Desarrollo de Software", 4, 13.7, false),
        
        // Administración de Redes y Comunicaciones
        ("Sebastián", "Morales Díaz", "Administración de Redes y Comunicaciones", 5, 16.8, true),
        ("Isabella", "Cruz Hernández", "Administración de Redes y Comunicaciones", 3, 17.2, true),
        ("Mateo", "Salazar Guzmán", "Administración de Redes y Comunicaciones", 6, 15.5, true),
        ("Ana Lucía", "Reyes Martínez", "Administración de Redes y Comunicaciones", 2, 11.9, false),
        ("Gabriel", "Pérez Aguilar", "Administración de Redes y Comunicaciones", 4, 18.7, true),
        ("Daniela", "Ortega Muñoz", "Administración de Redes y Comunicaciones", 1, 14.2, true),
        
        // Administración de Sistemas
        ("Santiago", "López Ramírez", "Administración de Sistemas", 5, 16.0, true),
        ("Valentina", "Castillo Núñez", "Administración de Sistemas", 3, 19.4, true),
        ("Nicolás", "Gutiérrez Espinoza", "Administración de Sistemas", 7, 17.8, true),
        ("Mariana", "Silva Bravo", "Administración de Sistemas", 2, 13.1, false),
        ("Emiliano", "Ríos Contreras", "Administración de Sistemas", 4, 15.6, true),
        ("Renata", "Delgado Peña", "Administración de Sistemas", 6, 18.0, true),
        ("Tomás", "Herrera Campos", "Administración de Sistemas", 1, 10.5, false),
        
        // Diseño Gráfico Digital
        ("Sofía", "Aguirre Montoya", "Diseño Gráfico Digital", 4, 17.3, true),
        ("Benjamín", "Navarro Vega", "Diseño Gráfico Digital", 3, 16.5, true),
        ("Emma", "Romero Salinas", "Diseño Gráfico Digital", 5, 18.9, true),
        ("Lucas", "Ibarra Cordero", "Diseño Gráfico Digital", 2, 14.0, true),
        ("Florencia", "Mendoza Cabrera", "Diseño Gráfico Digital", 6, 19.5, true),
        ("Emilio", "Paredes Roldán", "Diseño Gráfico Digital", 1, 12.8, false),
        ("Julieta", "Figueroa Tapia", "Diseño Gráfico Digital", 4, 15.2, true),
    ]
    
    func seed() async throws {
        // Verificar si ya hay datos
        let existing = try await collection.limit(to: 1).getDocuments()
        guard existing.documents.isEmpty else {
            print("Ya existen datos, saltando seeder")
            return
        }
        
        print("Insertando \(datos.count) estudiantes...")
        
        for d in datos {
            let est = Estudiante(
                nombres: d.nombres,
                apellidos: d.apellidos,
                carrera: d.carrera,
                ciclo: d.ciclo,
                promedio: d.promedio,
                estado: d.estado
            )
            try collection.addDocument(from: est)
        }
        
        print("Seeder completado: \(datos.count) estudiantes insertados")
    }
}
