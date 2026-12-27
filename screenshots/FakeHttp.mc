import Toybox.Lang;

// Made-up data for the README screenshots: an easy week, then a build block.
(:background)
module Http {
    const CTL = [40.1, 39.6, 38.7, 38.1, 37.2, 36.9, 36.4, 36.9, 36.0, 36.8, 36.9, 36.0, 37.4, 37.6, 38.1, 37.1, 37.9, 38.0, 37.1, 38.5, 38.6, 39.1, 38.1, 38.9, 38.9, 38.0, 39.4, 40.1, 41.1, 40.8, 42.0, 42.6, 41.6, 43.6, 44.2, 45.2, 44.8, 45.9, 46.4, 45.3, 47.3, 47.8];
    const ATL = [35.9, 33.5, 28.7, 26.8, 22.9, 22.9, 21.8, 26.8, 23.0, 29.5, 31.2, 26.8, 36.5, 37.8, 40.6, 34.8, 39.6, 39.9, 34.2, 42.9, 43.3, 45.2, 38.8, 43.0, 42.8, 36.7, 45.0, 48.4, 53.4, 50.1, 56.0, 57.2, 49.0, 60.5, 61.6, 64.8, 59.9, 64.3, 64.4, 55.2, 65.8, 66.1];

    function getJson(url as String, callback as Method) as Void {
        var n = CTL.size();
        if (url.find("?") == null) {
            callback.invoke(200, {"ctl" => CTL[n - 1], "atl" => ATL[n - 1], "rampRate" => 3.5});
            return;
        }
        var rows = new [n];
        for (var i = 0; i < n; i++) {
            rows[i] = {"ctl" => CTL[i], "atl" => ATL[i]};
        }
        callback.invoke(200, rows);
    }
}
