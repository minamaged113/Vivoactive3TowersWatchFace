import Toybox.Lang;
import Toybox.Graphics;

class Dot extends DrawableElement {
    private var _x as Number;
    private var _y as Number;
    private var _radius as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;

    function initialize(params as Dictionary?) {
        _x = params.get(:x) as Number;
        _y = params.get(:y) as Number;
        _radius = params.get(:radius) as Number;
        _fgColor = params.get(:fgColor) as Graphics.ColorValue;
        _bgColor = params.get(:bgColor) as Graphics.ColorValue;
        DrawableElement.initialize(null);
    }

    function draw(dc as Dc, params as Dictionary?) {
        dc.setColor(_fgColor, _bgColor);
        dc.fillCircle(_x, _y, _radius);
    }
}
