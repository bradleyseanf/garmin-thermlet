import Toybox.Test;
import Toybox.Lang;

(:test)
function unitConversion(logger as Logger) as Boolean {
    Test.assertEqual(32.0f,temperature(0.0f,true));
    Test.assertEqual(212.0f,temperature(100.0f,true));
    Test.assertEqual(-40.0f,temperature(-40.0f,true));
    Test.assertEqual(17.5f,temperature(17.5f,false));
    return true;
}

(:test)
function historySelection(logger as Logger) as Boolean {
    var h = new History(5000,1);
    Test.assertEqual(-1,h.indexAt(100));
    h.append(5001,88.0f);
    h.append(5000,22.0f);
    h.append(4999,25.0f);
    h.append(3200,18.0f);
    h.append(1400,21.0f);
    h.append(1399,-5.0f);
    Test.assertEqual(3,h.values.size());
    Test.assertEqual(18.0f,h.lo);
    Test.assertEqual(25.0f,h.hi);
    Test.assertEqual(1,h.indexAt(194));
    Test.assertEqual(0,h.indexAt(354));
    Test.assertEqual(2,h.indexAt(40));
    Test.assertEqual("1 hour ago",age(3600));
    Test.assertEqual("2 min ago",age(128));
    return true;
}

(:test)
function constantReading(logger as Logger) as Boolean {
    var h = new History(10000,6);
    h.append(10000,0.0f);
    Test.assertEqual(236,h.chartY(0.0f));
    return true;
}

(:test)
function roomCheckTiming(logger as Logger) as Boolean {
    Test.assertEqual(-1,roomRemaining(0,1000));
    Test.assertEqual(25,roomRemaining(100,100));
    Test.assertEqual(1,roomRemaining(100,1599));
    Test.assertEqual(0,roomRemaining(100,1600));
    Test.assert(!settled(100,1599,1601));
    Test.assert(settled(100,1600,1610));
    Test.assert(!settled(100,1600,2400));
    Test.assert(!settled(100,5000,5001));
    return true;
}
