import SwiftUI

struct PhoneNumberRegistrationView: View {
    @State private var phoneNumber = ""

    var body: some View {
        NavigationView {
            VStack(spacing: .buffrSpacingL) {
                Text("Enter Your Phone Number")
                    .font(.buffrLargeTitle)
                    .foregroundColor(.buffrText)

                Text("We'll send you a verification code to get started")
                    .font(.buffrBody)
                    .foregroundColor(.buffrTextSecondary)
                    .multilineTextAlignment(.center)

                HStack {
                    Text("+264")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    TextField("Phone Number", text: $phoneNumber)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.phonePad)
                }

                NavigationLink(destination: OTPVerificationView()) {
                    Text("Send Verification Code")
                        .font(.buffrHeadline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.buffrPrimary)
                        .cornerRadius(12)
                }

                Text("By continuing, you agree to our Terms of Service and Privacy Policy")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color.buffrBackground)
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    PhoneNumberRegistrationView()
}