import SwiftUI

struct ActivityStrip: View {
    let activity: Activity
    var body: some View {
        VStack(spacing: 9) {
            HStack {
                Label("Seria · \(activity.streak) " + (activity.streak == 1 ? "dzień" : "dni"), systemImage: "flame.fill")
                    .foregroundStyle(.orange)
                Spacer()
                Text("7 dni · +\(activity.weeklyXP) XP")
            }.font(.caption.bold()).monospacedDigit()
            HStack(spacing: 5) {
                ForEach(activity.counts.indices, id: \.self) { i in
                    Capsule().fill(activity.counts[i] > 0 ? Color.orange : Color.gray.opacity(0.32))
                        .frame(height: 8)
                        .overlay(Capsule().stroke(Color.primary.opacity(i == 6 ? 0.8 : 0),lineWidth:1))
                }
            }
        }
        .accessibilityElement(children:.combine)
        .accessibilityValue("Dni z wykonanymi zadaniami w ostatnim tygodniu: \(activity.counts.filter{$0>0}.count) z 7")
    }
}
