// ViewModels/EventsViewModel.swift
 
import SwiftUI
import MapKit
import Combine

@MainActor
class EventsViewModel: ObservableObject {
    @Published var events: [SportEvent] = SportEvent.samples
    @Published var selectedEvent: SportEvent? = nil
    @Published var filterSport: String = "All"
    @Published var isLoading: Bool = false
 
    // MKCoordinateRegion must NOT use @Published — it crashes on init
    // Manually call objectWillChange.send() instead
    var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.7589, longitude: -73.9851),
        span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
    )
 
    var allSports: [String] {
        let sports = Set(events.map { $0.sport })
        return ["All"] + sports.sorted()
    }
 
    var filteredEvents: [SportEvent] {
        if filterSport == "All" { return events }
        return events.filter { $0.sport == filterSport }
    }
 
    func centerMap(on event: SportEvent) {
        objectWillChange.send()
        mapRegion = MKCoordinateRegion(
            center: event.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
        selectedEvent = event
    }
 
    func resetMapRegion() {
        objectWillChange.send()
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 40.7589, longitude: -73.9851),
            span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
        )
    }
 
    func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return dateString }
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}
