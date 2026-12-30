import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Row in the watch's glance list. Shows no contact data, as anyone can see it
(:glance)
class ContactsGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        new WatchUi.TextArea({
            :text => WatchUi.loadResource(Rez.Strings.Glance) as String,
            :color => Graphics.COLOR_WHITE,
            :font => [Graphics.FONT_GLANCE, Graphics.FONT_XTINY],
            :justification => Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER,
            :locX => 0,
            :locY => 0,
            :width => dc.getWidth(),
            :height => dc.getHeight()
        }).draw(dc);
    }
}
