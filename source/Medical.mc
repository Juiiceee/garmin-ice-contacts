import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

const MEDICAL_KEYS = ["blood", "allergies", "treatment"];

class MedicalView extends WatchUi.View {
    private var _page as Number;

    function initialize(page as Number) {
        View.initialize();
        _page = page;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        clearBlack(dc);
        var x = dc.getWidth() / 2;
        var w = dc.getWidth();
        var h = dc.getHeight();
        var titles = [Rez.Strings.Blood, Rez.Strings.Allergies, Rez.Strings.Treatment];
        var value = getField(MEDICAL_KEYS[_page]);
        drawBadge(dc, w * TOP_X, h * 0.13, h * 0.07, null, Graphics.COLOR_RED, Graphics.FONT_XTINY);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * TOP_X, h * 0.27, MONO ? Graphics.FONT_XTINY : Graphics.FONT_TINY, WatchUi.loadResource(titles[_page]) as String, CENTER);
        dc.drawText(x, h * 0.80, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.EditHint) as String, CENTER);
        drawPageDots(dc, _page, MEDICAL_KEYS.size());
        new WatchUi.TextArea({
            :text => value.length() > 0 ? value : WatchUi.loadResource(Rez.Strings.NotSet) as String,
            :color => value.length() > 0 || MONO ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY,
            :font => [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY],
            :justification => CENTER,
            :locX => w * 0.08,
            :locY => h * 0.34,
            :width => w * 0.84,
            :height => h * 0.40
        }).draw(dc);
    }
}

class MedicalDelegate extends WatchUi.BehaviorDelegate {
    private var _page as Number;

    function initialize(page as Number) {
        BehaviorDelegate.initialize();
        _page = page;
    }

    function onSelect() as Boolean {
        var key = MEDICAL_KEYS[_page];
        if (key.equals("blood")) {
            var menu = new WatchUi.Menu2({:title => Rez.Strings.Blood});
            var types = ["O+", "O-", "A+", "A-", "B+", "B-", "AB+", "AB-"];
            for (var i = 0; i < types.size(); i++) {
                menu.addItem(new WatchUi.MenuItem(types[i], null, types[i], null));
            }
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.NotSet, null, "", null));
            WatchUi.pushView(menu, new BloodDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(new WatchUi.TextPicker(getField(key)), new TextFieldDelegate(key, null, null), WatchUi.SLIDE_LEFT);
        }
        return true;
    }

    function onNextPage() as Boolean {
        return show(1, WatchUi.SLIDE_UP);
    }

    function onPreviousPage() as Boolean {
        return show(-1, WatchUi.SLIDE_DOWN);
    }

    private function show(step as Number, slide as WatchUi.SlideType) as Boolean {
        var page = (_page + step + MEDICAL_KEYS.size()) % MEDICAL_KEYS.size();
        WatchUi.switchToView(new MedicalView(page), new MedicalDelegate(page), slide);
        return true;
    }
}

class BloodDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        Properties.setValue("blood", item.getId() as String);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
