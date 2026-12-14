import SwiftUI

/// Where the project lives. The website also serves the privacy policy and the list of queries
/// the app keeps itself current with (see QueryUpdates).
enum Links {
    static let website = URL(string: "https://unreeled.app")!
    /// How the app keeps an account private, in writing: the page of the video the app carries
    /// (SecurityVideo).
    static let security = URL(string: "https://unreeled.app/security")!
    /// The same page, at how notifications pass through the relay.
    static let notifications = URL(string: "https://unreeled.app/security#notifications")!
    static let privacy = URL(string: "https://unreeled.app/privacy")!
    static let source = URL(string: "https://github.com/Mdavoigneau/Unreeled")!
    static let issues = URL(string: "https://github.com/Mdavoigneau/Unreeled/issues")!
    /// Where to support the project, for those who'd like to: the app is free and sells nothing.
    static let coffee = URL(string: "https://buymeacoffee.com/matteodavoc")!
}

/// What Unreeled is and what using it means for your account: shown once before anything else,
/// and any time from About.
enum Notice {
    /// Raise it when the notice changes enough that everyone should read it again.
    static let version = 1
    static let key = "acceptedNotice"
}

/// The three things to know, on the welcome screen and in About.
struct NoticePoints: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            NoticePoint(
                symbol: "person.2", title: "Just your friends",
                text: "Posts from the people you follow, newest first, their stories, and your messages. No Reels, no suggestions, no ads."
            )
            NoticePoint(
                symbol: "exclamationmark.triangle", title: "Unofficial",
                text: "Unreeled isn't made or endorsed by Instagram or Meta. Instagram doesn't approve apps like this one, and it could restrict or disable an account that uses it. Use it at your own risk."
            )
            NoticePoint(
                symbol: "lock", title: "Private",
                text: "You log in on Instagram's own page. Your login and everything you see go only between this phone and Instagram. No analytics, no tracking."
            )
        }
    }
}

/// One thing to know on a page that asks for your agreement: a symbol, a title and a few lines.
struct NoticePoint: View {
    let symbol: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 21, weight: .light))
                .foregroundStyle(Theme.accent)
                .frame(width: 30)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.font(15, .medium))
                    .foregroundStyle(Theme.ink)
                Text(text)
                    .font(Theme.font(14))
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// The first screen, before logging in: what Unreeled is, and the risk to your account.
struct WelcomeView: View {
    let accept: () -> Void

    var body: some View {
        AnswerPage {
            VStack(spacing: 0) {
                Text("Unreeled")
                    .font(.custom("SnellRoundhand-Bold", size: 40))
                    .foregroundStyle(Theme.ink)
                Text("Your friends on Instagram, without the rabbit hole.")
                    .font(Theme.font(15))
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
                NoticePoints()
                    .padding(.top, 44)
            }
        } actions: {
            Button(action: accept) {
                Text("I Understand").filledButton()
            }
            .buttonStyle(.plain)
            HStack(spacing: 24) {
                Link("Privacy Policy", destination: Links.privacy)
                Link("Source Code", destination: Links.source)
            }
            .font(Theme.font(13))
            .frame(minHeight: 44)
        }
    }
}

/// From the top right of Settings: the notice again, the version, and the project's links.
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showsVideo = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Unreeled")
                    .font(Theme.wordmark)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, 28)
                Text("Version \(Self.version)")
                    .font(Theme.font(13))
                    .foregroundStyle(Theme.secondary)
                    .padding(.top, 2)
                NoticePoints()
                    .padding(.top, 32)
                    .padding(.horizontal, 24)
                VStack(spacing: 0) {
                    row("Website", detail: "unreeled.app", url: Links.website)
                    // Plays here, at once; the page it comes from is linked under it.
                    Button { showsVideo = true } label: {
                        rowLabel("How It Stays Private", detail: "Video", symbol: "play")
                    }
                    .buttonStyle(.plain)
                    row("Privacy Policy", url: Links.privacy)
                    row("Source Code", detail: "GitHub", url: Links.source)
                    row("Report a Problem", url: Links.issues)
                    row("Buy Me a Coffee", url: Links.coffee)
                }
                .overlay(alignment: .top) { Theme.hairline.frame(height: 0.5) }
                .padding(.top, 32)
                Text(Self.queriesStatus)
                    .font(Theme.font(12))
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .padding(24)
            }
        }
        .background(Color.white)
        .classicBar {
            Text("About").font(Theme.font(16, .medium))
        } trailing: {
            Button("Done") { dismiss() }
                .font(Theme.font(16, .medium))
                .foregroundStyle(Theme.accent)
                .padding(.trailing, 8)
        }
        .fullScreenCover(isPresented: $showsVideo) { SecurityVideo() }
    }

    /// A row that leaves the app for one of the project's pages.
    private func row(_ title: String, detail: String? = nil, url: URL) -> some View {
        Link(destination: url) { rowLabel(title, detail: detail, symbol: "arrow.up.right") }
    }

    private func rowLabel(_ title: String, detail: String?, symbol: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.ink)
            Spacer()
            if let detail { Text(detail).foregroundStyle(Theme.secondary) }
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .light))
                .foregroundStyle(Theme.secondary)
                .frame(width: 16)
        }
        .font(Theme.font(15))
        .padding(.horizontal, 24)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 0.5).padding(.leading, 24) }
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }

    /// Whether the app runs on the query IDs it shipped with or on a newer list from the project.
    @MainActor private static var queriesStatus: String {
        guard let updated = QueryUpdates.updatedAt else { return "Instagram query IDs: as shipped with this version." }
        return "Instagram query IDs: updated \(updated.formatted(.relative(presentation: .named)))."
    }
}
