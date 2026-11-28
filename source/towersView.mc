import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class towersView extends WatchUi.WatchFace {
    // Cached settings
    private var _foregroundColor as Graphics.ColorValue?;
    private var _backgroundColor as Graphics.ColorValue?;

    // Analog watchface constants
    private var _isLowPower = false;
    private var _centerX as Number?;
    private var _centerY as Number?;
    private var _innerRadius as Number = 0;

    // Artefacts to draw
    private var centerDot as Dot?;
    private var bed as Bed?;
    private var secondsHand as SecondsHand?;
    private var hoursHand as HoursHand?;
    private var minutesHand as MinutesHand?;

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

    // onLayout is called once when the view is loaded, and it provides the Dc!
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() / 2;

        // Artefacts to draw
        bed = new Bed({
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
        });
        centerDot = new Dot({
            :x => _centerX,
            :y => _centerY,
            :radius => 5, // TODO: magic number. make it variable.
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
        });
        secondsHand = new SecondsHand({
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 2, // TODO: magic number. make it variable.
            :fgColor => Graphics.COLOR_RED,
            :bgColor => Graphics.COLOR_TRANSPARENT, // TODO: change this
        });
        minutesHand = new MinutesHand({
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 4, // TODO: magic number. make it variable.
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
        });
        hoursHand = new HoursHand({
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 6, // TODO: magic number. make it variable.
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
        });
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

        hoursHand.draw(dc, { :clockTime => clockTime });
        minutesHand.draw(dc, { :clockTime => clockTime });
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
