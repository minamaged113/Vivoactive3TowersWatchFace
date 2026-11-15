import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class towersView extends WatchUi.WatchFace {
    // Constants for layout and design
    private const OUTER_RADIUS_OFFSET as Number = 10;
    private const INNER_RADIUS_OFFSET as Number = 20;
    private const DOT_RADIUS as Number = 5;
    private const HAND_OFFSET_FROM_CENTER as Number = 15;
    private const SECOND_HAND_DISTANCE_FROM_TICKS as Number = 5;
    private const MINUTE_HAND_DISTANCE_FROM_TICKS as Number = 10;
    private const HOUR_HAND_DISTANCE_FROM_TICKS as Number = 40;

    // Cached settings
    private var _foregroundColor as Number = Graphics.COLOR_WHITE;
    private var _backgroundColor as Number = Graphics.COLOR_BLACK;

    // Analog watchface constants
    private var _isLowPower = false;
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _outerRadius as Number = 0;
    private var _innerRadius as Number = 0;

    // Artefacts to draw
    private var centerDot as Dot?;

    // Analog watchface ticks
    private var _tickMarks as Array<Array<Float> >;

    function initialize() {
        _tickMarks = new Array<Array<Float> >[12];

        WatchFace.initialize();
        loadSettings();
    }

    function loadSettings() as Void {
        var fg = Application.Properties.getValue("ForegroundColor");
        _foregroundColor = fg != null ? fg as Number : Graphics.COLOR_WHITE;

        var bg = Application.Properties.getValue("BackgroundColor");
        _backgroundColor = bg != null ? bg as Number : Graphics.COLOR_BLACK;
    }

    function drawTicks(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i < 12; i++) {
            var points = _tickMarks[i];
            dc.drawLine(points[0], points[1], points[2], points[3]);
        }
    }

    function drawSecondsHand(dc as Dc, time as System.ClockTime) as Void {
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
        var secondHandLength =
            (_innerRadius - SECOND_HAND_DISTANCE_FROM_TICKS) as Number;
        var secondStartX =
            _centerX + HAND_OFFSET_FROM_CENTER * (Math.cos(angle) as Float);
        var secondStartY =
            _centerY - HAND_OFFSET_FROM_CENTER * (Math.sin(angle) as Float);
        var secondX = (_centerX + secondHandLength * Math.cos(angle)) as Float;
        var secondY = (_centerY - secondHandLength * Math.sin(angle)) as Float;
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(secondStartX, secondStartY, secondX, secondY);
    }

    function drawMinutesHand(dc as Dc, time as System.ClockTime) as Void {
        var minutes = time.min;
        // 60 minutes = 2PI radians, so 1 minute = PI/30 radians.
        // Again, we offset by PI/2 and subtract to rotate clockwise.
        var minuteAngle = Math.PI / 2.0 - (minutes * Math.PI) / 30.0;
        var minuteHandLength =
            (_innerRadius - MINUTE_HAND_DISTANCE_FROM_TICKS) as Number;

        var minuteStartX =
            _centerX +
            HAND_OFFSET_FROM_CENTER * (Math.cos(minuteAngle) as Float);
        var minuteStartY =
            _centerY -
            HAND_OFFSET_FROM_CENTER * (Math.sin(minuteAngle) as Float);
        var minuteEndX =
            (_centerX + minuteHandLength * Math.cos(minuteAngle)) as Float;
        var minuteEndY =
            (_centerY - minuteHandLength * Math.sin(minuteAngle)) as Float;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(4);
        dc.drawLine(minuteStartX, minuteStartY, minuteEndX, minuteEndY);
    }

    function drawHoursHand(dc as Dc, time as System.ClockTime) as Void {
        // 1. Calculate hours including fractional progress from minutes.
        var hours = (time.hour % 12) + time.min / 60.0;

        // 2. 12 hours = 2PI radians, so 1 hour = PI/6 radians.
        var hourAngle = Math.PI / 2.0 - (hours * Math.PI) / 6.0;

        var hourHandLength =
            (_innerRadius - HOUR_HAND_DISTANCE_FROM_TICKS) as Number;

        var hourStartX =
            _centerX + HAND_OFFSET_FROM_CENTER * (Math.cos(hourAngle) as Float);
        var hourStartY =
            _centerY - HAND_OFFSET_FROM_CENTER * (Math.sin(hourAngle) as Float);
        var hourEndX =
            (_centerX + hourHandLength * Math.cos(hourAngle)) as Float;
        var hourEndY =
            (_centerY - hourHandLength * Math.sin(hourAngle)) as Float;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(6);
        dc.drawLine(hourStartX, hourStartY, hourEndX, hourEndY);
    }

    // onLayout is called once when the view is loaded, and it provides the Dc!
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() / 2;
        _outerRadius = _centerX - OUTER_RADIUS_OFFSET;
        _innerRadius = _centerX - INNER_RADIUS_OFFSET;

        // Artefacts to draw
        centerDot = new Dot(
            _centerX,
            _centerY,
            DOT_RADIUS,
            Graphics.COLOR_WHITE,
            Graphics.COLOR_TRANSPARENT
        );

        for (var i = 0; i < 12; i++) {
            // Calculate angle: 12 o'clock is at Math.PI / 2 (90 degrees), angles increase clockwise
            var angle = Math.PI / 2.0 - (i * Math.PI) / 6.0;
            var startX = (_centerX + _innerRadius * Math.cos(angle)) as Float;
            var startY = (_centerY - _innerRadius * Math.sin(angle)) as Float;
            var endX = (_centerX + _outerRadius * Math.cos(angle)) as Float;
            var endY = (_centerY - _outerRadius * Math.sin(angle)) as Float;

            _tickMarks[i] = [startX, startY, endX, endY];
        }
    }

    function onShow() as Void {}

    function onSettingsChanged() as Void {
        loadSettings();
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        // Check if the watch is capable of anti-aliasing before calling it
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // Clear the screen with the background color from settings
        dc.setColor(_backgroundColor, _backgroundColor);
        dc.clear();

        // Draw hour marks (analog layout)
        drawTicks(dc);

        // Draw hands
        var clockTime = System.getClockTime();

        drawHoursHand(dc, clockTime);
        drawMinutesHand(dc, clockTime);
        // seconds hand is only drawn in normal mode, not low power mode
        if (!_isLowPower) {
            drawSecondsHand(dc, clockTime);
        }
        // Draw a dot in the middle of the screen (on top of hands)
        centerDot.draw(dc);
    }

    function onHide() as Void {}

    function onExitSleep() as Void {
        _isLowPower = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        _isLowPower = true;
        WatchUi.requestUpdate();
    }
}
