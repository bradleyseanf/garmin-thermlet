import Toybox.Lang;
import Toybox.Time;
import Toybox.SensorHistory;

const HOURS = [1, 6, 24];

(:glance)
function temperature(c as Float, fahrenheit as Boolean) as Float {
    return fahrenheit ? (c * 1.8f + 32.0f) : c;
}

(:glance)
function age(seconds as Number) as String {
    if (seconds < 60) { return "Just now"; }
    if (seconds < 3600) { return (seconds / 60).toString() + " min ago"; }
    var h = seconds / 3600;
    return h.toString() + (h == 1 ? " hour ago" : " hours ago");
}

// Keep the most recent sample per display column. Min and max include
// the original readings, even if they share a column.
class History {
    var times as Array<Number> = [];
    var values as Array<Float> = [];
    var lo as Float = 1000.0f;
    var hi as Float = -1000.0f;
    var end as Number;
    var span as Number;

    function initialize(now as Number, hours as Number) {
        end = now;
        span = hours * 3600;
    }

    function read() as Void {
        if (!(SensorHistory has :getTemperatureHistory)) { return; }
        var it = SensorHistory.getTemperatureHistory({
            :period => new Time.Duration(span),
            :order => SensorHistory.ORDER_NEWEST_FIRST
        });
        for (var n = 0; n < 4096; n++) {
            var point = it.next();
            if (point == null) { break; }
            var v = point.data;
            if (v != null) {
                append(point.when.value(), v.toFloat());
            }
        }
    }

    function append(stamp as Number, c as Float) as Void {
        if (stamp > end || stamp < end - span || !(c >= -80 && c <= 120)) { return; }
        if (c < lo) { lo = c; }
        if (c > hi) { hi = c; }
        var size = times.size();
        if (size > 0 && xFor(times[size-1]) == xFor(stamp)) { return; }
        times.add(stamp);
        values.add(c);
    }

    function xFor(stamp as Number) as Number {
        return 345 - ((end-stamp)*300)/span;
    }

    function indexAt(x as Number) as Number {
        var match = -1;
        var distance = 400;
        for (var i = 0; i < times.size(); i++) {
            var dx = (xFor(times[i]) - x).abs();
            if (dx < distance) { distance = dx; match = i; }
        }
        return match;
    }

    function chartY(v as Float) as Number {
        var range = hi-lo;
        if (range < 1) { range = 1.0f; }
        return 236 - (((v-(hi+lo)*0.5f)/range)*66).toNumber();
    }
}
