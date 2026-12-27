import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ThermletApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    (:glance)
    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        return [new SensorGlance()];
    }

    // Only the normal launch path constructs the full UI. Glances have
    // a separate entry point and should never load the chart or fonts.
    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new ThermletView();
        return [view, new ThermletInput(view)];
    }
}

class ThermletInput extends WatchUi.BehaviorDelegate {
    private var view as ThermletView;

    function initialize(screen as ThermletView) {
        BehaviorDelegate.initialize();
        view = screen;
    }

    function onTap(evt as ClickEvent) as Boolean {
        var p = evt.getCoordinates();
        view.tap((p[0]/view.scale).toNumber(), (p[1]/view.scale).toNumber());
        return true;
    }

    function onSwipe(evt as SwipeEvent) as Boolean {
        var direction = evt.getDirection();
        if (direction == WatchUi.SWIPE_LEFT || direction == WatchUi.SWIPE_RIGHT) {
            view.shift(direction == WatchUi.SWIPE_LEFT ? 1 : -1);
        } else {
            view.toggleInfo();
        }
        return true;
    }

    function onKey(evt as KeyEvent) as Boolean {
        if (evt.getKey() != WatchUi.KEY_ENTER) { return false; }
        view.manualCheck();
        return true;
    }

    function onBack() as Boolean {
        return view.back();
    }
}
