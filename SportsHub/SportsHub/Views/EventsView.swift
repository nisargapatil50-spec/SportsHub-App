// Views/EventsView.swift

import SwiftUI
import MapKit

struct EventsView: View {
    @StateObject private var viewModel = EventsViewModel()
    @State private var showMap: Bool = true

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                AppColors.groupedBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    sportFilter.padding(.vertical, 8)

                    if showMap {
                        mapSection
                    }

                    eventList
                }
            }
            .navigationTitle("Events")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.spring(response: 0.4)) { showMap.toggle() }
                    } label: {
                        Image(systemName: showMap ? "list.bullet" : "map.fill")
                    }
                }
            }
        }
    }

    // MARK: - Sport Filter
    private var sportFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.allSports, id: \.self) { sport in
                    FilterPill(
                        label: sport,
                        isSelected: viewModel.filterSport == sport
                    ) {
                        viewModel.filterSport = sport
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Map Section (iOS 17+ API, no deprecation warning)
    private var mapSection: some View {
        Map(position: .constant(.region(viewModel.mapRegion))) {
            ForEach(viewModel.filteredEvents) { event in
                Annotation(event.title, coordinate: event.coordinate) {
                    EventMapPin(
                        event: event,
                        isSelected: viewModel.selectedEvent?.id == event.id
                    ) {
                        viewModel.centerMap(on: event)
                    }
                }
            }
        }
        .frame(height: 260)
        .overlay(alignment: .topTrailing) {
            Button {
                viewModel.resetMapRegion()
                viewModel.selectedEvent = nil
            } label: {
                Image(systemName: "location.fill")
                    .padding(8)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .padding(12)
        }
    }

    // MARK: - Event List
    private var eventList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredEvents) { event in
                    NavigationLink(destination: EventDetailView(
                        event: event,
                        viewModel: viewModel
                    )) {
                        EventRowView(
                            event: event,
                            isSelected: viewModel.selectedEvent?.id == event.id
                        )
                        .onTapGesture {
                            viewModel.centerMap(on: event)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - EventMapPin
struct EventMapPin: View {
    let event: SportEvent
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(isSelected ? AppColors.eventsViolet : AppColors.accentFallback)
                        .frame(width: isSelected ? 40 : 32, height: isSelected ? 40 : 32)
                        .shadow(color: .black.opacity(0.2), radius: 4)
                    Image(systemName: "mappin.fill")
                        .font(isSelected ? .subheadline : .caption)
                        .foregroundStyle(.white)
                }
                if isSelected {
                    Text(event.title)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(AppColors.eventsViolet)
                        .clipShape(Capsule())
                        .offset(y: -2)
                }
            }
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - EventRowView
struct EventRowView: View {
    let event: SportEvent
    let isSelected: Bool

    var body: some View {
        CardView {
            HStack(spacing: 14) {
                VStack(spacing: 2) {
                    Text(shortMonth(from: event.date))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppColors.eventsViolet)
                        .textCase(.uppercase)
                    Text(dayNumber(from: event.date))
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                }
                .frame(width: 44)

                Divider()

                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.headline).foregroundStyle(AppColors.primaryText).lineLimit(1)
                    HStack(spacing: 6) {
                        Label(event.sport, systemImage: "sportscourt")
                        Text("·")
                        Text(event.time)
                    }
                    .font(.caption).foregroundStyle(AppColors.secondaryText)
                    Label(event.venue, systemImage: "mappin")
                        .font(.caption).foregroundStyle(AppColors.tertiaryText).lineLimit(1)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: "chevron.right")
                        .font(.caption).foregroundStyle(AppColors.tertiaryText)
                    Text(event.isPaid ? "Paid" : "Free")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(event.isPaid ? .orange : .green)
                }
            }
            .padding(14)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? AppColors.eventsViolet : .clear, lineWidth: 2)
        )
    }

    private func shortMonth(from dateStr: String) -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: dateStr) else { return "" }
        f.dateFormat = "MMM"; return f.string(from: d)
    }

    private func dayNumber(from dateStr: String) -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: dateStr) else { return "" }
        f.dateFormat = "d"; return f.string(from: d)
    }
}

#Preview {
    EventsView()
}
