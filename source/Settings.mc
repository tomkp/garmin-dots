import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! The face's one setting: the colour of the dot that runs round the ring
//! with the seconds. It's an app setting, changed from the phone
//! (resources/settings) or on the watch, from the watch face's settings,
//! with the menu below. A build copied onto the watch rather than installed
//! from the store only has the watch's.
module Settings {
    const SECONDS_COLOUR = "SecondsColour";

    //! The seconds dot's colours, by the property's value. None is white or
    //! green, which the ring's lit dots are.
    const COLOURS = [Dots.ACCENT, 0x0A84FF, 0xFACC15, 0xFF4FA8, 0xA35CFF] as Array<Number>;

    function secondsColour() as Number {
        return COLOURS[secondsChoice()];
    }

    //! The value of the property, from its place in COLOURS
    function secondsChoice() as Number {
        return choice(Properties.getValue(SECONDS_COLOUR));
    }

    function setSecondsChoice(choice as Number) as Void {
        Properties.setValue(SECONDS_COLOUR, choice);
    }

    //! A value of the property as a place in COLOURS: orange, the first, for
    //! one that isn't.
    function choice(value as PropertyValueType?) as Number {
        if (value instanceof Number && value >= 0 && value < COLOURS.size()) {
            return value;
        }
        return 0;
    }

    function colourName(choice as Number) as ResourceId {
        return [Rez.Strings.Orange, Rez.Strings.ElectricBlue, Rez.Strings.Yellow, Rez.Strings.Pink, Rez.Strings.Purple][choice];
    }
}

//! The colours, each by a dot of it, to pick the seconds dot's.
class SecondsColourMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.SecondsDot});
        for (var choice = 0; choice < Settings.COLOURS.size(); choice++) {
            var dot = new ColourDot(Settings.COLOURS[choice]);
            addItem(new WatchUi.IconMenuItem(Settings.colourName(choice), null, choice, dot, null));
        }
        setFocus(Settings.secondsChoice());
    }
}

class SecondsColourMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        Settings.setSecondsChoice(item.getId() as Number);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

//! A menu item's icon: a dot of a colour, in the middle of the room the menu
//! gives it.
class ColourDot extends WatchUi.Drawable {
    private var _colour as Number;

    function initialize(colour as Number) {
        Drawable.initialize({});
        _colour = colour;
    }

    function draw(dc as Dc) as Void {
        var size = dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight();
        dc.setAntiAlias(true);
        dc.setColor(_colour, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(dc.getWidth() / 2, dc.getHeight() / 2, size / 4);
    }
}
