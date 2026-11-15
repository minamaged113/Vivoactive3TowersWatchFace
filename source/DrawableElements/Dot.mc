import Toybox.Lang;
import Toybox.Graphics;

class Dot extends DrawableElement {
    private var _x as Number;
    private var _y as Number;
    private var _radius as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;

    function initialize(
        x as Number,
        y as Number,
        radius as Number,
        fgColor as Graphics.ColorValue,
        bgColor as Graphics.ColorValue
    ) {
        _x = x;
        _y = y;
        _radius = radius;
        _fgColor = fgColor;
        _bgColor = bgColor;
        DrawableElement.initialize();
    }

    function draw(dc as Dc) {
        dc.setColor(_fgColor, _bgColor);
        dc.fillCircle(_x, _y, _radius);
    }
}
