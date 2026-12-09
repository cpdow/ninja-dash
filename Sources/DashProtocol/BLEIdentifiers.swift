import Foundation

/// GATT identifiers documented for Kawasaki BLE5 meters (Z900 2025+).
/// The Ninja 500 may differ; the app logs everything it discovers so we can compare.
public enum BLEIdentifiers {
    public static let advertisedNamePrefix = "Kawasaki"

    public static let scanServices = [
        "C5664E44-D60B-4342-8B7B-35BD6AE28E3F",
        "4FBB7609-F50A-40C6-89A9-9BE7EA880E95",
        "99EB13AC-42C9-4745-8B76-C30141401CE5",
    ]

    public static let ble5Service = "92FAEC07-C075-4B7C-A6C2-BBD1D1A150F5"
    public static let writeCharacteristic = "ACF1B15C-10F9-4942-A32D-F9E019B95402"
    public static let notifyCharacteristics = [
        "3AABBB34-EAC0-40F5-9D50-3A1EE6787136",
        "02FAD1BD-358E-441C-B296-FE874AF38A7E",
        "5E119EBA-35A7-4463-A7AF-7FA40A302350",
    ]
}
