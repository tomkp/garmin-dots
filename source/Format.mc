import Toybox.Lang;

//! The face's words and numbers, in capitals: the 5x7 font is ASCII, so the
//! day and month are always in English, as on Dot Deck.
module Format {
    const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"] as Array<String>;
    const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"] as Array<String>;

    //! "09:41" on a 24-hour watch, "9:41" on a 12-hour one.
    function time(hour as Number, minute as Number, is24Hour as Boolean) as String {
        if (is24Hour) {
            return hour.format("%02d") + ":" + minute.format("%02d");
        }
        var twelve = hour % 12 == 0 ? 12 : hour % 12;
        return twelve + ":" + minute.format("%02d");
    }

    //! "SAT 03 OCT", from Gregorian's short format: the day of the week from
    //! 1 (Sunday), the month from 1.
    function date(dayOfWeek as Number, day as Number, month as Number) as String {
        return DAYS[dayOfWeek - 1] + " " + day.format("%02d") + " " + MONTHS[month - 1];
    }

    //! "62", or "--" when there's nothing to show.
    function reading(value as Number?) as String {
        return value != null ? value.toString() : "--";
    }

    //! How many of `dots` to light for `value` of the way to `goal`: none
    //! without a goal, and all of them only once it's reached.
    function lit(value as Number, goal as Number?, dots as Number) as Number {
        if (goal == null || goal <= 0) {
            return 0;
        }
        if (value >= goal) {
            return dots;
        }
        return value * dots / goal;
    }
}
