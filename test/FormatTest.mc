import Toybox.Lang;
import Toybox.Test;

(:test)
function timeHasALeadingZeroOnA24HourWatch(logger as Logger) as Boolean {
    Test.assertEqual(Format.time(0, 0, true), "00:00");
    Test.assertEqual(Format.time(8, 5, true), "08:05");
    Test.assertEqual(Format.time(23, 59, true), "23:59");
    return true;
}

(:test)
function timeRunsFrom12To11OnA12HourWatch(logger as Logger) as Boolean {
    Test.assertEqual(Format.time(0, 7, false), "12:07");
    Test.assertEqual(Format.time(9, 41, false), "9:41");
    Test.assertEqual(Format.time(12, 0, false), "12:00");
    Test.assertEqual(Format.time(13, 30, false), "1:30");
    return true;
}

(:test)
function dateIsTheDayTheDateAndTheMonth(logger as Logger) as Boolean {
    Test.assertEqual(Format.date(7, 3, 10), "SAT 03 OCT");
    Test.assertEqual(Format.date(1, 28, 12), "SUN 28 DEC");
    Test.assertEqual(Format.date(2, 1, 1), "MON 01 JAN");
    return true;
}

(:test)
function aMissingReadingIsDashes(logger as Logger) as Boolean {
    Test.assertEqual(Format.reading(54), "54");
    Test.assertEqual(Format.reading(null), "--");
    return true;
}

(:test)
function dotsLightInWholeStepsTowardTheGoal(logger as Logger) as Boolean {
    Test.assertEqual(Format.lit(0, 10000, 60), 0);
    Test.assertEqual(Format.lit(7614, 10000, 60), 45);
    Test.assertEqual(Format.lit(9999, 10000, 60), 59);
    Test.assertEqual(Format.lit(10000, 10000, 60), 60);
    Test.assertEqual(Format.lit(25000, 10000, 60), 60);
    return true;
}

(:test)
function noDotsLightWithoutAGoal(logger as Logger) as Boolean {
    Test.assertEqual(Format.lit(5000, null, 60), 0);
    Test.assertEqual(Format.lit(5000, 0, 60), 0);
    return true;
}
