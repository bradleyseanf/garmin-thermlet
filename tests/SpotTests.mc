import Toybox.Test;
import Toybox.Lang;

// Exercise the same one-shot reader without using a real sensor or location.
(:test)
class TestCheck extends SpotCheck {
    var opens as Number = 0;
    var closes as Number = 0;
    var reads as Number = 0;
    var eventOpens as Number = 0;
    var eventCloses as Number = 0;
    var eventAvailable as Boolean = true;
    var available as Boolean = true;
    var failRead as Boolean = false;
    var received as Float?;
    var logged as Float?;

    function initialize() { SpotCheck.initialize(); }
    function readWeather(now as Number) as Void { useWeather(12.5f,now-300,now); }
    function openTemperature() as Boolean { opens++; return available; }
    function currentTemperature() as Float? {
        reads++;
        if (failRead) { throw new Lang.Exception(); }
        return received;
    }
    function openEvents() as Void {
        eventOpens++;
        if (!eventAvailable) { throw new Lang.Exception(); }
    }
    function closeEvents() as Void { eventCloses++; }
    function closeTemperature() as Void { closes++; }
    function fallback(now as Number) as Void {
        var c = logged;
        if (c != null) { useSample(c,now-276,now); }
    }
}

(:test)
function directAndWeatherSeparate(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.received = 26.5f;
    value.start(2000);
    Test.assert(value.listening() && !value.direct);
    // A synchronous getInfo() value may be the previous sensor reading.
    // Stay pending until the sensor reports during this check.
    value.poll(2000);
    Test.assertEqual(0,value.reads);
    Test.assert(value.listening() && value.reading == null);
    value.receive(26.5f);
    value.poll(2001);
    Test.assert(!value.listening() && value.direct);
    Test.assertEqual(26.5f,value.reading);
    Test.assertEqual(12.5f,value.weather);
    Test.assertEqual(1700,value.reported);
    Test.assertEqual(0,value.observed);
    Test.assertEqual(1,value.opens);
    Test.assertEqual(1,value.closes);
    Test.assertEqual(1,value.eventOpens);
    Test.assertEqual(1,value.eventCloses);
    return true;
}

(:test)
function coldStartAndRetry(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.start(2000);
    Test.assert(value.listening() && value.reading == null);
    value.receive(-7.0f);
    value.poll(2001);
    Test.assert(value.direct && !value.listening());
    Test.assertEqual(-7.0f,value.reading);
    // A second check must not carry an earlier event or display its result.
    value.receive(9.0f); // ignored after stop
    value.start(2100);
    Test.assert(value.listening() && value.reading == null && !value.direct);
    value.poll(2100);
    Test.assert(value.listening() && value.reading == null);
    value.stop();
    value.receive(10.0f); // ignored after cancellation
    value.poll(2101);
    value.stop();
    Test.assertEqual(2,value.closes);
    Test.assertEqual(2,value.eventCloses);
    Test.assertEqual(0,value.reads);
    return true;
}

(:test)
function boundedPollShowsRealHistoryTime(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.logged = 23.1f;
    value.start(2000);
    for (var i = 1; i <= 20; i++) { value.poll(2000+i/2); }
    Test.assertEqual(1,value.reads);
    Test.assertEqual(1,value.closes);
    Test.assert(!value.direct && !value.listening());
    Test.assertEqual(23.1f,value.reading);
    Test.assertEqual(1730,value.observed);
    return true;
}

(:test)
function unavailableSensorAndWeather(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.available = false;
    value.start(2000);
    Test.assert(value.reading == null && !value.listening() && !value.direct);
    Test.assertEqual(0,value.closes);
    Test.assertEqual(0,value.reads);
    Test.assertEqual(12.5f,value.weather);
    var empty = new SpotCheck();
    empty.useWeather(10.0f,0,12000);
    empty.useWeather(10.0f,4800,12000);
    empty.useWeather(10.0f,12001,12000);
    empty.useWeather(150.0f,11990,12000);
    Test.assert(empty.weather == null);
    empty.useWeather(0.0f,4801,12000);
    Test.assertEqual(0.0f,empty.weather);
    Test.assertEqual(4801,empty.reported);
    return true;
}

(:test)
function fallbackAfterReadError(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.logged = 28.5f;
    value.failRead = true;
    value.eventAvailable = false;
    value.start(100000);
    Test.assert(value.listening());
    value.poll(100001);
    Test.assertEqual(1,value.closes);
    Test.assertEqual(99725,value.observed);
    Test.assertEqual(28.5f,value.reading);
    Test.assert(!value.direct && !value.listening());
    Test.assert(!value.useSample(25.0f,13600,100000));
    Test.assert(!value.useSample(25.0f,100001,100000));
    Test.assert(!value.useSample(-250.0f,99999,100000));
    Test.assertEqual(99725,value.observed);
    return true;
}

(:test)
function pollingWhenEventsUnavailable(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.eventAvailable = false;
    value.received = 20.0f;
    value.start(2000);
    Test.assert(value.listening() && value.reading == null);
    Test.assertEqual(0,value.reads);
    value.poll(2001);
    Test.assert(value.direct && !value.listening());
    Test.assertEqual(20.0f,value.reading);
    Test.assertEqual(1,value.reads);
    Test.assertEqual(1,value.closes);
    Test.assertEqual(1,value.eventCloses);
    return true;
}

(:test)
function eventStreamTimeoutAndRetry(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.start(2000);
    for (var i = 1; i < 12; i++) {
        value.receive(null);
        value.poll(2000+i/2);
        Test.assert(value.listening() && value.reading == null);
    }
    Test.assertEqual(0,value.reads);
    value.poll(2006);
    Test.assert(!value.listening() && value.reading == null);
    Test.assertEqual(1,value.closes);
    // The next check may supply the same value, or a new value. Neither
    // requires leaving and reopening the application to clear sensor state.
    value.start(2010);
    value.receive(18.0f);
    value.poll(2011);
    Test.assert(value.direct && !value.listening());
    Test.assertEqual(18.0f,value.reading);
    value.start(2012);
    value.receive(18.0f);
    value.poll(2013);
    Test.assert(value.direct && !value.listening());
    Test.assertEqual(18.0f,value.reading);
    Test.assertEqual(3,value.closes);
    return true;
}

(:test)
function eventTimeoutUsesCurrentValueWithoutTimestamp(logger as Logger) as Boolean {
    var value = new TestCheck();
    value.start(2000);
    value.received = 17.5f;
    for (var i = 1; i < 12; i++) { value.poll(2000+i/2); }
    Test.assert(value.listening() && value.reading == null);
    value.poll(2006);
    Test.assert(value.direct && !value.listening());
    Test.assertEqual(17.5f,value.reading);
    Test.assertEqual(0,value.observed);
    Test.assertEqual(1,value.reads);
    return true;
}
