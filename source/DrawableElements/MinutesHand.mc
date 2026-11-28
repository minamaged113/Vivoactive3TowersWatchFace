import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

class MinutesHand extends DrawableElement {
    private const MINUTE_HAND_DISTANCE_FROM_TICKS as Number = 10;
    private const HAND_OFFSET_FROM_CENTER as Number = 15;

    private var _minutesHandLength as Number;
    private var _innerRadius as Number;
    private var _thickness as Number;
    private var _watchfaceCenterX as Number;
    private var _watchfaceCenterY as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;

    function initialize(params as Dictionary?) {
        _watchfaceCenterX = params.get(:watchfaceCenterX) as Number;
        _watchfaceCenterY = params.get(:watchfaceCenterY) as Number;
        _thickness = params.get(:thickness) as Number;
        _fgColor = params.get(:fgColor) as ColorValue;
        _bgColor = params.get(:bgColor) as ColorValue;

        _innerRadius = _watchfaceCenterX - 20; // INNER_RADIUS_OFFSET
        _minutesHandLength =
            (_innerRadius - MINUTE_HAND_DISTANCE_FROM_TICKS) as Number;
        DrawableElement.initialize(null);
    }

    function draw(dc as Dc, params as Dictionary?) {
        var time = null as ClockTime?;
        if (params != null) {
            time = params.get(:clockTime) as ClockTime?;
        }

        // Fallback if the caller forgot to pass the time
        if (time == null) {
            time = System.getClockTime(); // safest fallback
        }

        // 60 minutes = 2PI radians, so 1 minute = PI/30 radians.
        // Again, we offset by PI/2 and subtract to rotate clockwise.
        var minuteAngle = Math.PI / 2.0 - (time.min * Math.PI) / 30.0;
        var _minutesHandLength =
            (_innerRadius - MINUTE_HAND_DISTANCE_FROM_TICKS) as Number;

        var minuteStartX =
            _watchfaceCenterX +
            HAND_OFFSET_FROM_CENTER * (Math.cos(minuteAngle) as Float);
        var minuteStartY =
            _watchfaceCenterY -
            HAND_OFFSET_FROM_CENTER * (Math.sin(minuteAngle) as Float);
        var minuteEndX =
            (_watchfaceCenterX + _minutesHandLength * Math.cos(minuteAngle)) as
            Float;
        var minuteEndY =
            (_watchfaceCenterY - _minutesHandLength * Math.sin(minuteAngle)) as
            Float;
        dc.setColor(_fgColor, _bgColor);
        dc.setPenWidth(_thickness);
        dc.drawLine(minuteStartX, minuteStartY, minuteEndX, minuteEndY);
    }
}
