import Toybox.Lang;
import Toybox.Test;

(:test)
function aGlyphIsFiveColumnsAndAGap(logger as Logger) as Boolean {
    // From the first dot to the last: five columns, a gap, five more
    Test.assertEqual(Dots.width("88", Dots.M), 10 * 6);
    Test.assertEqual(Dots.width("", Dots.M), 0);
    return true;
}

(:test)
function aColonTakesOnlyItsLitColumn(logger as Logger) as Boolean {
    // 8, gap, colon, gap, 8, gap, 8: 19 columns, 18 pitches across
    Test.assertEqual(Dots.width("8:88", Dots.XL), 18 * 12);
    return true;
}

(:test)
function aSpaceIsThreeColumns(logger as Logger) as Boolean {
    // A, gap, space, gap, B: 15 columns
    Test.assertEqual(Dots.width("A B", Dots.S), 14 * 4);
    return true;
}

(:test)
function anUnknownCharacterIsAQuestionMark(logger as Logger) as Boolean {
    Test.assertEqual(Dots.width("é", Dots.S), Dots.width("??", Dots.S));
    return true;
}

//! The always-on face moves down half a dot on odd minutes and back on even
//! ones (DotFaceView.drawAlwaysOn), and the screen goes off if a pixel stays
//! lit for more than three minutes. So no dot may light a pixel it lit the
//! minute before.
(:test)
function alwaysOnDotsLeaveTheirPixelsEveryMinute(logger as Logger) as Boolean {
    var shift = ALWAYS_ON_SHIFT;
    // A circle lights the pixels it touches: those whose centres are within
    // its radius and half a pixel's diagonal of its own.
    var reach = Dots.RADIUS[Dots.XL_THIN] + 0.71;
    Test.assert(2 * reach < shift);
    // The date's dots are 2px squares, two rows of pixels lit in every four:
    // the shift has to land them in the other two.
    Test.assertEqual(Dots.RADIUS[Dots.S_THIN], 0.0);
    Test.assertEqual(shift % Dots.PITCH[Dots.S_THIN], 2);
    return true;
}
