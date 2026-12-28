import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Application;
import Toybox.Timer;
import Toybox.Time;

class ThermletView extends Dial {
    private var number as Graphics.FontType;
    private var history as History;
    private var fahrenheit as Boolean;
    private var period as Number = 0;
    private var focus as Number = -1;
    private var info as Boolean = false;
    private var check as Boolean = false;
    private var focusTime as Number = 0;
    private var timer as Timer.Timer;
    private var spot as SpotCheck?;
    private var readAt as Number = 0;
    private var phase as Number = 0;
    private var visible as Boolean = false;

    function initialize() {
        Dial.initialize();
        number = WatchUi.loadResource(Rez.Fonts.Readout) as Graphics.FontType;
        timer = new Timer.Timer();
        fahrenheit = useFahrenheit();
        check = roomRemaining(checkStart(),Time.now().value()) >= 0;
        var pref = Storage.getValue("window");
        if (pref instanceof Number && pref >= 0 && pref < HOURS.size()) { period = pref; }
        history = new History(Time.now().value(), HOURS[period]);
    }

    function onShow() as Void {
        visible = true;
        refresh();
        timer.start(method(:refresh), 30000, true);
    }

    function onHide() as Void {
        visible = false;
        timer.stop();
        clearSpot();
    }

    private function clearSpot() as Void {
        var value = spot;
        spot = null;
        if (value != null) { value.stop(); }
    }

    function refresh() as Void {
        if (spot != null) { WatchUi.requestUpdate(); return; }
        if (focus >= 0 && Time.now().value() - focusTime < 25) { return; }
        focus = -1;
        var h = new History(Time.now().value(), HOURS[period]);
        try { h.read(); } catch (e) { /* Empty history has a retry action. */ }
        history = h;
        WatchUi.requestUpdate();
    }

    function degrees(c as Float) as String {
        return temperature(c, fahrenheit).format("%.1f") + "°";
    }

    function onUpdate(dc as Dc) as Void {
        begin(dc);
        var h = history;
        var n = h.times.size();
        var unit = fahrenheit ? "F" : "C";
        var valueNow = spot;
        if (valueNow != null) { nowView(dc,valueNow,unit); return; }
        if (check) { roomView(dc); return; }
        if (info) {
            label(dc,195,59,body,HOURS[period].toString()+"h range",ACCENT);
            if (n > 0) {
                label(dc,116,114,small,"Low",SUBTLE);
                label(dc,274,114,small,"High",SUBTLE);
                fit(dc,116,154,150,title,degrees(h.lo),INK);
                fit(dc,274,154,150,title,degrees(h.hi),INK);
            } else {
                label(dc,195,140,body,"No samples yet",INK);
            }
            label(dc,195,212,small,"The sensor measures",SUBTLE);
            label(dc,195,242,small,"the watch itself.",INK);
            button(dc,306,"Room check",ACCENT);
            return;
        }
        if (n == 0) {
            thermometer(dc,195,83,ACCENT);
            label(dc,195,151,title,"No readings",INK);
            label(dc,195,203,small,"Waiting for the watch",SUBTLE);
            label(dc,195,232,small,"to log a temperature.",SUBTLE);
            button(dc,301,"Check now",ACCENT);
            return;
        }

        var selected = (focus >= 0 && focus < n) ? focus : 0;
        var since = Time.now().value() - h.times[selected];
        var stamp = age(since);
        var width = dc.getTextWidthInPixels(stamp,small)/scale;
        thermometer(dc,180-width/2,54,ACCENT);
        label(dc,209,54,small,stamp,(since >= 1800) ? WARN : SUBTLE);

        var value = degrees(h.values[selected]);
        var w = dc.getTextWidthInPixels(value,number)/scale;
        label(dc,180,133,number,value,INK);
        label(dc,199+w/2,113,body,unit,ACCENT);
        drawChart(dc, h, selected);
        capsule(dc,108,318,79,57,0x123745);
        label(dc,101,317,small,HOURS[period].toString()+"h",ACCENT);
        line(dc,128,315,132,320,3,ACCENT);
        line(dc,132,320,136,315,3,ACCENT);
        capsule(dc,238,318,164,57,ACCENT);
        label(dc,238,317,small,"Check now",BLACK);
    }

    private function thermometer(dc as Dc, x as Coord, y as Coord, color as Number) as Void {
        capsule(dc,x,y-3,12,26,color);
        disc(dc,x,y+9,9,color);
        capsule(dc,x,y-5,5,16,BLACK);
    }

