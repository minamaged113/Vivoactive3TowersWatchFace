import Toybox.Graphics;
import Toybox.Lang;

class DrawableElement {
    function initialize() {}
    function draw(dc as Dc) {
        throw new Lang.OperationNotAllowedException(
            "Subclass must override draw()"
        );
    }
}
