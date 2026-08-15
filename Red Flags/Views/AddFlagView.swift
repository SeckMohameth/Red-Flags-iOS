//
//  AddFlagView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 5/26/24.
//
import SwiftUI
import SwiftData

struct AddFlagView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var context: ModelContext
    
    var person: Person

    @State private var title: String = ""
    @State private var detail: String = ""
    @State private var isGreen: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Flag Details")) {
                    TextField("Title", text: $title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextEditor(text: $detail)
                        .frame(height: 100)
                        .border(Color.gray, width: 1)
                    
                    Picker("Flag Type", selection: $isGreen) {
                        Text("Red").tag(false)
                        Text("Green").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Add Flag")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveFlag) {
                        Text("Save")
                            .font(.headline)
                            .padding()
                    }
                }
            }
            .alert("Unable to Save", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Please check the flag and try again.")
            }
        }
    }

    private func saveFlag() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            errorMessage = "Enter a title for the flag."
            return
        }

        let newFlag = Flag(
            title: trimmedTitle,
            detail: trimmedDetail,
            isGreenFlag: isGreen,
            timeStamp: Date()
        )
        context.insert(newFlag)
        var flags = person.flags ?? []
        flags.append(newFlag)
        person.flags = flags

        do {
            try context.save()
            dismiss()
        } catch {
            context.delete(newFlag)
            errorMessage = "The flag could not be saved. \(error.localizedDescription)"
        }
    }
}

#Preview {
    AddFlagView(person: Person(id: UUID(), name: "Sample Person", age: 30, city: "Sample City", height: 6.0, startDate: Date(), strikes: 0))
}
