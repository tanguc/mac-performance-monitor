import Darwin
import XCTest

@testable import MacPerfMonitorCore

final class SystemMemoryReaderTests: XCTestCase {
    // rev1 layout: 38 integer_t, stable since macOS 10.9; the kernel never expects less
    func testVMInfoCountIsRev1() {
        XCTAssertEqual(SystemMemoryReader.vmInfo64Rev1Count, 38)
    }

    func testVMInfoCountFitsInsideStruct() {
        let full = MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride
        XCTAssertLessThanOrEqual(Int(SystemMemoryReader.vmInfo64Rev1Count), full)
    }

    func testSampleVMReturnsPages() throws {
        let vm = try XCTUnwrap(SystemMemoryReader().sampleVM())
        XCTAssertGreaterThan(vm.free + vm.active + vm.inactive + vm.wired, 0)
        XCTAssertGreaterThan(vm.internal, 0)
    }
}
