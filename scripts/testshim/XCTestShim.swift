// Minimal XCTest stand-in for machines with only the Command Line Tools (no XCTest).
// scripts/run-core-tests.sh compiles AirCursorCore and its tests with this and runs every test method.
import Foundation

class XCTestCase {
    required init() {}
    func setUp() {}
    func tearDown() {}
}
nonisolated(unsafe) var shimFailures: [String] = []
func shimFail(_ message: String, _ file: StaticString, _ line: UInt) { shimFailures.append("\(file):\(line): \(message)") }
func XCTAssert(_ e: @autoclosure () throws -> Bool, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    if (try? e()) != true { shimFail("XCTAssert failed \(m())", file, line) }
}
func XCTAssertTrue(_ e: @autoclosure () throws -> Bool, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    if (try? e()) != true { shimFail("XCTAssertTrue failed \(m())", file, line) }
}
func XCTAssertFalse(_ e: @autoclosure () throws -> Bool, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    if (try? e()) != false { shimFail("XCTAssertFalse failed \(m())", file, line) }
}
func XCTAssertNil<T>(_ e: @autoclosure () throws -> T?, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    if let v = try? e() { shimFail("XCTAssertNil failed: \(v) \(m())", file, line) }
}
func XCTAssertNotNil<T>(_ e: @autoclosure () throws -> T?, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    if (try? e()) == nil { shimFail("XCTAssertNotNil failed \(m())", file, line) }
}
func XCTAssertEqual<T: Equatable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if x != y { shimFail("XCTAssertEqual failed: \(x) != \(y) \(m())", file, line) } }
    catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertNotEqual<T: Equatable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if x == y { shimFail("XCTAssertNotEqual failed: \(x) \(m())", file, line) } }
    catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertEqual<T: FloatingPoint>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, accuracy: T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if abs(x - y) > accuracy { shimFail("XCTAssertEqual failed: \(x) != \(y) ± \(accuracy) \(m())", file, line) } }
    catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertGreaterThan<T: Comparable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if !(x > y) { shimFail("XCTAssertGreaterThan failed: \(x) <= \(y) \(m())", file, line) } } catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertGreaterThanOrEqual<T: Comparable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if !(x >= y) { shimFail("XCTAssertGreaterThanOrEqual failed: \(x) < \(y) \(m())", file, line) } } catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertLessThan<T: Comparable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if !(x < y) { shimFail("XCTAssertLessThan failed: \(x) >= \(y) \(m())", file, line) } } catch { shimFail("threw \(error)", file, line) }
}
func XCTAssertLessThanOrEqual<T: Comparable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {
    do { let x = try a(), y = try b(); if !(x <= y) { shimFail("XCTAssertLessThanOrEqual failed: \(x) > \(y) \(m())", file, line) } } catch { shimFail("threw \(error)", file, line) }
}
func XCTFail(_ m: String = "", file: StaticString = #filePath, line: UInt = #line) { shimFail("XCTFail \(m)", file, line) }
func XCTUnwrap<T>(_ e: @autoclosure () throws -> T?, _ m: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) throws -> T {
    guard let v = try e() else { shimFail("XCTUnwrap nil \(m())", file, line); throw NSError(domain: "XCTUnwrap", code: 1) }
    return v
}

func shimRun(_ name: String, _ body: () throws -> Void) -> Bool {
    let before = shimFailures.count
    do { try body() } catch { shimFailures.append("\(name) threw \(error)") }
    if shimFailures.count > before { print("✗ \(name)"); return false }
    return true
}
