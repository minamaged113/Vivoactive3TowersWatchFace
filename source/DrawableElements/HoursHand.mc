import Toybox.Lang;
import Toybox.Graphics;
import Toybox.System;

class HoursHand extends DrawableElement {
    private const HOUR_HAND_DISTANCE_FROM_TICKS as Number = 40;
    private const HAND_OFFSET_FROM_CENTER as Number = 15;

    private var _innerRadius as Number;
    private var _thickness as Number;
    private var _watchfaceCenterX as Number;
    private var _watchfaceCenterY as Number;
    private var _fgColor as Graphics.ColorValue;
    private var _bgColor as Graphics.ColorValue;
    private var _hourHandLength as Number;

    function initialize(params as Dictionary?) {
        _watchfaceCenterX = params.get(:watchfaceCenterX) as Number;
        _watchfaceCenterY = params.get(:watchfaceCenterY) as Number;
        _thickness = params.get(:thickness) as Number;
        _fgColor = params.get(:fgColor) as ColorValue;
        _bgColor = params.get(:bgColor) as ColorValue;

        _innerRadius = _watchfaceCenterX - 20; // INNER_RADIUS_OFFSET
        _hourHandLength =
            (_innerRadius - HOUR_HAND_DISTANCE_FROM_TICKS) as Number;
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

        // 1. Calculate hours including fractional progress from minutes.
        var hours = (time.hour % 12) + time.min / 60.0;

        // 2. 12 hours = 2PI radians, so 1 hour = PI/6 radians.
        var hourAngle = Math.PI / 2.0 - (hours * Math.PI) / 6.0;

        var hourStartX =
            _watchfaceCenterX +
            HAND_OFFSET_FROM_CENTER * (Math.cos(hourAngle) as Float);
        var hourStartY =
            _watchfaceCenterY -
            HAND_OFFSET_FROM_CENTER * (Math.sin(hourAngle) as Float);
        var hourEndX =
            (_watchfaceCenterX + _hourHandLength * Math.cos(hourAngle)) as
            Float;
        var hourEndY =
            (_watchfaceCenterY - _hourHandLength * Math.sin(hourAngle)) as
            Float;

        dc.setColor(_fgColor, _bgColor);
        dc.setPenWidth(_thickness);
        dc.drawLine(hourStartX, hourStartY, hourEndX, hourEndY);
    }
}
