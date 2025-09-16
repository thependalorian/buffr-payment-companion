import SwiftUI

struct OTPVerificationView: View {
    @State private var otp = ""

    var body: some View {
        VStack(spacing: .buffrSpacingL) {
            Text("Enter Verification Code")
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)

            Text("We sent a 6-digit code to your phone number.")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)

            HStack(spacing: .buffrSpacingM) {
                ForEach(0..<6) { i in
                    OTPDigitView(digit: digit(at: i))
                }
            }

            NavigationLink(destination: BiometricSetupView()) {
                Text("Verify Code")
                    .font(.buffrHeadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.buffrPrimary)
                    .cornerRadius(12)
            }

            Button(action: {
                // Resend OTP
            }) {
                Text("Resend Code")
                    .font(.buffrSubheadline)
                    .foregroundColor(.buffrPrimary)
            }
        }
        .padding()
        .background(Color.buffrBackground)
    }

    private func digit(at index: Int) -> String {
        guard index < otp.count else {
            return ""
        }
        return String(otp[otp.index(otp.startIndex, offsetBy: index)])
    }
}

struct OTPDigitView: View {
    let digit: String

    var body: some View {
        Text(digit)
            .font(.buffrTitle1)
            .frame(width: 50, height: 60)
            .background(Color.buffrSurface)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.buffrBorder, lineWidth: 1)
            )
    }
}

#Preview {
    OTPVerificationView()
}