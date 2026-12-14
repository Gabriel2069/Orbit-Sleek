import Foundation
import XCTest
@testable import MacCleanKit

final class SleekFunctionalPolicyTests: XCTestCase {
    func testBatteryRawCapacityRatio() {
        XCTAssertEqual(HardwareSensorNormalizer.batteryHealthFraction(from: ["AppleRawMaxCapacity": 4500, "DesignCapacity": 5000]), 0.9)
        XCTAssertNil(HardwareSensorNormalizer.batteryHealthFraction(from: ["MaxCapacity": 90, "DesignCapacity": 5000]))
        XCTAssertNil(HardwareSensorNormalizer.batteryHealthFraction(from: ["AppleRawMaxCapacity": 90, "DesignCapacity": 5000]))
        XCTAssertNil(HardwareSensorNormalizer.batteryHealthFraction(from: ["AppleRawMaxCapacity": 4500, "DesignCapacity": 0]))
        XCTAssertNil(HardwareSensorNormalizer.batteryHealthFraction(from: ["AppleRawMaxCapacity": 9000, "DesignCapacity": 5000]))
        XCTAssertEqual(HardwareSensorNormalizer.batteryCycles(from: ["CycleCount": 0]), 0)
        XCTAssertEqual(HardwareSensorNormalizer.batteryCycles(from: ["CycleCount": 311]), 311)
        XCTAssertNil(HardwareSensorNormalizer.batteryCycles(from: ["CycleCount": -1]))
        XCTAssertNil(HardwareSensorNormalizer.batteryCycles(from: ["CycleCount": 1.5]))
    }

    func testSensitiveCategoriesRequireOptIn() {
        for category: ScanCategory in [.documentVersions, .iosDeviceBackups, .xcodeJunk,
            .languageFiles, .oldUpdates, .brokenDownloads, .incompleteDownloads, .mailAttachments, .trashBins] {
            XCTAssertFalse(category.autoSelect, "\(category) must require review")
        }
    }

    func testAdditionalEditorCacheTargetsAreNarrowAndAged() {
        let targets = IDECachesCategory().targets.filter { $0.path.path.contains("/Application Support/Code/") }
        XCTAssertFalse(targets.isEmpty)
        for target in targets {
            XCTAssertTrue(["Cache", "Code Cache", "GPUCache", "CachedData", "CachedProfilesData"].contains(target.path.lastPathComponent))
            XCTAssertEqual(target.minAge, 7 * 24 * 3600)
        }
        XCTAssertFalse(ScanCategory.ideCaches.autoSelect)
        XCTAssertFalse(ScanCategory.packageManagerCaches.autoSelect)
    }
}
