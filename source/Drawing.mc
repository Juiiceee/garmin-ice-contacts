import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

// True on black and white screens (Instinct), which also have a small round window at the top right
(:color) const MONO = false;
(:mono) const MONO = true;

// Center of the texts at the top of the screen, as a share of its width
(:color) const TOP_X = 0.5;
(:mono) const TOP_X = 0.36;

// Colors that exist on 64-color screens too
function slotColor(slot as Number) as Number {
    return [0x0055AA, 0xAA00AA, 0x00AA55, 0xFF5500, 0x5500AA][slot - 1];
}

function initial(name as String) as String {
    return name.length() > 0 ? (name.substring(0, 1) as String).toUpper() : "?";
}

// Largest font that fits in the given share of the screen width
function fitFont(dc as Graphics.Dc, text as String, share as Float) as Graphics.FontDefinition {
    var fonts = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY] as Array<Graphics.FontDefinition>;
    for (var i = 0; i < fonts.size(); i++) {
        if (dc.getTextWidthInPixels(text, fonts[i]) <= dc.getWidth() * share) {
            return fonts[i];
        }
    }
    return Graphics.FONT_XTINY;
}

// Colored disc with a letter, or a medical cross when the letter is null
function drawBadge(dc as Graphics.Dc, x as Numeric, y as Numeric, radius as Numeric, letter as String?,
        color as Number, font as Graphics.FontDefinition) as Void {
    smooth(dc);
    dc.setColor(MONO ? Graphics.COLOR_WHITE : color, Graphics.COLOR_TRANSPARENT);
    dc.fillCircle(x, y, radius);
    dc.setColor(MONO ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    if (letter != null) {
        dc.drawText(x, y, font, letter, CENTER);
    } else {
        var arm = radius * 0.6;
        var thick = radius * 0.4;
        dc.fillRectangle(x - arm, y - thick / 2, arm * 2, thick);
        dc.fillRectangle(x - thick / 2, y - arm, thick, arm * 2);
    }
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
}

function drawPageDots(dc as Graphics.Dc, page as Number, count as Number) as Void {
    if (count < 2) {
        return;
    }
    var gap = dc.getWidth() * 0.05;
    var x = dc.getWidth() / 2 - gap * (count - 1) / 2;
    for (var i = 0; i < count; i++) {
        dc.setColor(i == page || MONO ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        var radius = dc.getWidth() * 0.012 + 1;
        dc.fillCircle(x + i * gap, dc.getHeight() * 0.92, MONO && i != page ? 1 : radius);
    }
}

// Some black and white watches have no anti-aliasing
function smooth(dc as Graphics.Dc) as Void {
    if (dc has :setAntiAlias) {
        dc.setAntiAlias(true);
    }
}

function clearBlack(dc as Graphics.Dc) as Void {
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
    dc.clear();
}
