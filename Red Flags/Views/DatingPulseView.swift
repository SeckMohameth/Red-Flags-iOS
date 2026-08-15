import SwiftUI

struct DatingPulseView: View {
    let dates: [Person]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var barsRevealed = false
    @State private var showReminderSettings = false
    @State private var showAppSupport = false

    private var standings: [DateStanding] {
        DateStanding.ranked(from: dates)
    }

    private var maximumAbsoluteScore: Int {
        max(standings.map { abs($0.netScore) }.max() ?? 0, 1)
    }

    private var scoreSignature: String {
        standings.map { "\($0.id):\($0.netScore):\($0.rank)" }.joined(separator: "|")
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.purple.opacity(0.12), Color.blue.opacity(0.06), Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if standings.isEmpty {
                ContentUnavailableView {
                    Label("Your Pulse Starts Here", systemImage: "chart.bar.xaxis")
                } description: {
                    Text("Add a date to see how their green and red flags balance out.")
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        pulseHeader

                        ForEach(standings) { standing in
                            NavigationLink {
                                PersonView(person: standing.person)
                            } label: {
                                StandingCard(
                                    standing: standing,
                                    maximumAbsoluteScore: maximumAbsoluteScore,
                                    revealBar: barsRevealed
                                )
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Dating Pulse")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showReminderSettings = true
                } label: {
                    Label("Weekly Reminder", systemImage: "bell")
                }

                Button {
                    showAppSupport = true
                } label: {
                    Label("Support & Feedback", systemImage: "questionmark.bubble")
                }
            }
        }
        .sheet(isPresented: $showReminderSettings) {
            ReminderSettingsView()
        }
        .sheet(isPresented: $showAppSupport) {
            AppSupportView()
        }
        .onAppear(perform: revealBars)
        .onChange(of: scoreSignature) { _, _ in revealBars() }
        .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.82), value: scoreSignature)
    }

    private var pulseHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.pink)
                Text("The current vibe")
                    .font(.title2.bold())
            }
            Text("Green flags move right. Red flags move left. Scores are the difference between the two.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if standings.count == 1 {
                Text("Add another date when you’re ready to compare the connection.")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.purple)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func revealBars() {
        barsRevealed = reduceMotion
        guard !reduceMotion else { return }
        withAnimation(.spring(response: 0.65, dampingFraction: 0.78).delay(0.08)) {
            barsRevealed = true
        }
    }
}

private struct StandingCard: View {
    let standing: DateStanding
    let maximumAbsoluteScore: Int
    let revealBar: Bool

    private var bandColor: Color {
        switch standing.scoreBand {
        case .positive: .green
        case .neutral: .purple
        case .negative: .red
        }
    }

    private var signedScore: String {
        standing.netScore > 0 ? "+\(standing.netScore)" : "\(standing.netScore)"
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Text("#\(standing.rank)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 30)
                    .background(bandColor.gradient, in: Capsule())

                VStack(alignment: .leading, spacing: 3) {
                    Text(standing.person.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("\(standing.greenCount) green · \(standing.redCount) red")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(signedScore)
                    .font(.title3.monospacedDigit().bold())
                    .foregroundStyle(bandColor)
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.tertiary)
            }

            SignedScoreBar(
                score: standing.netScore,
                maximumAbsoluteScore: maximumAbsoluteScore,
                color: bandColor,
                revealed: revealBar
            )
            .frame(height: 28)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(bandColor.opacity(0.18), lineWidth: 1)
        }
        .shadow(color: bandColor.opacity(0.1), radius: 14, y: 7)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rank \(standing.rank), \(standing.person.name)")
        .accessibilityValue("\(standing.greenCount) green flags, \(standing.redCount) red flags, score \(signedScore), \(standing.scoreBand.accessibilityDescription)")
        .accessibilityHint("Opens date details")
    }
}

private struct SignedScoreBar: View {
    let score: Int
    let maximumAbsoluteScore: Int
    let color: Color
    let revealed: Bool

    var body: some View {
        GeometryReader { proxy in
            let halfWidth = max((proxy.size.width / 2) - 8, 0)
            let ratio = min(Double(abs(score)) / Double(maximumAbsoluteScore), 1)
            let finalWidth = halfWidth * ratio
            let barWidth = revealed ? finalWidth : 0
            let centerX = proxy.size.width / 2

            ZStack {
                Capsule()
                    .fill(Color.secondary.opacity(0.09))
                    .frame(height: 9)
                Rectangle()
                    .fill(Color.secondary.opacity(0.35))
                    .frame(width: 1, height: 24)

                if score == 0 {
                    Circle()
                        .fill(color)
                        .frame(width: 9, height: 9)
                } else {
                    Capsule()
                        .fill(color.gradient)
                        .frame(width: barWidth, height: 11)
                        .position(
                            x: score > 0 ? centerX + barWidth / 2 : centerX - barWidth / 2,
                            y: proxy.size.height / 2
                        )
                }
            }
        }
        .accessibilityHidden(true)
    }
}
