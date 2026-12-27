import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:background, :glance)
module Store {
    const FETCH_INTERVAL = 30 * 60;
    const HISTORY_DAYS = 42;

    // A failed fetch keeps the values already stored.
    function save(result as Dictionary) as Void {
        if (result.hasKey("d")) {
            Application.Storage.setValue("d", result["d"]);
        }
        if (result.hasKey("h")) {
            Application.Storage.setValue("h", result["h"]);
        }
        if (result.hasKey("e")) {
            Application.Storage.setValue("e", result["e"]);
        } else {
            Application.Storage.deleteValue("e");
        }
    }
}

(:background, :glance)
module Dates {
    const DAY = 86400;

    // Noon, so a DST change cannot move the result to the neighbouring date.
    function isoDaysAgo(days as Number) as String {
        var moment = new Time.Moment(Time.today().value() + DAY / 2 - days * DAY);
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return info.year.format("%04d") + "-" + (info.month as Number).format("%02d") + "-" + info.day.format("%02d");
    }
}
