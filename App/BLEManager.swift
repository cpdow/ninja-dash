import Foundation
import CoreBluetooth
import DashProtocol

struct DiscoveredBike: Identifiable {
    let id: UUID
    let name: String
    var rssi: Int
    let advertisesKnownService: Bool
    let peripheral: CBPeripheral
}

/// Connects to a Kawasaki dash and exposes the few operations needed for the first experiments.
/// Everything discovered and received is written to `log` so results can be compared with the
/// documented Z900 protocol.
final class BLEManager: NSObject, ObservableObject {
    enum LinkState: String {
        case idle, scanning, connecting, discovering, ready
    }

    @Published private(set) var bluetoothState: CBManagerState = .unknown
    @Published private(set) var linkState: LinkState = .idle
    @Published private(set) var bikes: [DiscoveredBike] = []
    @Published private(set) var log: [String] = []
    @Published private(set) var capabilities: Capabilities?
    @Published private(set) var connectedName: String?

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?
    private var pendingCharacteristicDiscoveries = 0

    private let knownScanServices = Set(BLEIdentifiers.scanServices.map { CBUUID(string: $0) })
    private let writeUUID = CBUUID(string: BLEIdentifiers.writeCharacteristic)
    private let notifyUUIDs = Set(BLEIdentifiers.notifyCharacteristics.map { CBUUID(string: $0) })

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - Actions

    func startScan() {
        guard central.state == .poweredOn else {
            append("Bluetooth is not powered on (\(describe(central.state)))")
            return
        }
        bikes.removeAll()
        linkState = .scanning
        append("Scanning for devices named \"\(BLEIdentifiers.advertisedNamePrefix)…\"")
        central.scanForPeripherals(withServices: nil)
    }

    func stopScan() {
        central.stopScan()
        if linkState == .scanning { linkState = .idle }
    }

    func connect(_ bike: DiscoveredBike) {
        stopScan()
        peripheral = bike.peripheral
        bike.peripheral.delegate = self
        linkState = .connecting
        append("Connecting to \(bike.name)…")
        central.connect(bike.peripheral)
    }

    func disconnect() {
        if let p = peripheral { central.cancelPeripheralConnection(p) }
    }

    func requestCapabilities() {
        send(Capabilities.request, label: "capabilities request")
    }

    func sendNav(maneuver: Maneuver, distance: UInt32, unit: DistanceUnit) {
        let frame = NavFrame.encode(maneuver: maneuver, distance: distance, unit: unit)
        send(frame, label: "nav \(maneuver.name) \(distance)\(unit.label)")
    }

    func sendClear() {
        send(NavFrame.clear(), label: "clear")
    }

    func clearLog() { log.removeAll() }

    // MARK: - Writing

    private func send(_ bytes: [UInt8], label: String) {
        guard let p = peripheral, let c = writeCharacteristic else {
            append("Cannot send \(label): no write characteristic (is the bike connected?)")
            return
        }
        let type: CBCharacteristicWriteType = c.properties.contains(.write) ? .withResponse : .withoutResponse
        let maxLen = p.maximumWriteValueLength(for: type)
        if bytes.count > maxLen {
            append("Warning: frame is \(bytes.count) bytes but max write is \(maxLen)")
        }
        append("→ \(label): \(bytes.hexString) [\(type == .withResponse ? "with response" : "no response")]")
        p.writeValue(Data(bytes), for: c, type: type)
    }

    // MARK: - Logging

    private func append(_ message: String) {
        let stamp = Self.formatter.string(from: Date())
        log.append("\(stamp)  \(message)")
    }

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    private func describe(_ state: CBManagerState) -> String {
        switch state {
        case .unknown: return "unknown"
        case .resetting: return "resetting"
        case .unsupported: return "unsupported"
        case .unauthorized: return "unauthorized — allow Bluetooth for this app in Settings"
        case .poweredOff: return "powered off"
        case .poweredOn: return "powered on"
        @unknown default: return "unknown"
        }
    }

