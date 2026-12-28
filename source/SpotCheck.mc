import Toybox.Lang;
import Toybox.Sensor;
import Toybox.SensorHistory;
import Toybox.Time;
import Toybox.Weather;

// A sensor value and a weather observation are different measurements. The
// sensor feed has no hardware timestamp. Never re-date a history sample or
// a weather report to the time of a tap.
class SpotCheck {
    var reading as Float?;
    var observed as Number = 0;
    var weather as Float?;
    var reported as Number = 0;
    var direct as Boolean = false;
    private var enabled as Boolean = false;
    private var attempts as Number = 0;

    function initialize() {}

    function listening() as Boolean { return enabled; }

    function openTemperature() as Boolean {
        if (Sensor has :enableSensorType) {
            return Sensor.enableSensorType(Sensor.SENSOR_TEMPERATURE);
        }
        // No other sensors are active in this app. Old firmware enables
        // a set at once and returns only sensors that are available.
        return Sensor.setEnabledSensors([Sensor.SENSOR_TEMPERATURE]).size() > 0;
    }

    function currentTemperature() as Float? {
        return Sensor.getInfo().temperature;
    }

    function closeTemperature() as Void {
        if (Sensor has :disableSensorType) {
            Sensor.disableSensorType(Sensor.SENSOR_TEMPERATURE);
        } else {
            Sensor.setEnabledSensors([]);
        }
    }

    function readWeather(now as Number) as Void {
        if (Toybox has :Weather) {
            var conditions = Weather.getCurrentConditions();
            if (conditions == null) { return; }
            var c = conditions.temperature;
            var when = conditions.observationTime;
            if (c != null && when != null) { useWeather(c.toFloat(),when.value(),now); }
        }
    }

    function useWeather(c as Float, stamp as Number, now as Number) as Void {
        // Ignore undated or stale data, including a cached report from a trip.
        if (stamp > 0 && stamp <= now && now-stamp < 7200 && c >= -90 && c <= 65) {
            weather = c;
            reported = stamp;
        }
    }

    function stop() as Void {
        if (!enabled) { return; }
        enabled = false;
        try { closeTemperature(); } catch(e) { /* Firmware may have suspended it already. */ }
    }

    function fallback(now as Number) as Void {
        var it = SensorHistory.getTemperatureHistory({
            :period=>8, :order=>SensorHistory.ORDER_NEWEST_FIRST
        });
        var point = it.next();
        while (point != null) {
            var c = point.data;
            if (c != null && useSample(c.toFloat(),point.when.value(),now)) { return; }
            point = it.next();
        }
    }

    function useSample(c as Float, stamp as Number, now as Number) as Boolean {
        if (stamp <= 0 || stamp > now || now-stamp >= 86400 || !(c >= -80 && c <= 120)) { return false; }
        reading = c;
        observed = stamp;
        direct = false;
        return true;
    }

    function start(now as Number) as Void {
        stop();
        reading = null;
        weather = null;
        observed = 0;
        reported = 0;
        direct = false;
        attempts = 0;
        try { readWeather(now); } catch(e) { /* Garmin weather is optional. */ }
        try { enabled = openTemperature(); } catch(e) { enabled = false; }
        if (enabled) { poll(now); }
        else { historyOnly(now); }
    }

    private function historyOnly(now as Number) as Void {
        stop();
        try { fallback(now); } catch(e) { /* Fresh boots can have no samples. */ }
    }

    // A single immediate query and at most six seconds of half-second retries.
    // No listener, background process or sensor session survives the result.
    function poll(now as Number) as Void {
        if (!enabled) { return; }
        attempts++;
        try {
            var c = currentTemperature();
            if (c != null && c >= -80 && c <= 120) {
                reading = c;
                direct = true;
                stop();
                return;
            }
        } catch(e) { historyOnly(now); return; }
        if (attempts >= 13) { historyOnly(now); }
    }
}
