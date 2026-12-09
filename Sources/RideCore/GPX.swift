import Foundation

public enum GPX {
    /// Encodes a single track as GPX 1.1 with UTC timestamps.
    public static func encode(name: String, points: [TrackPoint], creator: String = "Ninja Dash") -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]

        var out = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        out += "<gpx version=\"1.1\" creator=\"\(escape(creator))\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n"
        out += "  <trk>\n"
        out += "    <name>\(escape(name))</name>\n"
        out += "    <trkseg>\n"
        for p in points {
            let lat = String(format: "%.7f", p.latitude)
            let lon = String(format: "%.7f", p.longitude)
            out += "      <trkpt lat=\"\(lat)\" lon=\"\(lon)\">\n"
            if let altitude = p.altitude {
                let ele = String(format: "%.1f", altitude)
                out += "        <ele>\(ele)</ele>\n"
            }
            out += "        <time>\(iso.string(from: p.time))</time>\n"
            out += "      </trkpt>\n"
        }
        out += "    </trkseg>\n"
        out += "  </trk>\n"
        out += "</gpx>\n"
        return out
    }

    static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }
}
