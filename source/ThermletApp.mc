import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ThermletApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    (:glance, :glanceEntry)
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
        view.tap(view.fromPixel(p[0]), view.fromPixel(p[1]));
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

    function onMenu() as Boolean {
        view.toggleInfo();
        return true;
    }

    function onKey(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ESC) { return view.back(); }
        if (key == WatchUi.KEY_MENU) { return onMenu(); }
        if (key == WatchUi.KEY_ENTER) { view.primary(); return true; }
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN) {
            view.stepKey(key == WatchUi.KEY_UP);
            return true;
        }
        return false;
    }

    function onBack() as Boolean {
        return view.back();
    }
}
