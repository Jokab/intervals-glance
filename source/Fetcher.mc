import Toybox.Communications;
import Toybox.Lang;
import Toybox.StringUtil;
import Toybox.Time;

// Fetches today's values, then the six-week history, and hands one result to onDone:
// "d" today, "h" history, "e" the response code of a failed request.
(:background)
class Fetcher {
    const WELLNESS_URL = "https://intervals.icu/api/v1/athlete/0/wellness";

    private var _onDone as Method;
    private var _today as String;
    private var _result as Dictionary = {};

    function initialize(onDone as Method) {
        _onDone = onDone;
        _today = Dates.isoDaysAgo(0);
    }

    function start() as Void {
        request(WELLNESS_URL + "/" + _today, method(:onToday));
    }

    function onToday(code, data) as Void {
        if (code != 200 || !(data instanceof Dictionary)) {
            finish(code);
            return;
        }
        _result["d"] = {
            "date" => _today,
            "ctl" => toFloat(data["ctl"]),
            "atl" => toFloat(data["atl"]),
            "ramp" => toFloat(data["rampRate"]),
            "t" => Time.now().value()
        };
        // A full wellness record is about 900 bytes; six weeks of them are too large for the phone link.
        var oldest = Dates.isoDaysAgo(Store.HISTORY_DAYS - 1);
        request(WELLNESS_URL + "?oldest=" + oldest + "&newest=" + _today + "&fields=ctl,atl", method(:onHistory));
    }

    function onHistory(code, data) as Void {
        if (code != 200 || !(data instanceof Array)) {
            finish(code);
            return;
        }
        var n = data.size();
        var ctl = new [n];
        var atl = new [n];
        for (var i = 0; i < n; i++) {
            var row = data[i] as Dictionary;
            ctl[i] = toFloat(row["ctl"]);
            atl[i] = toFloat(row["atl"]);
        }
        _result["h"] = {"date" => _today, "ctl" => ctl, "atl" => atl};
        finish(null);
    }

    private function finish(error as Number?) as Void {
        if (error != null) {
            _result["e"] = error;
        }
        _onDone.invoke(_result);
    }

    private function request(url as String, callback as Method) as Void {
        Communications.makeWebRequest(url, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => {"Authorization" => "Basic " + StringUtil.encodeBase64("API_KEY:" + Secrets.API_KEY)},
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback);
    }

    private function toFloat(value) as Float? {
        return value == null ? null : value.toFloat();
    }
}
