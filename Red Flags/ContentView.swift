//
//  ContentView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 4/28/24.
//
import SwiftUI
import SwiftData
import StoreKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Person.name) private var dates: [Person]

    @AppStorage(ReminderPreferences.enabledKey) private var remindersEnabled = false
    @AppStorage(ReminderPreferences.weekdayKey) private var reminderWeekday = ReminderPreferences.defaultWeekday
    @AppStorage(ReminderPreferences.hourKey) private var reminderHour = ReminderPreferences.defaultHour
    @AppStorage(ReminderPreferences.minuteKey) private var reminderMinute = ReminderPreferences.defaultMinute
    
    @State private var showAddDate = false
    @State private var selectedDate: Person?
    @State private var datePendingDeletion: Person?
    @State private var errorMessage: String?
    @State private var searchText = ""

    private var filteredDates: [Person] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return dates }
        return dates.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.city.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredDates) { person in
                    NavigationLink(destination: PersonView(person: person)) {
                        DateCardView(person: person)
                    }
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .leading, allowsFullSwipe: false) {
                        Button {
                            selectedDate = person
                        } label: {
                            HStack {
                                Image(systemName: "pencil")
                                Text("Edit")
                            }
                        }
                        .tint(.blue)
                    }
                }
                .onDelete(perform: requestDelete)
            }
            .listStyle(.plain)
            .searchable(text: $searchText, prompt: "Search names or cities")
            .overlay {
                if dates.isEmpty {
                    ContentUnavailableView {
                        Label("No Dates Yet", systemImage: "heart.text.square")
                    } description: {
                        Text("Add someone to start tracking the green flags, red flags, and everything in between.")
                    } actions: {
                        Button("Add Your First Date") {
                            showAddDate = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                    }
                } else if filteredDates.isEmpty {
                    ContentUnavailableView {
                        Label("No Matching Dates", systemImage: "magnifyingglass")
                    } description: {
                        Text("Try another name or city.")
                    } actions: {
                        Button("Clear Search") { searchText = "" }
                            .buttonStyle(.bordered)
                    }
                }
            }
            .navigationTitle("My Dates")
            .sheet(item: $selectedDate) { person in
                EditPersonView(person: person)
            }
            .sheet(isPresented: $showAddDate) {
                AddPersonView(onSave: handlePersonSaved)
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    NavigationLink {
                        DatingPulseView(dates: dates)
                    } label: {
                        Label("Dating Pulse", systemImage: "chart.bar.xaxis")
                    }

                    Button(action: {
                        showAddDate = true
                    }) {
                        Label("Add Date", systemImage: "plus")
                    }
                    .tint(.purple)
                }
            }
            .alert("Delete Date?", isPresented: Binding(
                get: { datePendingDeletion != nil },
                set: { if !$0 { datePendingDeletion = nil } }
            )) {
                Button("Cancel", role: .cancel) { datePendingDeletion = nil }
                Button("Delete", role: .destructive) { deletePendingDate() }
            } message: {
                Text("This also deletes every flag recorded for this person. This cannot be undone.")
            }
            .alert("Unable to Delete", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "The date could not be deleted.")
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                refreshReminderSchedule()
            }
        }
        .tint(.purple)
    }

    private func requestDelete(offsets: IndexSet) {
        guard let index = offsets.first else { return }
        datePendingDeletion = filteredDates[index]
    }

    private func deletePendingDate() {
        guard let person = datePendingDeletion else { return }
        datePendingDeletion = nil
        modelContext.delete(person)
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handlePersonSaved() {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            guard ReviewRequestCoordinator.shouldRequest(personCount: dates.count) else { return }
            ReviewRequestCoordinator.markRequested()
            requestReview()
        }
    }

    private func refreshReminderSchedule() {
        guard remindersEnabled else { return }

        Task {
            let status = await NotificationCoordinator.authorizationStatus()
            guard status == .authorized || status == .provisional else {
                await MainActor.run { remindersEnabled = false }
                return
            }

            try? await NotificationCoordinator.scheduleWeekly(
                weekday: reminderWeekday,
                hour: reminderHour,
                minute: reminderMinute
            )
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Person.self, inMemory: true)
}
