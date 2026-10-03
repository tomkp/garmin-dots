import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Dot Deck's dot engine (dots.c) on a watch: everything on the screen is a
//! dot. A size picks how big the dots are and the pitch they're laid out on,
//! so one 5x7 font makes the labels (S), the values (M) and the time (XL).
//! The Forerunner 165 has the Waveshare panel's pixel density, about 325 to
//! the inch, so these are Dot Deck's sizes and look as big.
//!
//! Coordinates are dot centres: text at (x, y) has its top-left dot there,
//! and a width runs from the first dot's centre to the last's.
module Dots {
    // Dot Deck's palette, on the AMOLED's true black, where an unlit dot is off.
    const DIM = 0x34363A;    // an unlit LED: what makes the matrix read as one
    const GREY = 0x969AA0;   // labels
    const WHITE = 0xF5F6F8;
    const ACCENT = 0xFF4828; // hot orange-red
    const GREEN = 0x4ADE80;

    enum Size {
        S,       // labels
        M,       // values
        L,       // the seconds dot
        XL,      // the time
        XL_THIN, // the time when always on: XL's pitch, a fifth of the light
        S_THIN   // the date when always on: S's pitch, the smallest dots
    }
    const PITCH = [4, 6, 8, 12, 12, 4] as Array<Number>;
    //! 0 is the smallest dot, a square of four pixels: see fill.
    const RADIUS = [1.45, 2.15, 3.0, 4.6, 2.0, 0.0] as Array<Float>;

    // Character codes, as String.toUtf8Array() gives them
    const SPACE = 32;
    const QUESTION_MARK = 63;
    //! A space is narrower than a letter, as words are always short here.
    const SPACE_COLUMNS = 3;

    function pitch(size as Size) as Number {
        return PITCH[size];
    }

    function dot(dc as Dc, x as Numeric, y as Numeric, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        fill(dc, x, y, RADIUS[size]);
    }

    //! A dot of radius `r` round (x, y), or for radius 0 a square of four
    //! pixels with (x, y) at its bottom right. A circle that small spills a
    //! faint edge into the pixels round it; the square lights only its own,
    //! which the always-on face needs: see DotFaceView.drawAlwaysOn.
    function fill(dc as Dc, x as Numeric, y as Numeric, r as Float) as Void {
        if (r == 0.0) {
            dc.fillRectangle(x - 1, y - 1, 2, 2);
        } else {
            dc.fillCircle(x, y, r);
        }
    }

    function text(dc as Dc, x as Number, y as Number, str as String, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        layOut(dc, x, y, str, size);
    }

    function textCentre(dc as Dc, cx as Number, y as Number, str as String, size as Size, colour as Number) as Void {
        Dots.text(dc, cx - width(str, size) / 2, y, str, size, colour);
    }

    function textRight(dc as Dc, right as Number, y as Number, str as String, size as Size, colour as Number) as Void {
        Dots.text(dc, right - width(str, size), y, str, size, colour);
    }

    function width(str as String, size as Size) as Number {
        var columns = layOut(null, 0, 0, str, size);
        return columns == 0 ? 0 : (columns - 1) * PITCH[size];
    }

    //! From the top row's dot centres to the bottom row's.
    function height(size as Size) as Number {
        return (Font.ROWS - 1) * PITCH[size];
    }

    //! Lays `str` out from (x, y), drawing it if there's a `dc`, and returns
    //! how many columns it takes. Letters and digits take all five of their
    //! columns, so numbers line up; punctuation only its lit ones, so a colon
    //! doesn't take a digit's room.
    function layOut(dc as Dc?, x as Number, y as Number, str as String, size as Size) as Number {
        var p = PITCH[size];
        var r = RADIUS[size];
        var codes = str.toUtf8Array();
        var column = 0;
        for (var i = 0; i < codes.size(); i++) {
            if (i > 0) {
                column++;
            }
            var code = codes[i];
            if (code == SPACE) {
                column += SPACE_COLUMNS;
                continue;
            }
            if (code < Font.FIRST || code > Font.LAST) {
                code = QUESTION_MARK;
            }
            var glyph = (code - Font.FIRST) * Font.COLUMNS;
            var first = 0;
            var last = Font.COLUMNS - 1;
            if (!isAlphanumeric(code)) {
                while (first < last && Font.GLYPHS[glyph + first] == 0) {
                    first++;
                }
                while (last > first && Font.GLYPHS[glyph + last] == 0) {
                    last--;
                }
            }
            for (var c = first; c <= last; c++) {
                var bits = Font.GLYPHS[glyph + c];
                for (var row = 0; dc != null && row < Font.ROWS; row++) {
                    if ((bits & (1 << row)) != 0) {
                        fill(dc, x + column * p, y + row * p, r);
                    }
                }
                column++;
            }
        }
        return column;
    }

    function isAlphanumeric(code as Number) as Boolean {
        return (code >= 48 && code <= 57) || (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
    }

    //! Dots `from` up to (not including) `to` of a ring of `n` round (cx, cy),
    //! counting clockwise from 12 o'clock.
    function ring(dc as Dc, cx as Number, cy as Number, radius as Number, n as Number,
                  from as Number, to as Number, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        for (var i = from; i < to; i++) {
            var angle = 2 * Math.PI * i / n - Math.PI / 2;
            fill(dc, Math.round(cx + radius * Math.cos(angle)), Math.round(cy + radius * Math.sin(angle)), RADIUS[size]);
        }
    }

    //! A dotted line across from x0 to x1, a dot every `spacing`.
    function rule(dc as Dc, x0 as Number, x1 as Number, y as Number, spacing as Number, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        for (var x = x0; x <= x1; x += spacing) {
            fill(dc, x, y, RADIUS[size]);
        }
    }

    //! ASCII art, "#" for a dot, from its top-left dot at (x, y).
    function sprite(dc as Dc, x as Number, y as Number, rows as Array<String>, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        var p = PITCH[size];
        var r = RADIUS[size];
        for (var row = 0; row < rows.size(); row++) {
            var cells = rows[row].toCharArray();
            for (var c = 0; c < cells.size(); c++) {
                if (cells[c] == '#') {
                    fill(dc, x + c * p, y + row * p, r);
                }
            }
        }
    }
}
