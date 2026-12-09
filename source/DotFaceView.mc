import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

//! How far the always-on face moves down and across on odd minutes: half the
//! time's pitch. See DotFaceView.drawAlwaysOn.
const ALWAYS_ON_SHIFT = 6;

//! The watch face: the battery, the date and the time
//! in giant dots; steps and heart rate underneath, and VO2 max, which hardly
//! changes, in small dots at the bottom. Round the edge, a ring of 60 dots
//! lights up as the day's steps near their goal, all green once they're
//! there, and while the watch is awake a dot runs round it with the
//! seconds, orange or the colour picked in the settings.
//!
//! Laid out for the Forerunner 165's 390 pixels.
class DotFaceView extends WatchUi.WatchFace {
    const CX = 195;
    const CY = 195;
    const RING_RADIUS = 184;
    const RING_DOTS = 60;
    const BATTERY_Y = 34;
    const DATE_Y = 70;
    const TIME_Y = 112;
    const RULE_Y = 202;
    const LABEL_Y = 216;
    const VALUE_Y = 250;
    const VO2_Y = 308;
    const LEFT = 48;
    const RIGHT = 342;

    //! The battery's case; its eight cells light from the left.
    const BATTERY = [
        "##########.",
        "#........##",
        "#........##",
        "##########."
    ] as Array<String>;
    const BATTERY_CELLS = 8;

    //! A heart, by the heart rate
    const HEART = [
        ".##.##.",
        "#######",
        "#######",
        ".#####.",
        "..###..",
        "...#..."
    ] as Array<String>;

    private var _awake as Boolean = true;

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        var settings = System.getDeviceSettings();
        var clock = System.getClockTime();
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var time = Format.time(clock.hour, clock.min, settings.is24Hour);
        var date = Format.date(today.day_of_week as Number, today.day as Number, today.month as Number);

        if (!_awake && settings.requiresBurnInProtection) {
            drawAlwaysOn(dc, time, date, clock.min);
            return;
        }
        var steps = Readings.steps();
        var lit = Format.lit(steps, Readings.stepGoal(), RING_DOTS);
        var stepsColour = lit == RING_DOTS ? Dots.GREEN : Dots.WHITE;
        drawRing(dc, lit, stepsColour, _awake ? clock.sec : null);
        drawBattery(dc);
        Dots.textCentre(dc, CX, DATE_Y, date, Dots.S, Dots.GREY);
        Dots.textCentre(dc, CX, TIME_Y, time, Dots.XL, Dots.WHITE);
        Dots.rule(dc, LEFT, RIGHT, RULE_Y, 10, Dots.S, Dots.DIM);

        Dots.text(dc, LEFT, LABEL_Y, "STEPS", Dots.S, Dots.GREY);
        Dots.text(dc, LEFT, VALUE_Y, steps.toString(), Dots.M, stepsColour);

        var heartRate = Readings.heartRate();
        var label = "HEART";
        var labelX = RIGHT - Dots.width(label, Dots.S);
        Dots.sprite(dc, labelX - 9 * Dots.pitch(Dots.S), LABEL_Y + Dots.pitch(Dots.S) / 2, HEART, Dots.S, Dots.ACCENT);
        Dots.text(dc, labelX, LABEL_Y, label, Dots.S, Dots.GREY);
        Dots.textRight(dc, RIGHT, VALUE_Y, Format.reading(heartRate), Dots.M, valueColour(heartRate));

        drawVo2Max(dc, Readings.vo2Max());
    }

    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _awake = true;
        WatchUi.requestUpdate();
    }

    //! The steps ring with its first `lit` dots lit, and the seconds dot on it,
    //! in the colour of the setting, if there's a `second`.
    private function drawRing(dc as Dc, lit as Number, colour as Number, second as Number?) as Void {
        Dots.ring(dc, CX, CY, RING_RADIUS, RING_DOTS, 0, lit, Dots.M, colour);
        Dots.ring(dc, CX, CY, RING_RADIUS, RING_DOTS, lit, RING_DOTS, Dots.M, Dots.DIM);
        if (second != null) {
            Dots.ring(dc, CX, CY, RING_RADIUS, RING_DOTS, second, second + 1, Dots.L, Settings.secondsColour());
        }
    }

    //! A battery in dots, its cells lit with the charge, and the percentage:
    //! white, hot when it's low, green while it charges.
    private function drawBattery(dc as Dc) as Void {
        var percent = Readings.battery();
        var colour = Readings.charging() ? Dots.GREEN : percent <= 15 ? Dots.ACCENT : Dots.WHITE;
        var label = percent + "%";
        var p = Dots.pitch(Dots.S);
        var caseWidth = (BATTERY[0].length() - 1) * p;
        var gap = 3 * p;
        var x = CX - (caseWidth + gap + Dots.width(label, Dots.S)) / 2;
        // The case is four dots tall, centred on the text's seven.
        var y = BATTERY_Y + 3 * p / 2;

        Dots.sprite(dc, x, y, BATTERY, Dots.S, Dots.GREY);
        var cells = Format.lit(percent, 100, BATTERY_CELLS);
        for (var cell = 0; cell < BATTERY_CELLS; cell++) {
            var cellColour = cell < cells ? colour : Dots.DIM;
            Dots.dot(dc, x + (cell + 1) * p, y + p, Dots.S, cellColour);
            Dots.dot(dc, x + (cell + 1) * p, y + 2 * p, Dots.S, cellColour);
        }
        Dots.text(dc, x + caseWidth + gap, BATTERY_Y, label, Dots.S, colour);
    }

    //! "VO2 MAX 52" in small dots, the label grey.
    private function drawVo2Max(dc as Dc, vo2Max as Number?) as Void {
        var label = "VO2 MAX";
        var value = Format.reading(vo2Max);
        var gap = 6 * Dots.pitch(Dots.S);
        var labelWidth = Dots.width(label, Dots.S);
        var x = CX - (labelWidth + gap + Dots.width(value, Dots.S)) / 2;
        Dots.text(dc, x, VO2_Y, label, Dots.S, Dots.GREY);
        Dots.text(dc, x + labelWidth + gap, VO2_Y, value, Dots.S, valueColour(vo2Max));
    }

    //! Always on, the screen may light a tenth of its pixels at most, and no
    //! pixel for more than three minutes running, or it's switched off. So
    //! it's just the time and date in thin dots, which move half a dot down
    //! and across on odd minutes and back on even ones. A time dot lights
    //! pixels less than 3px from its centre and moves 6px down; a date dot is
    //! a 2px square on a 4px pitch, so 6px down lands it in the gap between
    //! rows. No pixel is lit two minutes running.
    private function drawAlwaysOn(dc as Dc, time as String, date as String, minute as Number) as Void {
        var shift = minute % 2 * ALWAYS_ON_SHIFT;
        Dots.textCentre(dc, CX + shift, DATE_Y + shift, date, Dots.S_THIN, Dots.GREY);
        Dots.textCentre(dc, CX + shift, TIME_Y + shift, time, Dots.XL_THIN, Dots.GREY);
    }

    private function valueColour(value as Number?) as Number {
        return value != null ? Dots.WHITE : Dots.DIM;
    }
}
