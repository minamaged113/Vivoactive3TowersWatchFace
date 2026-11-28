import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class Bed extends DrawableElement {
    private const DIVISIONS as Number = 12;
    private const OUTER_RADIUS_OFFSET as Number = 10;
    private const INNER_RADIUS_OFFSET as Number = 20;

    private var _centerX as Number;
    private var _centerY as Number;

    private var _innerRadius as Number;
    private var _outerRadius as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;
    private var _tickMarks as Array<Array<Float> >;

    function initialize(params as Dictionary?) {
        _centerX = params.get(:watchfaceCenterX) as Number;
        _centerY = params.get(:watchfaceCenterY) as Number;
        _fgColor = params.get(:fgColor) as Graphics.ColorValue;
        _bgColor = params.get(:bgColor) as Graphics.ColorValue;

        _outerRadius = _centerX - OUTER_RADIUS_OFFSET;
        _innerRadius = _centerX - INNER_RADIUS_OFFSET;
        
        _tickMarks = new Array<Array<Float> >[DIVISIONS];

        // example for 3 o'clock tick
        // o                    |———————————————————|               |
        // ↑                    ↑                   ↑               ↑
        // Center             Tick                 Tick           Clock
        //                    start                 end           Border
        //                   (startX)              (endX)
        // |····················|···················|
        //                    innerRadius.       outerRadius

        for (var i = 0; i < 12; i++) {
            // Calculate angle: 12 o'clock is at Math.PI / 2 (90 degrees), angles increase clockwise
            var angle = Math.PI / 2.0 - (i * Math.PI) / 6.0;
            var startX = (_centerX + _innerRadius * Math.cos(angle)) as Float;
            var startY = (_centerY - _innerRadius * Math.sin(angle)) as Float;
            var endX = (_centerX + _outerRadius * Math.cos(angle)) as Float;
            var endY = (_centerY - _outerRadius * Math.sin(angle)) as Float;

            _tickMarks[i] = [startX, startY, endX, endY];
        }

        DrawableElement.initialize(null);
    }

    function draw(dc as Dc, params as Dictionary?) {
        dc.setColor(_fgColor, _bgColor);
        dc.setPenWidth(2);
        for (var i = 0; i < DIVISIONS; i++) {
            var points = _tickMarks[i];
            dc.drawLine(points[0], points[1], points[2], points[3]);
        }
    }
}
