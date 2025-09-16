import SwiftUI

struct BiometricSetupView: View {
    var body: some View {
        VStack(spacing: .buffrSpacingL) {
            Spacer()
            Image(systemName: "faceid")
                .font(.system(size: 80))
                .foregroundColor(.buffrPrimary)

            Text("Set Up Biometric Security")
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Text("Use your fingerprint or face to quickly and securely access your Buffr account.")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()
            Spacer()

            Button(action: {
                // Enable Biometric and navigate to main app
            }) {
                Text("Enable Biometric")
                    .font(.buffrHeadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.buffrPrimary)
                    .cornerRadius(12)
            }

            Button(action: {
                // Skip and navigate to main app
            }) {
                Text("Skip for now")
                    .font(.buffrSubheadline)
                    .foregroundColor(.buffrTextSecondary)
            }
        }
        .padding()
        .background(Color.buffrBackground.ignoresSafeArea())
    }
}

#Preview {
    BiometricSetupView()
}
