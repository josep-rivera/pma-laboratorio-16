import SwiftUI

struct EstudianteCreateView: View {
    @Environment(\.dismiss) var dismiss
    @State private var nombres = ""
    @State private var apellidos = ""
    @State private var carrera = ""
    @State private var ciclo = 1
    @State private var promedio: Double = 0.0
    @State private var estado = true
    @State private var isSaving = false
    
    private let service = EstudianteService()
    var onSaved: () -> Void
    
    private let carreras = [
        "Diseño y Desarrollo de Software",
        "Administración de Redes y Comunicaciones",
        "Administración de Sistemas",
        "Diseño Gráfico Digital"
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Datos personales") {
                    TextField("Nombres", text: $nombres)
                    TextField("Apellidos", text: $apellidos)
                }
                
                Section("Datos académicos") {
                    Picker("Carrera", selection: $carrera) {
                        Text("Seleccionar").tag("")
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
            .navigationTitle("Nuevo Estudiante")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { Task { await save() } }
                        .disabled(nombres.isEmpty || apellidos.isEmpty || carrera.isEmpty || isSaving)
                }
            }
        }
    }
    
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        
        let est = Estudiante(
            nombres: nombres,
            apellidos: apellidos,
            carrera: carrera,
            ciclo: ciclo,
            promedio: promedio,
            estado: estado
        )
        
        do {
            try await service.create(est)
            onSaved()
            dismiss()
        } catch {
            print("Error saving: \(error)")
        }
    }
}
