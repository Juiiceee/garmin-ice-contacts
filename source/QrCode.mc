import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// QR code version 2 (25 x 25), error correction M, mask 0: up to 26 bytes
const QR_SIZE = 25;
const QR_DATA = 28;
const QR_ECC = 16;
const QR_FORMAT = 0x5412;
// Reed-Solomon generator polynomial, as powers of 2
const QR_GENERATOR = [120, 104, 107, 109, 102, 161, 76, 3, 91, 191, 147, 169, 182, 194, 225, 120];

// Built in two steps, called from separate events: the watch stops code that runs too long
class QrCode {
    // Row by row: 1 dark, 0 light
    var modules as Array<Number?>;
    private var _text as String;

    function initialize(text as String) {
        modules = new [QR_SIZE * QR_SIZE] as Array<Number?>;
        _text = text;
        drawFunctionPatterns();
    }

    function finish() as Void {
        drawData(encode(_text));
    }

    private function set(x as Number, y as Number, dark as Boolean) as Void {
        modules[y * QR_SIZE + x] = dark ? 1 : 0;
    }

    private function drawFunctionPatterns() as Void {
        for (var i = 0; i < QR_SIZE; i++) {
            set(6, i, i % 2 == 0);
            set(i, 6, i % 2 == 0);
        }
        drawFinder(3, 3);
        drawFinder(QR_SIZE - 4, 3);
        drawFinder(3, QR_SIZE - 4);
        for (var dy = -2; dy <= 2; dy++) {
            for (var dx = -2; dx <= 2; dx++) {
                set(18 + dx, 18 + dy, ring(dx, dy) != 1);
            }
        }
        for (var i = 0; i < 15; i++) {
            var dark = ((QR_FORMAT >> i) & 1) == 1;
            if (i < 8) {
                set(8, i < 6 ? i : i + 1, dark);
                set(QR_SIZE - 1 - i, 8, dark);
            } else {
                set(i == 8 ? 7 : 14 - i, 8, dark);
                set(8, QR_SIZE - 15 + i, dark);
            }
        }
        set(8, QR_SIZE - 8, true);
    }

    // Finder pattern with its light border
    private function drawFinder(cx as Number, cy as Number) as Void {
        for (var dy = -4; dy <= 4; dy++) {
            for (var dx = -4; dx <= 4; dx++) {
                var x = cx + dx;
                var y = cy + dy;
                if (x >= 0 && x < QR_SIZE && y >= 0 && y < QR_SIZE) {
                    var r = ring(dx, dy);
                    set(x, y, r != 2 && r != 4);
                }
            }
        }
    }

    private function ring(dx as Number, dy as Number) as Number {
        var ax = dx.abs();
        var ay = dy.abs();
        return ax > ay ? ax : ay;
    }

    // Data codewords followed by the Reed-Solomon ones
    private function encode(text as String) as Array<Number> {
        var bytes = text.toUtf8Array();
        var n = bytes.size();
        var words = [0x40 | (n >> 4)] as Array<Number>;
        var carry = n & 0x0F;
        for (var i = 0; i < n; i++) {
            words.add((carry << 4) | (bytes[i] >> 4));
            carry = bytes[i] & 0x0F;
        }
        words.add(carry << 4);
        var pad = 0xEC;
        while (words.size() < QR_DATA) {
            words.add(pad);
            pad = pad == 0xEC ? 0x11 : 0xEC;
        }

        // Powers of 2 in GF(256), polynomial 0x11D
        var exp = new [255] as Array<Number>;
        var log = new [256] as Array<Number>;
        var value = 1;
        for (var i = 0; i < 255; i++) {
            exp[i] = value;
            log[value] = i;
            value <<= 1;
            if (value > 255) {
                value ^= 0x11D;
            }
        }
        var rest = new [QR_ECC] as Array<Number>;
        for (var i = 0; i < QR_ECC; i++) {
            rest[i] = 0;
        }
        for (var i = 0; i < QR_DATA; i++) {
            var factor = words[i] ^ rest[0];
            rest = rest.slice(1, null);
            rest.add(0);
            if (factor != 0) {
                var power = log[factor];
                for (var j = 0; j < QR_ECC; j++) {
                    rest[j] ^= exp[(QR_GENERATOR[j] + power) % 255];
                }
            }
        }
        words.addAll(rest);
        return words;
    }

    // Zigzag from the bottom right, two columns at a time, over the free modules
    private function drawData(words as Array<Number>) as Void {
        var cells = modules;
        var size = QR_SIZE;
        var bits = words.size() * 8;
        var bit = 0;
        var up = true;
        for (var right = size - 1; right > 0; right -= 2) {
            if (right == 6) {
                right = 5;
            }
            for (var i = 0; i < size; i++) {
                var y = up ? size - 1 - i : i;
                for (var x = right; x > right - 2; x--) {
                    var cell = y * size + x;
                    if (cells[cell] == null) {
                        var value = bit < bits ? words[bit >> 3] >> (7 - (bit & 7)) : 0;
                        // Mask 0 flips the modules where x + y is even
                        cells[cell] = (value ^ x ^ y ^ 1) & 1;
                        bit++;
                    }
                }
            }
            up = !up;
        }
    }
}

class QrView extends WatchUi.View {
    private var _qr as QrCode;

    function initialize(phone as String) {
        View.initialize();
        var digits = stripPhone(phone);
        _qr = new QrCode("tel:" + (digits.length() > 22 ? digits.substring(0, 22) : digits));
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _qr.finish();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        // Leaves a white margin around the code, even in the corners of round screens
        var cell = ((w < h ? w : h) * 0.70 / (QR_SIZE + 5)).toNumber();
        var left = (w - cell * QR_SIZE) / 2;
        var top = (h - cell * QR_SIZE) / 2;
        if (MONO) {
            // Away from the round window
            left -= w / 10;
            top += h / 10;
        }
        var modules = _qr.modules;
        var size = QR_SIZE;
        for (var y = 0; y < size; y++) {
            for (var x = 0; x < size; x++) {
                if (modules[y * size + x] == 1) {
                    dc.fillRectangle(left + x * cell, top + y * cell, cell, cell);
                }
            }
        }
    }
}
