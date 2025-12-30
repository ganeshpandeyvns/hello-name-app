import SwiftUI

struct ContentView: View {
    @State private var name: String = ""
    @State private var message: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Hello Name")
                .font(.title)

            TextField("Enter name", text: $name)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.words)

            Button(action: submit) {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Submit")
                }
            }
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)

            if !message.isEmpty {
                Text(message)
                    .font(.headline)
            }

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
            }
        }
        .padding()
    }

    private func submit() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard isValidName(trimmed) else {
            errorMessage = "Use letters and spaces only"
            return
        }
        isLoading = true
        errorMessage = ""
        message = ""

        guard let url = URL(string: "http://localhost:8000/hello") else {
            errorMessage = "Invalid backend URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(["name": trimmed])

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
            }

            if let error = error {
                DispatchQueue.main.async {
                    errorMessage = error.localizedDescription
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    errorMessage = "No response data"
                }
                return
            }

            if let decoded = try? JSONDecoder().decode(HelloResponse.self, from: data) {
                DispatchQueue.main.async {
                    message = decoded.message
                }
                return
            }

            DispatchQueue.main.async {
                errorMessage = "Invalid response"
            }
        }.resume()
    }
}

private struct HelloResponse: Decodable {
    let message: String
}

private func isValidName(_ value: String) -> Bool {
    let allowed = CharacterSet.letters.union(.whitespaces)
    return value.unicodeScalars.allSatisfy { allowed.contains($0) }
}

#Preview {
    ContentView()
}
