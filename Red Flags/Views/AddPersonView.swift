//
//  AddPersonView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 4/28/24.
//
import SwiftUI
import SwiftData

struct AddPersonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context: ModelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onSave: () -> Void = {}

    @State private var name: String = ""
    @State private var age: String = ""
    @State private var city: String = ""
    @State private var heightFeet = 5
    @State private var heightInches = 8
    @State private var startDate = Date()
    @State private var errorMessage: String?
    @State private var isSaving = false
    @State private var hasAppeared = false
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name
        case age
        case city
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.purple.opacity(0.13),
                        Color.blue.opacity(0.07),
                        Color(uiColor: .systemGroupedBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        header

                        if let errorMessage {
                            errorBanner(errorMessage)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        personalDetailsCard
                        heightCard
                        relationshipCard

                        Label(
                            "Your entries stay private on this device.",
                            systemImage: "lock.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                    .opacity(hasAppeared ? 1 : 0)
                    .offset(y: hasAppeared ? 0 : 12)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New Date")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                if focusedField == nil {
                    saveBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.22), value: focusedField)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .onAppear {
                if reduceMotion {
                    hasAppeared = true
                } else {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.86)) {
                        hasAppeared = true
                    }
                }
            }
        }
        .tint(.purple)
    }

    private var header: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 66, height: 66)
                    .shadow(color: .purple.opacity(0.25), radius: 16, y: 8)
                Image(systemName: "heart.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            Text("Who are you seeing?")
                .font(.title2.bold())
            Text("Add the basics now. You can change them anytime.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 6)
    }

    private var personalDetailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("The basics", systemImage: "person.fill")

            inputField(
                title: "Name",
                placeholder: "Their name",
                systemImage: "person",
                text: $name,
                field: .name,
                contentType: .name,
                keyboardType: .default,
                submitLabel: .next
            ) {
                focusedField = .age
            }

            inputField(
                title: "Age",
                placeholder: "18 or older",
                systemImage: "birthday.cake",
                text: $age,
                field: .age,
                contentType: nil,
                keyboardType: .numberPad,
                submitLabel: .next
            ) {
                focusedField = .city
            }

            inputField(
                title: "City",
                placeholder: "Where they live",
                systemImage: "mappin.and.ellipse",
                text: $city,
                field: .city,
                contentType: .addressCity,
                keyboardType: .default,
                submitLabel: .done
            ) {
                focusedField = nil
            }
        }
        .formCard()
    }

    private var heightCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("Height", systemImage: "ruler")

            HStack(spacing: 12) {
                heightMenu(
                    title: "Feet",
                    value: "\(heightFeet) ft",
                    range: Array(4...7),
                    selection: $heightFeet
                )
                heightMenu(
                    title: "Inches",
                    value: "\(heightInches) in",
                    range: Array(0...11),
                    selection: $heightInches
                )
            }

            Text("Recorded as \(formattedHeight(decimalFeet(feet: heightFeet, inches: heightInches)))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .formCard()
    }

    private var relationshipCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("Your connection", systemImage: "calendar.badge.heart")
            Text("When did you start seeing each other?")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            DatePicker(
                "Start date",
                selection: $startDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(.compact)
            .font(.body.weight(.medium))
            .padding(14)
            .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
        .formCard()
    }

    private var saveBar: some View {
        VStack(spacing: 0) {
            Button(action: savePerson) {
                HStack(spacing: 9) {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "heart.fill")
                    }
                    Text(isSaving ? "Saving…" : "Save Date")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .shadow(color: .purple.opacity(0.22), radius: 10, y: 5)
            }
            .disabled(isSaving)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private func inputField(
        title: String,
        placeholder: String,
        systemImage: String,
        text: Binding<String>,
        field: Field,
        contentType: UITextContentType?,
        keyboardType: UIKeyboardType,
        submitLabel: SubmitLabel,
        onSubmit: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(focusedField == field ? .purple : .secondary)
                    .frame(width: 22)
                TextField(placeholder, text: text)
                    .textContentType(contentType)
                    .keyboardType(keyboardType)
                    .submitLabel(submitLabel)
                    .focused($focusedField, equals: field)
                    .onSubmit(onSubmit)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 50)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(focusedField == field ? Color.purple : Color.clear, lineWidth: 1.5)
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: focusedField)
        }
    }

    private func sectionHeader(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
            .foregroundStyle(.primary)
    }

    private func heightMenu(
        title: String,
        value: String,
        range: [Int],
        selection: Binding<Int>
    ) -> some View {
        Menu {
            ForEach(range, id: \.self) { option in
                Button {
                    selection.wrappedValue = option
                } label: {
                    if selection.wrappedValue == option {
                        Label("\(option)", systemImage: "checkmark")
                    } else {
                        Text("\(option)")
                    }
                }
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(value)
                        .font(.title3.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.primary)
                }
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(.purple)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red)
            Text(message)
                .font(.subheadline.weight(.medium))
            Spacer(minLength: 0)
            Button {
                withAnimation { errorMessage = nil }
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Dismiss error")
        }
        .padding(14)
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    private func savePerson() {
        focusedField = nil
        withAnimation(reduceMotion ? nil : .snappy) {
            errorMessage = nil
        }

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            showError("Enter a name.", focus: .name)
            return
        }
        guard let age = Int(age), (18...120).contains(age) else {
            showError("Enter an age between 18 and 120.", focus: .age)
            return
        }
        guard !trimmedCity.isEmpty else {
            showError("Enter a city.", focus: .city)
            return
        }

        isSaving = true
        let newPerson = Person(
            id: UUID(),
            name: trimmedName,
            age: age,
            city: trimmedCity,
            height: decimalFeet(feet: heightFeet, inches: heightInches),
            startDate: startDate,
            strikes: 0
        )
        context.insert(newPerson)
        do {
            try context.save()
            dismiss()
            onSave()
        } catch {
            context.delete(newPerson)
            isSaving = false
            errorMessage = "Your date could not be saved. \(error.localizedDescription)"
        }
    }

    private func showError(_ message: String, focus: Field) {
        withAnimation(reduceMotion ? nil : .snappy) {
            errorMessage = message
        }
        focusedField = focus
    }
}

private extension View {
    func formCard() -> some View {
        self
            .padding(18)
            .background(.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.purple.opacity(0.1), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.055), radius: 14, y: 7)
    }
}

#Preview {
    AddPersonView()
}
