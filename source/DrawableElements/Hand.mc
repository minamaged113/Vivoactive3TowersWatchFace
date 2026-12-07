import Toybox.Lang;
import Toybox.Graphics;
import Toybox.System;

class AngleStrategy {
    function computeAngle(time as ClockTime) as Float {
        throw new Lang.OperationNotAllowedException(
            "Subclass must override computeAngle"
        );
    }
}

class SecondsAngleStrategy extends AngleStrategy {
    private const SECONDS as Float = 60.0;

    function initialize() {
        AngleStrategy.initialize();
    }

    function computeAngle(time as ClockTime) as Float {
        // 1. Calculate the clock angle in radians.
        // There are 60 seconds in a full 2PI circle.
        var secondAngle = (time.sec * 2 * Math.PI) / SECONDS;

        // 2. Map to Cartesian coordinates.
        // PI/2 (90 degrees) is 12 o'clock. We subtract the clock angle
        // because clock rotation is clockwise (negative in Cartesian).
        var angle = Math.PI / 2.0 - secondAngle;
        return angle;
    }
}

class MinutesAngleStrategy extends AngleStrategy {
    private const MINUTES as Float = 60.0;

    function initialize() {
        AngleStrategy.initialize();
    }

    function computeAngle(time as ClockTime) as Float {
        // 60 minutes = 2PI radians, so 1 minute = PI/30 radians.
        // offset by PI/2 and subtract to rotate clockwise.
        var minuteAngle = Math.PI / 2.0 - (time.min * 2 * Math.PI) / MINUTES;
        return minuteAngle;
    }
}

class HoursAngleStrategy extends AngleStrategy {
    private const HOURS as Number = 12;
    private const MINUTES as Float = 60.0;

    function initialize() {
        AngleStrategy.initialize();
    }

    function computeAngle(time as ClockTime) as Float {
        // 1. Calculate hours including fractional progress from minutes.
        var hours = (time.hour % HOURS) + time.min / MINUTES;

        // 2. 12 hours = 2PI radians, so 1 hour = PI/6 radians.
        var hourAngle = Math.PI / 2.0 - (hours * 2 * Math.PI) / HOURS;
        return hourAngle;
    }
}

class Hand extends DrawableElement {
    private const HAND_OFFSET_FROM_CENTER as Number = 15;

    private var m_angleStrategy as AngleStrategy;
    private var m_thickness as Number;
    private var m_watchfaceCenterX as Number;
    private var m_watchfaceCenterY as Number;
    private var m_fgColor as Graphics.ColorValue;
    private var m_bgColor as Graphics.ColorValue;
    private var m_handLength as Number;

    function initialize(angleStrategy as AngleStrategy, params as Dictionary?) {
        DrawableElement.initialize(null);

        m_angleStrategy = angleStrategy;

        m_watchfaceCenterX = params.get(:watchfaceCenterX) as Number;
        m_watchfaceCenterY = params.get(:watchfaceCenterY) as Number;
        m_thickness = params.get(:thickness) as Number;
        m_fgColor = params.get(:fgColor) as ColorValue;
        m_bgColor = params.get(:bgColor) as ColorValue;

        m_handLength = _computeHandLength(params.get(:handLength) as Number);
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

        var angle = m_angleStrategy.computeAngle(time);

        var coords = _computeCoordinates(angle);

        dc.setColor(m_fgColor, m_bgColor);
        dc.setPenWidth(m_thickness);
        dc.drawLine(coords[0], coords[1], coords[2], coords[3]);
    }

    function _computeCoordinates(angle as Float) as Array<Float> {
        var startX =
            m_watchfaceCenterX +
            HAND_OFFSET_FROM_CENTER * (Math.cos(angle) as Float);
        var startY =
            m_watchfaceCenterY -
            HAND_OFFSET_FROM_CENTER * (Math.sin(angle) as Float);
        var endX =
            m_watchfaceCenterX + m_handLength * (Math.cos(angle) as Float);
        var endY =
            m_watchfaceCenterY - m_handLength * (Math.sin(angle) as Float);

        return [startX, startY, endX, endY];
    }

    function _computeHandLength(handLength as Number) {
        return HAND_OFFSET_FROM_CENTER + handLength;
    }
}
