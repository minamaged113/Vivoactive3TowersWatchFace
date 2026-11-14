import Toybox.Test;
import Toybox.WatchUi;
import Toybox.Lang;

(:test)
class TowersBackgroundTests {
    (:test)
    static function testBackgroundInitialisation(
        logger as Test.Logger
    ) as Boolean {
        // 1. Arrange & Act: Instantiate the Background class
        var bg = new Background();

        // 2. Assert: Verify that the identifier was correctly set during initialize()
        Test.assert(bg.identifier.equals("Background"));

        return true;
    }
}
