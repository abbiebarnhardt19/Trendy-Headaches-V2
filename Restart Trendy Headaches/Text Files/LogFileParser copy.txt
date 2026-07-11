//
//  LogFileParser.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/4/26.
//

import Foundation

// MARK: - Parsed Log Entry
struct ParsedLog: Equatable, Hashable {
    let date: Date
    let severity: Int
}

// MARK: - Parse Result
struct ParseResult {
    let validLogs: [ParsedLog]
    let rejections: [Rejection]
    let minSeverity: Int?
    let maxSeverity: Int?
    
    struct Rejection {
        let rowNumber: Int
        let reason: String
        let rawContent: String
    }
}

// MARK: - Log File Parser
struct LogFileParser {
    
    enum ParseError: Error, LocalizedError {
        case unableToReadFile
        case unsupportedFormat
        case emptyFile
        
        var errorDescription: String? {
            switch self {
            case .unableToReadFile: return "Couldn't read the file."
            case .unsupportedFormat: return "File format not recognized. Try CSV, TSV, JSON, or TXT."
            case .emptyFile: return "The file is empty."
            }
        }
    }
    
    
    // Main entry point — parses any supported file
    static func parse(fileURL: URL) throws -> ParseResult {
        // Security-scoped resource access (required for file picker URLs)
        let didStartAccessing = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }
        
