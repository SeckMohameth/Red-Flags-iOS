//
//  EditPersonView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 5/26/24.
//
import SwiftUI
import SwiftData

struct EditPersonView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    var person: Person
    @State private var name: String = ""
    @State private var age = 18
    @State private var city: String = ""
    @State private var heightFeet = 5
    @State private var heightInches = 8
    @State private var startDate: Date = Date()
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    TextField("City", text: $city)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: [.date])
                    Stepper("Height: \(heightFeet)′ \(heightInches)″", value: $heightInches, in: 0...11)
                    Stepper("Feet: \(heightFeet)", value: $heightFeet, in: 4...7)
                    Stepper("Age: \(age)", value: $age, in: 18...120)
                }
            }
            .onAppear {
                name = person.name
                age = person.age
                city = person.city
                let components = heightComponents(from: person.height)
                heightFeet = components.feet
                heightInches = components.inches
                startDate = person.startDate
            }
            .navigationTitle("Edit Person")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .tint(.purple)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        savePerson()
                    }
                    .tint(.purple)
                }
            }
            .alert("Unable to Save", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Please check the form and try again.")
            }
        }
    }

    private func savePerson() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Enter a name."
            return
        }
        guard !trimmedCity.isEmpty else {
            errorMessage = "Enter a city."
            return
        }

        person.name = trimmedName
        person.age = age
        person.city = trimmedCity
        person.height = decimalFeet(feet: heightFeet, inches: heightInches)
        person.startDate = startDate

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Your changes could not be saved. \(error.localizedDescription)"
        }
    }
}

#Preview {
    EditPersonView(person: Person(id: UUID(), name: "Sample Person", age: 25, city: "Sample City", height: 5.9, startDate: Date(), strikes: 0))
}
