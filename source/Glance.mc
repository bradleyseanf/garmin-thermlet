import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;

(:glance)
function useFahrenheit() as Boolean {
    var pref = Storage.getValue("fahrenheit");
    if (pref instanceof Boolean) { return pref; }
    return System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
}

(:glance)
function roomRemaining(start as Number, now as Number) as Number {
    if (start <= 0 || start > now || now-start > 3600) { return -1; }
    var remain = start + 1500 - now;
    return remain <= 0 ? 0 : (remain + 59) / 60;
}

(:glance)
function checkStart() as Number {
    var v = Storage.getValue("check");
    return v instanceof Number ? v : 0;
}

(:glance)
function settled(start as Number, sample as Number, now as Number) as Boolean {
    return roomRemaining(start,now) == 0 && sample >= start+1500 &&
        sample <= now && now-sample < 600;
}

(:glance, :glanceEntry)
class SensorGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var now = Time.now().value();
        var start = checkStart();
        var remaining = roomRemaining(start,now);
        var caption = "Watch sensor";
        var value = "No samples";
        var sub = "Thermlet";
        var isF = useFahrenheit();
        try {
            var it = SensorHistory.getTemperatureHistory({
                :period => 8, :order => SensorHistory.ORDER_NEWEST_FIRST
            });
            var reading = it.next();
            while (reading != null) {
                var raw = reading.data;
                if (raw != null && reading.when.value() <= now) {
                    value = temperature(raw.toFloat(),isF).format("%.1f") + (isF ? "°F" : "°C");
                    sub = age(now-reading.when.value());
                    if (settled(start,reading.when.value(),now)) { caption = "Off wrist"; }
                    break;
                }
                reading = it.next();
            }
        } catch (e) { /* A fresh boot may have no usable samples. */ }
        if (remaining > 0) {
            caption = "Room check";
            sub = remaining.toString()+" min left";
        }
        var line = Graphics.FONT_GLANCE;
        var big = Graphics.FONT_GLANCE_NUMBER;
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cy = h/2;
        if (dc.getFontHeight(line)+dc.getFontHeight(big) <= h) {
            dc.setColor(0xB9C3C8,Graphics.COLOR_TRANSPARENT);
            dc.drawText(0,0,line,caption,Graphics.TEXT_JUSTIFY_LEFT);
            cy += dc.getFontHeight(line)/2;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (dc.getTextWidthInPixels(value,big)+dc.getTextWidthInPixels(sub,line)+12 <= w) {
            dc.drawText(0,cy,big,value,Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(0x72D9FF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w,cy,line,sub,Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(0,cy,line,value,Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(0x72D9FF, Graphics.COLOR_TRANSPARENT);
            if (dc.getTextWidthInPixels(value+" "+sub,line) <= w) {
                dc.drawText(w,cy,line,sub,Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
    }
}
