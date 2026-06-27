//
//  EnvLoader.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/26/26.
//

import Foundation

/// Loads key=value pairs from a `.env` file bundled with the app.
/// Usage:
///   EnvLoader.shared.get("SUPABASE_URL")
///   EnvLoader.shared.require("SUPABASE_ANON_KEY")
final class EnvLoader {
    static let shared = EnvLoader()
    private var values: [String: String] = [:]

    private init() {
        load()
    }

    private func load() {
        // Try multiple filename variants since Xcode handles dot-files inconsistently
        let candidates: [(name: String, ext: String?)] = [
            (".env", nil),
            ("env", nil),
            ("env", "txt"),
            ("Config", "env")
        ]

        var foundPath: String?
        for candidate in candidates {
            if let path = Bundle.main.path(forResource: candidate.name, ofType: candidate.ext) {
                foundPath = path
                print("📄 Found env file at: \(path)")
                break
            }
        }

        guard let path = foundPath else {
            print("⚠️ No .env file found in app bundle.")
            print("⚠️ Make sure .env is added to your app target in Xcode (File Inspector → Target Membership).")
            return
        }

        guard let content = try? String(contentsOfFile: path, encoding: .utf8) else {
            print("⚠️ Could not read env file at \(path)")
            return
        }

        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            // Skip blank lines and comments
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { continue }

            // Split on the FIRST '=' only (URLs and tokens can contain '=')
            if let equalsIndex = trimmed.firstIndex(of: "=") {
                let key = String(trimmed[..<equalsIndex])
                    .trimmingCharacters(in: .whitespaces)
                let value = String(trimmed[trimmed.index(after: equalsIndex)...])
                    .trimmingCharacters(in: .whitespaces)
                values[key] = value
            }
        }

        print("✅ Loaded \(values.count) env variable(s): \(values.keys.joined(separator: ", "))")
    }

    /// Get an env value, returning nil if missing.
    func get(_ key: String) -> String? {
        return values[key]
    }

    /// Get an env value, crashing the app if missing.
    /// Use this for required values like Supabase credentials.
    func require(_ key: String) -> String {
        guard let value = values[key], !value.isEmpty else {
            fatalError("❌ Missing required env variable: \(key). Check your .env file and target membership.")
        }
        return value
    }
}
