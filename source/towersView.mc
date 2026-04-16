import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class towersView extends WatchUi.WatchFace {

    // Cached settings
    private var _foregroundColor as Number = Graphics.COLOR_WHITE;
    private var _backgroundColor as Number = Graphics.COLOR_BLACK;
    private var _useMilitaryFormat as Boolean = true;

    // Analog watchface constants
    private var _centerX as Number;
    private var _centerY as Number;
    private var _outerRadius as Number;
    private var _innerRadius as Number;
    private var _hourMarkColor as Number = Graphics.COLOR_WHITE;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
        _centerX = 120; // Assuming 240x240 resolution from README
        _centerY = 120;
        _outerRadius = 110; // Outer edge of the hour marks (adjust as needed)
        _innerRadius = 100; // Inner edge of the hour marks (adjust as needed)
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    function loadSettings() as Void {
        _foregroundColor = Application.Properties.getValue("ForegroundColor") as Number;
        _backgroundColor = Application.Properties.getValue("BackgroundColor") as Number;
        _useMilitaryFormat = Application.Properties.getValue("UseMilitaryFormat") as Boolean;
        _hourMarkColor = _foregroundColor;
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        // 1. Clear the screen with the background color from settings
        dc.setColor(_backgroundColor, _backgroundColor);
        dc.clear();

        // 2. Draw hour marks (analog layout)
        dc.setColor(_hourMarkColor, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 12; i++) {
            // Calculate angle: 12 o'clock is at Math.PI / 2 (90 degrees), angles increase clockwise
            var angle = Math.PI / 2.0 - (i * Math.PI / 6.0); 
            var startX = _centerX + _innerRadius * Math.cos(angle);
            var startY = _centerY - _innerRadius * Math.sin(angle); // Y-axis inverted as per README
            var endX = _centerX + _outerRadius * Math.cos(angle);
            var endY = _centerY - _outerRadius * Math.sin(angle); // Y-axis inverted as per README
            dc.drawLine(startX, startY, endX, endY);
        }

        var timeFormat = "$1$:$2$";
        
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) {
                hours = hours - 12;
            }
        } else {
            if (_useMilitaryFormat) {
                timeFormat = "$1$$2$";
                hours = hours.format("%02d");
            }
        }
        var timeString = Lang.format(timeFormat, [hours, clockTime.min.format("%02d")]);

        // 3. Update and draw the TimeLabel from the layout
        var view = View.findDrawableById("TimeLabel") as Text;
        view.setColor(_foregroundColor);
        view.setText(timeString);
        
        // Call draw() directly on the label instead of View.onUpdate(dc) 
        // to prevent the base class from clearing your custom background.
        view.draw(dc);
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

}
