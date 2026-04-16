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

    // Cached settings
    private var _foregroundColor as Number = Graphics.COLOR_WHITE;
    private var _backgroundColor as Number = Graphics.COLOR_BLACK;

    // Analog watchface constants
    private var _centerX as Number = 0;
    private var _centerY as Number = 0;
    private var _outerRadius as Number = 0;
    private var _innerRadius as Number = 0;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() / 2;
        _outerRadius = _centerX - OUTER_RADIUS_OFFSET;
        _innerRadius = _centerX - INNER_RADIUS_OFFSET;
    }

    function loadSettings() as Void {
        _foregroundColor = Application.Properties.getValue("ForegroundColor") as Number;
        _backgroundColor = Application.Properties.getValue("BackgroundColor") as Number;
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        // 1. Clear the screen with the background color from settings
        dc.setColor(_backgroundColor, _backgroundColor);
        dc.clear();

        // 2. Draw hour marks (analog layout)
        dc.setColor(_foregroundColor, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 12; i++) {
            // Calculate angle: 12 o'clock is at Math.PI / 2 (90 degrees), angles increase clockwise
            var angle = Math.PI / 2.0 - (i * Math.PI / 6.0); 
            var startX = _centerX + _innerRadius * Math.cos(angle);
            var startY = _centerY - _innerRadius * Math.sin(angle); // Y-axis inverted as per README
            var endX = _centerX + _outerRadius * Math.cos(angle);
            var endY = _centerY - _outerRadius * Math.sin(angle); // Y-axis inverted as per README
            dc.drawLine(startX, startY, endX, endY);
        }

        // 3. Draw a dot in the middle of the screen
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, DOT_RADIUS);
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

}
