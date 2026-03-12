import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var prefs = UserPreferences.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.feltGreenDark.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Card Back Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("CARD BACK STYLE")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.goldAccent)
                                .tracking(2)
                                .padding(.horizontal, 20)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                ForEach(CardBackStyle.allCases, id: \.self) { style in
                                    cardBackOption(style)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Color.goldAccent)
                    .fontWeight(.semibold)
                }
            }
            .toolbarBackground(Color.feltGreenDark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
    
    private func cardBackOption(_ style: CardBackStyle) -> some View {
        let isSelected = prefs.cardBackStyle == style
        
        return VStack(spacing: 8) {
            CardBackView(width: 80, height: 115, style: style)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cardCorner)
                        .strokeBorder(
                            isSelected ? Color.goldAccent : Color.clear,
                            lineWidth: 3
                        )
                )
                .shadow(color: isSelected ? Color.goldAccent.opacity(0.5) : .black.opacity(0.3),
                        radius: isSelected ? 12 : 4)
            
            Text(style.displayName)
                .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                .foregroundStyle(isSelected ? Color.goldAccent : .white.opacity(0.7))
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
        .onTapGesture {
            HapticManager.shared.playSelect()
            prefs.cardBackStyle = style
        }
        .accessibilityLabel("\(style.displayName) card back")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    SettingsView()
}
