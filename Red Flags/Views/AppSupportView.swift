import SwiftUI
import UIKit

struct AppSupportView: View {
    @Environment(\.dismiss) private var dismiss

    private let supportEmail = "support@mostudios.io"

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
    }

    private var versionDescription: String {
        "Version \(version) (\(build))"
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
                        contactCard
                        responseNote

                        VStack(spacing: 4) {
                            Text("Red Flags")
                                .font(.footnote.weight(.semibold))
                            Text(versionDescription)
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 8)
                        .accessibilityElement(children: .combine)
                    }
                    .padding(18)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Support & Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(.purple)
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 72)
                    .shadow(color: .purple.opacity(0.25), radius: 16, y: 8)
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            Text("Help shape Red Flags")
                .font(.title2.bold())
            Text("Found an issue or have an idea? Send it directly to Mo, the developer behind MoStudios.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 8)
    }

    private var contactCard: some View {
        VStack(spacing: 0) {
            supportLink(
                title: "Send Feedback",
                subtitle: supportEmail,
                systemImage: "envelope.fill",
                tint: .purple,
                destination: emailURL(subject: "Red Flags Feedback")
            )

            Divider().padding(.leading, 58)

            supportLink(
                title: "Request a Feature",
                subtitle: "Tell me what would make the app better",
                systemImage: "lightbulb.fill",
                tint: .orange,
                destination: emailURL(subject: "Red Flags Feature Request")
            )

            Divider().padding(.leading, 58)

            supportLink(
                title: "DM on Instagram",
                subtitle: "@mostudios.io",
                systemImage: "camera.fill",
                tint: .pink,
                destination: URL(string: "https://www.instagram.com/mostudios.io/")!
            )

            Divider().padding(.leading, 58)

            supportLink(
                title: "MoStudios Support",
                subtitle: "Visit the support website",
                systemImage: "safari.fill",
                tint: .blue,
                destination: URL(string: "https://www.mostudios.io/support")!
            )
        }
        .background(.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.purple.opacity(0.1), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.055), radius: 14, y: 7)
    }

    private var responseNote: some View {
        Label {
            Text("MoStudios typically responds to support emails within 24–48 hours.")
        } icon: {
            Image(systemName: "clock.fill")
                .foregroundStyle(.purple)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }

    private func supportLink(
        title: String,
        subtitle: String,
        systemImage: String,
        tint: Color,
        destination: URL
    ) -> some View {
        Link(destination: destination) {
            HStack(spacing: 13) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(tint.gradient, in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.bold())
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .contentShape(Rectangle())
        }
        .accessibilityHint("Opens another app")
    }

    private func emailURL(subject: String) -> URL {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(
                name: "body",
                value: """
                Hi MoStudios,



                —
                Red Flags \(versionDescription)
                iOS \(UIDevice.current.systemVersion)
                """
            )
        ]
        return components.url!
    }
}
