import SwiftUI

struct LanguageSelectionView: View {
    @State private var selectedLanguage = "English"
    let languages = ["English", "Afrikaans", "German"]

    var body: some View {
        NavigationView {
            VStack(spacing: .buffrSpacingL) {
                Text("Choose Your Language")
                    .font(.buffrLargeTitle)
                    .foregroundColor(.buffrText)

                Picker("Language", selection: $selectedLanguage) {
                    ForEach(languages, id: \.self) {
                        Text($0)
                    }
                }
                .pickerStyle(WheelPickerStyle())

                NavigationLink(destination: PhoneNumberRegistrationView()) {
                    Text("Continue")
                        .font(.buffrHeadline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.buffrPrimary)
                        .cornerRadius(12)
                }
            }
            .padding()
            .background(Color.buffrBackground)
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    LanguageSelectionView()
}