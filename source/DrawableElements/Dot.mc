import Toybox.Lang;
import Toybox.Graphics;

class Dot extends DrawableElement {
    private const DOT_RADIUS as Number = 5;
    private var _x as Number;
    private var _y as Number;
    private var _radius as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;

    function initialize(
        x as Number,
        y as Number,
        fgColor as Graphics.ColorValue,
        bgColor as Graphics.ColorValue,
        radius as Number?
    ) {
        _x = x;
        _y = y;
        _radius = radius;
        _fgColor = fgColor;
        _bgColor = bgColor;
        DrawableElement.initialize();
    }

    function draw(dc as Dc, params as Dictionary?) {
        dc.setColor(_fgColor, _bgColor);
        var r = _radius != null ? _radius : DOT_RADIUS;
        dc.fillCircle(_x, _y, r);
    }
}
