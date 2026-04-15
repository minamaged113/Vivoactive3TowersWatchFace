import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

var _towersView as towersView?;

class towersApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        _towersView = new towersView();
        return [ _towersView ];
    }

    function onSettingsChanged() as Void {
        _towersView.loadSettings();
        WatchUi.requestUpdate();
    }

}

function getApp() as towersApp {
    return Application.getApp() as towersApp;
}