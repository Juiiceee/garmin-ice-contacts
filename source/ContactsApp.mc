import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

const MAX_CONTACTS = 5;

function getField(field as String, slot as Number) as String {
    var value = Properties.getValue(field + slot);
    return value == null ? "" : value.toString();
}

class ContactsApp extends Application.AppBase {
    private var _list as ContactList?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var list = new ContactList();
        _list = list;
        return [list, new ContactListDelegate(list)];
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

// Item ids are slot numbers (1 to MAX_CONTACTS). A slot without a phone number is free.
class ContactList extends WatchUi.Menu2 {
    private var _count as Number = 0;

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        refresh();
    }

    function refresh() as Void {
        while (_count > 0) {
            _count--;
            deleteItem(_count);
        }
        var freeSlot = 0;
        for (var slot = 1; slot <= MAX_CONTACTS; slot++) {
            var name = getField("name", slot);
            var phone = getField("phone", slot);
            if (phone.length() > 0) {
                addItem(new WatchUi.MenuItem(name.length() > 0 ? name : phone, phone, slot, null));
                _count++;
            } else if (freeSlot == 0) {
                freeSlot = slot;
            }
        }
        if (freeSlot > 0) {
            addItem(new WatchUi.MenuItem(Rez.Strings.Add, null, freeSlot, null));
            _count++;
        }
    }
}

class ContactListDelegate extends WatchUi.Menu2InputDelegate {
    private var _list as ContactList;

    function initialize(list as ContactList) {
        Menu2InputDelegate.initialize();
        _list = list;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var slot = item.getId() as Number;
        if (getField("phone", slot).length() > 0) {
            WatchUi.pushView(new ContactView(slot), new ContactDelegate(slot, _list), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(new EditMenu(slot), new EditDelegate(slot, _list), WatchUi.SLIDE_LEFT);
        }
    }
}

class ContactView extends WatchUi.View {
    private var _slot as Number;

    function initialize(slot as Number) {
        View.initialize();
        _slot = slot;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var name = getField("name", _slot);
        var phone = getField("phone", _slot);
        var hint = WatchUi.loadResource(Rez.Strings.EditHint) as String;
        var x = dc.getWidth() / 2;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        // Round screens are narrower near the top, hence the smaller width for the name
        dc.drawText(x, dc.getHeight() * 0.28, fitFont(dc, name, 0.70), name, center);
        dc.drawText(x, dc.getHeight() * 0.52, fitFont(dc, phone, 0.92), phone, center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, dc.getHeight() * 0.80, Graphics.FONT_XTINY, hint, center);
    }

    // Largest font that fits in the given share of the screen width
    private function fitFont(dc as Graphics.Dc, text as String, share as Float) as Graphics.FontDefinition {
        var fonts = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY] as Array<Graphics.FontDefinition>;
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(text, fonts[i]) <= dc.getWidth() * share) {
                return fonts[i];
            }
        }
        return Graphics.FONT_XTINY;
    }
}

class ContactDelegate extends WatchUi.BehaviorDelegate {
    private var _slot as Number;
    private var _list as ContactList;

    function initialize(slot as Number, list as ContactList) {
        BehaviorDelegate.initialize();
        _slot = slot;
        _list = list;
    }

    // START button or tap. The edit menu replaces this screen, so back returns to the list.
    function onSelect() as Boolean {
        WatchUi.switchToView(new EditMenu(_slot), new EditDelegate(_slot, _list), WatchUi.SLIDE_LEFT);
        return true;
    }
}

class EditMenu extends WatchUi.Menu2 {
    function initialize(slot as Number) {
        Menu2.initialize({:title => Rez.Strings.Edit});
        addItem(new WatchUi.MenuItem(Rez.Strings.Name, getField("name", slot), "name", null));
        addItem(new WatchUi.MenuItem(Rez.Strings.Phone, getField("phone", slot), "phone", null));
        if (getField("phone", slot).length() > 0) {
            addItem(new WatchUi.MenuItem(Rez.Strings.Delete, null, "delete", null));
        }
    }
}

class EditDelegate extends WatchUi.Menu2InputDelegate {
    private var _slot as Number;
    private var _list as ContactList;

    function initialize(slot as Number, list as ContactList) {
        Menu2InputDelegate.initialize();
        _slot = slot;
        _list = list;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var field = item.getId() as String;
        if (field.equals("delete")) {
            var menu = new WatchUi.Menu2({:title => Rez.Strings.DeleteConfirm});
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.No, null, false, null));
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.Yes, null, true, null));
            WatchUi.pushView(menu, new DeleteDelegate(_slot, _list), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(new WatchUi.TextPicker(getField(field, _slot)),
                new FieldDelegate(field, _slot, item, _list), WatchUi.SLIDE_LEFT);
        }
    }
}

class FieldDelegate extends WatchUi.TextPickerDelegate {
    private var _field as String;
    private var _slot as Number;
    private var _item as WatchUi.MenuItem;
    private var _list as ContactList;

    function initialize(field as String, slot as Number, item as WatchUi.MenuItem, list as ContactList) {
        TextPickerDelegate.initialize();
        _field = field;
        _slot = slot;
        _item = item;
        _list = list;
    }

    function onTextEntered(text as String, changed as Boolean) as Boolean {
        Properties.setValue(_field + _slot, text);
        _item.setSubLabel(text);
        _list.refresh();
        return true;
    }
}

class DeleteDelegate extends WatchUi.Menu2InputDelegate {
    private var _slot as Number;
    private var _list as ContactList;

    function initialize(slot as Number, list as ContactList) {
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
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
