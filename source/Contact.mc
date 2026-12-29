import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class ContactView extends WatchUi.View {
    private var _slot as Number;

    function initialize(slot as Number) {
        View.initialize();
        _slot = slot;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        clearBlack(dc);
        var name = getField("name" + _slot);
        var phone = getField("phone" + _slot);
        var x = dc.getWidth() / 2;
        var h = dc.getHeight();
        drawBadge(dc, x, h * 0.19, h * 0.11, initial(name), slotColor(_slot), Graphics.FONT_MEDIUM);
        dc.drawText(x, h * 0.39, fitFont(dc, name, 0.80), name, CENTER);
        dc.drawText(x, h * 0.57, fitFont(dc, phone, 0.94), phone, CENTER);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 0.78, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.OptionsHint) as String, CENTER);
        var slots = usedSlots();
        drawPageDots(dc, slots.indexOf(_slot), slots.size());
    }
}

class ContactDelegate extends WatchUi.BehaviorDelegate {
    private var _slot as Number;
    private var _list as MainMenu;

    function initialize(slot as Number, list as MainMenu) {
        BehaviorDelegate.initialize();
        _slot = slot;
        _list = list;
    }

    // START button or tap
    function onSelect() as Boolean {
        WatchUi.pushView(new OptionsMenu(_slot), new OptionsDelegate(_slot, _list), WatchUi.SLIDE_LEFT);
        return true;
    }

    // DOWN button or swipe up
    function onNextPage() as Boolean {
        return show(1, WatchUi.SLIDE_UP);
    }

    // UP button or swipe down
    function onPreviousPage() as Boolean {
        return show(-1, WatchUi.SLIDE_DOWN);
    }

    private function show(step as Number, slide as WatchUi.SlideType) as Boolean {
        var slots = usedSlots();
        if (slots.size() > 1) {
            var slot = slots[(slots.indexOf(_slot) + step + slots.size()) % slots.size()];
            WatchUi.switchToView(new ContactView(slot), new ContactDelegate(slot, _list), slide);
        }
        return true;
    }
}

// Also used to add a contact: QR code and delete need an existing number
class OptionsMenu extends WatchUi.Menu2 {
    function initialize(slot as Number) {
        Menu2.initialize({:title => Rez.Strings.Options});
        var phone = getField("phone" + slot);
        if (phone.length() > 0) {
            addItem(new WatchUi.MenuItem(Rez.Strings.QrCode, Rez.Strings.QrHint, :qr, null));
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.Name, getField("name" + slot), :name, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.Phone, phone, :phone, null));
        if (phone.length() > 0) {
            addItem(new WatchUi.MenuItem(Rez.Strings.Delete, null, :delete, null));
        }
    }
}

class OptionsDelegate extends WatchUi.Menu2InputDelegate {
    private var _slot as Number;
    private var _list as MainMenu;

    function initialize(slot as Number, list as MainMenu) {
        Menu2InputDelegate.initialize();
        _slot = slot;
        _list = list;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :qr) {
            WatchUi.pushView(new QrView(getField("phone" + _slot)), new WatchUi.BehaviorDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id == :name) {
            WatchUi.pushView(new WatchUi.TextPicker(getField("name" + _slot)),
                new TextFieldDelegate("name" + _slot, item, _list), WatchUi.SLIDE_LEFT);
        } else if (id == :phone) {
            var keypad = new KeypadView(getField("phone" + _slot));
            WatchUi.pushView(keypad, new KeypadDelegate(keypad, "phone" + _slot, item, _list), WatchUi.SLIDE_LEFT);
        } else {
            var menu = new WatchUi.Menu2({:title => Rez.Strings.DeleteConfirm});
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.No, null, false, null));
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.Yes, null, true, null));
            WatchUi.pushView(menu, new DeleteDelegate(_slot, _list), WatchUi.SLIDE_LEFT);
        }
    }
}

// Saves the text; item and list are the menus to update, if any
class TextFieldDelegate extends WatchUi.TextPickerDelegate {
    private var _key as String;
    private var _item as WatchUi.MenuItem?;
    private var _list as MainMenu?;

    function initialize(key as String, item as WatchUi.MenuItem?, list as MainMenu?) {
        TextPickerDelegate.initialize();
        _key = key;
        _item = item;
        _list = list;
    }

    function onTextEntered(text as String, changed as Boolean) as Boolean {
        Properties.setValue(_key, text);
        var item = _item;
        if (item != null) {
            item.setSubLabel(text);
        }
        var list = _list;
        if (list != null) {
            list.refresh();
        }
        return true;
    }
}

class DeleteDelegate extends WatchUi.Menu2InputDelegate {
    private var _slot as Number;
    private var _list as MainMenu;

    function initialize(slot as Number, list as MainMenu) {
        Menu2InputDelegate.initialize();
        _slot = slot;
        _list = list;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        if (item.getId() as Boolean) {
            Properties.setValue("name" + _slot, "");
            Properties.setValue("phone" + _slot, "");
            _list.refresh();
            // Close the options menu and the contact page
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
