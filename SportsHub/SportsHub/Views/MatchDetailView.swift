// Views/MatchDetailView.swift
// Updated with favourite toggle button

import SwiftUI

struct MatchDetailView: View {
    let match: Match
    @ObservedObject var viewModel: LiveScoresViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                heroCard
                infoSection
                if let venue = match.venue { venueSection(venue: venue) }
            }
            .padding()
        }
        .background(AppColors.groupedBackground.ignoresSafeArea())
        .navigationTitle(match.league)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavourite(match)
                } label: {
                    Image(systemName: viewModel.isFavourited(match) ? "star.fill" : "star")
                        .foregroundStyle(viewModel.isFavourited(match) ? .yellow : AppColors.secondaryText)
                }
            }
        }
    }

    private var heroCard: some View {
        CardView {
            VStack(spacing: 16) {
                HStack {
                    Label(match.league, systemImage: "trophy.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)
                    Spacer()
                    StatusBadge(status: match.status)
                }
                Divider()
                ScoreDisplay(
                    homeTeam: match.homeTeam,
                    awayTeam: match.awayTeam,
                    homeScore: match.homeScore,
                    awayScore: match.awayScore,
                    status: match.status
                )
                .padding(.vertical, 8)
                Text(match.status.displayText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.statusColor(for: match.status))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(AppColors.statusColor(for: match.status).opacity(0.12))
                    .clipShape(Capsule())
            }
            .padding(16)
        }
    }

    private var infoSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Match Info")
                    .font(.headline)
                    .padding(.bottom, 12)
                Group {
                    StatRow(label: "Sport", value: match.sport, icon: "sportscourt.fill")
                    Divider().padding(.vertical, 6)
                    StatRow(label: "League", value: match.league, icon: "trophy")
                    Divider().padding(.vertical, 6)
                    StatRow(label: "Date", value: match.date, icon: "calendar")
                    Divider().padding(.vertical, 6)
                    StatRow(label: "Status", value: match.status.displayText, icon: "clock.fill")
                }
            }
            .padding(16)
        }
    }

    private func venueSection(venue: String) -> some View {
        CardView {
            HStack(spacing: 12) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppColors.accentFallback)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Venue")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                    Text(venue)
                        .font(.subheadline.weight(.semibold))
                }
                Spacer()
            }
            .padding(16)
        }
    }
}
