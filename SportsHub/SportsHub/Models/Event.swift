//
//  SportEvent.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//


// Models/Event.swift
// Model representing a local sports event with location data
 
import Foundation
import MapKit
 
struct SportEvent: Identifiable, Codable {
    let id: String
    let title: String
    let sport: String
    let date: String
    let time: String
    let venue: String
    let address: String
    let latitude: Double
    let longitude: Double
    let ticketURL: String?
    let imageURL: String?
    let isPaid: Bool
    let capacity: Int?
 
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
 
// MARK: - Sample Data
extension SportEvent {
    static let samples: [SportEvent] = [
        SportEvent(id: "1", title: "5K Community Run",
                   sport: "Running", date: "2026-03-22", time: "07:00",
                   venue: "Central Park", address: "Central Park, New York, NY",
                   latitude: 40.7829, longitude: -73.9654,
                   ticketURL: nil, imageURL: nil, isPaid: false, capacity: 500),
        SportEvent(id: "2", title: "City Basketball Tournament",
                   sport: "Basketball", date: "2026-03-25", time: "14:00",
                   venue: "Madison Square Garden", address: "4 Pennsylvania Plaza, New York, NY",
                   latitude: 40.7505, longitude: -73.9934,
                   ticketURL: "https://example.com", imageURL: nil, isPaid: true, capacity: 200),
        SportEvent(id: "3", title: "Football Friendly Match",
                   sport: "Football", date: "2026-03-29", time: "16:00",
                   venue: "Yankee Stadium", address: "1 E 161 St, Bronx, NY",
                   latitude: 40.8296, longitude: -73.9262,
                   ticketURL: nil, imageURL: nil, isPaid: false, capacity: 300),
        SportEvent(id: "4", title: "Tennis Open Practice",
                   sport: "Tennis", date: "2026-04-02", time: "10:00",
                   venue: "USTA Billie Jean King Center", address: "Flushing, NY",
                   latitude: 40.7502, longitude: -73.8462,
                   ticketURL: "https://example.com", imageURL: nil, isPaid: true, capacity: 100),
        SportEvent(id: "5", title: "Cycling Gran Fondo",
                   sport: "Cycling", date: "2026-04-05", time: "08:00",
                   venue: "Brooklyn Bridge", address: "Brooklyn Bridge, New York, NY",
                   latitude: 40.7061, longitude: -73.9969,
                   ticketURL: nil, imageURL: nil, isPaid: false, capacity: 1000),
    ]
}