import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class towersView extends WatchUi.WatchFace {

    private var _foregroundColor as Number = Graphics.COLOR_WHITE;
    private var _useMilitaryFormat as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        loadSettings();
    }

    function loadSettings() as Void {
        _foregroundColor = Application.Properties.getValue("ForegroundColor") as Number;
        _useMilitaryFormat = Application.Properties.getValue("UseMilitaryFormat") as Boolean;
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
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

        var view = View.findDrawableById("TimeLabel") as Text;
        view.setColor(_foregroundColor);
        view.setText(timeString);

        View.onUpdate(dc);
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

}
