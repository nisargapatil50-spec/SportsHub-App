// Design/Components.swift

import SwiftUI

// MARK: - CardView
struct CardView<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .background(AppColors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - LoadingView
struct LoadingView: View {
    var message: String = "Loading..."
    var body: some View {
        VStack(spacing: 16) {
            ProgressView().scaleEffect(1.3).tint(AppColors.accentFallback)
            Text(message).font(.subheadline).foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }
}

// MARK: - ErrorView
struct ErrorView: View {
    var message: String
    var retryAction: (() -> Void)?
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40)).foregroundStyle(.orange)
            Text("Something went wrong").font(.headline)
            Text(message)
                .font(.subheadline).foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center).padding(.horizontal)
            if let retry = retryAction {
                Button(action: retry) {
                    Label("Try Again", systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24).padding(.vertical, 10)
                        .background(AppColors.accentFallback).clipShape(Capsule())
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }
}

// MARK: - EmptyStateView
struct EmptyStateView: View {
    var icon: String
    var title: String
    var subtitle: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 48)).foregroundStyle(AppColors.secondaryText)
            Text(title).font(.headline).foregroundStyle(AppColors.primaryText)
            Text(subtitle)
                .font(.subheadline).foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center).padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - StatusBadge
struct StatusBadge: View {
    var status: Match.MatchStatus
    @State private var isPulsing = false
    var body: some View {
        HStack(spacing: 4) {
            if status == .live {
                Circle().fill(.red).frame(width: 6, height: 6)
                    .scaleEffect(isPulsing ? 1.4 : 1.0)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
                    .onAppear { isPulsing = true }
            }
            Text(status.displayText).font(.caption.weight(.bold)).foregroundStyle(.white)
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(AppColors.statusColor(for: status))
        .clipShape(Capsule())
    }
}

// MARK: - StatRow
struct StatRow: View {
    var label: String
    var value: String
    var icon: String? = nil
    var body: some View {
        HStack {
            if let icon {
                Image(systemName: icon).font(.caption)
                    .foregroundStyle(AppColors.secondaryText).frame(width: 20)
            }
            Text(label).font(.subheadline).foregroundStyle(AppColors.secondaryText)
            Spacer()
            Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(AppColors.primaryText)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - SectionHeader
struct SectionHeader: View {
    var title: String
    var action: (() -> Void)? = nil
    var actionLabel: String = "See All"
    var body: some View {
        HStack {
            Text(title).font(.title3.weight(.bold)).foregroundStyle(AppColors.primaryText)
            Spacer()
            if let action {
                Button(actionLabel, action: action)
                    .font(.subheadline).foregroundStyle(AppColors.accentFallback)
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - ErrorBannerView
struct ErrorBannerView: View {
    var message: String
    var onDismiss: () -> Void
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.white)
            Text(message).font(.caption.weight(.medium)).foregroundStyle(.white).lineLimit(2)
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "xmark").font(.caption.weight(.bold)).foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(Color.red).cornerRadius(10)
        .padding(.horizontal).padding(.top, 50)
    }
}

// MARK: - ScoreDisplay ✅ Fixed for cricket scores
struct ScoreDisplay: View {
    var homeTeam: String
    var awayTeam: String
    var homeScore: String
    var awayScore: String
    var status: Match.MatchStatus

    // Detect if this is a cricket score (contains "/" and "ov")
    private var isCricket: Bool {
        homeScore.contains("/") || awayScore.contains("/") ||
        homeScore.contains("ov") || awayScore.contains("ov")
    }

    var body: some View {
        if isCricket {
            cricketLayout
        } else {
            footballLayout
        }
    }

    // Cricket: vertical stacked layout
    private var cricketLayout: some View {
        VStack(spacing: 8) {
            // Home team row
            HStack {
                Text(homeTeam)
                    .font(.subheadline.weight(.bold))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(homeScore)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            Divider()

            // Away team row
            HStack {
                Text(awayTeam)
                    .font(.subheadline.weight(.bold))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(awayScore)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    // Football/Basketball: horizontal layout with big score in middle
    private var footballLayout: some View {
        HStack(spacing: 0) {
            Text(homeTeam)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)

            HStack(spacing: 8) {
                Text(homeScore)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                Text("–")
                    .font(.title2.weight(.light))
                    .foregroundStyle(AppColors.secondaryText)
                Text(awayScore)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
            }
            .frame(minWidth: 80)

            Text(awayTeam)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - FilterPill
struct FilterPill: View {
    var label: String
    var isSelected: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .white : AppColors.primaryText)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(isSelected ? AppColors.accentFallback : AppColors.secondaryBackground)
                .clipShape(Capsule())
        }
    }
}

// MARK: - TagPill
struct TagPill: View {
    var text: String
    var color: Color
    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color).clipShape(Capsule())
    }
}

// MARK: - MiniStatCell
struct MiniStatCell: View {
    var value: String
    var label: String
    var color: Color = AppColors.accentFallback
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
