import UIKit
import SwiftUI

class DeviceInfoManager: ObservableObject {
    @Published var deviceName: String = ""
    @Published var modelName: String = ""
    @Published var iosVersion: String = ""
    @Published var batteryLevel: Int = 0
    @Published var batteryState: String = ""
    @Published var isLowPowerMode: Bool = false
    @Published var totalStorage: String = ""
    @Published var freeStorage: String = ""
    @Published var ramAmount: String = ""
    @Published var processorName: String = ""
    
    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refreshData()
    }
    
    func refreshData() {
        let device = UIDevice.current
        self.deviceName = device.name
        self.iosVersion = "iOS \(device.systemVersion)"
        
        let level = device.batteryLevel
        self.batteryLevel = level < 0 ? 100 : Int(level * 100)
        
        switch device.batteryState {
        case .charging: self.batteryState = "Заряжается ⚡️"
        case .full: self.batteryState = "Заряжен (100%)"
        case .unplugged: self.batteryState = "От батареи"
        default: self.batteryState = "Неизвестно"
        }
        
        self.isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
        
        let specs = getHardwareSpecs()
        self.modelName = specs.model
        self.processorName = specs.chip
        self.ramAmount = specs.ram
        
        updateStorage()
    }
    
    private func updateStorage() {
        let fileURL = URL(fileURLWithPath: NSHomeDirectory() as String)
        do {
            let values = try fileURL.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey])
            if let total = values.volumeTotalCapacity, let free = values.volumeAvailableCapacityForImportantUsage {
                let totalGB = Double(total) / 1_000_000_000
                let freeGB = Double(free) / 1_000_000_000
                self.totalStorage = String(format: "%.0f ГБ", totalGB)
                self.freeStorage = String(format: "%.1f ГБ свободно", freeGB)
            }
        } catch {
            self.totalStorage = "Н/Д"
            self.freeStorage = "Н/Д"
        }
    }
    
    private func getHardwareSpecs() -> (model: String, chip: String, ram: String) {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        let ramBytes = ProcessInfo.processInfo.physicalMemory
        let ramGB = String(format: "%.0f ГБ", Double(ramBytes) / 1_073_741_824)
        
        switch identifier {
        case "iPhone10,3", "iPhone10,6": return ("iPhone X", "Apple A11 Bionic", ramGB)
        case "iPhone11,2": return ("iPhone XS", "Apple A12 Bionic", ramGB)
        case "iPhone11,4", "iPhone11,6": return ("iPhone XS Max", "Apple A12 Bionic", ramGB)
        case "iPhone11,8": return ("iPhone XR", "Apple A12 Bionic", ramGB)
        case "iPhone12,1": return ("iPhone 11", "Apple A13 Bionic", ramGB)
        case "iPhone12,3": return ("iPhone 11 Pro", "Apple A13 Bionic", ramGB)
        case "iPhone12,5": return ("iPhone 11 Pro Max", "Apple A13 Bionic", ramGB)
        case "iPhone13,2": return ("iPhone 12", "Apple A14 Bionic", ramGB)
        case "iPhone13,3": return ("iPhone 12 Pro", "Apple A14 Bionic", ramGB)
        case "iPhone14,5": return ("iPhone 13", "Apple A15 Bionic", ramGB)
        case "iPhone14,2": return ("iPhone 13 Pro", "Apple A15 Bionic", ramGB)
        case "iPhone15,2": return ("iPhone 14 Pro", "Apple A16 Bionic", ramGB)
        case "iPhone16,1": return ("iPhone 15 Pro", "Apple A17 Pro", ramGB)
        case "iPhone17,1": return ("iPhone 16 Pro", "Apple A18 Pro", ramGB)default: return (identifier, "Apple Silicon", ramGB)
        }
    }
}