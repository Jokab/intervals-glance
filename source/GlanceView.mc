import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Glance A. Width is read from dc: 140 px on the watch, wider in the simulator.
(:glance)
class GlanceView extends WatchUi.GlanceView {
    const BAR_GAP = 3;
    const BAR_HEIGHT = 5;
    // Where Fatigue starts, as a share of the width (54 of 140 px in the design).
    const FATIGUE_X = 54.0 / 140;

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Ui.WHITE, Ui.BLACK);
        dc.clear();
        var today = Data.today();
        if (today == null) {
            drawMessage(dc);
        } else if (Data.isStale(today)) {
            drawStale(dc, today);
        } else {
            drawFresh(dc, today);
        }
    }

    private function drawFresh(dc as Graphics.Dc, today as Dictionary) as Void {
        var w = dc.getWidth();
        var labelFont = Ui.font(Ui.TEXT, 16);
        var valueFont = Ui.font(Ui.TEXT, 26);
        var labelDescent = Graphics.getFontDescent(labelFont);
        var valueAscent = Graphics.getFontAscent(valueFont);
        var valueDescent = Graphics.getFontDescent(valueFont);
        var block = Graphics.getFontAscent(labelFont) + labelDescent + valueAscent + valueDescent + BAR_GAP + BAR_HEIGHT;

        var labelBase = top(dc, block) + Graphics.getFontAscent(labelFont);
        var valueBase = labelBase + labelDescent + valueAscent;
        var barTop = valueBase + valueDescent + BAR_GAP;

        var form = Data.form(today["ctl"], today["atl"]);
        drawLabels(dc, w, labelBase, labelFont);
        Ui.text(dc, 0, valueBase, valueFont, Ui.WHITE, Data.round(today["ctl"]).toString(), Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w * FATIGUE_X, valueBase, valueFont, Ui.WHITE, Data.round(today["atl"]).toString(), Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w, valueBase, valueFont, Zone.color(form), form.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(Zone.color(form), Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, barTop, w, BAR_HEIGHT);
    }

    // Without the phone: grey, smaller values and when they were fetched.
    private function drawStale(dc as Graphics.Dc, today as Dictionary) as Void {
        var w = dc.getWidth();
        var labelFont = Ui.font(Ui.TEXT, 16);
        var valueFont = Ui.font(Ui.TEXT, 20);
        var labelAscent = Graphics.getFontAscent(labelFont);
        var labelDescent = Graphics.getFontDescent(labelFont);
        var valueAscent = Graphics.getFontAscent(valueFont);
        var valueDescent = Graphics.getFontDescent(valueFont);
        var block = 2 * (labelAscent + labelDescent) + valueAscent + valueDescent;

        var labelBase = top(dc, block) + labelAscent;
        var valueBase = labelBase + labelDescent + valueAscent;
        var timeBase = valueBase + valueDescent + labelAscent;

        drawLabels(dc, w, labelBase, labelFont);
        Ui.text(dc, 0, valueBase, valueFont, Ui.LT_GRAY, Data.round(today["ctl"]).toString(), Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w * FATIGUE_X, valueBase, valueFont, Ui.LT_GRAY, Data.round(today["atl"]).toString(), Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w, valueBase, valueFont, Ui.LT_GRAY, Data.form(today["ctl"], today["atl"]).toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        Ui.text(dc, 0, timeBase, labelFont, Ui.ORANGE, Fmt.updatedAt(today["t"] as Number), Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawMessage(dc as Graphics.Dc) as Void {
        var font = Ui.font(Ui.TEXT, 16);
        var ascent = Graphics.getFontAscent(font);
        var line = ascent + Graphics.getFontDescent(font);
        var base = top(dc, 2 * line) + ascent;
        Ui.text(dc, 0, base, font, Ui.LT_GRAY, "Intervals", Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, 0, base + line, font, Ui.WHITE, Fmt.error(Data.error()), Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawLabels(dc as Graphics.Dc, w as Number, base as Number, font) as Void {
        Ui.text(dc, 0, base, font, Ui.LT_GRAY, "Fitness", Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w * FATIGUE_X, base, font, Ui.LT_GRAY, "Fatigue", Graphics.TEXT_JUSTIFY_LEFT);
        Ui.text(dc, w, base, font, Ui.LT_GRAY, "Form", Graphics.TEXT_JUSTIFY_RIGHT);
    }

    private function top(dc as Graphics.Dc, block as Number) as Number {
        var free = dc.getHeight() - block;
        return free > 0 ? free / 2 : 0;
    }
}
