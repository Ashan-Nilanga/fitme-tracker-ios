import SwiftUI
import LocalAuthentication

struct SignInView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var faceIDAttempted = false   // Track if Face ID was already tried

    @AppStorage("isUserLoggedIn") private var isUserLoggedIn: Bool = false
    @AppStorage("storedEmail") private var storedEmail: String = ""
    @AppStorage("storedPassword") private var storedPassword: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("FitMe Tracker")
                    .font(.largeTitle)
                    .bold()
                    .italic()
                    .foregroundColor(.green)
                Text("Sign In")
                    .font(.largeTitle)
                    .bold()
                
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                
                SecureField("Password", text: $password)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)

                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                Button(action: signIn) {
                    Text("Sign In")
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .cornerRadius(10)
                }

                NavigationLink(destination: SignUpView()) {
                    Text("Don't have an account? Sign Up")
                        .foregroundColor(.green)
                        .bold()
                }
            }
            .padding()
            .navigationBarHidden(true)
        }
    }

    // Sign In Logic
    private func signIn() {
        if faceIDAttempted {
            // If Face ID already attempted once, go directly to credentials login
            loginWithCredentials()
        } else {
            faceIDAttempted = true
            authenticateWithFaceID()
        }
    }

    //Face ID Authentication
    private func authenticateWithFaceID() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) { //check whether face id available or not in the iphone
            let reason = "Authenticate with Face ID to continue."

            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        print("Face ID success")
                        errorMessage = nil
                        isUserLoggedIn = true
                    } else {
                        print("Face ID failed: \(authenticationError?.localizedDescription ?? "unknown error")")
                        errorMessage = "Face ID failed. Please sign in with your email and password."
                        // After failure, only credentials will be allowed
                    }
                }
            }
        } else {
            print("Face ID not available on this device")
            errorMessage = "Face ID not available. Please sign in with your email and password."
            // After unavailability, only credentials will be allowed
        }
    }

    // Username & Password Authentication
    private func loginWithCredentials() {
        guard isValidEmail(email) else {
            errorMessage = "Please enter a valid email."
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters long."
            return
        }

        if email == storedEmail && password == storedPassword {
            errorMessage = nil
            isUserLoggedIn = true
        } else {
            errorMessage = "Invalid email or password."
        }
    }

    // Email Validation
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
}

