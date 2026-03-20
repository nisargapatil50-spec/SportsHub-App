//
//  EventDetailView.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//

// Views/EventDetailView.swift
// Detail screen for a single sports event

import SwiftUI
import MapKit

struct EventDetailView: View {
    let event: SportEvent
    @ObservedObject var viewModel: EventsViewModel

    @State private var position: MapCameraPosition

    init(event: SportEvent, viewModel: EventsViewModel) {
        self.event = event
        self.viewModel = viewModel
        _position = State(initialValue: .region(MKCoordinateRegion(
            center: event.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
        )))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Mini map
                Map(position: $position) {
                    Annotation(event.title, coordinate: event.coordinate) {
                        ZStack {
                            Circle()
                                .fill(AppColors.eventsViolet)
                                .frame(width: 14, height: 14)
                            Circle()
                                .stroke(.white, lineWidth: 3)
                                .frame(width: 20, height: 20)
                        }
                    }
                }
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                // Info card
                CardView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(event.title)
                            .font(.title2.weight(.bold))
                            .padding(.bottom, 12)

                        Group {
                            StatRow(label: "Sport", value: event.sport, icon: "sportscourt.fill")
                            Divider().padding(.vertical, 6)
                            StatRow(label: "Date", value: viewModel.formatDate(event.date), icon: "calendar")
                            Divider().padding(.vertical, 6)
                            StatRow(label: "Time", value: event.time, icon: "clock.fill")
                            Divider().padding(.vertical, 6)
                            StatRow(label: "Venue", value: event.venue, icon: "mappin.circle.fill")
                            Divider().padding(.vertical, 6)
                            StatRow(label: "Address", value: event.address, icon: "map.fill")
                            Divider().padding(.vertical, 6)
                            StatRow(label: "Entry", value: event.isPaid ? "Paid Event" : "Free Entry", icon: "ticket.fill")
                            if let capacity = event.capacity {
                                Divider().padding(.vertical, 6)
                                StatRow(label: "Capacity", value: "\(capacity) participants", icon: "person.3.fill")
                            }
                        }
                    }
                    .padding(16)
                }
                .padding(.horizontal)

                // CTA button
                if let urlStr = event.ticketURL, let url = URL(string: urlStr) {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "ticket.fill")
                            Text("Get Tickets")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.eventsViolet)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal)
                } else {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                        Text("Free Entry — No ticket required")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.15))
                    .foregroundStyle(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)
                }
            }
            .padding(.bottom, 24)
        }
        .background(AppColors.groupedBackground.ignoresSafeArea())
        .navigationTitle("Event Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        EventDetailView(event: SportEvent.samples[0], viewModel: EventsViewModel())
    }
}