    private func describe(_ props: CBCharacteristicProperties) -> String {
        var parts: [String] = []
        if props.contains(.read) { parts.append("read") }
        if props.contains(.write) { parts.append("write") }
        if props.contains(.writeWithoutResponse) { parts.append("writeNoResp") }
        if props.contains(.notify) { parts.append("notify") }
        if props.contains(.indicate) { parts.append("indicate") }
        if props.contains(.authenticatedSignedWrites) { parts.append("signedWrite") }
        return parts.joined(separator: ",")
    }
}

// MARK: - CBCentralManagerDelegate

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        bluetoothState = central.state
        append("Bluetooth state: \(describe(central.state))")
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? peripheral.name ?? ""
        guard name.hasPrefix(BLEIdentifiers.advertisedNamePrefix) else { return }

        let advertised = (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID]) ?? []
        let known = advertised.contains { knownScanServices.contains($0) }

        if let i = bikes.firstIndex(where: { $0.id == peripheral.identifier }) {
            bikes[i].rssi = RSSI.intValue
        } else {
            bikes.append(
                DiscoveredBike(
                    id: peripheral.identifier,
                    name: name,
                    rssi: RSSI.intValue,
                    advertisesKnownService: known,
                    peripheral: peripheral
                )
            )
            append("Found \(name) (RSSI \(RSSI)); advertised services: \(advertised.map(\.uuidString))")
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectedName = peripheral.name
        linkState = .discovering
        append("Connected. Discovering services…")
        peripheral.discoverServices(nil)
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        linkState = .idle
        append("Failed to connect: \(error?.localizedDescription ?? "unknown error")")
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        linkState = .idle
        writeCharacteristic = nil
        connectedName = nil
        append("Disconnected\(error.map { ": \($0.localizedDescription)" } ?? "")")
    }
}

// MARK: - CBPeripheralDelegate

extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error { append("Service discovery error: \(error.localizedDescription)"); return }
        let services = peripheral.services ?? []
        append("Services: \(services.map(\.uuid.uuidString))")
        pendingCharacteristicDiscoveries = services.count
        if services.isEmpty { linkState = .ready }
        for s in services { peripheral.discoverCharacteristics(nil, for: s) }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        if let error { append("Characteristic discovery error: \(error.localizedDescription)") }
        for c in service.characteristics ?? [] {
            let tag = c.uuid == writeUUID ? "  <- documented write" : (notifyUUIDs.contains(c.uuid) ? "  <- documented notify" : "")
            append("  \(service.uuid.uuidString) / \(c.uuid.uuidString) [\(describe(c.properties))]\(tag)")

            if c.uuid == writeUUID { writeCharacteristic = c }
            if notifyUUIDs.contains(c.uuid) { peripheral.setNotifyValue(true, for: c) }
        }

        pendingCharacteristicDiscoveries -= 1
        if pendingCharacteristicDiscoveries <= 0 {
            linkState = .ready
            if writeCharacteristic == nil {
                append("Documented write characteristic NOT found. Compare the list above with docs/PROTOCOL.md.")
            } else {
                append("Ready. Writes may trigger an iOS pairing prompt the first time.")
            }
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateNotificationStateFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        if let error {
            append("Notify enable failed on \(characteristic.uuid.uuidString): \(error.localizedDescription)")
        } else {
            append("Notify \(characteristic.isNotifying ? "on" : "off"): \(characteristic.uuid.uuidString)")
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        if let error { append("Read/notify error: \(error.localizedDescription)"); return }
        guard let data = characteristic.value else { return }
        let bytes = [UInt8](data)
        append("← \(characteristic.uuid.uuidString.prefix(8)): \(bytes.hexString)")

        if let caps = Capabilities.parse(bytes) {
            capabilities = caps
            append("Capabilities: turn-by-turn \(caps.supportsTurnByTurn ? "supported" : "NOT supported"), status icons \(caps.supportsStatusIcons ? "supported" : "not supported") (interpretation unverified on this model)")
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didWriteValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        if let error {
            append("Write failed: \(error.localizedDescription) (\((error as NSError).domain) \((error as NSError).code))")
        } else {
            append("Write acknowledged")
        }
    }
}
