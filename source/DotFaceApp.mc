import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! A watch face in Dot Deck's dot matrix: the time, date, battery, steps,
//! heart rate and VO2 max, all in dots.
class DotFaceApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new DotFaceView()];
    }
}
