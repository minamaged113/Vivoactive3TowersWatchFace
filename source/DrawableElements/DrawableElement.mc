import Toybox.Graphics;
import Toybox.Lang;

class DrawableElement {
    function initialize(params as Dictionary?) {}
    function draw(dc as Dc, params as Dictionary?) {
        throw new Lang.OperationNotAllowedException(
            "Subclass must override draw()"
        );
    }
}
