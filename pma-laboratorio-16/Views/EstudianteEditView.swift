import SwiftUI

struct EstudianteEditView: View {
    @Environment(\.dismiss) var dismiss
    @State private var carrera: String
    @State private var ciclo: Int
    @State private var promedio: Double
    @State private var estado: Bool
    @State private var isSaving = false
    
    private let service = EstudianteService()
    let estudiante: Estudiante
    var onSaved: () -> Void
    
    private let carreras = [
        "Diseño y Desarrollo de Software",
        "Administración de Redes y Comunicaciones",
        "Administración de Sistemas",
        "Diseño Gráfico Digital"
    ]
    
    init(estudiante: Estudiante, onSaved: @escaping () -> Void) {
        self.estudiante = estudiante
        self.onSaved = onSaved
        _carrera = State(initialValue: estudiante.carrera)
        _ciclo = State(initialValue: estudiante.ciclo)
        _promedio = State(initialValue: estudiante.promedio)
        _estado = State(initialValue: estudiante.estado)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Datos (solo lectura)") {
                    Text(estudiante.nombres)
                    Text(estudiante.apellidos)
                }
                
                Section("Editar") {
                    Picker("Carrera", selection: $carrera) {
                        ForEach(carreras, id: \.self) { c in
                            Text(c).tag(c)
                        }
                    }
                    
                    Stepper("Ciclo: \(ciclo)", value: $ciclo, in: 1...10)
                    
                    HStack {
                        Text("Promedio")
                        Spacer()
                        TextField("0.0", value: $promedio, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    
                    Toggle("Activo", isOn: $estado)
                }
            }
            .navigationTitle("Editar Estudiante")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { Task { await save() } }
                        .disabled(isSaving)
                }
            }
        }
    }
    
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        
        var updated = estudiante
        updated.carrera = carrera
        updated.ciclo = ciclo
        updated.promedio = promedio
        updated.estado = estado
        
        do {
            try await service.update(updated)
            onSaved()
            dismiss()
        } catch {
            print("Error updating: \(error)")
        }
    }
}
