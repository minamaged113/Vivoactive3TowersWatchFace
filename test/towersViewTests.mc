import Toybox.Test;
import Toybox.Lang;

(:test) // Marks this entire class as containing test code
class SmokeTest {
    (:test)
    static function testBasicMath(logger as Test.Logger) as Boolean {
        Test.assertEqual(2, 1 + 1);
        return true;
    }
}