    private function drawChart(dc as Dc, h as History, selected as Number) as Void {
        var lastX = -1;
        var lastY = -1;
        var chosenX = 0;
        var chosenY = 0;
        for (var i = 0; i < h.times.size(); i++) {
            var x = h.xFor(h.times[i]);
            var y = h.chartY(h.values[i]);
            if (i == selected) { chosenX = x; chosenY = y; }
            // Leave holes where the device has no history.
            if (i > 0 && (h.times[i-1]-h.times[i] <= 1200 || lastX-x <= 12)) {
                paint(dc,0x0C2836);
                dc.fillPolygon([[px(x),px(y)],[px(lastX),px(lastY)],
                                [px(lastX),px(279)],[px(x),px(279)]]);
                line(dc,x,y,lastX,lastY,4,ACCENT);
            }
            disc(dc,x,y,2,ACCENT);
            lastX = x;
            lastY = y;
        }
        if (focus >= 0) { line(dc,chosenX,197,chosenX,280,2,INK); }
        disc(dc,chosenX,chosenY,10,BLACK);
        disc(dc,chosenX,chosenY,7,ACCENT);
    }

    function shift(amount as Number) as Void {
        if (spot != null) { closeSpot(); return; }
        info = false;
        focus = -1;
        period = (period+amount+3)%3;
        Storage.setValue("window",period);
        refresh();
    }

    function toggleUnits() as Void {
        fahrenheit = !fahrenheit;
        Storage.setValue("fahrenheit",fahrenheit);
        WatchUi.requestUpdate();
    }

    function manualCheck() as Void {
        if (!visible) { return; }
        var previous = spot;
        if (previous != null && previous.listening()) { return; }
        focus = -1;
        timer.stop();
        clearSpot();
        phase = 0;
        var value = new SpotCheck();
        spot = value;
        readAt = Time.now().value();
        value.start(readAt);
        if (value.listening()) {
            timer.start(method(:readSensor),500,true);
        } else {
            timer.start(method(:refresh),30000,true);
        }
        WatchUi.requestUpdate();
        pulse();
    }

    function readSensor() as Void {
        var value = spot;
        if (!visible || value == null || !value.listening()) { return; }
        value.poll(Time.now().value());
        if (!value.listening()) {
            readAt = Time.now().value();
            timer.stop();
            timer.start(method(:refresh),30000,true);
        } else {
            phase = (phase+1)%3;
        }
        // Both successful completion and intermediate pending frames need a
        // redraw; a pending check must never look frozen.
        WatchUi.requestUpdate();
    }

    private function closeSpot() as Void {
        clearSpot();
        timer.stop();
        if (visible) {
            timer.start(method(:refresh),30000,true);
            refresh();
        }
    }

    private function nowView(dc as Dc, value as SpotCheck, unit as String) as Void {
        var now = Time.now().value();
        var c = value.reading;
        var cached = value.weather;
        var heading = c != null && !value.direct ? "Last sample" : "Sensor";
        var width = dc.getTextWidthInPixels(heading,small)/scale;
        thermometer(dc,180-width/2,53,ACCENT);
        label(dc,209,53,small,heading,ACCENT);
        if (value.listening()) {
            label(dc,195,123,title,"Checking",INK);
            for (var i = 0; i < 3; i++) {
                disc(dc,171+24*i,174, i == phase ? 6 : 4, i == phase ? ACCENT : SUBTLE);
            }
        } else if (c == null) {
            label(dc,195,123,body,"No reading",SUBTLE);
        } else {
            var text = degrees(c);
            var w = dc.getTextWidthInPixels(text,number)/scale;
            if (w > 292) { fit(dc,195,116,330,title,text+unit,INK); }
            else {
                label(dc,180,118,number,text,INK);
                label(dc,199+w/2,101,body,unit,ACCENT);
            }
            var elapsed = now-(value.direct ? readAt : value.observed);
            var summary = elapsed < 0 ? "Check again" :
                value.direct && elapsed < 60 ? "Wrist heat affects it" : age(elapsed);
            label(dc,195,177,small,summary,SUBTLE);
        }
        if (cached != null && value.reported <= now && now-value.reported < 7200) {
            var weather = temperature(cached,fahrenheit).format("%.0f")+"°"+unit;
            fit(dc,195,230,340,body,"Weather  "+weather,INK);
            label(dc,195,264,small,age(now-value.reported),SUBTLE);
        } else if (!(Toybox has :Weather)) {
            label(dc,195,229,body,"Room check",INK);
            label(dc,195,263,small,"25 minutes off wrist",SUBTLE);
        } else {
            label(dc,195,229,body,"No recent weather",SUBTLE);
            label(dc,195,263,small,"Sync Garmin Connect",SUBTLE);
        }
        if (value.listening()) {
            capsule(dc,195,318,156,56,WELL);
            label(dc,195,317,small,"Cancel",INK);
        } else {
            capsule(dc,125,318,116,56,WELL);
            label(dc,125,317,small,"Done",INK);
            capsule(dc,254,318,134,56,ACCENT);
            fit(dc,254,317,118,small,"Check again",BLACK);
        }
    }

