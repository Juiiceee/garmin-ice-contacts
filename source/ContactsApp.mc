import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

const MAX_CONTACTS = 5;

function getField(key as String) as String {
    var value = Properties.getValue(key);
    return value == null ? "" : value.toString();
}

// Slots (1 to MAX_CONTACTS) that hold a phone number
function usedSlots() as Array<Number> {
    var slots = [] as Array<Number>;
    for (var slot = 1; slot <= MAX_CONTACTS; slot++) {
        if (getField("phone" + slot).length() > 0) {
            slots.add(slot);
        }
    }
    return slots;
}

class ContactsApp extends Application.AppBase {
    private var _list as MainMenu?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var list = new MainMenu();
        _list = list;
        return [list, new MainMenuDelegate(list)];
    }

    (:glance)
    function getGlanceView() {
        return [new ContactsGlance()];
    }

    // Contacts edited on the phone while the app is open
    function onSettingsChanged() as Void {
        var list = _list;
        if (list != null) {
            list.refresh();
        }
        WatchUi.requestUpdate();
    }
}

// Contact items use their slot number as id, the others a symbol
class MainMenu extends WatchUi.CustomMenu {
    private var _count as Number = 0;

    function initialize() {
        var h = System.getDeviceSettings().screenHeight;
        CustomMenu.initialize((h * 0.23).toNumber(), Graphics.COLOR_BLACK, {
            :title => new MenuTitle(WatchUi.loadResource(MONO ? Rez.Strings.ShortName : Rez.Strings.AppName) as String),
            :titleItemHeight => (h * (MONO ? 0.35 : 0.27)).toNumber()
        });
        refresh();
    }

    function refresh() as Void {
        while (_count > 0) {
            _count--;
            deleteItem(_count);
        }
        var slots = usedSlots();
        for (var i = 0; i < slots.size(); i++) {
            var slot = slots[i];
            var name = getField("name" + slot);
            add(slot, name, getField("phone" + slot), initial(name), slotColor(slot));
        }
        if (slots.size() < MAX_CONTACTS) {
            add(:addContact, WatchUi.loadResource(Rez.Strings.Add) as String, "", "+", 0x00AA55);
        }
        add(:medical, WatchUi.loadResource(Rez.Strings.Medical) as String, "", null, Graphics.COLOR_RED);
        add(:sos, WatchUi.loadResource(Rez.Strings.Sos) as String, "", "!", Graphics.COLOR_RED);
    }

    private function add(id, label as String, phone as String, letter as String?, color as Number) as Void {
        addItem(new MainMenuItem(id, label, phone, letter, color));
        _count++;
    }
}

class MenuTitle extends WatchUi.Drawable {
    private var _text as String;

    function initialize(text as String) {
        Drawable.initialize({});
        _text = text;
    }

    function draw(dc as Graphics.Dc) as Void {
        clearBlack(dc);
        dc.drawText(dc.getWidth() * TOP_X, dc.getHeight() * 0.6, MONO ? Graphics.FONT_XTINY : Graphics.FONT_TINY, _text, CENTER);
    }
}

// Badge, name and full phone number (a standard icon item cuts the number)
class MainMenuItem extends WatchUi.CustomMenuItem {
    private var _label as String;
    private var _phone as String;
    private var _letter as String?;
    private var _color as Number;

    function initialize(id, label as String, phone as String, letter as String?, color as Number) {
        CustomMenuItem.initialize(id, {});
        _label = label;
        _phone = phone;
        _letter = letter;
        _color = color;
    }

    function draw(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_WHITE, isFocused() && !MONO ? 0x333333 : Graphics.COLOR_BLACK);
        dc.clear();
        if (MONO && isFocused()) {
            dc.drawRectangle(0, 0, w, h);
        }
        drawBadge(dc, w * 0.17, h / 2, w * 0.07, _letter, _color, Graphics.FONT_XTINY);
        var left = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        if (_phone.length() == 0) {
            dc.drawText(w * 0.27, h / 2, fitFont(dc, _label, 0.62), _label, left);
        } else if (_label.length() == 0) {
            dc.drawText(w * 0.27, h / 2, fitFont(dc, _phone, 0.62), _phone, left);
        } else {
            dc.drawText(w * 0.27, h * 0.29, dc.getTextWidthInPixels(_label, Graphics.FONT_TINY) <= w * 0.62 ? Graphics.FONT_TINY : Graphics.FONT_XTINY, _label, left);
            dc.drawText(w * 0.27, h * 0.71, dc.getTextWidthInPixels(_phone, Graphics.FONT_TINY) <= w * 0.62 ? Graphics.FONT_TINY : Graphics.FONT_XTINY, _phone, left);
        }
    }
}

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _list as MainMenu;

    function initialize(list as MainMenu) {
        Menu2InputDelegate.initialize();
        _list = list;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :medical) {
            WatchUi.pushView(new MedicalView(0), new MedicalDelegate(0), WatchUi.SLIDE_LEFT);
        } else if (id == :sos) {
            WatchUi.pushView(buildSosMenu(), new WatchUi.Menu2InputDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id == :addContact) {
            var slot = 1;
            while (getField("phone" + slot).length() > 0) {
                slot++;
            }
            WatchUi.pushView(new OptionsMenu(slot), new OptionsDelegate(slot, _list), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(new ContactView(id as Number), new ContactDelegate(id as Number, _list), WatchUi.SLIDE_LEFT);
        }
    }
}

// 112 works across the EU; the other numbers are French, so only shown on watches in French
function buildSosMenu() as WatchUi.Menu2 {
    var menu = new WatchUi.Menu2({:title => Rez.Strings.Sos});
    menu.addItem(new WatchUi.MenuItem("112", Rez.Strings.Sos112, null, null));
    if (System.getDeviceSettings().systemLanguage == System.LANGUAGE_FRE) {
        menu.addItem(new WatchUi.MenuItem("15", Rez.Strings.Sos15, null, null));
        menu.addItem(new WatchUi.MenuItem("17", Rez.Strings.Sos17, null, null));
        menu.addItem(new WatchUi.MenuItem("18", Rez.Strings.Sos18, null, null));
        menu.addItem(new WatchUi.MenuItem("114", Rez.Strings.Sos114, null, null));
    }
    return menu;
}
