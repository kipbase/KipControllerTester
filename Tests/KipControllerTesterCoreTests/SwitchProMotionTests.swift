import XCTest
@testable import KipControllerTesterCore

final class SwitchProMotionTests: XCTestCase {
    private func makeReport(id: UInt8 = 0x30, counter: UInt8 = 1, samples: [[Int16]]) -> [UInt8] {
        var report = [UInt8](repeating: 0, count: 49)
        report[0] = id
        report[1] = counter
        for (sampleIndex, sample) in samples.enumerated() where sampleIndex < 3 {
            let base = 13 + 12 * sampleIndex
            for (i, value) in sample.enumerated() where i < 6 {
                let raw = UInt16(bitPattern: value)
                report[base + 2 * i] = UInt8(raw & 0xFF)
                report[base + 2 * i + 1] = UInt8(raw >> 8)
            }
        }
        return report
    }

    func testDecodesNewestSampleInSwitchFrame() throws {
        let first = [Int16](repeating: 4096, count: 6)
        let second = [Int16](repeating: -4096, count: 6)
        // accel raw (x, y, z) = (4096, 8192, -4096); gyro raw = (1000, -2000, 500)
        let newest: [Int16] = [4096, 8192, -4096, 1000, -2000, 500]
        let report = makeReport(samples: [first, second, newest])

        let decoded = try XCTUnwrap(SwitchProMotionReport.parse(report))
        let g = 1.0 / 4096.0
        XCTAssertEqual(decoded.accel.x, Float(8192 * g), accuracy: 0.0001)
        XCTAssertEqual(decoded.accel.y, Float(-4096 * g), accuracy: 0.0001)
        XCTAssertEqual(decoded.accel.z, Float(4096 * g), accuracy: 0.0001)

        let rad = 0.070 * Double.pi / 180.0
        XCTAssertEqual(decoded.gyro.x, Float(2000 * rad), accuracy: 0.0001)
        XCTAssertEqual(decoded.gyro.y, Float(1000 * rad), accuracy: 0.0001)
        XCTAssertEqual(decoded.gyro.z, Float(500 * rad), accuracy: 0.0001)
    }

    func testRejectsAllZeroBlock() {
        let report = makeReport(samples: [[Int16](repeating: 0, count: 6)])
        XCTAssertNil(SwitchProMotionReport.parse(report))
    }

    func testRejectsWrongReportIDAndShortReport() {
        let valid = makeReport(samples: [[1, 2, 3, 4, 5, 6]])
        XCTAssertNil(SwitchProMotionReport.parse(makeReport(id: 0x21, samples: [[1, 2, 3, 4, 5, 6]])))
        XCTAssertNil(SwitchProMotionReport.parse(Array(valid.prefix(48))))
        XCTAssertNil(SwitchProMotionReport.parse([]))
    }
}
