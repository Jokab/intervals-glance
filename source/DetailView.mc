import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// The three detail pages: Idag, Fitness och fatigue, Form. Coordinates are the design's, on the 218 px screen.
class DetailView extends WatchUi.View {
    const PAGES = 3;
    const C = 109;
    const REFRESH_AFTER = 5 * 60;

    // The Form gauge: -50 to +30, 3 degrees a unit, drawn clockwise from 210 to -30 degrees.
    const ARC_STARTS = [210, 149, 89, 44, 359];
    const ARC_ENDS = [151, 91, 46, 1, 330];
    const GAUGE_MIN = -50;
    const GAUGE_MAX = 30;

    const CHART_LEFT = 46;
    const CHART_WIDTH = 149;
    const CHART_TOP = 62;

    private var _page as Number = 0;
    private var _fetcher as Fetcher?;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        if (_fetcher == null && Data.ageSeconds() > REFRESH_AFTER) {
            var fetcher = new Fetcher(method(:onFetched));
            _fetcher = fetcher;
            fetcher.start();
        }
    }

    function onFetched(result as Dictionary) as Void {
        Store.save(result);
        _fetcher = null;
        WatchUi.requestUpdate();
    }

    function turn(step as Number) as Void {
        _page = (_page + step + PAGES) % PAGES;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Ui.WHITE, Ui.BLACK);
        dc.clear();
        drawDots(dc);
        var today = Data.today();
        var history = Data.history();
        if (today == null) {
            drawMessage(dc, Fmt.error(Data.error()));
        } else if (_page == 0) {
            drawToday(dc, today);
        } else if (history == null) {
            drawMessage(dc, "Ingen historik än");
        } else if (_page == 1) {
            drawTrend(dc, today, history);
        } else {
            drawForm(dc, history);
        }
    }

    private function drawDots(dc as Graphics.Dc) as Void {
        var xs = [8, 7, 8];
        var ys = [95, 109, 123];
        for (var i = 0; i < PAGES; i++) {
            dc.setColor(i == _page ? Ui.WHITE : Ui.DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(xs[i], ys[i], i == _page ? 3 : 2);
        }
    }

    private function drawMessage(dc as Graphics.Dc, message as String) as Void {
        Ui.text(dc, C, 115, Ui.font(Ui.TEXT, 16), Ui.WHITE, message, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawToday(dc as Graphics.Dc, today as Dictionary) as Void {
        var small = Ui.font(Ui.TEXT, 16);
        var medium = Ui.font(Ui.TEXT, 26);
        var form = Data.form(today["ctl"], today["atl"]);

        dc.setPenWidth(9);
        for (var i = 0; i < Zone.COLORS.size(); i++) {
            dc.setColor(Zone.COLORS[i] as Number, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(C, C, 88, Graphics.ARC_CLOCKWISE, ARC_STARTS[i], ARC_ENDS[i]);
        }
        drawNeedle(dc, form);
        dc.setPenWidth(1);

        Ui.text(dc, C, 58, small, Ui.LT_GRAY, "Form", Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, C, 109, Ui.font(Ui.NUMBERS, 63), Ui.WHITE, form.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, C, 131, small, Zone.color(form), Zone.name(form), Graphics.TEXT_JUSTIFY_CENTER);

        Ui.text(dc, 59, 161, medium, Ui.WHITE, Data.round(today["ctl"]).toString(), Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, 59, 178, small, Ui.BLUE, "Fitness", Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, C, 161, medium, Ui.WHITE, Fmt.ramp(today["ramp"]), Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, C, 178, small, Ui.LT_GRAY, "Ramp", Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, 159, 161, medium, Ui.WHITE, Data.round(today["atl"]).toString(), Graphics.TEXT_JUSTIFY_CENTER);
        Ui.text(dc, 159, 178, small, Ui.PINK, "Fatigue", Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawNeedle(dc as Graphics.Dc, form as Number) as Void {
        var clamped = form < GAUGE_MIN ? GAUGE_MIN : (form > GAUGE_MAX ? GAUGE_MAX : form);
        var angle = Math.toRadians(60 - 3 * clamped);
        var cos = Math.cos(angle);
        var sin = Math.sin(angle);
        var x1 = C + 80 * cos;
        var y1 = C - 80 * sin;
        var x2 = C + 97 * cos;
        var y2 = C - 97 * sin;
        dc.setPenWidth(8);
        dc.setColor(Ui.BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x1, y1, x2, y2);
        dc.setPenWidth(4);
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x1, y1, x2, y2);
    }

    private function drawTrend(dc as Graphics.Dc, today as Dictionary, history as Dictionary) as Void {
        var small = Ui.font(Ui.TEXT, 16);
        var value = Ui.font(Ui.TEXT, 20);
        var ctl = history["ctl"] as Array;
        var atl = history["atl"] as Array;

        Ui.text(dc, C, 29, small, Ui.LT_GRAY, "6 veckor", Graphics.TEXT_JUSTIFY_CENTER);
        drawLegend(dc, 34, value, small, Data.round(today["ctl"]), "Fitness", Ui.BLUE);
        drawLegend(dc, 114, value, small, Data.round(today["atl"]), "Fatigue", Ui.PINK);

        var range = trendRange([ctl, atl]);
        if (range == null) {
            drawMessage(dc, "Ingen historik än");
            return;
        }
        var lo = range[0] as Float;
        var hi = range[1] as Float;
        var bottom = 152;
        var step = gridStep(lo, hi);
        for (var m = Math.ceil(lo / step) * step; m <= hi; m += step) {
            var y = scale(m, lo, hi, bottom);
            dc.setColor(Ui.DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(CHART_LEFT, y, CHART_WIDTH + 1, 1);
            Ui.text(dc, 40, y + 6, small, Ui.LT_GRAY, m.toNumber().toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        }

        dc.setPenWidth(3);
        drawSeries(dc, atl, Ui.PINK, lo, hi, bottom);
        drawSeries(dc, ctl, Ui.BLUE, lo, hi, bottom);
        dc.setPenWidth(1);
        drawDates(dc, history, ctl.size(), small);
    }

    private function drawLegend(dc as Graphics.Dc, x as Number, valueFont, labelFont, value as Number, label as String, color as Number) as Void {
        var text = value.toString();
        Ui.text(dc, x, 53, valueFont, Ui.WHITE, text, Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, x + dc.getTextWidthInPixels(text, valueFont) + 4, 53, labelFont, color, label, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawSeries(dc as Graphics.Dc, values as Array, color as Number, lo as Float, hi as Float, bottom as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var n = values.size();
        for (var i = 1; i < n; i++) {
            var a = values[i - 1];
            var b = values[i];
            if (a != null && b != null) {
                dc.drawLine(chartX(i - 1, n), scale(a, lo, hi, bottom), chartX(i, n), scale(b, lo, hi, bottom));
            }
        }
    }

    private function drawForm(dc as Graphics.Dc, history as Dictionary) as Void {
        var small = Ui.font(Ui.TEXT, 16);
        var ctl = history["ctl"] as Array;
        var atl = history["atl"] as Array;
        var n = ctl.size();
        var forms = new [n];
        // The scale follows the data; -30 shows only once a bar reaches it.
        var lo = -15.0;
        var hi = 10.0;
        for (var i = 0; i < n; i++) {
            if (ctl[i] != null && atl[i] != null) {
                var form = Data.form(ctl[i], atl[i]);
                forms[i] = form;
                lo = form < lo ? form.toFloat() : lo;
                hi = form > hi ? form.toFloat() : hi;
            }
        }
        var bottom = 160;

        Ui.text(dc, C, 29, small, Ui.LT_GRAY, "Form, 6 veckor", Graphics.TEXT_JUSTIFY_CENTER);
        var latest = forms[n - 1];
        if (latest != null) {
            Ui.text(dc, 100, 53, Ui.font(Ui.TEXT, 20), Ui.WHITE, latest.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
            Ui.text(dc, 108, 53, small, Zone.color(latest), Zone.name(latest), Graphics.TEXT_JUSTIFY_LEFT);
        }

        var lines = lo <= -30 ? [0, -10, -30] : [0, -10];
        for (var i = 0; i < lines.size(); i++) {
            var y = scale(lines[i], lo, hi, bottom);
            dc.setColor(lines[i] == 0 ? Ui.LT_GRAY : Ui.DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(CHART_LEFT, y, CHART_WIDTH + 1, 1);
            Ui.text(dc, 40, y + 6, small, Ui.LT_GRAY, lines[i].toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        }

        var zero = scale(0, lo, hi, bottom);
        for (var i = 0; i < n; i++) {
            var form = forms[i];
            if (form == null) {
                continue;
            }
            var y = scale(form, lo, hi, bottom);
            var height = (y - zero).abs();
            dc.setColor(Zone.color(form), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(Math.round(chartX(i, n) - 1).toNumber(), y < zero ? y : zero, 3, height < 1 ? 1 : height);
        }
        drawDates(dc, history, n, small);
    }

    private function drawDates(dc as Graphics.Dc, history as Dictionary, n as Number, font) as Void {
        var date = history["date"] as String;
        var last = date.equals(Dates.isoDaysAgo(0)) ? "Idag" : Fmt.dayMonthBefore(date, 0);
        Ui.text(dc, CHART_LEFT, 187, font, Ui.LT_GRAY, Fmt.dayMonthBefore(date, n - 1), Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, 176, 187, font, Ui.LT_GRAY, last, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    private function chartX(i as Number, n as Number) as Float {
        return n < 2 ? CHART_LEFT.toFloat() : CHART_LEFT + i * CHART_WIDTH.toFloat() / (n - 1);
    }

    private function scale(value, lo as Float, hi as Float, bottom as Number) as Number {
        return Math.round(bottom - (value.toFloat() - lo) * (bottom - CHART_TOP) / (hi - lo)).toNumber();
    }

    // Lowest and highest value across the series, at least 10 apart; null without data.
    private function trendRange(series as Array) as Array? {
        var lo = null;
        var hi = null;
        for (var s = 0; s < series.size(); s++) {
            var values = series[s] as Array;
            for (var i = 0; i < values.size(); i++) {
                var v = values[i];
                if (v != null) {
                    lo = (lo == null || v < lo) ? v.toFloat() : lo;
                    hi = (hi == null || v > hi) ? v.toFloat() : hi;
                }
            }
        }
        if (lo == null || hi == null) {
            return null;
        }
        if (hi - lo < 10) {
            var mid = (hi + lo) / 2;
            lo = mid - 5;
            hi = mid + 5;
        }
        return [lo, hi];
    }

    // The smallest step that gives at most three grid lines, so their labels don't collide.
    private function gridStep(lo as Float, hi as Float) as Float {
        var steps = [5, 10, 20, 25, 50, 100];
        for (var i = 0; i < steps.size(); i++) {
            var step = steps[i].toFloat();
            if (Math.floor(hi / step) - Math.ceil(lo / step) + 1 <= 3) {
                return step;
            }
        }
        return 200.0;
    }
}

class DetailDelegate extends WatchUi.BehaviorDelegate {
    private var _view as DetailView;

    function initialize(view as DetailView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.turn(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.turn(-1);
        return true;
    }
}
