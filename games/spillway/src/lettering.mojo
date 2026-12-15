"""Seven-row masks adapted from Floodline for the shaded slant renderer."""


def glyph(code: Int) -> Int:
    match code:
        case 48:
            return 0x0E11131519110E  # 0
        case 49:
            return 0x040C040404040E  # 1
        case 50:
            return 0x1E01010E10101F  # 2
        case 51:
            return 0x1E01010E01011E  # 3
        case 52:
            return 0x02060A121F0202  # 4
        case 53:
            return 0x1F10101E01011E  # 5
        case 54:
            return 0x0E10101E11110E  # 6
        case 55:
            return 0x1F010204080808  # 7
        case 56:
            return 0x0E11110E11110E  # 8
        case 57:
            return 0x0E11110F01010E  # 9
        case 65:
            return 0x0E11111F111111  # A
        case 66:
            return 0x1E11111E11111E  # B
        case 67:
            return 0x0F10101010100F  # C
        case 68:
            return 0x1E11111111111E  # D
        case 69:
            return 0x1F10101E10101F  # E
        case 70:
            return 0x1F10101E101010  # F
        case 71:
            return 0x0F10101711110F  # G
        case 72:
            return 0x1111111F111111  # H
        case 73:
            return 0x1F04040404041F  # I
        case 74:
            return 0x0702020212120C  # J
        case 75:
            return 0x11121418141211  # K
        case 76:
            return 0x1010101010101F  # L
        case 77:
            return 0x111B1515111111  # M
        case 78:
            return 0x11191915131311  # N
        case 79:
            return 0x0E11111111110E  # O
        case 80:
            return 0x1E11111E101010  # P
        case 81:
            return 0x0E11111115120D  # Q
        case 82:
            return 0x1E11111E141211  # R
        case 83:
            return 0x0F10100E01011E  # S
        case 84:
            return 0x1F040404040404  # T
        case 85:
            return 0x1111111111110E  # U
        case 86:
            return 0x111111110A0A04  # V
        case 87:
            return 0x11111115151B11  # W
        case 88:
            return 0x11110A040A1111  # X
        case 89:
            return 0x11110A04040404  # Y
        case 90:
            return 0x1F01020408101F  # Z
        case 58:
            return 0x00040400040400  # :
        case 46:
            return 0x00000000000606  # .
        case 47:
            return 0x01010204081010  # /
        case 45:
            return 0x0000001F000000  # -
        case 43:
            return 0x0004041F040400  # +
        case 33:
            return 0x04040404040004  # !
        case 60:
            return 0x01020408040201  # <
        case 62:
            return 0x10080402040810  # >
        case _:
            return 0