    private function roomView(dc as Dc) as Void {
        var now = Time.now().value();
        var start = checkStart();
        var remain = roomRemaining(start, now);
        thermometer(dc,195,54,ACCENT);
        if (remain < 0) {
            label(dc,195,117,title,"Room check",INK);
            label(dc,195,183,small,"Take off your watch.",INK);
            label(dc,195,215,small,"Leave it in the shade",SUBTLE);
            label(dc,195,244,small,"for 25 minutes.",SUBTLE);
            button(dc,307,"Start",ACCENT);
        } else if (remain > 0) {
            label(dc,195,124,title,remain.toString()+" min left",INK);
            label(dc,195,183,small,"Leave the watch off.",INK);
            label(dc,195,216,small,"Reopen Thermlet later",SUBTLE);
            label(dc,195,245,small,"to see the reading.",SUBTLE);
            button(dc,308,"Cancel",ACCENT);
        } else {
            var h = history;
            if (h.times.size() > 0 && settled(start,h.times[0],now)) {
                label(dc,195,103,body,"Off wrist",SUBTLE);
                var v = degrees(h.values[0]) + (fahrenheit ? "F" : "C");
                fit(dc,195,187,360,number,v,INK);
                label(dc,195,249,small,age(now-h.times[0]),SUBTLE);
            } else {
                label(dc,195,127,body,"Waiting for data",INK);
                label(dc,195,188,small,"Keep the watch off",SUBTLE);
                label(dc,195,219,small,"until the next sample.",SUBTLE);
            }
            button(dc,306,"Done",ACCENT);
        }
    }

    function toggleInfo() as Void {
        if (spot != null) { closeSpot(); return; }
        if (check) { check = false; info = false; WatchUi.requestUpdate(); return; }
        info = !info;
        WatchUi.requestUpdate();
    }

    function back() as Boolean {
        if (spot != null) { closeSpot(); return true; }
        if (info || check) { toggleInfo(); return true; }
        if (focus >= 0) { focus = -1; refresh(); return true; }
        return false;
    }

    // Follow the visible action: retry a result, cancel a pending check.
    function primary() as Void {
        var value = spot;
        if (value != null) {
            if (value.listening()) { closeSpot(); }
            else { manualCheck(); }
            return;
        }
        if (check || info) { tap(195,306); return; }
        manualCheck();
    }

    function stepKey(up as Boolean) as Void {
        if (check) { return; }
        if (spot != null || info) { toggleUnits(); return; }
        shift(up ? -1 : 1);
    }

    function tap(x as Number, y as Number) as Void {
        if (x < 0 || x >= 390 || y < 0 || y >= 390) { return; }
        var value = spot;
        if (value != null) {
            if (y >= 285) {
                if (value.listening() || x < 190) { closeSpot(); }
                else { manualCheck(); }
            } else if (y >= 76 && y < 165 && !value.listening()) {
                toggleUnits();
            }
            return;
        }
        if (check) {
            if (y >= 265 && x > 65 && x < 325) {
                var now = Time.now().value();
                if (roomRemaining(checkStart(),now) < 0) {
                    Storage.setValue("check",now);
                } else {
                    Storage.deleteValue("check");
                    check = false;
                }
                refresh();
                pulse();
            }
        } else if (info && y >= 265 && x > 65 && x < 325) {
            info = false;
            check = true;
            refresh();
            pulse();
        } else if (info || y < 86) { toggleInfo(); }
        else if (history.times.size() == 0) { manualCheck(); }
        else if (y >= 285) {
            if (x < 152) { shift(1); }
            else { manualCheck(); }
        }
        else if (y < 192) { toggleUnits(); }
        else {
            focusTime = Time.now().value();
            var next = history.indexAt(x);
            focus = (focus == next || next == 0) ? -1 : next;
            if (focus < 0) { refresh(); }
            WatchUi.requestUpdate();
        }
    }
}
