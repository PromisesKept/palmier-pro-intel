import Testing
@testable import PalmierPro

@Suite("IEEE754Binary16")
struct IEEE754Binary16Tests {
    @Test(arguments: [
        (UInt16(0x0000), Float(0)),
        (UInt16(0x8000), -Float(0)),
        (UInt16(0x0001), Float(0x1p-24)),
        (UInt16(0x0400), Float(0x1p-14)),
        (UInt16(0x3C00), Float(1)),
        (UInt16(0xC000), Float(-2)),
        (UInt16(0x7BFF), Float(65_504)),
    ])
    func decodesFiniteValues(bits: UInt16, expected: Float) {
        #expect(IEEE754Binary16.decode(bits).bitPattern == expected.bitPattern)
    }

    @Test(arguments: [
        (Float(0), UInt16(0x0000)),
        (-Float(0), UInt16(0x8000)),
        (Float(0x1p-24), UInt16(0x0001)),
        (Float(0x1p-14), UInt16(0x0400)),
        (Float(1), UInt16(0x3C00)),
        (Float(-2), UInt16(0xC000)),
        (Float(65_504), UInt16(0x7BFF)),
    ])
    func encodesFiniteValues(value: Float, expected: UInt16) {
        #expect(IEEE754Binary16.encode(value) == expected)
    }

    @Test func handlesNonFiniteValues() {
        #expect(IEEE754Binary16.encode(.infinity) == 0x7C00)
        #expect(IEEE754Binary16.encode(-.infinity) == 0xFC00)
        #expect(IEEE754Binary16.decode(0x7C00) == .infinity)
        #expect(IEEE754Binary16.decode(0xFC00) == -.infinity)
        #expect(IEEE754Binary16.decode(IEEE754Binary16.encode(.nan)).isNaN)
    }

    @Test func roundsTiesToEven() {
        #expect(IEEE754Binary16.encode(1.00048828125) == 0x3C00)
        #expect(IEEE754Binary16.encode(1.00146484375) == 0x3C02)
        #expect(IEEE754Binary16.encode(Float(0x1p-25)) == 0x0000)
    }
}
