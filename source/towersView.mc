import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class towersView extends WatchUi.WatchFace {
    // Constants for layout and design
    private const OUTER_RADIUS_OFFSET as Number = 10;
    private const INNER_RADIUS_OFFSET as Number = 20;
    private const HAND_OFFSET_FROM_CENTER as Number = 15;
    private const MINUTE_HAND_DISTANCE_FROM_TICKS as Number = 10;
    private const HOUR_HAND_DISTANCE_FROM_TICKS as Number = 40;

    // Cached settings
    private var _foregroundColor as Graphics.ColorValue?;
    private var _backgroundColor as Graphics.ColorValue?;

    // Analog watchface constants
    private var _isLowPower = false;
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _outerRadius as Number = 0;
    private var _innerRadius as Number = 0;

    // Artefacts to draw
    private var centerDot as Dot?;
    private var bed as Bed?;
    private var secondsHand as SecondsHand?;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function loadSettings() as Void {
        var fg = Application.Properties.getValue("ForegroundColor");
        _foregroundColor = fg != null ? fg as Number : Graphics.COLOR_WHITE;

        var bg = Application.Properties.getValue("BackgroundColor");
        _backgroundColor =
            bg != null ? bg as Number : Graphics.COLOR_TRANSPARENT;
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
        bed = new Bed(
            _centerX,
            _centerY,
            _innerRadius,
            _outerRadius,
            _foregroundColor,
            _backgroundColor
        );
        centerDot = new Dot(
            _centerX,
            _centerY,
            _foregroundColor,
            _backgroundColor,
            null
        );
        secondsHand = new SecondsHand(
            _innerRadius,
            _centerX,
            _centerY,
            2,
            Graphics.COLOR_RED,
            Graphics.COLOR_TRANSPARENT
        );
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
        bed.draw(dc, null);
        // Draw a dot in the middle of the screen (on top of hands)
        centerDot.draw(dc, null);

        // Draw hands
        var clockTime = System.getClockTime();

        drawHoursHand(dc, clockTime);
        drawMinutesHand(dc, clockTime);
        // seconds hand is only drawn in normal mode, not low power mode
        if (!_isLowPower) {
            secondsHand.draw(dc, { :clockTime => clockTime });
        }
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
