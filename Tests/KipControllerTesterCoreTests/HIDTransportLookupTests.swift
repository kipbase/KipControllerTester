import Testing
@testable import KipControllerTesterCore

struct HIDTransportLookupTests {
    @Test func mapsRegistryTransportStrings() {
        #expect(HIDTransportLookup.map("Bluetooth") == .bluetooth)
        #expect(HIDTransportLookup.map("Bluetooth Low Energy") == .bluetooth)
        #expect(HIDTransportLookup.map("USB") == .usb)
        #expect(HIDTransportLookup.map("USB Host") == .usb)
        #expect(HIDTransportLookup.map("") == .unknown)
        #expect(HIDTransportLookup.map("SPI") == .unknown)
    }
}
