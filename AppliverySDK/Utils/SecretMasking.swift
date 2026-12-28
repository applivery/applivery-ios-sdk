import Foundation

extension String {
    var masked: String {
        count >= 16 ? "\(prefix(4))*****\(suffix(4))" : "*****"
    }
}

extension Data {
    var maskedLog: String {
        guard
            let json = try? JSONSerialization.jsonObject(with: self),
            let data = try? JSONSerialization.data(withJSONObject: maskSecrets(in: json), options: .prettyPrinted)
        else {
            return String(data: self, encoding: .utf8) ?? ""
        }
        return String(data: data, encoding: .utf8) ?? ""
    }
}

private func maskSecrets(in json: Any) -> Any {
    if let array = json as? [Any] {
        return array.map(maskSecrets)
    }
    guard let dictionary = json as? [String: Any] else { return json }
    return Dictionary(uniqueKeysWithValues: dictionary.map { key, value -> (String, Any) in
        guard let text = value as? String else { return (key, maskSecrets(in: value)) }
        switch key.lowercased() {
        case "password": return (key, "*****")
        case "token", "bearer", "location": return (key, text.masked)
        default: return (key, value)
        }
    })
}
