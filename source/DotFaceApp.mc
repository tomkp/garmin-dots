import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! A watch face in a dot matrix: the time, date, battery, steps,
//! heart rate and VO2 max, all in dots.
class DotFaceApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new DotFaceView()];
    }

    //! The seconds dot's colour, picked on the watch: see Settings.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return [new SecondsColourMenu(), new SecondsColourMenuDelegate()];
    }

    //! A setting changed on the phone
    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }
}
