// Views/PlayerDetailView.swift

import SwiftUI

struct PlayerDetailView: View {
    let player: Player
    @ObservedObject var viewModel: PlayerStatsViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                heroHeader
                bioCard
                if let stats = player.stats { statsCard(stats: stats) }
                if let desc = player.description, !desc.isEmpty { descriptionCard(text: desc) }
            }
            .padding()
        }
        .background(AppColors.groupedBackground.ignoresSafeArea())
        .navigationTitle(player.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavourite(player)
                } label: {
                    Image(systemName: viewModel.isFavourited(player) ? "star.fill" : "star")
                        .foregroundStyle(viewModel.isFavourited(player) ? .yellow : AppColors.secondaryText)
                }
            }
        }
    }

    // MARK: - Hero Header
    private var heroHeader: some View {
        CardView {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [AppColors.cricketBlue, AppColors.accentFallback],
                            startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 90, height: 90)
                    Text(player.name.prefix(2).uppercased())
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text(player.name).font(.title2.weight(.bold))
                HStack(spacing: 8) {
                    if let position = player.position {
                        TagPill(text: position, color: AppColors.accentFallback)
                    }
                    TagPill(text: player.sport, color: AppColors.cricketBlue)
                    if let nat = player.nationality {
                        TagPill(text: nat, color: .gray)
                    }
                }
                Text(player.team).font(.subheadline).foregroundStyle(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(20)
        }
    }

    // MARK: - Bio Card
    private var bioCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Profile").font(.headline).padding(.bottom, 12)
                if let dob = player.dateOfBirth {
                    StatRow(label: "Date of Birth", value: dob, icon: "birthday.cake")
                    Divider().padding(.vertical, 6)
                }
                StatRow(label: "Team", value: player.team, icon: "shield.fill")
                if let height = player.height {
                    Divider().padding(.vertical, 6)
                    StatRow(label: "Height", value: height, icon: "ruler")
                }
                if let weight = player.weight {
                    Divider().padding(.vertical, 6)
                    StatRow(label: "Weight", value: weight, icon: "scalemass")
                }
            }
            .padding(16)
        }
    }

    // MARK: - Stats Card
    private func statsCard(stats: PlayerStats) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Statistics").font(.headline)
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 16
                ) {
                    if let apps = stats.appearances {
                        MiniStatCell(value: "\(apps)", label: "Appearances")
                    }
                    if let goals = stats.goals {
                        MiniStatCell(value: "\(goals)", label: "Goals")
                    }
                    if let assists = stats.assists {
                        MiniStatCell(value: "\(assists)", label: "Assists")
                    }
                    if let yc = stats.yellowCards {
                        MiniStatCell(value: "\(yc)", label: "Yellow", color: .yellow)
                    }
                    if let rc = stats.redCards {
                        MiniStatCell(value: "\(rc)", label: "Red", color: .red)
                    }
                    if let rating = stats.rating {
                        MiniStatCell(value: String(format: "%.1f", rating), label: "Rating", color: .green)
                    }
                }
            }
            .padding(16)
        }
    }

    // MARK: - Description Card
    private func descriptionCard(text: String) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("About").font(.headline)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineSpacing(4)
            }
            .padding(16)
        }
    }
}

#Preview {
    NavigationStack {
        PlayerDetailView(player: Player.samples[0], viewModel: PlayerStatsViewModel())
    }
}
