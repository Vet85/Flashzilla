//
//  Card.swift
//  Flashzilla
//
//  Created by Vitaliy Novichenko on 16.12.2025.
//

import Foundation

struct Card: Codable, Hashable, Identifiable {
    var id: UUID = UUID()
    var prompt: String
    var answer: String
    
    static let example = Card(prompt: "Who played the 13th Doctor in Doctor Who?", answer: "Jodie Whittaker")
}
