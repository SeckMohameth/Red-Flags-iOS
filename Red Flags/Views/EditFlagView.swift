//
//  EditFlagView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 5/26/24.
//

import SwiftUI
import SwiftData

struct EditFlagView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    var flag: Flag
    @State private var title: String
    @State private var detail: String
    @State private var isGreenFlag: Bool
    @State private var errorMessage: String?

    init(flag: Flag) {
        self.flag = flag
        _title = State(initialValue: flag.title)
        _detail = State(initialValue: flag.detail)
        _isGreenFlag = State(initialValue: flag.isGreenFlag)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                    TextField("Description", text: $detail)
                    Picker("Flag Type", selection: $isGreenFlag) {
                        Text("Red").tag(false)
                        Text("Green").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Edit Flag")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveFlag()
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
        guard !trimmedTitle.isEmpty else {
            errorMessage = "Enter a title for the flag."
            return
        }

        flag.title = trimmedTitle
        flag.detail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        flag.isGreenFlag = isGreenFlag

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "The flag could not be saved. \(error.localizedDescription)"
        }
    }
}
