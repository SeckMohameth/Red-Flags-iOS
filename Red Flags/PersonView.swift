//
//  FlagsView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 4/29/24.
//
import SwiftUI

struct PersonView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var person: Person

    @State private var selectedTab = 0
    @State private var showAddFlag = false
    @State private var selectedFlag: Flag?
    @State private var flagPendingDeletion: Flag?
    @State private var errorMessage: String?

    private var visibleFlags: [Flag] {
        (person.flags ?? [])
            .filter {
                switch selectedTab {
                case 0: $0.isGreenFlag
                case 1: !$0.isGreenFlag
                default: true
                }
            }
            .sorted { $0.timeStamp > $1.timeStamp }
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 8) {
                HStack {
                    Label(formattedHeight(person.height), systemImage: "ruler")
                    Spacer()
                    Label(person.city, systemImage: "mappin.and.ellipse")
                    Spacer()
                    Label("\(person.age)", systemImage: "birthday.cake")
                }
                Text(relationshipDuration(from: person.startDate))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            Picker("Flag Type", selection: $selectedTab) {
                Text("Green Flags").tag(0)
                Text("Red Flags").tag(1)
                Text("Timeline").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .tint(tabTint)

            if visibleFlags.isEmpty {
                ContentUnavailableView(
                    emptyStateTitle,
                    systemImage: selectedTab == 2 ? "clock.arrow.circlepath" : "flag",
                    description: Text(emptyStateDescription)
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                List(visibleFlags) { flag in
                    Button {
                        selectedFlag = flag
                    } label: {
                        if selectedTab == 2 {
                            TimelineFlagRow(flag: flag)
                        } else {
                            FlagRow(flag: flag)
                        }
                    }
                    .buttonStyle(.plain)
                    .swipeActions {
                        Button(role: .destructive) {
                            flagPendingDeletion = flag
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .listStyle(.plain)
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .snappy(duration: 0.35), value: selectedTab)
        .animation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.82), value: visibleFlags.count)
        .navigationTitle(person.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddFlag = true
                } label: {
                    Label("Add Flag", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddFlag) {
            AddFlagView(person: person)
        }
        .sheet(item: $selectedFlag) { flag in
            EditFlagView(flag: flag)
        }
        .alert("Delete Flag?", isPresented: Binding(
            get: { flagPendingDeletion != nil },
            set: { if !$0 { flagPendingDeletion = nil } }
        )) {
            Button("Cancel", role: .cancel) { flagPendingDeletion = nil }
            Button("Delete", role: .destructive) { deletePendingFlag() }
        } message: {
            Text("This cannot be undone.")
        }
        .alert("Unable to Delete", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "The flag could not be deleted.")
        }
    }

    private func deletePendingFlag() {
        guard let flag = flagPendingDeletion else { return }
        flagPendingDeletion = nil
        modelContext.delete(flag)
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var tabTint: Color {
        switch selectedTab {
        case 0: .green
        case 1: .red
        default: .purple
        }
    }

    private var emptyStateTitle: String {
        switch selectedTab {
        case 0: "No Green Flags Yet"
        case 1: "No Red Flags Yet"
        default: "Nothing on the Timeline Yet"
        }
    }

    private var emptyStateDescription: String {
        selectedTab == 2
            ? "Green and red flags will appear here as you add them."
            : "Tap + to record something you noticed."
    }
}

private struct FlagRow: View {
    let flag: Flag

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flag.fill")
                .foregroundStyle(flag.isGreenFlag ? .green : .red)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(flag.title)
                    .font(.headline)
                if !flag.detail.isEmpty {
                    Text(flag.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(flag.timeStamp.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}

private struct TimelineFlagRow: View {
    let flag: Flag

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Circle()
                    .fill(flag.isGreenFlag ? Color.green : Color.red)
                    .frame(width: 13, height: 13)
                    .overlay(Circle().stroke(.background, lineWidth: 3))
                Rectangle()
                    .fill((flag.isGreenFlag ? Color.green : Color.red).opacity(0.25))
                    .frame(width: 2)
                    .frame(minHeight: 54)
            }
            .padding(.top, 5)

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Label(flag.isGreenFlag ? "Green Flag" : "Red Flag", systemImage: "flag.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(flag.isGreenFlag ? .green : .red)
                    Spacer()
                    Text(flag.timeStamp.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(flag.title)
                    .font(.headline)
                if !flag.detail.isEmpty {
                    Text(flag.detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
