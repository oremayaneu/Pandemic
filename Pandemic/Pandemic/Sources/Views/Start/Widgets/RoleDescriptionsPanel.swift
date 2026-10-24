import SwiftUI

struct RoleDescriptionsPanel: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("役職説明")
                .font(.headline)
                .fontWeight(.bold)

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(PlayerRole.allCases, id: \.self) { role in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(role.color)
                                    .frame(width: 12, height: 12)

                                Text(role.displayName)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }

                            Text(role.abilityText)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(uiColor: .systemGray6))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
        }
        .padding()
    }
}

#Preview {
    RoleDescriptionsPanel()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.1, green: 0.15, blue: 0.2))
}
