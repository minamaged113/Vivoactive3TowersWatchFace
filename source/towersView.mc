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

    // Artefacts to draw
    private var centerDot as Dot?;
    private var bed as Bed?;
    private var secondsHand as Hand?;
    private var hoursHand as Hand?;
    private var minutesHand as Hand?;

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
        secondsHand = new Hand(new SecondsAngleStrategy(), {
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 2, // TODO: magic number. make it variable.
            :fgColor => Graphics.COLOR_RED,
            :bgColor => Graphics.COLOR_TRANSPARENT, // TODO: change this
            :handLength => 80,
        });
        minutesHand = new Hand(new MinutesAngleStrategy(), {
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 4, // TODO: magic number. make it variable.
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
            :handLength => 70,
        });
        hoursHand = new Hand(new HoursAngleStrategy(), {
            :watchfaceCenterX => _centerX,
            :watchfaceCenterY => _centerY,
            :thickness => 6, // TODO: magic number. make it variable.
            :fgColor => _foregroundColor,
            :bgColor => _backgroundColor,
            :handLength => 50,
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
