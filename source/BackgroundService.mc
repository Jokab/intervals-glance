import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

(:background)
class BackgroundService extends System.ServiceDelegate {
    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        new Fetcher(method(:onFetched)).start();
    }

    function onFetched(result as Dictionary) as Void {
        Background.exit(result);
    }
}
