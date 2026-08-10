enum IEEE754Binary16 {
    static func decode(_ bits: UInt16) -> Float {
        let sign = UInt32(bits & 0x8000) << 16
        let exponent = UInt32((bits >> 10) & 0x1F)
        var fraction = UInt32(bits & 0x03FF)

        let floatBits: UInt32
        switch exponent {
        case 0 where fraction == 0:
            floatBits = sign
        case 0:
            var normalizedExponent = -14
            while fraction & 0x0400 == 0 {
                fraction <<= 1
                normalizedExponent -= 1
            }
            fraction &= 0x03FF
            floatBits = sign | UInt32(normalizedExponent + 127) << 23 | fraction << 13
        case 0x1F:
            floatBits = sign | 0x7F80_0000 | fraction << 13
        default:
            floatBits = sign | (exponent + 112) << 23 | fraction << 13
        }
        return Float(bitPattern: floatBits)
    }

    static func encode(_ value: Float) -> UInt16 {
        let bits = value.bitPattern
        let sign = UInt16((bits >> 16) & 0x8000)
        let exponent = Int((bits >> 23) & 0xFF)
        let fraction = bits & 0x007F_FFFF

        if exponent == 0xFF {
            guard fraction != 0 else { return sign | 0x7C00 }
            let payload = max(UInt16(fraction >> 13), 1)
            return sign | 0x7C00 | payload
        }

        let unbiasedExponent = exponent - 127
        if unbiasedExponent > 15 {
            return sign | 0x7C00
        }
        if unbiasedExponent < -25 {
            return sign
        }
        if unbiasedExponent < -14 {
            let significand = 0x0080_0000 | fraction
            let rounded = roundedRightShift(significand, by: -unbiasedExponent - 1)
            return sign | UInt16(rounded)
        }

        var halfExponent = unbiasedExponent + 15
        var halfFraction = roundedRightShift(fraction, by: 13)
        if halfFraction == 0x0400 {
            halfExponent += 1
            halfFraction = 0
        }
        if halfExponent >= 0x1F {
            return sign | 0x7C00
        }
        return sign | UInt16(halfExponent << 10) | UInt16(halfFraction)
    }

    private static func roundedRightShift(_ value: UInt32, by shift: Int) -> UInt32 {
        let truncated = value >> shift
        let mask = (UInt32(1) << shift) - 1
        let remainder = value & mask
        let midpoint = UInt32(1) << (shift - 1)
        if remainder > midpoint || remainder == midpoint && truncated & 1 == 1 {
            return truncated + 1
        }
        return truncated
    }
}
