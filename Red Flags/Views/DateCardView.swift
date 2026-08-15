//
//  DateCardView.swift
//  Red Flags
//
//  Created by Mohameth Seck on 5/26/24.
//
import SwiftUI

func determineEmoji(greenFlags: Int, redFlags: Int) -> String {
    guard greenFlags + redFlags > 0 else { return "😐" }

    switch greenFlags - redFlags {
    case ...(-5): return "🤮"
    case -4...(-3): return "😡"
    case -2: return "🙄"
    case -1: return "🙁"
    case 0: return "😐"
    case 1: return "🙂"
    case 2: return "😊"
    case 3: return "🤩"
    case 4: return "😍"
    default: return "🥰"
    }
}

func heightComponents(from decimalFeet: Double) -> (feet: Int, inches: Int) {
    let totalInches = max(Int((decimalFeet * 12).rounded()), 0)
    return (totalInches / 12, totalInches % 12)
}

func decimalFeet(feet: Int, inches: Int) -> Double {
    Double(feet) + Double(inches) / 12
}

func formattedHeight(_ decimalFeet: Double) -> String {
    let components = heightComponents(from: decimalFeet)
    return "\(components.feet)′ \(components.inches)″"
}

func relationshipDuration(from startDate: Date, relativeTo endDate: Date = Date()) -> String {
    guard startDate <= endDate else {
        return "Starts \(startDate.formatted(date: .abbreviated, time: .omitted))"
    }

    let components = Calendar.current.dateComponents([.year, .month, .day], from: startDate, to: endDate)
    if let years = components.year, years > 0 {
        let months = components.month ?? 0
        return months > 0 ? "\(years)y \(months)mo together" : "\(years)y together"
    }
    if let months = components.month, months > 0 {
        return "\(months)mo together"
    }
    return "\(max(components.day ?? 0, 0))d together"
}

struct DateCardView: View {
    var person: Person

    var body: some View {
        let greenFlagsCount = person.flags?.filter { $0.isGreenFlag }.count ?? 0
        let redFlagsCount = person.flags?.filter { !$0.isGreenFlag }.count ?? 0
        let emoji = determineEmoji(greenFlags: greenFlagsCount, redFlags: redFlagsCount)

        VStack {
            HStack {
                Text(emoji)
                    .font(.system(size: 70))
                   
                VStack(alignment: .leading) {
                    Text(person.name)
                        .font(.headline)
                        .bold()
                    Text("Height: \(formattedHeight(person.height))")
                    Text("Age: \(person.age)")
                    Text(relationshipDuration(from: person.startDate))
                        .font(.caption)
                       
                    HStack {
                        Group {
                            Text("\(greenFlagsCount)")
                            Image(systemName: "flag.fill")
                                .foregroundColor(.green)
                        }
                        Group {
                            Text("\(redFlagsCount)")
                            Image(systemName: "flag.fill")
                                .foregroundColor(.red)
                        }
                    }
                }
                .frame(width: 150, height: 100)
            }
            .frame(width: 300)
            .padding()
            .background(
                LinearGradient(gradient: Gradient(colors: [Color.purple, Color.blue]), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

//#Preview {
//    DateCardView(person: Person(id: UUID(), name: "Sample Person", age: 25, city: "Sample City", height: 5.9, startDate: Date(), strikes: 0, flags: [Flag(id: UUID(), title: "Punctual", detail: "Always on time", isRedFlag: false), Flag(id: UUID(), title: "Rude", detail: "Speaks rudely", isRedFlag: true)]))
//}
