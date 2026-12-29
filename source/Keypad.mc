import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

const KEYS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "0", "<", "OK"];
const KEY_DELETE = 11;
const KEY_OK = 12;
const MAX_DIGITS = 16;

// Keeps only digits and a leading +
function stripPhone(phone as String) as String {
    var result = "";
    var chars = phone.toCharArray();
    for (var i = 0; i < chars.size(); i++) {
        var c = chars[i];
        if ((c >= '0' && c <= '9') || (c == '+' && result.length() == 0)) {
            result += c;
        }
    }
    return result;
}

// Groups French numbers in pairs: 06 12 34 56 78 or +33 6 12 34 56 78
function formatPhone(digits as String) as String {
    var start = 0;
    var result = "";
    if (digits.find("+33") == 0) {
        if (digits.length() < 5) {
            return digits;
        }
        result = "+33 " + digits.substring(3, 4) + " ";
        start = 4;
    } else if (digits.find("0") != 0 || digits.find("00") == 0) {
        return digits;
    }
    for (var i = start; i < digits.length(); i += 2) {
        if (i > start) {
            result += " ";
        }
        result += digits.substring(i, i + 2 < digits.length() ? i + 2 : digits.length());
    }
    return result;
}

class KeypadView extends WatchUi.View {
    var digits as String;
    // Key highlighted with the buttons, -1 until they are used
    private var _focus as Number = -1;
    private var _w as Number = 1;
    private var _h as Number = 1;

    function initialize(phone as String) {
        View.initialize();
        digits = stripPhone(phone);
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _w = dc.getWidth();
        _h = dc.getHeight();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        clearBlack(dc);
        smooth(dc);
        var text = formatPhone(digits);
        if (MONO && text.length() > 9) {
            // Two lines, left of the round window
            dc.drawText(_w * TOP_X, _h * 0.13, Graphics.FONT_XTINY, text.substring(0, 9), CENTER);
            dc.drawText(_w * TOP_X, _h * 0.26, Graphics.FONT_XTINY, text.substring(9, text.length()), CENTER);
        } else {
            dc.drawText(_w * TOP_X, _h * (MONO ? 0.2 : 0.12), fitFont(dc, text, MONO ? 0.5 : 0.62), text, CENTER);
        }
        for (var i = 0; i < KEYS.size(); i++) {
            var box = keyBox(i);
            var color = i == KEY_OK ? 0x00AA55 : 0x555555;
            var textColor = Graphics.COLOR_WHITE;
            if (i == _focus) {
                color = 0x0055AA;
            }
            if (MONO) {
                color = i == _focus ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
                textColor = i == _focus ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(box[0] + 2, box[1] + 2, box[2] - 4, box[3] - 4, _h * 0.03);
            dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
            var x = box[0] + box[2] / 2;
            var y = box[1] + box[3] / 2;
            if (i == KEY_DELETE) {
                var s = _h * 0.03;
                dc.fillPolygon([[x - 2 * s, y], [x - s, y - s], [x + 1.5 * s, y - s], [x + 1.5 * s, y + s], [x - s, y + s]]);
            } else {
                dc.drawText(x, y, Graphics.FONT_SMALL, KEYS[i], CENTER);
            }
        }
    }

    // [x, y, width, height]: a 3 x 4 grid, with OK below it
    private function keyBox(key as Number) as Array<Numeric> {
        if (MONO) {
            // Below the round window
            return key == KEY_OK ? [_w * 0.3, _h * 0.85, _w * 0.4, _h * 0.13]
                : [_w * (0.125 + 0.25 * (key % 3)), _h * (0.36 + 0.12 * (key / 3)), _w * 0.25, _h * 0.12];
        }
        if (key == KEY_OK) {
            return [_w * 0.29, _h * 0.81, _w * 0.42, _h * 0.14];
        }
        return [_w * (0.125 + 0.25 * (key % 3)), _h * (0.21 + 0.15 * (key / 3)), _w * 0.25, _h * 0.15];
    }

    function keyAt(x as Number, y as Number) as Number {
        for (var i = 0; i < KEYS.size(); i++) {
            var box = keyBox(i);
            if (x >= box[0] && x < box[0] + box[2] && y >= box[1] && y < box[1] + box[3]) {
                return i;
            }
        }
        return -1;
    }

    function moveFocus(step as Number) as Void {
        if (_focus < 0) {
            _focus = step > 0 ? 0 : KEY_OK;
        } else {
            _focus = (_focus + step + KEYS.size()) % KEYS.size();
        }
        WatchUi.requestUpdate();
    }

    function focusedKey() as Number {
        return _focus < 0 ? KEY_OK : _focus;
    }

    function press(key as Number) as Void {
        if (key == KEY_DELETE) {
            if (digits.length() > 0) {
                digits = digits.substring(0, digits.length() - 1) as String;
            }
        } else if (digits.length() < MAX_DIGITS) {
            digits = stripPhone(digits + KEYS[key]);
        }
        WatchUi.requestUpdate();
    }
}

class KeypadDelegate extends WatchUi.InputDelegate {
    private var _view as KeypadView;
    private var _key as String;
    private var _item as WatchUi.MenuItem;
    private var _list as MainMenu;

    function initialize(view as KeypadView, key as String, item as WatchUi.MenuItem, list as MainMenu) {
        InputDelegate.initialize();
        _view = view;
        _key = key;
        _item = item;
        _list = list;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var xy = event.getCoordinates();
        var key = _view.keyAt(xy[0], xy[1]);
        if (key >= 0) {
            press(key);
        }
        return true;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var key = event.getKey();
        if (key == WatchUi.KEY_DOWN) {
            _view.moveFocus(1);
        } else if (key == WatchUi.KEY_UP) {
            _view.moveFocus(-1);
        } else if (key == WatchUi.KEY_ENTER) {
            press(_view.focusedKey());
        } else {
            return false; // BACK leaves without saving
        }
        return true;
    }

    private function press(key as Number) as Void {
        if (key != KEY_OK) {
            _view.press(key);
        } else if (_view.digits.length() > 0) {
            var phone = formatPhone(_view.digits);
            Properties.setValue(_key, phone);
            _item.setSubLabel(phone);
            _list.refresh();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
