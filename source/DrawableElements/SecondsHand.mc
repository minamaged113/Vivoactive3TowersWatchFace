import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

class SecondsHand extends DrawableElement {
    private const SECOND_HAND_DISTANCE_FROM_TICKS as Number = 5;
    private const HAND_OFFSET_FROM_CENTER as Number = 15;
    private var _secondHandLength as Number;
    private var _innerRadius as Number;
    private var _thickness as Number;
    private var _watchfaceCenterX as Number;
    private var _watchfaceCenterY as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;

    function initialize(params as Dictionary?) {
        _innerRadius = params.get(:drawingStartRadius) as Number;
        _watchfaceCenterX = params.get(:watchfaceCenterX) as Number;
        _watchfaceCenterY = params.get(:watchfaceCenterY) as Number;
        _thickness = params.get(:thickness) as Number;
        _fgColor = params.get(:fgColor) as ColorValue;
        _bgColor = params.get(:bgColor) as ColorValue;

        _innerRadius = _watchfaceCenterX - 20; // INNER_RADIUS_OFFSET
        _secondHandLength = _innerRadius - SECOND_HAND_DISTANCE_FROM_TICKS;
        DrawableElement.initialize(null);
    }

    function draw(dc as Dc, params as Dictionary?) as Void {
        var time = null as ClockTime?;
        if (params != null) {
            time = params.get(:clockTime) as ClockTime?;
        }

        // Fallback if the caller forgot to pass the time
        if (time == null) {
            time = System.getClockTime(); // safest fallback
        }

        // 1. Calculate the clock angle in radians.
        // There are 60 seconds in a full 2PI circle.
        var secondAngle = (time.sec * Math.PI) / 30.0;

        // 2. Map to Cartesian coordinates.
        // PI/2 (90 degrees) is 12 o'clock. We subtract the clock angle
        // because clock rotation is clockwise (negative in Cartesian).
        var angle = Math.PI / 2.0 - secondAngle;

        // 3. Polar to Cartesian conversion.
        // x = center + R * cos(theta)
        // y = center - R * sin(theta) (Inverted Y-axis)
        var secondStartX =
            _watchfaceCenterX +
            HAND_OFFSET_FROM_CENTER * (Math.cos(angle) as Float);
        var secondStartY =
            _watchfaceCenterY -
            HAND_OFFSET_FROM_CENTER * (Math.sin(angle) as Float);
        var secondX =
            (_watchfaceCenterX + _secondHandLength * Math.cos(angle)) as Float;
        var secondY =
            (_watchfaceCenterY - _secondHandLength * Math.sin(angle)) as Float;

        dc.setColor(_fgColor, _bgColor);
        dc.setPenWidth(_thickness);
        dc.drawLine(secondStartX, secondStartY, secondX, secondY);
    }
}
