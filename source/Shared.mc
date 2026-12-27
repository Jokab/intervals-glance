import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:glance)
module Data {
    const STALE_AFTER = 2 * 3600;

    function today() as Dictionary? {
        var d = Application.Storage.getValue("d") as Dictionary?;
        if (d == null || d["ctl"] == null || d["atl"] == null) {
            return null;
        }
        return d;
    }

    function history() as Dictionary? {
        return Application.Storage.getValue("h") as Dictionary?;
    }

    function error() as Number? {
        return Application.Storage.getValue("e") as Number?;
    }

    function ageSeconds() as Number {
        var d = Application.Storage.getValue("d") as Dictionary?;
        return d == null ? 999999 : Time.now().value() - (d["t"] as Number);
    }

    // Values from another day are out of date even when just fetched: CTL and ATL decay overnight.
    function isStale(d as Dictionary) as Boolean {
        return !(d["date"] as String).equals(Dates.isoDaysAgo(0)) || ageSeconds() > STALE_AFTER;
    }

    function round(value) as Number {
        return Math.round(value.toFloat()).toNumber();
    }

    // From the rounded values, so the three numbers on screen always add up.
    function form(ctl, atl) as Number {
        return round(ctl) - round(atl);
    }
}

(:glance)
module Zone {
    const HIGH_RISK = 0;
    const COLORS = [0xFF5555, 0x00FF55, 0xAAAAAA, 0x55FFFF, 0xFFAA00];
    const NAMES = ["High risk", "Optimal", "Grey zone", "Fresh", "Transition"];

    function of(form as Number) as Number {
        if (form > 20) {
            return 4;
        }
        if (form >= 5) {
            return 3;
        }
        if (form > -10) {
            return 2;
        }
        if (form >= -30) {
            return 1;
        }
        return HIGH_RISK;
    }

    function color(form as Number) as Number {
        return COLORS[of(form)] as Number;
    }

    function name(form as Number) as String {
        return NAMES[of(form)] as String;
    }
}

(:glance)
module Ui {
    const BLACK = 0x000000;
    const WHITE = 0xFFFFFF;
    const LT_GRAY = 0xAAAAAA;
    const DK_GRAY = 0x555555;
    const BLUE = 0x00AAFF;
    const PINK = 0xFF55FF;
    const ORANGE = 0xFFAA00;

    const TEXT = [Graphics.FONT_XTINY, Graphics.FONT_TINY, Graphics.FONT_SMALL, Graphics.FONT_MEDIUM, Graphics.FONT_LARGE];
    const NUMBERS = [Graphics.FONT_NUMBER_MILD, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_THAI_HOT];

    // The design gives CSS font sizes; a system font's line height is about 1.2 times that.
    function font(fonts as Array, cssPx as Number) {
        var target = cssPx * 6 / 5;
        var best = fonts[0];
        var bestDiff = 9999;
        for (var i = 0; i < fonts.size(); i++) {
            var diff = (Graphics.getFontHeight(fonts[i]) - target).abs();
            if (diff < bestDiff) {
                best = fonts[i];
                bestDiff = diff;
            }
        }
        return best;
    }

    // y is the baseline, as in the design.
    function text(dc as Graphics.Dc, x, y, font, color as Number, s as String, justify) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y - Graphics.getFontAscent(font), font, s, justify);
    }
}

(:glance)
module Fmt {
    const MONTHS = ["jan", "feb", "mar", "apr", "maj", "jun", "jul", "aug", "sep", "okt", "nov", "dec"];

    function dayMonth(info as Gregorian.Info) as String {
        return info.day.toString() + " " + MONTHS[(info.month as Number) - 1];
    }

    // "10 nov" for the day that lies `days` before the ISO date.
    function dayMonthBefore(iso as String, days as Number) as String {
        var noon = Gregorian.moment({
            :year => (iso.substring(0, 4) as String).toNumber() as Number,
            :month => (iso.substring(5, 7) as String).toNumber() as Number,
            :day => (iso.substring(8, 10) as String).toNumber() as Number,
            :hour => 12
        });
        return dayMonth(Gregorian.utcInfo(new Time.Moment(noon.value() - days * Dates.DAY), Time.FORMAT_SHORT));
    }

    function updatedAt(epoch as Number) as String {
        var info = Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        var clock = info.hour.format("%02d") + ":" + info.min.format("%02d");
        var midnight = Time.today().value();
        if (epoch >= midnight) {
            return "Idag " + clock;
        }
        if (epoch >= midnight - Dates.DAY) {
            return "Igår " + clock;
        }
        return dayMonth(info) + " " + clock;
    }

    function ramp(value) as String {
        if (value == null) {
            return "--";
        }
        var tenths = Math.round(value.toFloat() * 10).toNumber();
        var abs = tenths.abs();
        return (tenths < 0 ? "-" : "+") + (abs / 10).toString() + "," + (abs % 10).toString();
    }

    function error(code as Number?) as String {
        if (code == null) {
            return "Väntar på data";
        }
        if (code == 401 || code == 403) {
            return "Fel API-nyckel";
        }
        if (code < 0) {
            return "Ingen mobil";
        }
        return "Fel " + code.toString();
    }
}
