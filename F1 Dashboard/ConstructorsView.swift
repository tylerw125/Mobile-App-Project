import SwiftUI

// Step 1 stub — full implementation in Step 2
struct ConstructorsView: View {
    var body: some View {
        ZStack {
            F1Colors.background.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("CONSTRUCTORS")
                    .font(F1Typography.title)
                    .foregroundColor(F1Colors.primaryText)
                Text("Coming in Step 2")
                    .font(F1Typography.body)
                    .foregroundColor(F1Colors.secondaryText)
            }
        }
    }
}
