//
//  UserProfile.swift
//  SportsHub
//
//  Created by Nisarga Patil on 19/03/26.
//


// Models/UserProfile.swift
// User profile model synced with Firebase Firestore

import Foundation

struct UserProfile: Identifiable, Codable {
    var id: String              // Firebase UID
    var displayName: String
    var email: String
    var photoURL: String?
    var favouriteSport: String?
    var favouriteTeam: String?
    var joinedDate: Date
    var isGuest: Bool

    init(id: String, displayName: String, email: String,
         photoURL: String? = nil, favouriteSport: String? = nil,
         favouriteTeam: String? = nil, joinedDate: Date = Date(),
         isGuest: Bool = false) {
        self.id = id
        self.displayName = displayName
        self.email = email
        self.photoURL = photoURL
        self.favouriteSport = favouriteSport
        self.favouriteTeam = favouriteTeam
        self.joinedDate = joinedDate
        self.isGuest = isGuest
    }

    // Firestore dictionary
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "displayName": displayName,
            "email": email,
            "joinedDate": joinedDate,
            "isGuest": isGuest
        ]
        if let photoURL { dict["photoURL"] = photoURL }
        if let favouriteSport { dict["favouriteSport"] = favouriteSport }
        if let favouriteTeam { dict["favouriteTeam"] = favouriteTeam }
        return dict
    }

    // Init from Firestore document
    init?(from dict: [String: Any], id: String) {
        guard let displayName = dict["displayName"] as? String,
              let email = dict["email"] as? String else { return nil }
        self.id = id
        self.displayName = displayName
        self.email = email
        self.photoURL = dict["photoURL"] as? String
        self.favouriteSport = dict["favouriteSport"] as? String
        self.favouriteTeam = dict["favouriteTeam"] as? String
        self.isGuest = dict["isGuest"] as? Bool ?? false
        if let ts = dict["joinedDate"] as? Double {
            self.joinedDate = Date(timeIntervalSince1970: ts)
        } else {
            self.joinedDate = Date()
        }
    }

    static let guest = UserProfile(
        id: "guest",
        displayName: "Guest User",
        email: "",
        isGuest: true
    )
}