        guard let data = try? Data(contentsOf: fileURL),
              let content = String(data: data, encoding: .utf8) else {
            throw ParseError.unableToReadFile
        }
        
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw ParseError.emptyFile }
        
        // Try JSON first (it starts with [ or {)
        if trimmed.first == "[" || trimmed.first == "{" {
            return try parseJSON(content: trimmed)
        }
        
        // Otherwise treat as delimited text (CSV, TSV, TXT)
        return parseDelimited(content: trimmed)
    }
    
    // MARK: - JSON Parser
    private static func parseJSON(content: String) throws -> ParseResult {
        guard let data = content.data(using: .utf8) else {
            throw ParseError.unableToReadFile
        }
        
        // Parse as generic JSON
        guard let json = try? JSONSerialization.jsonObject(with: data) else {
            throw ParseError.unsupportedFormat
        }
        
        // Support two shapes:
        //   1. [{"date": ..., "severity": ...}, ...]
        //   2. {"logs": [...]} or {"entries": [...]}
        var rawEntries: [[String: Any]] = []
        
        if let array = json as? [[String: Any]] {
            rawEntries = array
        } else if let obj = json as? [String: Any] {
            for key in ["logs", "entries", "data", "items"] {
                if let inner = obj[key] as? [[String: Any]] {
                    rawEntries = inner
                    break
                }
            }
        }
        
        guard !rawEntries.isEmpty else { throw ParseError.unsupportedFormat }
        
        var validLogs: [ParsedLog] = []
        var rejections: [ParseResult.Rejection] = []
        
        for (index, entry) in rawEntries.enumerated() {
            let rowNum = index + 1
            let raw = String(describing: entry)
            
            // Try to find a date field (flexible key names)
            let dateValue = firstValue(in: entry, for: ["date", "day", "when", "timestamp", "logged_at", "logged"])
            let severityValue = firstValue(in: entry, for: ["severity", "level", "rating", "score", "intensity", "pain"])
            
            guard let dateRaw = dateValue else {
                rejections.append(.init(rowNumber: rowNum, reason: "Missing date field", rawContent: raw))
                continue
            }
            guard let severityRaw = severityValue else {
                rejections.append(.init(rowNumber: rowNum, reason: "Missing severity field", rawContent: raw))
                continue
            }
            
            // Parse date
            guard let date = parseDate(String(describing: dateRaw)) else {
                rejections.append(.init(rowNumber: rowNum, reason: "Invalid date: \(dateRaw)", rawContent: raw))
                continue
            }
            
            // Parse severity
            guard let severity = parseSeverity(String(describing: severityRaw)) else {
                rejections.append(.init(rowNumber: rowNum, reason: "Invalid severity: \(severityRaw)", rawContent: raw))
                continue
            }
            
            validLogs.append(ParsedLog(date: date, severity: severity))
        }
        
        let minSev = validLogs.map(\.severity).min()
        let maxSev = validLogs.map(\.severity).max()
        return ParseResult(
            validLogs: validLogs,
            rejections: rejections,
            minSeverity: minSev,
            maxSeverity: maxSev
        )
    }
    
    // Helper: look up value by any of several possible keys (case insensitive)
    private static func firstValue(in dict: [String: Any], for keys: [String]) -> Any? {
        for key in keys {
            for (dictKey, value) in dict {
                if dictKey.lowercased() == key.lowercased() {
                    return value
                }
            }
        }
        return nil
    }
    
    // MARK: - Delimited (CSV / TSV / TXT) Parser
    // MARK: - Delimited (CSV / TSV / TXT) Parser
    private static func parseDelimited(content: String) -> ParseResult {
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        guard !lines.isEmpty else {
            return ParseResult(validLogs: [], rejections: [], minSeverity: nil, maxSeverity: nil)
        }
        
        // Detect delimiter from first line: comma, tab, or semicolon
        let firstLine = lines[0]
        let delimiter: Character
        if firstLine.contains("\t") {
            delimiter = "\t"
        } else if firstLine.contains(",") {
            delimiter = ","
        } else if firstLine.contains(";") {
            delimiter = ";"
        } else {
            delimiter = " "
        }
        
        // Use quote-aware parsing
        let firstColumns = parseCSVLine(firstLine, delimiter: delimiter)
        
        // Detect if first row is a header
        let hasHeader = firstColumns.contains { col in
            col.rangeOfCharacter(from: .letters) != nil && parseDate(col) == nil
        }
        
        var dateColumnIndex: Int?
        var severityColumnIndex: Int?
        var dataLines = lines
        
        if hasHeader {
            for (i, col) in firstColumns.enumerated() {
                let normalized = col.lowercased().trimmingCharacters(in: .whitespaces)
                if dateColumnIndex == nil && ["date", "day", "when", "timestamp", "logged_at", "logged"].contains(normalized) {
                    dateColumnIndex = i
                }
                if severityColumnIndex == nil && ["severity", "level", "rating", "score", "intensity", "pain"].contains(normalized) {
                    severityColumnIndex = i
                }
            }
            dataLines = Array(lines.dropFirst())
        }
        
        if dateColumnIndex == nil { dateColumnIndex = 0 }
        if severityColumnIndex == nil { severityColumnIndex = 1 }
        
        var validLogs: [ParsedLog] = []
        var rejections: [ParseResult.Rejection] = []
        
        for (index, line) in dataLines.enumerated() {
            let rowNum = hasHeader ? index + 2 : index + 1
            let columns = parseCSVLine(line, delimiter: delimiter)   // ← Quote-aware!
            
            guard columns.count > max(dateColumnIndex!, severityColumnIndex!) else {
                rejections.append(.init(rowNumber: rowNum, reason: "Not enough columns", rawContent: line))
                continue
            }
            
            let dateStr = columns[dateColumnIndex!]
            let severityStr = columns[severityColumnIndex!]
            
            guard !dateStr.isEmpty else {
                rejections.append(.init(rowNumber: rowNum, reason: "Missing date", rawContent: line))
                continue
            }
            guard !severityStr.isEmpty else {
                rejections.append(.init(rowNumber: rowNum, reason: "Missing severity", rawContent: line))
                continue
            }
            
            guard let date = parseDate(dateStr) else {
                rejections.append(.init(rowNumber: rowNum, reason: "Invalid date: \"\(dateStr)\"", rawContent: line))
                continue
            }
            guard let severity = parseSeverity(severityStr) else {
                rejections.append(.init(rowNumber: rowNum, reason: "Invalid severity: \"\(severityStr)\"", rawContent: line))
                continue
            }
            
            validLogs.append(ParsedLog(date: date, severity: severity))
        }
        
        let minSev = validLogs.map(\.severity).min()
        let maxSev = validLogs.map(\.severity).max()
        return ParseResult(
            validLogs: validLogs,
            rejections: rejections,
            minSeverity: minSev,
            maxSeverity: maxSev
        )
    }
    
    // MARK: - Quote-Aware CSV Line Parser
    private static func parseCSVLine(_ line: String, delimiter: Character) -> [String] {
        var columns: [String] = []
        var current = ""
        var insideQuotes = false
        
        var i = line.startIndex
        while i < line.endIndex {
            let char = line[i]
            
            if char == "\"" {
                // Check for escaped quote ("" inside quoted field)
                let nextIndex = line.index(after: i)
                if insideQuotes && nextIndex < line.endIndex && line[nextIndex] == "\"" {
                    current.append("\"")
                    i = line.index(after: nextIndex)
                    continue
                }
                // Toggle quote state
                insideQuotes.toggle()
            } else if char == delimiter && !insideQuotes {
                // End of column
                columns.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            } else {
                current.append(char)
            }
            
            i = line.index(after: i)
        }
        
        // Add final column
        columns.append(current.trimmingCharacters(in: .whitespaces))
        
        return columns
    }
    
    // MARK: - Date Parsing (flexible formats)
    private static let dateFormats = [
        "yyyy-MM-dd",
        "yyyy/MM/dd",
        "MM/dd/yyyy",
        "M/d/yyyy",
        "MM-dd-yyyy",
        "M/d/yy",
        "MM/dd/yy",
        "dd-MM-yyyy",
        "dd/MM/yyyy",
        "yyyy-MM-dd'T'HH:mm:ss",
        "yyyy-MM-dd'T'HH:mm:ssZ",
        "yyyy-MM-dd HH:mm:ss",
        "MMM d, yyyy",
        "MMMM d, yyyy",
        "d MMM yyyy",
        "d MMMM yyyy"
    ]
    
    private static func parseDate(_ str: String) -> Date? {
        let cleaned = str.trimmingCharacters(in: .whitespaces)
        
        // Try ISO8601 first
        let iso = ISO8601DateFormatter()
        if let date = iso.date(from: cleaned) { return date }
        
        // Try all common formats
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        for format in dateFormats {
            formatter.dateFormat = format
            if let date = formatter.date(from: cleaned) {
                return date
            }
        }
        return nil
    }
    
    // MARK: - Severity Parsing
    private static func parseSeverity(_ str: String) -> Int? {
        let cleaned = str.trimmingCharacters(in: .whitespaces)
        
        // Try direct int
        if let n = Int(cleaned) { return validateSeverity(n) }
        
        // Try double, then round
        if let d = Double(cleaned) { return validateSeverity(Int(d.rounded())) }
        
        // Try text labels
        let normalized = cleaned.lowercased()
        switch normalized {
        case "mild", "low": return 3
        case "moderate", "medium": return 5
        case "severe", "high": return 8
        case "extreme", "very high": return 10
        default: return nil
        }
    }
    
    private static func validateSeverity(_ n: Int) -> Int? {
        guard n >= 1 && n <= 10 else { return nil }
        return n
    }
    
    // MARK: - Convert to ISO Date String (for Supabase)
    static func isoDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
    
    static func rescale(logs: [ParsedLog], fromMax sourceMax: Int) -> [ParsedLog] {
        // Already 1-10? No change
        guard sourceMax != 10 else { return logs }
        
        let sourceMaxD = Double(sourceMax)
        let targetMax = 10.0
        
        return logs.map { log in
            let scaled = (Double(log.severity) / sourceMaxD) * targetMax
            let rounded = Int(scaled.rounded())
            let clamped = max(1, min(10, rounded))
            return ParsedLog(date: log.date, severity: clamped)
        }
    }
    
    
}
