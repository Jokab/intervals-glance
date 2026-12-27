import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

(:background, :glance)
class IntervalsApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getServiceDelegate() {
        return [new BackgroundService()];
    }

    (:typecheck(disableBackgroundCheck))
    function onBackgroundData(data) {
        Store.save(data as Dictionary);
        WatchUi.requestUpdate();
    }

    (:glance, :typecheck(disableBackgroundCheck))
    function getGlanceView() {
        scheduleFetches();
        return [new GlanceView()];
    }

    (:typecheck(disableBackgroundCheck))
    function getInitialView() {
        scheduleFetches();
        var view = new DetailView();
        return [view, new DetailDelegate(view)];
    }

    (:glance)
    private function scheduleFetches() as Void {
        if (Background.getTemporalEventRegisteredTime() == null) {
            Background.registerForTemporalEvent(new Time.Duration(Store.FETCH_INTERVAL));
        }
    }
}
