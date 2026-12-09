import Toybox.Lang;
import Toybox.Test;

(:test)
function eachColourIsItsOwnChoice(logger as Logger) as Boolean {
    for (var choice = 0; choice < Settings.COLOURS.size(); choice++) {
        Test.assertEqual(Settings.choice(choice), choice);
    }
    return true;
}

//! A value that isn't a colour's, from an older or newer build, is orange.
(:test)
function anUnknownChoiceIsOrange(logger as Logger) as Boolean {
    Test.assertEqual(Settings.choice(-1), 0);
    Test.assertEqual(Settings.choice(Settings.COLOURS.size()), 0);
    Test.assertEqual(Settings.choice(null), 0);
    Test.assertEqual(Settings.choice("1"), 0);
    Test.assertEqual(Settings.COLOURS[0], Dots.ACCENT);
    return true;
}

//! The ring's lit dots are white, or green with the step goal reached: a
//! seconds dot in either would be lost among them.
(:test)
function noColourIsTheRings(logger as Logger) as Boolean {
    Test.assertEqual(Settings.COLOURS.indexOf(Dots.WHITE), -1);
    Test.assertEqual(Settings.COLOURS.indexOf(Dots.GREEN), -1);
    Test.assertEqual(Settings.COLOURS.indexOf(Dots.DIM), -1);
    return true;
}

(:test)
function theSettingIsSavedAndReadBack(logger as Logger) as Boolean {
    var before = Settings.secondsChoice();
    Settings.setSecondsChoice(1);
    Test.assertEqual(Settings.secondsColour(), Settings.COLOURS[1]);
    Settings.setSecondsChoice(before);
    return true;
}
